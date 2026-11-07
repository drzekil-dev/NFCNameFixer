#!/bin/bash
# 맥 앱스토어 업로드용 패키지(.pkg)를 만든다.
#
#   DEVELOPMENT_TEAM=<팀 ID> ./AppStore/archive.sh
#
# 준비물:
#   - xcodegen (brew install xcodegen)
#   - Xcode ▸ Settings ▸ Accounts 에 Apple 계정 로그인. 배포 인증서는 Xcode 가 클라우드에서
#     관리하므로 `security find-identity` 에 안 보여도 정상이다. 로그인이 풀려 있으면
#     "No Accounts" / "No signing certificate" 로 실패한다.
#
# 결과물은 ~/Desktop/한글모아-<버전>/ 에 둔다. 업로드는 Transporter 앱으로 한다.
#
# 주의: 이 저장소가 iCloud 동기화 폴더(~/Documents 등) 안에 있으면 fileprovider 가 빌드
# 결과물에 xattr 을 붙여 codesign 이 "detritus" 로 실패한다. 그래서 빌드·아카이브는
# 저장소 밖 임시 폴더에서 한다(build.sh 와 같은 이유).
set -euo pipefail
cd "$(dirname "$0")/.."

: "${DEVELOPMENT_TEAM:?DEVELOPMENT_TEAM=<팀 ID> 를 넘겨 주세요}"

WORK="$(mktemp -d /tmp/hangulmoa-archive.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
ARCHIVE="$WORK/HangulMoa.xcarchive"

echo "▶ 프로젝트 생성 (xcodegen)"
xcodegen generate --quiet

VERSION="$(sed -n 's/^ *MARKETING_VERSION: *"\(.*\)"/\1/p' project.yml)"
OUT="$HOME/Desktop/한글모아-$VERSION"

echo "▶ 아카이브 (Release, 유니버설, 팀 $DEVELOPMENT_TEAM)"
xcodebuild -project HangulMoa.xcodeproj -scheme HangulMoa -configuration Release \
    -derivedDataPath "$WORK/dd" -archivePath "$ARCHIVE" \
    DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" -allowProvisioningUpdates \
    archive | grep -E "error|warning: |ARCHIVE (SUCCEEDED|FAILED)" || true
[ -d "$ARCHIVE" ] || { echo "오류: 아카이브가 만들어지지 않았습니다." >&2; exit 1; }

echo "▶ 내보내기 (App Store Connect 용 .pkg)"
cp AppStore/ExportOptions.plist "$WORK/ExportOptions.plist"
/usr/libexec/PlistBuddy -c "Add :teamID string $DEVELOPMENT_TEAM" "$WORK/ExportOptions.plist"
mkdir -p "$OUT"; rm -f "$OUT"/*.pkg     # 폴더는 지우지 않는다(스크린샷 등을 함께 둔다)
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$OUT" \
    -exportOptionsPlist "$WORK/ExportOptions.plist" -allowProvisioningUpdates \
    | grep -E "error|EXPORT (SUCCEEDED|FAILED)" || true

PKG="$(ls "$OUT"/*.pkg 2>/dev/null | head -1 || true)"
[ -n "$PKG" ] || { echo "오류: .pkg 가 만들어지지 않았습니다." >&2; exit 1; }

echo "▶ 검증"
APP="$ARCHIVE/Products/Applications/한글모아.app"
codesign --verify --deep --strict "$APP"
lipo -info "$APP/Contents/MacOS/HangulMoa"
echo "  서명: $(codesign -dvv "$APP" 2>&1 | sed -n 's/^Authority=//p' | head -1)  (내보낸 .pkg 안의 앱은 Apple Distribution 으로 다시 서명된다)"
pkgutil --check-signature "$PKG" | sed -n '2,4p'

echo "✅ 완료: $PKG"
echo "   Transporter 앱을 열어 이 파일을 끌어다 놓으면 업로드됩니다."
