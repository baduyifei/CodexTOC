import Foundation

@main struct Tests {
    static func main() {
        var count = 0
        func check(_ ok: Bool, _ label: String) {
            precondition(ok, label)
            count += 1
        }
        check(MarkerLabel.matches("跳转到用户消息 1，已收藏此轮对话", position: 1), "bookmarked")
        check(MarkerLabel.matches("Jump to user message 1, bookmarked turn", position: 1), "bookmarked English")
        check(!MarkerLabel.matches("跳转到用户消息 10", position: 1), "no prefix matches")
        check(!MarkerLabel.matches("收藏此轮对话", position: 1), "navigation only")
        let a = Bubble(id: 1, y: 45, height: 1)
        let b = Bubble(id: 2, y: 90, height: 62)
        let c = Bubble(id: 3, y: 370, height: 105)
        let d = Bubble(id: 4, y: 844, height: 0)
        func page(_ rows: [Bubble], start: Bool = false, end: Bool = false) -> Page {
            Page(top: 45, bottom: 680, bubbles: rows, atStart: start, atEnd: end)
        }
        let mid = page([a,b,c,d])
        check(mid.target(.previous, cursor: b) == a, "previous")
        check(mid.target(.next, cursor: b) == c, "next")
        check(mid.target(.previous, cursor: c) == b, "reverse from centered row")
        check(mid.target(.next, cursor: c) == d, "mounted offscreen")
        check(mid.target(.previous, cursor: nil) == a, "tolerance")
        check(mid.target(.next, cursor: nil) == c, "tolerance")
        check(mid.target(.next, cursor: Bubble(id: 3, y: 99, height: 105)) == c, "manual scroll")
        check(!mid.visible(a) && !mid.visible(d) && mid.visible(c), "clipping")
        check(page([b,c], start: true).target(.previous, cursor:nil) == nil, "home boundary")
        check(page([b,c], start: true).target(.next, cursor:nil) == c, "after home")
        check(page([b,c], end: true).target(.previous, cursor:nil) == c, "from end")
        check(page([b,c], end: true).target(.next, cursor:nil) == nil, "end boundary")
        check(page([b,c], end: true).target(.previous, cursor:c) == b, "reverse near end")
        check(page([]).target(.next, cursor:nil) == nil, "no mounted prompts")
        check(page([b,c]).discovered(forward:true, excluding:[2]) == c, "remount next")
        check(page([a,b]).discovered(forward:false, excluding:[2]) == a, "remount previous")
        check(page([b]).discovered(forward:true, excluding:[2]) == nil, "overlap")
        check(mid.stride < mid.bottom - mid.readingLine, "overlapping pages")
        for code: UInt16 in [115,116,119,121,36,126] {
            for flags in 0..<32 {
                let result = Gate.accepts(front:flags & 1 != 0, enabled:flags & 2 != 0,
                    modified:flags & 4 != 0, editing:flags & 8 != 0, inThread:flags & 16 != 0, code:code)
                check(result == (flags == 19 && [115,116,119,121].contains(code)), "event gating")
            }
        }
        for top: CGFloat in [-400, 0, 66, 1200] {
            for offset in -20...60 {
                let d = TopAlignment.delta(top: top, anchor: top + CGFloat(offset))
                check(d == (abs(offset-12) <= 2 ? 0 : Int32(12-offset)), "top correction")
            }
        }
        check(TopAlignment.delta(top: 66, anchor: -393) == 471, "previous offscreen")
        check(TopAlignment.delta(top: 66, anchor: 957) == -879, "one cross-screen gesture")
        check(TopAlignment.delta(top: 66, anchor: 7000) == -4096, "bound large jumps")
        for x: CGFloat in [1290.8, 1291, 1291.2] {
            check(PromptIndicator.frame(right: x, top: 66) == CGRect(x: 1296, y: 78, width: 4, height: 38), "steady indicator")
        }
        print("PASS \(count) checks")
    }
}
