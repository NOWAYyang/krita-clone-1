#  SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
#
#  SPDX-License-Identifier: GPL-3.0-or-later
#
# Execute this script in scripter, and check output result
# A signal is emitted when:
# - create, save, close document
# - modify, update document
# - modify grids & guides document
# - modify audio level & audio tracks document
# - create or change view
# - update mirror axis settings
# - update fg/bg color
# - use fg color for the time
# - change brush properties (size, flow, opacity, preset, blending mode, alpha lock, eraser mode, rotation, pressure active)
# - change active pattern
# - change active gradient
# - change active node

from krita import (Document, Notifier)
from PyQt5.Qt import *

class TestNotifier():
    def __init__(self):
        self.notifier = Krita.instance().notifier()

        # ensure deprecated signals are still functional
        self.notifier.imageCreated.connect(self.imageCreated)
        self.notifier.imageSaved.connect(self.imageSaved)
        self.notifier.imageClosed.connect(self.imageClosed)

        self.notifier.documentCreated.connect(self.documentCreated)
        self.notifier.documentSaved.connect(self.documentSaved)
        self.notifier.documentClosed.connect(self.documentClosed)
        self.notifier.documentIsBeingSaved.connect(self.documentIsBeingSaved)
        self.notifier.documentModified.connect(self.documentModified)
        self.notifier.documentUpdated.connect(self.documentUpdated)
        self.notifier.documentGuidesUpdated.connect(self.documentGuidesUpdated)
        self.notifier.documentGridUpdated.connect(self.documentGridUpdated)

        self.notifier.documentAudioLevelUpdated.connect(self.documentAudioLevelUpdated)
        self.notifier.documentAudioTracksUpdated.connect(self.documentAudioTracksUpdated)

        self.notifier.viewCreated.connect(self.viewCreated)
        self.notifier.viewChanged.connect(self.viewChanged)
        self.notifier.viewMirrorChanged.connect(self.viewMirrorChanged)
        self.notifier.viewBrushForegroundColorChanged.connect(self.viewBrushForegroundColorChanged)
        self.notifier.viewBrushBackgroundColorChanged.connect(self.viewBrushBackgroundColorChanged)
        self.notifier.viewBrushForegroundColorUsed.connect(self.viewBrushForegroundColorUsed)
        self.notifier.viewBrushOpacityChanged.connect(self.viewBrushOpacityChanged)
        self.notifier.viewBrushPresetChanged.connect(self.viewBrushPresetChanged)
        self.notifier.viewBrushBlendingModeChanged.connect(self.viewBrushBlendingModeChanged)
        self.notifier.viewBrushEraserModeChanged.connect(self.viewBrushEraserModeChanged)
        self.notifier.viewBrushFlowChanged.connect(self.viewBrushFlowChanged)
        self.notifier.viewBrushSizeChanged.connect(self.viewBrushSizeChanged)
        self.notifier.viewBrushRotationChanged.connect(self.viewBrushRotationChanged)
        self.notifier.viewBrushPatternSizeChanged.connect(self.viewBrushPatternSizeChanged)
        self.notifier.viewBrushGlobalAlphaLockChanged.connect(self.viewBrushGlobalAlphaLockChanged)
        self.notifier.viewBrushDisabledPressureChanged.connect(self.viewBrushDisabledPressureChanged)
        self.notifier.viewResourceGradientChanged.connect(self.viewResourceGradientChanged)
        self.notifier.viewResourcePatternChanged.connect(self.viewResourcePatternChanged)
        self.notifier.viewHDRExposureChanged.connect(self.viewHDRExposureChanged)
        self.notifier.viewHDRGammaChanged.connect(self.viewHDRGammaChanged)
        self.notifier.viewNodeChanged.connect(self.viewNodeChanged)

    def documentIsBeingSaved(self, fileName, document):
        qDebug(f"documentIsBeingSaved: {fileName} -- {document.fileName()}")

    def documentSaved(self, fileName, document):
        qDebug(f"documentSaved: {fileName} -- {document.fileName()}")

    def documentCreated(self, documentCreated):
        qDebug("documentCreated")

    def documentClosed(self, fileName):
        qDebug(f"documentClosed: {fileName}")

    def documentModified(self, modified, document):
        qDebug(f"documentModified: {modified} -- {document.modified()} -- {document.fileName()}")

    def documentUpdated(self, document):
        qDebug(f"documentUpdated: {document.modified()} -- {document.fileName()}")

    def documentGuidesUpdated(self, document):
        guidesConfig = document.guidesConfig()
        qDebug(f"documentGuidesUpdated: {document.fileName()}")
        qDebug(f"- guides?: {guidesConfig.hasGuides()}")
        qDebug(f"- guides locked: {guidesConfig.locked()}")
        qDebug(f"- guides visible: {guidesConfig.visible()}")
        qDebug(f"- guides snap: {guidesConfig.snap()}")
        qDebug(f"- guides color: {guidesConfig.color().name()}")
        qDebug(f"- guides line type: {guidesConfig.lineType()}")
        for guide in guidesConfig.horizontalGuides():
            qDebug(f"- guide H: {guide}")
        for guide in guidesConfig.verticalGuides():
            qDebug(f"- guide V: {guide}")
        qDebug(f"- guides XML: {guidesConfig.toXml()}")

    def documentGridUpdated(self, document):
        gridConfig = document.gridConfig()
        qDebug(f"documentGridUpdated: {document.fileName()}")
        qDebug(f"- grid visible: {gridConfig.visible()}")
        qDebug(f"- grid snap: {gridConfig.snap()}")
        qDebug(f"- grid offset: {gridConfig.offset()}")
        qDebug(f"- grid spacing: {gridConfig.spacing()}")
        qDebug(f"- grid subdivision: {gridConfig.subdivision()}")
        qDebug(f"- grid angleLeft: {gridConfig.angleLeft()}")
        qDebug(f"- grid angleRight: {gridConfig.angleRight()}")
        qDebug(f"- grid cellSpacing: {gridConfig.cellSpacing()}")
        qDebug(f"- grid offsetAspectLocked: {gridConfig.offsetAspectLocked()}")
        qDebug(f"- grid spacingAspectLocked: {gridConfig.spacingAspectLocked()}")
        qDebug(f"- grid lineTypeMain: {gridConfig.lineTypeMain()}")
        qDebug(f"- grid lineTypeSubdivision: {gridConfig.lineTypeSubdivision()}")
        qDebug(f"- grid colorMain: {gridConfig.colorMain().name()}")
        qDebug(f"- grid colorSubdivision: {gridConfig.colorSubdivision().name()}")
        qDebug(f"- grid type: {gridConfig.type()}")
        qDebug(f"- grid XML: {gridConfig.toXml()}")

    def documentAudioTracksUpdated(self, document):
        qDebug(f"documentAudioTracksUpdated: {document.fileName()} -- {len(document.audioTracks())}")
        for audioTrack in document.audioTracks():
            qDebug(f"- audio track: {audioTrack}")

    def documentAudioLevelUpdated(self, document):
        qDebug(f"documentAudioLevelUpdated: {document.fileName()} -- {document.audioLevel()}")

    def viewCreated(self, view):
        qDebug(f"viewCreated: {view.document().fileName()}")

    def viewChanged(self, view):
        qDebug(f"viewChanged: {view.document().fileName()}")

    def viewBrushForegroundColorChanged(self, managedColor, view):
        qDebug(f"viewBrushForegroundColorChanged: {view.document().fileName()} -- {managedColor.colorForCanvas(view.canvas()).name()}")

    def viewBrushBackgroundColorChanged(self, managedColor, view):
        qDebug(f"viewBrushBackgroundColorChanged: {view.document().fileName()} -- {managedColor.colorForCanvas(view.canvas()).name()}")

    def viewBrushForegroundColorUsed(self, managedColor, view):
        qDebug(f"viewBrushForegroundColorUsed: {view.document().fileName()} -- {managedColor.colorForCanvas(view.canvas()).name()}")

    def viewMirrorChanged(self, mirrorAxisConfig, view):
        qDebug(f"viewMirrorChanged: {view.document().fileName()}")
        qDebug(f"- mirror axis horizontal: {mirrorAxisConfig.horizontal()}")
        qDebug(f"- mirror axis horizontalLock: {mirrorAxisConfig.horizontalLock()}")
        qDebug(f"- mirror axis horizontalDecorationHidden: {mirrorAxisConfig.horizontalDecorationHidden()}")
        qDebug(f"- mirror axis horizontalHandlePosition: {mirrorAxisConfig.horizontalHandlePosition()}")
        qDebug(f"- mirror axis horizontalAxisPosition: {mirrorAxisConfig.horizontalAxisPosition()}")
        qDebug(f"- mirror axis vertical: {mirrorAxisConfig.vertical()}")
        qDebug(f"- mirror axis verticalLock: {mirrorAxisConfig.verticalLock()}")
        qDebug(f"- mirror axis verticalDecorationHidden: {mirrorAxisConfig.verticalDecorationHidden()}")
        qDebug(f"- mirror axis verticalHandlePosition: {mirrorAxisConfig.verticalHandlePosition()}")
        qDebug(f"- mirror axis verticalAxisPosition: {mirrorAxisConfig.verticalAxisPosition()}")
        qDebug(f"- mirror axis handleSize: {mirrorAxisConfig.handleSize()}")
        qDebug(f"- mirror axis XML: {mirrorAxisConfig.toXml()}")
        if view.document().mirrorAxisConfig().toXml() != mirrorAxisConfig.toXml():
            qDebug(f"- mirror axis from doc is valid: False")
            qDebug(f"- mirror axis XML from doc: {view.document().mirrorAxisConfig().toXml()}")

    def viewBrushOpacityChanged(self, opacity, view):
        qDebug(f"viewBrushOpacityChanged: {view.document().fileName()} -- {opacity}")

    def viewBrushPresetChanged(self, resource, view):
        qDebug(f"viewBrushPresetChanged: {view.document().fileName()} -- {resource.type()} -- {resource.name()}")

    def viewBrushBlendingModeChanged(self, blendingMode, view):
        qDebug(f"viewBrushBlendingModeChanged: {view.document().fileName()} -- {blendingMode}")

    def viewBrushEraserModeChanged(self, isActive, view):
        qDebug(f"viewBrushEraserModeChanged: {view.document().fileName()} -- {isActive}")

    def viewBrushFlowChanged(self, flow, view):
        qDebug(f"viewBrushFlowChanged: {view.document().fileName()} -- {flow}")

    def viewBrushSizeChanged(self, size, view):
        qDebug(f"viewBrushSizeChanged: {view.document().fileName()} -- {size}")

    def viewBrushRotationChanged(self, rotation, view):
        qDebug(f"viewBrushRotationChanged: {view.document().fileName()} -- {rotation}")

    def viewBrushPatternSizeChanged(self, size, view):
        qDebug(f"viewBrushPatternSizeChanged: {view.document().fileName()} -- {size}")

    def viewBrushGlobalAlphaLockChanged(self, isLocked, view):
        qDebug(f"viewBrushGlobalAlphaLockChanged: {view.document().fileName()} -- {isLocked}")

    def viewBrushDisabledPressureChanged(self, isDisabled, view):
        qDebug(f"viewBrushDisabledPressureChanged: {view.document().fileName()} -- {isDisabled}")

    def viewResourceGradientChanged(self, resource, view):
        qDebug(f"viewResourceGradientChanged: {view.document().fileName()} -- {resource.type()} -- {resource.name()}")

    def viewResourcePatternChanged(self, resource, view):
        qDebug(f"viewResourcePatternChanged: {view.document().fileName()} -- {resource.type()} -- {resource.name()}")

    def viewHDRExposureChanged(self, hdrExposure, view):
        qDebug(f"viewHDRExposureChanged: {view.document().fileName()} -- {hdrExposure}")

    def viewHDRGammaChanged(self, hdrGamma, view):
        qDebug(f"viewHDRGammaChanged: {view.document().fileName()} -- {hdrGamma}")

    def viewNodeChanged(self, node, view):
        qDebug(f"viewNodeChanged: {view.document().fileName()} -- {node.type()} -- {node.name()}")

    def imageCreated(self, imageCreated):
        qDebug("imageCreated")

    def imageSaved(self, fileName):
        qDebug(f"imageSaved: {fileName}")

    def imageClosed(self, fileName):
        qDebug(f"imageClosed: {fileName}")


test = TestNotifier()
