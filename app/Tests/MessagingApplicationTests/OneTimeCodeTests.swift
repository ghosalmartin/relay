import MessagingApplication
import Testing

@Suite struct OneTimeCodeTests {
    @Test(arguments: [
        ("Your verification code is 482913", "482913"),
        ("G-123456 is your Google verification code.", "123456"),
        ("Use 4821 to sign in. Don't share it.", "4821"),
        ("Your code: 123 456", "123456"),
        ("Your code: 123-456", "123456"),
        ("Your Monzo login code is 12345678", "12345678"),
        ("OTP 905112 for your payment of £12.50", "905112"),
        ("Your PIN is 7731", "7731"),
        ("On 12/11/2026 your code is 4821", "4821"),
        ("Code 2026 expires in 10 mins. Ref 4821-998", "2026"),
    ])
    func findsTheCode(message: String, code: String) {
        #expect(OneTimeCode.find(in: message) == code)
    }

    @Test func prefersSixDigitsWhenThereAreSeveralNumbers() {
        #expect(OneTimeCode.find(in: "Order 4821: your code is 905112") == "905112")
    }

    @Test(arguments: [
        "Pub at 7?",
        "Your order 48213 has shipped",
        "Meet at 1830 by the station",
        "Call me on 07700 900001 about the code",
        "Your code is ABC-XYZ",
        "That'll be £1234.50, verify the total",
        "Phone +447700900001, login help",
        "",
    ])
    func ignoresMessagesWithoutACode(message: String) {
        #expect(OneTimeCode.find(in: message) == nil)
    }
}
