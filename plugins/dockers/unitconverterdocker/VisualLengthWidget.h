/*
 * SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef VISUAL_LENGTH_WIDGET_H
#define VISUAL_LENGTH_WIDGET_H

#include "kritawidgets_export.h"

#include <QWidget>

class KRITAWIDGETS_EXPORT VisualLengthWidget : public QWidget
{
Q_OBJECT
public:
    VisualLengthWidget(QWidget* parent);
    ~VisualLengthWidget() override;

    void setLength(const qreal value);
    void setZoom(const qreal value);

protected:
    /// reimplemented
    void paintEvent(QPaintEvent* event) override;

private:
    void paintRuler(QPainter &painter, const QRectF rect, const qreal scale);
    qreal length{0};
    qreal zoom{1.0};
};


#endif // VISUAL_LENGTH_WIDGET_H
