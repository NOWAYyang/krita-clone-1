/*
 * SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef VISUAL_LENGTH_WIDGET_H
#define VISUAL_LENGTH_WIDGET_H

#include <QWidget>

class VisualLengthWidget : public QWidget
{
Q_OBJECT
public:
    VisualLengthWidget(QWidget* parent);
    ~VisualLengthWidget() override;

    void setLength(const qreal valuePx, const qreal valueIn);
    void setZoom(const qreal value);
    void setZoomMappingPrint(const bool value);

Q_SIGNALS:
    void lengthUpdate(const int length);

protected:
    /// reimplemented
    void paintEvent(QPaintEvent* event) override;
    void wheelEvent(QWheelEvent *event) override;

private:
    void paintRuler(QPainter &painter, const QRectF rect, const qreal scale);
    qreal lengthPx{0};
    qreal lengthIn{0};
    qreal zoom{1.0};
    bool zoomMappingPrint{false};
};


#endif // VISUAL_LENGTH_WIDGET_H
