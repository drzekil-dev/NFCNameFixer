# App Store Connect 입력값 (한글모아 1.2.1)

App Store Connect 화면에 그대로 붙여 넣을 값이다. 글자 수 제한은 괄호 안에 적었다.

## 앱 정보

| 항목 | 값 |
|---|---|
| 이름 (30자) | 한글모아 |
| 부제 (30자) | 한글 파일명 자음·모음 풀림 해결 |
| 번들 ID | com.drzekil.hangulmoa |
| SKU | hangulmoa |
| 기본 언어 | 한국어 |
| 카테고리 | 유틸리티 (보조: 생산성) |
| 콘텐츠 권한 | 타사 콘텐츠 없음 |
| 연령 등급 | 4+ (모든 항목 "없음") |
| 가격 | ₩3,300 |
| 판매 지역 | 대한민국 (원하면 전체) |
| 저작권 | 2026 Lee ShinHyoung |

이름 "한글모아"를 다른 앱이 쓰고 있으면 "한글모아 - 파일명 변환"으로 한다.

## URL

문서 전용 공개 저장소 drzekil-dev/hangulmoa-privacy 의 GitHub Pages 로 제공한다(책서랍과 같은 방식). 앱 코드 저장소와 별개다.

- 개인정보 처리방침: https://drzekil-dev.github.io/hangulmoa-privacy/
- 지원: https://drzekil-dev.github.io/hangulmoa-privacy/support.html
- 마케팅: 비움

## 홍보 문구 (170자)

맥에서 만든 한글 파일을 윈도우로 보냈더니 이름이 ㅎㅏㄴㄱㅡㄹ처럼 풀어져 보였나요? 한글모아가 파일·폴더는 물론 zip 안에 든 이름까지 고쳐 줍니다. 폴더를 지정해 두면 알아서 처리합니다.

## 설명 (4000자)

맥에서 만든 한글 파일을 윈도우 쓰는 사람에게 보내면 이름이 "ㅎㅏㄴㄱㅡㄹ.hwp"처럼 자음과 모음이 풀어져 보입니다. 맥과 윈도우가 한글을 저장하는 방식이 달라서 생기는 일입니다.

한글모아는 메뉴바에 조용히 떠 있다가 이 문제를 고쳐 줍니다.

■ 끌어다 놓으면 끝
파일이나 폴더를 창에 끌어다 놓으면 바로 고쳐집니다. 폴더는 안에 든 것까지 한 번에 처리합니다. 이미 정상인 이름과 영문 이름은 건드리지 않으니 아무거나 넣어도 안전합니다.

■ zip 안에 든 이름까지
맥에서 "압축"한 zip은 안에 든 파일 이름이 윈도우에서 깨집니다. zip을 끌어다 놓으면 압축을 풀지 않고 안의 이름을 고칩니다.
• 비밀번호가 걸린 zip도 됩니다. 비밀번호를 묻지 않고, 내용물은 그대로 둡니다.
• 윈도우에서 쓸모없는 __MACOSX 폴더도 함께 정리합니다.

■ 폴더를 지정해 두면 알아서
자주 쓰는 폴더를 감시 폴더로 추가해 두세요. 그 폴더에 파일이나 zip이 들어올 때마다 자동으로 고칩니다. 보낼 파일을 그 폴더에 넣기만 하면 됩니다.
• 고치지 못한 파일이 있으면 메뉴바 아이콘이 경고 모양으로 바뀌어 알려 줍니다. 아이콘이 그대로면 전부 처리된 것입니다.
• 평소에는 잠들어 있다가 파일이 바뀔 때만 움직여 맥에 부담을 주지 않습니다.

■ 안심하고 쓰세요
• 인터넷에 접속하지 않습니다. 파일 이름도 내용도 밖으로 나가지 않습니다.
• 직접 끌어다 놓거나 지정한 폴더에만 접근합니다.
• 이름 표기 방식만 바꾸므로 맥에서는 보이는 이름이 똑같습니다.

■ 알아두세요
• zip만 안의 이름을 고칠 수 있습니다. 7z, RAR, 알집(ALZ·EGG)은 압축 파일 자신의 이름만 고칩니다.
• 메뉴바 앱이라 Dock에 아이콘이 없습니다. 끄려면 창의 "종료" 버튼이나 메뉴바 아이콘 우클릭 → 종료를 쓰세요.

## 키워드 (100자, 쉼표로 구분)

자소분리,한글깨짐,파일명,파일이름,파일명깨짐,자음모음,풀어쓰기,NFD,NFC,윈도우,윈도,호환,압축,zip,자모,한글,변환,정규화,메뉴바

## 이 버전의 새로운 기능

• 메뉴바 아이콘이 보이지 않아도 창을 열 수 있습니다. Launchpad나 Finder에서 한글모아를 다시 열면 창이 나타납니다.
• 처음 실행하면 창이 바로 열립니다.
• 숨겨진 메뉴바 아이콘을 실행할 때 다시 표시합니다.

## 앱 개인정보

"데이터를 수집하지 않음"을 고른다. 앱에 네트워크 권한이 없다.

## 수출 규정

암호화를 쓰지 않는다. Info.plist 에 ITSAppUsesNonExemptEncryption=false 를 넣어 두어 업로드할 때 묻지 않는다.

## 심사 메모 (App Review Information ▸ Notes)

로그인 계정은 필요 없습니다.

This is a menu bar utility (LSUIElement). It has no Dock icon and no main menu. After launch, click the text-format ("Aa") icon in the menu bar to open its window.

What it does: macOS stores Korean file names in decomposed Unicode form (NFD). Windows expects the composed form (NFC), so Korean file names created on a Mac look broken on Windows. This app renames files and folders from NFD to NFC, and fixes the entry names inside zip archives without extracting them.

How to test:
1. In Finder, create a folder on the Desktop and name it in Korean, for example "한글". Finder stores this name in NFD.
2. Click the menu bar icon to open the window, then drag the folder onto the dashed drop area.
3. The window shows "변환 1개" (1 item converted). The visible name does not change on a Mac because NFD and NFC render identically; only the stored bytes change. Dropping the same folder again shows "변환 0개".
4. A dropped folder is also added to the watch list ("감시 폴더"). New Korean-named files created inside it are converted automatically.
5. To test the zip feature: put a Korean-named file in a folder, right-click it in Finder and choose Compress, then drag the resulting zip onto the drop area. The window shows "zip 1개: 이름 수정 …".

File access: the app only touches items the user drags in or folders the user adds to the watch list. Watch folder access is kept across launches with security-scoped bookmarks. The app has no network entitlement and collects no data.

Quitting: closing the window or pressing Cmd-Q hides the window and keeps the app running in the menu bar, because its purpose is to keep watching folders in the background. This is stated in the window ("Cmd-Q·닫기는 창만 숨깁니다"). To quit, click the "종료" (Quit) button at the bottom of the window, or right-click the menu bar icon and choose "종료".

Launch at login is off by default and is only enabled by the user with the "로그인 시 시작" switch.

## 스크린샷

맥은 16:10 비율 한 종류면 된다(2880×1800 권장, 최소 1장 최대 10장). `AppStore/screenshots/` 참고.
