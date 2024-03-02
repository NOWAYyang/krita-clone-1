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
     * @brief imageCreated is emitted whenever a new image is created and registered with
     * the application.
     */
    void imageCreated(Document *image);

    /**
     * @brief imageSaved is emitted whenever a document is saved.
     * @param filename the filename of the document that has been saved.
     * @param image the Document that has been saved
     */
    void imageSaved(const QString &filename, Document *image);

    /**
     * @brief imageIsBeingSaved is emitted whenever a document is about to be saved saved.
     * @param filename the filename of the document that will be saved been saved.
     * Please note, the filename may not mathc to Document filename:
     * - A new Document don't have filename yet at
     * - A Document 'saved as', current filename may not match saving filename
     * @param image the Document about to be saved
     */
    void imageIsBeingSaved(const QString &filename, Document *image);

    /**
     * @brief imageClosed is emitted whenever the last view on an image is closed. The image
     * does not exist anymore in Krita
     * @param filename the filename of the image.
     */
    void imageClosed(const QString &filename);

    /**
     * @brief imageModified is emitted when document modified status change
     * So it could be emitted when a modification is done (and status is 'modified'),
     * or when a modification is undone (and status is back to 'unmodified')
     *
     * Modification made on a document already in 'modified' state won't emit signal
     * => connect imageUpdated() if a signal to track any change on document is needed
     *
     * @param modified the current modified status for document
     * @param image the Document that has been modified
     */
    void imageModified(bool modified, Document *image);

    /**
     * @brief imageUpdated is emitted when document is updated
     *
     * All modifications made on a document, even if already in 'modified' state, will emit signal
     * => connect imageModified() if a signal to track 'modification' status change on document is needed
     *
     * Please note a lot a signals can be emitted and can slow down Krita if executed code behind signal is slow
     *
     * @param image the Document that has been updated
     */
    void imageUpdated(Document *image);

    void imageGuidesUpdated(Document *image);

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

    void imageCreated(KisDocument *document);
    void imageSaved(const QString &filename, KisDocument *document);
    void imageIsBeingSaved(const QString &filename, KisDocument *document);
    void imageModified(bool modified, KisDocument *document);
    void imageUpdated(KisDocument *document);
    void imageGuidesUpdated(KisDocument *document);

    void viewCreated(KisView *view);
    void viewClosed(KisView *view);

    void windowIsBeingCreated(KisMainWindow *window);


private:
    struct Private;
    Private *const d;

};

#endif // LIBKIS_NOTIFIER_H
