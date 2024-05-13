/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#include "MirrorAxisConfig.h"

#include <QDomDocument>
#include <QDomElement>

#include "KisMirrorAxisConfig.h"


struct MirrorAxisConfig::Private {
    Private() {}
    KisMirrorAxisConfig *mirrorAxisConfig;
};

MirrorAxisConfig::MirrorAxisConfig(KisMirrorAxisConfig *mirrorAxisConfig)
    : QObject(0)
    , d(new Private)
{
    d->mirrorAxisConfig = mirrorAxisConfig;
}

MirrorAxisConfig::MirrorAxisConfig(QObject *parent)
    : QObject(parent)
    , d(new Private)
{
    d->mirrorAxisConfig = new KisMirrorAxisConfig();
}

MirrorAxisConfig::~MirrorAxisConfig()
{
    delete d;
}

bool MirrorAxisConfig::operator==(const MirrorAxisConfig &other) const
{
    return (d->mirrorAxisConfig == other.d->mirrorAxisConfig);
}

bool MirrorAxisConfig::operator!=(const MirrorAxisConfig &other) const
{
    return !(operator==(other));
}

bool MirrorAxisConfig::horizontal() const
{
    return d->mirrorAxisConfig->mirrorHorizontal();
}

void MirrorAxisConfig::setHorizontal(bool state)
{
    d->mirrorAxisConfig->setMirrorHorizontal(state);
}

bool MirrorAxisConfig::vertical() const
{
    return d->mirrorAxisConfig->mirrorVertical();
}

void MirrorAxisConfig::setVertical(bool state)
{
    d->mirrorAxisConfig->setMirrorVertical(state);
}

bool MirrorAxisConfig::horizontalLock() const
{
    return d->mirrorAxisConfig->lockHorizontal();
}

void MirrorAxisConfig::setHorizontalLock(bool state)
{
    d->mirrorAxisConfig->setLockHorizontal(state);
}


bool MirrorAxisConfig::verticalLock() const
{
    return d->mirrorAxisConfig->lockVertical();
}

void MirrorAxisConfig::setVerticalLock(bool state)
{
    d->mirrorAxisConfig->setLockVertical(state);
}

bool MirrorAxisConfig::verticalDecorationHidden() const
{
    return d->mirrorAxisConfig->hideVerticalDecoration();
}

void MirrorAxisConfig::setVerticalDecorationHidden(bool state)
{
    d->mirrorAxisConfig->setHideVerticalDecoration(state);
}

bool MirrorAxisConfig::horizontalDecorationHidden() const
{
    return d->mirrorAxisConfig->hideHorizontalDecoration();
}

void MirrorAxisConfig::setHorizontalDecorationHidden(bool state)
{
    d->mirrorAxisConfig->setHideHorizontalDecoration(state);
}

float MirrorAxisConfig::handleSize() const
{
    return d->mirrorAxisConfig->handleSize();
}

void MirrorAxisConfig::setHandleSize(float size)
{
    d->mirrorAxisConfig->setHandleSize(size);
}

float MirrorAxisConfig::horizontalHandlePosition() const
{
    return d->mirrorAxisConfig->horizontalHandlePosition();
}

void MirrorAxisConfig::setHorizontalHandlePosition(float position)
{
    d->mirrorAxisConfig->setHorizontalHandlePosition(position);
}

float MirrorAxisConfig::verticalHandlePosition() const
{
    return d->mirrorAxisConfig->verticalHandlePosition();
}

void MirrorAxisConfig::setVerticalHandlePosition(float position)
{
    d->mirrorAxisConfig->setVerticalHandlePosition(position);
}

float MirrorAxisConfig::horizontalAxisPosition() const
{
    QPointF position = d->mirrorAxisConfig->axisPosition();
    return position.x();
}

void MirrorAxisConfig::setHorizontalAxisPosition(float position)
{
    QPointF currentPosition = d->mirrorAxisConfig->axisPosition();
    currentPosition.setX(position);
    d->mirrorAxisConfig->setAxisPosition(currentPosition);
}

float MirrorAxisConfig::verticalAxisPosition() const
{
    QPointF position = d->mirrorAxisConfig->axisPosition();
    return position.y();
}

void MirrorAxisConfig::setVerticalAxisPosition(float position)
{
    QPointF currentPosition = d->mirrorAxisConfig->axisPosition();
    currentPosition.setY(position);
    d->mirrorAxisConfig->setAxisPosition(currentPosition);
}

bool MirrorAxisConfig::fromXml(const QString &xmlContent) const
{
    QDomDocument doc = QDomDocument();
    QString errorMsg {""};
    int errorLine {0}, errorColumn {0};

    if(doc.setContent(xmlContent, &errorMsg, &errorLine, &errorColumn)) {
        return d->mirrorAxisConfig->loadFromXml(doc.documentElement());
    }

    return false;
}

QString MirrorAxisConfig::toXml() const
{
    QDomDocument doc = QDomDocument();
    QDomElement elt = d->mirrorAxisConfig->saveToXml(doc, "MirrorAxis");
    doc.appendChild(elt);
    return doc.toString(2);
}

KisMirrorAxisConfig MirrorAxisConfig::mirrorAxisConfig() const
{
    return *d->mirrorAxisConfig;
}
