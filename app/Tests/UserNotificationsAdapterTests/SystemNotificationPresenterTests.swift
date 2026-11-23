import Foundation
import MessagingDomain
import Testing
import UserNotifications
@testable import UserNotificationsAdapter

@Suite struct SystemNotificationPresenterTests {
    @Test func aPhotoIsNamedForItsFormat() {
        #expect(SystemNotificationPresenter.fileExtension(of: Data([0x89, 0x50, 0x4E, 0x47, 0x0D])) == "png")
        #expect(SystemNotificationPresenter.fileExtension(of: Data([0xFF, 0xD8, 0xFF])) == "jpg")
    }

    @Test func noPhotoMeansNoAttachment() {
        #expect(SystemNotificationPresenter.content(for: notification).attachments.isEmpty)
    }

    private let notification = MessageNotification(
        messageID: MessageID("m1"),
        conversationID: ConversationID("c1"),
        title: "Sam",
        body: "Pub at 7?"
    )

    @Test func contentCarriesTheWordingAndGroupsByConversation() {
        let content = SystemNotificationPresenter.content(for: notification)

        #expect(content.title == "Sam")
        #expect(content.body == "Pub at 7?")
        #expect(content.threadIdentifier == "c1")
    }

    @Test func anOrdinaryMessageOffersOnlyReply() {
        let content = SystemNotificationPresenter.content(for: notification)

        #expect(content.categoryIdentifier == "message")
        #expect(SystemNotificationPresenter.oneTimeCode(from: content.userInfo) == nil)
    }

    @Test func aMessageWithACodeOffersToCopyIt() {
        let withCode = MessageNotification(
            messageID: MessageID("m2"), conversationID: ConversationID("c1"), title: "Bank",
            body: "Your code is 482913", oneTimeCode: "482913"
        )

        let content = SystemNotificationPresenter.content(for: withCode)

        #expect(content.categoryIdentifier == "message.code")
        #expect(SystemNotificationPresenter.oneTimeCode(from: content.userInfo) == "482913")
        #expect(SystemNotificationPresenter.conversationID(from: content.userInfo) == ConversationID("c1"))
    }

    @Test func aClickFindsItsWayBackToTheConversation() {
        let content = SystemNotificationPresenter.content(for: notification)

        #expect(SystemNotificationPresenter.conversationID(from: content.userInfo) == ConversationID("c1"))
        #expect(SystemNotificationPresenter.conversationID(from: [:]) == nil)
    }
}
