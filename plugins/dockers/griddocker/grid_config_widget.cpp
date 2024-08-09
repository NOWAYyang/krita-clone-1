/*
 *  SPDX-FileCopyrightText: 2016 Dmitry Kazakov <dimula73@gmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

#include "grid_config_widget.h"
#include "ui_grid_config_widget.h"

#include "kis_grid_config.h"
#include "kis_guides_config.h"
#include "kis_debug.h"
#include "kis_aspect_ratio_locker.h"
#include "kis_int_parse_spin_box.h"
#include "kis_double_parse_unit_spin_box.h"
#include "kis_document_aware_spin_box_unit_manager.h"

#include <kis_icon_utils.h>
#include <kis_config.h>
#include <kis_config_notifier.h>

#include <QStandardItem>
#include <QStandardItemModel>

struct GridConfigWidget::Private
{
    Private() : guiSignalsBlocked(false) {}

    KisGridConfig gridConfig;
    KisGuidesConfig guidesConfig;
    bool guiSignalsBlocked {false};
    int unitSpacingChanged {0}; // 0: reset, 1: H unit, 2: V unit
    int unitOffsetChanged {0}; // 0: reset, 1: X unit, 2: Y unit
    KisDocumentAwareSpinBoxUnitManager* unitManagerCellSize;
    KisDocumentAwareSpinBoxUnitManager* unitManagerCellSpacing;
    KisDocumentAwareSpinBoxUnitManager* unitManagerOffsetX;
    KisDocumentAwareSpinBoxUnitManager* unitManagerOffsetY;
    KisDocumentAwareSpinBoxUnitManager* unitManagerSpacingH;
    KisDocumentAwareSpinBoxUnitManager* unitManagerSpacingV;
};

GridConfigWidget::GridConfigWidget(QWidget *parent) :
    QWidget(parent),
    ui(new Ui::GridConfigWidget),
    m_d(new Private)
{
    m_d->unitManagerCellSize = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerCellSize->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    m_d->unitManagerCellSpacing = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerCellSpacing->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    m_d->unitManagerOffsetX = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerOffsetX->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    m_d->unitManagerOffsetY = new KisDocumentAwareSpinBoxUnitManager(this, KisDocumentAwareSpinBoxUnitManager::PIX_DIR_Y);
    m_d->unitManagerOffsetY->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    //sync the two managers, so that the units will be the same
    m_d->unitManagerOffsetX->syncWithOtherUnitManager(m_d->unitManagerOffsetY);

    m_d->unitManagerSpacingH = new KisDocumentAwareSpinBoxUnitManager(this);
    m_d->unitManagerSpacingH->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    m_d->unitManagerSpacingV = new KisDocumentAwareSpinBoxUnitManager(this, KisDocumentAwareSpinBoxUnitManager::PIX_DIR_Y);
    m_d->unitManagerSpacingV->setUnitDimension(KisSpinBoxUnitManager::LENGTH);

    //sync the two managers, so that the units will be the same
    m_d->unitManagerSpacingH->syncWithOtherUnitManager(m_d->unitManagerSpacingV);

    ui->setupUi(this);

    ui->colorMain->setAlphaChannelEnabled(true);
    ui->colorSubdivision->setAlphaChannelEnabled(true);
    ui->colorVertical->setAlphaChannelEnabled(true);
    ui->colorGuides->setAlphaChannelEnabled(true);

    ui->angleLeftAngleSelector->setRange(0, 89);
    ui->angleRightAngleSelector->setRange(0, 89);
    ui->angleLeftAngleSelector->setDecimals(4);
    ui->angleRightAngleSelector->setDecimals(4);
    ui->angleLeftAngleSelector->setFlipOptionsMode(KisAngleSelector::FlipOptionsMode_NoFlipOptions);
    ui->angleRightAngleSelector->setFlipOptionsMode(KisAngleSelector::FlipOptionsMode_NoFlipOptions);
    ui->deleteAllGuidesButton->setIcon(KisIconUtils::loadIcon("edit-delete"));
    ui->deleteAllGuidesButton->setIconSize(QSize(16, 16));

    ui->cellSpacing->setUnitManager(m_d->unitManagerCellSpacing);
    ui->cellSpacing->setDisplayUnit(false);
    ui->cellSpacing->setReturnUnit("px");

    ui->sizeUnitCellSpacing->setModel(m_d->unitManagerCellSpacing);
    ui->sizeUnitCellSpacing->setCurrentIndex(m_d->unitManagerCellSpacing->getApparentUnitId());

    connect(ui->sizeUnitCellSpacing, SIGNAL(currentIndexChanged(int)), m_d->unitManagerCellSpacing, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerCellSpacing, SIGNAL(unitChanged(int)), this, SLOT(slotGridCellSpacingUnitChanged(int)));

    ui->cellSize->setUnitManager(m_d->unitManagerCellSize);
    ui->cellSize->setDisplayUnit(false);
    ui->cellSize->setReturnUnit("px");

    ui->sizeUnitCellSize->setModel(m_d->unitManagerCellSize);
    ui->sizeUnitCellSize->setCurrentIndex(m_d->unitManagerCellSize->getApparentUnitId());

    connect(ui->sizeUnitCellSize, SIGNAL(currentIndexChanged(int)), m_d->unitManagerCellSize, SLOT(selectApparentUnitFromIndex(int)));
    connect(m_d->unitManagerCellSize, SIGNAL(unitChanged(int)), this, SLOT(slotGridCellSizeUnitChanged(int)));

    ui->chkLeftAngleActive->setChecked(true);
    ui->chkRightAngleActive->setChecked(true);
    ui->chkXSpacingActive->setChecked(true);
    ui->chkYSpacingActive->setChecked(true);

    connect(ui->deleteAllGuidesButton, SIGNAL(clicked()), SLOT(removeAllGuides()));

    ui->gridTypeCombobox->addItem(i18n("Rectangle"));
    ui->gridTypeCombobox->addItem(i18n("Isometric (Legacy)"));
    ui->gridTypeCombobox->addItem(i18n("Isometric"));

    ui->gridTypeCombobox->setCurrentIndex(0); // set to rectangle by default
    slotGridTypeChanged(); // update the UI to hide any elements we don't need


    connect(ui->gridTypeCombobox, SIGNAL(currentIndexChanged(int)), SLOT(slotGridTypeChanged()));

    setGridConfig(m_d->gridConfig);
    setGuidesConfig(m_d->guidesConfig);

    // hide offset UI elements if offset is disabled
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->lblXOffset, SLOT(setVisible(bool)));
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->lblYOffset, SLOT(setVisible(bool)));
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->xOffset, SLOT(setVisible(bool)));
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->yOffset, SLOT(setVisible(bool)));
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->offsetAspectButton, SLOT(setVisible(bool)));
    connect(ui->chkOffset, SIGNAL(toggled(bool)), ui->sizeUnitOffset, SLOT(setVisible(bool)));

    ui->lblXOffset->setVisible(false);
    ui->lblYOffset->setVisible(false);
    ui->xOffset->setVisible(false);
    ui->yOffset->setVisible(false);
    ui->offsetAspectButton->setVisible(false);
    ui->sizeUnitOffset->setVisible(false);

    ui->xOffset->setUnitManager(m_d->unitManagerOffsetX);
    ui->xOffset->setDisplayUnit(false);
    ui->xOffset->setReturnUnit("px");

    ui->yOffset->setUnitManager(m_d->unitManagerOffsetY);
    ui->yOffset->setDisplayUnit(false);
    ui->yOffset->setReturnUnit("px");

    ui->sizeUnitOffset->setModel(m_d->unitManagerOffsetX);
    ui->sizeUnitOffset->setCurrentIndex(m_d->unitManagerOffsetX->getApparentUnitId());

    connect(ui->sizeUnitOffset, SIGNAL(currentIndexChanged(int)), m_d->unitManagerOffsetX, SLOT(selectApparentUnitFromIndex(int)));
    // unit synchronization between manager + ratio value synchronization from ratio locker can generate weird results
    // here we ensure that when a unit is modified, final calculations and grids updates are made only when synchronized
    // widegt is updated
    // So from X offset unit modification ==> grid is updated when Y offset is updated
    //    from Y offset unit modification ==> grid is updated when X offset is updated
    connect(m_d->unitManagerOffsetX, SIGNAL(unitAboutToChange()), this, SLOT(slotGridOffsetUnitAboutToChangeX()));
    connect(m_d->unitManagerOffsetY, SIGNAL(unitAboutToChange()), this, SLOT(slotGridOffsetUnitAboutToChangeY()));
    connect(m_d->unitManagerOffsetX, SIGNAL(unitChanged(int)), this, SLOT(slotGridOffsetUnitChangedX(int)));
    connect(m_d->unitManagerOffsetY, SIGNAL(unitChanged(int)), this, SLOT(slotGridOffsetUnitChangedY(int)));

    ui->hSpacing->setUnitManager(m_d->unitManagerSpacingH);
    ui->hSpacing->setDisplayUnit(false);
    ui->hSpacing->setReturnUnit("px");

    ui->vSpacing->setUnitManager(m_d->unitManagerSpacingV);
    ui->vSpacing->setDisplayUnit(false);
    ui->vSpacing->setReturnUnit("px");

    ui->sizeUnitSpacing->setModel(m_d->unitManagerSpacingH);
    ui->sizeUnitSpacing->setCurrentIndex(m_d->unitManagerSpacingH->getApparentUnitId());

    connect(ui->sizeUnitSpacing, SIGNAL(currentIndexChanged(int)), m_d->unitManagerSpacingH, SLOT(selectApparentUnitFromIndex(int)));
    // unit synchronization between manager + ratio value synchronization from ratio locker can generate weird results
    // here we ensure that when a unit is modified, final calculations and grids updates are made only when synchronized
    // widget is updated
    // So from V spacing unit modification ==> grid is updated when H spacing is updated
    //    from H spacing unit modification ==> grid is updated when V spacing is updated
    connect(m_d->unitManagerSpacingV, SIGNAL(unitAboutToChange()), this, SLOT(slotGridSpacingUnitAboutToChangeV()));
    connect(m_d->unitManagerSpacingH, SIGNAL(unitAboutToChange()), this, SLOT(slotGridSpacingUnitAboutToChangeH()));
    connect(m_d->unitManagerSpacingV, SIGNAL(unitChanged(int)), this, SLOT(slotGridSpacingUnitChangedV(int)));
    connect(m_d->unitManagerSpacingH, SIGNAL(unitChanged(int)), this, SLOT(slotGridSpacingUnitChangedH(int)));

    connect(ui->chkShowGrid, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->chkSnapToGrid, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));

    connect(ui->chkShowGuides, SIGNAL(stateChanged(int)), SLOT(slotGuidesGuiChanged()));
    connect(ui->chkSnapToGuides, SIGNAL(stateChanged(int)), SLOT(slotGuidesGuiChanged()));
    connect(ui->chkLockGuides, SIGNAL(stateChanged(int)), SLOT(slotGuidesGuiChanged()));

    connect(ui->chkLeftAngleActive, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->chkRightAngleActive, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->chkXSpacingActive, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->chkYSpacingActive, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));

    connect(ui->intSubdivision, SIGNAL(valueChanged(int)), SLOT(slotGridGuiChanged()));

    connect(ui->cellSpacing, SIGNAL(valueChangedPt(double)), SLOT(slotGridGuiChanged()));
    connect(ui->cellSize, SIGNAL(valueChangedPt(double)), SLOT(slotGridGuiChanged()));

    connect(ui->selectMainStyle, SIGNAL(currentIndexChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->colorMain, SIGNAL(changed(QColor)), SLOT(slotGridGuiChanged()));
    connect(ui->selectSubdivisionStyle, SIGNAL(currentIndexChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->colorSubdivision, SIGNAL(changed(QColor)), SLOT(slotGridGuiChanged()));
    connect(ui->selectVerticalStyle, SIGNAL(currentIndexChanged(int)), SLOT(slotGridGuiChanged()));
    connect(ui->colorVertical, SIGNAL(changed(QColor)), SLOT(slotGridGuiChanged()));
    connect(ui->selectGuidesStyle, SIGNAL(currentIndexChanged(int)), SLOT(slotGuidesGuiChanged()));
    connect(ui->colorGuides, SIGNAL(changed(QColor)), SLOT(slotGuidesGuiChanged()));

    ui->chkOffset->setChecked(false);

    connect(ui->chkOffset, SIGNAL(stateChanged(int)), SLOT(slotGridGuiChanged()));

    KisAspectRatioLocker *offsetLocker = new KisAspectRatioLocker(this);
    offsetLocker->connectSpinBoxes(ui->xOffset, ui->yOffset, ui->offsetAspectButton);

    KisAspectRatioLocker *spacingLocker = new KisAspectRatioLocker(this);
    spacingLocker->connectSpinBoxes(ui->hSpacing, ui->vSpacing, ui->spacingAspectButton);

    KisAspectRatioLocker *angleLocker = new KisAspectRatioLocker(this);
    angleLocker->connectAngleBoxes(ui->angleLeftAngleSelector, ui->angleRightAngleSelector, ui->angleAspectButton);

    connect(offsetLocker, SIGNAL(sliderValueChanged()), SLOT(slotGridGuiChanged()));
    connect(offsetLocker, SIGNAL(aspectButtonChanged()), SLOT(slotGridGuiChanged()));

    connect(spacingLocker, SIGNAL(sliderValueChanged()), SLOT(slotGridGuiChanged()));
    connect(spacingLocker, SIGNAL(aspectButtonChanged()), SLOT(slotGridGuiChanged()));

    connect(angleLocker, SIGNAL(sliderValueChanged()), SLOT(slotGridGuiChanged()));
    connect(angleLocker, SIGNAL(aspectButtonChanged()), SLOT(slotGridGuiChanged()));

    connect(ui->chkShowRulers,SIGNAL(toggled(bool)),SIGNAL(showRulersChanged(bool)));

    connect(KisConfigNotifier::instance(), SIGNAL(configChanged()), SLOT(slotPreferencesUpdated()));

    m_d->unitManagerCellSize->setApparentUnitFromSymbol("px");
    m_d->unitManagerCellSpacing->setApparentUnitFromSymbol("px");
    m_d->unitManagerOffsetX->setApparentUnitFromSymbol("px");
    m_d->unitManagerOffsetY->setApparentUnitFromSymbol("px");
    m_d->unitManagerSpacingH->setApparentUnitFromSymbol("px");
    m_d->unitManagerSpacingV->setApparentUnitFromSymbol("px");
}

GridConfigWidget::~GridConfigWidget()
{
    delete ui;
}


void GridConfigWidget::slotGridCellSizeUnitChanged(const int index)
{
    ui->cellSize->setReturnUnit(m_d->unitManagerCellSize->getApparentUnitSymbol());
    ui->sizeUnitCellSize->setCurrentIndex(index);
    slotGridGuiChanged();

    // ensure minimum value is one pixel or at least minimum value for unit (0.01 for all unit except pixels)
    qreal const onePixel = qMax(0.01, m_d->gridConfig.cellSizeOnePixelToUnit());
    // maximum value of 1000px for grid size is arbitrary
    ui->cellSize->setMinMaxStep(onePixel, onePixel * 1000, onePixel);
}

void GridConfigWidget::slotGridCellSpacingUnitChanged(const int index)
{
    ui->cellSpacing->setReturnUnit(m_d->unitManagerCellSpacing->getApparentUnitSymbol());
    ui->sizeUnitCellSpacing->setCurrentIndex(index);
    slotGridGuiChanged();

    // ensure minimum value is one pixel or at least minimum value for unit (0.01 for all unit except pixels)
    qreal const onePixel = qMax(0.01, m_d->gridConfig.cellSpacingOnePixelToUnit());
    // maximum value of 1000px for grid size is arbitrary
    ui->cellSpacing->setMinMaxStep(onePixel, onePixel * 1000, onePixel);
}

void GridConfigWidget::slotGridOffsetUnitChangedX(const int index)
{
    if (m_d->unitOffsetChanged != 1) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }

    gridOffsetUnitChanged(index);
}

void GridConfigWidget::slotGridOffsetUnitChangedY(const int index)
{
    if (m_d->unitOffsetChanged != 2) {
        return;
    }

    gridOffsetUnitChanged(index);
}

void GridConfigWidget::slotGridOffsetUnitAboutToChangeX()
{
    if (m_d->unitOffsetChanged != 0) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }
    m_d->unitOffsetChanged = 2;
}

void GridConfigWidget::slotGridOffsetUnitAboutToChangeY()
{
    if (m_d->unitOffsetChanged != 0) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }
    m_d->unitOffsetChanged = 1;
}

void GridConfigWidget::gridOffsetUnitChanged(const int index)
{
    ui->xOffset->setReturnUnit(m_d->unitManagerOffsetX->getApparentUnitSymbol());
    ui->yOffset->setReturnUnit(m_d->unitManagerOffsetY->getApparentUnitSymbol());
    ui->sizeUnitOffset->setCurrentIndex(index);
    slotGridGuiChanged();

    updateUiOffsetMinMax();

    // reset flag status
    m_d->unitOffsetChanged = 0;
}

void GridConfigWidget::slotGridSpacingUnitChangedH(const int index)
{
    if (m_d->unitSpacingChanged != 1) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }
    gridSpacingUnitChanged(index);
}

void GridConfigWidget::slotGridSpacingUnitChangedV(const int index)
{
    if (m_d->unitSpacingChanged != 2) {
        return;
    }
    gridSpacingUnitChanged(index);
}

void GridConfigWidget::slotGridSpacingUnitAboutToChangeH()
{
    if (m_d->unitSpacingChanged != 0) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }
    m_d->unitSpacingChanged = 2;
}

void GridConfigWidget::slotGridSpacingUnitAboutToChangeV()
{
    if (m_d->unitSpacingChanged != 0) {
        // unit change already in a process
        // final grid calculations & update will be applied when then other unit manager
        // will be synchronized
        return;
    }
    m_d->unitSpacingChanged = 1;
}

void GridConfigWidget::gridSpacingUnitChanged(const int index)
{
    ui->hSpacing->setReturnUnit(m_d->unitManagerSpacingH->getApparentUnitSymbol());
    ui->vSpacing->setReturnUnit(m_d->unitManagerSpacingV->getApparentUnitSymbol());
    ui->sizeUnitSpacing->setCurrentIndex(index);
    slotGridGuiChanged();

    // ensure minimum value is one pixel or at least minimum value for unit (0.01 for all unit except pixels)
    qreal const onePixel = qMax(0.01, m_d->gridConfig.spacingOnePixelToUnit());
    // maximum value of 1000px for grid size is arbitrary
    ui->hSpacing->setMinMaxStep(onePixel, onePixel * 1000, onePixel);
    ui->vSpacing->setMinMaxStep(onePixel, onePixel * 1000, onePixel);

    // reset flag status
    m_d->unitSpacingChanged = 0;
}

void GridConfigWidget::updateUiOffsetMinMax()
{
    // ensure minimum value is one pixel or at least minimum value for unit (0.01 for all unit except pixels)
    qreal const onePixel = qMax(0.01, m_d->gridConfig.offsetOnePixelToUnit());

    // offset minimum and maximum takes in account current grid size and are updated when unit and/or grid size value are
    // modified
    ui->xOffset->setMinMaxStep(m_d->gridConfig.offsetMinX(), m_d->gridConfig.offsetMaxX(), onePixel);
    ui->yOffset->setMinMaxStep(m_d->gridConfig.offsetMinY(), m_d->gridConfig.offsetMaxY(), onePixel);
}

void GridConfigWidget::setGridConfig(const KisGridConfig &value)
{
    KisGridConfig currentConfig = fetchGuiGridConfig();
    if (currentConfig == value) return;

    setGridConfigImpl(value);
}

void GridConfigWidget::setGuidesConfig(const KisGuidesConfig &value)
{
    KisGuidesConfig currentConfig = fetchGuiGuidesConfig();
    if (currentConfig == value) return;

    setGuidesConfigImpl(value);
}

void GridConfigWidget::setGridConfigImpl(const KisGridConfig &value)
{
    m_d->gridConfig = value;
    m_d->guiSignalsBlocked = true;

    ui->chkShowGrid->setChecked(m_d->gridConfig.showGrid());

    ui->gridTypeCombobox->setCurrentIndex(int(m_d->gridConfig.gridType()));

    ui->spacingAspectButton->setKeepAspectRatio(false);
    m_d->unitManagerSpacingH->setApparentUnitFromSymbol(m_d->gridConfig.spacingUnit());
    ui->hSpacing->setValue(m_d->gridConfig.spacing().x());
    ui->vSpacing->setValue(m_d->gridConfig.spacing().y());
    ui->hSpacing->setEnabled(m_d->gridConfig.xSpacingActive());
    ui->vSpacing->setEnabled(m_d->gridConfig.ySpacingActive());

    ui->chkXSpacingActive->setChecked(m_d->gridConfig.xSpacingActive());
    ui->chkYSpacingActive->setChecked(m_d->gridConfig.ySpacingActive());

    // ensure both can't be unchecked at the same time
    ui->chkXSpacingActive->setEnabled(m_d->gridConfig.ySpacingActive());
    ui->chkYSpacingActive->setEnabled(m_d->gridConfig.xSpacingActive());

    ui->spacingAspectButton->setKeepAspectRatio(m_d->gridConfig.spacingAspectLocked());

    ui->chkOffset->setChecked(m_d->gridConfig.offsetActive());
    ui->offsetAspectButton->setKeepAspectRatio(false);

    m_d->unitManagerOffsetX->setApparentUnitFromSymbol(m_d->gridConfig.offsetUnit());
    ui->xOffset->changeValue(m_d->gridConfig.offset().x());
    ui->yOffset->changeValue(m_d->gridConfig.offset().y());
    ui->offsetAspectButton->setKeepAspectRatio(m_d->gridConfig.offsetAspectLocked());

    ui->chkLeftAngleActive->setChecked(m_d->gridConfig.angleLeftActive());
    ui->chkRightAngleActive->setChecked(m_d->gridConfig.angleRightActive());

    // ensure both can't be unchecked at the same time
    ui->chkLeftAngleActive->setEnabled(m_d->gridConfig.angleRightActive());
    ui->chkRightAngleActive->setEnabled(m_d->gridConfig.angleLeftActive());

    ui->intSubdivision->setValue(m_d->gridConfig.subdivision());
    ui->chkSnapToGrid->setChecked(m_d->gridConfig.snapToGrid());

    ui->angleAspectButton->setKeepAspectRatio(false);
    ui->angleLeftAngleSelector->setAngle(m_d->gridConfig.angleLeft());
    ui->angleRightAngleSelector->setAngle(m_d->gridConfig.angleRight());
    ui->angleLeftAngleSelector->setEnabled(m_d->gridConfig.angleLeftActive());
    ui->angleRightAngleSelector->setEnabled(m_d->gridConfig.angleRightActive());
    ui->angleAspectButton->setKeepAspectRatio(m_d->gridConfig.angleAspectLocked());

    m_d->unitManagerCellSpacing->setApparentUnitFromSymbol(m_d->gridConfig.cellSpacingUnit());
    ui->cellSpacing->changeValue(m_d->gridConfig.cellSpacing());

    m_d->unitManagerCellSize->setApparentUnitFromSymbol(m_d->gridConfig.cellSizeUnit());
    ui->cellSize->changeValue(m_d->gridConfig.cellSize());

    ui->selectMainStyle->setCurrentIndex(int(m_d->gridConfig.lineTypeMain()));
    ui->selectSubdivisionStyle->setCurrentIndex(int(m_d->gridConfig.lineTypeSubdivision()));
    ui->selectVerticalStyle->setCurrentIndex(int(m_d->gridConfig.lineTypeVertical()));

    ui->colorMain->setColor(m_d->gridConfig.colorMain());
    ui->colorSubdivision->setColor(m_d->gridConfig.colorSubdivision());
    ui->colorVertical->setColor(m_d->gridConfig.colorVertical());

    updateUiOffsetMinMax();

    m_d->guiSignalsBlocked = false;

    Q_EMIT gridValueChanged();
}

void GridConfigWidget::setGuidesConfigImpl(const KisGuidesConfig &value)
{
    m_d->guidesConfig = value;
    m_d->guiSignalsBlocked = true;

    ui->chkShowGuides->setChecked(m_d->guidesConfig.showGuides());
    ui->chkSnapToGuides->setChecked(m_d->guidesConfig.snapToGuides());
    ui->chkLockGuides->setChecked(m_d->guidesConfig.lockGuides());

    ui->selectGuidesStyle->setCurrentIndex(int(m_d->guidesConfig.guidesLineType()));
    ui->colorGuides->setColor(m_d->guidesConfig.guidesColor());

    m_d->guiSignalsBlocked = false;

    Q_EMIT guidesValueChanged();
}

KisGridConfig GridConfigWidget::gridConfig() const
{
    return m_d->gridConfig;
}

KisGuidesConfig GridConfigWidget::guidesConfig() const
{
    return m_d->guidesConfig;
}

void GridConfigWidget::removeAllGuides() {
    m_d->guidesConfig.removeAllGuides();
    Q_EMIT guidesValueChanged();
}

KisGridConfig GridConfigWidget::fetchGuiGridConfig() const
{
    KisGridConfig config;

    config.setMassUpdate(true);

    config.setGridType(KisGridConfig::GridType(ui->gridTypeCombobox->currentIndex()));

    config.setShowGrid(ui->chkShowGrid->isChecked());
    config.setSnapToGrid(ui->chkSnapToGrid->isChecked());

    config.setSpacingUnit(m_d->unitManagerSpacingH->getApparentUnitSymbol());
    config.setSpacing(QPointF(ui->hSpacing->value(), ui->vSpacing->value()));

    config.setXSpacingActive(ui->chkXSpacingActive->isChecked());
    config.setYSpacingActive(ui->chkYSpacingActive->isChecked());

    config.setSubdivision(ui->intSubdivision->value());
    config.setAngleLeft(ui->angleLeftAngleSelector->angle());
    config.setAngleRight(ui->angleRightAngleSelector->angle());
    config.setAngleLeftActive(ui->chkLeftAngleActive->isChecked());
    config.setAngleRightActive(ui->chkRightAngleActive->isChecked());

    config.setCellSpacingUnit(m_d->unitManagerCellSpacing->getApparentUnitSymbol());
    config.setCellSpacing(ui->cellSpacing->value());

    config.setCellSizeUnit(m_d->unitManagerCellSize->getApparentUnitSymbol());
    config.setCellSize(ui->cellSize->value());

    config.setOffsetActive(ui->chkOffset->isChecked());

    config.setOffsetAspectLocked(ui->offsetAspectButton->keepAspectRatio());
    config.setSpacingAspectLocked(ui->spacingAspectButton->keepAspectRatio());
    config.setAngleAspectLocked(ui->angleAspectButton->keepAspectRatio());

    config.setLineTypeMain(KisGridConfig::LineTypeInternal(ui->selectMainStyle->currentIndex()));
    config.setLineTypeSubdivision(KisGridConfig::LineTypeInternal(ui->selectSubdivisionStyle->currentIndex()));
    config.setLineTypeVertical(KisGridConfig::LineTypeInternal(ui->selectVerticalStyle->currentIndex()));

    config.setColorMain(ui->colorMain->color());
    config.setColorSubdivision(ui->colorSubdivision->color());
    config.setColorVertical(ui->colorVertical->color());

    config.setMassUpdate(false);

    config.setOffsetUnit(m_d->unitManagerOffsetX->getApparentUnitSymbol());
    config.setOffset(QPointF(ui->xOffset->value(), ui->yOffset->value()));

    return config;
}

KisGuidesConfig GridConfigWidget::fetchGuiGuidesConfig() const
{
    KisGuidesConfig config = m_d->guidesConfig;

    config.setShowGuides(ui->chkShowGuides->isChecked());
    config.setSnapToGuides(ui->chkSnapToGuides->isChecked());
    config.setLockGuides(ui->chkLockGuides->isChecked());

    config.setGuidesLineType(KisGuidesConfig::LineTypeInternal(ui->selectGuidesStyle->currentIndex()));
    config.setGuidesColor(ui->colorGuides->color());

    return config;
}

void GridConfigWidget::refreshGrid()
{
    // this will force grid rendering to refreshed, even if grid settings hasn't been modified
    // (typical case: when document resolution is modified, we need to refresh grid render even
    // if grid settings itself is not modified)
    m_d->gridConfig = fetchGuiGridConfig();
    emit gridValueChanged();
}

void GridConfigWidget::slotGridGuiChanged()
{
    if (m_d->guiSignalsBlocked) return;

    KisGridConfig currentConfig = fetchGuiGridConfig();
    if (currentConfig == m_d->gridConfig) return;

    m_d->gridConfig = currentConfig;

    updateUiOffsetMinMax();

    emit gridValueChanged();
}

void GridConfigWidget::slotPreferencesUpdated()
{
    KisConfig cfg(true);
    enableIsometricLegacyGrid(cfg.useOpenGL()); // Isometric view needs OpenGL
}

void GridConfigWidget::slotGuidesGuiChanged()
{
    if (m_d->guiSignalsBlocked) return;

    KisGuidesConfig currentConfig = fetchGuiGuidesConfig();
    if (currentConfig == m_d->guidesConfig) return;

    setGuidesConfigImpl(currentConfig);
}

void GridConfigWidget::slotGridTypeChanged() {
    bool showRectangleControls = ui->gridTypeCombobox->currentIndex() == 0;
    bool showIsometricLegacyControls = (ui->gridTypeCombobox->currentIndex() == 1) && !showRectangleControls;
    bool showIsometricControls = (ui->gridTypeCombobox->currentIndex() == 2) && !showRectangleControls;

    // specific rectangle UI controls
    ui->lblXSpacing->setVisible(showRectangleControls);
    ui->lblYSpacing->setVisible(showRectangleControls);
    ui->chkXSpacingActive->setVisible(showRectangleControls);
    ui->chkYSpacingActive->setVisible(showRectangleControls);
    ui->hSpacing->setVisible(showRectangleControls);
    ui->vSpacing->setVisible(showRectangleControls);
    ui->spacingAspectButton->setVisible(showRectangleControls);
    ui->sizeUnitSpacing->setVisible(showRectangleControls);

    ui->lblSubdivision->setVisible(showRectangleControls || showIsometricControls);
    ui->intSubdivision->setVisible(showRectangleControls || showIsometricControls);
    ui->lblSubdivisionStyle->setVisible(showRectangleControls || showIsometricControls);
    ui->selectSubdivisionStyle->setVisible(showRectangleControls || showIsometricControls);
    ui->colorSubdivision->setVisible(showRectangleControls || showIsometricControls);

    // specific isometric UI controls
    ui->angleAspectButton->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->leftAngleLabel->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->chkLeftAngleActive->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->rightAngleLabel->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->chkRightAngleActive->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->angleLeftAngleSelector->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->angleRightAngleSelector->setVisible(showIsometricLegacyControls || showIsometricControls);
    ui->cellSpacingLabel->setVisible(showIsometricLegacyControls);
    ui->cellSpacing->setVisible(showIsometricLegacyControls);
    ui->sizeUnitCellSpacing->setVisible(showIsometricLegacyControls);
    ui->cellSizeLabel->setVisible(showIsometricControls);
    ui->cellSize->setVisible(showIsometricControls);
    ui->sizeUnitCellSize->setVisible(showIsometricControls);

    ui->lblVerticalStyle->setVisible(showIsometricControls);
    ui->selectVerticalStyle->setVisible(showIsometricControls);
    ui->colorVertical->setVisible(showIsometricControls);

    // disable snapping for isometric grid type for now
    // remember if we had snapping enabled if it was on the rectangle mode
    if (!showRectangleControls) {
        m_isGridEnabled = ui->chkSnapToGrid->isChecked();
        ui->chkSnapToGrid->setEnabled(false);
        ui->chkSnapToGrid->setChecked(false);
    } else {
        ui->chkSnapToGrid->setEnabled(true);
        ui->chkSnapToGrid->setChecked(m_isGridEnabled);
    }

    slotGridGuiChanged();
}

bool GridConfigWidget::showRulers() const
{
    return ui->chkShowRulers->isChecked();
}

void GridConfigWidget::enableIsometricLegacyGrid(bool value)
{
    // this is related to bug: https://bugs.kde.org/show_bug.cgi?id=392526
    // not sure if it's still relevant?
    m_isIsometricGridEnabled = value;

    // Isometric (Legacy) grids disabled if OpenGL is disabled
    QStandardItemModel *model = qobject_cast<QStandardItemModel*>(ui->gridTypeCombobox->model());
    QStandardItem *item = model->item(1); // isometric (legacy) option

    // item->setFlags(m_isIsometricGridEnabled ? item->flags() & ~Qt::ItemIsEnabled:
    //                                           item->flags() | Qt::ItemIsEnabled);


     item->setEnabled(m_isIsometricGridEnabled);

     if (m_isIsometricGridEnabled) {
        item->setText(i18n("Isometric (Legacy)"));
     } else {
        item->setText(i18n("Isometric (Legacy - requires OpenGL)"));

        // change drop down index to Rectangular in case it was previously set to isometric
        ui->gridTypeCombobox->setCurrentIndex(0);
    }
}

void GridConfigWidget::setShowRulers(bool value)
{
    ui->chkShowRulers->setChecked(value);
}

