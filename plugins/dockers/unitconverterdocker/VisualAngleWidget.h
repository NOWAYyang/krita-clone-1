/*
 * SPDX-FileCopyrightText: 2024 Grum 999 <grum999@grum.fr>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef VISUAL_ANGLE_WIDGET_H
#define VISUAL_ANGLE_WIDGET_H

#include <QWidget>

class VisualAngleWidget : public QWidget
{
Q_OBJECT
public:
    VisualAngleWidget(QWidget* parent);
    ~VisualAngleWidget() override;

    // angle is provided in degrees
    void setAngle(const qreal value);

Q_SIGNALS:
    void angleUpdate(const int delta);

protected:
    /// reimplemented
    void paintEvent(QPaintEvent* event) override;
    void wheelEvent(QWheelEvent *event) override;

private:
    qreal angle{0};
};


#endif // VISUAL_ANGLE_WIDGET_H
