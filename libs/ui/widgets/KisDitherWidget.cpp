/*
 * This file is part of Krita
 *
 * SPDX-FileCopyrightText: 2019 Carl Olsson <carl.olsson@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "KisDitherWidget.h"

#include <kpluginfactory.h>
#include <KoUpdater.h>
#include "kis_filter_configuration.h"
#include "KisResourcesInterface.h"
#include <KisResourceItemChooser.h>
#include <KoColorSet.h>
#include <KoPattern.h>
#include <kis_properties_configuration.h>
#include "KisDitherUtil.h"
#include <KoResourceLoadResult.h>
#include "ui_KisDitherWidget.h"

KisDitherWidget::KisDitherWidget(QWidget* parent)
    : QWidget(parent)
    , m_ui(new Ui_KisDitherWidget())
{
    m_ui->setupUi(this);

    QObject::connect(m_ui->thresholdModeComboBox, QOverload<int>::of(&QComboBox::currentIndexChanged), this, &KisDitherWidget::sigConfigurationItemChanged);

    m_ui->patternIconWidget->setFixedSize(64, 64);
    m_ui->patternIconWidget->setBackgroundColor(Qt::white);
    m_ditherPatternWidget = new KisResourceItemChooser(ResourceType::Patterns, false, this);
    m_ui->patternIconWidget->setPopupWidget(m_ditherPatternWidget);
    QObject::connect(m_ditherPatternWidget, &KisResourceItemChooser::resourceSelected, m_ui->patternIconWidget, &KisIconWidget::setResource);
    QObject::connect(m_ditherPatternWidget, &KisResourceItemChooser::resourceSelected, this, &KisDitherWidget::sigConfigurationItemChanged);

    QObject::connect(m_ui->patternValueModeComboBox, QOverload<int>::of(&QComboBox::currentIndexChanged), this, &KisDitherWidget::sigConfigurationItemChanged);

    m_ui->noiseSeedLineEdit->setValidator(new QIntValidator(this));
    QObject::connect(m_ui->noiseSeedLineEdit, &QLineEdit::textChanged, this, &KisDitherWidget::sigConfigurationItemChanged);

    QObject::connect(m_ui->noiseSeedRandomizeButton, &QToolButton::clicked, [this](){
        m_ui->noiseSeedLineEdit->setText(QString::number(rand()));
    });

    m_ui->spreadSpinBox->setPrefix(QString("%1  ").arg(i18n("Spread:")));
    m_ui->spreadSpinBox->setRange(0.0, 1.0, 3);
    m_ui->spreadSpinBox->setSingleStep(0.125);
    QObject::connect(m_ui->spreadSpinBox, QOverload<double>::of(&KisDoubleSliderSpinBox::valueChanged), this, &KisDitherWidget::sigConfigurationItemChanged);
}

KisDitherWidget::~KisDitherWidget()
{
}

void KisDitherWidget::setConfiguration(const KisFilterConfiguration &config, const QString &prefix)
{
    m_ui->thresholdModeComboBox->setCurrentIndex(config.getInt(prefix + "thresholdMode"));

    auto source = config.resourcesInterface()->source<KoPattern>(ResourceType::Patterns);
    QString patternMD5 = config.getString(prefix + "md5sum");
    QString patternName = config.getString(prefix + "pattern");
    KoPatternSP pattern = source.bestMatch(patternMD5, "", patternName);

    if (pattern) m_ditherPatternWidget->setCurrentResource(pattern);
    m_ui->patternValueModeComboBox->setCurrentIndex(config.getInt(prefix + "patternValueMode"));
    m_ui->noiseSeedLineEdit->setText(QString::number(config.getInt(prefix + "noiseSeed")));
    m_ui->spreadSpinBox->setValue(config.getDouble(prefix + "spread"));
}

void KisDitherWidget::configuration(KisPropertiesConfiguration &config, const QString &prefix) const
{
    config.setProperty(prefix + "thresholdMode",m_ui->thresholdModeComboBox->currentIndex());
    if (m_ditherPatternWidget->currentResource()) config.setProperty(prefix + "pattern", QVariant(m_ditherPatternWidget->currentResource()->name()));
    config.setProperty(prefix + "patternValueMode", m_ui->patternValueModeComboBox->currentIndex());
    config.setProperty(prefix + "noiseSeed", m_ui->noiseSeedLineEdit->text().toInt());
    config.setProperty(prefix + "spread", m_ui->spreadSpinBox->value());
}

void KisDitherWidget::factoryConfiguration(KisPropertiesConfiguration &config, const QString &prefix)
{
    config.setProperty(prefix + "thresholdMode", KisDitherUtil::ThresholdMode::Pattern);
    config.setProperty(prefix + "pattern", "DITH 0202 GEN ");
    config.setProperty(prefix + "patternValueMode", KisDitherUtil::PatternValueMode::Auto);
    config.setProperty(prefix + "noiseSeed", rand());
    config.setProperty(prefix + "spread", 1.0);
}

QList<KoResourceLoadResult> KisDitherWidget::prepareLinkedResources(const KisFilterConfiguration &config, const QString &prefix, KisResourcesInterfaceSP resourcesInterface)
{
    auto source = resourcesInterface->source<KoPattern>(ResourceType::Patterns);

    QString patternMD5 = config.getString(prefix + "md5sum");
    QString patternName = config.getString(prefix + "pattern");

    return {source.bestMatchLoadResult(patternMD5, "", patternName)};
}
