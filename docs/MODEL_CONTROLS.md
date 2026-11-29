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

# Model controls

Choose Knobs or Sliders in the selected model panel. The choice is remembered.
In knob view, drag up/right to increase and down/left to decrease. The knob and
value follow your finger immediately. In slider view, 18pt filled bar tracks use
a 44pt-or-larger touch area without a circular handle. Named choices and switches keep their
normal controls. Hype stays pinned in the model header.

This changes presentation only: native metadata ranges, exact selected block and
preset context, pending intent handling, readback and no-replay checks remain.
Canceled gestures discard the local draft. A knob touch without a changed value
does not send a parameter edit.

## Physical iPad qualification — November 28, 2026

After the owner enabled XCTest with the on-device passcode prompt, the actual
UIKit gesture test passed on the connected iPad: rotary drag increased the local
parameter, bar drag decreased it within its range, and switching back to Knobs
remained hittable. Screenshots were retained privately. This uses an isolated
local fixture; it does not prove pedal parameter writes or the normal full-screen
layout. No tone, preset, library or studio audio settings were changed.

An opt-in physical official-editor handoff test now exists. It requires an
explicit Mac helper name, an initially connected Stadium, and the host opening
then closing the official editor while XCTest taps OK. It records native
before/after preservation privately and never saves helper selection. The attempted
run did not reach its initial connection prerequisite: the Mac helper reported
Stadium unavailable and discovery returned no devices. It failed before takeover;
no physical handoff/reconnect pass is claimed. Deterministic backend tests and the
previous Mac notice check remain separate evidence.

The normal signed Release build 62 was restored and launched afterward. Saved
connection and control-view preferences compare equal to their original values.
An earlier owner installer used the generator's generic bundle identity, creating
a second app instead of updating the normal installation. The owner build and both
private installer mirrors were corrected in place. The public TestFlight archive
used its explicit public identity and was unaffected. The extra generic app was
left intact because its complete data backup could not be verified.

Local iPad packaging now requires `--expected-bundle-id YOUR_BUNDLE_ID` alongside
`--app` and `--output-dir`. Identity mismatch fails before packaging. Always set
`STADIUMPAD_BUNDLE_ID` explicitly when generating an update to an existing app.
