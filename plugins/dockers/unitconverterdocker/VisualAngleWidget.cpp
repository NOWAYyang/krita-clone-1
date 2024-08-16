/*
 * SPDX-FileCopyrightText: 2022 Alvin Wong <alvin@alvinhc.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "VisualAngleWidget.h"

#include <QPainter>
#include <QPaintEvent>

#include <QDebug>

#define PEN_WIDTH 1.5
#define MARGIN 4

VisualAngleWidget::VisualAngleWidget(QWidget* parent)
  : QWidget(parent)
{
}

VisualAngleWidget::~VisualAngleWidget()
{
}

void VisualAngleWidget::setAngle(const qreal value)
{
    if (angle != value) {
        angle = value;
        update();
    }
}

void VisualAngleWidget::paintEvent(QPaintEvent* event)
{
    QColor ruleColor(palette().color(foregroundRole()));
    QColor ruleColor2(ruleColor);
    ruleColor2.setAlphaF(0.25);

    QPen pen(ruleColor, PEN_WIDTH);
    QBrush brush(ruleColor2);
    QRectF circleRect(PEN_WIDTH + MARGIN, PEN_WIDTH + MARGIN, height() - 2 * (MARGIN + PEN_WIDTH), height() - 2 * (MARGIN + PEN_WIDTH));

    QPainter painter(this);

    painter.setRenderHints(QPainter::Antialiasing, true);
    painter.setPen(pen);
    painter.setBrush(brush);

    painter.drawEllipse(circleRect);

    brush.setColor(ruleColor);

    painter.setBrush(brush);
    painter.setPen(QPen(Qt::NoPen));
    painter.drawPie(circleRect, 0, qRound(16 * angle));

    painter.setPen(pen);
    painter.translate(circleRect.center());
    painter.drawLine(0, 0, MARGIN + circleRect.width()/2, 0);
    painter.rotate(-angle);
    painter.drawLine(0, 0, MARGIN + circleRect.width()/2, 0);
}

