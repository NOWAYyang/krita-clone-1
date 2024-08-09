/*
 *  SPDX-FileCopyrightText: 2015 Dmitry Kazakov <dimula73@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#ifndef __KIS_GRID_CONFIG_H
#define __KIS_GRID_CONFIG_H

#include <QPoint>
#include <QColor>
#include <QPen>

#include <boost/operators.hpp>
#include "kritaui_export.h"
#include "KoUnit.h"

#include "KisDocument.h"

class QDomElement;
class QDomDocument;


class KRITAUI_EXPORT KisGridConfig : boost::equality_comparable<KisGridConfig>
{
public:
    enum LineTypeInternal {
        LINE_SOLID = 0,
        LINE_DASHED,
        LINE_DOTTED,
        LINE_NONE
    };

    enum GridType {
        GRID_RECTANGULAR = 0,
        GRID_ISOMETRIC_LEGACY,
        GRID_ISOMETRIC
    };

    struct TrigoCache {
        qreal correctedAngleRightCellSize{0};
        qreal correctedAngleRightOffsetX{0};
        qreal tanAngleRight{0};

        qreal correctedAngleLeftCellSize{0};
        qreal correctedAngleLeftOffsetX{0};
        qreal tanAngleLeft{0};

        qreal verticalSpace{0};

        // store unit value for 1 pixel
        // this is used to ensure that whatever the unit, minimum value will never be lower than 1 pixel
        qreal cellSizeOnePixelToUnit{1};
        qreal cellSpacingOnePixelToUnit{1};
        qreal spacingOnePixelToUnit{1};
        qreal offsetOnePixelToUnit{1};

        // values in pixels are stored to avoid to recalculate them
        // everytime
        //
        // we store them as QPointF and not QPoint as we need to internally
        // manage decimals to avoid rounding errors when cumulating cell sizes
        //
        // if resolution=300.00dpi, grid is 2.00mm --> 23.62px
        //
        // if value is stored as integer (24px) then
        //  unit        2mm     4mm     6mm     8mm     10mm    12mm
        //  pixels     24px    48px    72px    96px    120px   144px
        //
        //  expected pixel value:
        //             24px    47px    71px    94px    118px   142px
        QPointF offsetPx{QPointF()};
        QPointF spacingPx{QPointF()};
        qreal cellSizePx{0};
        qreal cellSpacingPx{0};
    };

public:
    KisGridConfig()
        : m_showGrid(false),
          m_snapToGrid(false),
          m_spacing(QPointF(16,16)),
          m_spacingUnit("px"),
          m_xSpacingActive(true),
          m_ySpacingActive(true),
          m_offsetActive(false),
          m_offsetAspectLocked(true),
          m_spacingAspectLocked(true),
          m_angleLeft(45),
          m_angleRight(45),
          m_angleAspectLocked(true),
          m_angleLeftActive(true),
          m_angleRightActive(true),
          m_cellSpacing(30),
          m_cellSpacingUnit("px"),
          m_cellSize(30),
          m_cellSizeUnit("px"),
          m_gridType(GRID_RECTANGULAR),
          m_subdivision(2),
          m_offset(QPointF(0, 0)),
          m_offsetUnit("px"),
          m_lineTypeMain(LINE_SOLID),
          m_lineTypeSubdivision(LINE_DOTTED),
          m_lineTypeIsoVertical(LINE_DASHED),
          m_colorMain(200, 200, 200, 200),
          m_colorSubdivision(200, 200, 200, 150),
          m_colorIsoVertical(200, 200, 200, 100),
          m_penMain(QPen()),
          m_penSubdivision(QPen()),
          m_penVertical(QPen()),
          m_unitPx(KoUnit::fromSymbol("px")),
          m_massUpdate(false),
          m_document(0) // by default no document
    {
        loadStaticData();
        m_penMain.setWidth(0);
        m_penSubdivision.setWidth(0);
        m_penVertical.setWidth(0);
    }

    bool operator==(const KisGridConfig &rhs) const {
        return
            m_showGrid == rhs.m_showGrid &&
            m_snapToGrid == rhs.m_snapToGrid &&
            m_spacing == rhs.m_spacing &&
            m_spacingUnit == rhs.m_spacingUnit &&
            m_xSpacingActive == rhs.m_xSpacingActive &&
            m_ySpacingActive == rhs.m_ySpacingActive &&
            m_offsetActive == rhs.m_offsetActive &&
            m_offset == rhs.m_offset &&
            m_offsetUnit == rhs.m_offsetUnit &&
            m_offsetAspectLocked == rhs.m_offsetAspectLocked &&
            m_spacingAspectLocked == rhs.m_spacingAspectLocked &&
            m_angleRight == rhs.m_angleRight &&
            m_angleLeft == rhs.m_angleLeft &&
            m_angleAspectLocked == rhs.m_angleAspectLocked &&
            m_angleLeftActive == rhs.m_angleLeftActive &&
            m_angleRightActive == rhs.m_angleRightActive &&
            m_gridType == rhs.m_gridType &&
            m_cellSpacing == rhs.m_cellSpacing &&
            m_cellSpacingUnit == rhs.m_cellSpacingUnit &&
            m_cellSize == rhs.m_cellSize &&
            m_cellSizeUnit == rhs.m_cellSizeUnit &&
            m_subdivision == rhs.m_subdivision &&
            m_lineTypeMain == rhs.m_lineTypeMain &&
            m_lineTypeSubdivision == rhs.m_lineTypeSubdivision &&
            m_lineTypeIsoVertical == rhs.m_lineTypeIsoVertical &&
            m_colorMain == rhs.m_colorMain &&
            m_colorSubdivision == rhs.m_colorSubdivision &&
            m_colorIsoVertical == rhs.m_colorIsoVertical;
    }

    bool showGrid() const {
        return m_showGrid;
    }
    void setShowGrid(bool value) {
        m_showGrid = value;
    }

    bool snapToGrid() const {
        return m_snapToGrid;
    }
    void setSnapToGrid(bool value) {
        m_snapToGrid = value;
    }

    bool offsetActive() const {
        return m_offsetActive;
    }
    void setOffsetActive(bool value) {
        m_offsetActive = value;
    }

    qreal offsetMaxX() {
        if (m_gridType == GRID_RECTANGULAR) {
            return convertFromUnitToUnit(m_spacing.x() * m_subdivision, m_spacingUnit, m_offsetUnit);
        } else if (m_gridType == GRID_ISOMETRIC_LEGACY) {
            // value is arbitrary original (legacy) value
            return convertFromUnitToUnit(500, "px", m_cellSpacingUnit);
        } else {
            // (m_gridType == GRID_ISOMETRIC)
            return convertFromUnitToUnit(m_trigoCache.correctedAngleLeftCellSize * m_subdivision, m_cellSizeUnit, m_offsetUnit);
        }
    }

    qreal offsetMinX() {
        return -offsetMaxX();
    }

    qreal offsetMaxY() {
        if (m_gridType == GRID_RECTANGULAR) {
            return convertFromUnitToUnit(m_spacing.y() * m_subdivision, m_spacingUnit, m_offsetUnit);
        } else if (m_gridType == GRID_ISOMETRIC_LEGACY) {
            // value is arbitrary original (legacy) value
            return convertFromUnitToUnit(500, "px", m_cellSpacingUnit);
        } else {
            // (m_gridType == GRID_ISOMETRIC)
            return convertFromUnitToUnit(m_trigoCache.correctedAngleRightCellSize * m_subdivision, m_cellSizeUnit, m_offsetUnit);
        }
    }

    qreal offsetMinY() {
        return -offsetMaxY();
    }

    QPointF offsetPx() const {
        return m_trigoCache.offsetPx;
    }
    QPointF offset() const {
        return m_offset;
    }
    void setOffset(const QPointF &value) {
        m_offset = QPointF(qBound(offsetMinX(), value.x(), offsetMaxX()),
                           qBound(offsetMinY(), value.y(), offsetMaxY())
                           );
        updateCache();
    }

    QString offsetUnit() const {
        return m_offsetUnit;
    }
    void setOffsetUnit(const QString unit) {
        m_offset = QPointF(convertFromUnitToUnit(m_offset.x(), m_offsetUnit, unit),
                           convertFromUnitToUnit(m_offset.y(), m_offsetUnit, unit));
        m_offsetUnit = unit;
        updateCacheOnePixelOffset();
        updateCache();
    }

    qreal offsetOnePixelToUnit() const {
        return m_trigoCache.offsetOnePixelToUnit;
    }

    QPointF spacingPx() const {
        return m_trigoCache.spacingPx;
    }
    QPointF spacing() const {
        return m_spacing;
    }
    void setSpacing(const QPointF &value) {
        qreal const mini = qMax(0.01, m_trigoCache.spacingOnePixelToUnit);
        qreal const maxi = 1000 * m_trigoCache.spacingOnePixelToUnit;
        m_spacing = QPointF(qBound(mini, value.x(), maxi),
                            qBound(mini, value.y(), maxi)
                            );
        updateCache();
    }

    QString spacingUnit() const {
        return m_spacingUnit;
    }
    void setSpacingUnit(const QString unit) {
        m_spacing = QPointF(convertFromUnitToUnit(m_spacing.x(), m_spacingUnit, unit),
                            convertFromUnitToUnit(m_spacing.y(), m_spacingUnit, unit));
        m_spacingUnit = unit;
        updateCacheOnePixelSpacing();
        updateCache();
    }

    qreal spacingOnePixelToUnit() const {
        return m_trigoCache.spacingOnePixelToUnit;
    }

    bool xSpacingActive() const {
        return m_xSpacingActive;
    }
    void setXSpacingActive(bool value) {
        m_xSpacingActive = value;
    }

    bool ySpacingActive() const {
        return m_ySpacingActive;
    }
    void setYSpacingActive(bool value) {
        m_ySpacingActive = value;
    }

    int subdivision() const {
        return m_subdivision;
    }
    void setSubdivision(int value) {
        m_subdivision = value;
    }

    qreal angleLeft() const {
        return m_angleLeft;
    }
    void setAngleLeft(qreal angle) {
        m_angleLeft = angle;
        updateCache();
    }

    qreal angleRight() const {
        return m_angleRight;
    }

    void setAngleRight(qreal angle) {
        m_angleRight = angle;
        updateCache();
    }

    bool angleLeftActive() const {
        return m_angleLeftActive;
    }

    void setAngleLeftActive(bool value) {
        m_angleLeftActive = value;
    }

    bool angleRightActive() const {
        return m_angleRightActive;
    }

    void setAngleRightActive(bool value) {
        m_angleRightActive = value;
    }

    qreal cellSpacingPx() const {
        return m_trigoCache.cellSpacingPx;
    }
    qreal cellSpacing() const {
        return m_cellSpacing;
    }
    void setCellSpacing(qreal spacing) {
        m_cellSpacing = qBound(qMax(0.01, m_trigoCache.cellSpacingOnePixelToUnit), spacing, 1000 * m_trigoCache.cellSpacingOnePixelToUnit);
        updateCache();
    }

    QString cellSpacingUnit() const {
        return m_cellSpacingUnit;
    }
    void setCellSpacingUnit(QString unit) {
        m_cellSpacing = convertFromUnitToUnit(m_cellSpacing, m_cellSpacingUnit, unit);
        m_cellSpacingUnit = unit;
        updateCacheOnePixelCellSpacing();
        updateCache();
    }

    qreal cellSpacingOnePixelToUnit() const {
        return m_trigoCache.cellSpacingOnePixelToUnit;
    }


    qreal cellSizePx() const {
        return m_trigoCache.cellSizePx;
    }
    qreal cellSize() const {
        return m_cellSize;
    }
    void setCellSize(qreal spacing) {
        m_cellSize = qBound(qMax(0.01, m_trigoCache.cellSizeOnePixelToUnit), spacing, 1000 * m_trigoCache.cellSizeOnePixelToUnit);
        updateCache();
    }

    QString cellSizeUnit() const {
        return m_cellSizeUnit;
    }
    void setCellSizeUnit(QString unit) {
        m_cellSize = convertFromUnitToUnit(m_cellSize, m_cellSizeUnit, unit);
        m_cellSizeUnit = unit;
        updateCacheOnePixelCellSize();
        updateCache();
    }

    qreal cellSizeOnePixelToUnit() const {
        return m_trigoCache.cellSizeOnePixelToUnit;
    }

    GridType gridType() const {
        return m_gridType;
    }
    void setGridType(GridType type) {
        m_gridType = type;
        updateCache();
    }

    bool offsetAspectLocked() const {
        return m_offsetAspectLocked;
    }
    void setOffsetAspectLocked(bool value) {
        m_offsetAspectLocked = value;
    }

    bool spacingAspectLocked() const {
        return m_spacingAspectLocked;
    }
    void setSpacingAspectLocked(bool value) {
        m_spacingAspectLocked = value;
    }

    bool angleAspectLocked() const {
        return m_angleAspectLocked;
    }
    void setAngleAspectLocked(bool value) {
        m_angleAspectLocked = value;
    }

    LineTypeInternal lineTypeMain() const {
        return m_lineTypeMain;
    }
    void setLineTypeMain(LineTypeInternal value) {
        m_lineTypeMain = value;
        updatePenStyle(&m_penMain, m_colorMain, m_lineTypeMain);
    }

    LineTypeInternal lineTypeSubdivision() const {
        return m_lineTypeSubdivision;
    }

    void setLineTypeSubdivision(LineTypeInternal value) {
        m_lineTypeSubdivision = value;
        updatePenStyle(&m_penSubdivision, m_colorSubdivision, m_lineTypeSubdivision);
    }

    LineTypeInternal lineTypeVertical() const {
        return m_lineTypeIsoVertical;
    }

    void setLineTypeVertical(LineTypeInternal value) {
        m_lineTypeIsoVertical= value;
        updatePenStyle(&m_penVertical, m_colorIsoVertical, m_lineTypeIsoVertical);
        updateCache();
    }

    QColor colorMain() const {
        return m_colorMain;
    }
    void setColorMain(const QColor &value) {
        m_colorMain = value;
        updatePenStyle(&m_penMain, m_colorMain, m_lineTypeMain);
    }

    QColor colorSubdivision() const {
        return m_colorSubdivision;
    }
    void setColorSubdivision(const QColor &value) {
        m_colorSubdivision = value;
        updatePenStyle(&m_penSubdivision, m_colorSubdivision, m_lineTypeSubdivision);
    }

    QColor colorVertical() const {
        return m_colorIsoVertical;
    }
    void setColorVertical(const QColor &value) {
        m_colorIsoVertical = value;
        updatePenStyle(&m_penVertical, m_colorIsoVertical, m_lineTypeIsoVertical);
    }

    QPen penMain() const {
        return m_penMain;
    }

    QPen penSubdivision() const {
        return m_penSubdivision;
    }

    QPen penVertical() const {
        return m_penVertical;
    }

    TrigoCache trigoCache() const {
        return m_trigoCache;
    }

    void loadStaticData();
    void saveStaticData() const;

    QDomElement saveDynamicDataToXml(QDomDocument& doc, const QString &tag) const;
    bool loadDynamicDataFromXml(const QDomElement &parent);

    static const KisGridConfig& defaultGrid();

    bool isDefault() const {
        return *this == defaultGrid();
    }

    /// Transform the grids using the given \p transform. Please note that \p transform
    /// should be in 'image' coordinate system.
    /// Used with image-wide transformations.
    void transform(const QTransform &transform);

    qreal convertFromUnitToPx(qreal value, const QString fromUnit) const;
    qreal convertFromUnitToUnit(qreal value, const QString fromUnit, const QString toUnit) const;

    void setMassUpdate(const bool mode) {
        if (m_massUpdate == mode) {
            return;
        }
        m_massUpdate = mode;
        if (!m_massUpdate) {
            updateCache();
        }
    }

private:
    friend class KisDocument;

    // only a document can declare itself as owner of the grid
    void setDocument(KisDocument *document);
    // document must update grid is resolution has been modified; then need to call updateCache()
    void updateCache();
    void updateCacheOnePixelCellSpacing();
    void updateCacheOnePixelCellSize();
    void updateCacheOnePixelSpacing();
    void updateCacheOnePixelOffset();

private:
    void updatePenStyle(QPen *pen, QColor color, LineTypeInternal type);

private:
    // Dynamic data. Stored in KisDocument.

    bool m_showGrid;
    bool m_snapToGrid;
    QPointF m_spacing;
    QString m_spacingUnit;
    bool m_xSpacingActive;
    bool m_ySpacingActive;
    bool m_offsetActive;
    bool m_offsetAspectLocked;
    bool m_spacingAspectLocked;
    qreal m_angleLeft;
    qreal m_angleRight;
    bool m_angleAspectLocked;
    bool m_angleLeftActive;
    bool m_angleRightActive;
    qreal m_cellSpacing;
    QString m_cellSpacingUnit;
    qreal m_cellSize;
    QString m_cellSizeUnit;

    GridType m_gridType;
    int m_subdivision;

    QPointF m_offset;
    QString m_offsetUnit;

    // Static data. Stored in the Krita config.

    LineTypeInternal m_lineTypeMain;
    LineTypeInternal m_lineTypeSubdivision;
    LineTypeInternal m_lineTypeIsoVertical;

    QColor m_colorMain;
    QColor m_colorSubdivision;
    QColor m_colorIsoVertical;

    QPen m_penMain;
    QPen m_penSubdivision;
    QPen m_penVertical;

    TrigoCache m_trigoCache;

    KoUnit m_unitPx;

    bool m_massUpdate;

    // document linked to grid; used for conversion related to resolution (mm <--> px for example)
    // note: if no document is provided, active document if any will be used
    //       if really there's no document, then conversion will consider 1 unit = 1 px as resolution is unknow
    KisDocument *m_document;
};

Q_DECLARE_METATYPE(KisGridConfig)

#endif /* __KIS_GRID_CONFIG_H */
