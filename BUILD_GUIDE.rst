Debian Package Build Guide
==========================

Prerequisites::

    apt-get install -y debhelper build-essential

Build
-----

::

    ./build

Runs ``dpkg-buildpackage -us -uc -b -d``, artifacts land in ``dist/``::

    dist/vocal-plasma_<version>_all.deb

Install
-------

::

    dpkg -i dist/vocal-plasma_*.deb

Test: ``echo hello | speak``; select text and press ``Alt+Esc``.

Release
-------

Publish the current version to GitHub (tag + deb + sha256 + demo MP3)::

    GITHUB_TOKEN=... ./release

``./release`` regenerates the five demo files with ``generate-demo.py`` (into
``demos/``) and uploads them as ``vocal-plasma-demo-<voice>.mp3`` next to the
deb; the README "Listen" links point to them via ``releases/latest/download``.

Clean
-----

::

    ./clean-artifacts.sh
