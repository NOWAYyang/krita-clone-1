/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef UNITCONVERTER_DOCKER_WIDGET_H
#define UNITCONVERTER_DOCKER_WIDGET_H

#include <QWidget>
#include <QScopedPointer>

#include <KoZoomMode.h>


namespace Ui {
class UnitConverterDockerWidget;
}

class UnitConverterDockerWidget : public QWidget
{
    Q_OBJECT

public:
    explicit UnitConverterDockerWidget(QWidget *parent = 0);
    ~UnitConverterDockerWidget() override;

public Q_SLOTS:
    void updateUI();
    void updateUIZoomValue(const KoZoomMode::Mode mode, const qreal zoom);
    void updateUIZoomMappingMode(const bool status);

private Q_SLOTS:
    void slotDocumentAsUnitChanged(const int index);
    void slotLengthFromUnitChanged(const int index);
    void slotLengthToUnitChanged(const int index);
    void slotAngleFromUnitChanged(const int index);
    void slotAngleToUnitChanged(const int index);

    void slotExpandDocProperties();
    void slotExpandConvertLength();
    void slotExpandConvertAngle();

    void updateDocument();
    void updateMeasureLengthTo();
    void updateMeasureAngleTo();

    void slotAngleUpdate(const int angleValue);
    void slotLengthUpdate(const int lengthValue);

private:
    qreal convertFromUnitToUnit(int dim, qreal value, const QString fromUnit, const QString toUnit) const;

    void loadDefaultValue();
    void saveDefaultValue();

    void expandDocProperties(const bool visible);
    void expandConvertLength(const bool visible);
    void expandConvertAngle(const bool visible);

private:
    QScopedPointer<Ui::UnitConverterDockerWidget> ui;

    struct Private;
    const QScopedPointer<Private> m_d;
};

#endif // UNITCONVERTER_DOCKER_WIDGET_H
