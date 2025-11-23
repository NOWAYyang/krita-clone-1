/*
 *  SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#ifndef KIS_TOGGLE_DOCKER_ACTION_H
#define KIS_TOGGLE_DOCKER_ACTION_H

#include <QObject>
#include <kritaui_export.h>
#include <kis_action.h>

class KRITAUI_EXPORT KisToggleDockerAction :  public KisAction
{
     Q_OBJECT
public:
    KisToggleDockerAction();
    ~KisToggleDockerAction() override;

    void setDockerName(QString name);
    
public Q_SLOTS:
    void dockerVisibilityChanged(bool);
    void dockerVisibilityChangeRequested(bool);



Q_SIGNALS:
    void sigToggleDocker();



private:
    bool m_state {false};
};

#endif // KIS_TOGGLE_DOCKER_ACTION_H
