# Preset Level Meter (macOS 14+)

A separate native Mac utility that measures a selected microphone input and logs
preset loudness comparisons. It never connects to Stadium's editor protocol,
writes a preset, opens an audio output, or changes the system default audio device.
Make preset changes using the official Stadium editor.

## Build and run

Run `Tools/PresetLevelMeter/build.sh` from the repository. It builds and ad-hoc
signs `/Volumes/Alian/PresetLevelMeter-Build/Preset Level Meter.app` and runs the
synthetic DSP tests. Open that app normally. macOS will request microphone access
when you start your first take. `--devices` lists input device names/channel counts
without listening. `--self-test` runs only synthetic calculations.

Builds, compiler cache, temporary files and runtime logs default to Alian. The
build refuses another volume. `PRESET_METER_BUILD` can select another directory
on Alian; `PRESET_METER_DATA` can select another log directory on Alian. No internal
fallback. Installed app preferences/macOS privacy state remain OS-managed. Runtime
logs and binaries must not be committed.

## Measure

1. Mount the instrument microphone securely, with fixed position and orientation
   relative to the FR-12. A close mic is useful for relative comparisons, not a
   measurement of room SPL at the player's position.
2. Route the XR18 analog input to the intended USB send. USB channel number is
   not necessarily the analog input number: verify the actual mixer routing.
   Keep the mic out of Main LR, all monitor buses and FX returns to speakers.
   The utility does not configure mixer routing or gains.
3. Select XR18 and the verified USB channel. Maintain fixed microphone gain,
   speaker volume, guitar volume, mic position and playing technique. Set gain
   with the loudest preset so peaks have headroom. Do not use AGC, EQ, compression
   or gating on the measurement path. Use a fresh setup label after any change.
4. Name the guitar and preset, Start Take, play the same 10–20 second riff, Save
   Take. Choose Use as Reference on a preferred valid take (e.g. the owner's
   chosen reference preset). Measure others against it.
5. Suggested change = reference integrated LUFS minus measured integrated LUFS.
   Positive means raise the preset. Negative means lower it. A 1 LU difference
   corresponds to a 1 dB gain adjustment for an otherwise unchanged signal.
   Recommendations require matching guitar, device, channel and setup labels,
   at least 3 seconds, audible loudness and no detected sample clipping/nonfinite
   samples. Labels cannot detect a moved mic or changed analog gain: repeat all
   references if the chain changes. Clipping ahead of the ADC can occur even if
   the digital peak is below full scale; check mixer meters and listen as well.
6. While playing, an operator can read `live.json`, adjust only through Stadium
   Edit, then press **Reset Take**. This resets all averaging without stopping the
   input, so the next measurement excludes the old gain. Allow another 10–20
   seconds before saving. Integrated loudness includes everything since Start or
   Reset; it does not instantly follow an adjustment. Short-term responds over 3 s.
   Takes auto-save at 60 seconds; Cancel does not append a history entry.

## Output

`/Volumes/Alian/PresetLevelMeter-Data/live.json` updates every 250 ms while
listening. It includes UTC update time, listening state, user-supplied preset,
guitar and setup, device name, selected USB channel, measurements, reference name
and suggested adjustment. **Check both `listening` and timestamp freshness before
using it**; an interrupted process can leave a stale file. App termination marks
it stopped when normal shutdown is available.

`measurements.jsonl` is an append-only chronological log of saved takes with UUID,
timestamp, names/setup, device/channel, measurements and reference/delta. Historical
deltas preserve their original reference; the UI recalculates against the currently
selected reference. The UI reloads saved takes on next launch. Re-select the desired
reference after launch. No raw microphone audio is stored or transmitted.

The utility logs mono K-weighted momentary (400 ms), short-term (3 s) and gated
integrated LUFS; unweighted full-take RMS dBFS; sample peak dBFS; clipping and
nonfinite sample counts. The input queue requests 48 kHz float PCM, with device
conversion handled by Core Audio, and uses the published 48 kHz BS.1770 filter
coefficients. It does not change the hardware sample rate. Failure to open the
requested stream is reported rather than switching to another input.

Digital dBFS/LUFS are **not absolute acoustic dB SPL**. This version has no SPL
calibration; continue using the external meter for the owner's 90–93 dB room target.
An instrument mic's frequency response/placement can bias comparisons of different
tones. LUFS helps estimate perceived loudness; final guitar balance needs listening.
Sample peak is not oversampled true peak. No broadcast certification is claimed.

Algorithm reference: [ITU-R BS.1770-4, Annex 1](https://www.itu.int/dms_pubrec/itu-r/rec/bs/R-REC-BS.1770-4-201510-S!!PDF-E.pdf).

## Validation (2026-12-13)

Optimized native app builds; 13 synthetic checks pass: known 1 kHz RMS/LUFS,
6.0206 dB amplitude doubling, silence gating, rolling windows, silence/short-segment
unavailability, clipping/nonfinite flags, correction direction, setup mismatch,
clipped-take exclusion and fresh reset. Native layout inspected; the actual Mac
reports XR18 with 18 input channels. Actual XR18 analog input 3 → USB 3 capture and JSONL saving also passed during
a live guitar session; the capture shutdown path ignores the expected requeue
failure during an intentional stop. Main LR assignment was disabled and six bus/
four FX sends verified down for the measurement input in the mixer UI. The system
default input and other USB sends were preserved. This does not establish SPL
calibration, certified acoustic accuracy or all-preset matching. The app starts idle.
