/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef _UNITCONVERTER_DOCK_H_
#define _UNITCONVERTER_DOCK_H_

#include <QDockWidget>
#include <KoCanvasObserverBase.h>
#include "kis_signal_auto_connection.h"

class KisCanvas2;
class UnitConverterDockerWidget;
class KisSignalAutoConnection;

class UnitConverterDockerDock : public QDockWidget, public KoCanvasObserverBase {
    Q_OBJECT

public:
    UnitConverterDockerDock();
    ~UnitConverterDockerDock() override;
    QString observerName() override { return "UnitConverterDockerDock"; }
    void setCanvas(KoCanvasBase *canvas) override;
    void unsetCanvas() override;

private Q_SLOTS:
    void viewChanged();

private:
    UnitConverterDockerWidget *m_configWidget;
    QPointer<KisCanvas2> m_canvas;
    KisSignalAutoConnectionsStore m_canvasConnections;
};


#endif
