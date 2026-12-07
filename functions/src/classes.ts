/**
 * 선생님 모드 (반) 서버 함수: classroom 하나에 action 으로 나눠요.
 *
 * 선생님: 반 만들기(6자리 코드) → 학생 목록 → 학생별 공유된 오답·복습 현황 → 코멘트.
 * 학생:   코드로 반 참여 → 오답마다 "선생님에게 공유"를 켜면 그 문제만 선생님이 봐요.
 *
 * 앱은 데이터베이스에 직접 접근하지 않아요(firestore.rules 는 모두 막혀 있어요).
 * 누가 무엇을 볼 수 있는지는 모두 여기서 확인해요.
 *
 * 저장 위치
 *   classes/{classId}                 반 이름, 과목(비면 모든 과목), 선생님 uid·이름, 코드
 *
 * 과목: 반마다 과목을 정하면(예: 영어반) 그 반 선생님은 학생이 공유한 오답 중
 *       과목이 맞는 문제만 봐요. 수학 오답은 수학 선생님에게, 영어 오답은 영어 선생님에게.
 *   classes/{classId}/members/{uid}   반에 들어온 학생 (이름)
 *   classCodes/{code}                 코드 → 반
 *   studentClasses/{uid}              학생이 들어간 반 목록
 *   shared/{uid}_{noteId}             학생이 공유한 오답 (글·정답·복습 상태·선생님 코멘트)
 *   sharedImages/{uid}_{noteId}       공유한 오답 사진 (작게 줄인 JPEG)
 */
import { randomInt } from "node:crypto";

import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

/** 선생님 한 명이 만들 수 있는 반 */
const MAX_CLASSES_PER_TEACHER = 20;
/** 한 반에 들어올 수 있는 학생 */
const MAX_STUDENTS_PER_CLASS = 100;
/** 학생 한 명이 들어갈 수 있는 반 */
const MAX_CLASSES_PER_STUDENT = 10;
/** 학생 한 명이 공유할 수 있는 오답 */
const MAX_SHARED_PER_STUDENT = 1000;
/** 하루에 틀린 코드를 넣을 수 있는 횟수 (코드 맞히기 막기) */
const MAX_WRONG_CODES_PER_DAY = 30;
/** 이 날짜보다 오래 복습하지 않은 공유 오답은 "오래 방치"로 보여요 */
const NEGLECT_DAYS = 14;
/** 공유 사진 최대 크기 (Firestore 문서 1MB 제한 안쪽) */
const MAX_IMAGE_BYTES = 700_000;
const MAX_COMMENTS_PER_NOTE = 50;

const db = () => getFirestore();

type Lang = "ko" | "en" | "ja" | "vi" | "id";
function langOf(v: unknown): Lang {
  return v === "en" || v === "ja" || v === "vi" || v === "id" ? v : "ko";
}

const M = {
  login: { ko: "로그인이 필요해요.", en: "Please sign in.", ja: "ログインが必要です。", vi: "Bạn cần đăng nhập.", id: "Silakan masuk terlebih dahulu." },
  badInput: { ko: "입력한 내용을 확인해 주세요.", en: "Please check what you entered.", ja: "入力内容を確認してください。", vi: "Vui lòng kiểm tra thông tin đã nhập.", id: "Periksa kembali isian Anda." },
  noSubjectClass: {
    ko: "이 과목을 맡은 선생님 반이 없어요. 과목이 같은 반에 먼저 들어가 주세요.",
    en: "None of your classes covers this subject. Join a class for this subject first.",
    ja: "この教科のクラスがありません。先にこの教科のクラスに参加してください。",
    vi: "Không có lớp nào của bạn dạy môn này. Hãy vào lớp của môn này trước.",
    id: "Tidak ada kelas Anda untuk mata pelajaran ini. Gabung dulu ke kelas mata pelajaran ini.",
  },
  noParentCode: {
    ko: "코드가 맞지 않거나 시간이 지났어요. 자녀 앱에서 새 코드를 만들어 주세요.",
    en: "The code is wrong or expired. Make a new code in your child's app.",
    ja: "コードが違うか期限切れです。お子さまのアプリで新しいコードを作ってください。",
    vi: "Mã sai hoặc đã hết hạn. Hãy tạo mã mới trong ứng dụng của con.",
    id: "Kode salah atau kedaluwarsa. Buat kode baru di aplikasi anak Anda.",
  },
  noCode: {
    ko: "그 코드의 반이 없어요. 6자리 숫자를 다시 확인해 주세요.",
    en: "No class has that code. Please check the 6 digits.",
    ja: "そのコードのクラスはありません。6桁の数字を確認してください。",
    vi: "Không có lớp nào với mã này. Vui lòng kiểm tra lại 6 chữ số.",
    id: "Tidak ada kelas dengan kode itu. Periksa lagi 6 angkanya.",
  },
  tooManyTries: {
    ko: "오늘은 코드를 너무 많이 틀렸어요. 내일 다시 해 주세요.",
    en: "Too many wrong codes today. Please try again tomorrow.",
    ja: "今日はコードの入力ミスが多すぎます。明日もう一度お試しください。",
    vi: "Hôm nay bạn đã nhập sai mã quá nhiều lần. Vui lòng thử lại vào ngày mai.",
    id: "Terlalu banyak kode salah hari ini. Coba lagi besok.",
  },
  classFull: { ko: "반이 꽉 찼어요.", en: "This class is full.", ja: "このクラスは満員です。", vi: "Lớp này đã đủ người.", id: "Kelas ini sudah penuh." },
  tooManyClasses: { ko: "반을 더 만들 수 없어요.", en: "You can't create more classes.", ja: "これ以上クラスを作れません。", vi: "Bạn không thể tạo thêm lớp.", id: "Anda tidak bisa membuat kelas lagi." },
  tooManyJoined: { ko: "더 많은 반에 들어갈 수 없어요.", en: "You can't join more classes.", ja: "これ以上クラスに参加できません。", vi: "Bạn không thể tham gia thêm lớp.", id: "Anda tidak bisa bergabung ke kelas lain lagi." },
  ownClass: { ko: "내가 만든 반에는 학생으로 들어갈 수 없어요.", en: "You can't join your own class as a student.", ja: "自分が作ったクラスには生徒として参加できません。", vi: "Bạn không thể tham gia lớp của chính mình với tư cách học sinh.", id: "Anda tidak bisa bergabung ke kelas sendiri sebagai siswa." },
  notFound: { ko: "찾을 수 없어요.", en: "Not found.", ja: "見つかりません。", vi: "Không tìm thấy.", id: "Tidak ditemukan." },
  notAllowed: { ko: "볼 수 있는 권한이 없어요.", en: "You don't have access.", ja: "アクセス権がありません。", vi: "Bạn không có quyền truy cập.", id: "Anda tidak punya akses." },
  joinFirst: { ko: "먼저 선생님 반에 들어가 주세요.", en: "Join your teacher's class first.", ja: "先に先生のクラスに参加してください。", vi: "Hãy tham gia lớp của giáo viên trước.", id: "Gabung dulu ke kelas guru Anda." },
  tooManyShared: { ko: "공유할 수 있는 문제 수를 넘었어요.", en: "You've reached the sharing limit.", ja: "共有できる問題数の上限です。", vi: "Bạn đã đạt giới hạn chia sẻ.", id: "Batas berbagi sudah tercapai." },
  photoTooBig: { ko: "사진이 너무 커요.", en: "The photo is too large.", ja: "写真が大きすぎます。", vi: "Ảnh quá lớn.", id: "Foto terlalu besar." },
  tooManyComments: { ko: "이 문제에는 코멘트를 더 달 수 없어요.", en: "No more comments can be added to this problem.", ja: "この問題にはこれ以上コメントできません。", vi: "Không thể thêm bình luận cho bài này nữa.", id: "Tidak bisa menambah komentar lagi pada soal ini." },
} satisfies Record<string, Record<Lang, string>>;

function err(code: "unauthenticated" | "invalid-argument" | "not-found" | "permission-denied" | "resource-exhausted" | "failed-precondition", key: keyof typeof M, lang: Lang): HttpsError {
  return new HttpsError(code, M[key][lang]);
}

function text(v: unknown, max: number): string {
  return typeof v === "string" ? v.trim().slice(0, max) : "";
}

function optText(v: unknown, max: number): string | null {
  const t = text(v, max);
  return t ? t : null;
}

function ms(v: unknown): number | null {
  if (v && typeof (v as { toMillis?: unknown }).toMillis === "function") {
    return (v as { toMillis: () => number }).toMillis();
  }
  return null;
}

function today(): string {
  return new Date(Date.now() + 9 * 3600_000).toISOString().slice(0, 10);
}

/** 6자리 숫자 코드 (000000 은 안 써요). 이미 있는 코드면 다시 뽑아요. */
async function newCode(): Promise<string> {
  for (let i = 0; i < 20; i++) {
    const code = String(randomInt(100000, 1000000));
    const snap = await db().doc(`classCodes/${code}`).get();
    if (!snap.exists) return code;
  }
  throw new HttpsError("unavailable", "code");
}

type ClassDoc = { name: string; subject?: string; teacherUid: string; teacherName: string; code: string };

/** 과목 이름 비교용: 띄어쓰기·대소문자 무시 */
function norm(v: unknown): string {
  return typeof v === "string" ? v.replace(/\s+/g, "").toLowerCase() : "";
}

/**
 * 이 반(과목)의 선생님이 이 오답을 볼 수 있는지.
 * 반 과목이 비어 있으면 모든 과목. 아니면 오답 과목과 같아야 해요
 * ("수학"반은 "수학", "수학Ⅰ" 오답도 봐요). 과목이 아직 없는(정리 전) 오답은 모든 과목 반만 봐요.
 */
/** 선생님이 이 오답을 볼 수 있는지: 학생이 선생님에게 공유했고(학부모용으로만 올린 건 제외) 과목이 맞을 때. */
function teacherSees(classSubject: unknown, doc: FirebaseFirestore.DocumentSnapshot): boolean {
  return doc.get("toTeacher") !== false && subjectMatches(classSubject, doc.get("subject"));
}

function subjectMatches(classSubject: unknown, noteSubject: unknown): boolean {
  const c = norm(classSubject);
  if (!c) return true;
  const n = norm(noteSubject);
  if (!n) return false;
  return n.includes(c) || c.includes(n);
}

async function getClass(classId: unknown, lang: Lang): Promise<{ id: string; data: ClassDoc }> {
  const id = text(classId, 64);
  if (!id || id.includes("/")) throw err("invalid-argument", "badInput", lang);
  const snap = await db().doc(`classes/${id}`).get();
  if (!snap.exists) throw err("not-found", "notFound", lang);
  return { id, data: snap.data() as ClassDoc };
}

/** 선생님 본인 반인지, 그 학생이 반에 있는지 확인해요. */
async function teacherOfStudent(uid: string, classId: unknown, studentUid: unknown, lang: Lang) {
  const cls = await getClass(classId, lang);
  if (cls.data.teacherUid !== uid) throw err("permission-denied", "notAllowed", lang);
  const sid = text(studentUid, 128);
  if (!sid || sid.includes("/")) throw err("invalid-argument", "badInput", lang);
  const member = await db().doc(`classes/${cls.id}/members/${sid}`).get();
  if (!member.exists) throw err("permission-denied", "notAllowed", lang);
  return { cls, studentUid: sid, studentName: String(member.get("name") ?? "") };
}

function sharedId(studentUid: string, noteId: unknown, lang: Lang): string {
  const n = text(noteId, 64);
  if (!n || !/^[A-Za-z0-9_-]+$/.test(n)) throw err("invalid-argument", "badInput", lang);
  return `${studentUid}_${n}`;
}

type Comment = { id: string; text: string; teacherName: string; teacherUid: string; at: number };

/** 앱에 보낼 코멘트 (선생님 uid는 빼요). */
function commentsOut(v: unknown) {
  return ((Array.isArray(v) ? v : []) as Comment[]).map(({ id, text, teacherName, at }) => ({ id, text, teacherName, at }));
}

/** 공유 오답이 "복습 완료"인지, "오래 방치"인지 */
function status(d: FirebaseFirestore.DocumentData): { reviewed: boolean; neglected: boolean } {
  const reviewed = d.reviewed === true;
  const created = typeof d.createdAt === "number" ? d.createdAt : 0;
  const neglected = !reviewed && created > 0 && Date.now() - created > NEGLECT_DAYS * 86400_000;
  return { reviewed, neglected };
}

function noteOut(id: string, d: FirebaseFirestore.DocumentData) {
  return {
    id,
    noteId: d.noteId,
    level: d.level ?? null,
    subject: d.subject ?? null,
    unit: d.unit ?? null,
    stem: d.stem ?? null,
    choices: Array.isArray(d.choices) ? d.choices : [],
    answer: d.answer ?? null,
    explanation: d.explanation ?? null,
    ocrText: d.ocrText ?? "",
    hasImage: d.hasImage === true,
    createdAt: d.createdAt ?? null,
    sharedAt: ms(d.sharedAt),
    reviewedAt: d.reviewedAt ?? null,
    similarTotal: d.similarTotal ?? 0,
    similarCorrect: d.similarCorrect ?? 0,
    comments: commentsOut(d.comments),
    ...status(d),
  };
}

// ───────────────────────── 선생님 ─────────────────────────

async function createClass(uid: string, data: Record<string, unknown>, lang: Lang) {
  const name = text(data.name, 40);
  const teacherName = text(data.teacherName, 30);
  const subject = text(data.subject, 30);
  if (!name || !teacherName) throw err("invalid-argument", "badInput", lang);
  const mine = await db().collection("classes").where("teacherUid", "==", uid).count().get();
  if (mine.data().count >= MAX_CLASSES_PER_TEACHER) throw err("resource-exhausted", "tooManyClasses", lang);
  const code = await newCode();
  const ref = db().collection("classes").doc();
  await db().runTransaction(async (tx) => {
    const codeRef = db().doc(`classCodes/${code}`);
    if ((await tx.get(codeRef)).exists) throw new HttpsError("aborted", "code");
    tx.set(codeRef, { classId: ref.id });
    tx.set(ref, { name, subject, teacherName, teacherUid: uid, code, createdAt: FieldValue.serverTimestamp(), studentCount: 0 });
  });
  return { id: ref.id, name, subject, teacherName, code, studentCount: 0 };
}

async function teacherClasses(uid: string) {
  const snap = await db().collection("classes").where("teacherUid", "==", uid).get();
  return {
    classes: snap.docs
      .map((d) => ({
        id: d.id,
        name: d.get("name"),
        subject: d.get("subject") ?? "",
        teacherName: d.get("teacherName"),
        code: d.get("code"),
        studentCount: d.get("studentCount") ?? 0,
        createdAt: ms(d.get("createdAt")) ?? 0,
      }))
      .sort((a, b) => a.createdAt - b.createdAt),
  };
}

async function deleteClass(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await getClass(data.classId, lang);
  if (cls.data.teacherUid !== uid) throw err("permission-denied", "notAllowed", lang);
  const members = await db().collection(`classes/${cls.id}/members`).get();
  const batch = db().batch();
  for (const m of members.docs) {
    batch.delete(m.ref);
    batch.set(db().doc(`studentClasses/${m.id}`), { classIds: FieldValue.arrayRemove(cls.id) }, { merge: true });
  }
  batch.delete(db().doc(`classCodes/${cls.data.code}`));
  batch.delete(db().doc(`classes/${cls.id}`));
  await batch.commit();
  return { ok: true };
}

async function classStudents(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await getClass(data.classId, lang);
  if (cls.data.teacherUid !== uid) throw err("permission-denied", "notAllowed", lang);
  const members = await db().collection(`classes/${cls.id}/members`).get();
  const students = await Promise.all(
    members.docs.map(async (m) => {
      const notes = await db().collection("shared").where("studentUid", "==", m.id).get();
      let reviewed = 0;
      let neglected = 0;
      let lastSharedAt = 0;
      let shared = 0;
      for (const n of notes.docs) {
        if (!teacherSees(cls.data.subject, n)) continue;
        shared++;
        const s = status(n.data());
        if (s.reviewed) reviewed++;
        if (s.neglected) neglected++;
        lastSharedAt = Math.max(lastSharedAt, ms(n.get("sharedAt")) ?? 0);
      }
      return {
        uid: m.id,
        name: m.get("name") ?? "",
        joinedAt: ms(m.get("joinedAt")),
        shared,
        reviewed,
        neglected,
        lastSharedAt: lastSharedAt || null,
      };
    }),
  );
  students.sort((a, b) => String(a.name).localeCompare(String(b.name), "ko"));
  return {
    class: { id: cls.id, name: cls.data.name, subject: cls.data.subject ?? "", teacherName: cls.data.teacherName, code: cls.data.code, studentCount: students.length },
    students,
  };
}

async function studentNotes(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, studentUid, studentName } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  const snap = await db().collection("shared").where("studentUid", "==", studentUid).get();
  const notes = snap.docs
    .filter((d) => teacherSees(cls.data.subject, d))
    .map((d) => noteOut(d.id, d.data()));
  notes.sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0));
  return { studentName, notes };
}

async function noteImage(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, studentUid } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  const id = sharedId(studentUid, data.noteId, lang);
  const note = await db().doc(`shared/${id}`).get();
  if (!note.exists || !teacherSees(cls.data.subject, note)) {
    throw err("permission-denied", "notAllowed", lang);
  }
  const snap = await db().doc(`sharedImages/${id}`).get();
  const bytes = snap.get("jpeg") as Buffer | undefined;
  return { imageBase64: bytes ? Buffer.from(bytes).toString("base64") : null };
}

async function addComment(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, studentUid } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  const body = text(data.text, 500);
  if (!body) throw err("invalid-argument", "badInput", lang);
  const ref = db().doc(`shared/${sharedId(studentUid, data.noteId, lang)}`);
  const comment: Comment = {
    id: db().collection("_").doc().id,
    text: body,
    teacherName: cls.data.teacherName,
    teacherUid: uid,
    at: Date.now(),
  };
  await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw err("not-found", "notFound", lang);
    if (!teacherSees(cls.data.subject, snap)) throw err("permission-denied", "notAllowed", lang);
    const list = (snap.get("comments") as Comment[] | undefined) ?? [];
    if (list.length >= MAX_COMMENTS_PER_NOTE) throw err("resource-exhausted", "tooManyComments", lang);
    tx.update(ref, { comments: [...list, comment], lastCommentAt: comment.at });
  });
  return { comment: commentsOut([comment])[0] };
}

async function deleteComment(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { studentUid } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  const ref = db().doc(`shared/${sharedId(studentUid, data.noteId, lang)}`);
  const commentId = text(data.commentId, 64);
  await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw err("not-found", "notFound", lang);
    const list = (snap.get("comments") as Comment[] | undefined) ?? [];
    tx.update(ref, { comments: list.filter((c) => !(c.id === commentId && c.teacherUid === uid)) });
  });
  return { ok: true };
}

async function removeStudent(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, studentUid } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  await leave(cls.id, studentUid);
  return { ok: true };
}

// ───────────────────────── 학생 ─────────────────────────

async function joinClass(uid: string, data: Record<string, unknown>, lang: Lang) {
  const code = text(data.code, 6);
  const name = text(data.studentName, 30);
  if (!/^\d{6}$/.test(code) || !name) throw err("invalid-argument", "badInput", lang);

  // 틀린 코드를 너무 많이 넣으면 막아요 (남의 반 코드 맞히기 방지).
  const triesRef = db().doc(`joinTries/${uid}`);
  const tries = await triesRef.get();
  const wrongToday = tries.get("day") === today() ? Number(tries.get("wrong") ?? 0) : 0;
  if (wrongToday >= MAX_WRONG_CODES_PER_DAY) throw err("resource-exhausted", "tooManyTries", lang);

  const codeSnap = await db().doc(`classCodes/${code}`).get();
  if (!codeSnap.exists) {
    await triesRef.set({ day: today(), wrong: wrongToday + 1 });
    throw err("not-found", "noCode", lang);
  }
  const classId = String(codeSnap.get("classId"));
  const classRef = db().doc(`classes/${classId}`);
  const memberRef = db().doc(`classes/${classId}/members/${uid}`);
  const mineRef = db().doc(`studentClasses/${uid}`);

  const cls = await db().runTransaction(async (tx) => {
    const [c, member, mine] = await Promise.all([tx.get(classRef), tx.get(memberRef), tx.get(mineRef)]);
    if (!c.exists) throw err("not-found", "noCode", lang);
    const d = c.data() as ClassDoc & { studentCount?: number };
    // 한 폰에서 선생님·학생을 번갈아 해 볼 수 있게, 내가 만든 반에도 들어갈 수 있어요.
    const joined = ((mine.get("classIds") as string[] | undefined) ?? []).filter((x) => x !== classId);
    if (member.exists) {
      tx.update(memberRef, { name });
    } else {
      if ((d.studentCount ?? 0) >= MAX_STUDENTS_PER_CLASS) throw err("resource-exhausted", "classFull", lang);
      if (joined.length >= MAX_CLASSES_PER_STUDENT) throw err("resource-exhausted", "tooManyJoined", lang);
      tx.set(memberRef, { name, joinedAt: FieldValue.serverTimestamp() });
      tx.update(classRef, { studentCount: FieldValue.increment(1) });
    }
    tx.set(mineRef, { classIds: [...joined, classId] }, { merge: true });
    return d;
  });
  return { class: { id: classId, name: cls.name, subject: cls.subject ?? "", teacherName: cls.teacherName } };
}

/** 반에서 나가요 (학생이 나가기 / 선생님이 내보내기 같은 동작). */
async function leave(classId: string, studentUid: string) {
  const memberRef = db().doc(`classes/${classId}/members/${studentUid}`);
  await db().runTransaction(async (tx) => {
    const m = await tx.get(memberRef);
    if (m.exists) {
      tx.delete(memberRef);
      tx.update(db().doc(`classes/${classId}`), { studentCount: FieldValue.increment(-1) });
    }
    tx.set(db().doc(`studentClasses/${studentUid}`), { classIds: FieldValue.arrayRemove(classId) }, { merge: true });
  });
}

async function leaveClass(uid: string, data: Record<string, unknown>, lang: Lang) {
  const id = text(data.classId, 64);
  if (!id || id.includes("/")) throw err("invalid-argument", "badInput", lang);
  const exists = (await db().doc(`classes/${id}`).get()).exists;
  if (exists) {
    await leave(id, uid);
  } else {
    await db().doc(`studentClasses/${uid}`).set({ classIds: FieldValue.arrayRemove(id) }, { merge: true });
  }
  return { ok: true };
}

async function myClassIds(uid: string): Promise<string[]> {
  const snap = await db().doc(`studentClasses/${uid}`).get();
  return (snap.get("classIds") as string[] | undefined) ?? [];
}

async function myClassList(uid: string) {
  const ids = await myClassIds(uid);
  const snaps = ids.length ? await db().getAll(...ids.map((id) => db().doc(`classes/${id}`))) : [];
  return snaps
    .filter((s) => s.exists)
    .map((s) => ({ id: s.id, name: String(s.get("name") ?? ""), subject: String(s.get("subject") ?? ""), teacherName: String(s.get("teacherName") ?? "") }));
}

async function myClasses(uid: string) {
  return { classes: await myClassList(uid) };
}

async function shareNote(uid: string, data: Record<string, unknown>, lang: Lang) {
  // toTeacher=false 는 학부모에게만 보이는 오답 (학부모와 연결된 학생은 모든 오답을 올려요).
  const toTeacher = data.toTeacher !== false;
  const classes = await myClassList(uid);
  if (toTeacher && classes.length === 0) throw err("failed-precondition", "joinFirst", lang);
  if (!toTeacher && (await myParentUids(uid)).length === 0) throw err("failed-precondition", "joinFirst", lang);
  // 이 오답을 볼 선생님 = 과목이 맞는 반의 선생님만.
  const to = toTeacher ? classes.filter((c) => subjectMatches(c.subject, data.subject)) : [];
  // 학생이 직접 [선생님에게 공유]를 눌렀는데 받을 선생님이 없으면 알려 줘요.
  if (toTeacher && data.initial === true && to.length === 0) throw err("failed-precondition", "noSubjectClass", lang);
  const id = sharedId(uid, data.noteId, lang);
  const ref = db().doc(`shared/${id}`);
  const existing = await ref.get();
  if (!existing.exists) {
    const count = await db().collection("shared").where("studentUid", "==", uid).count().get();
    if (count.data().count >= MAX_SHARED_PER_STUDENT) throw err("resource-exhausted", "tooManyShared", lang);
  }

  const choices = Array.isArray(data.choices)
    ? data.choices.slice(0, 10).map((c) => text(c, 500))
    : [];
  const reviewed = data.reviewed === true;
  const fields: Record<string, unknown> = {
    studentUid: uid,
    toTeacher,
    noteId: text(data.noteId, 64),
    level: optText(data.level, 40),
    subject: optText(data.subject, 40),
    unit: optText(data.unit, 80),
    stem: optText(data.stem, 4000),
    choices,
    answer: optText(data.answer, 500),
    explanation: optText(data.explanation, 6000),
    ocrText: text(data.ocrText, 4000),
    createdAt: typeof data.createdAt === "number" ? data.createdAt : Date.now(),
    reviewed,
    reviewedAt: reviewed && typeof data.reviewedAt === "number" ? data.reviewedAt : null,
    similarTotal: typeof data.similarTotal === "number" ? Math.max(0, Math.min(10, data.similarTotal)) : 0,
    similarCorrect: typeof data.similarCorrect === "number" ? Math.max(0, Math.min(10, data.similarCorrect)) : 0,
    updatedAt: FieldValue.serverTimestamp(),
  };
  if (!existing.exists) fields.sharedAt = FieldValue.serverTimestamp();

  // 사진은 처음 공유할 때만 보내요 (그 뒤에는 글·복습 상태만 바뀌어요).
  if (typeof data.imageBase64 === "string" && data.imageBase64) {
    const bytes = Buffer.from(data.imageBase64, "base64");
    if (bytes.length > MAX_IMAGE_BYTES) throw err("invalid-argument", "photoTooBig", lang);
    await db().doc(`sharedImages/${id}`).set({ jpeg: bytes, studentUid: uid });
    fields.hasImage = true;
  }
  await ref.set(fields, { merge: true });
  return { ok: true, to };
}

async function unshareNote(uid: string, data: Record<string, unknown>, lang: Lang) {
  const id = sharedId(uid, data.noteId, lang);
  await Promise.all([db().doc(`shared/${id}`).delete(), db().doc(`sharedImages/${id}`).delete()]);
  return { ok: true };
}

/** 학생: 내가 공유한 문제들과 선생님 코멘트 */
async function myShared(uid: string) {
  const snap = await db().collection("shared").where("studentUid", "==", uid).get();
  const notes: Record<string, { comments: ReturnType<typeof commentsOut>; hasImage: boolean; toTeacher: boolean }> = {};
  for (const d of snap.docs) {
    notes[String(d.get("noteId"))] = {
      comments: commentsOut(d.get("comments")),
      hasImage: d.get("hasImage") === true,
      toTeacher: d.get("toTeacher") !== false,
    };
  }
  return { notes };
}

// ───────────────────────── 학부모 ─────────────────────────
//
// 학생 앱에서 [부모님 연결 코드]를 만들면(6자리, 24시간), 학부모 앱에서 그 코드를 넣어 자녀와 연결해요.
// 연결된 학생 앱은 모든 오답(글·정답·복습 상태·사진)을 올리고, 학부모는 읽기만 해요.
//   parentCodes/{code}            코드 → 학생 (24시간)
//   studentParents/{studentUid}   연결된 학부모 uid 목록
//   parentLinks/{parentUid}       연결된 자녀 { uid: 이름 }

const PARENT_CODE_HOURS = 24;
const MAX_CHILDREN = 10;
const MAX_PARENTS = 4;

async function myParentUids(uid: string): Promise<string[]> {
  const snap = await db().doc(`studentParents/${uid}`).get();
  return (snap.get("parents") as string[] | undefined) ?? [];
}

async function createParentCode(uid: string, _data: Record<string, unknown>, lang: Lang) {
  if ((await myParentUids(uid)).length >= MAX_PARENTS) throw err("resource-exhausted", "tooManyJoined", lang);
  const expiresAt = Date.now() + PARENT_CODE_HOURS * 3600_000;
  for (let i = 0; i < 20; i++) {
    const code = String(randomInt(100000, 1000000));
    const ref = db().doc(`parentCodes/${code}`);
    const ok = await db().runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (snap.exists && Number(snap.get("expiresAt") ?? 0) > Date.now()) return false;
      tx.set(ref, { studentUid: uid, expiresAt });
      return true;
    });
    if (ok) return { code, expiresAt };
  }
  throw new HttpsError("unavailable", "code");
}

async function myParents(uid: string) {
  return { count: (await myParentUids(uid)).length };
}

/** 학생: 학부모 연결을 모두 끊어요. 학부모용으로만 올린 오답도 지워요. */
async function unlinkParents(uid: string) {
  const parents = await myParentUids(uid);
  const batch = db().batch();
  for (const p of parents) {
    batch.set(db().doc(`parentLinks/${p}`), { children: { [uid]: FieldValue.delete() } }, { merge: true });
  }
  batch.set(db().doc(`studentParents/${uid}`), { parents: [] }, { merge: true });
  await batch.commit();
  const own = await db().collection("shared").where("studentUid", "==", uid).get();
  await Promise.all(
    own.docs
      .filter((d) => d.get("toTeacher") === false)
      .flatMap((d) => [d.ref.delete(), db().doc(`sharedImages/${d.id}`).delete()]),
  );
  return { ok: true };
}

async function linkChild(uid: string, data: Record<string, unknown>, lang: Lang) {
  const code = text(data.code, 6);
  const name = text(data.childName, 30);
  if (!/^\d{6}$/.test(code) || !name) throw err("invalid-argument", "badInput", lang);

  const triesRef = db().doc(`joinTries/${uid}`);
  const tries = await triesRef.get();
  const wrongToday = tries.get("day") === today() ? Number(tries.get("wrong") ?? 0) : 0;
  if (wrongToday >= MAX_WRONG_CODES_PER_DAY) throw err("resource-exhausted", "tooManyTries", lang);

  const codeRef = db().doc(`parentCodes/${code}`);
  const snap = await codeRef.get();
  if (!snap.exists || Number(snap.get("expiresAt") ?? 0) < Date.now()) {
    await triesRef.set({ day: today(), wrong: wrongToday + 1 });
    throw err("not-found", "noParentCode", lang);
  }
  const childUid = String(snap.get("studentUid"));
  // 한 폰에서 학생·학부모를 번갈아 해 볼 수 있게, 내 코드로도 연결돼요.
  const linkRef = db().doc(`parentLinks/${uid}`);
  const parentsRef = db().doc(`studentParents/${childUid}`);
  await db().runTransaction(async (tx) => {
    const [link, parents] = await Promise.all([tx.get(linkRef), tx.get(parentsRef)]);
    const children = (link.get("children") as Record<string, string> | undefined) ?? {};
    if (!(childUid in children) && Object.keys(children).length >= MAX_CHILDREN) {
      throw err("resource-exhausted", "tooManyJoined", lang);
    }
    const list = ((parents.get("parents") as string[] | undefined) ?? []).filter((p) => p !== uid);
    tx.set(linkRef, { children: { [childUid]: name } }, { merge: true });
    tx.set(parentsRef, { parents: [...list, uid] }, { merge: true });
    tx.delete(codeRef); // 코드는 한 번만 써요
  });
  return { child: { uid: childUid, name } };
}

async function childrenOf(uid: string): Promise<Record<string, string>> {
  const snap = await db().doc(`parentLinks/${uid}`).get();
  return (snap.get("children") as Record<string, string> | undefined) ?? {};
}

/** 학부모가 이 자녀와 연결되어 있는지 (양쪽 모두 확인). */
async function parentOf(uid: string, childUid: unknown, lang: Lang): Promise<{ childUid: string; name: string }> {
  const cid = text(childUid, 128);
  if (!cid || cid.includes("/")) throw err("invalid-argument", "badInput", lang);
  const [children, parents] = await Promise.all([childrenOf(uid), myParentUids(cid)]);
  if (!(cid in children) || !parents.includes(uid)) throw err("permission-denied", "notAllowed", lang);
  return { childUid: cid, name: children[cid] };
}

async function myChildren(uid: string) {
  const children = await childrenOf(uid);
  const weekAgo = Date.now() - 7 * 86400_000;
  const list = await Promise.all(
    Object.entries(children).map(async ([cid, name]) => {
      const linked = (await myParentUids(cid)).includes(uid);
      if (!linked) return null;
      const notes = await db().collection("shared").where("studentUid", "==", cid).get();
      let reviewed = 0;
      let neglected = 0;
      let thisWeek = 0;
      let reviewedThisWeek = 0;
      // 첫 화면 그래프: 최근 7일 하루하루 오답 수 (6일 전 → 오늘)
      const days = [0, 0, 0, 0, 0, 0, 0];
      const today = startOfDay(Date.now());
      for (const n of notes.docs) {
        const s = status(n.data());
        if (s.reviewed) reviewed++;
        if (s.neglected) neglected++;
        const created = Number(n.get("createdAt") ?? 0);
        if (created > weekAgo) thisWeek++;
        if (s.reviewed && Number(n.get("reviewedAt") ?? 0) > weekAgo) reviewedThisWeek++;
        const ago = Math.floor((today - startOfDay(created)) / 86400_000);
        if (created > 0 && ago >= 0 && ago < 7) days[6 - ago]++;
      }
      const hw = await homeworkRate(cid);
      return { uid: cid, name, total: notes.size, reviewed, neglected, thisWeek, reviewedThisWeek, days, ...hw };
    }),
  );
  return { children: list.filter((c) => c !== null) };
}

/** 한국 시간 기준 그날 0시 (ms). */
function startOfDay(at: number): number {
  const kst = 9 * 3600_000;
  return Math.floor((at + kst) / 86400_000) * 86400_000 - kst;
}

/** 학생의 최근 30일 숙제 중 몇 개를 냈는지 (마감이 지났거나 이미 낸 숙제만 셈). */
async function homeworkRate(studentUid: string): Promise<{ hwTotal: number; hwSubmitted: number }> {
  const since = Date.now() - 30 * 86400_000;
  const classes = await myClassList(studentUid);
  let hwTotal = 0;
  let hwSubmitted = 0;
  await Promise.all(
    classes.map(async (c) => {
      const hw = await db().collection(`classes/${c.id}/homework`).get();
      await Promise.all(
        hw.docs.map(async (d) => {
          const created = ms(d.get("createdAt")) ?? 0;
          if (created < since) return;
          const due = d.get("dueAt") as number | null;
          const sub = await d.ref.collection("subs").doc(studentUid).get();
          if (sub.exists) {
            hwTotal++;
            hwSubmitted++;
          } else if (due != null && due < Date.now()) {
            hwTotal++;
          }
        }),
      );
    }),
  );
  return { hwTotal, hwSubmitted };
}

/** 선생님 첫 화면 "오늘 챙길 학생": 오래 방치한 오답이 있거나, 마감 지난 숙제(최근 14일)를 안 낸 학생. */
async function teacherToday(uid: string) {
  const classes = await db().collection("classes").where("teacherUid", "==", uid).get();
  const since = Date.now() - 14 * 86400_000;
  const out = (
    await Promise.all(
      classes.docs.map(async (c) => {
        const [members, hw] = await Promise.all([
          db().collection(`classes/${c.id}/members`).get(),
          db().collection(`classes/${c.id}/homework`).get(),
        ]);
        const overdue = hw.docs.filter((d) => {
          const due = d.get("dueAt") as number | null;
          return due != null && due < Date.now() && due > since;
        });
        const subs = await Promise.all(overdue.map((d) => d.ref.collection("subs").get()));
        const submitted = subs.map((s) => new Set(s.docs.map((x) => x.id)));
        return Promise.all(
          members.docs.map(async (m) => {
            const notes = await db().collection("shared").where("studentUid", "==", m.id).get();
            let neglected = 0;
            for (const n of notes.docs) {
              if (teacherSees(c.get("subject"), n) && status(n.data()).neglected) neglected++;
            }
            const missing = submitted.filter((set) => !set.has(m.id)).length;
            return {
              classId: c.id,
              className: String(c.get("name") ?? ""),
              uid: m.id,
              name: String(m.get("name") ?? ""),
              neglected,
              missing,
            };
          }),
        );
      }),
    )
  )
    .flat()
    .filter((s) => s.neglected > 0 || s.missing > 0);
  out.sort((a, b) => b.missing * 3 + b.neglected - (a.missing * 3 + a.neglected));
  return { students: out.slice(0, 30) };
}

async function childNotes(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { childUid, name } = await parentOf(uid, data.childUid, lang);
  const snap = await db().collection("shared").where("studentUid", "==", childUid).get();
  const notes = snap.docs.map((d) => noteOut(d.id, d.data()));
  notes.sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0));
  return { name, notes };
}

async function childNoteImage(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { childUid } = await parentOf(uid, data.childUid, lang);
  const snap = await db().doc(`sharedImages/${sharedId(childUid, data.noteId, lang)}`).get();
  const bytes = snap.get("jpeg") as Buffer | undefined;
  return { imageBase64: bytes ? Buffer.from(bytes).toString("base64") : null };
}

async function unlinkChild(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cid = text(data.childUid, 128);
  if (!cid || cid.includes("/")) throw err("invalid-argument", "badInput", lang);
  const batch = db().batch();
  batch.set(db().doc(`parentLinks/${uid}`), { children: { [cid]: FieldValue.delete() } }, { merge: true });
  batch.set(db().doc(`studentParents/${cid}`), { parents: FieldValue.arrayRemove(uid) }, { merge: true });
  await batch.commit();
  return { ok: true };
}

// ───────────────────────── 숙제 ─────────────────────────
//
// 선생님이 반에 숙제를 내고(제목·내용·마감일), 학생은 사진(최대 3장)으로 제출(인증)해요.
//   classes/{classId}/homework/{hwId}                 숙제
//   classes/{classId}/homework/{hwId}/subs/{uid}      학생 제출 (시각, 사진 수, 선생님 확인)
//   hwImages/{classId}_{hwId}_{uid}_{n}               제출 사진 (작게 줄인 JPEG)

const MAX_HW_PHOTOS = 3;
const MAX_HOMEWORK_PER_CLASS = 300;

function hwIdOf(v: unknown, lang: Lang): string {
  const id = text(v, 64);
  if (!id || !/^[A-Za-z0-9_-]+$/.test(id)) throw err("invalid-argument", "badInput", lang);
  return id;
}

async function teacherClass(uid: string, classId: unknown, lang: Lang) {
  const cls = await getClass(classId, lang);
  if (cls.data.teacherUid !== uid) throw err("permission-denied", "notAllowed", lang);
  return cls;
}

async function memberClass(uid: string, classId: unknown, lang: Lang) {
  const cls = await getClass(classId, lang);
  const m = await db().doc(`classes/${cls.id}/members/${uid}`).get();
  if (!m.exists) throw err("permission-denied", "notAllowed", lang);
  return { cls, name: String(m.get("name") ?? "") };
}

function hwOut(d: FirebaseFirestore.DocumentSnapshot) {
  return {
    id: d.id,
    title: d.get("title") ?? "",
    body: d.get("body") ?? "",
    dueAt: d.get("dueAt") ?? null,
    createdAt: ms(d.get("createdAt")),
  };
}

async function addHomework(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await teacherClass(uid, data.classId, lang);
  const title = text(data.title, 80);
  const body = text(data.body, 2000);
  const dueAt = typeof data.dueAt === "number" ? data.dueAt : null;
  if (!title) throw err("invalid-argument", "badInput", lang);
  const col = db().collection(`classes/${cls.id}/homework`);
  if ((await col.count().get()).data().count >= MAX_HOMEWORK_PER_CLASS) {
    throw err("resource-exhausted", "tooManyClasses", lang);
  }
  const ref = await col.add({ title, body, dueAt, createdAt: FieldValue.serverTimestamp() });
  return { homework: { id: ref.id, title, body, dueAt, createdAt: Date.now() } };
}

async function deleteHomework(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await teacherClass(uid, data.classId, lang);
  const hwId = hwIdOf(data.hwId, lang);
  const subs = await db().collection(`classes/${cls.id}/homework/${hwId}/subs`).get();
  const batch = db().batch();
  for (const s of subs.docs) {
    for (let i = 0; i < MAX_HW_PHOTOS; i++) batch.delete(db().doc(`hwImages/${cls.id}_${hwId}_${s.id}_${i}`));
    batch.delete(s.ref);
  }
  batch.delete(db().doc(`classes/${cls.id}/homework/${hwId}`));
  await batch.commit();
  return { ok: true };
}

/** 선생님: 반 숙제 목록 + 몇 명이 냈는지 */
async function classHomework(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await teacherClass(uid, data.classId, lang);
  const snap = await db().collection(`classes/${cls.id}/homework`).get();
  const students = (await db().collection(`classes/${cls.id}/members`).count().get()).data().count;
  const list = await Promise.all(
    snap.docs.map(async (d) => {
      const subs = await d.ref.collection("subs").count().get();
      return { ...hwOut(d), submitted: subs.data().count, students };
    }),
  );
  list.sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0));
  return { homework: list };
}

/** 선생님: 숙제 하나의 학생별 제출 현황 */
async function homeworkSubs(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await teacherClass(uid, data.classId, lang);
  const hwId = hwIdOf(data.hwId, lang);
  const hw = await db().doc(`classes/${cls.id}/homework/${hwId}`).get();
  if (!hw.exists) throw err("not-found", "notFound", lang);
  const [members, subs] = await Promise.all([
    db().collection(`classes/${cls.id}/members`).get(),
    db().collection(`classes/${cls.id}/homework/${hwId}/subs`).get(),
  ]);
  const byUid = new Map(subs.docs.map((s) => [s.id, s]));
  const dueAt = hw.get("dueAt") as number | null;
  const students = members.docs.map((m) => {
    const s = byUid.get(m.id);
    const at = s ? Number(s.get("at") ?? 0) : null;
    return {
      uid: m.id,
      name: m.get("name") ?? "",
      submittedAt: at,
      photos: s ? Number(s.get("photos") ?? 0) : 0,
      late: at != null && dueAt != null && at > dueAt,
      checked: s?.get("checked") === true,
    };
  });
  students.sort((a, b) => String(a.name).localeCompare(String(b.name), "ko"));
  return { homework: hwOut(hw), students };
}

/** 제출 사진 한 장 (선생님 또는 낸 학생 본인) */
async function homeworkImage(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await getClass(data.classId, lang);
  const hwId = hwIdOf(data.hwId, lang);
  const sid = text(data.studentUid, 128) || uid;
  if (sid.includes("/")) throw err("invalid-argument", "badInput", lang);
  if (cls.data.teacherUid !== uid && sid !== uid) throw err("permission-denied", "notAllowed", lang);
  const n = Math.max(0, Math.min(MAX_HW_PHOTOS - 1, Number(data.index) || 0));
  const snap = await db().doc(`hwImages/${cls.id}_${hwId}_${sid}_${n}`).get();
  const bytes = snap.get("jpeg") as Buffer | undefined;
  return { imageBase64: bytes ? Buffer.from(bytes).toString("base64") : null };
}

async function checkSubmission(uid: string, data: Record<string, unknown>, lang: Lang) {
  const cls = await teacherClass(uid, data.classId, lang);
  const hwId = hwIdOf(data.hwId, lang);
  const sid = text(data.studentUid, 128);
  if (!sid || sid.includes("/")) throw err("invalid-argument", "badInput", lang);
  const ref = db().doc(`classes/${cls.id}/homework/${hwId}/subs/${sid}`);
  if (!(await ref.get()).exists) throw err("not-found", "notFound", lang);
  await ref.update({ checked: data.checked !== false });
  return { ok: true };
}

/** 학생: 들어간 반들의 숙제 (내가 냈는지 포함) */
async function myHomework(uid: string) {
  const classes = await myClassList(uid);
  const out = (
    await Promise.all(
      classes.map(async (c) => {
        const hw = await db().collection(`classes/${c.id}/homework`).get();
        return Promise.all(
          hw.docs.map(async (d) => {
            const sub = await d.ref.collection("subs").doc(uid).get();
            return {
              ...hwOut(d),
              classId: c.id,
              className: c.name,
              teacherName: c.teacherName,
              submittedAt: sub.exists ? Number(sub.get("at") ?? 0) : null,
              photos: sub.exists ? Number(sub.get("photos") ?? 0) : 0,
              checked: sub.get("checked") === true,
            };
          }),
        );
      }),
    )
  ).flat();
  out.sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0));
  return { homework: out };
}

/** 학생: 숙제 사진 제출 (다시 내면 바꿔요) */
async function submitHomework(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, name } = await memberClass(uid, data.classId, lang);
  const hwId = hwIdOf(data.hwId, lang);
  const hw = await db().doc(`classes/${cls.id}/homework/${hwId}`).get();
  if (!hw.exists) throw err("not-found", "notFound", lang);
  const photos = (Array.isArray(data.imagesBase64) ? data.imagesBase64 : [])
    .filter((x): x is string => typeof x === "string" && x.length > 0)
    .slice(0, MAX_HW_PHOTOS)
    .map((b) => Buffer.from(b, "base64"));
  if (photos.length === 0) throw err("invalid-argument", "badInput", lang);
  if (photos.some((b) => b.length > MAX_IMAGE_BYTES)) throw err("invalid-argument", "photoTooBig", lang);
  const batch = db().batch();
  for (let i = 0; i < MAX_HW_PHOTOS; i++) {
    const ref = db().doc(`hwImages/${cls.id}_${hwId}_${uid}_${i}`);
    if (i < photos.length) batch.set(ref, { jpeg: photos[i] });
    else batch.delete(ref);
  }
  const at = Date.now();
  batch.set(db().doc(`classes/${cls.id}/homework/${hwId}/subs/${uid}`), { at, name, photos: photos.length, checked: false });
  await batch.commit();
  return { submittedAt: at, photos: photos.length };
}

// ───────────────────────── 함수 하나로 받기 ─────────────────────────

type Handler = (uid: string, data: Record<string, unknown>, lang: Lang) => Promise<unknown>;

const ACTIONS: Record<string, Handler> = {
  createClass,
  teacherClasses: (uid) => teacherClasses(uid),
  deleteClass,
  classStudents,
  studentNotes,
  noteImage,
  addComment,
  deleteComment,
  removeStudent,
  joinClass,
  leaveClass,
  myClasses: (uid) => myClasses(uid),
  shareNote,
  unshareNote,
  myShared: (uid) => myShared(uid),
  createParentCode,
  myParents: (uid) => myParents(uid),
  unlinkParents: (uid) => unlinkParents(uid),
  linkChild,
  myChildren: (uid) => myChildren(uid),
  teacherToday: (uid) => teacherToday(uid),
  childNotes,
  childNoteImage,
  unlinkChild,
  addHomework,
  deleteHomework,
  classHomework,
  homeworkSubs,
  homeworkImage,
  checkSubmission,
  myHomework: (uid) => myHomework(uid),
  submitHomework,
};

export const classroom = onCall({ region: "asia-northeast3", memory: "256MiB" }, async (request) => {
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
    console.error("classroom", data.action, e);
    throw new HttpsError("internal", lang === "ko" ? "처리하지 못했어요." : "Something went wrong.");
  }
});
