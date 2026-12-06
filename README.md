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

## 다음 단계
- 구글플레이 결제로 이용권 구매(영수증 검증 후 credits 추가)
- 복습 알림(1·3·7·14일)과 다시 풀기 기록
- 수식(LaTeX) 예쁘게 표시, 구글 로그인
