/*
 * SPDX-FileCopyrightText: 2022 Alvin Wong <alvin@alvinhc.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "VisualAngleWidget.h"

#include <QPainter>
#include <QPaintEvent>

#include <QDebug>

#define PEN_WIDTH_MAIN 1.5
#define PEN_WIDTH_TICK 1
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

    QPen pen(ruleColor, PEN_WIDTH_MAIN);
    QBrush brush(ruleColor2);
    QRectF circleRect(PEN_WIDTH_MAIN + MARGIN, PEN_WIDTH_MAIN + MARGIN, height() - 2 * (MARGIN + PEN_WIDTH_MAIN), height() - 2 * (MARGIN + PEN_WIDTH_MAIN));

    QPainter painter(this);

    painter.setRenderHints(QPainter::Antialiasing, true);
    painter.setPen(pen);
    painter.setBrush(brush);

    painter.drawEllipse(circleRect);

    brush.setColor(ruleColor);

    painter.setBrush(brush);
    painter.setPen(QPen(Qt::NoPen));
    painter.drawPie(circleRect, 0, qRound(16 * angle));

    qreal radius = circleRect.width()/2;

    painter.save();
    painter.setPen(pen);
    painter.translate(circleRect.center());
    painter.drawLine(0, 0, MARGIN + radius, 0);
    painter.rotate(-angle);
    painter.drawLine(0, 0, MARGIN + radius, 0);

    painter.rotate(angle);

    ruleColor2.setAlphaF(0.5);
    pen.setColor(ruleColor2);
    pen.setWidthF(PEN_WIDTH_TICK);

    painter.setPen(pen);
    qreal angleRotate = angle > 0 ? 15 : -15;
    qreal tickAngle = angleRotate;
    while (qAbs(tickAngle) < qAbs(angle)) {
        painter.rotate(-angleRotate);
        painter.drawLine(radius, 0, MARGIN + radius, 0);
        tickAngle += angleRotate;
    }
    painter.restore();

    pen.setStyle(Qt::DotLine);
    painter.setPen(pen);
    painter.drawLine(circleRect.left(), circleRect.center().y(), circleRect.right(), circleRect.center().y());
    painter.drawLine(circleRect.center().x(), circleRect.top(), circleRect.center().x(), circleRect.bottom());
}

void VisualAngleWidget::wheelEvent(QWheelEvent *event)
{
    int angleFactor = 1;
    if (event->angleDelta().y() < 0) {
        angleFactor = -1;
    }

    if (event->modifiers() && Qt::ControlModifier == Qt::ControlModifier) {
        angleFactor = angleFactor * 15;
    }

    Q_EMIT angleUpdate(angleFactor);
}
