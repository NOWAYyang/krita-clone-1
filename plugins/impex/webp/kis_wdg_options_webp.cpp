/*
 * This file is part of Krita
 *
 * SPDX-FileCopyrightText: 2021 L. E. Segovia <amy@amyspark.me>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

#include <webp/encode.h>

#include <kis_properties_configuration.h>

#include "kis_wdg_options_webp.h"

#include "ui_kis_wdg_options_webp.h"

KisWdgOptionsWebP::KisWdgOptionsWebP(QWidget *parent)
    : KisConfigWidget(parent)
    , m_ui(new Ui_KisWdgOptionsWebP())
{
    m_ui->setupUi(this);

    // HACK ALERT!
    // QScrollArea contents are opaque at multiple levels
    // The contents themselves AND the viewport widget
    {
        m_ui->scrollAreaWidgetContents->setAutoFillBackground(false);
        m_ui->scrollAreaWidgetContents->parentWidget()->setAutoFillBackground(false);
    }

#if WEBP_ENCODER_ABI_VERSION < 0x020f
    qMin->setEnabled(false);
    qMax->setEnabled(false);
#endif

    m_ui->preset->addItem(i18nc("WebP presets", "Default"), WEBP_PRESET_DEFAULT);
    m_ui->preset->addItem(i18nc("WebP presets", "Portrait"), WEBP_PRESET_PICTURE);
    m_ui->preset->addItem(i18nc("WebP presets", "Outdoor photo"), WEBP_PRESET_PHOTO);
    m_ui->preset->addItem(i18nc("WebP presets", "Line drawing"), WEBP_PRESET_DRAWING);
    m_ui->preset->addItem(i18nc("WebP presets", "Icon"), WEBP_PRESET_ICON);
    m_ui->preset->addItem(i18nc("WebP presets", "Text"), WEBP_PRESET_TEXT);

    m_ui->filterType->addItem(i18nc("WebP filters", "Simple"), 0);
    m_ui->filterType->addItem(i18nc("WebP filters", "Strong"), 1);

    m_ui->alphaCompression->addItem(i18nc("WebP alpha plane compression", "None"), 0);
    m_ui->alphaCompression->addItem(i18nc("WebP alpha plane compression", "Lossless"),
                              1);

    m_ui->preprocessing->addItem(i18nc("WebP preprocessing filters", "None"), 0);
    m_ui->preprocessing->addItem(
        i18nc("WebP preprocessing filters", "Segment-smooth"),
        1);
    m_ui->preprocessing->addItem(
        i18nc("WebP preprocessing filters", "Pseudo-random dithering"),
        2);

    m_ui->targetPSNR->setDisplayUnit(false);
    m_ui->targetPSNR->setSuffix(" dB");

    m_ui->metaDataFilters->setModel(&m_filterRegistryModel);

    connect(m_ui->preset,
            SIGNAL(currentIndexChanged(int)),
            this,
            SLOT(changePreset(void)));
    connect(m_ui->lossless, SIGNAL(toggled(bool)), this, SLOT(changePreset(void)));
}

void KisWdgOptionsWebP::setConfiguration(const KisPropertiesConfigurationSP cfg)
{
    m_ui->haveAnimation->setChecked(cfg->getBool("haveAnimation", true));

    m_ui->preset->setCurrentIndex(cfg->getInt("preset", 0));
    m_ui->lossless->setChecked(cfg->getBool("lossless", true));
    m_ui->quality->setValue(cfg->getDouble("quality", 75.0));
    m_ui->tradeoff->setValue(cfg->getInt("method", 4));
    m_ui->dithering->setChecked(cfg->getBool("dithering", true));

    m_ui->targetSize->setValue(cfg->getInt("target_size", 0));
    m_ui->targetPSNR->setValue(cfg->getDouble("target_PSNR", 0.0));
    m_ui->segments->setValue(cfg->getInt("segments", 4));
    m_ui->snsStrength->setValue(cfg->getInt("sns_strength", 50));
    m_ui->filterStrength->setValue(cfg->getInt("filter_strength", 60));
    m_ui->filterSharpness->setValue(cfg->getInt("filter_sharpness", 0));
    m_ui->filterType->setCurrentIndex(cfg->getInt("filter_type", 1));
    m_ui->autofilter->setChecked(cfg->getBool("autofilter", false));
    m_ui->alphaCompression->setCurrentIndex(cfg->getInt("alpha_compression", 1));
    m_ui->alphaFiltering->setValue(cfg->getInt("alpha_filtering", 1));
    m_ui->alphaQuality->setValue(cfg->getInt("alpha_quality", 100));
    m_ui->pass->setValue(cfg->getInt("pass", 1));
    m_ui->showCompressed->setChecked(cfg->getBool("show_compressed", false));
    m_ui->preprocessing->setCurrentIndex(cfg->getInt("preprocessing", 0));
    m_ui->partitions->setValue(cfg->getInt("partitions", 0));
    m_ui->partitionLimit->setValue(cfg->getInt("partition_limit", 0));
    m_ui->emulateJPEGSize->setChecked(cfg->getBool("emulate_jpeg_size", false));
    m_ui->threadLevel->setChecked(cfg->getBool("thread_level", false));
    m_ui->lowMemory->setChecked(cfg->getBool("low_memory", false));
    m_ui->nearLossless->setValue(cfg->getInt("near_lossless", 100));
    m_ui->exact->setChecked(cfg->getBool("exact", false));
    m_ui->useSharpYUV->setChecked(cfg->getBool("use_sharp_yuv", false));
#if WEBP_ENCODER_ABI_VERSION >= 0x020f
    m_ui->qMin->setValue(cfg->getInt("qmin", 0));
    m_ui->qMax->setValue(cfg->getInt("qmax", 100));
#endif

    m_ui->exif->setChecked(cfg->getBool("exif", true));
    m_ui->xmp->setChecked(cfg->getBool("xmp", true));
    m_ui->chkMetadata->setChecked(cfg->getBool("storeMetaData", true));
    m_filterRegistryModel.setEnabledFilters(
        cfg->getString("filters").split(','));
}

void KisWdgOptionsWebP::changePreset()
{
    WebPConfig preset;

    if (!WebPConfigPreset(
            &preset,
            static_cast<WebPPreset>(m_ui->preset->currentData().value<int>()),
            static_cast<float>(m_ui->quality->value()))) {
        return;
    }

    if (m_ui->lossless->isChecked()
        && !WebPConfigLosslessPreset(&preset, m_ui->tradeoff->value())) {
        return;
    }

    m_ui->quality->setValue(static_cast<double>(preset.quality));
    m_ui->tradeoff->setValue(preset.method);

    m_ui->targetSize->setValue(preset.target_size);
    m_ui->targetPSNR->setValue(static_cast<double>(preset.target_PSNR));
    m_ui->segments->setValue(preset.segments);
    m_ui->snsStrength->setValue(preset.sns_strength);
    m_ui->filterStrength->setValue(preset.filter_strength);
    m_ui->filterSharpness->setValue(preset.filter_sharpness);
    m_ui->filterType->setCurrentIndex(preset.filter_type);
    m_ui->autofilter->setChecked(preset.autofilter == 1);
    m_ui->alphaCompression->setCurrentIndex(
        m_ui->alphaCompression->findData(preset.alpha_compression));
    m_ui->alphaFiltering->setValue(preset.alpha_filtering);
    m_ui->alphaQuality->setValue(preset.alpha_quality);
    m_ui->pass->setValue(preset.pass);
    m_ui->showCompressed->setChecked(preset.show_compressed == 1);
    m_ui->preprocessing->setCurrentIndex(
        m_ui->preprocessing->findData(preset.preprocessing));
    m_ui->partitions->setValue(preset.partitions);
    m_ui->partitionLimit->setValue(preset.partition_limit);
    m_ui->emulateJPEGSize->setChecked(preset.emulate_jpeg_size == 1);
    m_ui->threadLevel->setChecked(preset.thread_level > 0);
    m_ui->lowMemory->setChecked(preset.low_memory == 1);
    m_ui->nearLossless->setValue(preset.near_lossless);
    m_ui->exact->setChecked(preset.exact == 1);
    m_ui->useSharpYUV->setChecked(preset.use_sharp_yuv);
#if WEBP_ENCODER_ABI_VERSION >= 0x020f
    m_ui->qMin->setValue(preset.qmin);
    m_ui->qMax->setValue(preset.qmax);
#endif
}

KisPropertiesConfigurationSP KisWdgOptionsWebP::configuration() const
{
    KisPropertiesConfigurationSP cfg(new KisPropertiesConfiguration());

    cfg->setProperty("haveAnimation", m_ui->haveAnimation->isChecked());

    cfg->setProperty("preset", m_ui->preset->currentIndex());
    cfg->setProperty("lossless", m_ui->lossless->isChecked());
    cfg->setProperty("quality", m_ui->quality->value());
    cfg->setProperty("method", m_ui->tradeoff->value());
    cfg->setProperty("dithering", m_ui->dithering->isChecked());

    cfg->setProperty("target_size", m_ui->targetSize->value());
    cfg->setProperty("target_PSNR", m_ui->targetPSNR->value());
    cfg->setProperty("segments", m_ui->segments->value());
    cfg->setProperty("sns_strength", m_ui->snsStrength->value());
    cfg->setProperty("filter_strength", m_ui->filterStrength->value());
    cfg->setProperty("filter_sharpness", m_ui->filterSharpness->value());
    cfg->setProperty("filter_type", m_ui->filterType->currentData().value<int>());
    cfg->setProperty("autofilter", m_ui->autofilter->isChecked());
    cfg->setProperty("alpha_compression",
                     m_ui->alphaCompression->currentData().value<int>());
    cfg->setProperty("alpha_filtering", m_ui->alphaFiltering->value());
    cfg->setProperty("alpha_quality", m_ui->alphaQuality->value());
    cfg->setProperty("pass", m_ui->pass->value());
    cfg->setProperty("show_compressed", m_ui->showCompressed->isChecked());
    cfg->setProperty("preprocessing",
                     m_ui->preprocessing->currentData().value<int>());
    cfg->setProperty("partitions", m_ui->partitions->value());
    cfg->setProperty("partition_limit", m_ui->partitionLimit->value());
    cfg->setProperty("emulate_jpeg_size", m_ui->emulateJPEGSize->isChecked());
    cfg->setProperty("thread_level", m_ui->threadLevel->isChecked());
    cfg->setProperty("low_memory", m_ui->lowMemory->isChecked());
    cfg->setProperty("near_lossless", m_ui->nearLossless->value());
    cfg->setProperty("exact", m_ui->exact->isChecked());
    cfg->setProperty("use_sharp_yuv", m_ui->useSharpYUV->isChecked());
#if WEBP_ENCODER_ABI_VERSION >= 0x020f
    cfg->setProperty("qmin", m_ui->qMin->value());
    cfg->setProperty("qmax", m_ui->qMax->value());
#endif

    cfg->setProperty("exif", m_ui->exif->isChecked());
    cfg->setProperty("xmp", m_ui->xmp->isChecked());
    cfg->setProperty("storeMetaData", m_ui->chkMetadata->isChecked());

    QString enabledFilters;
    for (const KisMetaData::Filter *filter :
         m_filterRegistryModel.enabledFilters()) {
        enabledFilters += filter->id() + ',';
    }
    cfg->setProperty("filters", enabledFilters);

    return cfg;
}
