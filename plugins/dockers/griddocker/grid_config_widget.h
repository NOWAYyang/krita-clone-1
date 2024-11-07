/*
 *  SPDX-FileCopyrightText: 2016 Dmitry Kazakov <dimula73@gmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

#ifndef GRID_CONFIG_WIDGET_H
#define GRID_CONFIG_WIDGET_H

#include <QWidget>
#include <QScopedPointer>

namespace Ui {
class GridConfigWidget;
}

class KisGridConfig;
class KisGuidesConfig;

class GridConfigWidget : public QWidget
{
    Q_OBJECT

public:
    explicit GridConfigWidget(QWidget *parent = 0);
    ~GridConfigWidget() override;

    void setGridConfig(const KisGridConfig &value);
    KisGridConfig gridConfig() const;

    void setGuidesConfig(const KisGuidesConfig &value);
    KisGuidesConfig guidesConfig() const;

    bool showRulers() const;

    void enableIsometricLegacyGrid(bool value);

public Q_SLOTS:
    void setShowRulers(bool value);
    void removeAllGuides();
    void refreshGrid();

private Q_SLOTS:
    void slotGridGuiChanged();
    void slotGuidesGuiChanged();
    void slotGridTypeChanged();
    void slotPreferencesUpdated();

    void slotGridCellSizeUnitChanged(const int index);
    void slotGridCellSpacingUnitChanged(const int index);

    void slotGridOffsetUnitChangedX(const int index);
    void slotGridOffsetUnitChangedY(const int index);
    void slotGridOffsetUnitAboutToChangeX();
    void slotGridOffsetUnitAboutToChangeY();

    void slotGridSpacingUnitChangedH(const int index);
    void slotGridSpacingUnitChangedV(const int index);
    void slotGridSpacingUnitAboutToChangeH();
    void slotGridSpacingUnitAboutToChangeV();

Q_SIGNALS:
    void gridValueChanged();
    void guidesValueChanged();
    void showRulersChanged(bool);

private:
    KisGridConfig fetchGuiGridConfig() const;
    void setGridConfigImpl(const KisGridConfig &value);

    KisGuidesConfig fetchGuiGuidesConfig() const;
    void setGuidesConfigImpl(const KisGuidesConfig &value);

    void gridOffsetUnitChanged(const int index);
    void gridSpacingUnitChanged(const int index);

    void updateUiOffsetMinMax();

private:
    Ui::GridConfigWidget *ui;

    struct Private;
    const QScopedPointer<Private> m_d;
    bool m_isGridEnabled {false};

    bool m_isIsometricGridEnabled {true};
};

#endif // GRID_CONFIG_WIDGET_H
