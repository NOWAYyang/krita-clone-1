/*
 *  SPDX-FileCopyrightText: 2016 Boudewijn Rempt <boud@valdyas.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#include "Notifier.h"
#include <KisApplication.h>
#include <KisPart.h>
#include <kis_config_notifier.h>
#include <KoColor.h>
#include "View.h"
#include "Window.h"
#include "Document.h"
#include "ManagedColor.h"
#include "Resource.h"
#include "Node.h"
#include "MirrorAxisConfig.h"

struct Notifier::Private {
    Private() {}
    bool active {true};
};

Notifier::Notifier(QObject *parent)
    : QObject(parent)
    , d(new Private)
{
    connect(qApp, SIGNAL(aboutToQuit()), SIGNAL(applicationClosing()));

    connect(KisPart::instance(), SIGNAL(sigDocumentAdded(KisDocument*)), SLOT(slotDocumentCreated(KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentSaved(QString, KisDocument*)), SLOT(slotDocumentSaved(QString, KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentIsBeingSaved(QString, KisDocument*)), SLOT(slotDocumentIsBeingSaved(QString, KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentRemoved(QString)), SLOT(slotDocumentClosed(QString)));
    connect(KisPart::instance(), SIGNAL(sigDocumentModified(bool, KisDocument*)), SLOT(slotDocumentModified(bool, KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentUpdated(KisDocument*)), SLOT(slotDocumentUpdated(KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentGuidesConfigUpdated(KisDocument*)), SLOT(slotDocumentGuidesUpdated(KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentGridConfigUpdated(KisDocument*)), SLOT(slotDocumentGridUpdated(KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentAudioLevelUpdated(KisDocument*)), SLOT(slotDocumentAudioLevelUpdated(KisDocument*)));
    connect(KisPart::instance(), SIGNAL(sigDocumentAudioTracksUpdated(KisDocument*)), SLOT(slotDocumentAudioTracksUpdated(KisDocument*)));

    connect(KisPart::instance(), SIGNAL(sigViewAdded(KisView*)), SLOT(viewCreated(KisView*)));
    connect(KisPart::instance(), SIGNAL(sigViewRemoved(KisView*)), SLOT(viewClosed(KisView*)));
    connect(KisPart::instance(), SIGNAL(sigViewChanged(KisView*)), SLOT(slotViewChanged(KisView*)));

    connect(KisPart::instance(), SIGNAL(sigViewMirrorChanged(KisView *)), SLOT(slotViewMirrorChanged(KisView *)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushForegroundColorChanged(KisView *, KoColor)), SLOT(slotViewBrushForegroundColorChanged(KisView *, KoColor)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushForegroundColorUsed(KisView *, KoColor)), SLOT(slotViewBrushForegroundColorUsed(KisView *, KoColor)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushBackgroundColorChanged(KisView *, KoColor)), SLOT(slotViewBrushBackgroundColorChanged(KisView *, KoColor)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushOpacityChanged(KisView *, qreal)), SLOT(slotViewBrushOpacityChanged(KisView *, qreal)));
    connect(KisPart::instance(), SIGNAL(sigViewResourceGradientChanged(KisView *, KoAbstractGradientSP)), SLOT(slotViewResourceGradientChanged(KisView *, KoAbstractGradientSP)));
    connect(KisPart::instance(), SIGNAL(sigViewResourcePatternChanged(KisView *, KoPatternSP)), SLOT(slotViewResourcePatternChanged(KisView *, KoPatternSP)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushPresetChanged(KisView *, KisPaintOpPresetSP)), SLOT(slotViewBrushPresetChanged(KisView *, KisPaintOpPresetSP)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushBlendingModeChanged(KisView *, QString)), SLOT(slotViewBrushBlendingModeChanged(KisView *, QString)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushEraserModeChanged(KisView *, bool)), SLOT(slotViewBrushEraserModeChanged(KisView *, bool)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushFlowChanged(KisView *, qreal)), SLOT(slotViewBrushFlowChanged(KisView *, qreal)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushSizeChanged(KisView *, qreal)), SLOT(slotViewBrushSizeChanged(KisView *, qreal)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushRotationChanged(KisView *, qreal)), SLOT(slotViewBrushRotationChanged(KisView *, qreal)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushPatternSizeChanged(KisView *, qreal)), SLOT(slotViewBrushPatternSizeChanged(KisView *, qreal)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushGlobalAlphaLockChanged(KisView *, bool)), SLOT(slotViewBrushGlobalAlphaLockChanged(KisView *, bool)));
    connect(KisPart::instance(), SIGNAL(sigViewBrushDisabledPressureChanged(KisView *, bool)), SLOT(slotViewBrushDisabledPressureChanged(KisView *, bool)));

    connect(KisPart::instance(), SIGNAL(sigViewHDRExposureChanged(KisView *, float)), SLOT(slotViewHDRExposureChanged(KisView *, float)));
    connect(KisPart::instance(), SIGNAL(sigViewHDRGammaChanged(KisView *, float)), SLOT(slotViewHDRGammaChanged(KisView *, float)));
    connect(KisPart::instance(), SIGNAL(sigViewNodeChanged(KisView *, const KisImageSP, const KisNodeSP)), SLOT(slotViewNodeChanged(KisView *, const KisImageSP, const KisNodeSP)));

    connect(KisPart::instance(), SIGNAL(sigMainWindowIsBeingCreated(KisMainWindow*)), SLOT(windowIsBeingCreated(KisMainWindow*)));
    connect(KisPart::instance(), SIGNAL(sigMainWindowCreated()), SIGNAL(windowCreated()));

    connect(KisConfigNotifier::instance(), SIGNAL(configChanged()), SIGNAL(configurationChanged()));

    blockSignals(false);
}


Notifier::~Notifier()
{
    delete d;
}

bool Notifier::active() const
{
    return d->active;
}

void Notifier::setActive(bool value)
{
    d->active = value;
    blockSignals(!value);
}

void Notifier::slotDocumentCreated(KisDocument* document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit imageCreated(doc);
    emit documentCreated(doc);
    delete doc;
}

void Notifier::slotDocumentSaved(const QString &filename, KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit imageSaved(filename);
    emit documentSaved(filename, doc);
    delete doc;
}

void Notifier::slotDocumentIsBeingSaved(const QString &filename, KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentIsBeingSaved(filename, doc);
    delete doc;
}

void Notifier::slotDocumentModified(bool modified, KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentModified(modified, doc);
    delete doc;
}

void Notifier::slotDocumentClosed(const QString &filename)
{
    emit imageClosed(filename);
    emit documentClosed(filename);
}

void Notifier::slotDocumentUpdated(KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentGuidesUpdated(KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentGuidesUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentGridUpdated(KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentGridUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentAudioLevelUpdated(KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentAudioLevelUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentAudioTracksUpdated(KisDocument *document)
{
    if (document->fileBatchMode()) {
        return;
    }
    Document *doc = new Document(document, false);
    emit documentAudioTracksUpdated(doc);
    delete doc;
}

void Notifier::viewCreated(KisView *view)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewCreated(v);
    delete v;
}

void Notifier::viewClosed(KisView *view)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewClosed(v);
    delete v;
}

void Notifier::slotViewChanged(KisView *view)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewChanged(v);
    delete v;
}

void Notifier::slotViewMirrorChanged(KisView *view)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    KisMirrorAxisConfig *tmpConfig = new KisMirrorAxisConfig(view->document()->mirrorAxisConfig());
    MirrorAxisConfig *mirrorAxisConfig = new MirrorAxisConfig(tmpConfig);
    emit viewMirrorChanged(mirrorAxisConfig, v);
    delete mirrorAxisConfig;
    delete tmpConfig;
    delete v;
}

void Notifier::slotViewBrushForegroundColorChanged(KisView *view, const KoColor &color)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    ManagedColor *managedColor = new ManagedColor(color);
    emit viewBrushForegroundColorChanged(managedColor, v);
    delete managedColor;
    delete v;
}

void Notifier::slotViewBrushForegroundColorUsed(KisView *view, const KoColor &color)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    ManagedColor *managedColor = new ManagedColor(color);
    emit viewBrushForegroundColorUsed(managedColor, v);
    delete managedColor;
    delete v;
}

void Notifier::slotViewBrushBackgroundColorChanged(KisView *view, const KoColor &color)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    ManagedColor *managedColor = new ManagedColor(color);
    emit viewBrushBackgroundColorChanged(managedColor, v);
    delete managedColor;
    delete v;
}

void Notifier::slotViewBrushOpacityChanged(KisView *view, qreal opacity)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushOpacityChanged(opacity, v);
    delete v;
}

void Notifier::slotViewResourceGradientChanged(KisView *view, const KoAbstractGradientSP resource)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    Resource *r = new Resource(resource, ResourceType::Gradients);
    emit viewResourceGradientChanged(r, v);
    delete r;
    delete v;
}

void Notifier::slotViewResourcePatternChanged(KisView *view, const KoPatternSP resource)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    Resource *r = new Resource(resource, ResourceType::Patterns);
    emit viewResourcePatternChanged(r, v);
    delete r;
    delete v;
}

void Notifier::slotViewBrushPresetChanged(KisView *view, const KisPaintOpPresetSP resource)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    Resource *r = new Resource(resource, ResourceType::PaintOpPresets);
    emit viewBrushPresetChanged(r, v);
    delete r;
    delete v;
}

void Notifier::slotViewBrushBlendingModeChanged(KisView *view, const QString &blendingMode)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushBlendingModeChanged(blendingMode, v);
    delete v;
}

void Notifier::slotViewBrushEraserModeChanged(KisView *view, const bool eraserModeActive)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushEraserModeChanged(eraserModeActive, v);
    delete v;
}

void Notifier::slotViewBrushFlowChanged(KisView *view, qreal flow)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushFlowChanged(flow, v);
    delete v;
}

void Notifier::slotViewBrushSizeChanged(KisView *view, qreal size)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushSizeChanged(size, v);
    delete v;
}

void Notifier::slotViewBrushRotationChanged(KisView *view, qreal rotation)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushRotationChanged(rotation, v);
    delete v;
}

void Notifier::slotViewBrushPatternSizeChanged(KisView *view, qreal size)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushPatternSizeChanged(size, v);
    delete v;
}

void Notifier::slotViewBrushGlobalAlphaLockChanged(KisView *view, bool isLocked)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushGlobalAlphaLockChanged(isLocked, v);
    delete v;
}

void Notifier::slotViewBrushDisabledPressureChanged(KisView *view, bool isDisabled)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewBrushDisabledPressureChanged(isDisabled, v);
    delete v;
}

void Notifier::slotViewHDRExposureChanged(KisView *view, float hdrExposure)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewHDRExposureChanged(hdrExposure, v);
    delete v;
}

void Notifier::slotViewHDRGammaChanged(KisView *view, float hdrGamma)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    View *v = new View(view);
    emit viewHDRGammaChanged(hdrGamma, v);
    delete v;
}

void Notifier::slotViewNodeChanged(KisView *view, const KisImageSP image, const KisNodeSP node)
{
    if (view->document()->fileBatchMode()) {
        return;
    }
    Node *n = Node::createNode(image, node);
    if (!n) {
        // can occur when a new document is created
        delete n;
        return;
    }
    View *v = new View(view);
    emit viewNodeChanged(n, v);
    delete v;
    delete n;
}

void Notifier::windowIsBeingCreated(KisMainWindow *window)
{
    Window *w = new Window(window);
    emit windowIsBeingCreated(w);
    delete w;
}
