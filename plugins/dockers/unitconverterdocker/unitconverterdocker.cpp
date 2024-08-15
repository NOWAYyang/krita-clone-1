/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

#include "unitconverterdocker.h"
#include "unitconverterdocker_dock.h"

#include <kpluginfactory.h>

#include <KoDockFactoryBase.h>
#include <KoDockRegistry.h>

K_PLUGIN_FACTORY_WITH_JSON(UnitConverterDockerPluginFactory, "krita_unitconverterdocker.json", registerPlugin<UnitConverterDockerPlugin>();)

class UnitConverterDockerDockFactory : public KoDockFactoryBase {
public:
    UnitConverterDockerDockFactory()
    {
    }

    QString id() const override
    {
        return QString( "UnitConverterDocker" );
    }

    virtual Qt::DockWidgetArea defaultDockWidgetArea() const
    {
        return Qt::RightDockWidgetArea;
    }

    QDockWidget* createDockWidget() override
    {
        UnitConverterDockerDock * dockWidget = new UnitConverterDockerDock();
        dockWidget->setObjectName(id());

        return dockWidget;
    }

    DockPosition defaultDockPosition() const override
    {
        return DockMinimized;
    }
private:


};


UnitConverterDockerPlugin::UnitConverterDockerPlugin(QObject *parent, const QVariantList &)
    : QObject(parent)
{
    KoDockRegistry::instance()->add(new UnitConverterDockerDockFactory());
}

UnitConverterDockerPlugin::~UnitConverterDockerPlugin()
{
}

#include "unitconverterdocker.moc"
