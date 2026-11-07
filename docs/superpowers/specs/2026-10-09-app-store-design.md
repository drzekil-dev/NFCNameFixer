# 맥 앱스토어 출시 설계 (2026-10-09)

## 결정

- 유료 ₩3,300, 번들 ID `com.drzekil.hangulmoa`, 팀 AKAN6JGY6M (책서랍과 같은 개인 계정).
- 스토어 출시 뒤 GitHub 릴리스는 중단한다. 소스는 공개로 두고 `build.sh` 로 직접 빌드하는 길은 남긴다.
- Cmd-Q 는 지금처럼 창만 숨긴다(심사 메모에 종료 방법 명시). 반려되면 그때 바꾼다.
- 스토어판 버전은 1.2.0. GitHub 1.1.0 과 코드가 다르므로 버전을 구분한다.

## 샌드박스 실측 (버릴 용도 앱 + 실제 스토어판 빌드로 확인)

| 상황 | 결과 |
|---|---|
| 파일 하나만 권한 받고 `rename(2)` NFD→NFC | 됨 — 정규화만 다른 경로는 같은 파일로 취급된다 |
| 고른 폴더 자신의 NFD→NFC rename (부모 권한 없음) | 됨 |
| 폴더 안 하위 rename, 임시 파일 + rename 덮어쓰기, FSEvents | 됨 |
| 보안 범위 북마크로 재실행 뒤 접근 | 됨 (선택 창 없음) |
| 부모 폴더 `opendir` | 안 됨 (EPERM) |
| 고른 파일과 같은 폴더에 임시 파일 생성 | 안 됨 (EPERM) |
| `itemReplacementDirectory` + `replaceItemAt` 으로 파일 내용 교체 | 됨 |

부작용: 샌드박스 앱이 이름을 바꾸거나 다시 쓴 항목에는 macOS 가 `com.apple.quarantine`(플래그 0082)을
붙인다. 건드리지 않은 항목에는 붙지 않는다. 문서에는 영향이 없고(TextEdit 등 샌드박스 앱이 저장한 문서와
같은 상태), 실행 파일·스크립트는 Finder 에서 처음 열 때 Gatekeeper 확인을 받을 수 있다. 샌드박스 앱은
이 표시를 지울 수 없으므로 지원 문서에 안내한다.

## 코드 변경

- `Converter.processRoot`: 부모 폴더를 훑어 디스크 이름을 찾던 것을, 항목을 열어 `fcntl(F_GETPATH)` 로
  얻도록 바꿨다. 정규화만 다른 경로로 열어도 디스크의 실제 바이트가 돌아온다. 열 수 없는 항목(읽기 권한
  없는 파일)은 기존 부모 훑기로 되돌아간다.
- `ZipNameFixer`: 형제 임시 파일을 못 만들면 `itemReplacementDirectory` + `replaceItemAt` 으로 교체한다.
- `FolderAccess`(신규): 감시 폴더 권한을 보안 범위 북마크로 저장·복원한다. 폴더가 옮겨지면 따라간다.
  북마크가 없는 경로는 그대로 쓴다(샌드박스 밖의 기존 사용자).
- `APPSTORE` 컴파일 플래그: 스토어판에서 "업데이트 확인"을 뺀다. `UpdateChecker.swift` 는 스토어 타깃에서 제외.
- `application(_:open:)`: Finder "다음으로 열기"/`open -a` 로 넘어온 항목을 드롭과 똑같이 처리한다.
  샌드박스에서 파일 단위 권한을 자동으로 시험할 수 있는 유일한 경로이기도 하다.
- 결함 수정: 직접 드롭한 zip 의 **파일 이름**이 NFD 로 남던 문제(1.1.0 에도 있음). 이름 변환을 zip 포함 전부에 적용.

## 빌드

- `project.yml` → `xcodegen generate` → `HangulMoa.xcodeproj` (gitignore). 권한은 `AppStore/HangulMoa.entitlements`:
  app-sandbox, files.user-selected.read-write, files.bookmarks.app-scope. 네트워크 권한 없음.
- `AppStore/archive.sh`: 아카이브 → `.pkg` 내보내기 → 검증. 저장소가 iCloud 폴더 안이라 빌드는 `/tmp` 에서 한다.
- Finder·Launchpad 는 번들 파일 이름을 보여 주므로 `PRODUCT_NAME` 을 "한글모아"로 둔다(실행 파일은 `HangulMoa`).

## 검증

- 단위·통합 테스트(`tests/run.sh`): 복원, 접근 권한, zip, 드롭, 감시 폴더 자동 수정.
- 스토어판 실행 검증(ad-hoc 샌드박스 빌드, `open -a` 로 권한 부여): 파일 단독, NFD 이름 zip 단독, 폴더 등록과 하위 변환,
  감시 중 새 zip·파일, 재실행 뒤 감시 복구, 고칠 수 없는 zip 의 경고 아이콘과 해소. 샌드박스 거부 로그 0건.
- 내보낸 `.pkg`: Apple Distribution 서명, 권한 3종, 유니버설, 최소 macOS 13.

## 남은 일 (사람이 해야 하는 것)

유료 앱 계약, App Store Connect 앱 레코드 생성, Transporter 업로드, 가격·문구·스크린샷 입력, 심사 제출.
