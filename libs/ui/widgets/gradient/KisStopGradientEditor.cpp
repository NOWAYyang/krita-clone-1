/*
 *  SPDX-FileCopyrightText: 2004 Cyrille Berger <cberger@cberger.net>
 *  SPDX-FileCopyrightText: 2016 Sven Langkamp <sven.langkamp@gmail.com>
 *  SPDX-FileCopyrightText: 2021 Deif Lou <ginoba@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include <QPainter>
#include <QSpinBox>
#include <QDoubleSpinBox>
#include <QPoint>
#include <QMenu>
#include <QAction>
#include <QDialog>

#include <KoColorSpace.h>
#include <resources/KoStopGradient.h>

#include "kis_debug.h"
#include <kis_signals_blocker.h>

#include <kis_icon_utils.h>

#include <KoCanvasResourcesIds.h>
#include <KoCanvasResourcesInterface.h>

#include "KisStopGradientEditor.h"
#include <ui_wdgstopgradienteditor.h>

KisStopGradientEditor::KisStopGradientEditor(QWidget *parent)
    : QWidget(parent),
      m_ui(new Ui_KisWdgStopGradientEditor()),
      m_gradient(0)
{
    m_ui->setupUi(this);

    QAction *selectPreviousStopAction = new QAction(KisIconUtils::loadIcon("arrow-left"), i18nc("Button to select previous stop in the stop gradient editor", "Select previous stop"), this);
    selectPreviousStopAction->setToolTip(selectPreviousStopAction->text());
    connect(selectPreviousStopAction, SIGNAL(triggered()), m_ui->gradientSlider, SLOT(selectPreviousStop()));

    QAction *selectNextStopAction = new QAction(KisIconUtils::loadIcon("arrow-right"), i18nc("Button to select next stop in the stop gradient editor", "Select next stop"), this);
    selectNextStopAction->setToolTip(selectNextStopAction->text());
    connect(selectNextStopAction, SIGNAL(triggered()), m_ui->gradientSlider, SLOT(selectNextStop()));

    m_editStopAction = new QAction(KisIconUtils::loadIcon("document-edit"), i18nc("Button to edit the selected stop color in the stop gradient editor", "Edit stop"), this);
    m_editStopAction->setToolTip(m_editStopAction->text());
    connect(m_editStopAction, SIGNAL(triggered()), this, SLOT(editSelectedStop()));

    m_deleteStopAction = new QAction(KisIconUtils::loadIcon("edit-delete"), i18nc("Button to delete the selected stop in the stop gradient editor", "Delete stop"), this);
    m_deleteStopAction->setToolTip(m_deleteStopAction->text());
    connect(m_deleteStopAction, SIGNAL(triggered()), m_ui->gradientSlider, SLOT(deleteSelectedStop()));

    QAction *flipStopsAction = new QAction(KisIconUtils::loadIcon("transform_icons_mirror_x"), i18nc("Button to flip the stops in the stop gradient editor", "Flip gradient"), this);
    flipStopsAction->setToolTip(flipStopsAction->text());
    connect(flipStopsAction, SIGNAL(triggered()), this, SLOT(reverse()));

    QAction *sortByValueAction = new QAction(KisIconUtils::loadIcon("sort-by-value"), i18nc("Button to sort the stops by value in the stop gradient editor", "Sort stops by value"), this);
    sortByValueAction->setToolTip(sortByValueAction->text());
    connect(sortByValueAction, &QAction::triggered, this, [this]{ this->sortByValue(SORT_ASCENDING); } );
    
    QAction *sortByHueAction = new QAction(KisIconUtils::loadIcon("sort-by-hue"), i18nc("Button to sort the stops by hue in the stop gradient editor", "Sort stops by hue"), this);
    sortByHueAction->setToolTip(sortByHueAction->text());
    connect(sortByHueAction, &QAction::triggered, this, [this]{ this->sortByHue(SORT_ASCENDING); } );

    QAction *distributeEvenlyAction = new QAction(KisIconUtils::loadIcon("distribute-horizontal"), i18nc("Button to evenly distribute the stops in the stop gradient editor", "Distribute stops evenly"), this);
    distributeEvenlyAction->setToolTip(distributeEvenlyAction->text());
    connect(distributeEvenlyAction, SIGNAL(triggered()), this, SLOT(distributeStopsEvenly()));

    m_ui->selectPreviousStopButton->setAutoRaise(true);
    m_ui->selectPreviousStopButton->setDefaultAction(selectPreviousStopAction);
    
    m_ui->selectNextStopButton->setAutoRaise(true);
    m_ui->selectNextStopButton->setDefaultAction(selectNextStopAction);

    m_ui->deleteStopButton->setAutoRaise(true);
    m_ui->deleteStopButton->setDefaultAction(m_deleteStopAction);

    m_ui->flipStopsButton->setAutoRaise(true);
    m_ui->flipStopsButton->setDefaultAction(flipStopsAction);

    m_ui->sortByValueButton->setAutoRaise(true);
    m_ui->sortByValueButton->setDefaultAction(sortByValueAction);

    m_ui->sortByHueButton->setAutoRaise(true);
    m_ui->sortByHueButton->setDefaultAction(sortByHueAction);

    m_ui->distributeEvenlyButton->setAutoRaise(true);
    m_ui->distributeEvenlyButton->setDefaultAction(distributeEvenlyAction);

    m_ui->compactModeSelectPreviousStopButton->setAutoRaise(true);
    m_ui->compactModeSelectPreviousStopButton->setDefaultAction(selectPreviousStopAction);
    
    m_ui->compactModeSelectNextStopButton->setAutoRaise(true);
    m_ui->compactModeSelectNextStopButton->setDefaultAction(selectNextStopAction);
    
    m_ui->compactModeMiscOptionsButton->setPopupMode(QToolButton::InstantPopup);
    m_ui->compactModeMiscOptionsButton->setArrowVisible(false);
    m_ui->compactModeMiscOptionsButton->setAutoRaise(true);
    m_ui->compactModeMiscOptionsButton->setIcon(KisIconUtils::loadIcon("view-choose"));
    QMenu *compactModeMiscOptionsButtonMenu = new QMenu(this);
    QAction *separator = new QAction(this);
    separator->setSeparator(true);
    compactModeMiscOptionsButtonMenu->addAction(m_editStopAction);
    compactModeMiscOptionsButtonMenu->addAction(m_deleteStopAction);
    compactModeMiscOptionsButtonMenu->addAction(separator);
    compactModeMiscOptionsButtonMenu->addAction(flipStopsAction);
    compactModeMiscOptionsButtonMenu->addAction(sortByValueAction);
    compactModeMiscOptionsButtonMenu->addAction(sortByHueAction);
    compactModeMiscOptionsButtonMenu->addAction(distributeEvenlyAction);
    m_ui->compactModeMiscOptionsButton->setPopupWidget(compactModeMiscOptionsButtonMenu);

    m_ui->stopEditor->setUseTransParentCheckBox(false);

    connect(m_ui->gradientSlider, SIGNAL(sigSelectedStop(int)), this, SLOT(stopChanged(int)));
    connect(m_ui->nameedit, SIGNAL(editingFinished()), this, SLOT(nameChanged()));
    connect(m_ui->stopEditor, SIGNAL(colorChanged(KoColor)), SLOT(colorChanged(KoColor)));
    connect(m_ui->stopEditor, SIGNAL(colorTypeChanged(KisGradientWidgetsUtils::ColorType)), this, SLOT(stopTypeChanged(KisGradientWidgetsUtils::ColorType)));
    connect(m_ui->stopEditor, SIGNAL(opacityChanged(qreal)), this, SLOT(opacityChanged(qreal)));
    connect(m_ui->stopEditor, SIGNAL(positionChanged(qreal)), this, SLOT(positionChanged(qreal)));

    setCompactMode(false);

    setGradient(0);
    stopChanged(-1);
}

KisStopGradientEditor::KisStopGradientEditor(KoStopGradientSP gradient, QWidget *parent, const char* name, const QString& caption,
      KoCanvasResourcesInterfaceSP canvasResourcesInterface)
    : KisStopGradientEditor(parent)
{
    m_canvasResourcesInterface = canvasResourcesInterface;
    setObjectName(name);
    setWindowTitle(caption);
    setGradient(gradient);
}

KisStopGradientEditor::~KisStopGradientEditor()
{
}

void KisStopGradientEditor::setCompactMode(bool value)
{
    m_ui->lblName->setVisible(!value);
    m_ui->nameedit->setVisible(!value);
    m_ui->buttonsContainer->setVisible(!value);
    m_ui->stopEditorContainer->setVisible(!value);
    m_ui->compactModeButtonsContainer->setVisible(value);
}

void KisStopGradientEditor::setGradient(KoStopGradientSP gradient)
{
    m_gradient = gradient;
    setEnabled(m_gradient);

    if (m_gradient) {
        m_ui->nameedit->setText(gradient->name());
        m_ui->gradientSlider->setGradientResource(m_gradient);
        // stopChanged(gradientSlider->selectedStop());
    }

    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::setCanvasResourcesInterface(KoCanvasResourcesInterfaceSP canvasResourcesInterface)
{
    m_canvasResourcesInterface = canvasResourcesInterface;
}

KoCanvasResourcesInterfaceSP KisStopGradientEditor::canvasResourcesInterface() const
{
    return m_canvasResourcesInterface;
}

void KisStopGradientEditor::notifyGlobalColorChanged(const KoColor &color)
{
    if (m_ui->stopEditor->colorType() == KisGradientWidgetsUtils::Custom) {

        m_ui->stopEditor->setColor(color);
    }
}

boost::optional<KoColor> KisStopGradientEditor::currentActiveStopColor() const
{
    if (m_ui->stopEditor->colorType() != KisGradientWidgetsUtils::Custom) return boost::none;
    return m_ui->stopEditor->color();
}

void KisStopGradientEditor::stopChanged(int stop)
{
    if (!m_gradient) return;

    const bool hasStopSelected = stop >= 0;

    m_editStopAction->setEnabled(hasStopSelected);
    m_deleteStopAction->setEnabled(hasStopSelected && m_gradient->stops().size() > 2);
    m_ui->stopEditorContainer->setCurrentIndex(hasStopSelected ? 0 : 1);

    if (hasStopSelected) {
        m_ui->selectedStopLabel->setText(i18nc("Text that indicates the selected stop in the stop gradient editor", "Stop #%1", stop + 1));

        KoGradientStop gradientStop = m_gradient->stops()[stop];
        KisSignalsBlocker blocker(m_ui->stopEditor);
        m_ui->stopEditor->setPosition(gradientStop.position * 100.0);

        KoColor color;
        qreal opacity;
        KoGradientStopType type = gradientStop.type;

        if (type == FOREGROUNDSTOP) {
            m_ui->stopEditor->setColorType(KisGradientWidgetsUtils::Foreground);
            if (m_canvasResourcesInterface) {
                color = m_canvasResourcesInterface->resource(KoCanvasResource::ForegroundColor).value<KoColor>();
            } else {
                color = gradientStop.color;
            }
            opacity = 100.0;
        }
        else if (type == BACKGROUNDSTOP) {
            m_ui->stopEditor->setColorType(KisGradientWidgetsUtils::Background);
            if (m_canvasResourcesInterface) {
                color = m_canvasResourcesInterface->resource(KoCanvasResource::BackgroundColor).value<KoColor>();
            } else {
                color = gradientStop.color;
            }
            opacity = 100.0;
        }
        else {
            m_ui->stopEditor->setColorType(KisGradientWidgetsUtils::Custom);
            color = gradientStop.color;
            opacity = color.opacityF() * 100.0;
        }

        m_ui->stopEditor->setColor(color);
        m_ui->stopEditor->setOpacity(opacity);

    } else {
        m_ui->selectedStopLabel->setText(i18nc("Text that indicates no stop is selected in the stop gradient editor", "No stop selected"));
    }

    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::stopTypeChanged(KisGradientWidgetsUtils::ColorType type) {
    QList<KoGradientStop> stops = m_gradient->stops();
    int currentStop = m_ui->gradientSlider->selectedStop();
    KoGradientStop stop = stops[currentStop];
 
    if (type == KisGradientWidgetsUtils::Foreground) {
        stop.type = FOREGROUNDSTOP;
        if (m_canvasResourcesInterface) {
            stop.color = m_canvasResourcesInterface->resource(KoCanvasResource::ForegroundColor).value<KoColor>();
        }
    } else if (type == KisGradientWidgetsUtils::Background) {
        stop.type = BACKGROUNDSTOP;
        if (m_canvasResourcesInterface) {
            stop.color = m_canvasResourcesInterface->resource(KoCanvasResource::BackgroundColor).value<KoColor>();
        }
    } else {
        stop.type = COLORSTOP;
    }

    stop.color.setOpacity(1.0);

    stops.removeAt(currentStop);
    stops.insert(currentStop, stop);
    m_gradient->setStops(stops);
    m_ui->stopEditor->setColor(stop.color);
    m_ui->stopEditor->setOpacity(100.0);
    Q_EMIT m_ui->gradientSlider->updateRequested(); //setSelectedStopType(type);
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::colorChanged(const KoColor& color)
{
    if (!m_gradient) return;

    QList<KoGradientStop> stops = m_gradient->stops();
    int currentStop = m_ui->gradientSlider->selectedStop();
    KoGradientStop stop = stops[currentStop];
        
    KoColor c(color);
    c.setOpacity(stop.color.opacityU8());
    stop.color = c;
    
    stops.removeAt(currentStop);
    stops.insert(currentStop, stop);
    m_gradient->setStops(stops);

    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::opacityChanged(qreal value)
{
    if (!m_gradient) return;

    QList<KoGradientStop> stops = m_gradient->stops();
    int currentStop = m_ui->gradientSlider->selectedStop();
    KoGradientStop stop = stops[currentStop];
    
    stop.color.setOpacity(value / 100.0);

    stops.removeAt(currentStop);
    stops.insert(currentStop, stop);
    m_gradient->setStops(stops);

    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::positionChanged(qreal value)
{
    if (!m_gradient) return;

    QList<KoGradientStop> stops = m_gradient->stops();
    int currentStop = m_ui->gradientSlider->selectedStop();
    KoGradientStop stop = stops[currentStop];
    stop.position = value / 100.0;
    
    stops.removeAt(currentStop);
    {
        currentStop = 0;
        for (int i = 0; i < stops.size(); i++) {
            if (stop.position <= stops[i].position) break;

            currentStop = i + 1;
        }
    }
    stops.insert(currentStop, stop);
    m_gradient->setStops(stops);
    m_ui->gradientSlider->setSelectedStop(currentStop);

    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::nameChanged()
{
    if (!m_gradient) return;

    m_gradient->setName(m_ui->nameedit->text());
    m_gradient->setFilename(m_ui->nameedit->text() + m_gradient->defaultFileExtension());
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::reverse()
{
    if (!m_gradient) return;

    QList<KoGradientStop> stops = m_gradient->stops();
    QList<KoGradientStop> reversedStops;
    for(const KoGradientStop& stop : stops) {
        reversedStops.push_front(KoGradientStop(1 - stop.position, stop.color, stop.type));
    }
    m_gradient->setStops(reversedStops);
    if (m_ui->gradientSlider->selectedStop() >= 0) {
        m_ui->gradientSlider->setSelectedStop(stops.size() - 1 - m_ui->gradientSlider->selectedStop());
    } else {
        Q_EMIT m_ui->gradientSlider->updateRequested();
    }

    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::distributeStopsEvenly()
{
    if (!m_gradient) return;

    QList<KoGradientStop> stops = m_gradient->stops();
    qreal spacing = 1.0 / static_cast<qreal>(stops.size() - 1);
    for (int i = 0; i < stops.size(); ++i) {
        stops[i].position = qBound(0.0, static_cast<qreal>(i) * spacing, 1.0);
    }
    m_gradient->setStops(stops);
    if (m_ui->gradientSlider->selectedStop() >= 0) {
        m_ui->stopEditor->setPosition(stops[m_ui->gradientSlider->selectedStop()].position * 100.0);
    }
    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::sortByValue( SortFlags flags = SORT_ASCENDING )
{
    if (!m_gradient) return;

    bool ascending = (flags & SORT_ASCENDING) > 0;
    bool evenDistribution = (flags & EVEN_DISTRIBUTION) > 0;

    QList<KoGradientStop> stops = m_gradient->stops();
    const int stopCount = stops.size();

    QList<KoGradientStop> sortedStops;
    std::sort(stops.begin(), stops.end(), KoGradientStopValueSort());

    int stopIndex = 0;
    for (const KoGradientStop& stop : stops) {
        const float value = evenDistribution ? (float)stopIndex / (float)(stopCount - 1) : stop.color.toQColor().valueF();
        const float position = ascending ? value : 1.f - value;

        if (ascending) {
            sortedStops.push_back(KoGradientStop(position, stop.color, stop.type));
        } else {
            sortedStops.push_front(KoGradientStop(position, stop.color, stop.type));
        }

        stopIndex++;
    }

    m_gradient->setStops(sortedStops);
    m_ui->gradientSlider->setSelectedStop(stopCount - 1);

    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::sortByHue( SortFlags flags = SORT_ASCENDING )
{
    if (!m_gradient) return;

    bool ascending = (flags & SORT_ASCENDING) > 0;
    bool evenDistribution = (flags & EVEN_DISTRIBUTION) > 0;

    QList<KoGradientStop> stops = m_gradient->stops();
    const int stopCount = stops.size();

    QList<KoGradientStop> sortedStops;
    std::sort(stops.begin(), stops.end(), KoGradientStopHueSort());

    int stopIndex = 0;
    for (const KoGradientStop& stop : stops) {
        const float value = evenDistribution ? (float)stopIndex / (float)(stopCount - 1) : qMax(0.0, stop.color.toQColor().hueF());
        const float position = ascending ? value : 1.f - value;

        if (ascending) {
            sortedStops.push_back(KoGradientStop(position, stop.color, stop.type));
        } else {
            sortedStops.push_front(KoGradientStop(position, stop.color, stop.type));
        }

        stopIndex++;
    }

    m_gradient->setStops(sortedStops);
    m_ui->gradientSlider->setSelectedStop(stopCount - 1);

    Q_EMIT m_ui->gradientSlider->updateRequested();
    Q_EMIT sigGradientChanged();
}

void KisStopGradientEditor::editSelectedStop()
{
    if (m_ui->gradientSlider->selectedStop() < 0) {
        return;
    }

    QDialog *dialog = new QDialog(this);
    dialog->setModal(true);
    dialog->setWindowTitle(i18nc("Title for the gradient stop editor", "Edit Stop"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);

    QWidget *editor = m_ui->stopEditorContainer->currentWidget();
    int index = m_ui->stopEditorContainer->indexOf(editor);
    m_ui->stopEditorContainer->removeWidget(editor);

    QVBoxLayout *dialogLayout = new QVBoxLayout;
    dialogLayout->setContentsMargins(10, 10, 10, 10);
    dialogLayout->addWidget(editor);

    dialog->setLayout(dialogLayout);
    editor->show();
    dialog->resize(0, 0);

    connect(dialog, &QDialog::finished, [this, editor, index](int)
                                        {
                                            m_ui->stopEditorContainer->insertWidget(index, editor);
                                            m_ui->stopEditorContainer->setCurrentIndex(index);
                                        });

    dialog->show();
    dialog->raise();
    dialog->activateWindow();
}
