/*
 * SPDX-FileCopyrightText: 2022 Alvin Wong <alvin@alvinhc.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "VisualLengthWidget.h"

#include <QPainter>
#include <QPaintEvent>

#define RULER_HEIGHT 4.0
#define RULER_TICK_BIG 10.0
#define RULER_TICK_MEDIUM 5.0
#define RULER_TICK_SMALL 1.5
#define RULER_TICK_MINSPACE 4

VisualLengthWidget::VisualLengthWidget(QWidget* parent)
  : QWidget(parent)
{
}

VisualLengthWidget::~VisualLengthWidget()
{
}

void VisualLengthWidget::setLength(const qreal valuePx, const qreal valueIn)
{
    if (lengthPx != valuePx || lengthIn != valueIn) {
        lengthPx = valuePx;
        lengthIn = valueIn;
        update();
    }
}

void VisualLengthWidget::setZoom(const qreal value)
{
    if (zoom != value) {
        zoom = value;
        update();
    }
}

void VisualLengthWidget::setZoomMappingPrint(const bool value)
{
    if (zoomMappingPrint != value) {
        zoomMappingPrint = value;
        update();
    }
}


void VisualLengthWidget::paintRuler(QPainter &painter, const QRectF rect, const qreal scale)
{
    QRectF realRect(rect);

    if (scale != 0) {
        realRect.setWidth(rect.width() * scale);
    }

    QRectF tooLargeRect(devicePixelRatioF() * painter.viewport().width(), realRect.top(), 0, realRect.height());

    // draw ruler base
    painter.fillRect(realRect, painter.brush());
    // draw begin tick
    painter.drawLine(QPointF(realRect.left(), realRect.top() - RULER_TICK_BIG), QPointF(realRect.left(), realRect.bottom() - 1));
    // draw end tick
    painter.drawLine(QPointF(realRect.right(), realRect.top() - RULER_TICK_BIG), QPointF(realRect.right(), realRect.bottom() - 1));

    // draw intermediary mid ticks (half size)
    qreal tickStep = realRect.width()/10;
    qreal tickX = tickStep;
    bool allowTooLargeRectUpdate = true;
    if (tickX >= RULER_TICK_MINSPACE) {
        for (int tickNumber = 1; tickNumber < 10; tickNumber++) {
            if (tickNumber == 5) {
                painter.drawLine(QPointF(tickX, realRect.top() - RULER_TICK_MEDIUM), QPointF(tickX, realRect.bottom() - 1));
            } else {
                painter.drawLine(QPointF(tickX, realRect.top() - RULER_TICK_SMALL), QPointF(tickX, realRect.bottom() - 1));
            }

            if (allowTooLargeRectUpdate && (tickX + tickStep) > tooLargeRect.right()) {
                tooLargeRect.setLeft(tickX);
                allowTooLargeRectUpdate = false;
            }

            tickX += tickStep;
        }
    } else {
        tickX = realRect.width()/2;
        if (tickX >= RULER_TICK_MINSPACE) {
            painter.drawLine(QPointF(tickX, realRect.top() - RULER_TICK_MEDIUM), QPointF(tickX, realRect.bottom() - 1));
        }
    }

    if (realRect.width() > tooLargeRect.right()) {
        painter.eraseRect(tooLargeRect);
        painter.fillRect(tooLargeRect, QBrush(painter.brush().color(), Qt::Dense6Pattern));
    }
}

void VisualLengthWidget::paintEvent(QPaintEvent* event)
{
    QColor ruleColor(palette().color(foregroundRole()));
    QPen pen(ruleColor, 1.5);
    QBrush brush(ruleColor);
    QRectF ruleRect(0.0, (height()/2 - RULER_HEIGHT), lengthPx, RULER_HEIGHT);

    QPainter painter(this);
    qreal dpr = 1/devicePixelRatioF();
    qreal scaled = zoom;

    if (zoomMappingPrint) {
        if (lengthPx != 0) {
            // scaled takes in account zoom level + mapping mode + QT_ZOOM_FACTOR
            // (at 100%, one inch is one inch on screen)
            scaled = devicePixelRatioF() * zoom * (lengthIn * physicalDpiX()) / lengthPx;
        }
    }

    painter.setRenderHints(QPainter::Antialiasing, true);
    painter.setPen(pen);
    painter.setBrush(brush);
    // we want to have 1pixel to be on pixel on screen, whatever the QT_ZOOM_FACTOR is
    painter.scale(dpr, dpr);

    // screen size
    paintRuler(painter, ruleRect, 1.0);
    // scaled size (match current zoom)
    painter.translate(0, height());
    painter.scale(1.0, -1.0);
    paintRuler(painter, ruleRect, scaled);
}

void VisualLengthWidget::wheelEvent(QWheelEvent *event)
{
    int lengthFactor = 1;
    if (event->angleDelta().y() < 0) {
        lengthFactor = -1;
    }

    if (event->modifiers() && Qt::ControlModifier == Qt::ControlModifier) {
        lengthFactor = lengthFactor * 10;
    }

    Q_EMIT lengthUpdate(lengthFactor);
}
