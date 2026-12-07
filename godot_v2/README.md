# Clean V2 Godot Project

This directory is reserved for the new Godot implementation. It must be built from scratch and consume the canonical registries under data/v2/. It must not import legacy scripts, scenes, game code or gameplay data from godot/.

The executable rules module under rules/v2/ remains the mechanics authority. Godot must pass deterministic parity tests against it. The new project skeleton and CI are a separate deliverable; the encounter implementation is gated on the V2 rules freeze.

No Godot project or gameplay implementation is claimed by this placeholder.
