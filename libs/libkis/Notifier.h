/*
 *  SPDX-FileCopyrightText: 2016 Boudewijn Rempt <boud@valdyas.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#ifndef LIBKIS_NOTIFIER_H
#define LIBKIS_NOTIFIER_H

#include <QObject>

#include "kritalibkis_export.h"
#include <kis_types.h>
#include "libkis.h"
#include <KisView.h>

class KisMainWindow;
class KisDocument;

/**
 * The Notifier can be used to be informed of state changes in the Krita application.
 */
class KRITALIBKIS_EXPORT Notifier : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(Notifier)

    Q_PROPERTY(bool Active READ active WRITE setActive)

public:
    explicit Notifier(QObject *parent = 0);
    ~Notifier() override;

    /**
     * @return true if the Notifier is active.
     */
    bool active() const;
    
    /**
     * Enable or disable the Notifier
     */
    void setActive(bool value);

Q_SIGNALS:

    /**
     * @brief applicationClosing is emitted when the application is about to close. This
     * happens after any documents and windows are closed.
     */
    void applicationClosing();

    /**
     * @brief DEPRECATED - use documentCreated() instead
     */
    void imageCreated(Document *image);

    /**
     * @brief documentCreated is emitted whenever a new document is created and registered with
     * the application.
     */
    void documentCreated(Document *document);

    /**
     * @brief DEPRECATED - use documentSaved() instead
     */
    void imageSaved(const QString &filename);

    /**
     * @brief documentSaved is emitted whenever a document is saved.
     * @param filename the filename of the document that has been saved.
     * @param document the Document that has been saved
     */
    void documentSaved(const QString &filename, Document *document);

    /**
     * @brief documentIsBeingSaved is emitted whenever a document is about to be saved saved.
     * @param filename the filename of the document that will be saved been saved.
     * Please note, the filename may not mathc to Document filename:
     * - A new Document don't have filename yet at
     * - A Document 'saved as', current filename may not match saving filename
     * @param document the Document about to be saved
     */
    void documentIsBeingSaved(const QString &filename, Document *document);

    /**
     * @brief DEPRECATED - use documentClosed() instead
     */
    void imageClosed(const QString &filename);

    /**
     * @brief documentClosed is emitted whenever the last view on a document is closed.
     * The document does not exist anymore in Krita
     * @param filename the filename of the document.
     */
    void documentClosed(const QString &filename);

    /**
     * @brief documentModified is emitted when document modified status change
     * So it could be emitted when a modification is done (and status is 'modified'),
     * or when a modification is undone (and status is back to 'unmodified')
     *
     * Modification made on a document already in 'modified' state won't emit signal
     * => connect imageUpdated() if a signal to track any change on document is needed
     *
     * @param modified the current modified status for document
     * @param document the Document that has been modified
     */
    void documentModified(bool modified, Document *document);

    /**
     * @brief documentUpdated is emitted when document is updated
     *
     * All modifications made on a document, even if already in 'modified' state, will emit signal
     * => connect imageModified() if a signal to track 'modification' status change on document is needed
     *
     * Please note a lot a signals can be emitted and can slow down Krita if executed code behind signal is slow
     * To reduce workload, the signal is behind a compressor with a delay of 250ms
     * This means that signal is emitted 250ms after the last document update
     *
     * @param document the Document that has been updated
     */
    void documentUpdated(Document *document);

    /**
     * @brief documentGuidesUpdated is emitted when guides configuration for document is modified
     * Configuration can be a guides themselves, guides color, guide line type, guide snap, ...
     *
     * @param document the Document that has been updated
     */
    void documentGuidesUpdated(Document *image);

    /**
     * @brief documentGridUpdated is emitted when grid configuration for document is modified
     *
     * @param document the Document that has been updated
     */
    void documentGridUpdated(Document *document);

    /**
     * @brief documentAudioLevelUpdated is emitted when document audio volume is modified
     *
     * @param document the Document for which audio level has been updated
     */
    void documentAudioLevelUpdated(Document *document);

    /**
     * @brief documentAudioTracksUpdated is emitted when document audio tracks list has been modified (file added/removed)
     *
     * @param document the Document for which audio tracks list has been updated
     */
    void documentAudioTracksUpdated(Document *document);

    /**
     * @brief viewCreated is emitted whenever a new view is created.
     * @param view the view
     */
    void viewCreated(View *view);

    /**
     * @brief viewClosed is emitted whenever a view is closed
     * @param view the view
     */
    void viewClosed(View *view);

    /**
     * @brief windowCreated is emitted whenever a window is being created
     * @param window the window; this is called from the constructor of the window, before the xmlgui file is loaded
     */
    void windowIsBeingCreated(Window *window);

    /**
     * @brief windowIsCreated is emitted after main window is completely created
     */
    void windowCreated();

    /**
     * @brief configurationChanged is emitted every time Krita's configuration
     * has changed.
     */
    void configurationChanged();

private Q_SLOTS:

    void slotDocumentCreated(KisDocument *document);
    void slotDocumentClosed(const QString &filename);
    void slotDocumentSaved(const QString &filename, KisDocument *document);
    void slotDocumentIsBeingSaved(const QString &filename, KisDocument *document);
    void slotDocumentModified(bool modified, KisDocument *document);
    void slotDocumentUpdated(KisDocument *document);
    void slotDocumentGuidesUpdated(KisDocument *document);
    void slotDocumentGridUpdated(KisDocument *document);
    void slotDocumentAudioLevelUpdated(KisDocument *document);
    void slotDocumentAudioTracksUpdated(KisDocument *document);

    void viewCreated(KisView *view);
    void viewClosed(KisView *view);

    void windowIsBeingCreated(KisMainWindow *window);

private:
    struct Private;
    Private *const d;

};

#endif // LIBKIS_NOTIFIER_H
