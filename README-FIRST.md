# Within Recorder: first iPhone test

Goal: prove one thing only.

Press Record, lock the iPhone, put it in a pocket, walk and talk. The recording must still be there when you stop.

## What is in this starter kit

- `WithinRecorder/WithinRecorderApp.swift`
- `WithinRecorder/ContentView.swift`
- `WithinRecorder/RecorderManager.swift`
- `Docs/Info-plist-additions.xml`

This is starter code for Xcode on Daniel's Mac. It has not been compiled here, because this workspace is not a Mac and has no Xcode. The first Mac build may show small errors. Send Dora a screenshot of any red error and we fix it together.

## Create the Xcode project

Do only these steps first. Stop when the empty app runs on the iPhone.

1. On the Mac, open Xcode.
2. Choose **Create New Project**.
3. Choose **iOS**, then **App**.
4. Product Name: `WithinRecorder`
5. Interface: **SwiftUI**
6. Language: **Swift**
7. Save it somewhere easy, for example Desktop.
8. Connect the iPhone to the Mac with a cable.
9. In Xcode, select the iPhone as the run destination.
10. Press the Play button.
11. If the iPhone asks, tap **Trust** and enter the passcode.
12. If Xcode asks about Developer Mode, follow the iPhone prompt: Settings, Privacy & Security, Developer Mode.

Tell Dora when the empty app opens on the iPhone. Do not paste code yet if this step fails. Send a screenshot.

## Add the starter code

After the empty app runs:

1. In Xcode, open `WithinRecorderApp.swift` and replace its contents with the file in this kit.
2. Open `ContentView.swift` and replace its contents with the file in this kit.
3. Add a new Swift file named `RecorderManager.swift` and paste the file in this kit.
4. Select the project, then the app target.
5. Open **Signing & Capabilities**.
6. Turn on **Automatically manage signing**.
7. Team: choose Daniel's Personal Team.
8. Bundle Identifier: use a unique name, for example `com.okowithin.withinrecorder`.
9. Add capability: **Background Modes**.
10. Tick **Audio, AirPlay, and Picture in Picture**.
11. Open the app `Info.plist` and add the keys from `Docs/Info-plist-additions.xml`.
12. Press Play again.

## First tests, in order

### Test 1: one minute, phone in hand

Record for one minute. Stop. Play it back. Share the file if needed.

### Test 2: five minutes, locked

Start recording. Lock the phone. Put it in a pocket. Walk and talk for five minutes. Unlock and stop.

Check: full five minutes saved, no silent gap.

### Test 3: thirty minutes, locked

Same test for thirty minutes with dogs, wind, and pocket movement.

### Test 4: interruption

While recording locked, receive a call or start other audio. Stop after. Check what saved and whether the app warned or resumed.

Do not trust it for a real long journal until Test 3 passes.

## Current starter behaviour

- Records AAC `.m4a`, mono, speech-friendly settings.
- Saves in one-minute segments for the first tests, so a failure loses at most about one minute.
- Keeps the audio session active for background recording after recording starts in the app.
- Listens for audio interruptions and route changes.
- Shows elapsed time, segment count, status, and latest files.
- Lets Daniel share the saved segment files.

## Later, after the proof works

- Live Activity on Lock Screen and Dynamic Island.
- Better start, stop, and warning sounds.
- Join segments into one file.
- Transcribe after stopping.
- Send transcript to Within journal.
- Reflection and walking-home path.
