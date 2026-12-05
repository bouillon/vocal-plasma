TODO
====

Languages and Voices
--------------------

- [x] Command-line options + language autodetection (0.1.3)
- [x] Russian (0.1.3, Piper irina)
- [ ] Config file for defaults (voice, speed)
- [ ] More languages / more Russian voices (denis, dmitri, ruslan)

GPU Acceleration
----------------

- [ ] Add GPU acceleration support for NVIDIA cards (CUDA)
- [ ] Add GPU acceleration support for AMD cards (ROCm)
- [ ] Add auto-detection to choose GPU vs CPU based on hardware
- [ ] Document GPU setup instructions in README

Speech-to-Text (dictation)
--------------------------

- [ ] Voice input: hotkey -> record mic -> whisper.cpp (offline) -> text into clipboard/active window

Tests
-----

- [ ] Small pytest suite: ``detect_lang``, model lookup (``find_model_files``, ``find_piper_model``), the ``kokoro-venv-setup`` import check; install smoke test of the deb in a clean Debian 13 container

Packaging
---------

- [ ] Rename legacy desktop id ``net.local.sh.desktop`` (needs kglobalshortcutsrc migration)
- [ ] Drop the unused ``scipy`` dependency (``pyproject.toml`` and the ``kokoro-venv-setup`` import check)
- [ ] ``./release`` reuses an existing ``dist/`` deb without rebuilding: a deb built before the last edit ships stale
- [ ] Python 3.14: ``requires-python`` is ``<3.14`` while Debian sid already ships 3.14 as ``python3``

Development
-----------

- [ ] ``uv lock --upgrade``: the lock is behind what the deb installs (kokoro-onnx 0.4.9 vs 0.6.1, onnxruntime 1.23 vs 1.32)
- [ ] ``pyrightconfig.json``: ``venv`` points to a missing ``env``
- [ ] ``pyproject.toml`` has no ``[build-system]``: ``uv sync`` installs no ``speak`` command into ``.venv``

Distribution Support
--------------------

Tested on Debian (SID); clean install on Debian 13 (trixie) verified in a container (0.1.4)

- [ ] Test and package for Ubuntu
- [ ] Test and package for Gentoo
- [ ] Test and package for Arch Linux
- [ ] Test and package for Fedora/RHEL
