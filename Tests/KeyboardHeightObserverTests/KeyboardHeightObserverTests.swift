import XCTest
@testable import KeyboardHeightObserver

final class KeyboardHeightObserverTests: XCTestCase {
    func testInit() throws {
        XCTAssertEqual(KeyboardHeightObserver().height, 0)
    }
}

#if os(iOS)
import Combine
import UIKit

extension KeyboardHeightObserverTests {
    @MainActor
    func testKeyboardShowAndHideUpdateHeight() async {
        let observer = KeyboardHeightObserver()
        observer.setSink()

        let shown = expectation(description: "Publishes the keyboard height")
        let hidden = expectation(description: "Resets height when the keyboard hides")
        let observation = observer.$height.dropFirst().sink { height in
            if height == 240 { shown.fulfill() }
            if height == 0 { hidden.fulfill() }
        }
        defer { observation.cancel() }

        NotificationCenter.default.post(
            name: UIResponder.keyboardWillShowNotification,
            object: nil,
            userInfo: [UIResponder.keyboardFrameEndUserInfoKey: NSValue(
                cgRect: CGRect(x: 0, y: 400, width: 320, height: 240)
            )]
        )
        await fulfillment(of: [shown], timeout: 2)
        XCTAssertEqual(observer.height, 240)
        guard observer.height == 240 else { return }

        NotificationCenter.default.post(name: UIResponder.keyboardWillHideNotification, object: nil)
        await fulfillment(of: [hidden], timeout: 2)
        XCTAssertEqual(observer.height, 0)
    }
}
#endif
