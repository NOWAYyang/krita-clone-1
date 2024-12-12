/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "unitconverterdocker_dock.h"
#include <klocalizedstring.h>

#include "kis_canvas2.h"
#include "kis_zoom_manager.h"
#include "KisViewManager.h"
#include "unitconverter_docker_widget.h"

#include <KoToolProxy.h>
#include <KoShapeManager.h>
#include <KoZoomMode.h>
#include <KoCanvasResourceProvider.h>

UnitConverterDockerDock::UnitConverterDockerDock( )
    : QDockWidget(i18n("Unit Converter"))
    , m_canvas(0)
{
    m_configWidget = new UnitConverterDockerWidget(this);
    setWidget(m_configWidget);
    setEnabled(m_canvas);
}

UnitConverterDockerDock::~UnitConverterDockerDock()
{
}

void UnitConverterDockerDock::setCanvas(KoCanvasBase * canvas)
{
    if(canvas && m_canvas == canvas)
        return;

    if (m_canvas) {
        m_canvasConnections.clear();
        m_canvas->disconnectCanvasObserver(this);
        m_canvas->image()->disconnect(this);
    }

    m_canvas = canvas ? dynamic_cast<KisCanvas2*>(canvas) : 0;
    setEnabled(m_canvas);

    if (m_canvas && m_canvas->image()) {
        m_canvas->image();

        m_canvasConnections.addUniqueConnection(m_canvas->image(),
                                                SIGNAL(sigResolutionChanged(double, double)),
                                                m_configWidget,
                                                SLOT(updateUI()));
        m_canvasConnections.addUniqueConnection(m_canvas->image(),
                                                SIGNAL(sigSizeChanged(QPointF, QPointF)),
                                                m_configWidget,
                                                SLOT(updateUI()));
        m_canvasConnections.addUniqueConnection(m_canvas->imageView()->zoomManager()->zoomController(),
                                                SIGNAL(zoomChanged(KoZoomMode::Mode, qreal)),
                                                m_configWidget,
                                                SLOT(updateUIZoomValue(KoZoomMode::Mode, qreal)));
        m_canvasConnections.addUniqueConnection(m_canvas->imageView()->zoomManager()->zoomController(),
                                                SIGNAL(canvasMappingModeChanged(bool)),
                                                m_configWidget,
                                                SLOT(updateUIZoomMappingMode(bool)));
        m_canvasConnections.addUniqueConnection(m_canvas->viewManager(),
                                                SIGNAL(viewChanged()),
                                                this,
                                                SLOT(viewChanged()));
        m_configWidget->updateUI();
    }
}

void UnitConverterDockerDock::unsetCanvas()
{
    setCanvas(0);
}

void UnitConverterDockerDock::viewChanged()
{
    m_configWidget->updateUIZoomValue(KoZoomMode::Mode:: ZOOM_CONSTANT, m_canvas->imageView()->zoomManager()->zoomUnscaled());
    m_configWidget->updateUIZoomMappingMode(m_canvas->imageView()->zoomManager()->canvasMappingMode());
}
