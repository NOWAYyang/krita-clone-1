/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#ifndef LIBKIS_GRIDCONFIG_H
#define LIBKIS_GRIDCONFIG_H

#include <QObject>
#include "kis_grid_config.h"

#include "kritalibkis_export.h"
#include "libkis.h"

/**
 * The GridConfig class encapsulates a Krita Guides configuration.
 *
 */
class KRITALIBKIS_EXPORT GridConfig : public QObject
{
    Q_OBJECT

public:
    GridConfig(KisGridConfig *guidesConfig);

    /**
     * Create a new, empty GridConfig.
     */
    explicit GridConfig(QObject *parent = 0);
    ~GridConfig() override;

    bool operator==(const GridConfig &other) const;
    bool operator!=(const GridConfig &other) const;

public Q_SLOTS:

    /**
     * @brief Returns grid visibility for document.
     * @return If grid is visible, return True.
     */
    bool visible() const;

    /**
     * @brief Set grid visibility for document.
     * @param snap Set to True to get grid visible.
     */
    void setVisible(bool visible);

    /**
     * @brief Returns snap to grid status for document.
     * @return If snap to grid is active on document, return True.
     */
    bool snap() const;

    /**
     * @brief Activate or deactivate snap to grid for document
     * @param snap Set to True to activate snap to grid.
     */
    void setSnap(bool snap);

    /**
     * @brief Returns grid offset (in pixels, from origin) for document.
     * @return A QPoint that define X and Y offset.
     */
    QPoint offset() const;

    /**
     * @brief Define grid offset (in pixels, from origin) for document.
     * @param offset A QPoint that define X and Y offset.
     */
    void setOffset(QPoint offset);

    /**
     * @brief Returns grid spacing (in pixels) for document.
     * Spacing value is used for grid type "rectangular".
     * @return A QPoint that define X and Y spacing.
     */
    QPoint spacing() const;

    /**
     * @brief Set grid spacing (in pixels) for document.
     * Spacing value is used for grid type "rectangular".
     * @param spacing A QPoint that define X and Y spacing.
     */
    void setSpacing(QPoint spacing);

    /**
     * @brief Returns number of grid subdivision for document.
     * Subdivision value is used for grid type "rectangular".
     * @return A positive integer value, starting from 1
     */
    int subdivision() const;

    /**
     * @brief Set number of grid subdivision for document.
     * Subdivision value is used for grid type "rectangular".
     * @param subdivision A positive integer value, starting from 1
     */
    void setSubdivision(int subdivision);

    /**
     * @brief Returns left angle (in degrees) of isometric grid for document.
     * AngleLeft value is used for grid type "isometric".
     * @return A positive decimal value, in range [0.00 - 89.00]
     */
    qreal angleLeft() const;

    /**
     * @brief Set left angle (in degrees) of isometric grid for document.
     * AngleLeft value is used for grid type "isometric".
     * @param angleLeft A positive decimal value, in range [0.00 - 89.00]
     */
    void setAngleLeft(qreal angleLeft);

    /**
     * @brief Returns right angle (in degrees) of isometric grid for document.
     * AngleRight value is used for grid type "isometric".
     * @return A positive decimal value, in range [0.00 - 89.00]
     */
    qreal angleRight() const;

    /**
     * @brief Set right angle (in degrees) of isometric grid for document.
     * AngleRight value is used for grid type "isometric".
     * @param angleRight A positive decimal value, in range [0.00 - 89.00]
     */
    void setAngleRight(qreal angleRight);

    /**
     * @brief Returns grid cell spacing (in pixels) for document.
     * Cell spacing value is used for grid type "isometric".
     * @return A positive integer value, minimum value is 10
     */
    int cellSpacing() const;

    /**
     * @brief Set grid cell spacing (in pixels) for document.
     * Cell spacing value is used for grid type "isometric".
     * @param cellSpacing A QPoint that define X and Y spacing.
     */
    void setCellSpacing(int cellSpacing);

    /**
     * @brief Returns current grid type applied for document.
     * @return The grid type can be:
     * - "rectangular"
     * - "isometric"
     */
    QString type() const;

    /**
     * @brief Set current grid type applied for document.
     * @param gridType The grid type can be:
     * - "rectangular"
     * - "isometric"
     */
    void setType(const QString &gridType);

    /**
     * @brief Returns status of "Aspect locked" property for offset values
     * (X and Y values are linked to keep ratio)
     * @return If locked, return True.
     */
    bool offsetAspectLocked() const;

    /**
     * @brief Set status of "Aspect locked" property for offset values
     * (X and Y values are linked to keep ratio)
     * @param offsetAspectLocked Set to True lock aspect.
     */
    void setOffsetAspectLocked(bool offsetAspectLocked);

    /**
     * @brief Returns status of "Aspect locked" property for spacing values
     * (mean, X and Y values are linked to keep ratio)
     * SpacingAspectLocked value is used for grid type "rectangular".
     * @return If locked, return True.
     */
    bool spacingAspectLocked() const;

    /**
     * @brief Set status of "Aspect locked" property for spacing values
     * (X and Y values are linked to keep ratio)
     * SpacingAspectLocked value is used for grid type "rectangular".
     * @param spacingAspectLocked Set to True lock aspect.
     */
    void setSpacingAspectLocked(bool spacingAspectLocked);

    /**
     * @brief Returns grid main line type
     * @return The main line type for grid in current document
     * Can be:
     * - "solid"
     * - "dashed"
     * - "dotted"
     */
    QString lineTypeMain() const;

    /**
     * @brief Set grid main line type
     * @param lineType The main line type to apply for grid
     * Can be:
     * - "solid"
     * - "dashed"
     * - "dotted"
     */
    void setLineTypeMain(const QString &lineType);

    /**
     * @brief Returns grid subdivision line type
     * @return The subdivision line type for grid in current document
     * Can be:
     * - "solid"
     * - "dashed"
     * - "dotted"
     *
     * LineTypeSubdivision value is used for grid type "rectangular".
     */
    QString lineTypeSubdivision() const;

    /**
     * @brief Set grid subdivision line type
     * @param lineType The subdivision line type to apply for grid
     * Can be:
     * - "solid"
     * - "dashed"
     * - "dotted"
     *
     * LineTypeSubdivision value is used for grid type "rectangular".
     */
    void setLineTypeSubdivision(const QString &lineType);

    /**
     * @brief Returns grid main line color
     * @return The color for grid main line
     */
    QColor colorMain() const;

    /**
     * @brief Set grid main line color
     * @param color The color to apply for grid main line
     */
    void setColorMain(QColor colorMain);

    /**
     * @brief Returns grid subdivision line color
     * ColorSubdivision value is used for grid type "rectangular".
     * @return The color for grid subdivision line
     */
    QColor colorSubdivision() const;

    /**
     * @brief Set grid subdivision line color
     * ColorSubdivision value is used for grid type "rectangular".
     * @param color The color to apply for grid subdivision line
     */
    void setColorSubdivision(QColor colorSubdivision);

    /**
     * @brief Load grid definition from an XML document
     * @param xmlContent xml content provided as a string
     * @return True if xml content is valid and grid has been loaded, otherwise False
     */
    bool fromXml(const QString &xmlContent) const;

    /**
     * @brief Save grid definition as an XML document
     * @return A string with xml content
     */
    QString toXml() const;


private:
    friend class Document;

    KisGridConfig gridConfig() const;

private:
    struct Private;
    Private *d;

};

#endif // LIBKIS_GRIDCONFIG_H
