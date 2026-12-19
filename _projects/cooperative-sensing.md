---
title: Cooperative Sensing for Infrastructure-Assisted Autonomous Driving
nowrap:
- Infrastructure-Assisted
- Autonomous Driving
order: 2
description: Each vehicle sees only part of the road. I explored how vehicles and roadside infrastructure
  can share observations to build a more complete picture of the surrounding traffic.
cover: vips
papers:
- id: vips
  topic: Real-time vehicle–infrastructure LiDAR fusion
  figures:
  - src: projects/vips-fig3.webp
    width: 1785
    height: 440
    caption: VIPS architecture
    alt: Roadside and vehicle detections are aligned in time and matched to construct a shared view.
- id: vi-map
  topic: Collaborative high-definition mapping
  figures:
  - src: projects/vi-map-fig5.webp
    width: 1775
    height: 440
    caption: VI-Map architecture
    alt: Roadside measurements produce road geometry and topology that are fused with the vehicle’s map.
- id: vilam
  topic: Infrastructure-assisted visual SLAM
  figures:
  - src: projects/vilam-fig2.webp
    width: 1705
    height: 610
    caption: VILAM architecture
    alt: Measurements from roadside sensors are aligned with a vehicle’s local visual map to correct its
      trajectory and map.
- id: unisense
  topic: Related work on vehicle-to-vehicle sensing
  talk: https://www.youtube.com/watch?v=Wp5wvLVUpMo
  talk_title: MobiSys 2025 talk
  figures:
  - src: projects/unisense-fig4.webp
    width: 1640
    height: 490
    caption: UniSense architecture
    alt: Estimates of uncertainty guide sensor data requests, synchronization and feature fusion.
  - src: projects/unisense-fig8.webp
    width: 1695
    height: 355
    caption: Vehicle and roadside deployment
    alt: An autonomous shuttle, roadside sensors, a campus deployment map and the communications setup.
---
