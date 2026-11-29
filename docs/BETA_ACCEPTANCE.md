# StadiumPad Public Beta Acceptance Checklist

Use this as the release-candidate acceptance record for QCPad, StadiumPad and PedalBridge. macOS coverage includes both client apps and the Mac helper. Test on the actual iPad Pro, regular iPad, 8-inch Android tablet, 12-inch Android tablet, Mac and physical Pi 5 that the beta will support.

Automatic is the default: direct USB first; without USB, StadiumPad offers Wi-Fi or PedalBridge and QCPad tries its saved PedalBridge. A deliberate manual choice in Connection Setup overrides Automatic and must survive relaunch. QCPad has no direct QC Wi-Fi or Stadium-style Hybrid mode.

Every case below starts Not run for this candidate. Existing test reports may be linked as supporting evidence but do not turn a different build/device/route into a current pass. This is a plan, not a declaration that the beta is ready.

## How to run and record results

Statuses: Not run, Pass, Fail, Blocked, or N/A. N/A requires a reason tied to the published feature/compatibility table. Blocked is not Pass. Each completed run must record test ID, route ID, actual build versions, pedal firmware, OS/device, tester/date, observed result, issue/evidence link and restoration result. Keep raw pedal backups and private identifiers outside public repositories.

P0: must pass for every advertised applicable feature/route before public beta. P1: fix or explicitly review and accept with a documented limitation. Every claimed transport is mandatory. An unapproved DriverKit distribution entitlement, an unusable core route, data loss, stuck recording/mute/solo, or failure to preserve the original tone blocks that claim/release.

Start with read-only connection and UI checks. Then use owner-authorized newly verified empty spares, a private saved/live backup and a verified restore path. Do not run global, mixer, looper or file-write tests against existing owner content. Hardware changes during a run invalidate stale client context; never retry an uncertain write automatically.

For every route configuration, run CON, the relevant editing/mixer checks, applicable PL checks, and REL restoration/reliability checks. Run the complete feature packs on direct USB and Full PedalBridge for every advertised client platform and both helper hosts. Test Hybrid editing plus its Matrix path and fallback explicitly. Unsupported features are tested for honest disabling, not invented functionality. Record multiple executions per case rather than overwriting a pass from another route.

Official-editor takeover applies when the pedal shares a Mac with the helper or Mac client. For direct tablet USB, physically moving the cable is a disconnect/reconnect test, not simultaneous ownership. A Pi cannot infer that an editor is open on an unrelated Mac and must not claim it did. Keep listening volume low for mixer/global/looper checks.

Suggested order: distribution/install and read-only routes; core controls on spares; structural edits and undo/redo; files/librarian; scenes/performance; Matrix/globals/loopers with full restore; official-editor takeover; failure/reconnect; long-run latency/soak; final signed-package repeat and sign-off.

## Release gates still requiring verification

Current release gates to carry forward: Apple DriverKit distribution request has been submitted for QCPad but approval and a distributed direct-USB installation still require verification. 2-Track Looper stays disabled. Current USB-first/manual-override changes require final installed-build route checks. Mac signed-package privacy/connection acceptance, actual Pi clean-image first boot/setup/radios and all untested platform/route combinations stay open until their run records pass. A successful development install, emulator run or CLI connection does not close these distribution/hardware gates.

## Connection configurations

| Run | Client | Connection | Helper | Pedal upstream | Matrix | Result |
| --- | --- | --- | --- | --- | --- | --- |
| S01 | iPad Pro | Direct USB | None | Stadium USB | Yes | Not run |
| S02 | iPad Pro | Direct Wi-Fi | None | Stadium Wi-Fi | No | Not run |
| S03 | iPad Pro | Full PedalBridge Bluetooth | Mac | Stadium USB | Yes | 68: 11 spare checks + actual notice/OK reconnect pass; full gate open |
| S04 | iPad Pro | Full PedalBridge Bluetooth | Pi 5 | Stadium USB | Yes | Not run |
| S05 | iPad Pro | Hybrid | Mac | Direct Stadium Wi-Fi + helper USB | Yes | 68: 11 spare checks pass; full gate open |
| S06 | iPad Pro | Hybrid | Pi 5 | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S07 | iPad Pro | Full PedalBridge Bluetooth | Mac | Stadium Wi-Fi | No | Not run |
| S08 | iPad Pro | Full PedalBridge Bluetooth | Pi 5 | Stadium Wi-Fi | No | Not run |
| S09 | Regular iPad | Direct USB | None | Stadium USB | Yes | Not run |
| S10 | Regular iPad | Direct Wi-Fi | None | Stadium Wi-Fi | No | Not run |
| S11 | Regular iPad | Full PedalBridge Bluetooth | Mac | Stadium USB | Yes | Not run |
| S12 | Regular iPad | Full PedalBridge Bluetooth | Pi 5 | Stadium USB | Yes | Not run |
| S13 | Regular iPad | Hybrid | Mac | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S14 | Regular iPad | Hybrid | Pi 5 | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S15 | Regular iPad | Full PedalBridge Bluetooth | Mac | Stadium Wi-Fi | No | Not run |
| S16 | Regular iPad | Full PedalBridge Bluetooth | Pi 5 | Stadium Wi-Fi | No | Not run |
| S17 | 8-inch Android | Direct USB | None | Stadium USB | Yes | Not run |
| S18 | 8-inch Android | Direct Wi-Fi | None | Stadium Wi-Fi | No | Not run |
| S19 | 8-inch Android | Full PedalBridge Bluetooth | Mac | Stadium USB | Yes | Not run |
| S20 | 8-inch Android | Full PedalBridge Bluetooth | Pi 5 | Stadium USB | Yes | Not run |
| S21 | 8-inch Android | Hybrid | Mac | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S22 | 8-inch Android | Hybrid | Pi 5 | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S23 | 8-inch Android | Full PedalBridge Bluetooth | Mac | Stadium Wi-Fi | No | Not run |
| S24 | 8-inch Android | Full PedalBridge Bluetooth | Pi 5 | Stadium Wi-Fi | No | Not run |
| S25 | 12-inch Android | Direct USB | None | Stadium USB | Yes | Not run |
| S26 | 12-inch Android | Direct Wi-Fi | None | Stadium Wi-Fi | No | Not run |
| S27 | 12-inch Android | Full PedalBridge Bluetooth | Mac | Stadium USB | Yes | Not run |
| S28 | 12-inch Android | Full PedalBridge Bluetooth | Pi 5 | Stadium USB | Yes | Not run |
| S29 | 12-inch Android | Hybrid | Mac | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S30 | 12-inch Android | Hybrid | Pi 5 | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S31 | 12-inch Android | Full PedalBridge Bluetooth | Mac | Stadium Wi-Fi | No | Not run |
| S32 | 12-inch Android | Full PedalBridge Bluetooth | Pi 5 | Stadium Wi-Fi | No | Not run |
| S33 | Apple Silicon Mac | Direct USB | None | Stadium USB | Yes | 68: real knob/bar spare + notice/OK reconnect pass; full gate open |
| S34 | Apple Silicon Mac | Direct Wi-Fi | None | Stadium Wi-Fi | No | 68: scoped discovery/live read pass; initial permission case open |
| S35 | Apple Silicon Mac | Full PedalBridge Bluetooth | Mac | Stadium USB | Yes | Not run |
| S36 | Apple Silicon Mac | Full PedalBridge Bluetooth | Pi 5 | Stadium USB | Yes | Not run |
| S37 | Apple Silicon Mac | Hybrid | Mac | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S38 | Apple Silicon Mac | Hybrid | Pi 5 | Direct Stadium Wi-Fi + helper USB | Yes | Not run |
| S39 | Apple Silicon Mac | Full PedalBridge Bluetooth | Mac | Stadium Wi-Fi | No | Not run |
| S40 | Apple Silicon Mac | Full PedalBridge Bluetooth | Pi 5 | Stadium Wi-Fi | No | Not run |

For QCPad, non-M-series direct USB is a negative compatibility check. A Mac client connecting by Bluetooth to a Mac helper means two separate Macs. Repeat supported Mac tests for any additional architecture/OS advertised. Legacy LAN-helper paths are additional configurations only if retained and advertised.

## Connection selection and recovery

Both apps on iOS, Android and macOS. Repeat on every supported route.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| CON-01 | P0 | First launch with the intended pedal already plugged directly into the client by USB. | Automatic selects direct USB; the correct live preset appears; no wireless chooser or preset write occurs. | Not run |
| CON-02 | P0 | Launch without a direct USB cable. | StadiumPad asks Wi-Fi or PedalBridge. QCPad tries its saved PedalBridge; if none is saved, it offers nearby helpers. | Not run |
| CON-03 | P0 | Restart the app with an old remembered wireless route and a direct USB cable attached. | Automatic respects the attached pedal. Old wireless settings remain available but do not override Automatic. | Not run |
| CON-04 | P0 | Force a manual route in Connection Setup while USB is attached. | The selected route stays selected through polling, foregrounding and relaunch; automatic detection does not fight the override. | Not run |
| CON-05 | P0 | Return from a manual override to Automatic. | USB takes precedence again if attached. Without USB, the documented wireless choice or saved-helper behavior resumes. | Not run |
| CON-06 | P0 | Attach USB while using wireless in Automatic; repeat during a parameter edit. | Switch after the in-flight edit settles; no half-applied edit, duplicate command, replay or change to a different pedal. | Not run |
| CON-07 | P0 | Unplug USB while idle, while dragging a control and while a write is awaiting confirmation. | Controls stop accepting stale edits. Clear recovery appears. No uncertain write is resent over the fallback route. | Not run |
| CON-08 | P0 | Use a charge-only cable, loose adapter, unpowered pedal or unsupported USB hub. | No false Connected badge; message names practical cable/power/driver checks and offers usable settings. | Not run |
| CON-09 | P0 | Connect an unrelated audio/MIDI device; connect two matching pedals. | Unrelated USB does not win. Multiple matching pedals require an explicit choice or a clear ambiguity message; no guessing. | Not run |
| CON-10 | P0 | Choose between two or three PedalBridge installations. | Names distinguish them; only the selected helper controls the pedal. Each app remembers its own helper. | Not run |
| CON-11 | P0 | Close and reopen after a successful helper connection; restart tablet Bluetooth and the helper. | Saved helper reconnects without routine settings dialogs or repeated system pairing prompts. | Not run |
| CON-12 | P0 | Let the helper restart or disappear during an edit, then return. | Fresh session and current pedal state replace stale state. Pending edits are cancelled, never replayed. | Not run |
| CON-13 | P0 | Connect the wrong pedal or replace the pedal behind the selected helper. | Identity mismatch ends the old session; edits remain disabled until a fresh verified connection. | Not run |
| CON-14 | P0 | Open the official desktop editor while the app owns the same physical pedal. | Official editor can take ownership; app releases gracefully and explains the conflict in plain English. | Not run |
| CON-15 | P0 | Close the official editor and tap OK to reconnect. | One fresh connection succeeds; no retry storm, stale edit replay or repeated misleading dialog. | Not run |
| CON-16 | P1 | Turn Bluetooth off or deny Bluetooth access; deny local-network access. | Message identifies the permission or radio needed for the selected route; direct USB remains usable where supported. | Not run |
| CON-17 | P1 | Background, lock, unlock and resume the client; sleep and wake the Mac. | Connection recovers or offers a clear reconnect; session/preset/scene indicators are accurate; no duplicate workers. | Not run |
| CON-18 | P1 | Change Wi-Fi networks or leave the home network while using a Bluetooth helper. | Bluetooth control continues when the pedal is USB-connected to the helper; home internet loss alone is not reported as pedal USB loss. | Not run |
| CON-19 | P1 | Run QCPad and StadiumPad together, using one helper and then separate helpers. | Independent target selection and leases; one app does not steal the other pedal or mix its state. | Not run |
| CON-20 | P1 | Connect two clients to the same pedal through one helper. | Ownership policy is clear. The second client receives an understandable busy response; no competing writes or accidental lease theft. | Not run |
| CON-21 | P1 | Read every connection badge before, during and after route changes. | USB, Wi-Fi, Full PedalBridge, Hybrid or No connection matches the route actually in use; no stale success badge. | Not run |
| CON-22 | P1 | Dismiss a connection error and open Settings instead of reconnecting. | User can change route or cancel; no modal loop or forced login/pairing-link workflow. | Not run |

## StadiumPad editing and performance

StadiumPad iOS, Android and macOS. Repeat mutating checks on applicable direct and helper routes.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| ST-01 | P0 | Open user/factory presets and switch through snapshots. | Correct name/location/blocks/current snapshot follow both directions without implicitly saving old edits. | Not run |
| ST-02 | P1 | Load the library after restart or refresh. | Last-used user folder expands and other folders collapse; selected preset is easy to locate. | Not run |
| ST-03 | P1 | Search/filter folders, presets and model groups; scroll long lists. | Complete results without missing pages, stale selection or accidental recall while scrolling. | Not run |
| ST-04 | P0 | Load a preset with unsaved changes in the source. | Requested discard behavior occurs without an unwanted save prompt; private safety backup and native context safeguards remain intact. | Not run |
| ST-05 | P0 | Tap a block, toggle selection, and follow an externally selected block/model. | App controls match current native selection; late replies do not reopen a stale block. | Not run |
| ST-06 | P0 | Add/replace/remove supported models on a spare, including dual-model slots. | Exact block/slot is changed; unrelated settings, scenes and assignments preserved. | Not run |
| ST-07 | P0 | Drag/reorder blocks including occupied destinations and unsupported rows. | Immediate local movement, correct native result; invalid moves explain why and preserve every model. | Not run |
| ST-08 | P0 | Adjust knobs and sliders through extremes, discrete states, units and rapid drags. | Correct readback and model identity; newest intended value wins; no old-context write. | Not run |
| ST-09 | P1 | Toggle Knobs/Sliders and inspect the control panel. | Choice persists; StadiumPad toggle is bottom-center; sliders have the agreed compact rectangular style. | Not run |
| ST-10 | P0 | Use the model power button in both states, then change bypass on the pedal. | Power icon indicates state without a redundant label; bypassed grid blocks and controls dim consistently on all platforms. | Not run |
| ST-11 | P0 | Save a spare and use Save Copy into an empty user destination. | Correct native bytes persist after recall; source stays unchanged for a copy; occupied destination never overwritten accidentally. | Not run |
| ST-12 | P0 | Edit/activate/create supported snapshots and latched footswitch assignments. | App and Stadium agree; exact snapshot context guarded; unqualified momentary behavior is not presented as working. | Not run |
| ST-13 | P0 | Open Tuner from another view, turn it off and choose another main view. | Tuner activates automatically; off returns Home; navigation clears pedal tuner as intended. | Not run |
| ST-14 | P1 | Use preset/snapshot/footswitch performance views and top navigation. | Current state is readable, active state obvious, buttons consistently placed, no duplicated/conflicting output selectors. | Not run |
| ST-15 | P0 | Edit Global EQ bands, frequency, gain and Q during quick consecutive drags. | Pedal follows; no false confirmation/global-changed warning; final readback is correct and originals can be restored. | Not run |
| ST-16 | P0 | Switch EQ output and bypass; test limits, refresh and reconnect. | Correct output/bypass state and no stale cross-output edits; exact original globals restored. | Not run |
| ST-17 | P0 | Create/edit/remove supported Command Center commands on a spare. | Correct command type, controller assignment, snapshot data and target; unrelated commands preserved. | Not run |
| ST-18 | P0 | Copy/paste/clear supported Command Center data and save/reload a spare. | Native data matches intended scope; cancel/undo where supported is accurate; no unrelated assignment loss. | Not run |
| ST-19 | P1 | Browse Songs/Showcase and unsupported controls. | Supported read-only data is accurate; unsupported editing/count-in/IR or audio features are clearly disabled/explained, not fake controls. | Not run |
| ST-20 | P0 | Select presets and models rapidly through Full PedalBridge and Hybrid. | Immediate local feedback, correct final native state; no 2-3 second frozen interface or accumulating old commands. | Not run |
| ST-21 | P0 | Change the physical pedal while a delayed app reply is in flight. | Fresh native state wins; app does not undo the external change or save it unexpectedly. | Not run |

## StadiumPad Matrix Mixer

StadiumPad on all clients. Direct USB or matching PedalBridge USB required for Matrix writes.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| MX-01 | P0 | Use only direct Stadium Wi-Fi, or a bridge whose Stadium upstream is Wi-Fi. | Matrix button is dimmed; tapping explains that Stadium must connect by USB to the tablet/computer or PedalBridge. | Not run |
| MX-02 | P0 | Connect Stadium USB directly and through each helper host. | Matrix availability reflects the matching physical USB device; an unrelated MIDI device does not unlock it. | Not run |
| MX-03 | P0 | Open Matrix; switch 1/4-inch, XLR and Phones; tap an output again and close the popup. | Tablet and pedal panel/output stay in sync; close/toggle does not leave one side stuck or stop future output selection. | Not run |
| MX-04 | P1 | Open/close/change Matrix using only the pedal. | Document and verify the actual supported follow behavior; unsupported pedal-only screen-open mirroring is not claimed. | Not run |
| MX-05 | P0 | Adjust Home/Paths volume and every available individual path strip for all outputs. | Correct native strip/output follows promptly; volume on one output or path never changes another unexpectedly. | Not run |
| MX-06 | P0 | Pan each supported strip to extremes and tap Center. | Native pan follows smoothly and Center restores the correct midpoint; no stale readback jumps. | Not run |
| MX-07 | P0 | Toggle Mute on/off for every strip, including repeated/rapid taps. | Native mute state matches exactly; buttons remain usable without Refresh; no false confirmation error. | Not run |
| MX-08 | P0 | Toggle Solo on/off; hold/release where required; clear all solos. | No stuck Solo, flashing mute/headphone state or stale lit S; app and pedal agree after each operation. | Not run |
| MX-09 | P1 | Expand Home/Song groups and swipe across all strips. | Extra controls expand without blocking horizontal access; Song stems read Drums, Bass, Guitar, Vocals, Other. | Not run |
| MX-10 | P0 | Unplug USB or swap the connected Stadium while the Matrix popup is open. | Matrix edits disable immediately; no writes through Wi-Fi or to the replacement pedal; fresh identity/readback required. | Not run |
| MX-11 | P0 | Use Hybrid then lose direct Wi-Fi while Matrix is open; force Full and return to Hybrid. | Matrix remains bound to the correct helper USB route; fresh fallback state, no duplicated or replayed changes. | Not run |
| MX-12 | P0 | Restore all tested mixer levels/pans/mutes/solos and verify on the pedal. | Every recorded starting value is restored, including hidden individual paths; no solo or mute is left active. | Not run |

## Client platform checks

Both apps, each advertised operating system and supported device size.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| PL-01 | P0 | Install/update from the same package a beta tester will receive, without developer tools. | Launch and all advertised transports work; update preserves preferences and data; distribution build contains required modules. | Not run |
| PL-02 | P0 | Install QCPad direct USB on an M-series iPad through the intended distribution channel. | Apple USB distribution entitlement/profile includes the required driver; enabled driver actually attaches and reads the pedal. | Not run |
| PL-03 | P0 | Use QCPad on a regular non-M-series iPad. | Direct USB restriction is clearly explained; PedalBridge remains functional; no request to enable a nonexistent usable driver. | Not run |
| PL-04 | P1 | First launch/denial/recovery for iPad Bluetooth and Local Network permissions; driver disabled/re-enabled. | Only needed permission is requested; messages point to the right app/system setting and recover without reinstalling. | Not run |
| PL-05 | P1 | Run on iPad Pro and regular iPad in every advertised orientation/window size. | All controls/popups fit safe areas; touch targets readable; supported landscape policy holds; no clipped parameter panel. | Not run |
| PL-06 | P0 | Android direct USB grant/deny/replug, app background/return and default USB-app selection. | Permission result is handled without a blank/stuck screen, repeated prompt loop or wrong interface claim. | Not run |
| PL-07 | P1 | Android Bluetooth/Nearby Devices and applicable discovery permissions: allow, deny, revoke, re-enable. | Clear recovery; no unnecessary location requirement on OS versions that do not require it; settings return safely. | Not run |
| PL-08 | P1 | Use both the 8-inch Android tablet and the 12-inch TCL. | Identical feature access; readable grid and controls; menus, file pickers and preferences fit and scroll only where needed. | Not run |
| PL-09 | P1 | Android long press, drag, back button, outside-popup tap and rotation/landscape handling. | No text-selection interference, accidental exit, stuck gestures or hidden navigation controls. | Not run |
| PL-10 | P0 | Mac fresh install/update on each advertised CPU/OS version. | Correct architecture and minimum OS; no claim of Intel support from an Apple Silicon-only build. | Not run |
| PL-11 | P1 | Mac resize/fullscreen, mouse/trackpad dragging, keyboard focus and file dialogs. | Grid and parameter layouts remain usable; sliders/knobs work with pointer input; no clipped menus or inaccessible save controls. | Not run |
| PL-12 | P0 | Mac deny/allow Bluetooth and Local Network privacy permissions. | Actual signed app is permitted and connects; CLI connectivity alone is not accepted as evidence. | Not run |
| PL-13 | P1 | Keep clients foreground for an hour; background/lock them and return. | Foreground stays awake as requested; background behavior is appropriate; no battery, timer or connection leak. | Not run |
| PL-14 | P0 | Record baseline audio settings, then use every advertised connection and controls. | Studio default input/output, sample rate, microphone gain and other music apps remain unchanged; no audio interface disruption. | Not run |
| PL-15 | P1 | Use large text/display scaling, VoiceOver/TalkBack where available, low contrast conditions and touch-only input. | Critical labels, active states, dialogs and primary controls remain understandable; no reliance on color alone. | Not run |

## Latency reliability and final release

All products and every advertised platform/route; use final signed distribution artifacts.

| ID | Priority | Do this | Pass means | Result |
| --- | --- | --- | --- | --- |
| REL-01 | P0 | Record exact app build, helper build, firmware, device model, OS, route and tester for each run. | A pass applies to that combination only; historical checks and different binaries do not silently count as current passes. | Not run |
| REL-02 | P0 | Capture a private baseline of saved preset bytes, unsaved tone, location/scene and affected globals. | Authorized new spares and full restoration plan verified before any hardware write; original saved files never used as test destinations. | Not run |
| REL-03 | P0 | Complete every applicable test in the selected route/device run; restore and compare afterward. | Original saved and unsaved state, scene/location, assignments and globals match the baseline exactly; no residual mute/solo/tuner/loop recording. | Not run |
| REL-04 | P1 | Measure at least 30 preset changes, model changes, drags and parameter edits per route. | Report UI response and pedal-confirmed timing separately, median and 95th percentile, failures and device/build context. | Not run |
| REL-05 | P1 | Apply proposed latency targets to optimized release builds. | Local feedback target <=100 ms; native confirmation target <=500 ms median and <=1 second p95 for simple edits on a healthy link. Review exceptions by operation; these are acceptance targets, not measured results. | Not run |
| REL-06 | P0 | Run 100 mixed actions and 20 disconnect/reconnect cycles per client and core route. | No wrong target, data loss, permanent freeze, stale successful status or unexplained connection loss; final native state matches intended actions. | Not run |
| REL-07 | P1 | Soak 60 minutes on each core route and one 2-hour mixed dual-pedal session. | No crash, progressive latency, unbounded memory/log growth or battery/foreground sleep defect; record disconnect count. | Not run |
| REL-08 | P0 | Install QCPad/StadiumPad through TestFlight on a tester device and signed Mac/Android packages on clean devices. | Capabilities in the delivered binaries match documentation and tested source; direct QCPad USB remains gated on Apple approval and real attachment. | Not run |
| REL-09 | P0 | Audit public source, packages, Pi image and release notes. | No owner accounts, tokens, SSH/private signing keys, passwords, presets, Captures, IR audio or local identifiers; original license/credits retained. | Not run |
| REL-10 | P0 | Review all errors using ordinary language and simulate every major failure. | Explains what failed, what to check and how to reconnect/change settings; raw socket/IP traces stay in optional diagnostics. | Not run |
| REL-11 | P0 | Publish a supported-feature/route table and known limitations with the candidate. | 2-Track remains disabled; QC has no direct Wi-Fi/Hybrid; IR export source-retention limitation and experimental preset compatibility are explicit. | Not run |
| REL-12 | P0 | Approve the release candidate only after reviewing failures, blockers and exclusions. | All applicable P0 cases pass; P1 failures fixed or individually accepted/documented; no remaining corruption/crash/core-route blocker. | Not run |
| REL-13 | P1 | Verify download page, user guide, screenshots, checksums, issue-report template and rollback link. | Actual released screenshots and supported platforms; no broken links or premature public-beta invitations; website design remains a separate approved task. | Not run |

## Run record

- Candidate and Git commit:
- App/helper versions and package checksum:
- Client model/OS and pedal firmware:
- Route run ID and tester/date:
- Test IDs and Pass/Fail/Blocked/N/A results:
- Observed result and issue/evidence reference:
- Original saved and unsaved tone restored:
- Globals/mixer/looper/files restored:
- Remaining blockers and owner release decision:
