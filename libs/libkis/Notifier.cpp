/*
 *  SPDX-FileCopyrightText: 2016 Boudewijn Rempt <boud@valdyas.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#include "Notifier.h"
#include <KisApplication.h>
#include <KisPart.h>
#include <kis_config_notifier.h>
#include "View.h"
#include "Window.h"
#include "Document.h"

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
    Document *doc = new Document(document, false);
    emit imageCreated(doc);
    emit documentCreated(doc);
    delete doc;
}

void Notifier::slotDocumentSaved(const QString &filename, KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit imageSaved(filename);
    emit documentSaved(filename, doc);
    delete doc;
}

void Notifier::slotDocumentIsBeingSaved(const QString &filename, KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit documentIsBeingSaved(filename, doc);
    delete doc;
}

void Notifier::slotDocumentModified(bool modified, KisDocument *document)
{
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
    Document *doc = new Document(document, false);
    emit documentUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentGuidesUpdated(KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit documentGuidesUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentGridUpdated(KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit documentGridUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentAudioLevelUpdated(KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit documentAudioLevelUpdated(doc);
    delete doc;
}

void Notifier::slotDocumentAudioTracksUpdated(KisDocument *document)
{
    Document *doc = new Document(document, false);
    emit documentAudioTracksUpdated(doc);
    delete doc;
}

void Notifier::viewCreated(KisView *view)
{
    View *v = new View(view);
    emit viewCreated(v);
    delete v;
}

void Notifier::viewClosed(KisView *view)
{
    View *v = new View(view);
    emit viewClosed(v);
    delete v;
}

void Notifier::windowIsBeingCreated(KisMainWindow *window)
{
    Window *w = new Window(window);
    emit windowIsBeingCreated(w);
    delete w;
}

