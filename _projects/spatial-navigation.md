---
title: Embodied AI for Spatial Understanding and Navigation
nowrap:
- Embodied AI
order: 1
description: I study how robots can use multimodal AI to understand and navigate unfamiliar environments.
  A central challenge is enabling real-time spatial reasoning with limited onboard computing power.
cover: locinav
papers:
- id: locinav
  topic: Visual memory across navigation tasks
  local_video: projects/locinav.mp4
  figures:
  - src: projects/locinav-fig2.webp
    width: 1698
    height: 780
    caption: LociNav architecture
    alt: Visual observations are stored by position and viewing direction, then retrieved for a new navigation
      goal.
- id: motion-mllm
  topic: 3D scene understanding with video and IMUs
  local_video: projects/motion-mllm.mp4
  figures:
  - src: projects/motion-mllm-fig2.webp
    width: 1608
    height: 840
    caption: Motion-MLLM architecture
    alt: Motion and video features guide keyframe selection and are fused before the language model processes
      a question.
- id: heven
  topic: Scene memory for small object search
  figures:
  - src: projects/heven-fig3.webp
    width: 1785
    height: 610
    caption: HEVEN architecture
    alt: A spatial semantic tree stores scene information for hierarchical search and navigation.
  - src: projects/heven-fig5.webp
    width: 1197
    height: 588
    caption: Indoor environments and robot platform
    alt: Four indoor settings and the Unitree Go2 robot with a depth camera and onboard computer.
---
