/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#include "GridConfig.h"

#include <QDomDocument>
#include <QDomElement>

#include "kis_grid_config.h"

struct GridConfig::Private {
    Private() {}
    KisGridConfig *gridConfig;
};

GridConfig::GridConfig(KisGridConfig *gridConfig)
    : QObject(0)
    , d(new Private)
{
    d->gridConfig = gridConfig;
}

GridConfig::GridConfig(QObject *parent)
    : QObject(parent)
    , d(new Private)
{
    d->gridConfig = new KisGridConfig();
}

GridConfig::~GridConfig()
{
    delete d;
}

bool GridConfig::operator==(const GridConfig &other) const
{
    return (d->gridConfig == other.d->gridConfig);
}

bool GridConfig::operator!=(const GridConfig &other) const
{
    return !(operator==(other));
}


bool GridConfig::visible() const
{
    return d->gridConfig->showGrid();
}

void GridConfig::setVisible(bool visible)
{
    d->gridConfig->setShowGrid(visible);
}

bool GridConfig::snap() const
{
    return d->gridConfig->showGrid();
}

void GridConfig::setSnap(bool snap)
{
    d->gridConfig->setSnapToGrid(snap);
}

QPoint GridConfig::offset() const
{
    return d->gridConfig->offset();
}

void GridConfig::setOffset(QPoint offset)
{
    d->gridConfig->setOffset(offset);
}

QPoint GridConfig::spacing() const
{
    return d->gridConfig->spacing();
}

void GridConfig::setSpacing(QPoint spacing)
{
    d->gridConfig->setSpacing(spacing);
}

int GridConfig::subdivision() const
{
    return d->gridConfig->subdivision();
}

void GridConfig::setSubdivision(int subdivision)
{
    d->gridConfig->setSubdivision(subdivision);
}

qreal GridConfig::angleLeft() const
{
    return d->gridConfig->angleLeft();
}

void GridConfig::setAngleLeft(qreal angleLeft)
{
    d->gridConfig->setAngleLeft(angleLeft);
}

qreal GridConfig::angleRight() const
{
    return d->gridConfig->angleRight();
}

void GridConfig::setAngleRight(qreal angleRight)
{
    d->gridConfig->setAngleRight(angleRight);
}

int GridConfig::cellSpacing() const
{
    return d->gridConfig->cellSpacing();
}

void GridConfig::setCellSpacing(int cellSpacing)
{
    d->gridConfig->setCellSpacing(cellSpacing);
}

QString GridConfig::type() const
{
    KisGridConfig::GridType type = d->gridConfig->gridType();
    if(type == KisGridConfig::GridType::GRID_ISOMETRIC) {
        return "isometric";
    }
    return "rectangular";
}

void GridConfig::setType(const QString &gridType)
{
    if(gridType == "isometric") {
        d->gridConfig->setGridType(KisGridConfig::GridType::GRID_ISOMETRIC);
    }
    else {
        d->gridConfig->setGridType(KisGridConfig::GridType::GRID_RECTANGULAR);
    }
}

bool GridConfig::offsetAspectLocked() const
{
    return d->gridConfig->offsetAspectLocked();
}

void GridConfig::setOffsetAspectLocked(bool offsetAspectLocked)
{
    d->gridConfig->setOffsetAspectLocked(offsetAspectLocked);
}

bool GridConfig::spacingAspectLocked() const
{
    return d->gridConfig->spacingAspectLocked();
}

void GridConfig::setSpacingAspectLocked(bool spacingAspectLocked)
{
    d->gridConfig->setSpacingAspectLocked(spacingAspectLocked);
}

QString GridConfig::lineTypeMain() const
{
    KisGridConfig::LineTypeInternal type = d->gridConfig->lineTypeMain();
    if(type == KisGridConfig::LineTypeInternal::LINE_DASHED) {
        return "dashed";
    }
    else if(type == KisGridConfig::LineTypeInternal::LINE_DOTTED) {
        return "dotted";
    }
    return "solid";
}

void GridConfig::setLineTypeMain(const QString &lineType)
{
    if(lineType == "dashed") {
        d->gridConfig->setLineTypeMain(KisGridConfig::LineTypeInternal::LINE_DASHED);
    }
    else if(lineType == "dotted") {
        d->gridConfig->setLineTypeMain(KisGridConfig::LineTypeInternal::LINE_DOTTED);
    }
    else {
        d->gridConfig->setLineTypeMain(KisGridConfig::LineTypeInternal::LINE_SOLID);
    }
}

QString GridConfig::lineTypeSubdivision() const
{
    KisGridConfig::LineTypeInternal type = d->gridConfig->lineTypeSubdivision();
    if(type == KisGridConfig::LineTypeInternal::LINE_DASHED) {
        return "dashed";
    }
    else if(type == KisGridConfig::LineTypeInternal::LINE_DOTTED) {
        return "dotted";
    }
    return "solid";
}

void GridConfig::setLineTypeSubdivision(const QString &lineType)
{
    if(lineType == "dashed") {
        d->gridConfig->setLineTypeSubdivision(KisGridConfig::LineTypeInternal::LINE_DASHED);
    }
    else if(lineType == "dotted") {
        d->gridConfig->setLineTypeSubdivision(KisGridConfig::LineTypeInternal::LINE_DOTTED);
    }
    else {
        d->gridConfig->setLineTypeSubdivision(KisGridConfig::LineTypeInternal::LINE_SOLID);
    }
}

QColor GridConfig::colorMain() const
{
    return d->gridConfig->colorMain();
}

void GridConfig::setColorMain(QColor colorMain)
{
    d->gridConfig->setColorMain(colorMain);
}

QColor GridConfig::colorSubdivision() const
{
    return d->gridConfig->colorSubdivision();
}

void GridConfig::setColorSubdivision(QColor colorSubdivision)
{
    d->gridConfig->setColorSubdivision(colorSubdivision);
}

bool GridConfig::fromXml(const QString &xmlContent) const
{
    QDomDocument doc = QDomDocument();
    QString errorMsg {""};
    int errorLine {0}, errorColumn {0};

    if(doc.setContent(xmlContent, &errorMsg, &errorLine, &errorColumn)) {

        return d->gridConfig->loadDynamicDataFromXml(doc.documentElement());
    }

    return false;
}

QString GridConfig::toXml() const
{
    QDomDocument doc = QDomDocument();
    QDomElement elt = d->gridConfig->saveDynamicDataToXml(doc, "grid");
    doc.appendChild(elt);
    return doc.toString(2);
}


KisGridConfig GridConfig::gridConfig() const
{
    return *d->gridConfig;
}


