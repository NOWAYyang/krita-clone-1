/*
 * SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef VISUAL_ANGLE_WIDGET_H
#define VISUAL_ANGLE_WIDGET_H

#include "kritawidgets_export.h"

#include <QWidget>

class KRITAWIDGETS_EXPORT VisualAngleWidget : public QWidget
{
Q_OBJECT
public:
    VisualAngleWidget(QWidget* parent);
    ~VisualAngleWidget() override;

    // angle is provided in degrees
    void setAngle(const qreal value);

protected:
    /// reimplemented
    void paintEvent(QPaintEvent* event) override;

private:
    qreal angle{0};
};


#endif // VISUAL_ANGLE_WIDGET_H
