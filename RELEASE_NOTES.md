## TTAccessible 2.0 beta 4 (build 70)

### Stream Source Mixer

- During live audio sharing, press **Command–Option–A** and choose **Stream Source Mixer**, or use the button above the channel mixer.
- Choose an input by name. Volume ranges from 0% to 200%. Pan ranges from full left through centre to full right. Changes affect listeners immediately. Stereo playback is needed to hear separation.
- Applications selected together have separate controls. Sources added during a broadcast start at 100% and centre. Existing settings remain in place.
- At centre, stereo channels stay separate. At either extreme, both channels are combined on the chosen side. Whole-computer audio also has these controls and still blocks additional sources.
- **Reset This Source** restores only that input. **Done** keeps the settings until the broadcast ends. The mixer does not change your saved settings for other listeners or apply to file and URL streams.

### Whole-Mac audio

- All audio from this Mac now buffers 120 ms of incoming sound before mixing to absorb uneven delivery. This adds a small delay. Other source-only mixes retain their original timing.
- On the Core Audio process tap path, loud overlapping sounds are limited before integer conversion to reduce clipping. When you stop, the audio log reports how much peak reduction occurred. It does not store the audio.
- Tested with simulated delays and stereo peaks. Live listener testing is still needed.

Requires macOS 13 or later. Signed for Sparkle updates. The app is ad hoc signed and has not been notarised by Apple. macOS may block manual launch.

## TTAccessible 2.0 beta 3 (build 69)

### Streaming options

- Press **Command–Option–A** to start sharing audio. Press it again while streaming to open **Streaming Options**. The keystroke alone no longer ends your broadcast.
- Choose **Add Another Source** to bring another app, VoiceOver or an audio input into a live mix. Select only the new sources. Your current sources keep playing, and the mix retains its monitoring and mute settings.
- Choose **Stop Streaming** to end the whole broadcast, including sources added later. Choose **Cancel** to keep streaming unchanged.
- While sharing all computer audio, playing a file or streaming a URL, the dialog offers Stop Streaming and Cancel. To change to whole-computer audio, stop first and start a new stream.
- VoiceOver announces successful additions. Mac Help includes the updated workflow and keyboard shortcut.

### Beta testing

Expandable sources use the mixer even with one input, which can add a small audio delay. Check timing and levels before a live event. This build requires macOS 13 or later. It is locally signed and has not been notarised by Apple.

## TTAccessible 2.0 beta 2 (build 68) — 12 December 2026

**Requires macOS 13 Ventura or later on Intel or Apple silicon.** Monterey users can continue using [1.13.0](https://github.com/blindsoftlgtm/ttaccessible/releases/tag/v1.13.0).

### Install TeamTalk Extensions

- Open **TTAccessible → Install Extension**. Choose **From a File** for a local .ttx package or **From a Link** for a direct HTTPS download.
- **From a Source** comes with [TTAccessible Extensions](https://github.com/blindsoftlgtm/TTAccessible-Extensions) built in. Choose Download to browse it or enter the URL of another public GitHub repository. The default returns each time the dialog opens.
- Choose a file and release tag. Only .ttx files attached to published regular releases appear. A repository with no eligible packages shows an empty-list message.
- Review the actions before installing. A package with the same name prompts you to replace the installed version. Open **Extensions** to run tools or remove a package. Only install packages from authors you trust.

### What extensions can do

- Open user accounts, bans and server properties with your existing permissions. Conversation Recaps remains built in and available with Option–Shift–Command–R.
- Run a custom Apple Intelligence prompt against text you enter. Results stay in the tool window. Extensions have no automatic access to chat, microphone audio or credentials and cannot post messages.
- Apple Intelligence tools and Recaps require macOS 26 or later, a compatible Mac and an available on-device model. Check generated text before sharing it.

### Create and publish tools

The [Python SDK guide](https://github.com/blindsoftlgtm/TTAccessible-Extensions#readme) and Mac Help include code you can adapt. Python runs when you build a package. The app reads the resulting data without executing Python. To distribute a tool through From a Source, attach its .ttx file to a published release in your own public GitHub repository.

### Installation

The app is locally signed and has not been notarised by Apple. macOS may block manual launch or request microphone and speech permissions again.

## TTAccessible 2.0 beta 1 (build 67) — 12 December 2026

**Support for macOS 12 Monterey has ended. This beta requires macOS 13 Ventura or later.** If you use Monterey, stay on [TTAccessible 1.13.0](https://github.com/blindsoftlgtm/ttaccessible/releases/tag/v1.13.0). The updater excludes Monterey from this beta. If you manually copy the app onto a Monterey Mac, macOS blocks normal launch and displays its compatibility alert.

**Conversation Recaps requires macOS 26 or later on an Apple Intelligence-capable Mac with Apple Intelligence enabled and the on-device model ready.** The rest of TTAccessible remains available on supported Intel and Apple silicon Macs. Speech features also require an available on-device speech recogniser for your Mac’s current locale.

### Start a recap

- Join a channel, then open Shortcuts → Conversation Recaps or press **Option–Shift–Command–R**. Choose channel chat, voice, or both.
- Get everyone’s consent before starting. **Notify channel and start** posts a message identifying you and the selected features. Capture waits for server confirmation. When a new listener joins, capture pauses for another notice. If the notice fails, recaps stay off.
- Chat covers channel messages from the current visit. Voice begins after confirmation and includes incoming speakers and your transmitted voice. Earlier speech cannot be recovered. Private messages, media streams and microphone preview audio are excluded.
- Voice transcription is disabled in channels marked as prohibiting recording. Speech recognition may miss words, especially during overlapping speech. The beta warns if it falls behind.
- Closing the window leaves the channel recap active. Use **Stop recaps** to stop collecting and send a stop notice. An unexpected disconnect can prevent delivery of that notice. Changing channels clears the current conversation.

### Read, listen and ask

- Choose **Summarise conversation** for a detailed overview of topics, decisions, commitments and open questions. For a narrower recap, select messages in the Conversation tab.
- **Ask about this recap** accepts typed questions and follow-ups. To dictate, mute your TeamTalk mic, stop streaming and choose **Speak question**. Use the Mac’s default microphone for up to 30 seconds. Choose **Finish speaking**, check the text, then choose **Ask**.
- Choose a reading voice from those macOS exposes to apps. **Read aloud** reads the recap or question exchanges. **Stop reading** interrupts playback. Some Siri voices are unavailable to third-party apps. Use headphones to avoid sending playback through a live microphone.
- Save a recap with private notes to this profile on your Mac. Reopen it from the View menu, ask questions about the saved summary or delete it. Saved recaps contain the summary and notes. Recaps does not save raw audio or the full transcript. Add a question exchange to the notes explicitly to keep it.

### Share deliberately

- Choose **Prepare channel post** to copy the current summary into an editable preview. Review the destination and text before confirming. Only the preview is posted. Private questions and notes stay out unless you copy them in.
- A recap can be inaccurate. Check names, decisions and quotations against the original conversation before sharing. Saved recaps from earlier sessions cannot be posted directly.

### Installation and beta limitations

Enable **Include beta versions** in this fork’s update preferences or download **ttaccessible-2.0.0-beta.1-67.zip** under Assets. Source archives contain code only. The beta uses English recap controls and notices. The update ZIP is signed for Sparkle. The app is ad hoc signed and has not been notarised by Apple. macOS may block manual launch or request microphone and speech permissions again.

## TTAccessible 1.13.0 (build 66) — 11 December 2026

This stable release of the blindsoftlgtm fork brings together the changes since 1.12.0. It runs on Apple silicon and Intel Macs with macOS 12 or later. Head tracking requires macOS 14 or later and compatible headphones.

### Microphone access and monitoring

- TTAccessible checks the current macOS microphone decision. If you have already granted this copy access, the app continues without requesting it again. If access is denied or restricted, it respects that decision.
- While the permission dialog is open, repeated presses of the microphone shortcut no longer queue extra toggles. Concurrent requests share a single prompt. The app checks the system decision again after you respond.
- **Permission after an update:** macOS identifies the app by its code signature. This build is ad hoc signed and has not been notarised by Apple. macOS may ask again after replacing the app. If access is denied, review TTAccessible under System Settings → Privacy & Security → Microphone.
- **Use built-in microphone array** in Audio preferences selects the Mac’s built-in input. Turn it off to return to your previous microphone, even after restarting. If that device is unplugged, the selection stays visible. The M5 MacBook Pro presents one combined mono signal, so this setting cannot produce independent stereo channels.
- A microphone waiting for a disconnected device no longer turns itself back on after you cancel that choice. Reconnecting an audio device restores its saved routing. Changing output alone avoids restarting the microphone.

### Head tracking and the mixer

- Select compatible Bluetooth stereo headphones such as AirPods Max, connect to a server, then press **Command–Shift–T** or enable **Head tracking for voices** in Audio preferences. VoiceOver announces the setting and status. Allow motion access if asked.
- Face forward and choose **Recentre voices** to set your listening direction. Incoming speakers get positions across a horizontal arc. Turning your head changes the delay and level at each ear. A manual pan setting overrides the automatic position.
- Head tracking affects incoming voices only. Media playback and your local microphone monitor keep their ordinary mix. If motion stops, voices return to ordinary stereo. This is a custom horizontal effect with no height tracking.
- **Command–5** opens the channel mixer. Arrow-key changes stop when you release the key. Double presses announce the final result, and an empty channel tells you nobody else is there. Guest volume and pan can be recalled by nickname.
- On multichannel devices, choose a stereo output pair or a single mono output. The mixer crossfades when switching channels. Choose a mono input, stereo pair or mono mix for capture. The app remembers routing per device.
- Sound effects follow system output changes. Echo cancellation adapts its reference signal when the microphone and playback channel counts differ.

### Streaming

- **Option–Command–A** opens a searchable list of apps and devices or stops a running stream. Combine multiple sources, expand a device to choose its inputs and find successful selections under Recently Used. Checked sources remain visible, and VoiceOver announces their state.
- **Option–Command–U** accepts supported web pages as well as direct media URLs. The app includes Python and yt-dlp to resolve pages and can update the extractor separately. Availability depends on the site.
- **Option–Command–S** selects a media file. **Option–Command–M** pauses or resumes files and mutes or unmutes live sources. Live sources use higher-quality local encoding, and the combined mix reduces peaks to limit clipping.
- App capture can follow newly started audio processes. The app waits for audio before updating a tap, distinguishes capture failures from missing devices and preserves saved combinations whose identifiers contain a plus sign.

### Files and announcements

- Uploads and downloads allow macOS to adjust network buffers. This removes a fixed limit that slowed large transfers, particularly on distant servers. Actual speeds still depend on both connections.
- Upload announcements use the nickname when a complete server roster shows a single matching login. With a shared login or partial roster, you hear the account. With no account, you hear the filename.
- Removal events announce the filename. TeamTalk supplies the original uploader’s account but does not identify the person who deleted the file. When your own deletion succeeds, you receive a separate confirmation.

### Channels, speaking turns and administration

- **User → Transmit Control** lets authorised operators manage voice, channel messages, video, desktop sharing and media streaming. In classroom channels you can grant rights to individuals or the whole channel. The app confirms each change.
- Push-to-talk and streaming check transmit rights. In single-speaker channels, you can take repeated turns. Sounds and announcements tell you your queue position and when your turn begins or ends.
- Channel settings include classroom, operator-only listening, hidden channels, operator passwords, speaking delays and voice and media time limits. Editing preserves the existing codec. Codec controls explain why they are unavailable while people are in the channel.
- You can sort channels by creation order. Login honours the account’s initial channel, including hidden channels.
- Editing an account preserves settings outside the form. Failed administration commands report server errors. Accounts with no login history display “Never”. Subscription changes send only differences from the server.

### Accessibility, languages and updates

- VoiceOver reads channel rows and topics once, identifies sheet headings and reads the message being typed. Tab visits each master level once. Levels use localised percentages, and microphone changes announce immediately.
- The microphone shortcut works alongside shortcut recording. The About command is available on macOS Monterey. Russian joins English, French and Turkish. Permission descriptions and server error text have expanded translations.
- This fork checks its own signed update feed at launch when automatic checking is enabled. Stable releases are available without selecting **Include beta versions**. The earlier RC is on the beta channel.

### Installation

Use **Check for Updates** in this fork’s beta 8 or RC, or download **ttaccessible-1.13.0-66.zip** from the release assets. The source archives contain the code. Sparkle verifies the update ZIP using the fork’s signing key. macOS may block a manually downloaded app that lacks Apple notarisation.

## v1.13.0-rc (build 65) — 2026-12-11

Press Command-Shift-T on macOS 14 or later to toggle head tracking for voices. VoiceOver reports the setting and tracking status. File announcements no longer credit the uploader for a deletion. Your own successful deletions get a separate confirmation. Shared or unverifiable upload accounts are reported without guessing a nickname.

## v1.13.0-beta.8 (build 64) — 2026-12-11

On macOS 14 or later, select stereo Bluetooth headphones in Audio preferences and enable **Head tracking for voices**. Connect to a server, allow motion access, face forward and choose **Recentre voices**. Incoming voices use horizontal timing and level cues. Manual pan sets the speaker angle. Media and microphone monitoring stay unchanged. Playback returns to the ordinary mix if motion stops. This fork checks for signed updates from blindsoftlgtm/ttaccessible.

## v1.13.0-beta.7 (build 63) — 2026-12-11

In Settings → Audio, turn on **Use built-in microphone array** to select the single input macOS supplies from the three microphones on an M5 MacBook Pro. Turn it off to restore your previous input, even after restarting. If the system default already uses the built-in microphones, you may hear no difference.

## v1.13.0-beta.6 (build 62) — 2026-10-18

One fix, for file transfers.

### Files
- **Uploading and downloading files is much faster.** Transfers were capped at around 500 kB/s whatever your connection, and the further away the server, the lower the cap. The server had nothing to do with it. On my server, a 740 MB file now goes up at 30 MB/s and comes down at 20 MB/s. How much faster it gets for you depends on your connection and on the server's.

### Download
[ttaccessible-1.13.0-beta.6-62.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.6/ttaccessible-1.13.0-beta.6-62.zip)

## v1.13.0-beta.5 (build 61) — 2026-10-11

Two small fixes, both found by Ron.

### Channels
- **The audio codec settings are dimmed when someone is in the channel.** A server refuses to change a channel's codec while anyone is in it, you included, and the bitrate is part of the codec. Before, you only found out after clicking OK, with "Channel has active users". Now the Audio Codec settings are dimmed as soon as the dialog opens, and a line under the heading says why. The official TeamTalk app does the same. To change the codec, wait until the channel is empty.

### macOS 12 Monterey
- **About tt-Accessible should now appear at the top of the app menu.** It was the last item macOS 12 still left out. I could only check it on a newer macOS, so if you're on Monterey, please tell me whether it's there.

### Download
[ttaccessible-1.13.0-beta.5-61.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.5/ttaccessible-1.13.0-beta.5-61.zip)

## v1.13.0-beta.4 (build 60) — 2026-10-08

This beta adds Transmit Control: if you run a channel, you can now decide who may speak, write or stream in it, as in the official TeamTalk app.

### Deciding who may speak
- **Give or take the floor.** Select someone in the channel tree, then choose User > Transmit Control, or use the context menu on that person. You can allow or block channel messages, voice, video, desktop sharing and media file streaming, one by one. A checkmark means the person is allowed.
- **The app confirms each change**, for example "Camille can now speak" or "Camille can no longer speak".
- **In an ordinary channel**, everyone may do everything until you remove a checkmark. **In a classroom channel** it's the other way round: nobody may speak until you allow them, operators included. There, the submenu also offers the same five choices for everyone at once; select the channel itself to see only those.
- You need to be an operator of the channel, or have an account allowed to modify channels. Otherwise the command is dimmed in the User menu and absent from the context menu.
- The classroom checkbox in the channel dialog now points you to Transmit Control, instead of sending you to another app.
- The person isn't told when you change what they may do. The official app doesn't tell them either.

Thanks to radio1975 for asking for it.

### Updates
- **New versions show up as soon as the app opens.** The check used to wait until the app had finished starting up, plus a few seconds. You'll notice the difference from the next update onward.

### Download
[ttaccessible-1.13.0-beta.4-60.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.4/ttaccessible-1.13.0-beta.4-60.zip)

## v1.13.0-beta.3 (build 59) — 2026-10-02

This beta is about channels where people speak one at a time, and about server administration. In those channels you could only speak once; you can now speak as many times as your turn comes, and the app tells you where you stand in the queue.

### Speaking one at a time
Some servers have channels where only one person is heard at a time. You open your microphone, the server puts you in a queue, and it gives you the floor when your turn comes.

- **You can speak more than once in these channels.** Before, your first turn worked, then everything you said afterwards went nowhere, without any warning. It happened in every microphone mode, push-to-talk included.
- **The app tells you when it's your turn.** When the floor comes to you, you hear a sound and "It's your turn to speak". When your turn ends, another sound and "Your turn to speak has ended". While you wait, you hear your position: "You are number 3 in the speaking queue". The official TeamTalk app plays the sounds, but doesn't tell you your position.
- You can turn these announcements off in Preferences > Announcements, under "Speaking turn in a queue".

### Creating and editing channels
- **The channel dialog has everything the official app has.** In addition to what was there before, you can now set:
  - a classroom channel, where only listed people may speak;
  - a channel where only operators hear what is said;
  - a hidden channel;
  - an operator password, which makes anyone joining with it an operator;
  - the delay before the next person in the queue gets the floor;
  - time limits for voice and for media.
- **One thing this app can't do yet**: give or take the floor in a classroom channel. The checkbox says so, and you can manage that list from another client.
- **Editing a channel no longer changes its codec.** A channel using Speex, or with no codec at all, was converted to Opus as soon as you saved it. Changing the topic of a channel with people in it also failed, because the server refuses a codec change while the channel is occupied.

### Server administration
- **Editing an account no longer wipes what the form doesn't show.** Saving an account erased its other settings, including the channels where it is made operator automatically. And if saving failed, the account could disappear entirely while the app still announced it as updated.
- **Errors are shown.** When the server refuses to create, edit or delete an account, you now hear why. "Account updated" and "Account deleted" are only announced when it really worked.
- **An account that has never logged in says "Never".** It used to show a date in 1970, which VoiceOver read as a real date.

### Streaming
- **Streams from a device or an app are encoded at a higher quality on your Mac before they go out.** It costs no extra bandwidth. Thanks to Rocco Fiorentino.

### Known
- We haven't yet tested a turn that ends while you're streaming from a device. If something sounds wrong at that moment, please tell us.

### Download
[ttaccessible-1.13.0-beta.3-59.zip](https://github.com/math65/ttaccessible/releases/download/v1.13.0-beta.3/ttaccessible-1.13.0-beta.3-59.zip)
