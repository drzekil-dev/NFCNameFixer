import Foundation

// FolderAccess 단위 테스트 — 감시 폴더 권한(북마크) 저장·복원.
// 실패가 있으면 비정상 종료(exit 1)한다. 설정은 전용 도메인에 쓰고 끝나면 지운다.

var failures = 0
func check(_ name: String, _ ok: Bool, _ detail: String = "") {
    print(ok ? "PASS: \(name)" : "FAIL: \(name) \(detail)")
    if !ok { failures += 1 }
}

let suite = "nfcnamefixer-access-test-\(getpid())"
let defaults = UserDefaults(suiteName: suite)!
defer { defaults.removePersistentDomain(forName: suite) }

let fm = FileManager.default
let root = (NSTemporaryDirectory() as NSString).appendingPathComponent("nfcaccess-\(getpid())")
try! fm.createDirectory(atPath: root, withIntermediateDirectories: true)
defer { try? fm.removeItem(atPath: root) }
// 북마크는 실경로(/private/var/…)로 풀리므로 비교도 실경로로 한다.
let base = String(cString: realpath(root, nil))
let nfdName = "\u{1100}\u{1161}\u{11B7}\u{1109}\u{1175}"   // 감시 (NFD)
let folder = base + "/" + nfdName
try! fm.createDirectory(atPath: folder, withIntermediateDirectories: true)

func savedBookmarks() -> [String: Data] { (defaults.dictionary(forKey: "folderBookmarks") as? [String: Data]) ?? [:] }

// 1) 북마크가 없는 경로는 그대로 돌려준다(샌드박스 밖의 기존 사용자).
check("북마크 없는 경로는 그대로", FolderAccess(defaults: defaults).restore(paths: [folder]) == [folder])
check("복원만으로는 설정을 쓰지 않음", savedBookmarks().isEmpty)

// 2) 권한 저장 → 복원
FolderAccess(defaults: defaults).grant(path: folder)
check("권한 저장", savedBookmarks().count == 1)
check("복원하면 같은 경로", FolderAccess(defaults: defaults).restore(paths: [folder]) == [folder])

// 3) 폴더 이름이 바뀌어도(NFD→NFC 포함) 따라간다 — 정규화만 다른 경로는 같은 폴더로 취급.
try! fm.moveItem(atPath: folder, toPath: base + "/tmp-rename")
try! fm.moveItem(atPath: base + "/tmp-rename", toPath: base + "/" + nfdName.precomposedStringWithCanonicalMapping)
let afterNormalize = FolderAccess(defaults: defaults).restore(paths: [folder])
check("NFC 로 이름이 바뀐 폴더: 목록 1개 유지", afterNormalize.count == 1 && afterNormalize[0] == folder, "\(afterNormalize)")

// 4) 폴더를 다른 이름으로 옮기면 새 경로로 갱신된다.
let moved = base + "/moved-folder"
try! fm.moveItem(atPath: afterNormalize[0], toPath: moved)
let afterMove = FolderAccess(defaults: defaults).restore(paths: afterNormalize)
check("옮겨진 폴더를 따라감", afterMove == [moved], "\(afterMove)")
check("북마크도 새 경로로 다시 저장", savedBookmarks().keys.sorted() == [moved], "\(savedBookmarks().keys.sorted())")

// 5) 폴더가 삭제되면 경로를 그대로 남긴다(사용자가 목록에서 지울 수 있게).
try! fm.removeItem(atPath: moved)
check("삭제된 폴더는 목록에 남김", FolderAccess(defaults: defaults).restore(paths: [moved]) == [moved])

// 6) 중복 제거, 권한 해제
check("같은 폴더 중복 제거", FolderAccess(defaults: defaults).restore(paths: [moved, moved]) == [moved])
FolderAccess(defaults: defaults).revoke(path: moved)
check("권한 해제", savedBookmarks().isEmpty)

if failures == 0 { print("\n✅ 접근 권한 테스트 전체 통과") } else { print("\n❌ 실패 \(failures)건"); exit(1) }
