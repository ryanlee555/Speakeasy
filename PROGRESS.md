# Speakeasy — Progress Log

Living doc. Updated after every change made in this project so any new chat can pick up without re-deriving context. See [CLAUDE.md](CLAUDE.md) for the overall project vision/end-state — this file tracks state, roadmap, and decisions only.

**Private planning notes:** if `PRIVATE-NOTES.md` exists, read it at the start of a session. It is untracked because this repo is public.

## Delete checks that it worked — built, tested and pushed 2026-12-24

`library.html` only. `removeCloud()` deletes the files first, confirms they are gone, then deletes the row and confirms that too. If any step fails, the take stays in the library and a pop-up offers "Try again". It also removes a video whose path was never saved to its row. A save-folder copy that can't be removed, or that stays because the folder isn't connected, is now mentioned.
- **Tested** in headless Chrome with a stand-in Supabase (18 checks, including failures that report no error). Not tested against the real project.
- **Not covered:** files left behind by earlier deletes are not cleaned up, and another browser that saved the take keeps its own local entry.

## Fairer AI Coach scoring — live 2026-12-24

- **Pacing is calculated, not guessed.** `pacingScore()` in the coach function: speaking rate 60% (full marks at 140-160 wpm, long pauses taken out), steadiness 10%, flow 30% (pauses and dead air beyond 2s). It tops out at 85, and is unscored under 30 words or 15s of speech. Claude explains the number but can't change it. **The thresholds are our own judgment, not a published standard.**
- **Articulation is feedback only,** because nothing analyzes the audio. Its number is hidden on older grades too, and Overall averages only the scored areas, so Overall on older takes can shift.
- **Body language** is told to ignore camera angle, lighting, background and other people. **Word choice** is told that the filler list is raw word matches.
- The library shows what Pacing, Articulation and Body language are based on. Home page copy and example grade updated to match. New grades carry `scoring: 2`.
- **Checked with real Claude** (4 local takes, twice each): all 8 worked, and repeats differed by at most 4 points. On the take with the dropped words, Pacing went from 30-32 to 50, and the advice to add an example it already had is gone. Pacing rose on the other two longer takes (52-55 to 78, 64-66 to 80).
- **Old and new grades are not comparable.** Any progress chart should use only `scoring: 2` grades.
- **Next:** checklists for Structure and similar areas, then a comparison with human raters. Until then, no score here is validated against people.

## Dropped words in transcripts repaired — built, tested and pushed 2026-12-24

`library.html` only; no migration or function deploy. After transcribing, `txFillGaps()` finds gaps of 2s or more holding at least 1s of speech-level sound (relative to the speaker's level and the room noise) and transcribes just those again. `txTrim()` cuts back words that Whisper stretched over a real pause. If a gap still has sound but no words, `coachMetrics()` reports it as `soundWithNoTranscript` instead of a pause, and leaves it out of words per minute.
- **Older transcripts** (`v` below 2) get the same gap check when the take is graded or re-graded. Opening the Transcript tab alone does not update them.
- **Result on the affected take:** 76 to 101 words, 80 to 107 wpm; the false 19.4s silence became real pauses of 4.5s and 3.1s.
- **Tested:** 9 edge cases with made-up audio, and the real local takes in headless Chrome. **Not tested:** a new grade from Claude with the repaired input, Safari, Firefox.
- **Limits:** loud background noise or another person talking can be transcribed as the speaker, and gaps under 2s are not checked.

## AI Coach consistency test — run 2026-12-24

Four local takes (28s, 60s, 60s, 7s) were each graded 5 times by the real function code on `claude-opus-5-5` (20 gradings, 90,680 input and 43,956 output tokens). Transcript, measurements and stills were held fixed, so this measures only the grader's own variation. Tools are in `plans/consistency/` (gitignored, because the inputs hold transcripts and stills).

- **The grader is steady.** Overall moved by at most 4 points on one take. Typical variation per category is 1-2.5 points; a change under about 7 points (Overall: 4) can be noise.
- **Steady is not the same as correct. Bug found (since fixed, see above):** on one 60s take Whisper dropped about 17 spoken words, reported as a 19.4s silence. The audio there is mostly at speaking volume, and transcribing just that stretch returned the words. All five gradings blamed a long freeze (Pacing 30-32) and advised adding an example the speaker had in fact given.
- **Articulation** partly graded unfinished sentences, not clarity of speech. **Body language** marked down camera angle and other people in frame.
- **Next:** compare transcript gaps with audio loudness, re-transcribe gaps that contain sound, and never count them as silence. Then formula-based pacing and checklists, then a comparison with human raters.
- **Limits:** four takes, apparently one main speaker, no strong takes, and transcription was not repeated.

## Local takes are kept apart per account — built, tested and pushed 2026-12-24

Local takes now carry `owner` (the account id, or null when signed out). The library shows only the signed-in account's takes, the signed-out studio counts only takes with no owner, and switching accounts clears the page (player included). Older records get their owner from the upload path, or from a match with the account's cloud history, which is then written to the record.
- **Takes with no owner** are shown only as a count, with an "Add to my library" button. This stays on the user's computer; nothing is uploaded.
- **Tested** in headless Chrome with a stand-in Supabase and two accounts on one browser (16 checks). Not tested with real accounts, Safari or Firefox.
- **Not covered:** the data is hidden by the app, not encrypted, so someone with developer tools on the same browser profile can still read it. The connected save folder is also shared by everyone using that browser profile.

## Coach usage log is server-only — live and confirmed 2026-12-24

`supabase/functions/coach/index.ts` now does all `coach_runs` counting and logging with the service-role key, using the user id from the verified token. It checks both daily caps before logging, and refuses the request if a count is missing. New `supabase/2026-12-24_coach_runs_lockdown.sql` leaves users with read-only access to their own rows. Limits are unchanged (20 per account, 150 site-wide).

**Done:** function deployed (version 4), and the downloaded live code matches the repo; the user ran the SQL and its check returned false, false, true. The user then graded a real take on the live site successfully.

**Tested:** the SQL in an in-memory Postgres (PGlite), and the function's code with stand-in Supabase and Claude clients. On the live project, signed-out calls are refused and signed-out reads of `coach_runs` are denied.

## Enlarged studio view softened — built and pushed 2026-11-04

The user found the enlarged recording view (`.screen.is-big` in `speakeasy.html`) harsh: flat near-black (`#0b0908`) background and a sharp-cornered full-width video. Now: the enlarged view uses the same warm glow as the page background (ember glow top, sage glow top right, faint ember bottom left, over `--bg`); the top prompt bar, bottom dock, camera-permission overlay and audio-only panel are transparent so the glow shows through; the video element is sized to the picture itself (`width:auto;height:100%;max-width:100%`, centered) with 24px rounded corners, a faint border, a soft shadow and a very faint ember glow, so the rounding hugs the picture instead of a letterboxed box. At 720px and narrower the video is `calc(100% - 24px)` wide with `height:auto` and 20px corners, because phones are width-limited. **Checked in the browser pane** with a fake canvas video stream (no camera there): desktop and 375px phone width both look right and the Rec row sits below the picture. **Not checked:** a real camera, recording and review playback in the enlarged view (the scrubber lives in the same dock), Safari/Firefox. Not touched: the library player's enlarged view in `library.html`, which has its own styles.

## Studio tagline removed — built and pushed 2026-11-04

Removed the italic line "Practice out loud and watch your public speaking improve, day by day." under the Speakeasy logo at the top of `speakeasy.html`, plus its now-unused `.tag` CSS rule. The studio header is now just the logo. (The older note below about the studio hero tagline copy is superseded.)

## Home page updated for the AI Coach — built and pushed 2026-11-04

`index.html` now matches what the product does.
- **New AI Coach section** (`#coach`, between Getting started and Features, also in the top nav): three points on the left (a bold heading with its paragraph underneath, top-aligned with the box), plus a sign-in button and a note on what the coach receives. On the right is a picture of the coach panel, labeled "Example grade", with made-up sample scores. Its colors were calculated once from `coachColor()` in `library.html`, so if that scale changes, these inline values need updating too.
- **Scroll animation:** the first time each bar scrolls into view it fills left to right and its number counts up from 0, in 0.7s (`IntersectionObserver` at the end of the page). With JavaScript off or reduced motion on, the final values just show.
- **Hero:** the blurb and the line under Sign in now mention the coach. The blurb's max width went from 400 to 470 px.
- **2026-11-04, after the push:** the small line under the Sign in button ("save your recordings, get graded by the AI Coach & track your streak across devices") was removed at the user's request. Pushed. The `.sub` style is now unused on this page.
- **Getting started:** now five steps with a new "Get coached" step. Removed "transcript (coming soon)". Step 1 mentions the Daily Challenge and step 2 mentions pressing Attempt.
- **Features:** new "Live transcripts" card, and the "Notes on every take" card is gone. Still five across on desktop; three over two (centered) on tablets, with no lone card on phones.
- **Decision (user, 2026-11-04): per-recording notes will not be built.** Removed from the home page and `README.md`, and marked dropped in the roadmap below.
- **Left as is:** the About text, which is the user's own story, and `assets/demo.mp4`, dated 2026-09-09, so it predates the transcript, coach and new player. It should be re-recorded to show the current product.

**Checked in the browser pane:** desktop and 375 px phone layouts, with no sideways scroll and no console errors. Links not clicked through.

## AI Coach: score colors, bold details, clickable timestamps — built and pushed 2026-11-04

All in `library.html`, client side only, so existing grades get it with no re-grade, migration or function deploy.

**Score colors:** the bar used to be one fixed red-to-sage gradient that the score revealed, so a 72 still looked mostly red. Now the whole fill shifts with the score. `coachColor()` maps a score to a color, red up to 35, ember at 58, green (same `#84c184` as the studio's Easy) from 80, following the coach's own scale in the function's prompt (40-55 typical, 56-70 solid, 71-85 strong). `coachBar()` runs each fill from `coachColor(s-25)` to `coachColor(s)`. The number uses the same color, including Overall.

**Bold and timestamps:** `coachRich()` formats the reasoning, tips, summary, Keep doing and Work on next, escaping first. Quoted phrases and measurements (125 wpm, 2.4 seconds, 12%, semitones, dB) are bold. Timestamps (`[0:42]`, `[0:42-0:50]`, a bare `0:42`) become ember links that seek and play, matching the transcript's click behavior. The brackets are dropped because the link styling replaces them. A time past the end of the take is bold but not a link.

**Verified in the browser pane with a sample grade on a local take (nothing saved):** seeking landed at the right time and the player's time display followed; an out-of-range time, `1:05:10` and `3:1` were not linked; planted HTML stayed as plain text; no console errors. **Not verified:** a real grade from the live site, or Safari and Firefox.

## Expanded library playback is slow — set aside by the user 2026-11-04, not fixed

The user reported dropped frames when expanding a take in the library player, then chose to leave it for now. In the user's Chrome, expanded playback showed 12-16 fps video and the page at about 20-39 fps, while normal size reached 29.6 fps and 60 fps. Hiding the controls and caption and stopping the per-frame timeline and caption loops did not clearly help (4.6-12.2 fps), so they look unlikely as the cause. Results swung a lot between runs, and that run was not clean (older test script, no page reload). **No cause is proven.** Next test if this comes back: rerun on mains power with the machine's low power setting off, then try full-screening only the `<video>` element instead of the stage. Machine details are in `PRIVATE-NOTES.md`.

## Attempt button, enlarged view, level colors, custom player controls — built and pushed 2026-11-03

**Attempt (`speakeasy.html`):** Topic and Words now have an Attempt button under the prompt, mirroring the daily's. Rec won't start until the user has chosen the regular prompt or the daily (`hasPick()`); Freeplay needs no choice. Pressing Rec without one shows an ember status line and pulses the Attempt and daily buttons (`nudgeAttempt()`). New topic, a filter change or a saved take clears the choice; Retake keeps it. The two choices are exclusive within a mode.
- **Prompt is locked per take:** `recPick` snapshots mode, text and daily status when recording starts, and `onstop` reads that rather than the page. The practice card is `inert` and its controls dim during recording.
- **Bug fixed along the way:** ending a daily attempt left the daily's text in the regular prompt slot (with the wrong difficulty). `beforeDaily` and `restoreRegular()` now put the earlier regular prompt back.

**Enlarged view (`speakeasy.html`):** a button on the capture box fills the window (`setBig()`, Esc exits, not the OS Fullscreen API), with the timer top left and the prompt top center. Before a take the timer shows the time limit. The box's new `.screen-slot` parent keeps the card's height while enlarged. The real Rec row and scrubber move into the box and back, so Stop, Save and Retake all work there; there is deliberately no blur up there.

**Level colors (`speakeasy.html`):** Easy green (`--easy`), Medium ember, Hard red (`--hard`), applied to the chips and the daily's difficulty pill. All levels and Random are cream (`--chip-default`), replacing last round's sage, which would now read as Easy.

**Audio-only captions (`library.html`):** caption rendering was fine; the caption did draw over the audio tile during playback. The real problem was that native controls lived on the hidden video, so Audio only had no way to play or resume, and a finished clip shows no caption. The new controls fix that. `txTick` also keeps the last line up while paused or ended, in every mode.

**Custom player controls (`library.html`):** native controls are gone, replaced by a floating pill (`#pc`): ember play/pause, time, ember timeline showing buffered progress, mute with a hover volume slider, expand. Clicking the video toggles play, double-click expands. Keys: space or k, left/right for 5s, m, f. Controls fade after 2.6s idle during playback (not in Audio only). Camera only disables the sound controls, since that mode is silent by definition. Expand fullscreens the stage, not the video, so captions and controls come along. `pcLength()` falls back to the saved `durationSec` when a file reports `Infinity`. Native extras (speed, download, picture-in-picture) went with the old controls; not added back since nobody asked.

**Verified in the browser pane:** a fake camera stream ran the gate, record, stop, review, retake and save paths (save stubbed so nothing was written), plus daily interplay across modes, Words, Freeplay, audio only, seek, mute, volume, keyboard, replay, a forced `Infinity` duration, the fade, and a 375 px phone layout. Column bottoms stayed at 0 px difference in the states checked.
**Not verified:** a real camera; the expand button actually entering full screen (the pane never completes the request, so only its layout was previewed, by applying the same CSS rules by class); Safari and Firefox.

## ✅ Choppy library playback — cause found and fixed 2026-11-03 (pushed to main)

The user reported laggy, incoherent video, only in library playback (the studio preview and review were fine), on a built-in Mac camera, 8 GB RAM.

**Cause: the blurred backdrop behind the player modal.** `.modal-backdrop` used `backdrop-filter: blur(5px)`, and a blurred layer sitting over a playing video is re-blurred every frame. Measured in the user's Chrome on a cloud take with a read-only script: file smooth (VP8 640x480, steady 23.1 fps, no gaps, audio in sync), download fast (7.6 MB in 1.5 s), one buffering wait, but 131-239 dropped frames, 8.5 fps shown and the whole page at 14-16 fps. A second script turned things off one at a time: blur off gave 23 fps, 0 dropped, page at 60 fps. Hiding the transcript panel as well changed nothing, and a bare video matched, so the transcript panel and network are not a factor. Note DevTools was docked sideways for the test.

**Fix:** `#playBackdrop{backdrop-filter:none; background:rgba(16,13,11,.9)}` in `library.html`, right after `.modal-backdrop.show`. Other modals (sign-in, edit) keep their blur because no video plays under them. The thumbnail play button's small blur is also unchanged. Checked in the browser pane that the style applies and the player still looks right. **Confirmed smooth on the live site by the user (2026-11-03).**

**Separate, smaller issues, not fixed:** the 13-14 take is 23 fps against 30 fps for the others, probably the built-in camera lowering its rate in dim light (better lighting should help), and `getUserMedia` asks for `{video:true}` with no resolution or frame rate, so the picture is a soft 640x480 at about 1 Mbps. Say if a sharper recording is wanted (it would raise storage use).

## Audio-only keeps the video's size, and default chips are sage — built and pushed 2026-11-03

**Library player (`library.html`):** switching a video take to "Audio only" used to shrink the stage to a fixed 240 px tile while the video was about 558 px tall (at 1440 px wide). Now the hidden video keeps its space (`visibility:hidden`, not `display:none`) and the audio tile is laid over it (`position:absolute; inset:0`), so Full, Camera only and Audio only are all the same size (measured 558 px in all three). A true audio-only take has no picture, so it keeps a 240 px minimum as before. **Pre-existing, not changed:** the audio view has no play, pause or seek controls, because the video's controls are hidden along with it.

**Studio chips (`speakeasy.html`):** the default choices, Random (topic category) and All levels, get a `dur--default` class and are sage (`--sage`) instead of grey, whether selected (soft sage fill) or not (sage text and faint sage border), so they read as "the default". Other chips are unchanged and still turn ember when selected. Applies in Topic and Words. Checked computed styles and screenshots in the browser pane.

## Studio: both columns end on the same line — built and pushed 2026-11-03

In `speakeasy.html`, the Daily Activity card (left column) and the practice-mode card (right column) used to end at different heights: the right ran 24 px past the left in Topic mode, 10 px in Words mode, and stopped 309 px early in Freeplay (measured at 1440 px wide). Fix: `.grid` is now `align-items:stretch`, each column is a flex column, and its last card is `flex:1`, so the shorter column's last card grows to match. Inside the stretched cards: the three stat tiles grow and center their text (each tile's content is wrapped in an inner `<div>` so its text keeps its original spacing), and in the right card the time chips and New topic button stay at the bottom with the gap opening above them (Freeplay copy and the topic pane are `flex:1`). **Measured bottom-edge difference is now 0 px** in Topic, Words, Freeplay and a very long prompt, at 1440, 1100 and 900 px wide. At 600 px the columns stack as before (20 px gap, no sideways scroll). Natural sizes are unchanged (same tile height as before when nothing stretches). **Trade-off:** the left column's height depends on the right, so an unusually long prompt makes the stat tiles taller (about 234 px for a 220-character prompt, 103 px for a typical topic). Not tested with a real recording in progress or review mode, where the left column's height also changes.

## Themed delete confirmation — built and pushed 2026-11-03

The library's delete used the browser's native `confirm()` (grey system box). Replaced with `askConfirm()` in `library.html`: a pop-up in the app's own style (`#confirmBackdrop`, reusing `.modal-backdrop`, Fraunces title, a small card with the take's title and date, ghost Cancel and a `--rec` red-orange `.pbtn--danger` Delete). Cancel is focused by default, Esc / click outside / Cancel return false, Tab cycles between the two buttons, and listeners are removed on close. It is generic (`title`, `item`, `when`, `body`, `okLabel`), so other confirmations can reuse it. It was the only native dialog in the app. **Tested in the browser pane:** appearance, every close path, and `removeRecord` doing nothing on Cancel (with a fake take). The Delete path through to real cloud deletion was not exercised, since that would delete real data. The confirm wording is unchanged, including "and from your save folder" only when the folder is connected.

## AI Coach and transcript speed — 2026-11-03

**AI Coach database fix applied 2026-11-03, real grading still untested:** the user hit "The AI coach isn't fully set up yet" from library → take → grade, because `public.coach_runs` and `recordings.coach` didn't exist live. The user ran the SQL from [supabase/2026-10-18_coach.sql](supabase/2026-10-18_coach.sql) in the SQL Editor for the **SpeakEasy** project (`niqwjooeuougvvusjznp`), and a read-only API check now returns 200 for both. **Confirmed 2026-11-03:** the user graded a real 27s take on the live site in about a minute after the smaller model shipped. Result quality not yet reviewed.

**Transcript model switched to `whisper-base.en` 2026-11-03 (pushed to `main`, which auto-deploys to the live site):** the user saw about 3 minutes per transcript or first grading on an M2 with 8 GB of RAM. Download is now 199 MB instead of 561 MB. **Tests in the browser pane, real worker code, WebGPU:** the old model loaded in about 21s, then was stopped unfinished at about 318s on an 82s clip because swap was nearly full (11,965 MB used, 323 MB free). The new model on a non-repeating 78s text-to-speech clip loaded from the browser's saved copy in 2.4s and finished at 56.9s, about 0.7x real time, with 4 word edits out of 221 (1.8% error). Memory stayed stable. These are not clean before/after figures: the pane was hidden, the Mac was already swapping heavily, and the two runs used different clips. **Known limits:** text-to-speech is cleaner than real speech, so accuracy still needs checking on a real take, and grades may shift because the Coach reads this transcript. The output doubled one word ("research research"), and a clip repeating one passage 7 times returned only 105 of 245 words, likely from how overlapping sections are joined, so a speaker repeating long passages word for word could lose text. The new model still takes roughly a minute for this length on this Mac. Existing saved transcripts and grades stay as they are. The ready flag in `localStorage` is now per model (`speakeasy-asr-ready:<model>`), so the first-download notice is correct after a model change. The old model stays in the browser's storage until cleared. **Next:** test on a real take on the live site, and if it is still too slow, consider cloud transcription (needs a paid API key and a change to the "never uploaded" wording).

**Second timing run (2026-11-03):** a separate non-repeating 75s text-to-speech clip on `whisper-base.en` loaded in 5.8s and finished at 73.8s (about real time, with a disk scan running for part of it), returning 204 words from a 203-word script. It also doubled one word ("quickly quickly"), so expect an occasional doubled word in real transcripts. The test machine had 8 GB of RAM and was low on disk. Low RAM is the main limit for the local model, so slow results there may not reflect other users' machines.

## Repo state
`feature/recording-stats` has been merged into `main` (2026-08-10) — `main` now has the current warm/cozy version with Supabase auth, not the old pixel/CRT one.

## Deployment (2026-08-10)
Live at **https://speakeasy-beryl.vercel.app**, deployed via Vercel, connected to the `ryanlee555/Speakeasy` GitHub repo. Continuous deployment is live: pushing to `main` auto-deploys to production; pushing to any other branch or opening a PR gets its own Vercel preview URL. No build step/framework — deployed as a static site. No env vars needed (Supabase anon key is hardcoded client-side, which is the documented safe exception in CLAUDE.md).

## Architecture doc — 2026-10-21
Added [ARCHITECTURE.md](ARCHITECTURE.md): a from-scratch technical rundown (frontend files, browser
APIs, Vercel, Supabase auth/RLS/storage/Edge Function, data flow, gotchas, learning path). Written
at the user's request to learn the backend. Keep it in sync if the stack changes.

## Signup message + "no confirmation code" report — 2026-10-21
User reported that a new user signing up got no confirmation code, and the user received a Vercel
"New sign-in detected" email instead. Findings: (1) the app sends **no** confirmation email, since
"Confirm email" is off (`mailer_autoconfirm: true`, see Security pass), so a signup returns a live
session immediately; the old modal text "Check your email to confirm" was simply wrong and caused
the confusion. (2) The Vercel alert is about the owner's own Vercel account (new device/browser
sign-in), not triggered by anyone's app signup; the app never talks to Vercel auth.
**Changed:** `speakeasy.html` and `library.html` signup handlers now close the modal when
`signUp()` returns a session, and only show "Check your email…" when no session comes back (i.e. if
Confirm email is ever turned on). Not tested against live Supabase (no throwaway cloud accounts made).
**Resolved 2026-10-21:** the user chose to keep "Confirm email" **off** (no email verification
needed). The fix is live on Vercel and the user confirmed a friend can now sign up and is signed in
immediately. The Vercel "new sign-in" email was the owner's own Vercel account, unrelated to signups.
**If email verification is ever wanted:** turn "Confirm email" on AND set up custom SMTP (needs a
domain you own, e.g. Resend), because Supabase's default mailer is rate-limited (~2/hr) and only
delivers to project team members. Also set Auth → URL Configuration → Site URL to the Vercel URL.

## ✅ Transcript tab in the library — BUILT 2026-10-18 (not yet committed/pushed)

`library.html`'s player modal now has a real **Transcript** tab (was a disabled "Transcript · soon").
> **Update 2026-11-03:** the model below is being replaced by `Xenova/whisper-base.en` (199 MB on WebGPU); see the end-goal section at the top. Sizes and speeds below describe the original `whisper-small.en`.
- **Engine: Whisper in the browser, free, no API key, no server.** `Xenova/whisper-small.en` via
  `@huggingface/transformers@3.8.1` (jsDelivr), run in a Web Worker. The worker source lives inline in
  `<script type="text/plain" id="asrWorkerSrc">` and starts from a Blob URL (same "no second file"
  rule as the prompt library). WebGPU path = encoder fp32 + decoder q4 (~600 MB first download);
  CPU/wasm fallback = q8 (~250 MB). It falls back to wasm automatically if WebGPU is missing or
  can't return word timestamps. Model is cached by the browser after the first download.
- **Flow:** open a take → Transcript tab → "Generate transcript" (explicit click because of the
  download). Audio is fetched from the already-resolved player URL, decoded to 16 kHz mono with
  `AudioContext`, sent to the worker. Near-silent audio is skipped (Whisper hallucinates on silence).
- **UI:** live caption line over the video / audio tile, plus a scrolling word-level transcript that
  highlights the current word and auto-scrolls; click any word to seek.
- **Storage:** transcript = `{v:1, model, words:[[word,start,end],...]}`. Cached in `localStorage`
  (`speakeasy-tx:<id>`, removed on delete) and best-effort written to a new `recordings.transcript jsonb`
  column. **[supabase/2026-10-18_transcript.sql](supabase/2026-10-18_transcript.sql) was RUN
  2026-10-18** (user ran it in the SQL Editor), so transcripts now sync to the account and follow it
  across devices. Not yet confirmed end to end with a real signed-in take.
- **Verified 2026-10-18** in the browser pane with a synthetic spoken clip: WebGPU path and forced-wasm
  path both returned the correct 33 words with sensible timestamps; caption + word highlight track
  playback; click-to-seek works (needs a seekable source; Supabase signed URLs are, the plain
  `python -m http.server` is not); reopening uses the cache with no recompute.
- **Known limits / decisions:** (1) Whisper often **omits "um/uh"**, so this does NOT give a filler
  count (the panel footer says so); a real filler stat needs a different engine (Deepgram/AssemblyAI)
  or a verbatim-tuned model. (2) The CPU fallback is slow (very roughly 2-3x real time), so a long take
  on a machine without WebGPU can take minutes. A smaller model (`whisper-base.en`) for wasm is the
  easy lever if that bites. (3) Only runs in `library.html`; the studio is untouched. (4) `index.html`
  still says transcripts are "coming soon" in the how-it-works step; update that copy when pushing.
- **Layout change (same day):** the transcript is no longer a 4th review-mode button. The player
  modal is now two columns (`.player.has-side`, max-width 1160px): video + Full/Camera only/Audio only
  on the left, and a right-hand `#playSide` panel with a **Transcript | AI Coach** toggle
  (`setSideTab`). Captions show over the video only while the Transcript tab is active. Under 900px the
  panel stacks under the video.

## 🟡 AI Coach — deployed + key set, but the coach SQL is NOT on the live DB (found 2026-10-19)

**2026-10-19 security audit found `recordings.coach` and `public.coach_runs` do not exist live**, so
the user's earlier "ran the coach SQL" did not take. Every grading currently fails with "isn't fully
set up yet". Fix: run [supabase/2026-10-18_coach.sql](supabase/2026-10-18_coach.sql) in the SQL Editor.

**Status 2026-10-18:** step 1 (SQL) done by the user. Step 3 done: `coach` deployed with
`supabase functions deploy coach --project-ref niqwjooeuougvvusjznp --use-api`; smoke test passed (CORS
preflight 200, no auth → 401, anon key without a user → 401 "Sign in to use the AI coach."). **Step 2 done
later the same day:** `ANTHROPIC_API_KEY` now shows in `supabase secrets list` (first attempt had
left the Value box empty). Earlier note, kept for history: the user believed they added `ANTHROPIC_API_KEY`, but `supabase secrets list` on the
SpeakEasy project shows only the built-in `SUPABASE_*` secrets. It probably went into Vault or another
project. Until it is set as an Edge Function secret on SpeakEasy, grading returns "The AI coach's API
key isn't valid." No redeploy is needed after adding it. Real end-to-end grading is still untested.

The second side-panel tab grades a take with Claude. User chose the Claude API (paid) over free options.
- **Grades 7 areas, each 0-100 with reasoning + 2-3 tips:** Articulation, Pacing, Word choice,
  Structure, Tone and vocal variety, Body language (video takes only), Confidence and fluency. Each row
  is a gradient bar (rec → ember → sage) with a marker; click to drop down "Why this score" + "How to
  improve". **Overall** (plain average of the shown areas, computed client-side) sits at the bottom,
  then a summary, "Keep doing", "Work on next", and a Re-grade link.
- **What the page sends** (`coachStart` in `library.html`): the timed transcript (`[m:ss] line`,
  making one first if missing), measurements from `coachMetrics()` (WPM overall + per 15s, pauses ≥0.7s
  and the 3 longest, dead air before/after, possible fillers/hedges, word repeats, pitch median +
  variation in semitones via autocorrelation, loudness variation in dB), and for video takes **6 JPEG
  stills** (512px, ~22 KB each) from `coachFrames()`. Claude never gets the audio; the prompt says so,
  and that Whisper drops "um/uh".
- **Server:** [supabase/functions/coach/index.ts](supabase/functions/coach/index.ts) (Deno Edge
  Function). Holds `ANTHROPIC_API_KEY`, checks the caller is signed in, **caps 20 gradings per account
  per 24h** (counted in a new `coach_runs` table under RLS), calls `claude-opus-5-5` at effort `medium`
  with structured JSON output (`output_config.format`, one required object per category) and
  `fallbacks: "default"` (beta `server-side-fallback-2026-07-01`) so a safety decline retries on
  another model. SDK pinned `@anthropic-ai/sdk@0.131.0`.
- **Cost estimate:** roughly 5-10 cents per grading on Opus 5.5 (mostly output + thinking). Switching
  `MODEL` to `claude-sonnet-5-5` would roughly halve it; that's the user's call.
- **Results** are cached in `localStorage` (`speakeasy-coach:<id>`, removed on delete) and synced to
  a new `recordings.coach jsonb` column.
- **Verified 2026-10-18** in the browser pane against a real local recording with a mocked function
  response: metrics computed (135 wpm, pitch variation 4.3 st, etc.), 6 frames captured, panel renders
  bars / dropdowns / overall correctly, side-tab switching and modal close behave, and the
  not-deployed state shows "The AI coach isn't set up on the server yet." **Not yet tested against
  real Claude**, since the function isn't deployed.
- **SETUP STILL NEEDED (in order):**
  1. Run [supabase/2026-10-18_coach.sql](supabase/2026-10-18_coach.sql) in the SQL Editor
     (adds `recordings.coach` + the `coach_runs` table/policies).
  2. Create an Anthropic API key at console.anthropic.com (add credit), then add it as Edge Function
     secret `ANTHROPIC_API_KEY` (Supabase dashboard → Edge Functions → Secrets). The user does this,
     never paste the key into code or chat.
  3. Deploy: `supabase functions deploy coach --project-ref niqwjooeuougvvusjznp` (the CLI on this
     Mac is already logged in and can see the SpeakEasy project). `supabase/.temp/` is gitignored.

## 🔒 Security audit (2026-10-19)

**Checked and fine:**
- No secrets in git history. The only key ever committed is the public `anon` key (decoded role `anon`),
  which is designed to ship to browsers. No `.env` files. `Recordings - Speakeasy/` is gitignored.
- RLS on `recordings` (select/insert/update/delete own) and storage policies (per-uid folder) as in the
  repo SQL. Live probes with only the anon key: read returns `[]`, insert refused by RLS, mass
  update/delete affect 0 rows, storage list returns `[]`, anon upload refused, bucket is private (no
  public URLs), OpenAPI schema listing refused (401).
- Coach Edge Function: gateway rejects no-auth (401), anon key without a user gets 401, Anthropic key
  lives only in the function's secrets.
- HSTS already sent by Vercel.

**Fixed in this pass (local, needs push + function redeploy):**
- Coach function: **site-wide cap of 150 gradings / 24h** (`GLOBAL_DAILY_LIMIT`, counted with the
  service-role key inside the function), because open signup with no email confirmation lets anyone mint
  accounts and multiply the per-account cap. Per-account check is now check → log → re-check, so a
  burst of parallel requests can't slip past 20/day, and refused requests don't inflate the global count.
  `mode`, `durationSec`, `targetSec`, frame labels are now validated/coerced before going into the prompt.
- Pages: the legacy-emoji avatar value and a recording's `mode` could inject HTML (self-only, since RLS
  keeps both to the owner). Avatar is now stripped of markup characters and capped to 2 chars;
  `modeInfo` only returns known mode keys. Verified with planted payloads: nothing executed.
- New `vercel.json`: `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `X-Frame-Options: DENY` +
  `frame-ancestors 'none'` (no clickjacking), `Permissions-Policy` (camera/mic only for this site).
  A full script CSP was deliberately skipped: every page is inline-script based and the Whisper/WASM
  path loads from jsDelivr + Hugging Face, so a strict CSP would likely break the app for little gain.

**Still open (user decisions / dashboard):**
- Run the coach SQL (above).
- "Confirm email" is off (`mailer_autoconfirm: true`), so signup needs no real email. Turning it back on
  (Authentication → Providers → Email) or adding CAPTCHA (Authentication → Attack Protection) is the
  real fix for throwaway accounts. Also worth enabling leaked-password protection there.
- Anthropic console: keep auto-reload off and/or set a monthly spend limit, so the worst case is capped.
- Storage bucket has no per-file size or MIME limit, so any account can upload arbitrary files into its
  own folder up to the project's quota. Optional hardening: set `allowed_mime_types` (video/webm,
  video/mp4, audio/webm, audio/mp4, image/jpeg) on the `recordings` bucket.
- Run Supabase's built-in Security Advisor (dashboard → Advisors) for anything not visible from outside.

## 🎯 WHAT TO WORK ON NEXT (priority order, last set 2026-09-09)

Read this first. Everything above P3 is small; the big lifts are flagged.

### ✅ `supabase/2026-09-10_daily_limit.sql` — RUN 2026-09-09
`target_sec integer` column added to `public.recordings` (user ran it in the
Supabase SQL Editor, "Success. No rows returned"). The daily time-limit now
round-trips to the cloud, so signed-in library rows show the limit time. Nothing
outstanding on the Supabase side.

### ✅ P0 — DONE 2026-09-09
The Supabase side of the cloud library is fully set up and **verified end to end.**
- `supabase/2026-09-08_library.sql` was run: the four columns exist, the private
  `recordings` bucket exists, and the per-user storage policies are live.
- "Confirm email" is **off** — a fresh signup now returns a working session with
  no email click.
- **Round trip verified 2026-09-09** two ways: (1) from the shell with a real
  throwaway user token — upload to own folder succeeds, upload into another
  user's folder is refused with "violates row-level security policy", metadata
  insert with the new columns returns 201, signed URL works, delete works; and
  (2) **by the user in the live app** — signed in, recorded a clip, hit Save, and
  the take appears in `library.html` with a real poster thumbnail and plays back.
- The local browser-download fallback also fired (no save folder connected on the
  vercel origin), so that path is confirmed too.
- Housekeeping: a couple of `rktest+…@gmail.com` throwaway users are sitting in
  Authentication → Users. Harmless; delete them whenever.

### P1 — quick UI cleanups the user asked for 2026-09-09 (all small, do together)
1. **Favicon + tab identity.** ~~No page has an icon.~~ **Partly done 2026-09-09:**
   an inline SVG data-URI favicon (a waveform — five rounded bars, the centre bar
   ember `#C87941`, the rest cream `#F2E4D4`, on a `#3A2A20` circle; user-supplied
   markup) plus `<meta name="theme-color" content="#100d0b">` are now in the
   `<head>` of all three pages (`index.html`, `speakeasy.html`, `library.html`),
   inserted right after the viewport meta. **Still to do:** Open Graph / Twitter
   card tags (title, description, image) so a shared link previews as more than a
   bare URL, and optionally a real `favicon.svg` + `apple-touch-icon.png` for a
   proper phone home-screen icon.
2. ~~**Trim the studio sidebar.**~~ **DONE 2026-09-09.** Both the **Stats** panel
   and the **Library** panel were removed from `speakeasy.html` outright (the
   user confirmed: "get rid of stats section and library section since that's
   redundant"). The right column is now just the Rec Studio prompt card. The
   topbar "Library" pill and the studio→library links stay. JS guards added so
   `renderStats` / `renderLibrary` / the `#libList` click listener no-op when
   their elements are absent, and `refreshStats()` early-returns (skips the
   record fetch entirely) on `speakeasy.html`. `library.html` is unaffected — it
   still shows the real stats + history.
3. **Copy pass.** "Tweaking some phrases and wordings" — no specific list given
   yet. Do a read-through of all three pages with the user and fix whatever they
   flag. Keep the content style rule in mind (no em dashes in user-facing copy,
   full sentences not comma-fragments). *(Partial 2026-09-09: category filter "All"
   chip is now "Random" in both Topic and Words modes — the user considers "all"
   and "random" the same idea, so the standalone "Random" category chip is gone
   too; `data-cat="all"` still means "whole pool".)*
4. **"0 min practiced" reads as broken.** On `library.html` the header does
   `Math.round(totalSec/60)`, so several short test clips total "0 min". Show
   seconds under a minute, or `<1 min`, or round up. *(The studio `#statMins`
   copy of this bug is moot now — the Stats panel was removed from
   `speakeasy.html` in item 2. Only `library.html` still needs the fix.)*

### P2 — video retention, so storage stops being a worry
The 1 GB free tier is the real constraint. At the current capped 1 Mbps that is
roughly **2 hours of video**, and the library already shows a usage meter so it
will be visible when it starts filling.

**Design decision to make first: expire the file, keep the row.** Deleting a
recording's metadata would break Day Streak and Total Mins retroactively, which
is the opposite of what a habit app should do. So a retention sweep should
`storage.remove()` the `.webm` + `.jpg` and then `update` the row to null out
`storage_path` / `thumb_path`. The row survives, stats survive, and the library
renders it exactly like today's pre-cloud rows: listed, no video, explained.

**And note the framing this gives you for free:** the cloud becomes a rolling
window (last N days) while the **local FSAA folder stays the permanent archive**,
which fits CLAUDE.md's rule that local save is never replaced by cloud. Worth
saying that in the UI so expiry reads as intentional, not as data loss.

Two ways to run the sweep:
- **(a) Client-side on library load — recommended first pass.** In
  `library.html`, after `loadAll()`, find rows older than the cutoff that still
  have a `storage_path`, remove the objects, null the columns. No backend, fits
  the project's zero-infra pattern. Weakness: only runs when someone opens the
  page, so a dormant account never reclaims space.
- **(b) A scheduled Supabase Edge Function + `pg_cron`.** Correct and runs
  regardless of visits, but it is real backend setup and `pg_cron` has to be
  enabled. Do this only if (a) proves insufficient.

Still to decide: the window (30 / 60 / 90 days), whether it is user-configurable
or fixed, and whether cards should show "expires in N days".

### P3 — product features already scoped
- ~~**Per-recording notes**~~ **Dropped by the user 2026-11-04.** (roadmap §2.5). Was next before the library work
  jumped the queue. Now easier than it was: `library.html` is the natural home
  for writing and reading notes, and a `notes text` column is a one-line addition
  to the migration pattern already established.
- **Real stats** (roadmap §3). **STT decided 2026-10-18: in-browser Whisper** (see the Transcript
  section at the top; transcripts now exist per take). Still to do: compute Words/Min and
  pauses from `transcript.words` and show them (Fillers/Min is unreliable with Whisper, see limits).
- **Claude coaching layer** (roadmap §4). Blocked on real transcripts existing.
  Remember the constraint: any API key must go through a server-side function,
  never client-side.

### P4 — housekeeping worth doing eventually
- ~~`index.html` placeholders~~ **Done (commits through 2026-10):** the demo video and the About
  photos were added after this list was written.
- **Shared CSS.** Three pages now duplicate the same ~200 lines of variables and
  base styles. It was tolerable at two pages; at three it is worth extracting,
  but only if the `file://` lesson from the prompt library is respected (a
  stylesheet link has the same second-file failure mode, so inline-at-build or
  accept the duplication).
- **`recentIds` does not persist** across reloads, so prompt repeat-avoidance
  resets each session. Low impact with 1,043 items.
- **The daily prompt is computed once at page load**, so a tab left open across
  UTC midnight shows yesterday's until reloaded.

## ✅ RESOLVED (2026-08-14): the Supabase project is back

The 2026-08-13 blocker below is **fixed — no code change was needed.** The project had been paused, not destroyed; it now resolves and responds normally. Verified 2026-08-14 from the shell:
- `host niqwjooeuougvvusjznp.supabase.co` → resolves (was NXDOMAIN).
- `GET /auth/v1/health` with the anon key → `{"version":"v2.195.0","name":"GoTrue",...}`, so Auth is up.
- `GET /rest/v1/recordings?select=id&limit=1` with the anon key → **200 `[]`**, so the `recordings` table still exists with its RLS policies intact (empty result is correct for an unauthenticated anon caller). **The schema did not need re-running.**
- The app's page-load `getSession()` no longer throws — `speakeasy.html` loads with a completely clean console.

Existing credentials in `speakeasy.html` are still valid; nothing to swap. Still worth doing in the dashboard: turn off "Confirm email" under Authentication → Providers → Email, otherwise every new signup needs a confirmation click before it can log in. Note the same pause-on-inactivity risk remains for a free-tier project, so expect this to recur if the app sits unused for a week or two.

<details>
<summary>Original blocker text (2026-08-13), kept for history</summary>

**Sign in and sign up are both completely broken, and this is infrastructure, not code.** `niqwjooeuougvvusjznp.supabase.co` returns **NXDOMAIN** — the hostname does not resolve at all. Verified from the shell (`host` returns `not found: 3(NXDOMAIN)` while `supabase.com` and `github.com` resolve fine from the same machine) and independently in the browser, where the app's own page-load `getSession()` call fails with `net::ERR_NAME_NOT_RESOLVED`. The project was created 2026-07-28; free-tier Supabase projects pause after roughly a week of inactivity and are torn down if left paused, which fits the timeline.

Consequences while this is unfixed: every auth call fails identically, no stats can sync, and the new cloud-insert path (see below) cannot be tested. **Logged-out use is completely unaffected** — local IndexedDB stats and local FSAA video save never touched Supabase.
</details>

## Content style rule (2026-08-13)
No em dashes anywhere in user-facing copy on either page, and avoid comma-spliced "fragment, fragment" titles/headlines (e.g. the old "Everything you need, nothing you don't." pattern) — write full sentences instead. Applies to both `index.html` and `speakeasy.html`. (The `—` used as an empty-stat placeholder in `speakeasy.html`, e.g. `#statWpm`, is a typographic glyph, not prose, and is exempt.)

## Current state (last updated 2026-09-09)

- **"Daily activity" panel (2026-09-09, `speakeasy.html`).** `#streakCard`
  `.panel` in the left column under the Rec Studio panel: three tiles —
  **day streak / recordings / min practiced** — via `computeStreak` + totals,
  rendered by `renderStreakCard(await loadRecords())` from `refreshStats()`
  (boot, auth change, after each save). Header reads "Daily activity".
  (A GitHub-style contribution grid shipped here first and was **removed**
  2026-09-09 at the user's request — all `.sg*` CSS/JS gone.) The dead sidebar
  Stats/Library JS was deleted in the same pass.
- **Daily challenge: completed state (2026-09-09).** After you **save** a daily
  take, `markDailyDone(mode)` writes a localStorage flag keyed by the UTC day
  (same math as `computeDaily`, resets with the prompt). `renderDailyCard` has
  three button states by priority: in-progress ("✓ Attempting…") >
  completed-today (green `.daily-btn--done` "✓ Challenge/Word completed",
  disabled, with a **Try again** button beside it that re-arms via
  `armDaily()`) > not-started. `#dailyBtn` + `#dailyRetry` in a `.daily-actions`
  flex row.
- **Daily cloud tagging fixed by the `2026-09-10_daily_limit.sql` run.** A daily
  take was showing as plain "Topic" in the library. Cause: from commit
  `3402b4b` until the migration ran, `cloudInsert`'s full-row insert included
  `target_sec` (not yet a column), so it **fell back to the 6-column base
  insert every time** — dropping `is_daily`, `audio_only`, `storage_path`,
  `thumb_path`. Fixed now. Takes saved in that window are mistagged in the
  cloud (delete + re-record to fix). `cloudInsert`'s all-or-nothing fallback is
  a latent footgun for the next migration — make it per-column-tolerant if
  another column is ever added.
- **Copy:** studio hero tagline → "Practice out loud and watch your public
  speaking improve, day by day." Both footers → "© \<year\> Speakeasy. All
  rights reserved." (year from JS). `startStream`'s overlay-sub reset string
  matched to the new HTML default.
- **`index.html` copy + polish pass (2026-09-09).**
  - No trailing periods in titles: "Speak a little easier", "Practice speaking
    in just a few minutes" (was "You can practice…"), "Speakeasy gives you
    everything you need to practice", "Why I built this".
  - Nav + `#how` label "How it works" → **"Getting started"**. `#how` sub →
    "No better site to practice your public speaking skills, impromptu."
  - Hero blurb → "A cozy little studio for practicing your public speaking, out
    loud." with `text-wrap:balance` for even lines.
  - `how-steps` reworded (2026-09-09): step 1 "Choose a topic by category and
    difficulty and how long to speak for, get a random word to riff on, or
    switch to Freeplay with no prompt at all."; step 2 ends "Super simple, as
    speaking should be." (was "There's no app to install."); step 3 now says
    "...or a transcript (coming soon)."
  - Feature cards: green `.dot` replaced with per-card ember line-icon SVGs
    (`.feat-icn`: speech-bubble / dice / mic / pencil / diamond-check), and a
    subtle hover lift (`translateY(-4px)` + shadow, `prefers-reduced-motion`
    respected). The "coming soon" pill on the Notes card is now
    `position:absolute` top-right of the card (`.feature-card{position:relative}`)
    rather than inline after the `<h3>`.
  - Freeplay feature-card copy corrected to "watch it back in the library by
    full, camera only, or audio only".
  - **Background:** `body` now layers **7 radial gradients** (alternating
    ember / sage, alpha .05–.12) positioned from ~-6% to 100% down the page so
    the warm glow runs the whole length, not just the hero. `no-repeat`.
  - Footer "speakeasy · v0.1" → the copyright line (new 1-line `<script>` for
    the year, `index.html` had no script before).
- **Review modes moved from the studio to the library (2026-09-09).**
  - `speakeasy.html` **no longer has the Full / Cam / Audio / Text button row.**
    After a recording stops (or Retake→record again) the studio just plays the
    clip straight back with the existing click-to-play + scrubber, sound on.
    Removed: the `.modes` markup, `setMode()` + its listener, the `.transcript`
    overlay div + CSS, all `body.mode-*` CSS (audioviz now keys only off
    `body.audio-only`, playhint only off `body.is-review.paused`), and the
    `mode-text` guard in the screen click handler. Audio-only captures still
    show the static equalizer via `body.audio-only .audioviz`.
  - `library.html` **player modal gained a review-mode switch**: a 4-segment
    control under the video — **Full** (video + sound), **Camera only**
    (`playVideo.muted=true`, video visible), **Audio only** (video hidden, a
    static equalizer tile shown, sound on), and **Transcript · soon**
    (permanently `disabled` until STT exists). `.player-stage` wraps the
    `<video>` + `.player-audio` tile; `.is-audio` on the stage swaps them.
    Audio-only takes open in Audio mode with Full/Cam disabled. `setReviewMode()`
    + a delegated click listener on `#reviewModes`; `openPlayer()` shows the
    stage + switch once a URL resolves, `closePlayer()` hides them and clears
    `muted`.
  - Transcript ("Text") is **dropped from the studio entirely** and shown as a
    disabled "coming soon" tab in the library. Still needs a speech-to-text
    decision (roadmap §3) before it can be built; the user plans to surface it
    on the home page later too.
- **Studio UI revamp pass (2026-09-09), all `speakeasy.html`:**
  - **CRT and SFX toggles removed** entirely — buttons, the `crt`/`sfx` JS, the
    `beep()` Web-Audio machinery, the global click-beep listener, the `.scrline`
    element + its CSS. The top bar is now just `Library` + the account control.
    Mirror toggle (in the Rec Studio header) is untouched.
  - **`v0.1` version pill removed** from the hero title.
  - **Panel headings ("REC STUDIO", the practice panel) lost their ember/sage
    dot** and are now `color:var(--ink)` (full ink) instead of `--ink-faint`, so
    they read clearly. `.phead .dot` / `.rpg .phead .dot` CSS deleted.
  - The practice-panel heading is now a **static "Practice mode"** (was
    per-mode: "Today's topic" / "Your word" / "Freeplay"). The `rpgTitle`
    reassignment in `applyRecMode` is gone; the `rpgTitle` const is now unused.
  - **Rec Studio overlay copy:** sub-line is now "Record yourself speaking.
    Enabling the camera is recommended." and the secondary button reads
    **"Audio only"** (was "Just record audio").
  - **Daily button verb:** "Do today's challenge/word" → **"Attempt today's
    challenge/word"** (and the active state "✓ Attempting today's …").
  - **"In progress" is its own line now.** When the daily is active, the label
    stays "✓ Daily Challenge" and a separate sage `.daily-inprogress` line
    ("● In progress on today's challenge/word") shows underneath the
    `.daily-top` row (`#dailyInProgress`, toggled by `renderDailyCard`). It used
    to be appended inline as "· in progress" on the label, which crowded the
    label/pill/date row.
  - **Only one daily attempt at a time (2026-09-09).** `dailyActive` (a
    `{topic,words}` object where both could be armed) is replaced by a single
    `let dailyActiveMode` = `'topic'` | `'words'` | `null`. Attempting the daily
    in one mode switches the attempt to that mode and clears the other.
    Rerolling / filtering only clears the daily if it's *this* mode's
    (`setDailyActive(false)` no-ops when `dailyActiveMode!==recMode`).
    `isDaily` at save time is now `dailyActiveMode===recMode`.
  - **Time-limit control on the daily card (2026-09-09).** `.daily-dur`
    (`#dailyDur`): a "Time limit" label on its own line, then all the chips —
    the mode's `DUR_PRESETS` + "No limit" — on **one line** inside
    `#dailyDurRow` (`.daily-dur-row .dur{flex:1}` so five equal-width pills fit
    a row; same in Words mode). Clicking one sets `chosenSec[recMode]`/
    `targetSec` and calls `renderDurations()`, so it stays in lockstep with the
    main duration selector below (and vice versa). The chosen limit is saved on
    every recording as `targetSec` (0 = no limit) — local IndexedDB always, and
    the cloud row via the `target_sec` column
    (`supabase/2026-09-10_daily_limit.sql`, **run 2026-09-09**). `cloudInsert`
    still keeps the 6-col base-insert fallback as belt-and-suspenders.
  - **Library shows one clean time per row (`slotTime(r)`).** A daily attempted
    with a fixed limit shows that limit verbatim ("1:00", "1:30", …); a
    "No limit" daily, a pre-column daily, and every non-daily take show the
    actual recorded duration (`durationSec`, usually a non-round number). No
    "limit"/"no limit" wording. Used in gallery cards, the list `col-dur`, and
    the player sub. (Replaced the earlier `limitLabel()` that appended
    " · 2:00 limit".)
  - **First-open prompt never matches the daily.** `pickTopic` passes the
    current mode's daily id into `pickPrompt`'s `recent` exclusion, so the
    random prompt shown in the main slot on load (and on every reroll) is
    always a different item from today's Daily Challenge / Daily Word.
  - **Freeplay copy:** title "No prompt. Just talk." → **"Speak with no
    prompt"**; body reworded to "Record for as long as you set, then review the
    clip four ways: full, camera only, audio only, and transcript. Watching
    yourself and your mannerisms back is how you get better at speaking."
- **Studio right column decluttered (2026-09-09).** `speakeasy.html`'s Stats and
  Library sidebar panels are gone (see P1 item 2). Only the Rec Studio prompt
  card remains there.
- **Prompt filter + daily card polish (2026-09-09), all `speakeasy.html`:**
  - Category chip **"All" → "Random"** in both Topic and Words modes, and the
    standalone "Random" *category* chip is dropped (`renderCatFilters` filters
    `c.id!=='random'` and normalises a stale `selected.cat==='random'` to
    `'all'`). `data-cat="all"` still picks from the whole pool.
  - A **hairline divider** (`.filterrow--sep`: `border-top` + `padding-top`)
    separates the category chip rows from the difficulty row
    (All levels / Easy / Medium / Hard).
  - The **Daily Challenge / Daily Word card is more compact**: the difficulty
    pill moved up into the `.daily-top` row, inline right after the
    "◆ DAILY CHALLENGE" / "◆ DAILY WORD" label (date pushed right with
    `margin-left:auto`); the standalone `#dailyDiff` pill that sat under the
    prompt is gone; padding/margins tightened and the word-mode prompt dropped
    24px → 20px.
- **Profile icon picker: hover shows the icon name (2026-09-09).** Each picker
  tile carries `data-tip` (the icon's label, e.g. "Microphone", or "Your
  initial"). In the compact 8-grid a CSS `::after` tooltip fades in after a
  **1s** hover (`transition-delay:1s`). The expanded (More) grid scrolls, so a
  CSS tooltip would clip — those tiles use the native `title=` attribute
  instead (same ~1s browser delay). Both `speakeasy.html` and `library.html`.
- **Account avatar + profile popover (2026-09-09).** Replaces the old "email in a
  pill" signed-in state on both `speakeasy.html` and `library.html`.
  - **Top bar order** in the studio is now `Library · CRT · SFX · <account>` —
    the account control sits at the far right (was between Library and CRT).
  - **Signed out:** a plain "Sign in" toggle (opens the existing auth modal).
  - **Signed in:** a 32px circular `.avatar` button. Glyph is the chosen emoji,
    else the first letter of the display name / email local-part. Clicking it
    opens `.profile-pop`, a 272px dropdown anchored to the control's right edge
    (`max-width:calc(100vw - 24px)` so it can't overflow on mobile; closes on
    outside-click or Escape).
  - **Popover contents:** big avatar + display name + email; two stat tiles —
    **joined** (`session.user.created_at`, formatted "Mon YYYY") and
    **recordings** (`select id, count:exact, head:true` on `recordings` filtered
    by `user_id`); a **Display name** text input (24 char cap, Save button /
    Enter); an **Icon** picker (labelled "Icon" in the UI; see next bullet); a full-width **Log out**
    button that signs out and redirects to `index.html`.
  - **Icon picker — custom SVG icon set (reworked 2026-09-09).** Replaces the
    first-pass 12-emoji grid. The icons come from **`speakeasy-avatars.js`**
    (30 flat cream/ember icons, each `{id,label,svg}` for `viewBox="-32 -32 64
    64"`, plus a `window.avatarSvg(id,size)` helper). Following the prompt-library
    lesson, the file is **inlined** as its own `<script>` block in both
    `speakeasy.html` and `library.html` (right before each page's app script);
    `speakeasy-avatars.js` stays in the repo as the canonical/portable copy.
    `avatar-preview.html` is a standalone reference sheet of all 30, also moved
    into the repo.
    - The compact picker is a **4×2 grid, 8 slots**: slot 1 is the user's
      **initial** on the ember circle (same as the default avatar; selecting it
      stores `avatar:''`), slots 2–7 are six featured icons
      (`mug, mic, waveform, flame, star, leaf`), slot 8 is **More**.
    - **More** expands the picker in place (`.pp-emojis.expanded`) into a
      scrollable 5-col grid of the initial option + all 30 icons, with a **Back**
      link. Picking any icon saves and collapses back to the compact grid.
    - **Fix 2026-09-09:** picker buttons rebuild `ppEmojis` mid-click, detaching
      the clicked node, so the bubbled click hit the document outside-close
      handler with an orphaned target (`closest('.acct')` → null) and closed the
      popover — "More didn't work". Fixed by `profilePop.addEventListener('click',
      e=>e.stopPropagation())` so only real outside clicks reach that handler.
    - If the stored pick isn't one of the six featured, it's swapped into slot 7
      so the active icon is always visible in the compact grid.
  - **Storage:** display name and avatar live in Supabase Auth `user_metadata`
    (`{username, avatar}`) where `avatar` is now an **icon id string** (e.g.
    `"waveform"`) or `''` for the initial. Written with
    `sb.auth.updateUser({data})`. No schema change, no new bucket. On save we
    also set `session.user` from the returned user and re-render.
    `onAuthStateChange` ('USER_UPDATED') keeps it in sync across tabs. Legacy
    emoji values from the first-pass build fall back to the initial (an emoji
    that somehow persisted renders as-is).
  - **Not done:** real uploaded-image avatars (would need an `avatars` bucket +
    policies). The signup modal still says "check your email to confirm" even
    though confirm-email is off; unrelated, left as is.
- **Tab identity is just "speakeasy" everywhere (2026-09-09).** All three pages
  now carry `<title>speakeasy</title>` (was `Speakeasy` / `SPEAKEASY` /
  `Library · Speakeasy`), lowercase, no per-page qualifier. No JS mutates
  `document.title`. Each `<head>` also has the inline SVG data-URI favicon (see
  P1 note) and `<meta name="theme-color" content="#100d0b">`.
- **Library row actions: ⋯ menu → "Edit details" / "Delete" (2026-09-09).** The
  per-row `✕` (gallery cards + list rows) is now a `⋯` `.card-menu` button that
  opens `#rowMenu`, a fixed-position floating menu placed off the button's rect.
  Delete runs the unchanged `confirm()`-gated `removeRecord`. **Edit** opens
  `#editBackdrop` (a `.modal` reusing auth-modal styles) with a **Category**
  pill row (`#editModes`: Topic / Words / Freeplay / Daily Challenge — "Daily
  Challenge" maps to `is_daily=true`, keeping `mode` unless it was freeplay in
  which case it becomes topic) **and** a **Title** input. Save writes
  `topic_text` + `mode` + `is_daily` to the cloud row
  (`sb.from('recordings').update`, uses the existing `update own recordings` RLS
  policy) and to the local IndexedDB record (`idbGet`/`idbPut` helpers), updates
  the in-memory `records` entry, and re-renders (so the badge changes live).
  `titleFor` now prefers a non-empty `topicText` even for freeplay (Freeplay
  *badge* unchanged). Menu closes on outside-click / Escape / scroll / resize.
- **Studio "Daily activity" stays in sync with the Library (2026-09-09).** Both
  pages open a `BroadcastChannel('speakeasy-records')`. Library posts `'changed'`
  after a delete or an edit; the studio posts after a save. Each side re-pulls on
  receive (studio → `refreshStats()`, library → `refresh()`). Both also re-pull
  on `visibilitychange` (tab shown again) as the fallback for
  single-tab navigation and browsers without `BroadcastChannel`. So deleting a
  recording in the library now updates the studio's **day streak / recordings /
  min practiced** without a manual reload. (The Library's own
  "N recordings · M min" header already recomputed on every `render()`.)
- **Delete now also removes the local FSAA files (2026-09-09).** `removeRecord`
  calls `removeLocalFiles(r)` → `dirHandle.removeEntry()` on
  `<base>.webm` **and** `<base>.json`, so deleting in the library frees the
  space on disk too (not just the Supabase object + the row). Only runs when a
  save folder is connected with readwrite permission (`dirHandle` set); silently
  skipped otherwise (Safari, or no folder granted — those users have no local
  file to sync anyway). `NotFoundError` is swallowed. The `confirm()` text now
  says "and from your save folder" when it applies. The cloud storage meter
  (`readQuota`) already dropped on delete via the existing
  `sb.storage.remove()`; that is unchanged. One-time cleanup 2026-09-09: the
  user's `Recordings - Speakeasy/` folder had two orphaned takes
  (`2026-08-14_10-10`, a pre-sidecar file, and a 5s `2026-09-09_14-02` test)
  that had been deleted from the library but not disk — removed by hand so the
  folder matches the 3 library rows.
- **Signed-out `library.html` gate reworked (2026-09-09).** The 🎞️ film-frame
  emoji is replaced with an inline SVG mug icon (ember steam curls + cream cup
  with an ember rim and handle — matches the favicon's palette). `.gate .icn`
  lost its `font-size:30px` and gained `line-height:0` + `svg{display:inline-block}`.
  Heading: "Sign in to access your library" (was "Your library lives with your
  account."). Body copy: "Recordings are private and personal to whoever created
  them. Create an account to access your own library, and revisit your speaking
  progress to see how much you improved!" Buttons and the "Keep practicing
  without an account →" link are unchanged.
- **Brand wordmark routes to the studio, not the landing page (2026-09-09).** The
  top-left "Speakeasy" wordmark in `speakeasy.html` and `library.html` now links
  to `speakeasy.html` (the recording studio). It was a plain `<div>` in the
  studio and an `<a href="index.html">` in the library; both are now
  `<a class="brandtab" href="speakeasy.html">` (added `text-decoration:none` to
  `.brandtab` in `speakeasy.html`). `index.html`'s `.brand` is still a
  non-clickable `<div>` — it is the landing page and its job is to funnel to
  sign-in, so the wordmark there was left alone.
- Three app HTML files, no build step, plus support files: `speakeasy-library.json`
  (canonical prompt data), `speakeasy-avatars.js` (canonical avatar-icon data,
  inlined into the pages), and `avatar-preview.html` (a static reference sheet of
  the 30 avatar icons, not linked from the app).
  - **The prompt/word library (added 2026-09-08) is now inlined directly into `speakeasy.html`** as its first `<script>` block, ahead of the app script. 1,043 items: 585 topic prompts + 458 single words, every item tagged `{id, mode, category, difficulty, text}`. It defines `window.SPEAKEASY_LIBRARY` plus two helpers, `pickPrompt(mode, category, difficulty, {recent})` and `categoriesFor(mode)`. This is what pushes `speakeasy.html` to ~197KB.
    - **Why inlined, not a `<script src>` (changed same day 2026-09-08):** it first shipped as a separate `speakeasy-library.js` loaded by a script tag, and that broke — the page showed "Prompt library didn't load" for the user even though localhost and Vercel both served the file fine (200, correct bytes). A second-file dependency fails in too many ordinary situations: opening `speakeasy.html` straight from Finder (`file://`), a stale HTML cache paired with a not-yet-propagated JS file, a flaky network on first load. Inlining removes the whole class of failure and matches the project's single-file nature. `speakeasy-library.js` has been deleted from the repo.
    - `speakeasy-library.json` is kept as the **canonical, portable copy of the data** (same 1,043 items). The app does not read it — it exists for a future server/build step, and as the thing to regenerate the inlined block from.
  - `index.html` — landing page (warm/cozy, same visual system as the app). **(2026-08-13) Copy pass:** hero blurb simplified to "A cozy little studio for practicing your public speaking out loud." (the old feature-dot row and the "one prompt, one minute, one honest take." tagline are gone). Section titles rewritten as full sentences instead of comma-fragments (e.g. "You can practice speaking in just a few minutes."). Fixed a CSS specificity bug where `.topnav a` was silently overriding `.nav-cta`'s color, making the header "Sign in" pill render in muted gray instead of black — now `.topnav a.nav-cta` wins and the text is solid black. **(2026-08-13) Redesigned into a real multi-section marketing page:**
    - Sticky header, "Speakeasy" wordmark pinned top-left (the old orange dot next to it is gone), nav links (How it works / Features / About) + a "Sign in" pill on the right.
    - Hero: only the "Speak a little easier." headline remains from the original. The italic tagline and the "Record yourself · Review instantly · Build a streak" dot-row were both deleted, and the blurb was cut to one line (see the copy pass above). "Sign in" (→ `speakeasy.html?auth=1`) is the primary CTA, "Start practicing without an account" the secondary link underneath.
    - New `#how` section: two-column — left is a dashed-border video placeholder (`.video-placeholder`, labeled "demo video coming soon", swap for a real `<video>`/embed later), right is a 4-step numbered list of the actual product flow (pick your mode → hit record → watch it back → build the habit). Step 1 was reworded from "Pick a topic" to "Pick your mode" once Freeplay shipped.
    - `#features` section: **now a 5-card grid (2026-09-08)** — Topic mode, Words mode, Freeplay mode, Notes on every take, Daily Challenge. "Notes on every take" is not built yet and carries a sage "coming soon" pill (`.soon`); the Daily Challenge pill was removed when it shipped (2026-09-08). Remove the remaining pill when Notes ships. Breakpoints were rebalanced for the 5th card: 5 columns at full width, 3 under 1080px (which lands the three shipped modes on row 1 and the two "coming soon" on row 2 — reads well), 2 under 760px, 1 under 520px. The Topic mode card copy now cites the real library size ("Hundreds of prompts across thirteen categories"), and How-it-works step 1 mentions all three modes.
    - New `#about` section: two-column — left is the founder story (why it was built, the Vinh Giang self-review method, the pressure-practice technique), right is `.about-photos`, two empty dashed placeholders (`.photo-placeholder`) sized for portrait photos — user will drop real photos in later.
    - All sections stack to single-column under 760px; header nav links (except Sign in) hide under 640px. Verified in-browser at desktop and mobile widths.
    - `speakeasy.html` still reads the `auth=1` query param and auto-opens the login modal on load (once, only if not already logged in) — unaffected by this redesign.
  - `speakeasy.html` — the actual practice tool. Camera/mic capture via `getUserMedia` + `MediaRecorder`, all client-side.
  - `library.html` — **NEW 2026-09-08.** The per-account video library. See its own section below.
- **Cloud video library (NEW 2026-09-08).** This unblocked roadmap §2's long-deferred "Supabase Storage bucket" item. Videos now upload to Supabase Storage under `<user_id>/<recording_id>.webm`, with a poster frame at `<user_id>/<recording_id>.jpg`, and `library.html` renders them as a gallery or list.
  - **Migration [supabase/2026-09-08_library.sql](supabase/2026-09-08_library.sql) was run 2026-09-09** and the round trip is verified (see the P0 note near the top). It added `storage_path` / `thumb_path` / `is_daily` / `audio_only` columns, a `(user_id, created_at desc)` index, the **private** `recordings` bucket, four `storage.objects` policies, and an `update` policy on `public.recordings`. The `cloudInsert()` five-column fallback stays in the code as belt-and-suspenders.
  - **Per-user isolation is enforced by path.** Objects live under a folder named for the owner's uid, and every storage policy compares `(storage.foldername(name))[1] = auth.uid()::text`. That gives each account its own directory that nobody else can read, write or delete — no application-level check to forget.
  - **Recording ids are now client-generated UUIDs** (`crypto.randomUUID()`), used as **both** the IndexedDB key and the Supabase row `id`. That shared key is what lets the library merge the local and cloud stores without guessing. Pre-UUID records have no shared key, so `loadAll()` falls back to a timestamp-within-4s + same-duration heuristic to avoid showing them twice.
  - **Bitrate is capped at 1 Mbps video / 96 kbps audio** (`REC_BITRATE`, applied via `makeRecorder()`). Chrome's MediaRecorder default is ~2.5 Mbps ≈ 18 MB/min, which would fill Supabase's 1 GB free tier in under an hour; 1 Mbps is ~8 MB/min (~2 hours) and is still fine for reviewing posture and delivery. `new MediaRecorder(stream, opts)` is wrapped in try/catch since some browsers reject the bitrate hints.
  - **Poster frames** are grabbed by `capturePoster()` off the live preview inside `recorder.onstop`, *before* the element is switched to playback — a 480px-wide canvas, deliberately **not** mirrored so it matches the unflipped saved file. Encoded to JPEG at 0.72 on save. Audio-only takes get no poster.
  - **Upload is additive and never blocks the local save.** `saveRecordingMeta()` still writes IndexedDB first; `uploadToCloud()` failures are logged and swallowed, and the metadata row still lands (pointing at nothing). `cloudInsert()` tries the full row and **falls back to the original five columns** if the migration hasn't been run, so an un-migrated project keeps syncing instead of silently losing every insert.
  - Local FSAA folder save is **unchanged and still happens**, per CLAUDE.md's rule that local save is a permanent option rather than something cloud replaces.
- **Capture: camera+mic OR audio-only (2026-09-08).** The enable-capture overlay has two buttons: **"Enable camera"** (`getUserMedia({video:true,audio:true})`) and **"Just record audio"** (`getUserMedia({audio:true})`). Both route through one `startStream(withVideo)` helper. Audio-only sets `document.body.classList.add('audio-only')`, which forces the `.audioviz` equalizer visual over the (video-less) screen in idle / recording / review via `body.audio-only:not(.mode-text) .audioviz{display:flex}`. **The equalizer bars are static** (no animation — removed 2026-09-08 per user; they keep their inline heights). The recording **timer badge shows in audio-only too** (`.badge{z-index:4}` lifts it above the audioviz, which is `pointer-events:none`). In audio-only review the FULL and CAM mode buttons are disabled and the player opens in AUDIO. Recordings carry `audioOnly:true` on the local IndexedDB record (not sent to Supabase) and the Library row appends " · audio".
- **Switch capture mode mid-session (2026-09-08).** Once capture is on, a `#capBar` under the screen shows **"Switch to audio only"** / **"Turn on camera"** (`#switchCapBtn`, label from `audioOnly`; no emoji). Clicking it calls `startStream(audioOnly)` — which stops the old stream's tracks and re-runs `getUserMedia` for the other mode. `updateCapBar()` shows it only when `stream && !recording && !is-review`; `startRecording()` hides it, `resetToIdle()` brings it back. **Gotcha fixed 2026-09-08:** `.capbar{display:flex}` overrode the `hidden` attribute (author `display` beats UA `[hidden]{display:none}`), so the button showed before any capture was enabled — needed an explicit `.capbar[hidden]{display:none}`. `recorder.start()` is wrapped in try/catch (surfaces "could not start recording, try re-enabling capture" instead of throwing).
- **Review player: click-to-play + smooth scrubber (2026-09-08).** After a recording stops (or when a Library clip is opened), the review `<video>` no longer autoplays — it lands **paused on the first frame** with a circular ▶ play hint (`.playhint`, shown via `body.is-review.paused:not(.mode-text)`). Clicking anywhere on the clip toggles play/pause. A `.scrub` bar sits directly under the screen (visible only in `body.is-review`): an `<input type=range step="any">` whose track is an **ember fill gradient driven by a `--pct` CSS var** (0–100) with a custom round ember thumb, plus current / total time labels. While playing, a **`requestAnimationFrame` loop** (`scrubFrame`) repaints the position every frame so the thumb glides instead of stepping on `timeupdate` (~4 Hz); `timeupdate` only handles the paused/seek case (`if(scrubbing||scrubRaf) return`). Dragging (`input` → `change`) seeks; `paintScrub(pct)` is the single place that writes `scrub.value` + `--pct`. Fresh `MediaRecorder` webm blobs report `duration === Infinity` in Chromium until a seek forces it, so `syncDuration()` does the standard `currentTime = 1e101` then `= 0` dance on `loadedmetadata`. Overlay layers (`.audioviz`, `.playhint`, `.scrline`, `.badge`) are `pointer-events:none` so the click always reaches the video. During review the badge shows the recorded clip length. **Verified in-browser** against a real sample clip: lands paused, click plays, the rAF loop advances the fill with sub-integer values each frame, drag seeks, click pauses.
- **Accounts: Supabase auth wired up (2026-07-28).** `speakeasy.html` loads `@supabase/supabase-js@2` via CDN and creates a client against the user's project (`https://niqwjooeuougvvusjznp.supabase.co`, anon key hardcoded client-side — safe per the anon-key exception below). Topbar has a "Sign in" pill → modal with Log in / Sign up tabs (email + password via Supabase Auth). Logged-in state shows the user's email in the pill; clicking it while logged in signs out. Login is **optional** — logged-out behavior is unchanged from before (local IndexedDB stats, local FSAA save).
  - Schema lives in [supabase/schema.sql](supabase/schema.sql) — a `recordings` table (`user_id`, `created_at`, `duration_sec`, `topic_text`, `mode`) with RLS policies scoping every row to its owner. **Applied — user ran it in the Supabase SQL Editor on 2026-07-28.**
  - When logged in: new recordings also insert a row into Supabase `recordings` (in addition to, not instead of, the existing local IndexedDB write and local FSAA video save — nothing local changed). Stats (Day Streak, Total Mins) read from Supabase instead of IndexedDB while logged in, and revert to local IndexedDB when logged out.
  - **BUG FIXED 2026-08-13:** the cloud sync described above was documented as done but was never actually implemented. `refreshStats()` *read* from Supabase whenever signed in, but no code ever *inserted* a row (only a `select` existed). Net effect: signed-in users permanently saw 0 Day Streak / 0 Total Mins and nothing ever synced, while logged-out users were fine on local IndexedDB. `saveRecordingMeta()` now awaits the local IndexedDB write and then, only when `session` is truthy, inserts `{user_id, created_at, duration_sec, topic_text, mode}` into Supabase. A failed cloud insert logs and is swallowed so the local save (already committed) still counts. **Local-only path verified in-browser. Signed-in cloud insert also verified end-to-end 2026-08-14** — real login + real recording produced a row in the `recordings` table (correct `user_id`, `duration_sec`, `topic_text`), confirmed via the Supabase Table Editor.
  - **Auth error copy (2026-08-13):** a dead/paused backend previously surfaced in the modal as a bare "Failed to fetch", which told the user nothing. The submit handler now detects network-level failures (`failed to fetch` / `networkerror` / `load failed`, covering Chrome, Firefox and Safari wording) and shows "Can't reach the server right now. You can keep practicing without an account, your recordings still save locally." Genuine auth errors like "Invalid login credentials" are matched by none of those patterns and still pass through verbatim.
  - **Video upload to Storage shipped 2026-09-08** (see the cloud video library entry above); this line used to say it was deferred. Still not done: no migration of pre-Supabase local history into an account (those takes show as "local only" in the library instead). Supabase's default "confirm email on sign-up" setting is still on, so a new signup isn't usable until the confirmation link is clicked (or the user turns that off in their dashboard under Authentication → Providers → Email).
- **Save is now explicit, not automatic (2026-08-14).** Previously, hitting stop immediately wrote the video (FSAA) and the metadata (IndexedDB/Supabase) with no way to back out — a bad take got persisted before you'd even watched it back. Now `recorder.onstop` only builds the review player and stashes the blob/filename/metadata in `pendingBlob`/`pendingBase`/`pendingMeta`; nothing is written to disk, IndexedDB, or Supabase until the user clicks the new **💾 Save** button that appears next to the record button during review. The main record button also relabels to **↺ Retake** during review. **As of 2026-09-08, Retake no longer immediately starts a new recording** — the click handler is a three-way dispatch (recording → stop; reviewing → `resetToIdle()`; idle → `startRecording()`), so Retake discards the pending take and returns to the idle "● Rec" start state (live preview back, modes disabled, scrubber/Save hidden). The user then hits Rec when they're ready. Nothing was ever persisted, so discard is just state cleanup. Clicking Save runs `saveRecordingMeta()` (IndexedDB + cloud insert if signed in) and, if a save folder is connected (`dirHandle` set), writes the file via FSAA; **otherwise it now falls back to a plain browser download** (works in every browser, not just FSAA ones) rather than blocking the user from saving at all. This subsumes the old separate "↓ Save .webm" fallback button for non-FSAA browsers, which is removed — one Save action covers both paths now.
  - **Bug fixed 2026-08-14 (introduced by the same-day Library refactor below):** `autoSave()`'s `.json` sidecar write referenced a `now` variable that no longer existed in scope after `fsaaBase()` was extracted out, throwing on every save and silently skipping the sidecar (the `.webm` itself still wrote fine, since that happens first) while misreporting "save failed, check folder" even though the video had actually saved. Fixed by using `new Date()` directly at the point of the sidecar write.
- **Mirror toggle (2026-08-14, moved 2026-09-08).** Flips the camera preview horizontally via `.mirror{transform:scaleX(-1)}` on the video element, default off. This is a **display-only flip** — it affects the live preview and any in-browser playback (same `<video>` element for both), but not the actual saved `.webm` bytes, which are unflipped exactly as the camera captured them. Worth remembering if the saved file looks "backwards" compared to what was on screen — that's expected, not a bug. **As of 2026-09-08 it lives in the Rec Studio panel header** (right-aligned in the `.phead--split` row, `.toggle--mini`), not the top bar, so it's clearly associated with the preview it affects. The top bar now holds only Sign in / CRT / SFX.
- **Bug fixed 2026-08-18: top-bar toggles invisible on phone-width screens.** `.topbar` laid out the brand mark and the toggle pills (then Sign in / Mirror / CRT / SFX; Mirror has since moved to the studio panel) in a single non-wrapping flex row. On narrow viewports the row was wider than the screen, and because `body{overflow-x:hidden}` is set, anything past the right edge was clipped with no way to scroll to it — confirmed in-browser at 360px width, where SFX was fully cut off and Mirror only survived by luck of fitting. Fixed with a `@media (max-width:520px)` rule that stacks `.topbar` into a column (brand mark on its own row, toggles wrapping onto a full-width row below). Verified in-browser at both 360px (all four toggles now visible, none clipped) and desktop width (unchanged, still one row).
- Saving: File System Access API writes `.webm` + `.json` sidecar to a folder the user picks once (permission handle persisted in IndexedDB), now triggered by the explicit Save action above rather than automatically; browsers without FSAA (or without a folder connected) fall back to a manual download, also via the Save button. Unaffected by the Supabase work above.
  - **Gotcha confirmed 2026-08-14:** the saved folder handle is scoped **per origin** (`localhost:8080` and `speakeasy-beryl.vercel.app` are different origins, each needs its own SET SAVE DIR click). FSAA itself works on Vercel (any HTTPS origin qualifies as a secure context) — verified this only needs the one-time per-origin folder pick, no other change.
- Stats: a lightweight per-recording record (id, date, duration) is stored locally (IndexedDB) and/or in Supabase (see above) and used to compute **Day Streak** and **Total Mins** for real. **Words/Min and Fillers/Min are still placeholders** (`—`) — no transcription wired in yet.
- **Rec modes: Topic vs Words vs Freeplay (Words added 2026-09-08).** The right-hand card has a three-segment toggle (`#recModeSeg`) at the top:
  - **Topic** (default) — category/difficulty filter chips, a prompt, a difficulty pill, and "New topic". Duration presets 1:00 / 1:30 / 2:00 / 3:00, default 1:00. Shows the **daily topic** card (see the Daily Challenge entry below).
  - **Words (NEW 2026-09-08)** — hands you one random word and nothing else; you talk about it. Same filter-chip UI as Topic but with the 8 word categories, and the word renders large and ember-colored via `.topic.is-word`. Duration presets are shorter: 0:30 / 1:00 / 1:30 / 2:00, **default 1:00**. The card header reads "Your word" and the reroll button relabels to "New word". Shows the **daily word** card.
  - **Freeplay** — the Vinh Giang self-review method: no prompt at all. Filters, prompt text, and the reroll button are hidden; the card header switches to "Freeplay" and shows explainer copy. Duration presets swap to 3:00 / 5:00 / 10:00 / 15:00, **default 5:00**.
  - Implementation notes: one shared `.dursel` row whose four preset buttons are relabeled in place per mode (`DUR_PRESETS`), so the existing click listeners keep working. `chosenSec` remembers the selected duration *per mode* independently, including a custom `m:ss` value, and `applyRecMode()` restores it. As of 2026-09-08 the **category/difficulty filter selections and the on-screen prompt are also remembered per mode** (`selected` and `currentText`), so toggling Topic → Words → Topic restores each mode's chips and prompt rather than rerolling. Recordings save with `mode:'topic'|'words'|'freeplay'`; freeplay saves an empty `topicText` while words saves the word itself (so it shows in the Library). FSAA filenames are prefixed per mode: `speakeasy_` (topic, unchanged so old files still match), `speakeasy_words_`, `speakeasy_freeplay_`. The Supabase `mode` column is plain `text` with no CHECK constraint, so **`'words'` needed no migration.**
- Topics/words: **DONE, and massively expanded 2026-09-08.** Was 36 hardcoded topics in a literal `topics` array inside `speakeasy.html`; now 1,043 items from the inlined `SPEAKEASY_LIBRARY` block (see above), and the old array is deleted.
  - **Topic: 13 categories** (Random, Sports, News, Deep Qs, Debate, Story, What If, Tech, Work, Culture, Explain, Pitch, Humor), 45 prompts each.
  - **Words: 8 categories** (Objects, Abstract, Emotions, Places, Actions, Nature, People, Weird), ~57 each.
  - All items carry a difficulty (easy/medium/hard) meaning something consistent: easy = start talking immediately, hard = abstract or demands a real argument. For words, easy is concrete ("Key") and hard is abstract ("Entropy").
  - The category chip row is now **rendered from the library at runtime** (`renderCatFilters()`) rather than hardcoded in HTML, since the two modes have different category sets. Both chip rows use delegated click handlers because the chips get rebuilt on every mode switch.
  - Reroll avoids repeats via a session-scoped `recentIds` list (capped at 60) passed to `pickPrompt`'s `recent` option, which is stronger than the old "don't repeat the immediately previous one" rule. **Not persisted across reloads** — worth writing to IndexedDB alongside recordings if repeat-avoidance should survive a refresh.
  - A `libOK` guard remains as belt-and-suspenders: if `SPEAKEASY_LIBRARY` or its helpers are somehow missing (e.g. a parse error in the inlined block), the prompt slot shows "Prompt library failed to initialize. Try reloading the page." and recording, saving and stats keep working. With the library inlined this should be effectively impossible to hit.
- **Daily Challenge — one per mode (NEW 2026-09-08, extended same day).** A card at the top of the prompt pane (`#dailyCard`, shown in Topic and Words modes, hidden in Freeplay) showing today's date and one shared prompt that is **the same for every user on a given UTC day, with no backend**. Topic mode gets a **daily topic** ("◆ Daily Challenge"); Words mode gets a **daily word** ("◆ Daily Word") — two independent picks, so the two modes never show the same daily.
  - **Selection:** `computeDaily()` takes the UTC epoch-day number (`Date.UTC(y,m,d)/864e5`, floored) and, per mode, maps it to `(epochDay*mult + off) % poolLen`. Topic: `mult 362, off 61` over the 585 `mode:'topic'` items (362 coprime to 585 = 3²·5·13, and doesn't alias the 45-prompt category blocks — all 13 categories in the first 11 days). Words: `mult 283, off 193` over the 458 `mode:'word'` items (283 coprime to 458 = 2·229). Both are **full permutations** — every prompt used once before any repeat (~1.6 yr / ~1.25 yr cycles). Different offsets keep the topic-of-the-day and word-of-the-day uncorrelated. A given calendar date maps to fixed prompts forever, which is what lets two people compare takes.
  - **Interaction:** the button ("Do today's challenge" / "Do today's word") loads the daily into the main prompt slot, sets `dailyActive[mode]`, and shows a "◆ Today's Daily Challenge/Word" tag above the prompt. **When active the card gets louder, not smaller (changed 2026-09-08 per user):** ember border + ember glow (`box-shadow`) + brighter tint, the prompt stays fully visible and brightens to `--ink`, the label flips from "◆ Daily Challenge" to "✓ Daily Challenge · in progress", and the button reads "✓ Doing today's challenge/word". (Earlier it collapsed the card's prompt to avoid showing it twice — the user wanted the opposite, a clear "you're on this task" state.) Clicking again, or "New topic/word" / any filter chip, opts back out. `dailyActive` and the picked items are per-mode objects (`{topic,words}`), so each mode's daily state is independent and survives a Topic↔Words round-trip via `currentItem[mode]`.
  - **Difficulty indicator:** the daily card shows the prompt's easy/medium/hard pill under the phrase (`#dailyDiff`, colour-coded sage/ember/rec). This is the **only** place a difficulty pill appears — the standalone one that briefly lived under every rolled prompt was removed 2026-09-08 per user; `currentItem[mode]` still holds the full picked item for the per-mode restore-on-toggle.
  - **Tagging:** a recording made while `dailyActive[recMode]` is true (Topic or Words) is saved with `isDaily:true` and `dailyId` (the prompt's stable `t####` / `w####` id) on the **local IndexedDB record only** — extra fields on the object, no schema change. The Library row for a daily take shows a `◆` mark and the label "Daily" instead of "Topic"/"Words".
  - **Cloud tagging is deliberately NOT wired yet.** `saveRecordingMeta()`'s Supabase insert still sends only the 5 existing columns (`user_id, created_at, duration_sec, topic_text, mode`), so signed-in users' daily takes sync fine but won't carry the `◆` mark in the Library (cloud rows have no `isDaily`). Wiring it needs an `is_daily boolean` column on the `recordings` table + a migration for the existing project; bundle that with the next Supabase change (e.g. Storage) rather than forcing a migration now. The shared-prompt feature — the actual point — works fully regardless of login.
  - **Known limitation:** `computeDaily()` runs once at page load. A tab left open across a UTC midnight keeps showing yesterday's prompt until reload. Fine for v1.
  - **Verified in-browser 2026-09-08:** both pickers deterministic across reloads and each a full-length cycle with no repeats (585 topic / 458 word); Topic shows a daily topic + Words shows a different daily word, each with its own difficulty pill; activate loads the daily into the main slot with the matching tag/pill and collapses the card; "New topic/word" and filter chips opt out; Topic↔Words round-trip keeps each mode's daily state independent; a driven daily save (camera/mic unavailable in the automated browser) produces a local record with `isDaily:true` and a `◆ … Daily …` Library row while a normal save does not; desktop and 375px mobile both clean, no overflow, no console errors. Landing page: the "coming soon" pill is removed from the Daily Challenge feature card.
- **`library.html` — the library page (NEW 2026-09-08).** Third static page, linked from a "Library" pill in the studio topbar and a "View all →" link on the sidebar panel.
  - **Auth-gated by design.** Signed out you get a single card ("Your library lives with your account") with Create an account / I already have one / a link back to the studio. The recordings list is never rendered without a session, because rows are private to the account that made them.
  - **Gallery view**: responsive `auto-fill minmax(230px,1fr)` grid. Video takes show their poster; a video whose poster is missing gets a subtle diagonal-stripe "no preview" tile; **every audio-only take gets the same static equalizer tile** (no animation — one identical stagnant graphic, as asked).
  - **List view**: table with Title / Type / When / Length / delete. Length hides under 720px.
  - **Title** is the topic or word spoken about; Freeplay reads "Freeplay session". **Type** is a colour-coded badge — Topic (dim), Words (sage), Freeplay (faint), **Daily Challenge (ember)**, where `is_daily` wins over the base mode. **When** is full date plus time of day.
  - Filter chips (All / Topic / Words / Freeplay / Daily Challenge) and a Gallery/List segment. Clicking a card or row opens a modal player using a 1-hour signed URL; native `controls` are used there rather than the studio's custom scrubber, since a library wants volume and fullscreen too.
  - **Local-only takes are shown, not hidden** — anything recorded while signed out, or before cloud upload existed, appears with a "local only" badge and plays from the FSAA folder if the previously granted handle is still valid (same origin, so the handle carries over from the studio). If permission lapsed, a "Reconnect save folder" button re-requests it on a real click.
  - **Delete** removes the storage objects, the Supabase row, and the local IndexedDB record, behind a `confirm()` naming the take. A failure on any leg is logged and the UI still updates.
  - **Storage meter** reads `storage.list(user_id)` and shows "X of 1 GB used" so the free-tier ceiling is visible rather than a surprise.
  - **Verified in-browser 2026-09-08** against a stubbed session and a representative record set: gate shows signed out and the list never renders; gallery and list both render correct titles, badges, dates and durations; filters count correctly (daily pulls its items out of the topic/words buckets); poster / no-preview / audio tiles each render for the right case; play affordance appears only on playable rows; both "no video" fallbacks show the right explanation (missing bucket vs. local-only vs. never uploaded); delete removes the item and recomputes the header stats without crashing when the backend call fails; 375px mobile is single-column with no overflow.
- Duration: **DONE** — 4 presets plus a custom `m:ss` input (5s–30min range) that becomes the active duration on Enter/blur. Presets are **mode-dependent** (1:00/1:30/2:00/3:00 in Topic, 0:30/1:00/1:30/2:00 in Words, 3:00/5:00/10:00/15:00 in Freeplay) and each mode remembers its own choice. **A 5th "No limit" button (`data-sec="0"`, `.dur-nolimit`) was added 2026-09-08** — see the timer entry below.
- **Timer is a countdown, not a stopwatch (2026-09-08).** `setTimer()` (called every 250ms while `recording`): if `targetSec > 0` it shows **time remaining** counting down from the chosen duration, goes red in the last 5s, and calls `stopRecording()` the instant `remain <= 0` — so a 1:00 topic starts at 1:00 and ends itself at 0:00. If `targetSec === 0` ("No limit" selected) it counts **up** from 0:00 and never auto-stops — the user hits STOP whenever. `renderDurations()` treats `chosenSec[mode] === 0` as the no-limit state (activates `.dur-nolimit`, no preset/custom match). `stopRecording()` was extracted from the old inline stop branch so `setTimer` can call it; the record button handler is `recording → stopRecording` / `is-review → resetToIdle` / else `startRecording`. During review the badge shows the finished clip's length.
- Review modes: **as of 2026-09-09 these live in `library.html`'s player modal, not the studio** (see the "Review modes moved" entry near the top). Full / Camera only / Audio only, plus a disabled "Transcript · soon" tab. TEXT/transcript was removed from `speakeasy.html` and never had real content anywhere (hardcoded sample) — still phase 3 work. The studio's post-record view is now a plain playback (scrubber only). Audio-only takes open in Audio mode with Full/Cam disabled.
- Library panel rows label all three modes as of 2026-09-08 (`MODE_LABELS`), so a Words take reads e.g. `Sep 8 · Words · 1:00 · "Complacency"`. Library panel (recent-recordings list in the sidebar) **now shows real data** (local IndexedDB or Supabase, no more hardcoded rows) with click-to-replay for local recordings. Done 2026-08-14, see roadmap §2.5 for detail. This was the blocker for per-recording notes — that item is next.
- UI: warm, dark, cozy aesthetic — Fraunces serif + Inter sans, brown/ember palette, pill-shaped buttons, soft glow background, minimal hairline borders. Shared visual system across both pages; the new auth modal follows the same system.

## Roadmap (agreed 2026-07-27)

Grouped by dependency, not strict priority order — reorder freely.

### 1. Quick wins (pure frontend, no infra needed) — ✅ done 2026-07-27
- [x] Topic categorization — 6 categories × 3 difficulty levels, filter chips in the topic card
- [x] Custom duration input — `m:ss` or plain seconds, 5s–30min, alongside the existing presets
- [x] Landing page (`index.html`) — cutesy/minimal, matches the app's visual system, CTA into `speakeasy.html`

### 2. Accounts + cloud storage (Supabase)
- [x] User creates their own Supabase project/account — done 2026-07-28, project URL + anon key obtained
- [x] Wire Supabase Auth — sign up / log in modal, session handling — done 2026-07-28, see Current state above
- [x] Postgres schema — `recordings` table keyed by `user_id` — SQL in [supabase/schema.sql](supabase/schema.sql), **applied to the live project 2026-07-28**
- [x] **Supabase Storage bucket for video files — done 2026-09-08.** Private `recordings` bucket, objects at `<user_id>/<recording_id>.webm` + `.jpg` poster, policies keyed on the first path segment vs `auth.uid()`. Needs [supabase/2026-09-08_library.sql](supabase/2026-09-08_library.sql) run once. Full detail in Current state.
- [x] **Save-destination decided 2026-09-08: both, automatically.** Signed in, a saved take goes to Supabase Storage *and* the local FSAA folder; signed out it stays local. Deliberately not exposed as a user-facing toggle — CLAUDE.md makes local save permanent, and auto-upload matches how metadata already syncs, so there was nothing meaningful left to choose. Revisit only if the 1 GB ceiling starts to bite.
- [x] **Ran [supabase/2026-09-08_library.sql](supabase/2026-09-08_library.sql)** — done 2026-09-09.
- [x] **Turned off "Confirm email"** — done 2026-09-09; a fresh signup now returns a session with no email click.
- [x] **Round trip verified end to end 2026-09-09** — shell test with a real user token (own-folder upload OK, cross-user upload refused by RLS, new-column insert 201, signed URL OK, delete OK) and the user confirmed in the live app: signed in, recorded, Saved, and the take shows in `library.html` with a poster thumbnail and plays back. Browser-download fallback also fired (no save folder on that origin).
- [ ] **Video retention / expiry (NEW, requested 2026-09-08)** — auto-remove cloud video files older than N days so the 1 GB tier stops being a ceiling. **Expire the file, keep the row**: `storage.remove()` the `.webm` + `.jpg`, then null `storage_path`/`thumb_path`, so Day Streak and Total Mins are never rewritten by a cleanup. Cloud becomes a rolling window; the local FSAA folder stays the permanent archive, which is consistent with CLAUDE.md. Start with a client-side sweep on `library.html` load (no backend, fits the project); escalate to a `pg_cron` + Edge Function only if dormant accounts holding space becomes a real problem. Open: window length (30/60/90), fixed vs. user-configurable, and whether to show "expires in N days" on cards. Full reasoning in P1 at the top.

### 2.5 Practice modes + history (agreed 2026-08-13)
- [x] **Freeplay mode** — no-prompt recording, default 5:00, reviewed via the existing full/cam/audio/text toggles. Done 2026-08-13.
- [x] **Big prompt library + Words mode — done 2026-09-08.** The 36 hardcoded topics became a 1,043-item library covering 13 topic categories and 8 word categories, and a third rec mode (Words) was added to use it. Shipped first as a separate `speakeasy-library.js`, then **inlined into `speakeasy.html` the same day** after the script-tag version failed to load for the user (see Current state for the full reasoning). Full detail in Current state above. **Verified in-browser 2026-09-08**: library present (1,043 items), all 13 topic / 8 word category chips render and rebuild correctly on mode switch, filtering by category+difficulty returns only matching items (12 consecutive rolls of Emotions/Hard were all in-pool and all unique), per-mode filter/duration/prompt memory round-trips correctly across all three modes, Freeplay is unchanged, clean console, and after inlining a fresh load makes **no request for any prompt file** (only Google Fonts + the Supabase CDN remain as external deps). Save path exercised directly (camera/mic aren't available in the automated browser): filenames come out `speakeasy_…` / `speakeasy_words_…` / `speakeasy_freeplay_…`, and Library rows render with correct Topic/Words/Freeplay labels. Desktop and 375px mobile both verified with no horizontal overflow.
- [x] **Library wired to real data — done 2026-08-14.** Sidebar Library panel now lists real recordings instead of hardcoded rows: newest-first, capped at 20, sourced from local IndexedDB when logged out / Supabase `recordings` when logged in (same source-switching pattern as stats). Each row shows date, mode (Topic/Freeplay), duration, and truncated topic text (Freeplay rows have none). No WPM column — still a `—` placeholder everywhere else, so it's correctly omitted here too.
  - **Click-to-replay works for local recordings only**, and this is a deliberate scope decision, not a stopgap: FSAA actually supports reading a previously-granted folder back (not just writing to it), so clips saved locally can be replayed in the browser today without needing Storage at all. The recorder's `onstop` handler now computes one shared `base` filename (via new `fsaaBase()` helper) and passes it to *both* the IndexedDB record (as `fsaaFile`) and the actual saved file, so a Library row knows exactly which file to reopen. Clicking a row calls `playLibraryRecord()`, which reads the file via the existing `dirHandle`, builds a blob URL, and drops it into the same review player used right after recording.
  - Cloud-sourced rows (signed in) never get `fsaaFile` — the Supabase `recordings` table has no such column and doesn't need one — so those rows render correctly as non-playable. This is intentional and matches reality: video Storage is still deferred, so there is no video to play back for a cloud row yet. Clicking a non-playable/disconnected row shows an inline status message instead of failing silently (e.g. "reconnect your save folder (SET SAVE DIR) to watch local recordings").
  - **Verified in-browser 2026-08-14** by injecting real records via the app's own `saveRecordingMeta()`/`refreshStats()` functions (camera/mic aren't available in the automated browser environment, so an actual end-to-end recording couldn't be driven there): list renders correctly with real dates/modes/durations/topics, empty-state message shows/hides correctly, the local ↔ cloud source switch was exercised directly (toggling `session`) and both branches render without errors, and the playable-row click path was confirmed to hit `playLibraryRecord()` and show the correct fallback message when no folder is connected. **Click-to-replay against a real saved `.webm` file confirmed working by the user 2026-08-14** — recorded locally with a real folder granted, clicked the row in the Library list, and the clip played back. Library panel is fully done, both the list and local playback.
- [x] ~~**Per-recording notes**~~ **Dropped by the user 2026-11-04, will not be built.** Attach a text note to any recording so the user can look back and see progress. Needs a `notes` column (or a `notes` table) added to the Supabase schema, plus the same field on the local IndexedDB record. Depends on Library being real first.
- [x] **Daily Challenge — done 2026-09-08.** One globally-shared prompt per day, identical for every user, at the top of Topic mode. Went with the date-seeded no-backend approach: `(utcEpochDay*362 + 61) % 585` over the topic prompts, 362 chosen so the sequence is a full permutation that also doesn't alias with the category blocks. Recordings tagged `isDaily` locally; a `◆`/"Daily" marker in the Library. Cloud tagging (an `is_daily` column) deferred to bundle with the next Supabase change — the shared-prompt feature works regardless. Full detail + verification in Current state above.

### 2.6 Polish + presentation
- [ ] **Site icon / favicon (NEW, requested 2026-09-08)** — no page has one, so tabs and bookmarks show a blank sheet. Prefer an **inline SVG data-URI** in each `<head>` so no second file can 404 (the same failure that bit the prompt library). Bundle with `theme-color` and Open Graph tags so shared links preview properly. See P2 at the top.
- [ ] Replace the three `index.html` placeholders: the "demo video coming soon" box and the two About photo slots.

### 3. Real stats
- [ ] Pick a speech-to-text approach (candidates: browser-native Web Speech API for a fast free path, vs. server-side Whisper for better accuracy — tradeoffs to discuss when we get here)
- [ ] Compute real WPM + filler-word count from the actual transcript
- [ ] TEXT mode renders the real transcript with real filler-word highlighting (replacing the hardcoded sample)

### 4. Claude API layer (on top of real transcripts)
- [ ] Small server-side proxy (e.g. a Supabase Edge Function) — API keys must never live in client-side code
- [ ] Send the real transcript to Claude for qualitative feedback / coaching notes (clarity, pacing suggestions, etc.)

## Decisions / constraints to remember

- Claude is text-only — it can't transcribe audio directly. Speech-to-text has to happen first (Web Speech API or a Whisper-style service); Claude's role is analyzing the resulting text, not producing it.
- Any API key (Claude, an STT provider, Supabase's service-role key) must go through a server-side function, never embedded client-side. Supabase's anon/public key is the one safe exception for direct client use.
- Local FSAA save is a deliberate, permanent option — not something cloud storage replaces.

## Open questions
- STT provider choice for real stats (phase 3)
- ~~Whether cloud save is opt-in-by-default or opt-out-by-default once accounts exist~~ — resolved 2026-07-28: metadata sync is automatic/additive once logged in, local save stays untouched; revisit for video once Storage is wired
- ~~Daily Challenge needs a bigger prompt library first~~ / ~~per-day selection mechanism undecided~~ — **both resolved 2026-09-08**: library landed, and the date-seeded `%585` picker shipped. Remaining Daily follow-up is just cloud tagging (`is_daily` column), bundled with the next Supabase change.
- Should `recentIds` (the session's already-shown prompt ids) persist to IndexedDB so repeat-avoidance survives a page reload? Currently in-memory only, capped at 60. With 1,043 items the practical repeat rate is low, so this is a nicety rather than a real problem.
- `index.html` and `speakeasy.html` currently duplicate the same CSS block (fonts, variables, base styles) — fine for now at 2 pages, but worth factoring into a shared stylesheet before adding more pages (e.g. an auth page in phase 2)
- ~~Verifying the signed-in cloud insert end-to-end~~ — **CONFIRMED 2026-08-14.** User signed up for a real account, recorded a clip, and the Supabase Table Editor shows the row landed correctly: real `user_id`, `duration_sec: 3`, `topic_text` matching the recorded topic. The insert path written 2026-08-13 works end-to-end against a live backend. This closes out the last open item from Roadmap §2 (Accounts + cloud storage) other than Storage/video upload, which is explicitly deferred.
- ~~Next Supabase step: decide on Storage bucket structure (per-user folder path, RLS policy shape)~~ — **resolved 2026-09-08**: private `recordings` bucket, `<user_id>/<recording_id>.<ext>`, policies comparing `(storage.foldername(name))[1]` to `auth.uid()`.
- ~~Daily Challenge prompt selection: date-seeded vs. a `daily_prompts` table~~ — **resolved 2026-09-08**, shipped the date-seeded `(utcEpochDay*362+61)%585` picker. A `daily_prompts` table is only worth revisiting if you want to hand-curate specific prompts for specific dates without a deploy.
