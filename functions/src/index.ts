/**
 * 오답노트 AI 서버 함수.
 * 앱이 문제 사진을 보내면 Claude가 문제를 읽고
 *   1) 사용자 프로필(학년 또는 자격증)에 맞는 과목·단원을 분류하고
 *   2) 정답과 단계별 해설을 써서 돌려줘요.
 * 호출 1번 = 이용권 1회 차감. API 키는 서버에만 있고 앱에는 없어요.
 */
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

interface AnalyzeRequest {
  imageBase64: string; // 잘라낸 문제 사진 (JPEG)
  contextImageBase64?: string; // 찍은 사진 전체 (사각형이 문제 일부만 잡았을 때 참고)
  ocrText?: string; // 기기에서 미리 인식한 글자 (참고용)
  existingFolders?: { level: string; subject: string }[]; // 사용자가 이미 가진 폴더
}

const RESULT_SCHEMA = {
  type: "object",
  additionalProperties: false,
  required: [
    "levelKind", "level", "subject", "unit",
    "stem", "choices", "hasFigure", "answer", "explanation", "confident",
  ],
  properties: {
    levelKind: { type: "string", enum: ["student", "exam"], description: "학교 문제면 student, 자격증·시험 문제면 exam" },
    level: { type: "string", description: "학생이면 '중2', '고1'처럼 학년(초3~고3). 자격증이면 시험 이름(예: 정보처리기사). '알 수 없음'은 쓰지 말고, 단원·난이도로 가장 가능성 높은 학년을 하나 고르기" },
    subject: { type: "string", description: "과목. 학교 교과명(수학, 영어, 과학 등) 또는 자격증 시험 과목명" },
    unit: { type: "string", description: "단원 또는 세부 주제" },
    stem: { type: "string", description: "문제 본문(보기 제외)을 사진과 똑같이 옮긴 글. 줄바꿈 유지, 수식은 $...$, 밑줄·괄호·빈칸도 그대로" },
    choices: { type: "array", items: { type: "string" }, description: "객관식 보기 내용만 순서대로(번호 기호 제외). 주관식이면 빈 배열" },
    hasFigure: { type: "boolean", description: "그림·그래프·표처럼 글로 옮길 수 없는 부분이 있으면 true" },
    answer: { type: "string", description: "최종 정답 (객관식이면 '③ 내용' 형식)" },
    explanation: { type: "string", description: "단계별 해설. 수식은 $...$" },
    confident: { type: "boolean", description: "사진이 흐리거나 문제가 잘려 확신이 없으면 false" },
  },
} as const;

export interface AnalyzeResult {
  levelKind: "student" | "exam";
  level: string;
  subject: string;
  unit: string;
  stem: string;
  choices: string[];
  hasFigure: boolean;
  answer: string;
  explanation: string;
  confident: boolean;
  creditsLeft: number;
}

/** 이미 있는 폴더와 같은 학년·과목이면 이름을 똑같이 쓰게 해서 같은 폴더에 쌓이게 해요. */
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

/** 이용권을 1회 차감해요. 처음 쓰는 사용자는 무료 횟수로 시작해요. */
async function useCredit(uid: string): Promise<number> {
  const ref = db.collection("users").doc(uid);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const credits = snap.exists ? (snap.get("credits") as number) : FREE_CREDITS;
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

export const analyzeProblem = onCall(
  { secrets: [anthropicKey], region: "asia-northeast3", timeoutSeconds: 300, memory: "512MiB" },
  async (request): Promise<AnalyzeResult> => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", "로그인이 필요해요.");

    const data = request.data as AnalyzeRequest;
    if (!data?.imageBase64) {
      throw new HttpsError("invalid-argument", "사진이 필요해요.");
    }
    // 5MB 이상 사진은 거절 (base64 길이 기준)
    if (data.imageBase64.length > 7_000_000 || (data.contextImageBase64?.length ?? 0) > 7_000_000) {
      throw new HttpsError("invalid-argument", "사진이 너무 커요.");
    }

    const creditsLeft = await useCredit(uid);
    const client = new Anthropic({ apiKey: anthropicKey.value() });

    try {
      const response = await client.beta.messages.create({
        model: "claude-opus-5-5",
        max_tokens: 16000,
        thinking: { type: "adaptive" },
        output_config: {
          effort: "high",
          format: { type: "json_schema", schema: RESULT_SCHEMA },
        },
        // 안전 분류기가 드물게 거절하면 서버가 다른 모델로 자동 재시도해요.
        betas: ["server-side-fallback-2026-07-01"],
        fallbacks: "default",
        system:
          "당신은 한국 학생과 자격증 수험생의 오답노트를 돕는 친절한 선생님이에요. " +
          "사진 속 문제 하나를 읽고 (1) 이 문제가 어느 학년(초3~고3, 현행 한국 교육과정 기준) 또는 어떤 자격증 시험의 문제인지, " +
          "그 학년·시험의 과목과 단원(교과서 단원명 또는 시험 출제 과목명)을 판단하고, " +
          "(2) 문제를 사진과 똑같이 글로 옮겨 적고(오탈자 수정 없이, 보기는 choices에 따로), " +
          "(3) 정답과 단계별 해설을 한국어로 써요. " +
          "해설은 왜 그 답이 되는지 핵심 개념을 먼저 짚고, 자주 하는 실수를 한 줄 덧붙여요. " +
          "사진은 두 장일 수 있어요: 첫 장은 사용자가 사각형으로 고른 부분, 둘째 장은 찍은 사진 전체예요. " +
          "첫 장이 문제의 일부(예: 보기만)만 담고 있으면, 둘째 장에서 같은 문제를 찾아 문제 번호·본문·보기를 빠짐없이 옮겨요. " +
          "둘째 장에 문제가 여러 개면 첫 장과 겹치는 문제 하나만 다뤄요. " +
          "학년은 '알 수 없음'이라고 하지 말고, 단원과 난이도로 가장 가능성 높은 학년(예: 중1)을 하나 고르세요. " +
          "정말로 문제가 사진에 없을 때만 stem에 그렇게 적고, 사진이 흐리거나 문제가 잘렸으면 추측한 부분을 해설에 밝히고 confident를 false로 하세요.",
        messages: [
          {
            role: "user",
            content: [
              {
                type: "image",
                source: { type: "base64", media_type: "image/jpeg", data: data.imageBase64 },
              },
              ...(data.contextImageBase64
                ? [
                    { type: "text" as const, text: "↓ 찍은 사진 전체 (참고용)" },
                    {
                      type: "image" as const,
                      source: {
                        type: "base64" as const,
                        media_type: "image/jpeg" as const,
                        data: data.contextImageBase64,
                      },
                    },
                  ]
                : []),
              {
                type: "text",
                text:
                  "이 문제를 분석해 주세요." +
                  folderHint(data.existingFolders) +
                  (data.ocrText ? `\n\n기기에서 인식한 글자(틀릴 수 있음):\n${data.ocrText}` : ""),
              },
            ],
          },
        ],
      });

      if (response.stop_reason === "refusal") {
        throw new HttpsError("failed-precondition", "이 문제는 해설을 만들 수 없어요.");
      }
      if (response.stop_reason === "max_tokens") {
        throw new HttpsError("internal", "해설이 너무 길어 끊겼어요. 다시 시도해 주세요.");
      }
      const text = response.content.find((b) => b.type === "text");
      if (!text || text.type !== "text") throw new HttpsError("internal", "해설을 받지 못했어요.");

      const parsed = JSON.parse(text.text) as Omit<AnalyzeResult, "creditsLeft">;
      return { ...parsed, creditsLeft };
    } catch (err) {
      // 실패하면 차감한 이용권을 돌려줘요.
      await refundCredit(uid);
      if (err instanceof HttpsError) throw err;
      if (err instanceof Anthropic.RateLimitError) {
        throw new HttpsError("unavailable", "요청이 많아요. 잠시 후 다시 시도해 주세요.");
      }
      if (err instanceof Anthropic.APIError) {
        throw new HttpsError("internal", `AI 서버 오류 (${err.status ?? "연결"})`);
      }
      throw new HttpsError("internal", "해설을 만들지 못했어요.");
    }
  },
);
