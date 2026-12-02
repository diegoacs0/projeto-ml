# Google MediaPipe Hand Landmarker

`hand_landmarker.task` is the MediaPipe Hand Landmarker model asset used by the
project's static hand-pose demos. The implementation downloads it from Google's
official MediaPipe model endpoint when the file is absent:

<https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/latest/hand_landmarker.task>

The MediaPipe project and this model are distributed under the Apache License
2.0. See the [official license](https://github.com/google-ai-edge/mediapipe/blob/master/LICENSE)
and [Hand Landmarker documentation](https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker).

The checked-in asset has SHA-256
`FBC2A30080C3C557093B5DDFC334698132EB341044CCEE322CCF8BCF3607CDE1`.
The mobile hand demo also uses a byte-identical copy at
`demo/celular_mao/hand_landmarker.task`.
