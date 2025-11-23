/*
 *  SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "KisToggleDockerAction.h"


#include "kis_signals_blocker.h"

KisToggleDockerAction::KisToggleDockerAction()
    : KisAction()
{
    m_state = false;
    setChecked(false);
    connect(this, SIGNAL(toggled(bool)), this, SLOT(dockerVisibilityChangeRequested(bool)));
}

KisToggleDockerAction::~KisToggleDockerAction()
{
}

void KisToggleDockerAction::dockerVisibilityChanged(bool state)
{
    KisSignalsBlocker b(this);
    if (state != m_state) {
        m_state = state;
        setChecked(state);
    }
}

void KisToggleDockerAction::dockerVisibilityChangeRequested(bool state)
{
    if (state != m_state) {
        m_state = state;
        emit sigToggleDocker();
    }
}

