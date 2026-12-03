## Immediate Matrix MIDI — iPad 1.2.3 (71), December 2, 2026

The Matrix window reads its opening state/MIDI routes once, opens a persistent
PedalBridge `matrix-control` stream and sends fader/pan/toggle commands immediately.
It does not run `setMatrixConsole`'s editor transaction or poll the full mixer
between gestures. Subscription events update labels independently from sending;
only the newest unsent value for a continuous control is retained. Closing the
window closes the stream and the Pi MIDI port; reopening establishes a fresh
route. Disconnect/failure clears unsent work without replay. Panel navigation
and Clear Solos use the same window stream. Reopen after changing MIDI routing.
Requires the PedalBridge 1.0.1 helper extension; older client requests remain
compatible. QCPad, scene recall and preset editing transactions are unchanged.

Verified here: 126 Swift tests, 111 protocol loopbacks (12 existing optional skips),
314 helper tests (one Windows-native skip), signed full iPad Release build/update
identity/resources and an actual Swift-to-TLS-helper synthetic burst with window
close/reopen. Physical Pi installation and audible latency require separate actual
connection evidence; no pedal MIDI changes were sent by these synthetic checks.

## Scene performance path — December 1, 2026

Owner explicitly requested immediate scene feedback/recall and background checks
on iPad Pro after reporting prompt pedal response but delayed iPad feedback and
repeat-tap congestion. SceneBoard/header now call synchronous requestScene; the
presentation-only pendingScene never changes DeviceSnapshot or editing contexts.
SceneIntentBuffer retains one in-flight command and only the latest unsent target,
including a return to the original scene while a different scene is in flight.

selectPerformanceSnapshot is recall-only: validate local connection origin and
configured scene, send once, then batch-read native preset/scene identity. It does
not perform the editor's saved-content download or fresh-state/backup preflight.
The owner's performance direction intentionally moves these network checks after
recall; this is not an atomic device-side conditional write, so a simultaneous
external preset change cannot be ruled out before send. A detected mismatch stops
queued recalls. Never reuse this API for scene creation or destructive editing.
The old guarded activateSnapshot API remains available for editing qualification.
Previously confirmed live bytes are retained off the command path. No saved preset
is overwritten by this scene path. Full state refresh follows the final choice;
failed readback clears unsent intents, reads fresh state if possible and never
retries a sent command. Disconnect/background cancellation invalidates the run.

Debug-only native UI tests inject a four-second recall and a synthetic failure
into the actual monitor/SceneBoard without connecting to a pedal or writing fake
preset backups. These are UI/race checks, not transport or acoustic measurements.

## Bounded USB EQ investigation and restoration — November 28, 2026

Additional spare-only probes did not qualify USB Global EQ persistence. Retaining
native integer output flags, waiting read-only for 25 seconds after the one commit,
and opening a read-only DSP subscription each failed to obtain the expected
nonbaseline device-owned EQ snapshot. None replayed the uncertain edit. Every
probe restored its original tone, location, scene, saved source and complete
EQ/Matrix baseline. The wire-type experiment is retained privately, not shipped;
full installed build68 and its validated installers remain unchanged.

An official editor comparison on the verified spare displayed a temporary Mid
gain change while both USB and Wi-Fi property reads still returned the baseline.
The official UI was explicitly restored to 0.0 dB and closed. Do not infer actual
DSP persistence from its UI or command acknowledgement, or fabricate confirmation
by writing the readback mirror. Offline comparison reproduced authentic desktop
commit and live gain messages byte-for-byte with the existing codec, ruling out
the proposed float-width/property-type change as a justified fix.

A final independent read confirmed byte-identical original live tone, original
preset/scene/clean state, and complete EQ/Matrix baseline. Mac PedalBridge again
reported both pedals online over USB, Matrix available, no official editor and
zero health failures. Normal full iPad68 is foreground with its idle timer disabled.
Android is absent from the Mac USB debug inventory; its screen cannot be kept awake
remotely. Current-build iPad direct USB checks still require a physical cable move.
No firmware, studio audio, Pi networking, or existing owner preset was changed.

## Additional native Mac USB Matrix/EQ qualification — November28,2026

Using a fourth newly allocated spare and the unique USB Stadium MIDI endpoint,
all three Matrix Home outputs passed pan-left/Center, Mute on/off and Solo on/off
with the release packet. Each command required the real device live receipt and
verified unrelated Matrix controls/output masters. Complete original Matrix state
was restored. Volume CC was skipped because the starting dB values have no verified
exact inverse MIDI mapping; restoring an approximation would alter owner settings.

The first quarter-inch Mid gain EQ test received acknowledgement but failed the
five-second device-owned snapshot confirmation. It stopped without replaying the
edit. A distinct absolute-baseline recovery restored the starting EQ; independent
fresh reads then confirmed byte-identical original tone, original location/scene/
clean state, untouched saved source bytes, all existing preset references, and
unchanged complete EQ/Matrix settings. USB EQ persistence remains **unqualified**;
this confirms the previously documented limit rather than resolving it. No other
EQ output write was attempted. No original saved preset was overwritten.

This qualifies the native transaction/MIDI path, not every Matrix strip, physical
iPad direct gestures or long-duration operation. Full Release68 remains installed
and its installer hashes are unchanged. Remaining EQ investigation is read-only
until a bounded trace and a specific protocol difference justify another spare test.

## Mac/iPad 68: live route and preservation checks — November 28, 2026

Build68 corrects two Mac connection problems found on actual hardware. Stadium
Wi-Fi discovery resolves the advertised service on its Wi-Fi interface and keeps
that numeric endpoint, avoiding an ambiguous hostname advertised over both USB
and Wi-Fi. Error/official-editor reconnects retain the selected interface as well
as host, port, route and helper; the old retry lost the USB interface.

The sandboxed Catalyst app cannot enumerate processes with libproc. A small,
embedded, sandboxed macOS XPC service now queries native NSRunningApplication and
returns only whether the editor is open. It has no device, network, file or app
control permissions. The app uses public C XPC APIs available to Catalyst; it does
not call unavailable AppKit/NSXPCConnection APIs from Catalyst or weaken the sandbox.
Actual Mac USB: live grid/Matrix availability, knob and thick-bar gestures on a
new empty spare, generic conflict notice, official editor priority, then successful
OK reconnect all passed. Final raw original tone bytes, location, scene, clean
state, saved original bytes, EQ and Matrix match their pre-test values.

Actual iPad → Bluetooth → Mac PedalBridge → Stadium USB: Full and Hybrid each
passed11 spare-only native checks (power, parameter, restore, save only the new
spare, existing preset references, complete original tone and saved bytes). Hybrid
used direct Wi-Fi editing and the helper's USB Matrix availability. Short read
benchmarks were462ms batched Full and262ms Hybrid; these are state-read timings,
not complete edit latency or an overnight stability claim. Three new test spares
remain; no existing saved preset was overwritten.

Packaging correction: owner iPad builds65→68 now update the original
`com.privatezero.stadiumremote` app. Builds using `com.example.stadiumpad` had
installed a second app instead. The duplicate's complete container was backed up;
its Documents folder was empty and the unintended duplicate was removed. A new pre-install validator checks the requested
build/identity, nonempty exact current resources and code signature; Mac validation
also requires the signed, minimally entitled observer. Six validator tests pass.
The DEBUG Bluetooth qualification no longer changes the user's saved helper/mode.

Actual iPad Full PedalBridge official-editor handoff also passed XCTest: the
notice appeared, the helper released Stadium, and the test tapped OK after the
other editor closed. A fresh connection and unchanged complete native tone were
independently recorded. The normal full Release app is restored after tests.

Remaining: a first Mac Wi-Fi attempt after background launch can report a local
network denial even though OK reconnect works; do not mark that permission/startup
case fixed. This run does not qualify every Matrix/EQ edit, long soaks, cable-loss,
regular iPad, Android, every helper/route or distribution. QCPad DriverKit approval
and full beta gates remain separate. No new TestFlight upload in this run.

## Network-denial classification — Apple67, November28,2026

WireSocket observes denied paths directly and preserves that diagnosis through
failed/timeout callbacks; explicit DNS policy denial is also classified even if
no currentPath is exposed.119 Swift tests pass, including denial and ordinary
offline/DNS cases. Signed Mac/iPad Release67 builds pass and are installed.

Actual Mac retry still displays the general network-unreachable message while
OS logs show Local network prohibited. Thus the current OS failure is NOT yet
fully classified by these public callbacks; this remains an open acceptance item,
not a claimed live fix. The already-open macOS admin approval is still pending.
Do not tell the owner the pedal is proven offline: helper connectivity is healthy.
No native pedal writes occurred in these connection tests. New builds preserve
all existing features and do not change studio audio/network settings.

## Generic editor recovery — Apple66, November28,2026

Mac/iPad editor-conflict recovery now says to close any other editors on this
system or other devices connected to the pedal, then tap OK to reconnect.
No vendor editor name appears in that notice. Legacy helper wording is still
recognized internally; the helper now publishes its own explicit status flag.
116 Swift tests and signed Release builds for Mac Catalyst/iPad pass. Both apps
installed. Mac startup actually showed USB-first absent-cable choices correctly.
Physical Stadium USB/handoff tests and Mac network permission remain open; these
build checks do not close those beta acceptance gates. No preset/settings writes
were performed for this wording change, and no new TestFlight upload occurred.

## Automatic USB priority and beta acceptance checklist

Apple65/Android1.3.8(18) check for a physical Stadium USB connection first in
Automatic. Without USB, launch offers Stadium Wi-Fi or PedalBridge; an attached
pedal with an unavailable USB editor gets cable/Remote Access guidance. Explicit
Setup route choices are remembered overrides, including Full and Hybrid. Existing
saved route keys remain compatible; the new override flag distinguishes deliberate
choices from an old remembered automatic route. Apple defers cable switching while
an edit is busy. No uncertain write is replayed.

Apple65 signed build and Android18 original-signer APK build pass;115 Swift and
815 Java parity checks, route-help checks,8 parity loopbacks and5 block-power
loopbacks pass. Apple65 installed. Android tablet is not currently visible for a
new installation or physical route qualification. Current-build cable/override
hardware scenarios remain open in docs/BETA_ACCEPTANCE.md; no new TestFlight upload.

2026-11-28: iPad Full/Hybrid actual spare-only native checks both pass (11 each),
original complete native/saved bytes restored. Full owner QCPad43 driver10 remains
installed; physically keep QC on iPad. StadiumPad iPad64 adds route-appropriate
plain-language recovery and retains every existing feature. 114 Swift tests pass.
Mac64 build/checks in progress; release matrix and physical/signing/domain gates
remain in central Handoff. Do not call the entire beta ready or strip QC USB.

Current 2026-11-28: Android Full/Hybrid representative actual hardware regression
passed (32 checks; spare-only writes and complete restoration). See VALIDATION.
QCPad remains physically on iPad; do not move cables. Current release checklist is
in central Handoff session 2026-11-28-beta-release-qualification. No beta-ready claim.

## Block power and control placement — Apple63 / Android1.3.7(17)

StadiumPad places the remembered Knobs/Sliders selector at the bottom center of
model controls. QCPad is unchanged. The header power icon indicates on/off without
an ACTIVE/BYPASSED text label; tap it to activate/bypass the selected effect block.
Android bypassed grid icons and names are dimmed as well as their borders.

Power uses the existing block-level `/BlockEnableSet` command, affecting both
models in a dual-model block. It checks connection/preset/scene/block/model identity
and expected state, retains saved/live backups, validates acknowledgement and
readback, and never retries or saves automatically. Loopback tests cover success,
stale state, rejected acknowledgement, missing readback and unrelated parameter
changes. Physical power-toggle testing on a spare remains pending; no owner tone
was changed to check appearance. 113 Swift tests, 815 Java parity checks, eight
existing integration tests and five new power failure/success scenarios passed.
Signed Release Apple63 and Android1.3.7(17) installed in place. Android
Full PedalBridge reconnected and its actual power icon, dimmed bypassed blocks
and bottom-center selector were inspected. Apple UI placement compiled; a new
physical iPad layout inspection is pending while QCPad USB testing is retained.
Both owner installer mirrors were copied and SHA-256 compared. No TestFlight upload.

## Android connection clarity — November28,2026

Android1.3.6(16): visible Wi-Fi, USB/cable, Full PedalBridge, Hybrid and Automatic
direct buttons replace the hidden mode dropdown. Route descriptions explain the
paths, helper modes hide direct address fields, and explicit selections persist.
Connection failures show plain-language power/network/cable/Bluetooth checks,
including restarting Stadium if its Wi-Fi has stopped responding. Connection
settings and Close allow leaving a failed retry; raw socket/IP errors no longer
fill the main dialog/footer. Only confirmed editor-open messages claim takeover.

Pure recovery-message checks,815Java parity checks and8loopback transactions pass.
Actual TCL installed in place using its original signer, prefs retained; new
plain-language failure inspected and Full PedalBridge→Pi→Stadium USB connection
observed with live preset/model controls. No pedal reset or helper restart. QCPad
continues separately on iPad direct USB; its native editing qualification is pending.

## Actual iPad gesture qualification — November 28, 2026

The owner enabled XCTest using the iPad passcode prompt; the actual native local
knob/bar gesture test passes. Signed normal owner Release62 restored/launched;
connection/view preferences preserved. Owner installer identity corrected and both
mirrors fully verified; public TestFlight62 identity was already correct. An extra
generic-identity app remains intact pending a complete backup. Physical official
editor takeover/OK reconnect remains **unqualified**: Mac helper Stadium unavailable,
empty discovery, test failed at initial connection before takeover. QC native
controls and actual Cortex Control handoff remain pending. See docs/MODEL_CONTROLS.md.

## Bar sliders and editor handoff — November28,2026

112Swift tests,815Java parity checks and8transaction loopbacks pass. Signed iPad,
Catalyst andAndroid builds pass; updated Mac/iPad/Android apps installed in place.
Actual Mac modal and official-process handoff message verified through CUA, using
a local test address so no pedal request was made; blank address restored via UI.
iPad is locked: install succeeded but launch/physical gestures were not qualified.
Studio audio, tones, saved presets and libraries unchanged. Public build62 is now uploaded/processed/submitted, Waiting for Review; see docs/TESTFLIGHT.md.


Apple62 / Android1.3.5(15): model sliders are thick18pt filled bars without circular
handles. Existing44–48pt hit areas and rotary view retained. Mac Catalyst detects
Helix Stadium locally and releases its session for the official editor. Unexpected
connection loss stops reconnect loops and shows an explanation with OK to reconnect.
A generic failure says another editor *may* be using Stadium; remote Mac applications
cannot be detected by a Pi/tablet. Interrupted edits are discarded, never replayed.

## Draggable model controls — November 28, 2026

iPad/Mac1.2.1(61), Android1.3.4(14): model parameter panels offer a remembered
Knobs/Sliders choice. Rotary drag uses up/right to increase, down/left to decrease;
sliders have thicker tracks/larger handles and44–48pt hit areas. Native switches
and choices remain discrete. Hype stays pinned. Local drafts are canceled on
interrupted gestures; confirmed edits retain existing native context, metadata
validation, intent coalescing and no-replay checks. See docs/MODEL_CONTROLS.md.

112Swift tests,815Java parity checks and8transaction loopbacks pass. Signed Apple
and Android builds pass; physical Android knob/slider view switching inspected
without live tone writes. Apple physical control gestures remain unqualified: XCTest timed out enabling
automation before the new local-only harness test could execute.
No preset save/recall, global/studio audio/default/gain or helper service changes.

Signed release61 restored/launched on iPad after the automation initialization
failure; normal AndroidQCPad6 remains open. Mac61 and both Android updates installed
in place. Six current QCPad/StadiumPad installers verified in both owner mirrors.
No new TestFlight submission; existing QCPad39 status is separate.

## Public downloads and platform delivery

The repository is now public. See [platform delivery receipts](docs/PLATFORM_DELIVERY.md)
for Mac/Android or Mac/Pi downloads, checksums and actual qualification limits.

## Mac host and Android refresh — November27,2026

The new Mac Catalyst target (macOS15+, Apple silicon build) compiles the same SwiftUI/editor/transport sources as
iPad, including direct Wi-Fi/USB, Full PedalBridge and Hybrid, Matrix, Command
Center, EQ, performance views and librarian. It uses a separate Mac bundle ID and
settings; it does not replace the optional StadiumPad Companion. Android1.3.2(12)
rebuilds the current equivalent feature set with retained PedalBridge/Hybrid
support. Version numbers are platform-specific, not an indication of feature lag.

Mac: generate with `STADIUMPAD_MAC=1 STADIUMPAD_DEVELOPMENT_TEAM=YOUR_TEAM python3
Scripts/generate_project.py`, then build `StadiumPadMac.xcodeproj` for macOS /
Mac Catalyst. Use your own signing identity. The source target shares the iPad
UI rather than maintaining a separate desktop imitation. The `--desktop-preview`
argument is a local no-connect layout preview.

Validation: signed optimized Catalyst build;112 Swift tests;815 Java schema/routing
checks and8 native loopback transactions. Physical Mac/Android direct USB, radio
and live editing are not newly qualified in this session; existing Matrix/EQ
qualification limits still apply. Owner practice audio, live pedals and the Pi
service were left unchanged. Installers are development builds, not notarized
Mac/App Store or Google Play releases. No new StadiumPad TestFlight upload.

# Current direction — Hybrid and Full PedalBridge (2026-11-26)

This section supersedes the older BLE-only direction below. Keep explicit Hybrid
and Full PedalBridge choices. Hybrid native SUB/DEALER traffic goes directly over
Wi-Fi after matching the selected helper's native Stadium identity; only typed
Matrix MIDI uses its exclusive USB-verified matrix-session lease. Missing direct
Wi-Fi falls back read-only to Full PedalBridge on connect. Full mode never silently
switches to direct Wi-Fi. Reconnection does not replay uncertain edits.

`ParameterIntentBuffer` / Android `ParameterIntents` coalesce only unsent explicit
user gestures. Own acknowledged values can become the expected value of a later
same-control intent. Every other context and parameter guard remains in the native
session. Pending UI order/title/values must never mutate the authoritative snapshot
or authorize a save. Clear all pending work on failure/disconnect; preserve unknown
native data. Remember helper + mode, and do not open settings on a normal launch.

# Current direction — Bluetooth appliance (2026-11-26)

This supersedes the historical manual pairing and dashboard workflow below.
StadiumPad's normal PedalBridge route is BLE only; direct Stadium USB/Wi-Fi routes
remain separate. Discover nearby helpers and tap one. Internal identity tokens
are bootstrapped automatically, saved per-app and never displayed/logged; the
native device/generation/preset guards still apply. Explicit owner direction is
private trusted use, no login/code/link. Do not reintroduce pairing friction.

`BluetoothEditor.swift` provides Core Bluetooth discovery, one shared LE CoC link,
logical streams and bounded lossless compression; `WireSocket` keeps the native
ZMTP client unchanged. Android's BluetoothBridge has the same framing and a Socket
facade so existing native transactions and Matrix validation remain in place.
Bluetooth info protocol2 is distinct from the nested helper JSON protocol1.

`PedalBridgePreferences.swift` and Android's dedicated helper settings expose
status, Pi-only Wi-Fi and dashboard, and worker restart. No arbitrary remote
commands or pedal writes are part of helper administration. Bluetooth permission
is the normal OS prompt; there is no pairing/login ceremony. Each app remembers
its selected helper independently, enabling separate Stadium and QC bridges.

Physical iPad/Pi/USB reads pass, including a0.93s measured batched state read;
final switching/restart checks are ongoing. Android RF and Pi reboot remain
unqualified. Mac/Pi helper source is in the separate private PedalBridge repo.
Hardware-only XCTest qualification is opt-in (`STADIUMPAD_BLUETOOTH_QA=1` during
project generation); routine UI tests do not contact a pedal. Never replay edits
on stream loss. Do not claim QCPad's BLE client is implemented.


## Pi discovery — November 25, 2026

StadiumPad iOS 1.1.1 (51) and Android 1.2.1 (8) discover `_pedalbridge._tcp`
helpers from the connection screen. Pi advertisements can supply a dashboard
port; an explicit link opens its authenticated dashboard for the private pairing
link. Mac helpers are listed with instructions to copy their private link.
Discovery never pairs, changes a saved TLS pin/token or sends pedal commands.
Android cancels old resolver callbacks and timers when searches/routes change.

iOS device/simulator builds and 101 Swift regression tests pass. The regular-iPad
simulator screen was inspected: discovered Mac and dashboard-enabled helper entries
fit inside the connection popover. Android APK compilation/signing passes. Physical
Pi/client/AP/USB acceptance remains pending; existing hardware qualification limits
including USB EQ confirmation remain unchanged. No TestFlight upload in this task.

# StadiumPad — AI / LLM contributor handoff

Give this file and README.md to your coding model. Read AGENTS.md and the actual
source before changing behavior. This guide grants no hardware or publishing access.

## Architecture

- Sources/StadiumProtocol: bounded ZMTP framing, OSC, MessagePack, typed read/edit
  commands, metadata validation, DeviceSnapshot projection, StompAssignment planning.
- Sources/StadiumNetwork: Network.framework sockets, request correlation, FIFO
  transactions, backups, edit/readback/save/copy and scene/controller operations.
- iPad/Sources: SwiftUI editor, connection monitor, discovery, scrolling folder
  browser, category/model selection, parameter controls and performance/tuner views.
- Android/app/src/main/java/com/privatezero/stadiumpad: native Java protocol, FIFO
  session/monitor, original Canvas tablet editor, Android NSD and guarded workflows.
  Build scripts use external Android SDK/JDK/build/signing paths; bundled catalogues
  are copied locally from the same generated iPad resources. No WebView or bridge
  Mac is needed for editing. File transfers use the optional companion. Shared synthetic Focus vectors verify arithmetic parity.
- Sources/StadiumProbe: explicitly invoked read-only research CLI.
- Sources/StadiumEditCheck: explicitly invoked spare-only edit harness.
- Tests: synthetic data and loopback peers. Hardware data is never a test fixture.

## Critical invariants

Use typed operations, never an arbitrary OSC/property-write UI. Parameter/model
contexts include connection origin, preset/snapshot, path, **visible position**,
internal block ID, model ID and model slot. Never substitute block ID for position.
Reject stale values/contexts instead of replaying them. Session snapshots are
coherent across preset/snapshot reads. Serialize whole transactions, not just frames.

Retain raw `_sbepgsm` preset bytes for preservation. Normalized FourCC maps are for
inspection; re-encoding them can corrupt native graphs. Save Copy allocates only an
empty User slot, verifies it again, records allocated identity, stores exact raw
bytes only to that allocation, and independently verifies before opening it.
Do not overwrite occupied slots. Owner-directed UI preset selection means discard
unsaved edits after backing up saved/live bytes; it does not save or create a copy.
Internal load helpers remain strict by default. Never opt copy/recovery code into
discard merely to bypass a failed preservation guard.

ACK is necessary but insufficient for parameter/model/save claims. Check actual
readback, clean state and stored content. No automatic retry after an uncertain
write. Back up saved and live state before edits. Never auto-save performance edits.

Footswitch plans resolve actual source/controller/target assignments. Preserve
inverse ranges and multi-target behavior. Commands, MIDI, timed/momentary behavior
and ambiguous targets are not supported; do not execute a partial approximation.
Tuner uses only the two known open/exit events; no live note/cents feed is established.
Do not fabricate a note meter or claim an ACK proves a pitch reading.

Disconnect/switch must invalidate old contexts, pending dialogs, inventories and
selection. Never restart a connection by recreating its owning root View with an
ID changed inside connect(): that creates a reconnect/cancellation loop. Routine
Task cancellation must not be shown as a connection error.

Native block reordering uses a bounded adjacent-swap `/doAgenda` batch within one
row, not delete/recreate. Agenda ACK's changed flag may be 0 or 1; it differs from
ordinary zero-status ACKs. Confirm the entire expected rotated layout, every model/
harness value and controller assignment configuration. Native entity/set ordering
and runtime byps/togl flags are not configuration edits. Preserve unknown fields;
never ignore actual assignment ranges or block enabled/parameter values. Reject
cross-row/path moves, IO/routing-node moves and uncertain branch boundaries.

Focus uses locally generated complete maps, float32 triangle interpolation and
strongest-point discrete choices, credited to helix-stadium-tools. Never drop a
missing non-excluded parameter and publish a partial tone. Supplemental native
controls are marked focusOnly and hidden from ordinary parameter browsing.

Batch edits validate every initial expected value before sending, retain native
backups, apply switches/integers before floats, check identity while running, and
confirm all final values. No retry/save on error. The view coalesces newer gestures
and stops queued work on close/target changes. A running batch finishes validation;
close does not abandon an uncertain write mid-response. Opening the view sends no
parameter writes. Keep start-tone restoration separate from desktop user defaults.

## Validation and delivery

Run `swift test` and Python loopback tests as documented in README. Add meaningful
regressions for behavior changed. Use native SwiftUI viewport rendering for Pro,
regular landscape and portrait when changing layout. DEBUG verification harnesses
must be explicitly invoked; Release must never auto-edit for a test.

Hardware writes require the user's explicit authorization and newly allocated spare
copies, preserving existing saved contents and unsaved source edits. Persist intent
and each allocation so interrupted tests cannot blindly allocate/retry. Audit stored
original hashes afterward. Never use production presets as write destinations.

## Public-source hygiene

Never commit credentials, signing identities/profiles, private addresses/device IDs,
traces, captures, presets, generated vendor metadata, build caches or installers.
Use configurable paths and local environment variables for signing/builds. Keep the
MIT upstream notice. Credit research accurately, including controller interpretation.

Current gaps are listed in README. Offline mode remains planned. Android tablet source is implemented; its current
qualification and remaining limits are recorded in Android/README.md. Do not
confuse a view render, an injected gesture and human physical acceptance. No cloud synchronization exists. A future
sync design needs device identities, conflict handling, explicit destinations,
backups and preservation of unknown native data before it can safely write.

## Live selection (0.6.5)

`/SelectedBlockSet ,iii [commandID, zeroBasedFlow, visiblePosition]` changes the
pedal's transient selection. It emits `/setSelectedBlock ,iiii
[source, commandID, flow, position]` on the subscription stream, with no ordinary
`/status` ACK. Keep the event reader running while the FIFO transaction waits for
the matching command ID and location, then revalidate context. A missing/wrong echo
fails without retry, Save, parameter writes or a disconnect. Do not send the incoming
`/setSelectedBlock` notification as a command. A block may contain multiple model
slots; the event has no slot field, so retain the current slot at the same location.
Never echo externally applied selection back onto the network. Incoming events apply
immediately and reconcile against the refreshed snapshot; external model changes
also select the changed visible slot. Ordinary polling must preserve category browsing.

Startup selection remains unresolved: firmware1.4.2 rejected both SelectedBlockGet
and GetSelectedBlock. Fresh connection/snapshot replies and enumerated properties
provided no verified current-block field. A private, loopback-only trace of the
installed desktop editor's startup also showed no selection query/event; its initial
selection did not match the last independently observed pedal selection. These
observations do not prove no other getter exists. Do not simulate a read by sending
SelectedBlockSet or present cached focus as guaranteed current hardware state.

## Remembered selection (0.6.6)

Each client stores a local preference under a hashed device serial (endpoint/port
fallback) plus the actual active preset content ID. Never key by display name,
list position, prior app preset or transient connection UUID. Restoring is entirely
local: it must not send SelectedBlockSet, LoadPreset or Save. Use the fresh active
preset's own record; no history means ordinary valid-block fallback. Resolve stored
flow/internal block ID/model slot against fresh blocks, allowing within-flow moves;
removed, ambiguous, invalid or missing slots cannot reuse a stale edit context.

Remember explicit tablet choices and accepted external selections. Persist external
focus after coherent refresh so a pending preset transition cannot overwrite the
previous preset's preference. Initial fallback/preview renders do not overwrite
history. Preserve live-event precedence and reject stale focus after a newer local
selection. iPad and Android have independent local histories; this is not cloud sync
or a verified read of the pedal selection while the tablet was disconnected.

## Librarian and Mac file companion (0.7.0)

Librarian uses the full workspace, with no Home preset sidebar or preset mode bar.
The native category rail and independently scrolling folder/content panes exist on
both platforms. Containers: Templates -3, Favorites -8, Factory/User IRs -10/-11,
Factory/User Clones -13/-14. User clone category folders -22...-25 are real negative
IDs; retain type1002 and owner validation. GetCloneHierarchy may be empty despite
real clones. Enumerate actual GetContainerContents folders instead.

Companion/ is the optional macOS14+ HTTPS/SFTP file service. It requires the user's
installed supported official editor; no vendor identity is bundled or persisted.
The local runtime decoder is credited to former upstream MIT research. New editor
hashes fail closed: do not relax the fingerprint check or distribute extracted keys.
The tablet stores only its own pairing token/certificate pin in Keychain/Android
Keystore-encrypted preferences. No arbitrary command/path/host proxy API exists.

Sources/StadiumLibrary is a bounded local JSON agent with a typed whitelist, using
existing serialized StadiumSession transactions. Require exact device serial hash,
CID/UUID/name/owner/category and independently confirmed readback for mutations.
AddContentsToContainer's last flags 0,1 mean verified move; 0,0 copies and cannot
confirm a move. New folders require ownr1. Exports wait for cloneArchiveExportReady,
not an ordinary status ACK. GetContentPath replies include trailing zero status.

Clone uploads use exclusive unique staging, byte readback and one atomic rename
into the native ingest folder followed by a non-truncating close-write notification. Refuse logical AND physical UUID collisions before
commit. Journal intent first; never replay uncertain jobs. Preserve opaque/encrypted
clone members exactly. Never decrypt/rewrite protected DSP assets or overwrite an
existing identity. Delete/rename retains a Mac archive backup; built-ins and protected
content are refused. Do not test deletion on valued user content.

Download Library is read-only apart from native export-cache generation. ZIP entries
contain original User clone archives, User IR WAV files, and Library.json with
metadata/checksums. Validate actual IR paths and normalized symlinks remain in the
IR subtree, WAV headers, size bounds and before/after library consistency. Clients
verify the entire ZIP hash before retaining a durable backup; do not expose partial
success. IR upload/assignment, clone-to-model assignment, other Librarian writes and
complete desktop parity remain unimplemented. The Mac must be open for file
operations, not routine editing. The current Mac owner build is development-signed,
not a notarized public release.

Explicit DEBUG/instrumentation harnesses are not normal startup behavior. Strip
pairing links from private test plans after use. Keep all real archives/IRs, device
IDs, tokens, host keys, captures and installers out of source and test fixtures.

## iPad Command Center (0.8.0)

`CommandCenter.swift` defines source descriptors, category restrictions, validated
parameters, exact command contexts and clipboard values. `CommandCenterView` uses
original vector controls; do not copy vendor artwork/XML. Generate the ignored
functional `CommandCatalog.json` with `Scripts/prepare_command_catalog.py` from an
installed official editor. Missing metadata disables controls instead of guessing.

`attachCommandWithType` replies with the new command ID twice, not a source ID.
Stored XY sources have local=-1 even though attach uses local=0; Instant local=0,
context=instant index. Onboard EXP2 uses local42/context1; EXP1 context0. Physical
switch contexts are bank1/2. Never equate a command/source ID to its visual index.
`func` is the continuous flag, not the visible Command subtype: switches use pvlb,
Instants pvla. Snapshot removal is lowercase `/removeSnapshotCommandParam`.
Only Action and MIDI Command exclude snapshot control. Continuous runtime Value
is excluded from clipboard data. Clipboard All rejects unrecognized sources rather
than copying a partial layout. Clear All removes commands, retaining effect controllers.

Setlist destinations are indices (Factory0, User1, custom folder position+2),
preset destinations are positions within that list, never content IDs. Selecting a
setlist also resets its preset position to0 using separately checked FIFO writes.
The two onboard expression selector colors choose separate assignment contexts.
If Command1 uses Toggle, Command2 Action is displayed/disabled as Toggle like the
desktop editor. Appearance writes allow only the selected stomp's label/color keys;
labels max24 characters, colors0...11. Preset/Snapshot labels are automatic.

Assignments use backup, exact context revalidation and independent graph readback.
An uncertain write is not retried. Editing assignments does not execute them, but
Instant commands can execute on preset recall: remove transport-affecting Instants
before Save/reload tests. Physical tests allocate/preserve spares and journal intent
before writes. Never remove a test intent marker to replay an uncertain batch.
Android still has its previous Command Center placeholder; do not claim parity.


## iPad Global EQ (0.9.6)

`GlobalEQState` validates the entire seven-band/three-output schema. Unknown keys,
missing/duplicate band or parameter IDs, invalid values and wrong output IDs refuse
writes. Native values include boolean enables, float32 controls and integer slopes.
Numeric native FourCC keys use the exact unsigned32 MessagePack tag observed in the
desktop. Do not use this settings encoder to rewrite native presets.

`GlobalEQOperation.liveUpdates` emits the native individual band/control properties
for gestures, output enable and level. Native whole-output Paste/Reset messages are
separate operations. Session serializes fresh-state comparison, original native and
effective live backups, each live command/ACK, allowed partial-echo and other-output
checks, the native `globals.eq` commit/ACK, then device-owned `global.eq.sync` readback.
Never publish the sync mirror to manufacture successful readback. Compare the raw
stored reply after commit, not the shadow containing live-event echoes.
Native commit ACK precedes updated readable settings: hardware measurements found
stale replies beyond1.85seconds and a restoration settling at3.07seconds. Poll reads
at150ms intervals for up to5seconds, never repeat live/commit writes. `stageGlobalEQ`
serializes and backs up live DSP updates without waiting for that delayed readback;
its returned state is optimistic after ACKs, not storage proof. The view coalesces
updates at40ms and requests a single commit after150ms idle. `commitGlobalEQ` serializes
its guard/commit and each read individually, releasing the FIFO while sleeping.
A newer live-write revision supersedes the old confirmation. Monitor cancels its
old confirmation task and rejects background refreshes started before a newer edit.
Retain at most32 known committed roots so delayed snapshots cannot rewind newer
live state. Unknown external state still invalidates guarded writes.

Native own write echoes can arrive seconds late (observed2.63seconds after a newer
read). Track at most256 exact DSP request-ID/blob receipts, pin the correlated echo
source, and suppress only matching own receipts; other clients’ events still apply,
even with the same request ID/payload. Reset receipt/history/revision state on disconnect.
If readback still mismatches, say the change was sent and confirmation is incomplete;
never imply nothing changed after a successful live write.
No uncertain write is automatically retried. Do not save/recall presets for EQ.
Copy includes source bypass; Reset preserves destination bypass.

Important validation correction: owner reported 0.9.0's iPad graph changes did not
appear on the Stadium's own EQ screen. Earlier41hardware/17native API checks proved
command ACKs, stored sync-property values and preservation, not actual front-panel
or audio-engine changes. Never equate sync-mirror readback with independent DSP
verification.0.9.0 used whole-output messages for gestures and omitted the native
`globals.eq` commit in favor of a readable sync property. That substitution was
not justified by `globals.eq` being absent from property lookup: a command-style
property can be consumed without a registered readable value.0.9.1 restores the
observed native commit. The owner reported that 0.9.1 still did not update the
pedal. An isolated three-channel desktop trace then confirmed automatic stored-state
updates with no direct mirror write; the owner confirmed the native level change
on the pedal. Version 0.9.2 removes mirror writes. The owner subsequently confirmed
Level control and build20 graph Frequency/Gain follow on the pedal, but20's immediate
stored check falsely failed. Version0.9.3 waited for device readback; owner confirmed no warnings but reported lag.
Version0.9.4 separated streaming/verification; owner confirmed better response but
saw a false external-change warning from delayed own echoes. Version0.9.5 adds
receipt matching and refresh guards. The owner’s earlier warning reply was later
clarified as possibly an older test. A fresh clean build24 native check and human
touch test confirmed responsive pedal follow without warnings. Physical observations do not establish audio response;
no resolved-pedal-update or acoustic/power-cycle persistence claim until verified.

Desktop DSP broadcasts can precede an unchanged/stale sync-property read. The
connection-scoped EQ shadow applies validated live broadcasts; changed full sync
reads replace it. Coalesce pending typed properties and preserve newer events across
older in-flight reads. Reset on disconnect. Gestures coalesce and refuse stale or
disconnected edits. Leaving the view discards unsent changes; sent transactions
finish/read back. `EQResponse` is our visual approximation, not vendor DSP.
Android EQ is not implemented here. Debug-only STADIUM_TRACE_GLOBAL_EQ=1 records a
private owner-side wire trace capped at8MiB for diagnostics. A single atomically
replaced `global-eq-last-edit.json` records the last requested edit and its stored
readback/error result even after that cap; `global-eq-last-failure.json` separately
retains the last failure so later success cannot erase it; it is diagnostic evidence, not a
physical-DSP confirmation. Never publish captures/preset data.


Build24 includes a one-shot DEBUG `--verify-global-eq-stream` harness. It requires
an explicit new `global-eq-stream-intent.json` authorization and refuses an existing
started marker, a different spare preset, or an enabled quarter-output EQ. It drives
the real Monitor staging/idle-commit path, supersedes a settling commit, verifies
the final stored state, restores the captured complete original output, and checks
preset/edit-buffer/snapshot preservation. On native Pro,13checks passed; maximum
individual live transaction latency was0.4223seconds. This is business-logic/network
qualification, not a substitute for human touch testing. The owner subsequently
confirmed the fresh build24 graph was responsive, followed on the pedal and showed
no warning. Final Release24 was installed/cold-launched; no new TestFlight upload.
Do not replay a partial run or expose its real native data. Debug records now carry build
and diagnostic schema; write failures retain a separate small diagnostic text file.

## USB transport and Matrix guitar volume candidate (0.10.0 / 46)

Read docs/USB_MATRIX.md before continuing this work. Carry the discovered NWInterface
into both editor sockets; a wired interface type alone did not qualify. USB mode
must never silently use Wi-Fi. CoreMIDI volume is direct from iPad, not a Mac bridge.
Keep USB/network device identity binding explicit and invalidate availability on
MIDI detach. Read actual MIDI channel settings and refuse linked/conflicting outputs.
The popup exposes only typed documented per-channel controls; there is no arbitrary MIDI sender UI.

Bulk server.mixer.state can lag a device Home-level event. Use the bounded,
connection-scoped live overlay and a new output receipt to confirm MIDI changes;
never overwrite a mirror or use an estimated MIDI inverse to skip restoration.
Preserve queue coalescing and current MIDI thumb position. Initial position mapping
remains approximate. Live notifications do not prove acoustic/pedal-screen behavior.
Native Phones/Home Solo and pan qualification passed; broader device coverage,
unplug/replug and USB EQ stored confirmation remain open;
never convert the candidate into a claimed release based only on synthetic tests.

## Matrix popup (development candidate 0.10.0 build 45)

A single Matrix Mixer header button opens MatrixMixerView. Its output selector uses
three accessible icon buttons; selection is remembered locally. Opening never sends MIDI. Close reads attached output and uses the closing plan
(distinct output, original output, original output) before dismissing locally.
Missing USB still permits local Close; errors dismiss locally with no retry or
claim of confirmed pedal visibility. Swipe is disabled to prevent bypassing Close.
Do not send from onDisappear. Explicit popup output taps use MatrixPanelCommand's distinct-output
then target plan. Home0 is NOT an established absolute panel close: owner42testing
showed same-output toggling despite it. Do not restore Home0/output batching.
StadiumSession.navigateMatrixPanel serializes the two stages, checks fresh global routing,
requires a new matching syncMixAttachedOut receipt per stage and allows the first UI
transition to settle. MainActor USB identity/generation is checked adjacent to each
send. No uncertain stage retries or advances. Selecting output affects screen/knob
target only, not levels or presets. No writes from onDisappear, output observers or header entry. WiFi-only/preview remains local. No verified panel-visible getter/event
exists; attached-output alone must not auto-open a closed iPad popup. The one-shot
DEBUG icon check tests repeated targets and preserves preset/mixer settings; its
success does not constitute visual pedal-screen proof.
MatrixConsoleState strictly parses the nineteen documented sources per output;
source IDs differ from CC order (Home=source5/CC11, Song=source14/CC16).
MatrixConsoleCommand exposes only typed channel fields, never arbitrary MIDI CCs.
Mute/solo CCs are toggles: require the opposite live state. Solo currently sends
127 then0 as a press/release pair, verified on/off for Phones/Home. Never
retry uncertain toggles. Coalesce level/pan gestures, but never toggle commands.
Every transaction requires a new matching output/source/field live receipt and
preserves unrelated known and unknown data. Bulk properties can stay stale after
MIDI writes. Retain bounded live overlays per connection for all four channel fields.
Disconnect/close/output switching clears pending gestures; in-flight transactions
finish confirmation. MainActor connection identity is checked adjacent to USB send.
No meters, main-knob writes, output linking or all-channel Reset are implemented;
do not fake these or claim full pedal parity. Initial level thumb remains estimated;
actual dB readouts are live, and calibration requires independent hardware evidence.

Clear Solos is a separate absolute CC103 operation for one output, not a loop of
unconfirmed Solo toggles. Its menu remains usable after an uncertain toggle, with
fresh connection/USB identity/channel/link guards. Require new off receipts for
all previously active known strips and preserve every non-solo mixer field and all
other outputs. Do not retry an uncertain clear. The guarded DEBUG Solo qualification
uses a reviewed UUID, starts only with all Phones solos off, preserves saved/live
preset bytes, tests Home on/off once, and uses one absolute clear as recovery only.
Do not replay marked runs or enable these tests on normal launch.

## Matrix gesture queue and modal rendering

MatrixGestureQueue owns coalescing, in-flight tickets and visual thumb positions.
Show the newest continuous request immediately; an older receipt cannot rewind it.
Toggle flags always use actual device state and are never coalesced or shown as
confirmed optimistically. Reset invalidates old tickets; canceling queued gestures
does not abandon an already-sent transaction. dB labels remain actual readback.
MatrixPan uses the observed1.4 mapping clamp((MIDI−64)/63,−1,1), with float tolerance.

Matrix operations participate in the busy guard without publishing a redraw of the
hidden editor behind the modal. Ordinary editor operations still publish busy;
closing the modal or disconnecting releases the Matrix exclusion correctly.
--show-matrix opens only the popup. Layout rendering requires the separate
--capture-matrix-layout or --verify-layout flag; don't run heavy preview captures
concurrently with gesture measurements. The opt-in DEBUG gesture test exercises the
presented production model/queue, samples CADisplayLink main-thread frame pacing,
uses small Phones/Home pan requests, restores Center and checks saved/live bytes.
It requires its own exclusive UUID marker. Combined qualification runs Solo then pan
sequentially, never concurrently. The on-device matrix-tests-gate.json disarms debug
helpers after testing; malformed existing gates fail closed. The delivered gate is
disarmed. Equivalent pan endpoints may skip a send only with a prior fresh matching
receipt; estimated volume mappings never authorize a no-op.

## Matrix expansion and scroll gestures (build 45)

Home/Song insert child strips into the same horizontal ScrollView. The HStack keeps
its full intrinsic horizontal width; never squeeze expanded controls into the viewport.
MatrixFaderTouchSurface bridges a clear UIKit view over the existing SwiftUI fader
artwork. Its UIPanGestureRecognizer delegate rejects horizontal velocity before
recognition begins, so the enclosing ScrollView can claim that swipe. Vertical
pan/tap callbacks update the existing binding and release on end/cancellation.
VoiceOver adjustment remains on the SwiftUI element. An initial simultaneous
SwiftUI DragGesture passed vertical edits but failed the far-end swipe test; do
not restore that workaround or a minimumDistance0 exclusive drag.

MatrixScrollHarness is DEBUG-only, synthetic and has no monitor/session/MIDI sender.
The optional STADIUMPAD_UI_TESTS=1 project-generation flag adds StadiumPadScrolling
with iPad/UITests/MatrixScrollingUITests.swift. Its launch argument bypasses the
normal connected editor. Native UI tests check expansion, far-end reachability,
unchanged values during horizontal swipes, collapse and vertical adjustment after
a sideways gesture. Release does not include the harness. Distinguish simulator
passes from physical automation; the first physical run timed out enabling automation.

## Song strip display labels (build 46)

MatrixStrip.displayName maps only sourceIDs6–10 whose native name is the matching
case-insensitive trimmed Track1–5 default to Drums/Bass/Guitar/Vocals/Other. Prefer
all specific native labels. Other IDs/names are unchanged. UI footer, Pan title
and accessibility names use displayName; raw name, property bytes, IDs, routing,
state equality and write receipts must remain native. These are the documented
standard stem labels, not a claim to have fetched active-song custom metadata.
The observed remote Matrix data still returns Track1–8 while the pedal shows stem
names. Do not hard-code names into raw properties or reorder sources to match them.

### iPad top navigation (build 47)

The five EditorSection buttons stay centered on screen. Matrix Mixer sits directly
to their left and EditorMode directly to their right, with dividers and 10-point
gaps. The grouped header compensates for the unequal flank widths to preserve
the core center; connection/status remains separate at the left edge. Modes are always visible labeled icons, separated from
Songs by a divider. A mode tap sets section to Home then selects the mode; the
existing mode/section observers retain tuner exit behavior. Do not restore the
preset-bar-only segmented picker. Header buttons share navigationButton styling.

Build 47 validation: physical iPad Pro build/install/launch and native renders at
Pro landscape, regular iPad landscape/portrait and library/other section sizes.
98 Swift unit tests and 30 Matrix loopback tests pass. This presentation change
does not send Matrix writes or change source routing; no pedal settings were
changed during validation. FootPressIcon is original SwiftUI vector artwork.

### Tuner navigation (build 48)

TunerBoard has an exit callback: Turn Tuner Off selects Home/Preset, which sends
the exit command through the existing mode observer. Main toolbar sections use
selectSection, explicitly clearing Tuner even when Home is already selected.
Modes use selectMode; entering Tuner sends open automatically, and an explicit
repeat tap reopens it. MatrixVolumeBar calls beforeOpen to leave tuning too.
setTuner must not guard on editor busy or own that shared busy flag: the session
FIFO transaction lock serializes tuner commands behind pending work. Otherwise a
busy editor silently drops automatic entry/exit. No live pitch support is implied.

Build 48 qualification: 98 Swift tests and 30 Matrix loopback tests pass. An
explicit DEBUG-only --verify-tuner-navigation check on the connected iPad executes
the actual view navigation callbacks and observes session acknowledgments: entry
while editor busy, Off/Home return, entry from Librarian, exit through each of the
five main sections, final Home/Preset with tuner off (13 checks, 12 acknowledged
tuner commands). This verifies command acceptance and local navigation, not pedal
screen pixels or live pitch. Native Tuner layout inspected. Final app relaunched
without verification flags; no preset or mixer settings changed.


## PedalBridge — 2026-11-24 development1.1.0(50)

Owner changed architecture: tablet Wi-Fi → Mac/Pi helper → Stadium USB network + MIDI, with helper Wi-Fi-only fallback and Matrix unavailable without matching USB. Quad Cortex deferred. Separate privatezer0/PedalBridge development repo. Preserve direct Wi-Fi/USB modes.

PedalBridgePair validates private URL fields and redacts description. PedalBridgeConnection obtains target identity/generation then shares a random lease across pinned-TLS updates/commands; WireSocket authenticates before ZMTP, never traces the token, and preserves bytes buffered beyond the JSON newline. Native session transactions/backups/readback remain unchanged. Monitor requires bridge snapshot identity to match preflight. Keychain settings and startup routing are centralized to avoid the previous competing auto-connect task losing the pair. DEBUG private-file import is explicit, removes the file, and is not a production secret persistence path.

Matrix callbacks use the bridge only for a bridge route, retain adjacent MainActor connection/token checks, and never fall back silently to local tablet MIDI. Helper validates actual MIDI settings, its editor lease and physical USB identity; send success is not pedal readback. Direct callbacks stay intact. Wi-Fi-only helper has no Matrix. Upstream/USB changes revoke streams; uncertain writes never replay. Android uses the equivalent TLS preface and encrypted app-only Keystore pairing; direct USB/Ethernet uses per-socket Android Network binding, not process-wide routing. Android original feature gaps remain.

Validation here:101Swift tests; existing Matrix loopback suite;10helper TLS/auth/lease/Matrix-mapping tests; repeated native Swift read-only sessions through real helper; physical Pro read-only snapshot/live events plus Matrix ready with local USB MIDI false; native Android emulator read-only snapshot and3Matrixoutputs through same Mac app. No physical writes, preset/save/firmware/audio changes. No new TestFlight submission. Physical Android/native USB and bridged Matrix writes pending. See helper README/ARCHITECTURE for Pi plan, helper lifecycle and current limits.

## Android 1.2.0/code7 — November 24, 2026

Supersedes older Android-placeholder claims above. Native typed GlobalEQ, CommandCenter,
Matrix engines and WorkspaceController/View/MatrixPopup now port the current tablet
presentation and guarded transaction approach. Session update frames feed EQ/Matrix
state with validated native numeric/Boolean flags; unrelated undecodable broadcasts
do not tear down the editor session. Coalesced live gestures, final confirmation,
stale-context guards and private exact backups remain separate. MatrixUSB matches
only the selected Stadium physical endpoint and requires owner identity confirmation.
PedalBridge sends typed authenticated Matrix operations, retaining its connection's
resolved peer address with unchanged TLS pin/token/lease/device/generation checks.
No automatic command replay or audio routing changes.

See Android/README and docs/VALIDATION for measured scope. Physical TCL helper Matrix
pan/M/S checks pass/restored. USB-upstream EQ persistence is still unqualified despite
ACKs; recovery restored baseline and preset bytes. Do not remove the confirmation
guard or write the device-owned global.eq.sync mirror to manufacture success.
Native Canvas render/layout checks are distinct from physical screenshot acceptance.
No new Apple build or TestFlight upload was made for this Android update.

Command Center live qualification:285checks pass on one independently allocated
spare, including assignment/parameters/snapshot flags/copy/paste/appearance and exact
spare restoration plus unchanged original saved presets. Initial stale post-recall
context stopped before a write; explicit reviewed continuation used the same spare
and fresh context. No allocation or command write was blindly retried.


## Matrix USB entry guard — November 26, 2026

The top Matrix Mixer icon is gray when the current connection has no usable USB
Matrix transport. Tapping it explains: “Stadium must be connected via USB to either
PedalBridge or your tablet to use Matrix Mixer.” It does not open the popup, exit
tuner mode or send pedal commands. Direct tablet USB still requires the existing
identity confirmation before controls can write; bridged access uses the helper's
verified Matrix capability. A connection/USB loss dismisses the iPad sheet.

iPad 1.1.1 (52) builds and is installed on the owner's Pro. The unavailable-entry
UI test passed; simulator layouts inspected. 102 Swift tests pass. Android1.2.2
(code9) builds/signs, passes809 schema/routing checks plus8 loopback transaction
tests, and its gray navigation was inspected on the emulator. The physical Android
tablet was not available for this install. No live Matrix write test or TestFlight
upload was performed. Physical iPad read-only diagnostics confirm a PedalBridge
Wi-Fi connection,20 blocks and incoming events after the helper recovery.


## iPad folder memory and foreground reconnect — November 26, 2026

Build1.1.1(53) remembers the last opened user folder separately for each Stadium.
When folder inventory arrives, it expands that folder and collapses the others,
including All User Presets. Without a valid saved folder it uses the folder
containing the active preset, then All User Presets. Duplicate membership retains
the preferred folder. Folder expansion and successful row selection save the
preference; search can temporarily reveal matches without erasing it. No folder,
preset or pedal setting is changed by this preference.

Brief inactive states no longer close the editor. Backgrounding releases the
connection; returning resumes only a previously active PedalBridge connection,
with a fresh lease/snapshot after prior disconnect completes. Explicit disconnects
remain disconnected. Interrupted edits are never replayed.

105 Swift regression tests pass. A synthetic iPad UI test verifies delayed folder
loading, single-folder expansion and remembered restoration across termination/
relaunch. Device build/install pass. A bounded physical Pro check called the
background/resume handlers: connected before/after, connection identity changed,
preset unchanged. It does not simulate every iPadOS suspension condition. No
preset write test or TestFlight upload. The reported preset-switch latency has
not been independently timed on a live switch; required backup/readback remains.


## PedalBridge read latency — iPad build54, November26,2026

Bridge connections group independent state reads inside the existing FIFO
transaction. Snapshot phases remain before-ID/snapshot → native edit bytes,
reference and dirty flag → after-ID/snapshot. Every reply must match its own
request ID and typed response address. Preset/snapshot changes still reject the
read, native bytes remain unmodified, and edits are never batched or retried.
Identity confirmation also groups its two read-only checks. Direct tablet
connections keep their existing read path. No mode or preference was added.

A physical Pro read-only comparison on the same unedited preset measured about
900ms before transport tuning,707ms after the Pi TCP acknowledgment hint, then
663ms sequential versus554ms grouped in a paired check. Both guarded reads returned
the same raw edit bytes, preset ID, snapshot and dirty flag. These measure state
reads, not a complete preset/model/move write. Real action latency still needs
user confirmation; saved/live backups and post-edit verification remain intact.

105 Swift tests and3 additional loopback cases pass (reversed replies with stale
IDs, preset changes, missing replies). iOS build54 installs on the Pro. The timing
harness is DEBUG-only and stores durations without native preset contents. Android
has not yet received the grouped client-read optimization; the Pi transport hint
benefits either client. No TestFlight upload or live preset edits during testing.


## Physical Pi USB check and optimized iPad build55 — November26,2026

Build1.1.1(55) is installed as an optimized device build of the same source. For
performance qualification, use Release or pass `SWIFT_OPTIMIZATION_LEVEL=-O` to
xcodebuild Debug (which retains the explicit read-only DEBUG timing harness).
The ordinary generated Debug configuration remains suitable for debugging.
105 Swift tests pass in Release. No UI/protocol change or TestFlight upload.

The Pi reports a verified USB editor route and matching MIDI Matrix availability.
An initial helper MIDI resource leak/fallback was corrected in PedalBridge; see
its live-Pi validation. Current iPad state reads over USB still average roughly
0.6–0.7sec. The optimized build has not demonstrated an action-latency improvement;
full preset/model/reorder response remains pending owner feedback. No live preset,
parameter, mixer or save write was performed during this qualification.


## Mac capability validation — November 28, 2026

The generated Mac Catalyst target now declares sandbox, hardened runtime, outgoing
network, Bluetooth, USB and user-selected file capabilities separately from iPad.
`python3 Scripts/validate_mac_app.py /path/to/StadiumPad.app` validates the actual
signed bundle, required editor resources, hardened runtime and entitlements, and
rejects unnecessary microphone/location capabilities. Release64 artifact passes.
This checks packaging; it does not prove hardware editing. Live Mac connection
qualification remains blocked by pending macOS privacy authorization. No global
privacy reset or studio audio changes were made.


## Standalone iPad Wi-Fi qualification — November 28, 2026

The optimized DEBUG spare-only acceptance harness can also run on an explicitly
selected direct route, with the same explicit owner authorization gate. Actual
iPad Wi-Fi passed all11 checks: new empty spare, native power toggle and Bass
parameter readback, complete spare restoration, spare-only save, existing preset
references preserved, original location/scene/dirty state and full native settings
restored, original saved bytes untouched. Transport reported Wi-Fi and Matrix was
unavailable. Full/Hybrid had already passed the same checks separately. This is
representative editing qualification, not a claim that every feature/model or
direct USB has been tested. Normal Release64 and original preferences are restored
after diagnostics; raw reports/backups are private and excluded from Git.

StadiumPad64 was uploaded and processed in App Store Connect, assigned to the
existing internal group only. External submission is unavailable while62 awaits
Beta App Review. No public beta invitation was sent.
