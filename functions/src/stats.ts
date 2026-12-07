/**
 * 사용 통계와 짧은 설문 (창업지원·학교·학원 제안서에 쓸 근거 모으기).
 *
 * 개인정보를 지키는 방식
 *   - 문제 내용·사진·이름은 보내지 않아요. 숫자만(앱 연 횟수, 올린 오답 수, 복습 수, 유사문제 맞힘/틀림 수).
 *   - 사람별 기록은 "주(월요일 시작)" 단위 숫자 묶음 하나뿐이에요. 13개월이 지나면 지워지게 expireAt 을 붙여요
 *     (Firestore 콘솔 > TTL 정책에서 usageWeekly 컬렉션의 expireAt 필드를 한 번 켜 주세요).
 *   - 선생님은 자기 반 학생들의 "합계·평균"만 봐요. 학생 한 명 한 명의 사용 기록은 아무에게도 보여 주지 않아요.
 *   - 학생 수가 MIN_GROUP 명보다 적으면 숫자를 보여 주지 않아요 (누구인지 짐작하지 못하게).
 *   - 설문 한 줄 후기는 "이름 없이 소개해도 좋아요"에 동의한 것만 선생님 화면에 보여요.
 *   - 앱 메뉴에서 "사용 통계 보내기"를 끄면 더 이상 보내지 않아요.
 *
 * 저장 위치
 *   usageWeekly/{uid}_{week}   { uid, week, role, opens, activeDays[], added, reviewed, simRight, simWrong, expireAt }
 *   usageUsers/{uid}           { role, firstAt, lastAt }
 *   surveys/{uid}              { role, satisfaction, wantAgain, helped, review, quoteOk, at }
 *
 * 앱은 데이터베이스에 직접 접근하지 않고 이 함수(usage)만 불러요.
 */
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

const db = () => getFirestore();

/** 이보다 학생이 적은 반은 숫자를 보여 주지 않아요. */
const MIN_GROUP = 3;
/** 한 번 보고에 셀 수 있는 최대값 (잘못된 값 막기) */
const MAX_PER_REPORT = 300;
/** 사람별 주간 기록 보관 기간 */
const KEEP_DAYS = 400;
const DAY = 86400_000;
const KST = 9 * 3600_000;

type Lang = "ko" | "en" | "ja" | "vi" | "id";
function langOf(v: unknown): Lang {
  return v === "en" || v === "ja" || v === "vi" || v === "id" ? v : "ko";
}

const M = {
  login: { ko: "로그인이 필요해요.", en: "Please sign in.", ja: "ログインが必要です。", vi: "Bạn cần đăng nhập.", id: "Silakan masuk terlebih dahulu." },
  badInput: { ko: "입력한 내용을 확인해 주세요.", en: "Please check what you entered.", ja: "入力内容を確認してください。", vi: "Vui lòng kiểm tra thông tin đã nhập.", id: "Periksa kembali isian Anda." },
  notAllowed: { ko: "볼 수 있는 권한이 없어요.", en: "You don't have access.", ja: "アクセス権がありません。", vi: "Bạn không có quyền truy cập.", id: "Anda tidak punya akses." },
} satisfies Record<string, Record<Lang, string>>;

function err(code: "unauthenticated" | "invalid-argument" | "permission-denied", key: keyof typeof M, lang: Lang) {
  return new HttpsError(code, M[key][lang]);
}

function count(v: unknown): number {
  const n = Math.floor(Number(v));
  return Number.isFinite(n) ? Math.max(0, Math.min(MAX_PER_REPORT, n)) : 0;
}

/** 한국 시간 날짜 "2026-12-07" */
function dayOf(t: number): string {
  return new Date(t + KST).toISOString().slice(0, 10);
}

/** 그 주 월요일 (한국 시간) "2026-12-07" */
function weekOf(t: number): string {
  const d = new Date(t + KST);
  const back = (d.getUTCDay() + 6) % 7; // 월=0 … 일=6
  return new Date(d.getTime() - back * DAY).toISOString().slice(0, 10);
}

function role(v: unknown): "student" | "teacher" | "parent" {
  return v === "teacher" || v === "parent" ? v : "student";
}

// ───────────────────────── 앱이 보내는 사용 숫자 ─────────────────────────

async function report(uid: string, data: Record<string, unknown>) {
  const opens = count(data.opens);
  const added = count(data.added);
  const reviewed = count(data.reviewed);
  const simRight = count(data.simRight);
  const simWrong = count(data.simWrong);
  const now = Date.now();
  const week = weekOf(now);
  const r = role(data.role);
  const batch = db().batch();
  batch.set(
    db().doc(`usageWeekly/${uid}_${week}`),
    {
      uid,
      week,
      role: r,
      opens: FieldValue.increment(opens),
      added: FieldValue.increment(added),
      reviewed: FieldValue.increment(reviewed),
      simRight: FieldValue.increment(simRight),
      simWrong: FieldValue.increment(simWrong),
      ...(opens > 0 ? { activeDays: FieldValue.arrayUnion(dayOf(now)) } : {}),
      expireAt: Timestamp.fromMillis(now + KEEP_DAYS * DAY),
    },
    { merge: true },
  );
  const userRef = db().doc(`usageUsers/${uid}`);
  const user = await userRef.get();
  batch.set(userRef, { role: r, lastAt: now, ...(user.exists ? {} : { firstAt: now }) }, { merge: true });
  await batch.commit();
  return { ok: true };
}

// ───────────────────────── 설문 ─────────────────────────

function score(v: unknown): number | null {
  const n = Math.round(Number(v));
  return n >= 1 && n <= 5 ? n : null;
}

async function submitSurvey(uid: string, data: Record<string, unknown>, lang: Lang) {
  const satisfaction = score(data.satisfaction);
  if (satisfaction == null || typeof data.wantAgain !== "boolean") throw err("invalid-argument", "badInput", lang);
  const review = typeof data.review === "string" ? data.review.trim().slice(0, 200) : "";
  await db().doc(`surveys/${uid}`).set({
    role: role(data.role),
    satisfaction,
    wantAgain: data.wantAgain,
    helped: score(data.helped),
    review,
    quoteOk: data.quoteOk === true && review.length > 0,
    lang,
    at: Date.now(),
  });
  return { ok: true };
}

/** 내가 설문을 냈는지 (앱을 다시 깔았을 때 또 묻지 않게) */
async function mySurvey(uid: string) {
  const s = await db().doc(`surveys/${uid}`).get();
  return { done: s.exists, at: s.exists ? (s.get("at") ?? null) : null };
}

/** 앱 메뉴에서 "사용 통계 보내기"를 끄면 지금까지의 내 사용 숫자도 지워요. */
async function deleteMine(uid: string) {
  const snap = await db().collection("usageWeekly").where("uid", "==", uid).get();
  const batch = db().batch();
  for (const d of snap.docs) batch.delete(d.ref);
  batch.delete(db().doc(`usageUsers/${uid}`));
  await batch.commit();
  return { ok: true, deleted: snap.size };
}

// ───────────────────────── 선생님: 내 반 통계 ─────────────────────────

type Week = {
  week: string;
  active: number;
  opens: number;
  activeDays: number;
  added: number;
  reviewed: number;
  simRight: number;
  simWrong: number;
};

function rate(wrong: number, right: number): number | null {
  const total = wrong + right;
  return total >= 5 ? Math.round((wrong / total) * 1000) / 10 : null;
}

/**
 * 선생님 반(하나 또는 모두)의 최근 N주 통계.
 * 학생 한 명 한 명의 숫자는 돌려주지 않고, 반 전체의 합계·평균만 돌려줘요.
 */
async function classStats(uid: string, data: Record<string, unknown>, lang: Lang) {
  const weeks = Math.max(2, Math.min(26, Math.floor(Number(data.weeks) || 8)));
  const classId = typeof data.classId === "string" && data.classId && !data.classId.includes("/") ? data.classId : null;

  const mine = await db().collection("classes").where("teacherUid", "==", uid).get();
  const classes = mine.docs.filter((c) => !classId || c.id === classId);
  if (classId && classes.length === 0) throw err("permission-denied", "notAllowed", lang);

  // 학생 (여러 반에 있으면 한 번만), 선생님 본인은 빼요.
  const students = new Set<string>();
  const memberSnaps = await Promise.all(classes.map((c) => c.ref.collection("members").get()));
  for (const s of memberSnaps) for (const m of s.docs) if (m.id !== uid) students.add(m.id);
  const studentList = [...students];

  // 주 목록 (오래된 주 → 이번 주)
  const now = Date.now();
  const weekKeys: string[] = [];
  for (let i = weeks - 1; i >= 0; i--) weekKeys.push(weekOf(now - i * 7 * DAY));
  const since = Date.parse(`${weekKeys[0]}T00:00:00Z`) - KST;

  const tooSmall = studentList.length < MIN_GROUP;
  const series: Week[] = weekKeys.map((week) => ({ week, active: 0, opens: 0, activeDays: 0, added: 0, reviewed: 0, simRight: 0, simWrong: 0 }));
  const everActive = new Set<string>();

  if (!tooSmall && studentList.length > 0) {
    const refs = studentList.flatMap((s) => weekKeys.map((w) => db().doc(`usageWeekly/${s}_${w}`)));
    for (let i = 0; i < refs.length; i += 300) {
      const docs = await db().getAll(...refs.slice(i, i + 300));
      for (const d of docs) {
        if (!d.exists) continue;
        const w = series[weekKeys.indexOf(String(d.get("week")))];
        if (!w) continue;
        const opens = Number(d.get("opens") ?? 0);
        const days = ((d.get("activeDays") as string[] | undefined) ?? []).length;
        if (opens > 0 || days > 0) {
          w.active++;
          everActive.add(String(d.get("uid")));
        }
        w.opens += opens;
        w.activeDays += days;
        w.added += Number(d.get("added") ?? 0);
        w.reviewed += Number(d.get("reviewed") ?? 0);
        w.simRight += Number(d.get("simRight") ?? 0);
        w.simWrong += Number(d.get("simWrong") ?? 0);
      }
    }
  }

  const sum = (k: keyof Omit<Week, "week">) => series.reduce((a, w) => a + w[k], 0);
  const activeWeeks = series.filter((w) => w.active > 0);
  const studentWeeks = activeWeeks.reduce((a, w) => a + w.active, 0);

  // 같은 유형 재오답률: 유사문제(같은 유형)를 풀어 틀린 비율. 처음 2주 vs 최근 2주.
  const withTries = series.filter((w) => w.simRight + w.simWrong > 0);
  const firstTwo = withTries.slice(0, 2);
  const lastTwo = withTries.length >= 4 ? withTries.slice(-2) : [];
  const part = (ws: Week[]) =>
    rate(
      ws.reduce((a, w) => a + w.simWrong, 0),
      ws.reduce((a, w) => a + w.simRight, 0),
    );

  // 숙제 제출률: 기간 안에 낸 숙제의 (제출 수) / (숙제 수 × 그 반 학생 수)
  let hwCount = 0;
  let hwExpected = 0;
  let hwSubmitted = 0;
  for (let i = 0; i < classes.length; i++) {
    const members = memberSnaps[i].docs.filter((m) => m.id !== uid).length;
    if (members === 0) continue;
    const hw = await classes[i].ref.collection("homework").where("createdAt", ">=", Timestamp.fromMillis(since)).get();
    for (const h of hw.docs) {
      const subs = await h.ref.collection("subs").count().get();
      hwCount++;
      hwExpected += members;
      hwSubmitted += Math.min(members, subs.data().count);
    }
  }

  // 설문: 반 학생 + 그 학생과 연결된 학부모 + 선생님 본인
  const parentSnaps = studentList.length
    ? await db().getAll(...studentList.map((s) => db().doc(`studentParents/${s}`)))
    : [];
  const parents = new Set<string>();
  for (const p of parentSnaps) for (const x of (p.get("parents") as string[] | undefined) ?? []) parents.add(x);
  const people = [...new Set([...studentList, ...parents, uid])];
  const surveyDocs = await db().getAll(...people.map((p) => db().doc(`surveys/${p}`)));
  const byRole: Record<string, { n: number; satisfaction: number; wantAgain: number; helped: number; helpedN: number }> = {};
  const quotes: { role: string; text: string; satisfaction: number; at: number }[] = [];
  for (const s of surveyDocs) {
    if (!s.exists) continue;
    const r = String(s.get("role") ?? "student");
    const b = (byRole[r] ??= { n: 0, satisfaction: 0, wantAgain: 0, helped: 0, helpedN: 0 });
    b.n++;
    b.satisfaction += Number(s.get("satisfaction") ?? 0);
    if (s.get("wantAgain") === true) b.wantAgain++;
    const h = s.get("helped");
    if (typeof h === "number") {
      b.helped += h;
      b.helpedN++;
    }
    if (s.get("quoteOk") === true && s.get("review")) {
      quotes.push({ role: r, text: String(s.get("review")), satisfaction: Number(s.get("satisfaction") ?? 0), at: Number(s.get("at") ?? 0) });
    }
  }
  const surveyCount = Object.values(byRole).reduce((a, b) => a + b.n, 0);
  // 학생이 적으면 설문도 숫자만 묶어서 보여 줘요 (후기는 이름이 없어서 그대로).
  const surveys = Object.entries(byRole).map(([r, b]) => ({
    role: r,
    count: b.n,
    satisfactionAvg: b.n ? Math.round((b.satisfaction / b.n) * 10) / 10 : null,
    wantAgainPct: b.n ? Math.round((b.wantAgain / b.n) * 100) : null,
    helpedAvg: b.helpedN ? Math.round((b.helped / b.helpedN) * 10) / 10 : null,
  }));
  quotes.sort((a, b) => b.at - a.at);

  return {
    weeks,
    since,
    classCount: classes.length,
    students: studentList.length,
    minGroup: MIN_GROUP,
    tooSmall,
    everActive: everActive.size,
    avgWeeklyActive: activeWeeks.length ? Math.round((studentWeeks / activeWeeks.length) * 10) / 10 : 0,
    opensPerStudentWeek: studentWeeks ? Math.round((sum("opens") / studentWeeks) * 10) / 10 : 0,
    daysPerStudentWeek: studentWeeks ? Math.round((sum("activeDays") / studentWeeks) * 10) / 10 : 0,
    added: sum("added"),
    reviewed: sum("reviewed"),
    simRight: sum("simRight"),
    simWrong: sum("simWrong"),
    repeatRateAll: rate(sum("simWrong"), sum("simRight")),
    repeatRateFirst: part(firstTwo),
    repeatRateLast: lastTwo.length ? part(lastTwo) : null,
    homework: { count: hwCount, expected: hwExpected, submitted: hwSubmitted, pct: hwExpected ? Math.round((hwSubmitted / hwExpected) * 100) : null },
    surveyCount,
    surveys: tooSmall && surveyCount < MIN_GROUP ? [] : surveys,
    quotes: quotes.slice(0, 30).map(({ role, text, satisfaction }) => ({ role, text, satisfaction })),
    series: tooSmall ? [] : series,
  };
}

// ───────────────────────── 함수 하나로 받기 ─────────────────────────

type Handler = (uid: string, data: Record<string, unknown>, lang: Lang) => Promise<unknown>;

const ACTIONS: Record<string, Handler> = {
  report: (uid, data) => report(uid, data),
  submitSurvey,
  mySurvey: (uid) => mySurvey(uid),
  deleteMine: (uid) => deleteMine(uid),
  classStats,
};

export const usage = onCall({ region: "asia-northeast3", memory: "256MiB" }, async (request) => {
  const data = (request.data ?? {}) as Record<string, unknown>;
  const lang = langOf(data.lang);
  const uid = request.auth?.uid;
  if (!uid) throw err("unauthenticated", "login", lang);
  const handler = ACTIONS[String(data.action)];
  if (!handler) throw err("invalid-argument", "badInput", lang);
  try {
    return await handler(uid, data, lang);
  } catch (e) {
    if (e instanceof HttpsError) throw e;
    console.error("usage", data.action, e);
    throw new HttpsError("internal", lang === "ko" ? "처리하지 못했어요." : "Something went wrong.");
  }
});
