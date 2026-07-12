# Pulling the video/audio stream (RTSP, port 554)

The device runs `havasrv`, a custom RTSP server, on TCP port 554. It starts
streaming as soon as the box finishes booting — **no client needs to be
connected first**, and there does not need to be an active video source on
any input. With nothing plugged in, it will happily stream a blank/idle
320x240 MPEG-4 frame forever.

This matters if you're using the HAVA to capture something time-sensitive
(e.g. a retro PC's full boot sequence, POST screen included): start your
recording client *before* powering on the source, and you won't miss anything
— the encoder is never "cold."

## Important: use UDP transport, not TCP

```sh
# This will fail:
ffprobe -rtsp_transport tcp -i rtsp://<device-ip>:554/
# -> "Nonmatching transport in server reply"
# -> "Invalid data found when processing input"

# This works:
ffprobe -rtsp_transport udp -timeout 5000000 -v verbose -i rtsp://<device-ip>:554/
```

`havasrv` (built 2007) doesn't correctly negotiate TCP-interleaved RTP with
modern ffmpeg/ffprobe. UDP transport negotiates cleanly.

**Always pass an explicit internal timeout** (`-timeout <microseconds>` on
recent ffmpeg/ffprobe). If the UDP handshake stalls for any reason, ffprobe/ffmpeg
can hang indefinitely in a way that ignores an external shell `timeout` wrapper
(the process doesn't respond to SIGTERM while blocked in that read). The
`-timeout` flag bounds it from the inside.

## Recording

```sh
ffmpeg -rtsp_transport udp -i rtsp://<device-ip>:554/ -c copy capture.mp4
```

## What you get

Two tracks, described in the returned SDP (full text in
`firmware-dumps/rtsp-sdp-response.txt`):

| Track | Codec | Details |
|---|---|---|
| video | MPEG-4 (Advanced Simple Profile / MP4V-ES) | 320x240, 4:3, 29.97 fps |
| audio | AAC (MPEG4-GENERIC, HBR mode) | 90000 Hz, stereo |

320x240 appears to be the default/idle profile. The "HD" branding refers to
the device's ability to *accept* HD component (YPbPr) input on the capture
side, not necessarily to stream out at HD resolutions over RTSP by default —
this repo hasn't yet confirmed whether a higher-res encode profile exists and
how to enable it (see `docs/open-questions.md`).
