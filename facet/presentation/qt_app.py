"""Starts the Qt event loop around an already-wired set of services."""
from __future__ import annotations

import tempfile
from pathlib import Path

from PySide6.QtGui import QIcon
from PySide6.QtWidgets import QApplication

from .. import APP_ID
from ..application.services import Services
from quezka_ui import fonts, kinetic, leave_on_enter

from . import i18n, theme, uiscale
from .icons import APP_ICON


def create_application(argv: list[str]) -> QApplication:
    QApplication.setApplicationName("Facet")
    QApplication.setOrganizationName("Facet")
    QApplication.setDesktopFileName(APP_ID)
    app = QApplication.instance() or QApplication(argv)
    screen = app.primaryScreen()
    uiscale.configure(screen.size().height() if screen else None)
    app.setStyle("Fusion")
    family = fonts.load()
    font = app.font()
    if family:
        font.setFamily(family)
    uiscale.base_pt = font.pointSizeF()
    font.setPointSizeF(font.pointSizeF() * uiscale.current())  # the interface is built at its size
    app.setFont(font)
    leave_on_enter.install(app)  # Enter in a one-line box lets go of it
    kinetic.install(app)  # a flick on a trackpad keeps gliding
    from quezka_ui import glass
    glass.install(app)  # the shared page and sidebar edges
    app.setWindowIcon(QIcon(str(APP_ICON)))
    i18n.install(app=app)  # before any window is built: texts are translated as they're made
    theme.install(app)
    return app


def run(services: Services, argv: list[str], file: Path | None = None,
        demo: bool = False) -> int:
    from ..demo import write_samples
    from .main_window import MainWindow

    app = create_application(argv)
    from pathlib import Path as _Path
    from quezka_ui import splash as _splash
    from .. import __version__
    from .i18n import _ as _tr
    # start-up screen (kit): app colour, icon, what it's doing; gone once the window is up
    splash = _splash.Splash("Facet", _tr("A light 3D viewer with exact measuring"), __version__,
                            _Path(__file__).resolve().parents[1] / "assets" / "icon.svg", "#C2410C") \
        if _splash.wanted(argv) else None
    if splash is not None:
        splash.show()
        splash.step(splash.text("Building the interface…"), 0.6)
    window = MainWindow(services)
    window.show()
    if splash is not None:
        splash.finish()
    if file is not None:
        window.open_file(str(file))
    elif demo:
        window.open_file(str(write_samples(Path(tempfile.gettempdir()) / "facet-samples")[0]))
    return app.exec()
