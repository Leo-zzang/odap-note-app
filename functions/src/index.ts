/**
 * 오답노트 AI 서버 함수 (비용 절감 구조).
 *
 * 1) analyzeProblem (저장할 때, 무료): 싼 모델(Haiku)이 사진에서 문제를 옮겨 적고
 *    학년·과목·단원·난이도를 분류해요. 하루 횟수 제한만 있어요.
 * 2) explainProblem (학생이 [정답]/[해설]을 누를 때, 이용권 1회):
 *    난이도에 맞는 모델로 정답·해설을 만들어요.
 *      쉬움 → Haiku, 보통 → Sonnet, 어려움 → Opus.
 *    사진은 그림이 있는 문제만 보내고, 나머지는 글자만 보내요.
 *    같은 문제의 해설은 저장해 두었다가 다시 쓰고, 그때는 이용권을 쓰지 않아요.
 *
 * API 키는 서버에만 있고 앱에는 없어요.
 */
import { createHash } from "node:crypto";

import Anthropic from "@anthropic-ai/sdk";
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";

initializeApp();
const db = getFirestore();
const anthropicKey = defineSecret("ANTHROPIC_API_KEY");

/** 새 사용자에게 주는 무료 해설 횟수 */
const FREE_CREDITS = 20; // 테스트 기간: 넉넉하게. 출시 전 3회로 되돌리기
/** 무료 정리(분류)는 하루 이만큼까지 */
const DAILY_ORGANIZE_LIMIT = 60;

const HAIKU = "claude-haiku-5-5";
const SONNET = "claude-sonnet-5-5";
const OPUS = "claude-opus-5-5";

type Difficulty = "easy" | "normal" | "hard";

// ───────────────────────── 공통 ─────────────────────────

function toHttpsError(err: unknown, what: string): HttpsError {
  if (err instanceof HttpsError) return err;
  if (err instanceof Anthropic.RateLimitError) {
    return new HttpsError("unavailable", "요청이 많아요. 잠시 후 다시 시도해 주세요.");
  }
  if (err instanceof Anthropic.APIError) {
    return new HttpsError("internal", `AI 서버 오류 (${err.status ?? "연결"})`);
  }
  return new HttpsError("internal", `${what}지 못했어요.`);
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
  if (response.stop_reason === "refusal") {
    throw new HttpsError("failed-precondition", "이 문제는 처리할 수 없어요.");
  }
  if (response.stop_reason === "max_tokens") {
    throw new HttpsError("internal", "답이 너무 길어 끊겼어요. 다시 시도해 주세요.");
  }
  const text = response.content.find((b) => b.type === "text");
  if (!text || text.type !== "text") throw new HttpsError("internal", "답을 받지 못했어요.");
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

function folderHint(folders?: { level: string; subject: string }[]): string {
  const list = (folders ?? [])
    .filter((f) => typeof f?.level === "string" && typeof f?.subject === "string")
    .slice(0, 50)
    .map((f) => `- level: ${f.level.slice(0, 40)}, subject: ${f.subject.slice(0, 40)}`);
  if (list.length === 0) return "";
  return (
    "\n\n사용자가 이미 가진 폴더 목록이에요. 이 문제의 학년·과목이 이 중 하나와 같으면 " +
    "level과 subject를 목록의 글자 그대로 쓰세요. 맞는 폴더가 없을 때만 새 이름을 쓰세요.\n" +
    list.join("\n")
  );
}

/** 무료 정리 하루 횟수를 1 올려요. 넘으면 거절해요. */
async function countOrganize(uid: string): Promise<void> {
  const ref = db.collection("users").doc(uid);
  const today = new Date(Date.now() + 9 * 3600_000).toISOString().slice(0, 10); // 한국 날짜
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const same = snap.exists && snap.get("organizeDay") === today;
    const stored = same ? snap.get("organizeCount") : 0;
    const count = typeof stored === "number" ? stored : 0;
    if (count >= DAILY_ORGANIZE_LIMIT) {
      throw new HttpsError("resource-exhausted", "오늘 정리할 수 있는 문제 수를 다 썼어요. 내일 다시 해 주세요.");
    }
    tx.set(ref, { organizeDay: today, organizeCount: count + 1 }, { merge: true });
  });
}

export const analyzeProblem = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 180, memory: "512MiB" },
  async (request): Promise<OrganizeResult> => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", "로그인이 필요해요.");
    const data = request.data as AnalyzeRequest;
    if (!data?.imageBase64) throw new HttpsError("invalid-argument", "사진이 필요해요.");
    if (data.imageBase64.length > 7_000_000 || (data.contextImageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", "사진이 너무 커요.");
    }

    await countOrganize(uid);
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const content: Block[] = [
      jpeg(data.imageBase64),
      ...(data.contextImageBase64
        ? [{ type: "text" as const, text: "↓ 찍은 사진 전체 (참고용)" }, jpeg(data.contextImageBase64)]
        : []),
      {
        type: "text",
        text:
          "이 문제를 정리해 주세요." +
          folderHint(data.existingFolders) +
          (data.ocrText ? `\n\n기기에서 인식한 글자(틀릴 수 있음):\n${data.ocrText.slice(0, 4000)}` : ""),
      },
    ];

    try {
      // 먼저 싼 Haiku로. 옮겨 적기에 자신이 없다고 하면 Sonnet으로 한 번 더.
      const first = await callJson<OrganizeResult>(client, {
        model: HAIKU, effort: "medium", schema: ORGANIZE_SCHEMA,
        system: ORGANIZE_SYSTEM, content, maxTokens: 8000,
      });
      if (first.confident) return first;
      return await callJson<OrganizeResult>(client, {
        model: SONNET, effort: "medium", schema: ORGANIZE_SCHEMA,
        system: ORGANIZE_SYSTEM, content, maxTokens: 8000,
      });
    } catch (err) {
      throw toHttpsError(err, "정리하");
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

/** 난이도에 맞는 모델 고르기 */
function pickModel(d?: Difficulty): { model: string; effort: "low" | "medium" | "high" } {
  if (d === "easy") return { model: HAIKU, effort: "high" };
  if (d === "hard") return { model: OPUS, effort: "high" };
  return { model: SONNET, effort: "medium" };
}

async function useCredit(uid: string): Promise<number> {
  const ref = db.collection("users").doc(uid);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const stored = snap.exists ? snap.get("credits") : undefined;
    const credits = typeof stored === "number" ? stored : FREE_CREDITS;
    if (credits <= 0) {
      throw new HttpsError("resource-exhausted", "이용권이 없어요. 이용권을 구매해 주세요.");
    }
    tx.set(ref, { credits: credits - 1 }, { merge: true });
    return credits - 1;
  });
}

async function refundCredit(uid: string): Promise<void> {
  await db.collection("users").doc(uid).set({ credits: FieldValue.increment(1) }, { merge: true });
}

function cacheKey(stem: string, choices: string[]): string {
  const norm = (s: string) => s.replace(/\s+/g, "");
  return createHash("sha256").update(norm(stem) + "|" + choices.map(norm).join("|")).digest("hex");
}

export const explainProblem = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 300, memory: "512MiB" },
  async (request): Promise<ExplainResult> => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", "로그인이 필요해요.");
    const data = request.data as ExplainRequest;
    const stem = typeof data?.stem === "string" ? data.stem.slice(0, 6000) : "";
    if (stem.trim().length < 2) throw new HttpsError("invalid-argument", "문제 글이 필요해요.");
    const choices = (Array.isArray(data.choices) ? data.choices : [])
      .filter((c): c is string => typeof c === "string")
      .slice(0, 10)
      .map((c) => c.slice(0, 500));
    if ((data.imageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", "사진이 너무 커요.");
    }

    // 같은 문제(그림 없는 문제)는 저장해 둔 해설을 그대로 줘요. 이용권도 안 써요.
    const key = data.imageBase64 ? null : cacheKey(stem, choices);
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

    const creditsLeft = await useCredit(uid);
    const client = new Anthropic({ apiKey: anthropicKey.value() });
    const marks = ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"];
    const problemText =
      `[${data.level ?? ""} ${data.subject ?? ""} / ${data.unit ?? ""}]\n${stem}` +
      (choices.length ? "\n\n" + choices.map((c, i) => `${marks[i]} ${c}`).join("\n") : "");

    try {
      const { model, effort } = pickModel(data.difficulty);
      const result = await callJson<Explanation>(client, {
        model, effort, schema: EXPLAIN_SCHEMA, system: EXPLAIN_SYSTEM, maxTokens: 16000,
        content: [
          ...(data.imageBase64 ? [jpeg(data.imageBase64)] : []),
          { type: "text", text: `다음 문제의 정답과 해설을 써 주세요.\n\n${problemText}` },
        ],
      });
      if (key && result.confident) {
        await db.collection("explanations").doc(key).set({
          ...result, model, createdAt: FieldValue.serverTimestamp(),
        });
      }
      return { ...result, creditsLeft, cached: false };
    } catch (err) {
      await refundCredit(uid);
      throw toHttpsError(err, "해설을 만들");
    }
  },
);
