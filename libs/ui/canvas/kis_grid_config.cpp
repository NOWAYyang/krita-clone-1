/*
 *  SPDX-FileCopyrightText: 2015 Dmitry Kazakov <dimula73@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "kis_grid_config.h"

#include <QDomElement>
#include <QtMath>

#include "KisPart.h"
#include "KisMainWindow.h"
#include "kis_config.h"
#include "kis_dom_utils.h"
#include "kis_algebra_2d.h"
#include <KisStaticInitializer.h>

KIS_DECLARE_STATIC_INITIALIZER {
    qRegisterMetaType<KisGridConfig>("KisGridConfig");
}

Q_GLOBAL_STATIC(KisGridConfig, staticDefaultObject)

const KisGridConfig& KisGridConfig::defaultGrid()
{
    staticDefaultObject->loadStaticData();
    return *staticDefaultObject;
}

void KisGridConfig::transform(const QTransform &transform)
{
    if (transform.type() >= QTransform::TxShear) return;

    KisAlgebra2D::DecomposedMatrix m(transform);

    if (m_gridType == GRID_RECTANGULAR) {
        QTransform t = m.scaleTransform();

        const qreal eps = 1e-3;
        const qreal wrappedRotation = KisAlgebra2D::wrapValue(m.angle, 90.0);
        if (wrappedRotation <= eps || wrappedRotation >= 90.0 - eps) {
            t *= m.rotateTransform();
        }

        m_trigoCache.spacingPx = KisAlgebra2D::abs(t.map(m_trigoCache.spacingPx));
    } else if (m_gridType == GRID_ISOMETRIC_LEGACY) {
        if (qFuzzyCompare(m.scaleX, m.scaleY)) {
            m_cellSpacing = qRound(qAbs(m_cellSpacing * m.scaleX));
        }
    }
    m_trigoCache.offsetPx = KisAlgebra2D::wrapValue(transform.map(m_trigoCache.offsetPx), m_trigoCache.spacingPx);
}

void KisGridConfig::loadStaticData()
{
    KisConfig cfg(true);

    m_lineTypeMain = LineTypeInternal(cfg.getGridMainStyle());
    m_lineTypeSubdivision = LineTypeInternal(cfg.getGridSubdivisionStyle());
    m_lineTypeIsoVertical = LineTypeInternal(cfg.getGridIsoVerticalStyle());

    m_colorMain = cfg.getGridMainColor();
    m_colorSubdivision = cfg.getGridSubdivisionColor();
    m_colorIsoVertical = cfg.getGridIsoVerticalColor();

    m_spacingUnit = "px";
    m_spacing = QPointF(cfg.getDefaultGridSpacing());
}

void KisGridConfig::saveStaticData() const
{
    KisConfig cfg(false);
    cfg.setGridMainStyle(m_lineTypeMain);
    cfg.setGridSubdivisionStyle(m_lineTypeSubdivision);
    cfg.setGridIsoVerticalStyle(m_lineTypeIsoVertical);
    cfg.setGridMainColor(m_colorMain);
    cfg.setGridSubdivisionColor(m_colorSubdivision);
    cfg.setGridIsoVerticalColor(m_colorIsoVertical);
}

QDomElement KisGridConfig::saveDynamicDataToXml(QDomDocument& doc, const QString &tag) const
{
    QDomElement gridElement = doc.createElement(tag);
    KisDomUtils::saveValue(&gridElement, "showGrid", m_showGrid);
    KisDomUtils::saveValue(&gridElement, "snapToGrid", m_snapToGrid);
    KisDomUtils::saveValue(&gridElement, "offsetActive", m_offsetActive);
    KisDomUtils::saveValue(&gridElement, "offset", m_offset);
    KisDomUtils::saveValue(&gridElement, "offsetUnit", m_offsetUnit);
    KisDomUtils::saveValue(&gridElement, "spacing", m_spacing);
    KisDomUtils::saveValue(&gridElement, "spacingUnit", m_spacingUnit);
    KisDomUtils::saveValue(&gridElement, "xSpacingActive", m_xSpacingActive);
    KisDomUtils::saveValue(&gridElement, "ySpacingActive", m_ySpacingActive);
    KisDomUtils::saveValue(&gridElement, "offsetAspectLocked", m_offsetAspectLocked);
    KisDomUtils::saveValue(&gridElement, "spacingAspectLocked", m_spacingAspectLocked);
    KisDomUtils::saveValue(&gridElement, "subdivision", m_subdivision);
    KisDomUtils::saveValue(&gridElement, "angleLeft", m_angleLeft);
    KisDomUtils::saveValue(&gridElement, "angleRight", m_angleRight);
    KisDomUtils::saveValue(&gridElement, "angleLeftActive", m_angleLeftActive);
    KisDomUtils::saveValue(&gridElement, "angleRightActive", m_angleRightActive);
    KisDomUtils::saveValue(&gridElement, "angleAspectLocked", m_angleAspectLocked);
    KisDomUtils::saveValue(&gridElement, "cellSpacing", m_cellSpacing);
    KisDomUtils::saveValue(&gridElement, "cellSpacingUnit", m_cellSpacingUnit);
    KisDomUtils::saveValue(&gridElement, "cellSize", m_cellSize);
    KisDomUtils::saveValue(&gridElement, "cellSizeUnit", m_cellSizeUnit);
    KisDomUtils::saveValue(&gridElement, "gridType", m_gridType);

    KisDomUtils::saveValue(&gridElement, "colorMain", m_colorMain);
    KisDomUtils::saveValue(&gridElement, "colorSubdivision", m_colorSubdivision);
    KisDomUtils::saveValue(&gridElement, "colorVertical", m_colorIsoVertical);
    KisDomUtils::saveValue(&gridElement, "lineTypeMain", m_lineTypeMain);
    KisDomUtils::saveValue(&gridElement, "lineTypeSubdivision", m_lineTypeSubdivision);
    KisDomUtils::saveValue(&gridElement, "lineTypeVertical", m_lineTypeIsoVertical);

    return gridElement;
}

bool KisGridConfig::loadDynamicDataFromXml(const QDomElement &gridElement)
{
    KisConfig cfg(true);
    bool result = true;
    bool hasSpacingUnit = false;
    bool hasOffsetUnit = false;

    setMassUpdate(true);

    result &= KisDomUtils::loadValue(gridElement, "gridType", (int*)(&m_gridType));

    // following variables may not be present in older files; do not update result variable
    // note: need to load units before values
    KisDomUtils::loadValue(gridElement, "offsetActive", &m_offsetActive);
    KisDomUtils::loadValue(gridElement, "xSpacingActive", &m_xSpacingActive);
    KisDomUtils::loadValue(gridElement, "ySpacingActive", &m_ySpacingActive);
    KisDomUtils::loadValue(gridElement, "angleLeftActive", &m_angleLeftActive);
    KisDomUtils::loadValue(gridElement, "angleRightActive", &m_angleRightActive);
    KisDomUtils::loadValue(gridElement, "angleAspectLocked", &m_angleAspectLocked);
    KisDomUtils::loadValue(gridElement, "cellSizeUnit", &m_cellSizeUnit);
    KisDomUtils::loadValue(gridElement, "cellSize", &m_cellSize);
    KisDomUtils::loadValue(gridElement, "cellSpacingUnit", &m_cellSpacingUnit);

    hasOffsetUnit = KisDomUtils::loadValue(gridElement, "offsetUnit", &m_offsetUnit);
    hasSpacingUnit = KisDomUtils::loadValue(gridElement, "spacingUnit", &m_spacingUnit);

    // legacy variables...
    result &= KisDomUtils::loadValue(gridElement, "showGrid", &m_showGrid);
    result &= KisDomUtils::loadValue(gridElement, "snapToGrid", &m_snapToGrid);
    if (hasOffsetUnit) {
        result &= KisDomUtils::loadValue(gridElement, "offset", &m_offset);
    }
    else {
        // old version of Krita document, value is stored as QPoint instead of QPointF
        // load QPoint first and do conversion (KisDomUtils::loadValue() don't like to load QPoint definition value
        // into a QPointF)
        QPoint tmpOffset;
         if (KisDomUtils::loadValue(gridElement, "offset", &tmpOffset)) {
             m_offset = QPointF(tmpOffset);
        }
        else {
            result = false;
        }

    }
    if (hasSpacingUnit) {
        result &= KisDomUtils::loadValue(gridElement, "spacing", &m_spacing);
    }
    else {
        // old version of Krita document, value is stored as QPoint instead of QPointF
        // load QPoint first and do conversion (KisDomUtils::loadValue() don't like to load QPoint definition value
        // into a QPointF)
        QPoint tmpSpacing;
         if (KisDomUtils::loadValue(gridElement, "spacing", &tmpSpacing)) {
             m_spacing = QPointF(tmpSpacing);
        }
        else {
            result = false;
        }

    }
    result &= KisDomUtils::loadValue(gridElement, "offsetAspectLocked", &m_offsetAspectLocked);
    result &= KisDomUtils::loadValue(gridElement, "spacingAspectLocked", &m_spacingAspectLocked);
    result &= KisDomUtils::loadValue(gridElement, "subdivision", &m_subdivision);
    result &= KisDomUtils::loadValue(gridElement, "angleLeft", &m_angleLeft);
    result &= KisDomUtils::loadValue(gridElement, "angleRight", &m_angleRight);
    result &= KisDomUtils::loadValue(gridElement, "cellSpacing", &m_cellSpacing);


    int lineTypeMain = cfg.getGridMainStyle();
    KisDomUtils::loadValue(gridElement, "lineTypeMain", &lineTypeMain);
    m_lineTypeMain = LineTypeInternal(lineTypeMain);

    int lineTypeSubdivision = cfg.getGridSubdivisionStyle();
    KisDomUtils::loadValue(gridElement, "lineTypeSubdivision", &lineTypeSubdivision);
    m_lineTypeSubdivision = LineTypeInternal(lineTypeSubdivision);

    int lineTypeVertical = cfg.getGridIsoVerticalStyle();
    KisDomUtils::loadValue(gridElement, "lineTypeVertical", &lineTypeVertical);
    m_lineTypeIsoVertical = LineTypeInternal(lineTypeVertical);

    m_colorMain = cfg.getGridMainColor();
    KisDomUtils::loadValue(gridElement, "colorMain", &m_colorMain);

    m_colorSubdivision = cfg.getGridSubdivisionColor();
    KisDomUtils::loadValue(gridElement, "colorSubdivision", &m_colorSubdivision);

    m_colorIsoVertical = cfg.getGridIsoVerticalColor();
    KisDomUtils::loadValue(gridElement, "colorVertical", &m_colorIsoVertical);

    updatePenStyle(&m_penMain, m_colorMain, m_lineTypeMain);
    updatePenStyle(&m_penSubdivision, m_colorSubdivision, m_lineTypeSubdivision);
    updatePenStyle(&m_penVertical, m_colorIsoVertical, m_lineTypeIsoVertical);

    setMassUpdate(false);

    return result;
}

void KisGridConfig::updatePenStyle(QPen *pen, QColor color, LineTypeInternal type)
{
    pen->setColor(color);

    if (type == LINE_DASHED) {
        QVector<qreal> dashes;
        dashes << 5 << 5;
        pen->setDashPattern(dashes);
    } else if (type == LINE_DOTTED) {
        pen->setStyle(Qt::DotLine);
    } else if (type == LINE_NONE) {
        pen->setStyle(Qt::NoPen);
    } else {
        // assume it's SOLID by default
        pen->setStyle(Qt::SolidLine);
    }
}

qreal KisGridConfig::convertFromUnitToPx(qreal value, const QString fromUnit) const
{
    if (fromUnit == "px") {
        return value;
    }

    // calculate sizes in Pixels
    qreal factor = 1.00;

    KisDocument *refDocument = 0;

    if (m_document) {
        // a specific document is provided, use it
        refDocument = m_document;
    } else {
        // no document is provided, use the active one, if any
        if (KisPart::instance()->currentMainwindow()) {
            if (KisPart::instance()->currentMainwindow()->activeView()) {
                refDocument = KisPart::instance()->currentMainwindow()->activeView()->document();
            }
        }
    }

    if (refDocument && refDocument->image()) {
        // we have a reference document, use it to get conversion factor
        if (fromUnit == "vw") {
            // factor is ratio from document width
            factor = refDocument->image()->width()/100;
        } else if (fromUnit == "vh") {
            // factor is ratio from document height
            factor = refDocument->image()->height()/100;
        } else {
            // resolution is returned in pt... can be used directly as factor
            // note: even if internally Krita is able to manage different x & y resolution, we
            // assume here resolution x & y are the same and then only us xRes
            // (as it's not possible through UI to manage different x & y resolution, not sure
            // how to test an implementation of xRes/yRes)
            factor = refDocument->image()->xRes();
        }
    }

    return KoUnit::convertFromUnitToUnit(value, KoUnit::fromSymbol(fromUnit), m_unitPx, factor);
}

qreal KisGridConfig::convertFromUnitToUnit(qreal value, const QString fromUnit, const QString toUnit) const
{
    if (fromUnit == toUnit) {
        return value;
    }

    qreal factor = 1.00;

    KisDocument *refDocument = 0;

    if (m_document) {
        // a specific document is provided, use it
        refDocument = m_document;
    } else {
        // no document is provided, use the active one, if any
        if (KisPart::instance()->currentMainwindow()) {
            if (KisPart::instance()->currentMainwindow()->activeView()) {
                refDocument = KisPart::instance()->currentMainwindow()->activeView()->document();
            }
        }
    }

    if (refDocument && refDocument->image()) {
        // to convert a length measure (mm, cm, dm, pt, in, pi, cc)
        // - into vw, vh: it depends of document size
        // - into px: it depends of document resolution

        if (fromUnit == "vw") {
            // factor is ratio from document width
            if (toUnit == "vh") {
                factor = refDocument->image()->width()/refDocument->image()->height();
            } else {
                factor = refDocument->image()->width()/100;
            }
        } else if (fromUnit == "vh") {
            // factor is ratio from document height
            if (toUnit == "vw") {
                factor = refDocument->image()->height()/refDocument->image()->width();
            } else {
                factor = refDocument->image()->height()/100;
            }
        } else {
            // resolution is returned in pt... can be used directly as factor
            // note: even if internally Krita is able to manage different x & y resolution, we
            // assume here resolution x & y are the same and then only us xRes
            // (as it's not possible through UI to manage different x & y resolution, not sure
            // how to test an implementation of xRes/yRes)
            factor = refDocument->image()->xRes();
        }
    }
    return KoUnit::convertFromUnitToUnit(value, KoUnit::fromSymbol(fromUnit), KoUnit::fromSymbol(toUnit), factor);
}

void KisGridConfig::updateCacheOnePixelCellSize()
{
    // calculate minimum value in unit for 1 pixel
    if (m_cellSizeUnit == "px") {
        m_trigoCache.cellSizeOnePixelToUnit = 1.0;
    } else {
        m_trigoCache.cellSizeOnePixelToUnit = convertFromUnitToUnit(1.0, "px", m_cellSizeUnit);
    }
}

void KisGridConfig::updateCacheOnePixelCellSpacing()
{
    // calculate minimum value in unit for 1 pixel
    if (m_cellSpacingUnit == "px") {
        m_trigoCache.cellSpacingOnePixelToUnit = 1.0;
    } else {
        m_trigoCache.cellSpacingOnePixelToUnit = convertFromUnitToUnit(1.0, "px", m_cellSpacingUnit);
    }
}

void KisGridConfig::updateCacheOnePixelSpacing()
{
    // calculate minimum value in unit for 1 pixel
    if (m_spacingUnit == "px") {
        m_trigoCache.spacingOnePixelToUnit = 1.0;
    } else {
        m_trigoCache.spacingOnePixelToUnit = convertFromUnitToUnit(1.0, "px", m_spacingUnit);
    }
}

void KisGridConfig::updateCacheOnePixelOffset()
{
    // calculate minimum value in unit for 1 pixel
    if (m_offsetUnit == "px") {
        m_trigoCache.offsetOnePixelToUnit = 1.0;
    } else {
        m_trigoCache.offsetOnePixelToUnit = convertFromUnitToUnit(1.0, "px", m_offsetUnit);
    }
}

void KisGridConfig::updateCache()
{
    if (m_massUpdate == true) {
        // a massive update is ongoing, do not recalculate everything for nothing
        return;
    }

    updateCacheOnePixelCellSpacing();
    updateCacheOnePixelCellSize();
    updateCacheOnePixelSpacing();
    updateCacheOnePixelOffset();

    // Here some variable needed to render grid that can be calculated when grid settings in done, instead
    // of doing recalculation on every canvas refresh
    const qreal cosAngleRight = qCos(qDegreesToRadians(m_angleRight));
    const qreal cosAngleLeft = qCos(qDegreesToRadians(m_angleLeft));

    m_trigoCache.cellSizePx = convertFromUnitToPx(m_cellSize, m_cellSizeUnit);
    m_trigoCache.cellSpacingPx = convertFromUnitToPx(m_cellSpacing, m_cellSpacingUnit);

    m_trigoCache.spacingPx = QPointF(convertFromUnitToPx(m_spacing.x(), m_spacingUnit), convertFromUnitToPx(m_spacing.y(), m_spacingUnit));
    m_trigoCache.offsetPx = QPointF(convertFromUnitToPx(m_offset.x(), m_offsetUnit), convertFromUnitToPx(m_offset.y(), m_offsetUnit));

    m_trigoCache.tanAngleRight = qTan(qDegreesToRadians(m_angleRight));
    m_trigoCache.correctedAngleRightCellSize = m_trigoCache.cellSizePx * (qSin(qDegreesToRadians(m_angleLeft)) + cosAngleLeft * m_trigoCache.tanAngleRight);
    if (m_angleRight > 0.0) {
        m_trigoCache.correctedAngleRightOffsetX = m_trigoCache.offsetPx.x() * m_trigoCache.tanAngleRight;
    } else {
        m_trigoCache.correctedAngleRightOffsetX = m_trigoCache.offsetPx.x();
    }

    m_trigoCache.tanAngleLeft = qTan(qDegreesToRadians(m_angleLeft));
    m_trigoCache.correctedAngleLeftCellSize = m_trigoCache.cellSizePx * (qSin(qDegreesToRadians(m_angleRight)) + cosAngleRight * m_trigoCache.tanAngleLeft);
    if (m_angleLeft > 0.0) {
        m_trigoCache.correctedAngleLeftOffsetX = m_trigoCache.offsetPx.x() * m_trigoCache.tanAngleLeft;
    } else {
        m_trigoCache.correctedAngleLeftOffsetX = m_trigoCache.offsetPx.x();
    }

    if (m_angleRight == m_angleLeft && m_lineTypeIsoVertical != LINE_NONE) {
        m_trigoCache.verticalSpace = m_subdivision * m_trigoCache.cellSizePx * (cosAngleLeft + cosAngleRight) / 2;
    } else {
        // allow vertical grid line only if angle left and right are the same
        m_trigoCache.verticalSpace = 0;
    }
}

void KisGridConfig::setDocument(KisDocument *document)
{
    if (document == m_document) {
        return;
    }

    // private method called from KisDocument (friend class) to link grid
    // as grid need a document to get resolution to manage pixels<-->physical lenght
    // note: call method with 0 value -> setDocument(0) to unset document
    //       is made automatically when KisDocument is destroyed
    m_document = document;
    updateCacheOnePixelCellSpacing();
    updateCacheOnePixelCellSize();
    updateCacheOnePixelSpacing();
    updateCacheOnePixelOffset();
    updateCache();
}
