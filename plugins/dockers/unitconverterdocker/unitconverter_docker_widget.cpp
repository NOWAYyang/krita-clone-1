/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "unitconverter_docker_widget.h"
#include "ui_unitconverter_docker_widget.h"

#include <ksharedconfig.h>
#include <kconfiggroup.h>

#include "KisPart.h"
#include "KisMainWindow.h"
#include "KisDocument.h"
#include "KisView.h"
#include "KoUnit.h"

#include "kis_double_parse_unit_spin_box.h"
#include "kis_document_aware_spin_box_unit_manager.h"
#include "kis_zoom_manager.h"

#include "VisualLengthWidget.h"
#include "VisualAngleWidget.h"

#include <QAction>
#include <QToolButton>
#include <QtMath>

struct UnitConverterDockerWidget::Private
{
    KisDocumentAwareSpinBoxUnitManager* unitManagerDocument;
    KisDocumentAwareSpinBoxUnitManager* unitManagerLengthFrom;
    KisDocumentAwareSpinBoxUnitManager* unitManagerLengthTo;
    KisDocumentAwareSpinBoxUnitManager* unitManagerAngleFrom;
    KisDocumentAwareSpinBoxUnitManager* unitManagerAngleTo;

    bool initialized{false};
};

UnitConverterDockerWidget::UnitConverterDockerWidget(QWidget *parent) :
    QWidget(parent),
    ui(new Ui::UnitConverterDockerWidget),
    m_d(new Private)
{
    m_d->unitManagerDocument = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerDocument->setUnitDimension(KisSpinBoxUnitManager::LENGTH);
    m_d->unitManagerDocument->setApparentUnitFromSymbol("px");

    m_d->unitManagerLengthFrom = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerLengthFrom->setUnitDimension(KisSpinBoxUnitManager::LENGTH);
    m_d->unitManagerLengthTo = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerLengthTo->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    m_d->unitManagerAngleFrom = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerAngleFrom->setUnitDimension(KisSpinBoxUnitManager::ANGLE);
    m_d->unitManagerAngleTo = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerAngleTo->setUnitDimension(KisSpinBoxUnitManager::ANGLE);

    ui->setupUi(this);

    connect(ui->tbExpandDocProperties, SIGNAL(clicked(bool)), this, SLOT(slotExpandDocProperties()));
    connect(ui->tbExpandConvertLength, SIGNAL(clicked(bool)), this, SLOT(slotExpandConvertLength()));
    connect(ui->tbExpandConvertAngle, SIGNAL(clicked(bool)), this, SLOT(slotExpandConvertAngle()));

    ui->documentSizeWidth->setUnitManager(m_d->unitManagerDocument);
    ui->documentSizeWidth->setDisplayUnit(false);
    ui->documentSizeWidth->setReturnUnit("px");

    ui->documentSizeHeight->setUnitManager(m_d->unitManagerDocument);
    ui->documentSizeHeight->setDisplayUnit(false);
    ui->documentSizeHeight->setReturnUnit("px");

    ui->documentSizeAsUnit->setModel(m_d->unitManagerDocument);
    ui->documentSizeAsUnit->setCurrentIndex(m_d->unitManagerDocument->getApparentUnitId());

    connect(ui->documentSizeAsUnit, SIGNAL(currentIndexChanged(int)), m_d->unitManagerDocument, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerDocument, SIGNAL(unitChanged(int)), this, SLOT(slotDocumentAsUnitChanged(int)));

    ui->measureLengthFrom->setUnitManager(m_d->unitManagerLengthFrom);
    ui->measureLengthFrom->setDisplayUnit(false);

    ui->measureLengthFromUnit->setModel(m_d->unitManagerLengthFrom);
    ui->measureLengthFromUnit->setCurrentIndex(m_d->unitManagerLengthFrom->getApparentUnitId());

    connect(ui->measureLengthFrom, SIGNAL(valueChangedPt(qreal)), SLOT(updateMeasureLengthTo()));
    connect(ui->measureLengthFromUnit, SIGNAL(currentIndexChanged(int)), m_d->unitManagerLengthFrom, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerLengthFrom, SIGNAL(unitChanged(int)), this, SLOT(slotLengthFromUnitChanged(int)));

    ui->measureLengthTo->setUnitManager(m_d->unitManagerLengthTo);
    ui->measureLengthTo->setDisplayUnit(false);

    ui->measureLengthToUnit->setModel(m_d->unitManagerLengthTo);
    ui->measureLengthToUnit->setCurrentIndex(m_d->unitManagerLengthTo->getApparentUnitId());

    connect(ui->measureLengthToUnit, SIGNAL(currentIndexChanged(int)), m_d->unitManagerLengthTo, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerLengthTo, SIGNAL(unitChanged(int)), this, SLOT(slotLengthToUnitChanged(int)));
    connect(ui->visualMeasureLengthTo, SIGNAL(lengthUpdate(int)), this, SLOT(slotLengthUpdate(int)));

    ui->measureAngleFrom->setUnitManager(m_d->unitManagerAngleFrom);
    ui->measureAngleFrom->setDisplayUnit(false);
    ui->measureAngleFrom->preventDecimalsChangeFromUnitManager(true);

    ui->measureAngleFromUnit->setModel(m_d->unitManagerAngleFrom);

    connect(ui->measureAngleFrom, SIGNAL(valueChangedPt(qreal)), SLOT(updateMeasureAngleTo()));
    connect(ui->measureAngleFromUnit, SIGNAL(currentIndexChanged(int)), m_d->unitManagerAngleFrom, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerAngleFrom, SIGNAL(unitChanged(int)), this, SLOT(slotAngleFromUnitChanged(int)));
    ui->measureAngleFromUnit->setCurrentIndex(m_d->unitManagerAngleFrom->getApparentUnitId());

    ui->measureAngleTo->setUnitManager(m_d->unitManagerAngleTo);
    ui->measureAngleTo->setDisplayUnit(false);
    ui->measureAngleTo->preventDecimalsChangeFromUnitManager(true);

    ui->measureAngleToUnit->setModel(m_d->unitManagerAngleTo);

    connect(ui->measureAngleToUnit, SIGNAL(currentIndexChanged(int)), m_d->unitManagerAngleTo, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerAngleTo, SIGNAL(unitChanged(int)), this, SLOT(slotAngleToUnitChanged(int)));
    connect(ui->visualMeasureAngleTo, SIGNAL(angleUpdate(int)), this, SLOT(slotAngleUpdate(int)));
    ui->measureAngleToUnit->setCurrentIndex(m_d->unitManagerAngleTo->getApparentUnitId());

    loadDefaultValue();
    m_d->initialized=true;
}

UnitConverterDockerWidget::~UnitConverterDockerWidget()
{
}

void UnitConverterDockerWidget::loadDefaultValue()
{
    // last converted values & unit are stored in Krita configuration file
    KConfigGroup grp = KSharedConfig::openConfig()->group("UnitConverterDocker");

    m_d->unitManagerDocument->setApparentUnitFromSymbol(grp.readEntry("documentUnit", "px"));
    m_d->unitManagerLengthFrom->setApparentUnitFromSymbol(grp.readEntry("lengthFromUnit", "px"));
    m_d->unitManagerLengthTo->setApparentUnitFromSymbol(grp.readEntry("lengthToUnit", "pt"));
    m_d->unitManagerAngleFrom->setApparentUnitFromSymbol(grp.readEntry("angleFromUnit", "°"));
    m_d->unitManagerAngleTo->setApparentUnitFromSymbol(grp.readEntry("angleToUnit", "rad"));
    ui->measureLengthFrom->setValue(grp.readEntry("lengthFrom", 0));
    ui->measureAngleFrom->setValue(grp.readEntry("angleFrom", 0));

    expandDocProperties(grp.readEntry("documentPropertiesVisible", true));
    expandConvertLength(grp.readEntry("convertLengthVisible", true));
    expandConvertAngle(grp.readEntry("convertAngleVisible", true));
}

void UnitConverterDockerWidget::saveDefaultValue()
{
    if (!m_d->initialized) {
        return;
    }

    // last converted values & unit are stored in Krita configuration file
    KConfigGroup grp = KSharedConfig::openConfig()->group("UnitConverterDocker");

    grp.writeEntry("documentUnit", m_d->unitManagerDocument->getApparentUnitSymbol());
    grp.writeEntry("lengthFrom", ui->measureLengthFrom->value());
    grp.writeEntry("lengthFromUnit", m_d->unitManagerLengthFrom->getApparentUnitSymbol());
    grp.writeEntry("lengthToUnit", m_d->unitManagerLengthTo->getApparentUnitSymbol());
    grp.writeEntry("angleFrom", ui->measureAngleFrom->value());
    grp.writeEntry("angleFromUnit", m_d->unitManagerAngleFrom->getApparentUnitSymbol());
    grp.writeEntry("angleToUnit", m_d->unitManagerAngleTo->getApparentUnitSymbol());

    grp.writeEntry("documentPropertiesVisible", ui->lblDocProp1->isVisible());
    grp.writeEntry("convertLengthVisible", ui->lblConvL1->isVisible());
    grp.writeEntry("convertAngleVisible", ui->lblConvA1->isVisible());
}

void UnitConverterDockerWidget::slotExpandDocProperties()
{
    expandDocProperties(!ui->lblDocProp1->isVisible());
}

void UnitConverterDockerWidget::slotExpandConvertLength()
{
    expandConvertLength(!ui->lblConvL1->isVisible());
}

void UnitConverterDockerWidget::slotExpandConvertAngle()
{
    expandConvertAngle(!ui->lblConvA1->isVisible());
}

void UnitConverterDockerWidget::expandDocProperties(const bool visible)
{
    ui->lblDocProp1->setVisible(visible);
    ui->lblDocProp2->setVisible(visible);
    ui->lblDocProp3->setVisible(visible);
    ui->documentSizeWidth->setVisible(visible);
    ui->documentSizeHeight->setVisible(visible);
    ui->documentResolution->setVisible(visible);
    ui->documentSizeAsUnit->setVisible(visible);

    if (visible) {
        ui->tbExpandDocProperties->setArrowType(Qt::DownArrow);
    } else {
        ui->tbExpandDocProperties->setArrowType(Qt::RightArrow);
    }

    saveDefaultValue();
}

void UnitConverterDockerWidget::expandConvertLength(const bool visible)
{
    ui->lblConvL1->setVisible(visible);
    ui->lblConvL2->setVisible(visible);
    ui->measureLengthFrom->setVisible(visible);
    ui->measureLengthFromUnit->setVisible(visible);
    ui->measureLengthTo->setVisible(visible);
    ui->measureLengthToUnit->setVisible(visible);
    ui->visualMeasureLengthTo->setVisible(visible);

    if (visible) {
        ui->tbExpandConvertLength->setArrowType(Qt::DownArrow);
    } else {
        ui->tbExpandConvertLength->setArrowType(Qt::RightArrow);
    }

    saveDefaultValue();
}

void UnitConverterDockerWidget::expandConvertAngle(const bool visible)
{
    ui->lblConvA1->setVisible(visible);
    ui->lblConvA2->setVisible(visible);
    ui->measureAngleFrom->setVisible(visible);
    ui->measureAngleFromUnit->setVisible(visible);
    ui->measureAngleTo->setVisible(visible);
    ui->measureAngleToUnit->setVisible(visible);
    ui->visualMeasureAngleTo->setVisible(visible);

    if (visible) {
        ui->tbExpandConvertAngle->setArrowType(Qt::DownArrow);
    } else {
        ui->tbExpandConvertAngle->setArrowType(Qt::RightArrow);
    }

    saveDefaultValue();
}


void UnitConverterDockerWidget::slotDocumentAsUnitChanged(const int index)
{
    ui->documentSizeAsUnit->setCurrentIndex(index);
    updateDocument();
}

void UnitConverterDockerWidget::slotLengthFromUnitChanged(const int index)
{
    ui->measureLengthFrom->setReturnUnit(m_d->unitManagerLengthFrom->getApparentUnitSymbol());
    ui->measureLengthFromUnit->setCurrentIndex(index);
    updateMeasureLengthTo();
}

void UnitConverterDockerWidget::slotLengthToUnitChanged(const int index)
{
    ui->measureLengthTo->setReturnUnit(m_d->unitManagerLengthTo->getApparentUnitSymbol());
    ui->measureLengthToUnit->setCurrentIndex(index);
    updateMeasureLengthTo();
}

void UnitConverterDockerWidget::slotAngleFromUnitChanged(const int index)
{
    if(m_d->unitManagerAngleFrom->getApparentUnitSymbol() == "rad" || m_d->unitManagerAngleFrom->getApparentUnitSymbol() == "%") {
        ui->measureAngleFrom->setDecimals(4);
    } else {
        ui->measureAngleFrom->setDecimals(2);
    }
    ui->measureAngleFrom->setReturnUnit(m_d->unitManagerAngleFrom->getApparentUnitSymbol());
    ui->measureAngleFromUnit->setCurrentIndex(index);
    updateMeasureAngleTo();
}

void UnitConverterDockerWidget::slotAngleToUnitChanged(const int index)
{
    if(m_d->unitManagerAngleTo->getApparentUnitSymbol() == "rad" || m_d->unitManagerAngleTo->getApparentUnitSymbol() == "%") {
        ui->measureAngleTo->setDecimals(4);
    } else {
        ui->measureAngleTo->setDecimals(2);
    }
    ui->measureAngleTo->setReturnUnit(m_d->unitManagerAngleTo->getApparentUnitSymbol());
    ui->measureAngleToUnit->setCurrentIndex(index);
    updateMeasureAngleTo();
}

void UnitConverterDockerWidget::updateUI()
{
    updateDocument();
    updateMeasureLengthTo();
}

void UnitConverterDockerWidget::updateUIZoomValue(const KoZoomMode::Mode mode, const qreal zoom)
{
    ui->visualMeasureLengthTo->setZoom(zoom);
}

void UnitConverterDockerWidget::updateUIZoomMappingMode(const bool status)
{
    ui->visualMeasureLengthTo->setZoomMappingPrint(status);
}


void UnitConverterDockerWidget::updateDocument()
{
    if (KisPart::instance()->currentMainwindow() && KisPart::instance()->currentMainwindow()->activeView()) {
        ui->documentResolution->setValue(KisPart::instance()->currentMainwindow()->activeView()->document()->image()->xRes() * 72);
        ui->documentSizeWidth->changeValue(KisPart::instance()->currentMainwindow()->activeView()->document()->image()->width());
        ui->documentSizeHeight->changeValue(KisPart::instance()->currentMainwindow()->activeView()->document()->image()->height());
    }
    saveDefaultValue();
}

void UnitConverterDockerWidget::updateMeasureLengthTo()
{
    qreal lenghtTo = convertFromUnitToUnit(KisSpinBoxUnitManager::LENGTH,
                                           ui->measureLengthFrom->value(),
                                           m_d->unitManagerLengthFrom->getApparentUnitSymbol(),
                                           m_d->unitManagerLengthTo->getApparentUnitSymbol());
    qreal lenghtToPx = convertFromUnitToUnit(KisSpinBoxUnitManager::LENGTH,
                                             ui->measureLengthFrom->value(),
                                             m_d->unitManagerLengthFrom->getApparentUnitSymbol(),
                                             "px");
    qreal lenghtToIn = convertFromUnitToUnit(KisSpinBoxUnitManager::LENGTH,
                                             ui->measureLengthFrom->value(),
                                             m_d->unitManagerLengthFrom->getApparentUnitSymbol(),
                                             "in");
    ui->measureLengthTo->changeValue(lenghtTo);
    ui->visualMeasureLengthTo->setLength(lenghtToPx, lenghtToIn);
    saveDefaultValue();
}

void UnitConverterDockerWidget::updateMeasureAngleTo()
{
    qreal angleTo = convertFromUnitToUnit(KisSpinBoxUnitManager::ANGLE,
                                          ui->measureAngleFrom->value(),
                                          m_d->unitManagerAngleFrom->getApparentUnitSymbol(),
                                          m_d->unitManagerAngleTo->getApparentUnitSymbol());
    qreal angleToDeg = convertFromUnitToUnit(KisSpinBoxUnitManager::ANGLE,
                                             ui->measureAngleFrom->value(),
                                             m_d->unitManagerAngleFrom->getApparentUnitSymbol(),
                                             "°");
    ui->measureAngleTo->changeValue(angleTo);
    ui->visualMeasureAngleTo->setAngle(angleToDeg);
    saveDefaultValue();
}

qreal UnitConverterDockerWidget::convertFromUnitToUnit(int dim, qreal value, const QString fromUnit, const QString toUnit) const
{
    if (fromUnit == toUnit && dim == KisSpinBoxUnitManager::LENGTH) {
        // same length unit, no need to convert
        // for angle unit, we do a conversion because we want to modulo angle to 360°
        return value;
    }

    qreal factor = 1.00;

    switch(dim) {
        case KisSpinBoxUnitManager::LENGTH:
            if (KisPart::instance()->currentMainwindow()) {
                if (KisPart::instance()->currentMainwindow()->activeView()) {
                    // to convert a length measure (mm, cm, dm, pt, in, pi, cc)
                    // - into vw, vh: it depends of document size
                    // - into px: it depends of document resolution

                    if (fromUnit == "vw") {
                        // factor is ratio from document width
                        if (toUnit == "vh") {
                            factor = KisPart::instance()->currentMainwindow()->activeView()->document()->image()->width()/KisPart::instance()->currentMainwindow()->activeView()->document()->image()->height();
                        } else {
                            factor = KisPart::instance()->currentMainwindow()->activeView()->document()->image()->width()/100;
                        }
                    } else if (fromUnit == "vh") {
                        // factor is ratio from document height
                        if (toUnit == "vw") {
                            factor = KisPart::instance()->currentMainwindow()->activeView()->document()->image()->height()/KisPart::instance()->currentMainwindow()->activeView()->document()->image()->width();
                        } else {
                            factor = KisPart::instance()->currentMainwindow()->activeView()->document()->image()->height()/100;
                        }
                    } else {
                        // resolution is returned in pt... can be used directly as factor
                        // note: we assume resolution x & y are the same (not what what todo if not the case...)
                        factor = KisPart::instance()->currentMainwindow()->activeView()->document()->image()->xRes();
                    }
                }
            }
            return KoUnit::convertFromUnitToUnit(value, KoUnit::fromSymbol(fromUnit), KoUnit::fromSymbol(toUnit), factor);

        case KisSpinBoxUnitManager::ANGLE:
            // convert value in radians
            qreal asRadian = value;
            if (fromUnit == "°") {
                asRadian = qDegreesToRadians(value);
            } else if (fromUnit == "gon") {
                // (200gon is 180° = PI)
                asRadian = value * M_PI/200;
            } else if (fromUnit == "%") {
                // (50% of circle is 180° = PI)
                asRadian = value * M_PI/50;
            }

            qreal asUnit = asRadian;
            if (toUnit == "°") {
                asUnit = std::fmod(qRadiansToDegrees(asRadian), 360);
            } else if (toUnit == "gon") {
                // (200gon is 180° = PI)
                asUnit = std::fmod(asRadian * 200/M_PI, 400);
            } else if (toUnit == "%") {
                // (50% of circle is 180° = PI)
                asUnit = std::fmod(asRadian * 50/M_PI, 100);
            } else {
                asRadian = std::fmod(asRadian, M_PI);
            }
            return asUnit;
    }

    // should not occurs...
    return 0;
}

void UnitConverterDockerWidget::slotAngleUpdate(const int angleValue)
{
    // angle value provided in degrees
    qreal currentAngleDeg = convertFromUnitToUnit(KisSpinBoxUnitManager::ANGLE,
                                                  ui->measureAngleFrom->value(),
                                                  m_d->unitManagerAngleFrom->getApparentUnitSymbol(),
                                                  "°");
    if (qAbs(angleValue) == 1) {
        currentAngleDeg = qRound(currentAngleDeg) + angleValue;
    }
    else {
        currentAngleDeg =  angleValue + qRound(currentAngleDeg/15) * 15;
    }

    qreal newAngle = convertFromUnitToUnit(KisSpinBoxUnitManager::ANGLE,
                                           currentAngleDeg,
                                           "°",
                                           m_d->unitManagerAngleFrom->getApparentUnitSymbol());

    ui->measureAngleFrom->setValue(newAngle);
}

void UnitConverterDockerWidget::slotLengthUpdate(const int lengthValue)
{
    // length value provided in pixels
    qreal currentLengthPx = convertFromUnitToUnit(KisSpinBoxUnitManager::LENGTH,
                                                  ui->measureLengthFrom->value(),
                                                  m_d->unitManagerLengthFrom->getApparentUnitSymbol(),
                                                  "px");

    if (qAbs(lengthValue) == 1) {
        currentLengthPx = qMax(0.0, currentLengthPx + lengthValue);
    }
    else {
        currentLengthPx =  qMax(0, lengthValue + qRound(currentLengthPx/10) * 10);
    }

    qreal newLength = convertFromUnitToUnit(KisSpinBoxUnitManager::LENGTH,
                                            currentLengthPx,
                                            "px",
                                            m_d->unitManagerLengthFrom->getApparentUnitSymbol());

    ui->measureLengthFrom->setValue(newLength);
}
