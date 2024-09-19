/*
 * This file is part of Krita
 *
 * SPDX-FileCopyrightText: 2021 L. E. Segovia <amy@amyspark.me>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

#ifndef DLG_WEBP_EXPORT_H
#define DLG_WEBP_EXPORT_H

#include <kis_config_widget.h>
#include <kis_meta_data_filter_registry_model.h>

class Ui_KisWdgOptionsWebP;

class KisWdgOptionsWebP : public KisConfigWidget
{
    Q_OBJECT

public:
    KisWdgOptionsWebP(QWidget *parent);
    ~KisWdgOptionsWebP();

    void setConfiguration(const KisPropertiesConfigurationSP cfg) override;
    KisPropertiesConfigurationSP configuration() const override;
private Q_SLOTS:
    void changePreset();

private:
    KisMetaData::FilterRegistryModel m_filterRegistryModel;
    QScopedPointer<Ui_KisWdgOptionsWebP> m_ui;
};

#endif // DLG_WEBP_EXPORT_H
