# Play Together Assistant v1.0

Starter SwiftUI project for iPhone. Target: iOS 16.0+.

## Included
- Vietnamese dark interface with four sections: Câu cá, Bắt bọ, Đập đá, Thẻ.
- Persistent settings using `@AppStorage`.
- Photo picker for importing a screenshot for later, user-initiated analysis.
- No game automation, game memory access, teleporting, auto-selling, or anti-cheat bypass.

## Build
1. Open `PlayTogetherAssistant.xcodeproj` in Xcode on a Mac.
2. Select the `PlayTogetherAssistant` target.
3. Set a unique Bundle Identifier under Signing & Capabilities.
4. Select your Apple development team (or a signing workflow you control).
5. Choose an iPhone device and build/run, or use Product > Archive to export an IPA where your signing setup permits.

## Important iOS limitation
An ordinary iOS app cannot continuously read another app's screen or inject touch events into Play Together while it runs in the background. The included photo picker only imports an image after the user selects it. eSign can sign an already-built IPA; it does not compile Swift source into an IPA.

This starter has not been built or tested in Xcode in this environment.
