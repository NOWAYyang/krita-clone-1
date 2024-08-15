/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef _UNITCONVERTER_DOCKER_H_
#define _UNITCONVERTER_DOCKER_H_

#include <QObject>
#include <QVariant>

class KisViewManager;

/**
 * Template of view plugin
 */
class UnitConverterDockerPlugin : public QObject
{
    Q_OBJECT
    public:
        UnitConverterDockerPlugin(QObject *parent, const QVariantList &);
        ~UnitConverterDockerPlugin() override;
};

#endif
