# 오답노트 앱 (첫 버전)

카메라 버튼 → 문제에 사각형 인식 표시 → "오답노트에 저장할까요?" → AI가 학년·과목을 알아내 폴더 자동 생성, 문제를 깔끔한 카드로 다시 쓰기, 정답·해설.

## 들어 있는 것
- `lib/main.dart` 첫 화면: 카메라 버튼 + 내가 저장한 "학년 › 과목" 폴더만
- `lib/folder_screen.dart` 폴더 안 문제(단원별)
- `lib/math_text.dart` 수식($...$) 그리기
- `lib/capture_screen.dart` 촬영 후 문제 영역 사각형 표시, 모서리 끌어서 조정, 저장 확인 메시지
- `lib/problem_detector.dart` 기기 안 한글 글자 인식(ML Kit)으로 문제 위치 찾기와 글자 읽기
- `lib/note_detail_screen.dart` 깔끔한 문제 카드(보기 ①~⑤, 그림은 원본 첨부), 정답·해설(눌러야 보임)
- `lib/ai_service.dart` 서버 함수 호출
- `functions/src/index.ts` Firebase 서버 함수: Claude가 사진을 보고 학년·과목·단원 판단, 문제 옮겨 적기, 정답·해설 작성, 이용권 1회 차감(신규 3회 무료), 실패 시 환불

## 해외 버전 (다국어)
- 지원 언어: 한국어, English, 日本語, Tiếng Việt, Bahasa Indonesia. 기본은 폰 언어를 따르고, 첫 화면 왼쪽 위 지구본 버튼으로 바꿀 수 있어요. 지원하지 않는 언어의 폰에서는 영어로 보여요.
- 문구는 `lib/l10n/app_<언어>.arb`에 있어요. 새 언어는 arb 파일 하나와 `lib/lang.dart`의 `names`, 서버 `functions/src/index.ts`의 `LANGS`·`MSG`에 한 줄씩 추가하면 돼요.
- 앱 언어에 맞춰 기기 글자 인식 모델(한국어·일본어·라틴 문자)을 고르고, AI는 그 나라 교육과정 기준으로 학년·과목·단원을 그 언어로 써요. 해설도 그 언어로 써요.
- 문제는 카메라로 찍거나, 카메라 화면 왼쪽 아래 앨범 버튼으로 갤러리 사진·화면 캡처를 골라 등록할 수 있어요.

## 내 컴퓨터에서 실행하기 (안드로이드 폰 연결)
1. Flutter 설치: https://docs.flutter.dev/get-started/install (Android Studio 포함)
2. 이 폴더에서 `flutter pub get` 후 `flutter run`
   - Firebase 설정 전에도 촬영·인식·저장은 동작해요. AI 해설 버튼만 꺼져 있어요.

## AI 해설 켜기 (Firebase)
1. https://console.firebase.google.com 에서 프로젝트 생성 → Blaze(종량제) 요금제
2. Authentication에서 "익명" 로그인 사용 설정, Firestore 데이터베이스 생성
3. 이 폴더에서 `dart pub global activate flutterfire_cli` → `flutterfire configure`
4. Claude API 키 등록: `firebase functions:secrets:set ANTHROPIC_API_KEY`
   (키는 https://platform.claude.com 에서 발급)
5. `cd functions && npm install && npm run deploy`

## 요금제 (무료 / 프리미엄)
- **무료**: 하루 5장까지 문제 등록(`lib/plan.dart`의 `freeDailyLimit`), 과목 폴더 직접 고르기, 정답·해설은 사진으로 붙이기.
- **프리미엄**: 월 4,900원 / 연 39,000원 구글 플레이 정기결제. 한 달 300장 등록, AI 자동 정리, AI 정답·해설 월 300회(이용권 차감 없음).

### 한 사람이 한 달 300장을 다 써도 이익이 남는 구조
| 항목 | 모델 | 1회 예상 비용 |
|---|---|---|
| 정리(분류·옮겨 적기), 모든 사진 | Haiku 5.5 (자신 없으면 Haiku로 한 번 더) | 약 2원 |
| 해설, 쉬움·보통 | Haiku 5.5 | 약 3원 |
| 해설, 어려움 | Sonnet 5.5, 한 사람당 한 달 0.6달러(약 870원)까지 | 약 65원 |
| 같은 문제(글자 같음) 해설 | 저장된 해설 재사용 | 0원 |

- 최악(300장 모두 등록 + 모두 해설): 약 2,400원. 월 구독 실수령 약 4,165원, 연 구독 월 환산 약 2,762원(구글 수수료 15% 뺀 값)보다 적어요.
- 서버가 `users/{uid}.usage`에 이번 달 등록 수, 해설 수, 실제 AI 비용(달러)을 기록해요. 상한 값은 `functions/src/index.ts` 위쪽 `MONTHLY_*` 상수.
- 결제 코드는 `lib/billing.dart`, 요금제 창은 `lib/plan_sheet.dart`, 서버 영수증 확인은 `functions/src/index.ts`의 `verifySubscription`.
- 테스트용 APK(GitHub Actions의 APK)에는 요금제 창 아래 "테스트용: 결제 없이 프리미엄 켜기" 스위치가 있어요.
  플레이 스토어용 AAB에는 이 스위치가 없어요.

## 결제 설정 (플레이 콘솔에서 한 번만)
1. 플레이 콘솔 > 설정 > 결제 프로필 만들기 (판매자 정보·정산 계좌). 한국 개발자는 사업자 정보가 필요해요.
2. 앱을 내부 테스트 트랙에 AAB로 한 번 올리기 (Actions 실행 결과의 `odap-note-aab`).
3. 수익 창출 > 제품 > 구독에서 두 개 만들기
   - 제품 ID `premium_monthly`, 기본 요금제 "매월 자동 갱신", 4,900원
   - 제품 ID `premium_yearly`, 기본 요금제 "매년 자동 갱신", 39,000원
   - 다른 나라 가격은 플레이 콘솔이 환율로 자동 계산해요. 앱은 플레이가 알려준 가격을 그대로 보여줘요.
4. 설정 > 라이선스 테스트에 내 구글 계정 추가 (테스트 결제는 실제로 돈이 나가지 않아요).
5. 서버 영수증 확인 (AI 해설 무제한을 서버에서 열어주는 부분):
   - Google Cloud 콘솔(Firebase와 같은 프로젝트)에서 "Google Play Android Developer API" 사용 설정
   - 플레이 콘솔 > 사용자 및 권한 > 새 사용자 초대에 서버 함수의 서비스 계정
     (`<프로젝트번호>-compute@developer.gserviceaccount.com`)을 넣고 "앱 정보 보기", "재무 데이터 보기", "주문 및 구독 관리" 권한 주기
   - 이 단계 전에는 앱에서는 프리미엄이 켜지지만, AI 해설은 서버의 무료 이용권을 써요.

## 다음 단계
- 학원·교사용 요금제(선생님 관리 화면)
- 유사문제 추천, 클라우드 백업 (프리미엄에 추가 예정)
- 복습 알림(1·3·7·14일)과 다시 풀기 기록
- 수식(LaTeX) 예쁘게 표시, 구글 로그인
