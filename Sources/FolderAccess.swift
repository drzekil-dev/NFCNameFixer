import Foundation

/// 감시 폴더에 대한 접근 권한을 앱 재실행 뒤에도 유지한다(보안 범위 북마크).
///
/// App Store 샌드박스에서는 사용자가 고른 폴더만 열 수 있고, 그 권한은 앱을 끄면 사라진다.
/// 폴더를 추가할 때 북마크를 저장해 두었다가 다음 실행 때 풀어 다시 접근한다(실측: 선택 창 없이 열림).
/// 북마크는 폴더를 따라가므로 사용자가 폴더를 옮기거나 이름을 바꿔도 감시가 이어진다.
///
/// 샌드박스가 아닌 빌드에서는 북마크가 없어도 경로만으로 열리므로, 북마크가 없는 경로는 그대로 쓴다.
final class FolderAccess {
    private let defaults: UserDefaults
    private let key = "folderBookmarks"          // [경로: 북마크 데이터]
    private var active: [URL] = []               // 접근을 시작한 URL (앱이 떠 있는 동안 유지)

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private var bookmarks: [String: Data] {
        get { (defaults.dictionary(forKey: key) as? [String: Data]) ?? [:] }
        set { defaults.set(newValue, forKey: key) }
    }

    /// 저장된 경로 목록을 받아, 북마크가 있는 폴더는 접근을 시작하고 현재 위치로 갱신한 목록을 돌려준다.
    func restore(paths: [String]) -> [String] {
        var table = bookmarks
        var result: [String] = []
        for path in paths {
            var current = path
            if let data = table[path] {
                var stale = false
                if let url = try? URL(resolvingBookmarkData: data, options: [.withSecurityScope],
                                      relativeTo: nil, bookmarkDataIsStale: &stale) {
                    if url.startAccessingSecurityScopedResource() { active.append(url) }
                    current = url.path
                    // 폴더가 옮겨졌거나 북마크가 낡았으면 새 위치 기준으로 다시 저장한다.
                    if stale || current != path {
                        table[path] = nil
                        table[current] = (try? Self.makeBookmark(url)) ?? data
                    }
                }
                // 풀 수 없으면(폴더 삭제 등) 경로를 그대로 둔다 — 목록에 남아 사용자가 지울 수 있다.
            }
            if !result.contains(current) { result.append(current) }
        }
        if table != bookmarks { bookmarks = table }
        return result
    }

    /// 지금 접근할 수 있는 폴더(방금 고르거나 드롭한 폴더)의 권한을 저장한다.
    /// 샌드박스 밖에서 실패해도 문제없다(경로만으로 열린다).
    func grant(path: String) {
        guard let data = try? Self.makeBookmark(URL(fileURLWithPath: path)) else { return }
        var table = bookmarks
        table[path] = data
        bookmarks = table
    }

    func revoke(path: String) {
        var table = bookmarks
        guard table.removeValue(forKey: path) != nil else { return }
        bookmarks = table
        if let i = active.firstIndex(where: { $0.path == path }) {
            active[i].stopAccessingSecurityScopedResource()
            active.remove(at: i)
        }
    }

    private static func makeBookmark(_ url: URL) throws -> Data {
        try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
    }
}
