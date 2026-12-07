/**
 * 오답노트 AI 서버 함수 (비용 절감 구조).
 *
 * 1) analyzeProblem (저장할 때, 무료): 싼 모델(Haiku)이 사진에서 문제를 옮겨 적고
 *    학년·과목·단원·난이도를 분류해요. 하루 횟수 제한만 있어요.
 * 2) explainProblem (학생이 [정답]/[해설]을 누를 때, 이용권 1회 / 프리미엄은 차감 없음):
 *    난이도에 맞는 모델로 정답·해설을 만들어요.
 *      쉬움·보통 → Haiku, 어려움 → Sonnet (한 사람당 한 달 예산 안에서만).
 * 3) similarProblems (학생이 [유사문제]를 누를 때, 이용권 1회 / 프리미엄은 차감 없음):
 *    싼 Haiku가 한 번에 3문제(숫자만 바꾼 쌍둥이·조건을 바꾼 문제·한 단계 어려운 문제)를 만들어요.
 *    학생이 또 틀리면 쉬운 문제 2개를 한 번 더 만들어요 (최대 5문제).
 *    같은 문제의 유사문제는 저장해 두었다가 다른 학생에게도 다시 써요 (AI 비용 0원).
 * 4) gradePage (다 푼 문제집 한 쪽 사진, 이용권 1회 / 프리미엄은 차감 없음):
 *    Haiku가 문제를 모두 찾아 학생 답을 채점하고, 틀린 것만 Sonnet(월 예산 안)으로 다시 확인해요.
 *    빨간 펜 채점 표시가 이미 있으면 그 표시를 따라요.
 * 4-1) verifySubscription: 구글 플레이 구독 영수증 확인.
 * 5) classroom: 선생님 모드 (반 만들기·참여, 공유한 오답 보기, 코멘트) → classes.ts
 *
 * 한 사람당 한 달 등록 300장, 해설 300회, 실제 AI 비용을 users/{uid}.usage 에 기록해요.
 *    사진은 그림이 있는 문제만 보내고, 나머지는 글자만 보내요.
 *    같은 문제의 해설은 저장해 두었다가 다시 쓰고, 그때는 이용권을 쓰지 않아요.
 *
 * API 키는 서버에만 있고 앱에는 없어요.
 */
import { createHash } from "node:crypto";

import Anthropic from "@anthropic-ai/sdk";
import { initializeApp } from "firebase-admin/app";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { GoogleAuth } from "google-auth-library";

initializeApp();
const db = getFirestore();
const anthropicKey = defineSecret("ANTHROPIC_API_KEY");

// 선생님 모드 (반). AI를 쓰지 않아서 비용이 거의 없어요.
export { classroom } from "./classes";

/** 새 사용자에게 주는 무료 해설 횟수 */
const FREE_CREDITS = 20; // 테스트 기간: 넉넉하게. 출시 전 3회로 되돌리기
/** 무료 정리(분류)는 하루 이만큼까지 */
const DAILY_ORGANIZE_LIMIT = 60;

// ───────────── 한 사람이 한 달에 쓰는 AI 비용 상한 (이익 지키기) ─────────────
// 프리미엄 실수령: 월 4,900원 → 구글 수수료 15% 빼면 약 4,165원,
//                 연 39,000원 → 한 달 약 2,762원 (더 빡빡한 쪽 기준으로 설계).
// 한 달 300장을 모두 등록하고 모두 해설을 눌러도 아래 상한 안에서 끝나요.
/** 한 달 등록(AI 정리) 상한 */
const MONTHLY_REGISTER_LIMIT = 300;
/** 한 달 AI 해설 상한 (같은 문제의 저장된 해설은 세지 않아요) */
const MONTHLY_EXPLAIN_LIMIT = 300;
/**
 * 구독료가 싼 나라(구글 플레이 결제 국가 기준).
 * 이 나라 구독자는 한 달 100장·해설 100회, 어려운 문제도 싼 Haiku로만 해설해요.
 * 앱의 lib/plan.dart lowPriceCountries 와 같게 유지하세요.
 */
const LOW_PRICE_REGIONS = new Set(["VN", "ID", "IN", "PH", "BD", "PK", "LK", "NP", "KH", "MM", "LA", "EG", "NG", "KE"]);
const LOW_PRICE_MONTHLY_LIMIT = 100;
/** 한 달 유사문제 묶음 상한 (3문제 묶음 1번 + 쉬운 2문제 1번 = 2회). 저장된 유사문제는 세지 않아요. */
const MONTHLY_SIMILAR_LIMIT = 300;
/**
 * 이번 달 이 사람의 실제 AI 비용이 이만큼(달러)을 넘으면 새 유사문제는 만들지 않아요(저장된 것은 계속 줘요).
 * 등록·해설을 300장 모두 써도 약 1.6달러(약 2,300원)라서, 연 구독 실수령(월 약 2,762원) 안에서 끝나요.
 * 구독료가 싼 나라는 등록·해설이 100장이라 0.6달러 (베트남 월 49,000동 ≈ 1.9달러의 약 3분의 1).
 */
const SIMILAR_COST_CEILING_USD = 1.6;
const LOW_PRICE_SIMILAR_COST_CEILING_USD = 0.6;
/**
 * 한 쪽 채점(gradePage) 한 달 상한. 한 쪽에 약 5원(Haiku) + 틀린 문제 다시 보기(Sonnet 예산 안, 넘으면 Haiku).
 * 100쪽을 모두 써도 약 500원 + Sonnet 월 예산(약 870원)이라 구독료 안에서 끝나요.
 */
const MONTHLY_GRADE_LIMIT = 100;
const LOW_PRICE_MONTHLY_GRADE_LIMIT = 30;
/** 어려운 문제에 Sonnet을 쓰는 한 달 예산(달러). 넘으면 그 달은 Haiku로만 해설해요. */
const MONTHLY_ADVANCED_BUDGET_USD = 0.6;

/** 모델별 가격 (달러 / 100만 토큰) */
const PRICE: Record<string, { in: number; out: number }> = {
  "claude-haiku-5-5": { in: 0.1, out: 0.5 },
  "claude-sonnet-5-5": { in: 2, out: 10 },
  "claude-opus-5-5": { in: 4, out: 20 },
};

const HAIKU = "claude-haiku-5-5";
const SONNET = "claude-sonnet-5-5";
const OPUS = "claude-opus-5-5";

type Difficulty = "easy" | "normal" | "hard";

// ───────────────────────── 언어 (해외 버전) ─────────────────────────
// 앱이 보내는 lang 값. 한국어는 기존 한국어 프롬프트를 그대로 쓰고,
// 다른 언어는 영어 프롬프트에 "그 나라 교육과정·그 언어로 쓰기"를 붙여요.
// 새 언어를 넣으려면 여기와 MSG에 한 줄씩 추가하면 돼요.

type Lang = "ko" | "en" | "ja" | "vi" | "id";

const LANGS: Record<Lang, { name: string; curriculum: string; grades: string }> = {
  ko: { name: "Korean", curriculum: "South Korean national curriculum", grades: "'중2', '고1'" },
  en: {
    name: "English",
    curriculum: "curriculum of the student's country as suggested by the problem (US grades if unclear)",
    grades: "'Grade 8', 'Grade 10'",
  },
  ja: { name: "Japanese", curriculum: "Japanese national curriculum (学習指導要領)", grades: "'中2', '高1'" },
  vi: { name: "Vietnamese", curriculum: "Vietnamese national curriculum", grades: "'Lớp 8', 'Lớp 10'" },
  id: { name: "Indonesian", curriculum: "Indonesian national curriculum (Kurikulum Merdeka)", grades: "'Kelas 8', 'Kelas 10'" },
};

function langOf(v: unknown): Lang {
  return typeof v === "string" && v in LANGS ? (v as Lang) : "ko";
}

/** 사용자에게 보이는 오류 문장 (언어별) */
const MSG = {
  busy: {
    ko: "요청이 많아요. 잠시 후 다시 시도해 주세요.",
    en: "Too many requests. Please try again in a moment.",
    ja: "リクエストが混み合っています。しばらくしてからもう一度お試しください。",
    vi: "Đang có quá nhiều yêu cầu. Vui lòng thử lại sau giây lát.",
    id: "Terlalu banyak permintaan. Coba lagi sebentar lagi.",
  },
  aiError: {
    ko: "AI 서버 오류", en: "AI server error", ja: "AIサーバーエラー", vi: "Lỗi máy chủ AI", id: "Kesalahan server AI",
  },
  failed: {
    ko: "처리하지 못했어요.", en: "Something went wrong.", ja: "処理できませんでした。",
    vi: "Đã xảy ra lỗi.", id: "Terjadi kesalahan.",
  },
  refusal: {
    ko: "이 문제는 처리할 수 없어요.", en: "This problem can't be processed.", ja: "この問題は処理できません。",
    vi: "Không thể xử lý bài này.", id: "Soal ini tidak bisa diproses.",
  },
  tooLong: {
    ko: "답이 너무 길어 끊겼어요. 다시 시도해 주세요.", en: "The answer was cut off. Please try again.",
    ja: "回答が長すぎて途中で切れました。もう一度お試しください。",
    vi: "Câu trả lời bị cắt ngang. Vui lòng thử lại.", id: "Jawaban terpotong. Coba lagi.",
  },
  noAnswer: {
    ko: "답을 받지 못했어요.", en: "No answer was returned.", ja: "回答を受け取れませんでした。",
    vi: "Không nhận được câu trả lời.", id: "Tidak ada jawaban.",
  },
  login: {
    ko: "로그인이 필요해요.", en: "Please sign in.", ja: "ログインが必要です。",
    vi: "Bạn cần đăng nhập.", id: "Silakan masuk terlebih dahulu.",
  },
  needPhoto: {
    ko: "사진이 필요해요.", en: "A photo is required.", ja: "写真が必要です。", vi: "Cần có ảnh.", id: "Foto diperlukan.",
  },
  photoTooBig: {
    ko: "사진이 너무 커요.", en: "The photo is too large.", ja: "写真が大きすぎます。",
    vi: "Ảnh quá lớn.", id: "Foto terlalu besar.",
  },
  needText: {
    ko: "문제 글이 필요해요.", en: "The problem text is required.", ja: "問題文が必要です。",
    vi: "Cần có nội dung đề bài.", id: "Teks soal diperlukan.",
  },
  dailyLimit: {
    ko: "오늘 정리할 수 있는 문제 수를 다 썼어요. 내일 다시 해 주세요.",
    en: "You've reached today's sorting limit. Please try again tomorrow.",
    ja: "今日整理できる問題数の上限に達しました。また明日お試しください。",
    vi: "Bạn đã dùng hết lượt phân loại hôm nay. Vui lòng thử lại vào ngày mai.",
    id: "Batas pengaturan soal hari ini sudah habis. Coba lagi besok.",
  },
  monthlyRegisters: {
    ko: "이번 달 등록할 수 있는 장수를 다 썼어요. 다음 달 1일에 다시 채워져요.",
    en: "You've used this month's saves. They reset on the 1st of next month.",
    ja: "今月の登録上限に達しました。来月1日にリセットされます。",
    vi: "Bạn đã dùng hết lượt lưu của tháng này. Lượt sẽ được làm mới vào ngày 1 tháng sau.",
    id: "Jatah simpan bulan ini sudah habis. Akan diisi ulang tanggal 1 bulan depan.",
  },
  monthlyExplains: {
    ko: "이번 달 AI 해설 횟수를 다 썼어요. 다음 달 1일에 다시 채워져요.",
    en: "You've used this month's AI explanations. They reset on the 1st of next month.",
    ja: "今月のAI解説の回数を使い切りました。来月1日にリセットされます。",
    vi: "Bạn đã dùng hết lượt giải thích AI của tháng này. Lượt sẽ được làm mới vào ngày 1 tháng sau.",
    id: "Jatah penjelasan AI bulan ini sudah habis. Akan diisi ulang tanggal 1 bulan depan.",
  },
  monthlySimilars: {
    ko: "이번 달 유사문제 만들기 횟수를 다 썼어요. 다음 달 1일에 다시 채워져요.",
    en: "You've used this month's similar-problem sets. They reset on the 1st of next month.",
    ja: "今月の類題作成の回数を使い切りました。来月1日にリセットされます。",
    vi: "Bạn đã dùng hết lượt tạo bài tương tự của tháng này. Lượt sẽ được làm mới vào ngày 1 tháng sau.",
    id: "Jatah soal serupa bulan ini sudah habis. Akan diisi ulang tanggal 1 bulan depan.",
  },
  monthlyGrades: {
    ko: "이번 달 한 쪽 채점 횟수를 다 썼어요. 다음 달 1일에 다시 채워져요.",
    en: "You've used this month's page gradings. They reset on the 1st of next month.",
    ja: "今月のページ採点の回数を使い切りました。来月1日にリセットされます。",
    vi: "Bạn đã dùng hết lượt chấm trang của tháng này. Lượt sẽ được làm mới vào ngày 1 tháng sau.",
    id: "Jatah koreksi halaman bulan ini sudah habis. Akan diisi ulang tanggal 1 bulan depan.",
  },
  noCredits: {
    ko: "무료 AI 해설 횟수를 다 썼어요. 프리미엄을 구독하면 무제한으로 쓸 수 있어요.",
    en: "You've used all free AI explanations. Subscribe to Premium for unlimited use.",
    ja: "無料のAI解説を使い切りました。プレミアムなら無制限に使えます。",
    vi: "Bạn đã dùng hết lượt giải thích AI miễn phí. Đăng ký Premium để dùng không giới hạn.",
    id: "Jatah penjelasan AI gratis sudah habis. Berlangganan Premium untuk pemakaian tanpa batas.",
  },
} satisfies Record<string, Record<Lang, string>>;

function msg(key: keyof typeof MSG, lang: Lang): string {
  return MSG[key][lang];
}

// ───────────────────────── 공통 ─────────────────────────

function toHttpsError(err: unknown, what: string, lang: Lang): HttpsError {
  if (err instanceof HttpsError) return err;
  if (err instanceof Anthropic.RateLimitError) {
    return new HttpsError("unavailable", msg("busy", lang));
  }
  if (err instanceof Anthropic.APIError) {
    return new HttpsError("internal", `${msg("aiError", lang)} (${err.status ?? "network"})`);
  }
  return new HttpsError("internal", lang === "ko" ? `${what}지 못했어요.` : msg("failed", lang));
}

type Block = Anthropic.Beta.Messages.BetaContentBlockParam;

/** 구조화 출력(JSON) 한 번 부르고 결과를 꺼내요. */
async function callJson<T>(
  client: Anthropic,
  opts: {
    model: string;
    effort: "low" | "medium" | "high";
    schema: object;
    system: string;
    content: Block[];
    maxTokens: number;
    lang: Lang;
    /** 이 호출의 실제 비용(달러)을 여기에 더해요. */
    meter?: { usd: number };
  },
): Promise<T> {
  const base = {
    model: opts.model,
    max_tokens: opts.maxTokens,
    thinking: { type: "adaptive" as const },
    output_config: {
      effort: opts.effort,
      format: { type: "json_schema" as const, schema: opts.schema as Record<string, unknown> },
    },
    system: opts.system,
    messages: [{ role: "user" as const, content: opts.content }],
  };
  // Haiku에는 서버 쪽 자동 대체(fallback)가 없어서 Sonnet·Opus에만 켜요.
  const response =
    opts.model === HAIKU
      ? await client.beta.messages.create(base)
      : await client.beta.messages.create({
          ...base,
          betas: ["server-side-fallback-2026-07-01"],
          fallbacks: "default",
        });
  if (opts.meter) {
    // 대체 모델로 처리됐어도 보수적으로 요청한 모델 가격으로 계산해요.
    const p = PRICE[opts.model] ?? PRICE[OPUS];
    const u = response.usage;
    const input =
      (u.input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0) * 1.25 + (u.cache_read_input_tokens ?? 0) * 0.1;
    opts.meter.usd += (input * p.in + (u.output_tokens ?? 0) * p.out) / 1_000_000;
  }
  if (response.stop_reason === "refusal") {
    throw new HttpsError("failed-precondition", msg("refusal", opts.lang));
  }
  if (response.stop_reason === "max_tokens") {
    throw new HttpsError("internal", msg("tooLong", opts.lang));
  }
  const text = response.content.find((b) => b.type === "text");
  if (!text || text.type !== "text") throw new HttpsError("internal", msg("noAnswer", opts.lang));
  return JSON.parse(text.text) as T;
}

function jpeg(data: string): Block {
  return { type: "image", source: { type: "base64", media_type: "image/jpeg", data } };
}

// ───────────────────────── 1) 정리(분류 + 옮겨 적기) ─────────────────────────

interface AnalyzeRequest {
  imageBase64: string; // 사각형으로 자른 문제 사진 (JPEG)
  contextImageBase64?: string; // 찍은 사진 전체 (사각형이 문제 일부만 잡았을 때 참고)
  ocrText?: string; // 기기에서 미리 인식한 글자 (참고용)
  existingFolders?: { level: string; subject: string }[];
  lang?: string; // 앱 언어 (ko, en, ja, vi, id). 없으면 ko
}

const ORGANIZE_SCHEMA = {
  type: "object",
  additionalProperties: false,
  required: [
    "levelKind", "level", "subject", "unit", "difficulty",
    "stem", "choices", "hasFigure", "confident",
  ],
  properties: {
    levelKind: { type: "string", enum: ["student", "exam"], description: "학교 문제면 student, 자격증·시험 문제면 exam" },
    level: { type: "string", description: "학생이면 '중2', '고1'처럼 학년(초3~고3). 자격증이면 시험 이름(예: 정보처리기사). '알 수 없음'은 쓰지 말고, 단원·난이도로 가장 가능성 높은 학년을 하나 고르기" },
    subject: { type: "string", description: "과목. 학교 교과명(수학, 영어, 과학 등) 또는 자격증 시험 과목명" },
    unit: { type: "string", description: "단원 또는 세부 주제" },
    difficulty: { type: "string", enum: ["easy", "normal", "hard"], description: "그 학년·시험 기준 난이도. 개념 한 번 적용이면 easy, 여러 단계 추론·고난도 문항이면 hard" },
    stem: { type: "string", description: "문제 본문(보기 제외)을 사진과 똑같이 옮긴 글. 줄바꿈 유지, 수식은 $...$, 밑줄·괄호·빈칸도 그대로" },
    choices: { type: "array", items: { type: "string" }, description: "객관식 보기 내용만 순서대로(번호 기호 제외). 주관식이면 빈 배열" },
    hasFigure: { type: "boolean", description: "그림·그래프·표처럼 글로 옮길 수 없는 부분이 있으면 true" },
    confident: { type: "boolean", description: "사진이 흐리거나 문제가 잘려 옮겨 적기에 확신이 없으면 false" },
  },
};

/** 한국어 외 언어용 정리 스키마: 설명을 영어로, 학년 예시는 그 나라 방식으로. */
function organizeSchemaFor(lang: Lang): object {
  if (lang === "ko") return ORGANIZE_SCHEMA;
  const L = LANGS[lang];
  return {
    ...ORGANIZE_SCHEMA,
    properties: {
      levelKind: { type: "string", enum: ["student", "exam"], description: "student for school problems, exam for certification/standardized test problems" },
      level: { type: "string", description: `For school problems, the grade written in ${L.name} like ${L.grades}. For exams, the exam name (e.g. SAT, IELTS, JLPT N2). Never 'unknown': pick the most likely grade from the unit and difficulty` },
      subject: { type: "string", description: `Subject name in ${L.name} (e.g. the local word for Math, English, Science) or the exam section` },
      unit: { type: "string", description: `Unit or specific topic, in ${L.name}` },
      difficulty: { type: "string", enum: ["easy", "normal", "hard"], description: "Difficulty for that grade/exam. easy = one concept applied once, hard = multi-step reasoning" },
      stem: { type: "string", description: "The problem text (without choices) copied exactly as in the photo, in its original language. Keep line breaks, math as $...$, blanks and underlines" },
      choices: { type: "array", items: { type: "string" }, description: "Multiple-choice options in order, without their labels (A/B/①...). Empty array if not multiple choice" },
      hasFigure: { type: "boolean", description: "true if there is a figure, graph or table that cannot be written as text" },
      confident: { type: "boolean", description: "false if the photo is blurry or cut off and you are unsure of the transcription" },
    },
  };
}

function organizeSystemFor(lang: Lang): string {
  if (lang === "ko") return ORGANIZE_SYSTEM;
  const L = LANGS[lang];
  return (
    "You help students and exam takers organize their mistake notebook. Do not solve the problem. " +
    `For the single problem in the photo, (1) decide which school grade (based on the ${L.curriculum}) ` +
    "or which certification/standardized exam it belongs to, plus its subject, unit and difficulty, and " +
    "(2) transcribe the problem exactly as in the photo, in its original language, without fixing typos (choices go in `choices`). " +
    "There may be two photos: the first is the area the user boxed, the second is the whole photo. " +
    "If the first shows only part of the problem (e.g. only the choices), find the same problem in the second and transcribe it completely. " +
    "If the second photo has several problems, handle only the one that overlaps the first. " +
    `Write level, subject and unit in ${L.name}. Never answer 'unknown' for the grade; pick the most likely one.`
  );
}

interface OrganizeResult {
  levelKind: "student" | "exam";
  level: string;
  subject: string;
  unit: string;
  difficulty: Difficulty;
  stem: string;
  choices: string[];
  hasFigure: boolean;
  confident: boolean;
}

const ORGANIZE_SYSTEM =
  "당신은 한국 학생과 자격증 수험생의 오답노트 정리를 돕는 조교예요. 풀이는 하지 않아요. " +
  "사진 속 문제 하나를 (1) 어느 학년(초3~고3, 현행 한국 교육과정 기준) 또는 어떤 자격증 시험의 문제인지, " +
  "과목·단원·난이도를 판단하고, (2) 문제를 사진과 똑같이 글로 옮겨 적어요(오탈자 수정 없이, 보기는 choices에 따로). " +
  "사진은 두 장일 수 있어요: 첫 장은 사용자가 사각형으로 고른 부분, 둘째 장은 찍은 사진 전체예요. " +
  "첫 장이 문제의 일부(예: 보기만)만 담고 있으면, 둘째 장에서 같은 문제를 찾아 본문·보기를 빠짐없이 옮겨요. " +
  "둘째 장에 문제가 여러 개면 첫 장과 겹치는 문제 하나만 다뤄요. " +
  "학년은 '알 수 없음'이라고 하지 말고 가장 가능성 높은 학년을 하나 고르세요.";

function folderHint(folders: { level: string; subject: string }[] | undefined, lang: Lang): string {
  const list = (folders ?? [])
    .filter((f) => typeof f?.level === "string" && typeof f?.subject === "string")
    .slice(0, 50)
    .map((f) => `- level: ${f.level.slice(0, 40)}, subject: ${f.subject.slice(0, 40)}`);
  if (list.length === 0) return "";
  if (lang !== "ko") {
    return (
      "\n\nThe user already has these folders. If this problem's grade and subject match one of them, " +
      "copy its level and subject exactly. Use new names only when none fits.\n" +
      list.join("\n")
    );
  }
  return (
    "\n\n사용자가 이미 가진 폴더 목록이에요. 이 문제의 학년·과목이 이 중 하나와 같으면 " +
    "level과 subject를 목록의 글자 그대로 쓰세요. 맞는 폴더가 없을 때만 새 이름을 쓰세요.\n" +
    list.join("\n")
  );
}

/** 무료 정리 하루 횟수를 1 올려요. 넘으면 거절해요. */
async function countOrganize(uid: string, lang: Lang): Promise<void> {
  const ref = db.collection("users").doc(uid);
  const today = new Date(Date.now() + 9 * 3600_000).toISOString().slice(0, 10); // 한국 날짜
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const same = snap.exists && snap.get("organizeDay") === today;
    const stored = same ? snap.get("organizeCount") : 0;
    const count = typeof stored === "number" ? stored : 0;
    if (count >= DAILY_ORGANIZE_LIMIT) {
      throw new HttpsError("resource-exhausted", msg("dailyLimit", lang));
    }
    tx.set(ref, { organizeDay: today, organizeCount: count + 1 }, { merge: true });
  });
}

/** 한국 시간 기준 이번 달 (예: 2026-12) */
function thisMonth(): string {
  return new Date(Date.now() + 9 * 3600_000).toISOString().slice(0, 7);
}

interface MonthUsage {
  /** 구독 결제 국가가 저가 국가인지 (verifySubscription이 기록) */
  lowPrice?: boolean;
  registers: number;
  explains: number;
  similars: number;
  grades: number;
  costUsd: number;
  advancedUsd: number;
}

function monthUsage(snap: FirebaseFirestore.DocumentSnapshot): MonthUsage {
  const m = snap.exists ? snap.get("usage") : undefined;
  const num = (v: unknown) => (typeof v === "number" ? v : 0);
  if (!m || m.month !== thisMonth()) return { registers: 0, explains: 0, similars: 0, grades: 0, costUsd: 0, advancedUsd: 0 };
  return {
    registers: num(m.registers), explains: num(m.explains), similars: num(m.similars), grades: num(m.grades),
    costUsd: num(m.costUsd), advancedUsd: num(m.advancedUsd),
  };
}

/** 이번 달 사용량을 늘려요. limit을 주면 넘을 때 거절해요. */
async function bumpMonth(
  uid: string,
  key: "registers" | "explains" | "similars" | "grades",
  limit: number,
  lang: Lang,
): Promise<MonthUsage> {
  const ref = db.collection("users").doc(uid);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const u = monthUsage(snap);
    const lowPrice = LOW_PRICE_REGIONS.has(String(snap.get("region") ?? ""));
    if (lowPrice) limit = Math.min(limit, key === "grades" ? LOW_PRICE_MONTHLY_GRADE_LIMIT : LOW_PRICE_MONTHLY_LIMIT);
    if (u[key] >= limit) {
      const limitMsg = { registers: "monthlyRegisters", explains: "monthlyExplains", similars: "monthlySimilars", grades: "monthlyGrades" } as const;
      throw new HttpsError("resource-exhausted", msg(limitMsg[key], lang));
    }
    u[key] += 1;
    tx.set(ref, { usage: { month: thisMonth(), ...u } }, { merge: true });
    return { ...u, lowPrice };
  });
}

/** 실제로 쓴 AI 비용을 기록해요 (실패해도 사용자에게는 영향 없어요). */
async function addCost(uid: string, usd: number, advancedUsd = 0): Promise<void> {
  if (usd <= 0) return;
  const ref = db.collection("users").doc(uid);
  try {
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      const u = monthUsage(snap);
      u.costUsd += usd;
      u.advancedUsd += advancedUsd;
      tx.set(ref, { usage: { month: thisMonth(), ...u } }, { merge: true });
    });
  } catch (err) {
    console.warn("cost log failed", err);
  }
}

export const analyzeProblem = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 180, memory: "512MiB" },
  async (request): Promise<OrganizeResult> => {
    const data = request.data as AnalyzeRequest;
    const lang = langOf(data?.lang);
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", msg("login", lang));
    if (!data?.imageBase64) throw new HttpsError("invalid-argument", msg("needPhoto", lang));
    if (data.imageBase64.length > 7_000_000 || (data.contextImageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", msg("photoTooBig", lang));
    }

    await countOrganize(uid, lang);
    await bumpMonth(uid, "registers", MONTHLY_REGISTER_LIMIT, lang);
    const meter = { usd: 0 };
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const content: Block[] = [
      jpeg(data.imageBase64),
      ...(data.contextImageBase64
        ? [
            { type: "text" as const, text: lang === "ko" ? "↓ 찍은 사진 전체 (참고용)" : "↓ Whole photo (for reference)" },
            jpeg(data.contextImageBase64),
          ]
        : []),
      {
        type: "text",
        text:
          (lang === "ko" ? "이 문제를 정리해 주세요." : "Please organize this problem.") +
          folderHint(data.existingFolders, lang) +
          (data.ocrText
            ? (lang === "ko"
                ? "\n\n기기에서 인식한 글자(틀릴 수 있음):\n"
                : "\n\nText recognized on the device (may contain errors):\n") + data.ocrText.slice(0, 4000)
            : ""),
      },
    ];

    try {
      // 싼 Haiku로만 해요 (장당 약 2원). 옮겨 적기에 자신이 없다고 하면
      // Haiku가 더 꼼꼼하게(effort high) 한 번 더 봐요. 비싼 모델로 넘기지 않아요.
      const schema = organizeSchemaFor(lang);
      const system = organizeSystemFor(lang);
      const first = await callJson<OrganizeResult>(client, {
        model: HAIKU, effort: "medium", schema, system, content, maxTokens: 8000, lang, meter,
      });
      if (first.confident) return first;
      return await callJson<OrganizeResult>(client, {
        model: HAIKU, effort: "high", schema, system, content, maxTokens: 8000, lang, meter,
      });
    } catch (err) {
      throw toHttpsError(err, "정리하", lang);
    } finally {
      await addCost(uid, meter.usd);
    }
  },
);

// ───────────────────────── 2) 정답·해설 (누를 때만) ─────────────────────────

interface ExplainRequest {
  stem: string;
  choices?: string[];
  level?: string;
  subject?: string;
  unit?: string;
  difficulty?: Difficulty;
  imageBase64?: string; // 그림이 있는 문제만
  lang?: string; // 해설을 쓸 언어 (ko, en, ja, vi, id). 없으면 ko
}

const EXPLAIN_SCHEMA = {
  type: "object",
  additionalProperties: false,
  required: ["answer", "explanation", "confident"],
  properties: {
    answer: { type: "string", description: "최종 정답 (객관식이면 '③ 내용' 형식)" },
    explanation: { type: "string", description: "단계별 해설. 핵심 개념 먼저, 마지막에 자주 하는 실수 한 줄. 수식은 $...$" },
    confident: { type: "boolean", description: "문제가 불완전해 정답에 확신이 없으면 false" },
  },
};

interface Explanation {
  answer: string;
  explanation: string;
  confident: boolean;
}

interface ExplainResult extends Explanation {
  creditsLeft: number | null; // 저장된 해설을 다시 쓴 경우 null (이용권 안 씀)
  cached: boolean;
}

const EXPLAIN_SYSTEM =
  "당신은 한국 학생과 자격증 수험생의 오답노트를 돕는 친절한 선생님이에요. " +
  "문제의 정답과 단계별 해설을 한국어로 써요. 해설은 왜 그 답이 되는지 핵심 개념을 먼저 짚고, " +
  "그 학년·시험 수준에 맞는 풀이를 쓰고, 마지막에 자주 하는 실수를 한 줄 덧붙여요. " +
  "문제가 불완전하면 추측한 부분을 해설에 밝히고 confident를 false로 하세요.";

function explainSchemaFor(lang: Lang): object {
  if (lang === "ko") return EXPLAIN_SCHEMA;
  const L = LANGS[lang];
  return {
    ...EXPLAIN_SCHEMA,
    properties: {
      answer: { type: "string", description: "Final answer (for multiple choice: '③ option text')" },
      explanation: { type: "string", description: `Step-by-step explanation in ${L.name}. Key concept first, then the solution, and one line on a common mistake at the end. Math as $...$` },
      confident: { type: "boolean", description: "false if the problem is incomplete and you are not sure of the answer" },
    },
  };
}

function explainSystemFor(lang: Lang): string {
  if (lang === "ko") return EXPLAIN_SYSTEM;
  const L = LANGS[lang];
  return (
    "You are a kind teacher helping students and exam takers with their mistake notebook. " +
    `Write the correct answer and a step-by-step explanation in ${L.name}. ` +
    "First point out the key concept behind the answer, then solve it at the level of that grade or exam " +
    `(${L.curriculum}), and end with one line about a common mistake. ` +
    "If the problem is incomplete, say what you assumed in the explanation and set confident to false."
  );
}

/**
 * 해설 모델 고르기 (비용 기준).
 * - 쉬움·보통: Haiku (꼼꼼하게, 해설 1개 약 3원)
 * - 어려움: 이번 달 Sonnet 예산이 남아 있으면 Sonnet(해설 1개 약 30~60원), 다 쓰면 Haiku
 * Opus는 쓰지 않아요.
 */
function pickModel(d: Difficulty | undefined, advancedUsd: number): { model: string; effort: "low" | "medium" | "high" } {
  if (d === "hard" && advancedUsd < MONTHLY_ADVANCED_BUDGET_USD) return { model: SONNET, effort: "medium" };
  return { model: HAIKU, effort: "high" };
}

/** 프리미엄 구독 중이면 null (이용권을 쓰지 않아요), 아니면 남은 이용권 수 */
async function useCredit(uid: string, lang: Lang): Promise<number | null> {
  const ref = db.collection("users").doc(uid);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (isPremium(snap.get("premiumUntil"))) return null;
    const stored = snap.exists ? snap.get("credits") : undefined;
    const credits = typeof stored === "number" ? stored : FREE_CREDITS;
    if (credits <= 0) {
      throw new HttpsError("resource-exhausted", msg("noCredits", lang));
    }
    tx.set(ref, { credits: credits - 1 }, { merge: true });
    return credits - 1;
  });
}

async function refundCredit(uid: string): Promise<void> {
  await db.collection("users").doc(uid).set({ credits: FieldValue.increment(1) }, { merge: true });
}

function cacheKey(stem: string, choices: string[], lang: Lang): string {
  const norm = (s: string) => s.replace(/\s+/g, "");
  const hash = createHash("sha256").update(norm(stem) + "|" + choices.map(norm).join("|")).digest("hex");
  // 같은 문제라도 해설 언어가 다르면 따로 저장해요. 한국어는 예전 키 그대로.
  return lang === "ko" ? hash : `${hash}_${lang}`;
}

export const explainProblem = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 300, memory: "512MiB" },
  async (request): Promise<ExplainResult> => {
    const data = request.data as ExplainRequest;
    const lang = langOf(data?.lang);
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", msg("login", lang));
    const stem = typeof data?.stem === "string" ? data.stem.slice(0, 6000) : "";
    if (stem.trim().length < 2) throw new HttpsError("invalid-argument", msg("needText", lang));
    const choices = (Array.isArray(data.choices) ? data.choices : [])
      .filter((c): c is string => typeof c === "string")
      .slice(0, 10)
      .map((c) => c.slice(0, 500));
    if ((data.imageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", msg("photoTooBig", lang));
    }

    // 같은 문제(그림 없는 문제)는 저장해 둔 해설을 그대로 줘요. 이용권도 안 써요.
    const key = data.imageBase64 ? null : cacheKey(stem, choices, lang);
    if (key) {
      const hit = await db.collection("explanations").doc(key).get();
      if (hit.exists) {
        return {
          answer: hit.get("answer"),
          explanation: hit.get("explanation"),
          confident: hit.get("confident"),
          creditsLeft: null,
          cached: true,
        };
      }
    }

    const usage = await bumpMonth(uid, "explains", MONTHLY_EXPLAIN_LIMIT, lang);
    const creditsLeft = await useCredit(uid, lang);
    const meter = { usd: 0 };
    const { model, effort } = usage.lowPrice
      ? { model: HAIKU, effort: "high" as const }
      : pickModel(data.difficulty, usage.advancedUsd);
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const marks = ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"];
    const problemText =
      `[${data.level ?? ""} ${data.subject ?? ""} / ${data.unit ?? ""}]\n${stem}` +
      (choices.length ? "\n\n" + choices.map((c, i) => `${marks[i]} ${c}`).join("\n") : "");

    try {
      const result = await callJson<Explanation>(client, {
        model, effort, schema: explainSchemaFor(lang), system: explainSystemFor(lang),
        maxTokens: 16000, lang, meter,
        content: [
          ...(data.imageBase64 ? [jpeg(data.imageBase64)] : []),
          {
            type: "text",
            text:
              (lang === "ko"
                ? "다음 문제의 정답과 해설을 써 주세요."
                : "Please write the answer and explanation for this problem.") + `\n\n${problemText}`,
          },
        ],
      });
      if (key && result.confident) {
        await db.collection("explanations").doc(key).set({
          ...result, model, createdAt: FieldValue.serverTimestamp(),
        });
      }
      return { ...result, creditsLeft, cached: false };
    } catch (err) {
      if (creditsLeft !== null) await refundCredit(uid);
      throw toHttpsError(err, "해설을 만들", lang);
    } finally {
      await addCost(uid, meter.usd, model === SONNET ? meter.usd : 0);
    }
  },
);

// ───────────────────────── 3) 유사문제 (누를 때만) ─────────────────────────
// 오답 1문제당 기본 3문제를 한 번의 AI 호출(Haiku)로 만들어요.
//   1번 twin: 숫자만 바꾼 쌍둥이 문제 (같은 방법을 바로 다시 써 보기)
//   2번 variant: 조건을 조금 바꾼 문제 (진짜 이해했는지 확인)
//   3번 harder: 한 단계 어려운 문제 (실력 올리기)
// 학생이 그중 하나라도 또 틀리면 stage "easy"로 쉬운 문제 2개를 더 만들어요 (최대 5문제).
// 묶음 하나에 약 2~5원. 같은 문제는 similars 컬렉션에 저장해 두고 모든 학생이 다시 써요.

type SimilarStage = "core" | "easy";

interface SimilarRequest {
  stem: string;
  choices?: string[];
  level?: string;
  subject?: string;
  unit?: string;
  difficulty?: Difficulty;
  imageBase64?: string; // 그림이 있는 문제만
  stage?: string; // core(기본 3문제) | easy(또 틀렸을 때 쉬운 2문제)
  lang?: string;
}

interface SimilarProblem {
  kind: "twin" | "variant" | "harder" | "easier";
  stem: string;
  choices: string[];
  /** 객관식이면 정답 보기 번호(0부터), 주관식이면 -1 */
  answerIndex: number;
  answer: string;
  explanation: string;
}

interface SimilarResult {
  problems: SimilarProblem[];
  creditsLeft: number | null;
  cached: boolean;
}

function similarSchemaFor(lang: Lang): object {
  const ko = lang === "ko";
  const L = LANGS[lang];
  return {
    type: "object",
    additionalProperties: false,
    required: ["problems"],
    properties: {
      problems: {
        type: "array",
        items: {
          type: "object",
          additionalProperties: false,
          required: ["kind", "stem", "choices", "answerIndex", "answer", "explanation"],
          properties: {
            kind: { type: "string", enum: ["twin", "variant", "harder", "easier"] },
            stem: {
              type: "string",
              description: ko
                ? "새 문제 본문(보기 제외). 그림 없이 글만으로 풀 수 있게. 수식은 $...$"
                : `New problem text (without choices) in ${L.name}, solvable from text alone (no figure). Math as $...$`,
            },
            choices: {
              type: "array",
              items: { type: "string" },
              description: ko
                ? "원래 문제가 객관식이면 보기 5개(또는 원래와 같은 개수)를 번호 기호 없이. 주관식이면 빈 배열"
                : "If the original is multiple choice, the same number of options without labels. Otherwise an empty array",
            },
            answerIndex: {
              type: "integer",
              description: ko ? "객관식이면 정답 보기의 위치(0부터), 주관식이면 -1" : "0-based index of the correct option, or -1 if not multiple choice",
            },
            answer: {
              type: "string",
              description: ko ? "정답 (객관식이면 '③ 내용')" : "Final answer (for multiple choice: '③ option text')",
            },
            explanation: {
              type: "string",
              description: ko
                ? "짧은 단계별 풀이 (3~6줄). 수식은 $...$"
                : `Short step-by-step solution in ${L.name} (3-6 lines). Math as $...$`,
            },
          },
        },
      },
    },
  };
}

function similarSystemFor(lang: Lang, stage: SimilarStage): string {
  if (lang === "ko") {
    return (
      "당신은 한국 학생과 자격증 수험생의 오답노트를 돕는 선생님이에요. 학생이 틀린 문제를 보고 " +
      "같은 개념을 연습할 새 문제를 만들어요(현행 한국 교육과정, 그 학년·시험 수준). " +
      (stage === "core"
        ? "정확히 3문제를 이 순서로 만드세요: (1) kind=twin: 풀이 방법은 똑같고 숫자·이름만 바꾼 쌍둥이 문제, " +
          "(2) kind=variant: 조건을 조금 바꿔 진짜 이해했는지 확인하는 문제, (3) kind=harder: 한 단계 더 어려운 문제. "
        : "학생이 유사문제를 또 틀렸어요. 개념을 다시 잡도록 원래 문제보다 쉬운 문제 정확히 2개를 만드세요(kind=easier). " +
          "첫 문제는 핵심 개념 한 가지만 묻고, 둘째 문제는 원래 문제로 가는 중간 단계예요. ") +
      "원래 문제를 그대로 베끼지 말고, 그림 없이 글만으로 풀 수 있게 쓰세요. 원래 문제가 객관식이면 객관식으로, 주관식이면 주관식으로 만드세요. " +
      "문제마다 직접 끝까지 풀어서 정답이 하나뿐이고 보기 중에 정확히 있는지 확인한 뒤 answer와 answerIndex를 쓰세요. " +
      "모든 글은 한국어로 써요."
    );
  }
  const L = LANGS[lang];
  return (
    "You are a teacher helping students and exam takers with their mistake notebook. Looking at a problem the student got wrong, " +
    `you write new practice problems on the same concept (${L.curriculum}, at that grade or exam level). ` +
    (stage === "core"
      ? "Write exactly 3 problems in this order: (1) kind=twin: same method, only numbers/names changed, " +
        "(2) kind=variant: slightly changed conditions to check real understanding, (3) kind=harder: one step harder. "
      : "The student got a similar problem wrong again. Write exactly 2 problems that are easier than the original (kind=easier): " +
        "the first asks only the single key concept, the second is an intermediate step toward the original. ") +
    "Do not copy the original, and make every problem solvable from text alone (no figure). Keep the same format: multiple choice if the original is, otherwise free response. " +
    "Solve each problem yourself to the end, make sure it has exactly one correct answer that appears among the options, then fill in answer and answerIndex. " +
    `Write everything in ${L.name}.`
  );
}

/** AI가 만든 문제를 검사해서 쓸 수 있는 것만 남겨요. */
function cleanProblems(raw: unknown, stage: SimilarStage, multipleChoice: boolean): SimilarProblem[] {
  const list = Array.isArray(raw) ? raw : [];
  const want = stage === "core" ? 3 : 2;
  const out: SimilarProblem[] = [];
  for (const p of list) {
    if (!p || typeof p !== "object") continue;
    const q = p as Partial<SimilarProblem>;
    const stem = typeof q.stem === "string" ? q.stem.trim() : "";
    const choices = Array.isArray(q.choices) ? q.choices.filter((c): c is string => typeof c === "string") : [];
    let answerIndex = typeof q.answerIndex === "number" ? Math.trunc(q.answerIndex) : -1;
    if (stem.length < 2 || typeof q.answer !== "string" || typeof q.explanation !== "string") continue;
    if (multipleChoice && (choices.length < 2 || answerIndex < 0 || answerIndex >= choices.length)) continue;
    if (!multipleChoice || choices.length < 2) answerIndex = -1;
    out.push({
      kind: stage === "easy" ? "easier" : (["twin", "variant", "harder"][out.length] as SimilarProblem["kind"]),
      stem,
      choices: answerIndex >= 0 ? choices : [],
      answerIndex,
      answer: q.answer,
      explanation: q.explanation,
    });
    if (out.length === want) break;
  }
  return out;
}

export const similarProblems = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 300, memory: "512MiB" },
  async (request): Promise<SimilarResult> => {
    const data = request.data as SimilarRequest;
    const lang = langOf(data?.lang);
    const stage: SimilarStage = data?.stage === "easy" ? "easy" : "core";
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", msg("login", lang));
    const stem = typeof data?.stem === "string" ? data.stem.slice(0, 6000) : "";
    if (stem.trim().length < 2) throw new HttpsError("invalid-argument", msg("needText", lang));
    const choices = (Array.isArray(data.choices) ? data.choices : [])
      .filter((c): c is string => typeof c === "string")
      .slice(0, 10)
      .map((c) => c.slice(0, 500));
    if ((data.imageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", msg("photoTooBig", lang));
    }

    // 같은 문제(그림 없는 문제)는 저장해 둔 유사문제를 그대로 줘요. 이용권·횟수도 안 써요.
    const key = data.imageBase64 ? null : `${cacheKey(stem, choices, lang)}_${stage}`;
    if (key) {
      const hit = await db.collection("similars").doc(key).get();
      const saved = hit.exists ? hit.get("problems") : null;
      if (Array.isArray(saved) && saved.length > 0) {
        return { problems: saved as SimilarProblem[], creditsLeft: null, cached: true };
      }
    }

    // 이번 달 실제 AI 비용이 상한을 넘었으면 새로 만들지 않아요 (구독료 안에서 이익 지키기).
    const userSnap = await db.collection("users").doc(uid).get();
    const lowPrice = LOW_PRICE_REGIONS.has(String(userSnap.get("region") ?? ""));
    const ceiling = lowPrice ? LOW_PRICE_SIMILAR_COST_CEILING_USD : SIMILAR_COST_CEILING_USD;
    if (monthUsage(userSnap).costUsd >= ceiling) {
      throw new HttpsError("resource-exhausted", msg("monthlySimilars", lang));
    }

    await bumpMonth(uid, "similars", MONTHLY_SIMILAR_LIMIT, lang);
    const creditsLeft = await useCredit(uid, lang);
    const meter = { usd: 0 };
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const marks = ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"];
    const problemText =
      `[${data.level ?? ""} ${data.subject ?? ""} / ${data.unit ?? ""}]\n${stem}` +
      (choices.length ? "\n\n" + choices.map((c, i) => `${marks[i]} ${c}`).join("\n") : "");

    try {
      const ask =
        lang === "ko"
          ? stage === "core"
            ? "학생이 틀린 문제예요. 유사문제 3개를 만들어 주세요."
            : "학생이 틀린 문제예요. 더 쉬운 문제 2개를 만들어 주세요."
          : stage === "core"
            ? "The student got this problem wrong. Please write 3 similar problems."
            : "The student got this problem wrong. Please write 2 easier problems.";
      const result = await callJson<{ problems: unknown }>(client, {
        model: HAIKU, effort: "medium", schema: similarSchemaFor(lang), system: similarSystemFor(lang, stage),
        maxTokens: 16000, lang, meter,
        content: [
          ...(data.imageBase64 ? [jpeg(data.imageBase64)] : []),
          { type: "text", text: `${ask}\n\n${problemText}` },
        ],
      });
      const problems = cleanProblems(result.problems, stage, choices.length >= 2);
      if (problems.length === 0) throw new HttpsError("internal", msg("noAnswer", lang));
      if (key && problems.length === (stage === "core" ? 3 : 2)) {
        await db.collection("similars").doc(key).set({
          problems, model: HAIKU, createdAt: FieldValue.serverTimestamp(),
        });
      }
      return { problems, creditsLeft, cached: false };
    } catch (err) {
      if (creditsLeft !== null) await refundCredit(uid);
      throw toHttpsError(err, "유사문제를 만들", lang);
    } finally {
      await addCost(uid, meter.usd);
    }
  },
);

// ───────────────────────── 4) 한 쪽 채점 (숙제 사진 → 오답만 골라내기) ─────────────────────────
// 학생이 다 푼 문제집 한 쪽을 찍으면:
//   1차: 싼 Haiku가 쪽 안의 문제를 모두 찾아 옮겨 적고, 학생이 쓴 답을 읽고, 직접 풀어서 맞았는지 판단해요.
//        이미 빨간 펜 채점 표시(○ / ✗ / 빗금)가 있으면 그 표시를 그대로 따라요(풀지 않아도 돼서 정확하고 싸요).
//   2차: AI가 "틀렸다" 또는 "자신 없다"고 한 문제만 한 번 더 풀어 봐요.
//        Sonnet 월 예산이 남아 있으면 Sonnet, 다 썼거나 싼 나라면 Haiku(꼼꼼하게).
//        (맞은 문제를 틀렸다고 하는 실수를 줄여요.)
// 결과는 앱에서 학생이 한 번 확인하고 고친 뒤 틀린 문제만 오답노트에 저장해요.
// 한 쪽에 이용권 1회 / 프리미엄은 차감 없음. 한 달 MONTHLY_GRADE_LIMIT 쪽.

type Verdict = "correct" | "wrong" | "blank";

interface GradeRequest {
  imageBase64: string; // 찍은 쪽 전체 (JPEG)
  existingFolders?: { level: string; subject: string }[];
  lang?: string;
}

interface GradedProblem {
  number: string;
  /** 사진 안 문제 위치, 0~1000 비율 (왼쪽 위 x0,y0 / 오른쪽 아래 x1,y1) */
  box: { x0: number; y0: number; x1: number; y1: number };
  stem: string;
  choices: string[];
  hasFigure: boolean;
  unit: string;
  difficulty: Difficulty;
  studentAnswer: string;
  correctAnswer: string;
  verdict: Verdict;
  /** 사진에 이미 채점 표시(빨간 펜 등)가 있어서 그걸 따랐는지 */
  markedOnPage: boolean;
  explanation: string;
  confident: boolean;
}

interface GradePass1 {
  levelKind: "student" | "exam";
  level: string;
  subject: string;
  problems: GradedProblem[];
}

interface GradeResult extends GradePass1 {
  creditsLeft: number | null;
}

function gradeSchemaFor(lang: Lang): object {
  const L = LANGS[lang];
  const ko = lang === "ko";
  return {
    type: "object",
    additionalProperties: false,
    required: ["levelKind", "level", "subject", "problems"],
    properties: {
      levelKind: { type: "string", enum: ["student", "exam"] },
      level: {
        type: "string",
        description: ko
          ? "이 쪽 문제들의 학년('중2', '고1' 등) 또는 시험 이름. '알 수 없음'은 쓰지 말고 가장 가능성 높은 하나"
          : `Grade in ${L.name} like ${L.grades}, or exam name. Never 'unknown'`,
      },
      subject: { type: "string", description: ko ? "과목 (수학, 영어 등)" : `Subject name in ${L.name}` },
      problems: {
        type: "array",
        description: ko ? "쪽에 있는 문제를 위에서 아래, 왼쪽 단부터 순서대로 모두" : "Every problem on the page in reading order",
        items: {
          type: "object",
          additionalProperties: false,
          required: [
            "number", "box", "stem", "choices", "hasFigure", "unit", "difficulty",
            "studentAnswer", "correctAnswer", "verdict", "markedOnPage", "explanation", "confident",
          ],
          properties: {
            number: { type: "string", description: ko ? "문제 번호 (예: '3', '12-2')" : "Problem number as printed" },
            box: {
              type: "object",
              additionalProperties: false,
              required: ["x0", "y0", "x1", "y1"],
              description: ko
                ? "사진 안에서 이 문제(번호·본문·보기·학생 풀이 포함)를 감싸는 사각형. 사진 너비·높이를 1000으로 본 정수 좌표"
                : "Box around this problem (number, text, choices, student's work), integer coordinates where the photo width and height are 1000",
              properties: {
                x0: { type: "integer" }, y0: { type: "integer" }, x1: { type: "integer" }, y1: { type: "integer" },
              },
            },
            stem: { type: "string", description: ko ? "문제 본문(보기 제외)을 인쇄된 그대로. 학생 글씨는 빼기. 수식은 $...$" : "Printed problem text without choices or the student's handwriting. Math as $...$" },
            choices: { type: "array", items: { type: "string" }, description: ko ? "객관식 보기 내용만 순서대로(번호 기호 제외). 주관식이면 빈 배열" : "Multiple-choice options without labels; empty if none" },
            hasFigure: { type: "boolean", description: ko ? "그림·그래프·표가 있으면 true" : "true if there is a figure, graph or table" },
            unit: { type: "string", description: ko ? "단원" : `Unit in ${L.name}` },
            difficulty: { type: "string", enum: ["easy", "normal", "hard"] },
            studentAnswer: { type: "string", description: ko ? "학생이 손으로 쓰거나 표시한 최종 답. 없으면 빈 문자열" : "The student's handwritten or marked final answer; empty if none" },
            correctAnswer: { type: "string", description: ko ? "정답 (객관식이면 '③ 내용')" : "Correct answer (for multiple choice: '③ option text')" },
            verdict: { type: "string", enum: ["correct", "wrong", "blank"], description: ko ? "학생 답이 맞으면 correct, 틀리면 wrong, 답을 안 썼으면 blank" : "correct, wrong, or blank if the student wrote no answer" },
            markedOnPage: { type: "boolean", description: ko ? "사진에 이미 채점 표시(○, ✗, 빗금 등)가 있어서 그 표시를 따랐으면 true" : "true if grading marks (circle, X, slash) were already on the page and you followed them" },
            explanation: { type: "string", description: ko ? "wrong·blank일 때만: 핵심 개념과 단계별 풀이, 마지막에 학생이 어디서 틀렸는지 한 줄. correct면 빈 문자열. 수식은 $...$" : `Only for wrong/blank: key concept and step-by-step solution in ${L.name}, ending with one line on where the student went wrong. Empty if correct` },
            confident: { type: "boolean", description: ko ? "글씨를 잘 읽었고 정답에 확신이 있으면 true" : "true if you read the handwriting clearly and are sure of the answer" },
          },
        },
      },
    },
  };
}

function gradeSystemFor(lang: Lang): string {
  if (lang === "ko") {
    return (
      "당신은 한국 학생의 숙제를 채점하는 꼼꼼한 선생님이에요. 사진은 학생이 다 푼 문제집 한 쪽이에요. " +
      "쪽 안의 문제를 하나도 빠짐없이 찾아서, 각 문제마다 인쇄된 문제를 옮겨 적고, 학생이 쓴 최종 답을 읽고, " +
      "직접 끝까지 풀어서 학생 답이 맞았는지 판단해요. " +
      "학생이 쓴 풀이 과정이 아니라 최종 답(답란, 동그라미 친 보기, 마지막 줄)을 기준으로 채점해요. " +
      "같은 값이면 형태가 달라도(예: 0.5와 1/2, 약분 안 한 분수는 문제가 요구하지 않는 한) 맞음으로 봐요. " +
      "이미 빨간 펜 같은 채점 표시(○, ✓, ✗, 빗금)가 있으면 그 표시를 따르고 markedOnPage를 true로 해요. " +
      "글씨가 흐리거나 확신이 없으면 confident를 false로 해요. 쪽에 문제가 없으면 problems를 빈 배열로 해요."
    );
  }
  const L = LANGS[lang];
  return (
    "You are a careful teacher grading a student's homework. The photo is one fully-solved workbook page. " +
    "Find every problem on the page. For each one, transcribe the printed problem, read the student's final answer, " +
    "solve it yourself completely, and decide whether the student's answer is right. " +
    "Grade the final answer (answer box, circled choice, last line), not the working. " +
    "Equivalent forms count as correct (0.5 and 1/2) unless the problem asks for a specific form. " +
    "If grading marks (red circle, check, X, slash) are already on the page, follow them and set markedOnPage to true. " +
    `Use the ${L.curriculum}. Write level, subject, unit and explanations in ${L.name}. ` +
    "If the handwriting is unclear or you are unsure, set confident to false. If there are no problems, return an empty array."
  );
}

const RECHECK_SCHEMA = {
  type: "object",
  additionalProperties: false,
  required: ["results"],
  properties: {
    results: {
      type: "array",
      items: {
        type: "object",
        additionalProperties: false,
        required: ["number", "correctAnswer", "verdict", "explanation", "confident"],
        properties: {
          number: { type: "string" },
          correctAnswer: { type: "string" },
          verdict: { type: "string", enum: ["correct", "wrong", "blank"] },
          explanation: { type: "string", description: "wrong·blank일 때만 단계별 해설(학생 언어). correct면 빈 문자열. 수식은 $...$" },
          confident: { type: "boolean" },
        },
      },
    },
  },
};

function cleanBox(b: unknown): GradedProblem["box"] {
  const o = (b ?? {}) as Record<string, unknown>;
  const n = (v: unknown) => Math.max(0, Math.min(1000, Math.round(typeof v === "number" ? v : 0)));
  let [x0, y0, x1, y1] = [n(o.x0), n(o.y0), n(o.x1), n(o.y1)];
  if (x1 < x0) [x0, x1] = [x1, x0];
  if (y1 < y0) [y0, y1] = [y1, y0];
  // 너무 작으면 위치를 모르는 것으로 보고 쪽 전체를 써요.
  if (x1 - x0 < 20 || y1 - y0 < 10) return { x0: 0, y0: 0, x1: 1000, y1: 1000 };
  return { x0, y0, x1, y1 };
}

export const gradePage = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 300, memory: "512MiB" },
  async (request): Promise<GradeResult> => {
    const data = request.data as GradeRequest;
    const lang = langOf(data?.lang);
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", msg("login", lang));
    if (!data?.imageBase64) throw new HttpsError("invalid-argument", msg("needPhoto", lang));
    if (data.imageBase64.length > 7_000_000) throw new HttpsError("invalid-argument", msg("photoTooBig", lang));

    const usage = await bumpMonth(uid, "grades", MONTHLY_GRADE_LIMIT, lang);
    const creditsLeft = await useCredit(uid, lang);
    const meter = { usd: 0 };
    let advanced = 0;
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const page = jpeg(data.imageBase64);

    try {
      const first = await callJson<GradePass1>(client, {
        model: HAIKU, effort: "high", schema: gradeSchemaFor(lang), system: gradeSystemFor(lang),
        maxTokens: 32000, lang, meter,
        content: [
          page,
          {
            type: "text",
            text:
              (lang === "ko" ? "이 쪽을 채점해 주세요." : "Please grade this page.") +
              folderHint(data.existingFolders, lang),
          },
        ],
      });
      const problems: GradedProblem[] = (Array.isArray(first.problems) ? first.problems : [])
        .slice(0, 40)
        .map((p) => ({
          ...p,
          number: String(p.number ?? "").slice(0, 20),
          stem: String(p.stem ?? ""),
          studentAnswer: String(p.studentAnswer ?? ""),
          correctAnswer: String(p.correctAnswer ?? ""),
          explanation: String(p.explanation ?? ""),
          box: cleanBox(p.box),
          choices: (Array.isArray(p.choices) ? p.choices : []).filter((c) => typeof c === "string").slice(0, 10),
          verdict: (["correct", "wrong", "blank"] as const).includes(p.verdict) ? p.verdict : "wrong",
        }));

      // 2차: AI가 직접 푼 문제 중 "틀림" 또는 "자신 없음"만 다시 풀어 봐요. 채점 표시를 따른 문제는 그대로 둬요.
      const recheck = problems.filter((p) => !p.markedOnPage && (p.verdict !== "correct" || !p.confident));
      if (recheck.length > 0) {
        const useSonnet = !usage.lowPrice && usage.advancedUsd < MONTHLY_ADVANCED_BUDGET_USD;
        const model = useSonnet ? SONNET : HAIKU;
        const before = meter.usd;
        const marks = ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"];
        const list = recheck
          .map(
            (p) =>
              `[${p.number}] ${p.stem}` +
              (p.choices.length ? "\n" + p.choices.map((c, i) => `${marks[i]} ${c}`).join("\n") : "") +
              `\n- ${lang === "ko" ? "학생 답" : "Student's answer"}: ${p.studentAnswer || "(blank)"}`,
          )
          .join("\n\n");
        try {
          const second = await callJson<{ results: Pick<GradedProblem, "number" | "correctAnswer" | "verdict" | "explanation" | "confident">[] }>(
            client,
            {
              model, effort: useSonnet ? "medium" : "high", schema: RECHECK_SCHEMA,
              system:
                gradeSystemFor(lang) +
                (lang === "ko"
                  ? " 이번에는 아래 문제들만 다시 풀어서 학생 답이 맞는지 확인해요. 앞선 채점이 틀렸을 수 있어요. 해설은 한국어로 써요."
                  : ` This time only re-solve the problems listed below and check the student's answers; the earlier grading may be wrong. Write explanations in ${LANGS[lang].name}.`),
              maxTokens: 24000, lang, meter,
              content: [page, { type: "text", text: list }],
            },
          );
          for (const r of Array.isArray(second.results) ? second.results : []) {
            const p = recheck.find((q) => q.number === String(r.number));
            if (!p || !["correct", "wrong", "blank"].includes(r.verdict)) continue;
            p.verdict = p.studentAnswer.trim() === "" && r.verdict !== "correct" ? "blank" : r.verdict;
            p.correctAnswer = r.correctAnswer || p.correctAnswer;
            p.explanation = r.verdict === "correct" ? "" : r.explanation || p.explanation;
            p.confident = r.confident;
          }
        } catch (err) {
          // 다시 보기가 실패해도 1차 결과는 돌려줘요 (학생이 확인 화면에서 고칠 수 있어요).
          console.warn("grade recheck failed", err);
        }
        if (useSonnet) advanced = meter.usd - before;
      }

      return { ...first, problems, creditsLeft };
    } catch (err) {
      if (creditsLeft !== null) await refundCredit(uid);
      throw toHttpsError(err, "채점하", lang);
    } finally {
      await addCost(uid, meter.usd, advanced);
    }
  },
);

// ───────────────────────── 프리미엄 구독 (구글 플레이) ─────────────────────────
// 앱이 구독 영수증(purchaseToken)을 보내면, 서버가 구글 플레이에 직접 물어
// 진짜 구독인지와 끝나는 날짜를 확인해요. 확인되면 users/{uid}.premiumUntil 에 적고,
// 그 날짜까지는 AI 해설에 이용권을 쓰지 않아요(무제한).
//
// 준비할 것 (README "결제 설정" 참고): 플레이 콘솔 > 사용자 및 권한에서
// 이 함수의 서비스 계정에 "재무 데이터 보기 / 주문 및 구독 관리" 권한을 주세요.

const PACKAGE_NAME = "com.odapnote.odap_note";
const SUBSCRIPTION_IDS = ["premium_monthly", "premium_yearly"];

function isPremium(until: unknown): boolean {
  return until instanceof Timestamp && until.toMillis() > Date.now();
}

interface PlaySubscription {
  subscriptionState?: string;
  regionCode?: string;
  lineItems?: { productId?: string; expiryTime?: string }[];
}

const playAuth = new GoogleAuth({ scopes: ["https://www.googleapis.com/auth/androidpublisher"] });

async function fetchPlaySubscription(token: string): Promise<PlaySubscription> {
  const client = await playAuth.getClient();
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE_NAME}` +
    `/purchases/subscriptionsv2/tokens/${encodeURIComponent(token)}`;
  const res = await client.request<PlaySubscription>({ url });
  return res.data;
}

export const verifySubscription = onCall(
  { region: "asia-northeast3" },
  async (request): Promise<{ premium: boolean; premiumUntil: string | null }> => {
    const data = request.data as { purchaseToken?: unknown; lang?: unknown };
    const lang = langOf(data?.lang);
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", msg("login", lang));
    const token = typeof data?.purchaseToken === "string" ? data.purchaseToken : "";
    if (token.length < 10 || token.length > 4000) {
      throw new HttpsError("invalid-argument", "purchaseToken");
    }

    let sub: PlaySubscription;
    try {
      sub = await fetchPlaySubscription(token);
    } catch (err) {
      console.error("Play subscription check failed", err);
      throw new HttpsError("unavailable", msg("busy", lang));
    }

    const active = ["SUBSCRIPTION_STATE_ACTIVE", "SUBSCRIPTION_STATE_IN_GRACE_PERIOD"]
      .includes(sub.subscriptionState ?? "");
    const expiry = (sub.lineItems ?? [])
      .filter((li) => SUBSCRIPTION_IDS.includes(li.productId ?? ""))
      .map((li) => Date.parse(li.expiryTime ?? ""))
      .filter((t) => !Number.isNaN(t))
      .reduce((a, b) => Math.max(a, b), 0);
    if (!active || expiry <= Date.now()) {
      return { premium: false, premiumUntil: null };
    }

    // 한 구독은 한 사용자에게만. 앱을 다시 깔아 사용자 id가 바뀌면 새 id로 옮겨요.
    const tokenId = createHash("sha256").update(token).digest("hex");
    const tokenRef = db.collection("subscriptions").doc(tokenId);
    const until = Timestamp.fromMillis(expiry);
    await db.runTransaction(async (tx) => {
      const prev = await tx.get(tokenRef);
      const prevUid = prev.exists ? prev.get("uid") : null;
      if (typeof prevUid === "string" && prevUid !== uid) {
        tx.set(db.collection("users").doc(prevUid), { premiumUntil: FieldValue.delete() }, { merge: true });
      }
      tx.set(tokenRef, { uid, premiumUntil: until, checkedAt: FieldValue.serverTimestamp() });
      tx.set(
        db.collection("users").doc(uid),
        { premiumUntil: until, region: (sub.regionCode ?? "").toUpperCase() },
        { merge: true },
      );
    });
    return { premium: true, premiumUntil: new Date(expiry).toISOString() };
  },
);
