#  SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
#
#  SPDX-License-Identifier: GPL-3.0-or-later
#
# Execute this script in scripter, and check output results are OK
# - check document grid settings


from krita import (Document, GridConfig)
from PyQt5.Qt import *

import tempfile
import os.path


class TestDocument():
    def __init__(self):
        self.newDoc = Krita.instance().createDocument(500, 500, "Test autosave", "RGBA", "U8", "", 300)

        with tempfile.TemporaryDirectory() as tmpDirname:
            tmpFileName = os.path.join(tmpDirname, 'testing_document.kra')

            qDebug("-- Test 01 --")
            self.setTestValues01(self.newDoc)
            self.checkTestValues01(self.newDoc)
            self.newDoc.saveAs(tmpFileName)
            self.newDoc.close()
            qDebug("-- Test 01 (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues01(self.newDoc)

            qDebug("-- Test 02 --")
            self.setTestValues02(self.newDoc)
            self.checkTestValues02(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()
            qDebug("-- Test 02 (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues02(self.newDoc)

            qDebug("-- Test 03 --")
            self.setTestValues03(self.newDoc)
            self.checkTestValues03(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()
            qDebug("-- Test 03 (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues03(self.newDoc)

            qDebug("-- Test 04 --")
            self.setTestValues04(self.newDoc)
            self.checkTestValues04(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()

            qDebug("-- Test 04 (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues04(self.newDoc)

            qDebug("-- Test 05 - grid unit mm --")
            self.setTestValues05(self.newDoc)
            self.checkTestValues05(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()

            qDebug("-- Test 05 - grid unit mm (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues05(self.newDoc)

            qDebug("-- Test 06 - grid unit pt --")
            self.setTestValues06(self.newDoc)
            self.checkTestValues06(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()

            qDebug("-- Test 06 - grid unit pt (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues06(self.newDoc)

            qDebug("-- Test 07 - resolution --")
            self.setTestValues07(self.newDoc)
            self.checkTestValues07(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()

            qDebug("-- Test 07 - resolution (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues07(self.newDoc)

            qDebug("-- Test 08 - bounds --")
            self.setTestValues08(self.newDoc)
            self.checkTestValues08(self.newDoc)
            self.newDoc.save()
            self.newDoc.close()

            qDebug("-- Test 08 - bounds (loaded) --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues08(self.newDoc)
            self.newDoc.close()

            qDebug("-- Test 09 - unit conversion --")
            self.newDoc = Krita.instance().openDocument(tmpFileName)
            self.checkTestValues09(self.newDoc)

            self.newDoc.close()


    def setTestValues01(self, doc):
        # we consider here the default unit is pixel; so do not modify the default unit
        grid = GridConfig()
        grid.setType("rectangular")
        grid.setVisible(True)
        grid.setSnap(True)
        grid.setSpacing(QPointF(15, 20))
        grid.setSubdivision(2)
        grid.setOffset(QPointF(5, 10))
        grid.setSpacingActiveHorizontal(True)
        grid.setSpacingActiveVertical(True)
        grid.setAngleLeft(0)
        grid.setAngleRight(0)
        grid.setAngleLeftActive(True)
        grid.setAngleRightActive(True)
        grid.setCellSpacing(10)
        grid.setCellSize(10)
        grid.setOffsetAspectLocked(False)
        grid.setSpacingAspectLocked(False)
        grid.setAngleAspectLocked(False)
        grid.setLineTypeMain("solid")
        grid.setLineTypeSubdivision("dashed")
        grid.setLineTypeVertical("dotted")
        grid.setColorMain(QColor("#ff0000"))
        grid.setColorSubdivision(QColor("#00ff00"))
        grid.setColorVertical(QColor("#0000ff"))
        doc.setGridConfig(grid)

    def checkTestValues01(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid type', grid.type(), "rectangular")
        self.checkResult('grid visible', grid.visible(), True)
        self.checkResult('grid snap', grid.snap(), True)
        self.checkResult('grid offset', grid.offset(), QPointF(5, 10))
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(5, 10))
        self.checkResult('grid offset unit', grid.offsetUnit(), "px")
        self.checkResult('grid spacing', grid.spacing(), QPointF(15, 20))
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(15, 20))
        self.checkResult('grid spacing unit', grid.spacingUnit(), "px")
        self.checkResult('grid spacing active H', grid.spacingActiveHorizontal(), True)
        self.checkResult('grid spacing active V', grid.spacingActiveVertical(), True)
        self.checkResult('grid subdivision', grid.subdivision(), 2)
        self.checkResult('grid angle left', grid.angleLeft(), 0)
        self.checkResult('grid angle right', grid.angleRight(), 0)
        self.checkResult('grid angle left active', grid.angleLeftActive(), True)
        self.checkResult('grid angle right active', grid.angleRightActive(), True)
        self.checkResult('grid cell spacing', grid.cellSpacing(), 10.0)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 10)
        self.checkResult('grid cell spacing unit', grid.cellSpacingUnit(), "px")
        self.checkResult('grid cell size', grid.cellSize(), 10.0)
        self.checkResult('grid cell size px', grid.cellSizePx(), 10)
        self.checkResult('grid cell size unit', grid.cellSizeUnit(), "px")
        self.checkResult('grid offset aspect locked', grid.offsetAspectLocked(), False)
        self.checkResult('grid spacing aspect locked', grid.spacingAspectLocked(), False)
        self.checkResult('grid angle aspect locked', grid.angleAspectLocked(), False)
        self.checkResult('grid line type main', grid.lineTypeMain(), "solid")
        self.checkResult('grid line type subdivision', grid.lineTypeSubdivision(), "dashed")
        self.checkResult('grid line type verical', grid.lineTypeVertical(), "dotted")
        self.checkResult('grid color main', grid.colorMain().name(), "#ff0000")
        self.checkResult('grid color subdivision', grid.colorSubdivision().name(), "#00ff00")
        self.checkResult('grid color vertical', grid.colorVertical().name(), "#0000ff")

    def setTestValues02(self, doc):
        grid = GridConfig()
        grid.setType("isometric_legacy")
        grid.setVisible(False)
        grid.setSnap(False)
        grid.setSpacing(QPointF(20, 15))
        grid.setSpacingActiveHorizontal(False)
        grid.setSpacingActiveVertical(False)
        grid.setSubdivision(3)
        grid.setOffset(QPointF(10, 5))
        grid.setAngleLeft(15)
        grid.setAngleRight(30)
        grid.setAngleLeftActive(False)
        grid.setAngleRightActive(False)
        grid.setCellSpacing(10)
        grid.setCellSize(15)
        grid.setOffsetAspectLocked(True)
        grid.setSpacingAspectLocked(True)
        grid.setAngleAspectLocked(True)
        grid.setLineTypeMain("dashed")
        grid.setLineTypeSubdivision("dotted")
        grid.setLineTypeVertical("none")
        grid.setColorMain(QColor("#00ff00"))
        grid.setColorSubdivision(QColor("#0000ff"))
        grid.setColorVertical(QColor("#ff0000"))
        doc.setGridConfig(grid)

    def checkTestValues02(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid type', grid.type(), "isometric_legacy")
        self.checkResult('grid visible', grid.visible(), False)
        self.checkResult('grid snap', grid.snap(), False)
        self.checkResult('grid offset', grid.offset(), QPointF(10, 5))
        self.checkResult('grid spacing', grid.spacing(), QPointF(20, 15))
        self.checkResult('grid spacing active H', grid.spacingActiveHorizontal(), False)
        self.checkResult('grid spacing active V', grid.spacingActiveVertical(), False)
        self.checkResult('grid subdivision', grid.subdivision(), 3)
        self.checkResult('grid angle left', grid.angleLeft(), 15)
        self.checkResult('grid angle right', grid.angleRight(), 30)
        self.checkResult('grid angle left active', grid.angleLeftActive(), False)
        self.checkResult('grid angle right active', grid.angleRightActive(), False)
        self.checkResult('grid cell spacing', grid.cellSpacing(), 10)
        self.checkResult('grid cell size', grid.cellSize(), 15)
        self.checkResult('grid offset aspect locked', grid.offsetAspectLocked(), True)
        self.checkResult('grid spacing aspect locked', grid.spacingAspectLocked(), True)
        self.checkResult('grid angle aspect locked', grid.angleAspectLocked(), True)
        self.checkResult('grid line type main', grid.lineTypeMain(), "dashed")
        self.checkResult('grid line type subdivision', grid.lineTypeSubdivision(), "dotted")
        self.checkResult('grid line type verical', grid.lineTypeVertical(), "none")
        self.checkResult('grid color main', grid.colorMain().name(), "#00ff00")
        self.checkResult('grid color subdivision', grid.colorSubdivision().name(), "#0000ff")
        self.checkResult('grid color vertical', grid.colorVertical().name(), "#ff0000")

    def setTestValues03(self, doc):
        grid = GridConfig()
        grid.setType("isometric")
        grid.setVisible(False)
        grid.setSnap(False)
        grid.setSpacing(QPointF(-20, -20))
        grid.setSpacingActiveHorizontal(False)
        grid.setSpacingActiveVertical(False)
        grid.setSubdivision(-3)
        grid.setOffset(QPointF(-10, -15))
        grid.setAngleLeft(-15)
        grid.setAngleRight(-30)
        grid.setAngleLeftActive(False)
        grid.setAngleRightActive(False)
        grid.setCellSpacing(-10)
        grid.setCellSize(-15)
        grid.setOffsetAspectLocked(True)
        grid.setSpacingAspectLocked(True)
        grid.setAngleAspectLocked(True)
        grid.setLineTypeMain("none")
        grid.setLineTypeSubdivision("none")
        grid.setLineTypeVertical("none")
        grid.setColorMain(QColor("#00ff00"))
        grid.setColorSubdivision(QColor("#0000ff"))
        grid.setColorVertical(QColor("#ff0000"))
        doc.setGridConfig(grid)

    def checkTestValues03(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid type', grid.type(), "isometric")
        self.checkResult('grid visible', grid.visible(), False)
        self.checkResult('grid snap', grid.snap(), False)
        self.checkResult('grid offset', grid.offset(), QPointF(-10, -15))
        self.checkResult('grid spacing', grid.spacing(), QPointF(1, 1))
        self.checkResult('grid spacing active H', grid.spacingActiveHorizontal(), False)
        self.checkResult('grid spacing active V', grid.spacingActiveVertical(), False)
        self.checkResult('grid subdivision', grid.subdivision(), 1)
        self.checkResult('grid angle left', grid.angleLeft(), 0.0)
        self.checkResult('grid angle right', grid.angleRight(), 0.0)
        self.checkResult('grid angle left active', grid.angleLeftActive(), False)
        self.checkResult('grid angle right active', grid.angleRightActive(), False)
        self.checkResult('grid cell spacing', grid.cellSpacing(), 1.0)
        self.checkResult('grid cell size', grid.cellSize(), 1.0)
        self.checkResult('grid offset aspect locked', grid.offsetAspectLocked(), True)
        self.checkResult('grid spacing aspect locked', grid.spacingAspectLocked(), True)
        self.checkResult('grid angle aspect locked', grid.angleAspectLocked(), True)
        self.checkResult('grid line type main', grid.lineTypeMain(), "solid")
        self.checkResult('grid line type subdivision', grid.lineTypeSubdivision(), "solid")
        self.checkResult('grid line type verical', grid.lineTypeVertical(), "none")
        self.checkResult('grid color main', grid.colorMain().name(), "#00ff00")
        self.checkResult('grid color subdivision', grid.colorSubdivision().name(), "#0000ff")
        self.checkResult('grid color vertical', grid.colorVertical().name(), "#ff0000")

    def setTestValues04(self, doc):
        # dedicated tests reduced to methods using units
        # set unit as px (so the same than default value), ensure everything works fine
        grid = GridConfig()

        grid.setSpacingUnit("px")
        grid.setSpacing(QPointF(60, 30))

        grid.setOffsetUnit("px")
        grid.setOffset(QPointF(30, 15))

        grid.setCellSpacingUnit("px")
        grid.setCellSpacing(75)

        grid.setCellSizeUnit("px")
        grid.setCellSize(45)
        doc.setGridConfig(grid)

    def checkTestValues04(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid offset', grid.offset(), QPointF(30, 15))
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(30, 15))
        self.checkResult('grid offset unit', grid.offsetUnit(), "px")

        self.checkResult('grid spacing', grid.spacing(), QPointF(60, 30))
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(60, 30))
        self.checkResult('grid spacing unit', grid.spacingUnit(), "px")

        self.checkResult('grid cell spacing', grid.cellSpacing(), 75.0)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 75)
        self.checkResult('grid cell spacing unit', grid.cellSpacingUnit(), "px")

        self.checkResult('grid cell size', grid.cellSize(), 45.0)
        self.checkResult('grid cell size px', grid.cellSizePx(), 45)
        self.checkResult('grid cell size unit', grid.cellSizeUnit(), "px")

    def setTestValues05(self, doc):
        # dedicated tests reduced to methods using units
        # set unit as mm, ensure everything works fine
        grid = doc.gridConfig()
        grid.setOffsetUnit("mm")
        grid.setOffset(QPointF(2.54, 1.27))

        grid.setSpacingUnit("mm")
        grid.setSpacing(QPointF(5.08, 2.54))

        grid.setCellSpacingUnit("mm")
        grid.setCellSpacing(6.35)

        grid.setCellSizeUnit("mm")
        grid.setCellSize(3.81)
        doc.setGridConfig(grid)

    def checkTestValues05(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid offset', grid.offset(), QPointF(2.54, 1.27))
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(30, 15), 2)
        self.checkResult('grid offset unit', grid.offsetUnit(), "mm")

        self.checkResult('grid spacing', grid.spacing(), QPointF(5.08, 2.54))
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(60, 30), 2)
        self.checkResult('grid spacing unit', grid.spacingUnit(), "mm")

        self.checkResult('grid cell spacing', grid.cellSpacing(), 6.35)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 75.0, 2)
        self.checkResult('grid cell spacing unit', grid.cellSpacingUnit(), "mm")

        self.checkResult('grid cell size', grid.cellSize(), 3.81)
        self.checkResult('grid cell size px', grid.cellSizePx(), 45.0, 2)
        self.checkResult('grid cell size unit', grid.cellSizeUnit(), "mm")

    def setTestValues06(self, doc):
        # dedicated tests reduced to methods using units
        # set unit as pt, ensure everything works fine (convert from mm to pt here)
        grid = doc.gridConfig()
        grid.setOffsetUnit("pt")
        grid.setSpacingUnit("pt")
        grid.setCellSpacingUnit("pt")
        grid.setCellSizeUnit("pt")
        doc.setGridConfig(grid)

    def checkTestValues06(self, doc):
        grid = doc.gridConfig()
        self.checkResult('grid offset', grid.offset(), QPointF(7.2, 3.6), 2)
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(30, 15), 2)
        self.checkResult('grid offset unit', grid.offsetUnit(), "pt")

        self.checkResult('grid spacing', grid.spacing(), QPointF(14.4, 7.2), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(60, 30), 2)
        self.checkResult('grid spacing unit', grid.spacingUnit(), "pt")

        self.checkResult('grid cell spacing', grid.cellSpacing(), 18.0, 2)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 75.0, 2)
        self.checkResult('grid cell spacing unit', grid.cellSpacingUnit(), "pt")

        self.checkResult('grid cell size', grid.cellSize(), 10.8, 2)
        self.checkResult('grid cell size px', grid.cellSizePx(), 45.0, 2)
        self.checkResult('grid cell size unit', grid.cellSizeUnit(), "pt")

    def setTestValues07(self, doc):
        # dedicated tests reduced to methods using units
        # change document resolution, ensure pixels size is updated
        doc.setResolution(150)

    def checkTestValues07(self, doc):
        grid = doc.gridConfig()

        # need to check pixel value is properly updated
        self.checkResult('grid offset', grid.offset(), QPointF(7.2, 3.6), 2)
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(15, 7.5), 2)

        self.checkResult('grid spacing', grid.spacing(), QPointF(14.4, 7.2), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(30, 15), 2)

        self.checkResult('grid cell spacing', grid.cellSpacing(), 18.0, 2)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 37.5, 2)

        self.checkResult('grid cell size', grid.cellSize(), 10.8, 2)
        self.checkResult('grid cell size px', grid.cellSizePx(), 22.5, 2)

    def setTestValues08(self, doc):
        # dedicated tests to check bounds
        grid = doc.gridConfig()
        # document resolution = 150.00dpi here; unit is "pt" for all values
        # 1 pixel = 0.48pt

        grid.setSubdivision(2)

        grid.setSpacing(QPointF(-10, 10))

        grid.setOffset(QPointF(-30, 1000))

        grid.setCellSpacing(-15)
        grid.setCellSize(-30)
        doc.setGridConfig(grid)

    def checkTestValues08(self, doc):
        grid = doc.gridConfig()
        # document resolution = 150.00dpi here; unit is "pt" for all values

        # need to check pixel value is properly updated
        self.checkResult('grid offset', grid.offset(), QPointF(-0.96, 20), 2)
        self.checkResult('grid offset px', grid.offsetPx(), QPointF(-2.00, 41.66666), 2)

        self.checkResult('grid spacing', grid.spacing(), QPointF(0.48, 10), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(1.0, 20.83333), 2)

        self.checkResult('grid cell spacing', grid.cellSpacing(), 0.48, 2)
        self.checkResult('grid cell spacing px', grid.cellSpacingPx(), 1.0, 2)

        self.checkResult('grid cell size', grid.cellSize(), 0.48, 2)
        self.checkResult('grid cell size px', grid.cellSizePx(), 1.0, 2)

    def checkTestValues09(self, doc):
        grid = doc.gridConfig()
        # document resolution = 150.00dpi here; unit is "pt" for all values
        # 1 pixel = 0.48pt

        # quick check when grid unit is set to "xx" and set spacing with another unit "zz"

        grid.setSpacing(QPointF(10, 10))
        self.checkResult('grid spacing', grid.spacing(), QPointF(10, 10), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(20.8333, 20.8333), 2)

        grid.setSpacing(QPointF(20, 20), "px")
        self.checkResult('grid spacing', grid.spacing(), QPointF(9.6, 9.6), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(20, 20), 2)

        grid.setSpacing(QPointF(2.54, 25.4), "mm")
        self.checkResult('grid spacing', grid.spacing(), QPointF(7.2, 72.0), 2)
        self.checkResult('grid spacing px', grid.spacingPx(), QPointF(15, 150), 2)

    def roundToPrecision(self, value, precision):
        if precision is not None:
            return round(value, precision)
        return value

    def checkResult(self, name, value, ref, precision=None):
        # if precision is provided, round value to precision
        # used to compare converted unit values for which decimals can differs (due to conversion
        # precision error) and for which difference is to high for qFuzzyCompare()
        #
        # Example:
        #   2.54mm ==> converted value returned to 7.2000124732pt but we want 7.2
        returned = None

        if isinstance(value, float) and isinstance(ref, float):
            returned = qFuzzyCompare(self.roundToPrecision(value, precision), self.roundToPrecision(ref, precision))
        elif isinstance(value, list) and isinstance(ref, list) and len(value) == len(ref):
            returned = True
            for index in range(len(value)):
                if not qFuzzyCompare(self.roundToPrecision(value[index], precision), self.roundToPrecision([index], precision)):
                    returned = False
                    break
        elif isinstance(value, QPointF):
            returned = qFuzzyCompare(self.roundToPrecision(value.x(), precision), self.roundToPrecision(ref.x(), precision)) and qFuzzyCompare(self.roundToPrecision(value.y(), precision), self.roundToPrecision(ref.y(), precision))

        if returned or value == ref:
            returned = True
            isOk = "OK"
            qDebug(f"Check {name}: '{value}' == '{ref}'  -->  {isOk}")
        else:
            returned = False
            isOk = "INVALID"
            qWarning(f"Check {name}: '{value}' == '{ref}'  -->  {isOk}")

        return returned


test = TestDocument()
