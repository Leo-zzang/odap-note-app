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
        if (!subjectMatches(cls.data.subject, n.get("subject"))) continue;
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
    .filter((d) => subjectMatches(cls.data.subject, d.get("subject")))
    .map((d) => noteOut(d.id, d.data()));
  notes.sort((a, b) => (b.createdAt ?? 0) - (a.createdAt ?? 0));
  return { studentName, notes };
}

async function noteImage(uid: string, data: Record<string, unknown>, lang: Lang) {
  const { cls, studentUid } = await teacherOfStudent(uid, data.classId, data.studentUid, lang);
  const id = sharedId(studentUid, data.noteId, lang);
  const note = await db().doc(`shared/${id}`).get();
  if (!note.exists || !subjectMatches(cls.data.subject, note.get("subject"))) {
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
    if (!subjectMatches(cls.data.subject, snap.get("subject"))) throw err("permission-denied", "notAllowed", lang);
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
    if (d.teacherUid === uid) throw err("failed-precondition", "ownClass", lang);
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
  const classes = await myClassList(uid);
  if (classes.length === 0) throw err("failed-precondition", "joinFirst", lang);
  // 이 오답을 볼 선생님 = 과목이 맞는 반의 선생님만.
  const to = classes.filter((c) => subjectMatches(c.subject, data.subject));
  // 학생이 직접 [선생님에게 공유]를 눌렀는데 받을 선생님이 없으면 알려 줘요.
  if (data.initial === true && to.length === 0) throw err("failed-precondition", "noSubjectClass", lang);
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
  const notes: Record<string, { comments: ReturnType<typeof commentsOut> }> = {};
  for (const d of snap.docs) {
    notes[String(d.get("noteId"))] = { comments: commentsOut(d.get("comments")) };
  }
  return { notes };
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
