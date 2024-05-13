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
#include <KisDocument.h>
#include <KisView.h>
#include <KoPattern.h>
#include <KoAbstractGradient.h>

class ManagedColor;
class KisMainWindow;
class KisDocument;
class KoColor;
class MirrorAxisConfig;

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
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param filename the filename of the document that has been saved.
     * @param document the Document that has been saved
     */
    void documentSaved(const QString &filename, Document *document);

    /**
     * @brief documentIsBeingSaved is emitted whenever a document is about to be saved saved.
     *
     * Note: If document is in batch mode, signal is not emitted
     *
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
     *
     * Note: If document is in batch mode, signal is not emitted
     *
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
     * Note: If document is in batch mode, signal is not emitted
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
     * To reduce workload, the signal is behind a POSTPONE compressor with a delay of 250ms
     * This means that signal is emitted 250ms after the last document update
     *
     * ```
     * Example:
     *     0       0      Modify document (1)
     *  +125ms   125ms    Modify document (2)
     *  +250ms   375ms    Emit signal
     * ```
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param document the Document that has been updated
     */
    void documentUpdated(Document *document);

    /**
     * @brief documentGuidesUpdated is emitted when guides configuration for document is modified
     * Configuration can be a guides themselves, guides color, guide line type, guide snap, ...
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param document the Document that has been updated
     */
    void documentGuidesUpdated(Document *image);

    /**
     * @brief documentGridUpdated is emitted when grid configuration for document is modified
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param document the Document that has been updated
     */
    void documentGridUpdated(Document *document);

    /**
     * @brief documentAudioLevelUpdated is emitted when document audio volume is modified
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param document the Document for which audio level has been updated
     */
    void documentAudioLevelUpdated(Document *document);

    /**
     * @brief documentAudioTracksUpdated is emitted when document audio tracks list has been modified (file added/removed)
     *
     * Note: If document is in batch mode, signal is not emitted
     *
     * @param document the Document for which audio tracks list has been updated
     */
    void documentAudioTracksUpdated(Document *document);

    /**
     * @brief viewCreated is emitted whenever a new view is created.
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param view the view
     */
    void viewCreated(View *view);

    /**
     * @brief viewClosed is emitted whenever a view is closed
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param view the view
     */
    void viewClosed(View *view);


    /**
     * @brief viewChanged is emitted when current active view is changed
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param view the view
     */
    void viewChanged(View *view);

    /**
     * @brief viewForegroundColorChanged is emitted when current foreground color is modified
     *
     * Please note a lot a signals can be emitted and can slow down Krita if executed code behind signal is slow
     * To reduce workload, the signal is behind a FIRST_ACTIVE compressor with a delay of 75ms
     * This means that signal is emitted every 75ms
     *
     * ```
     * Example:
     *     0       0      Change color (1)
     *             0ms    Emit signalbe
     *  +50ms     50ms    Change color (2)
     *            75ms    Emit signal
     *  +50ms    100ms    Change color (3)
     *  +25ms    125ms    Change color (4)
     *  +10ms    135ms    Change color (5)
     *  +10ms    145ms    Change color (6)
     *           150ms    Emit signal
     *  +10ms    155ms    Change color (6)
     *           225ms    Emit signal
     * ```
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param managedColor the current foreground value when signal is emitted
     * @param view the view on which color has been modified
     */
    void viewBrushForegroundColorChanged(ManagedColor *managedColor, View *view);

    /**
     * @brief viewBackgroundColorChanged is emitted when current background color is modified
     *
     * Please note a lot a signals can be emitted and can slow down Krita if executed code behind signal is slow
     * To reduce workload, the signal is behind a FIRST_ACTIVE compressor with a delay of 75ms
     * This means that signal is emitted every 75ms
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param managedColor the current background value when signal is emitted
     * @param view the view on which color has been modified
     */
    void viewBrushBackgroundColorChanged(ManagedColor *managedColor, View *view);

    /**
     * @brief viewBrushForegroundColorUsed is emitted the first time current color is used to paint
     *
     * Note:
     * - If view's document is in batch mode, signal is not emitted
     * - A color C1 used to paint, then a color C2 is selected (and used or not used) and then C1 selected and used
     * again will emit the signal
     *
     * @param managedColor the current background value when signal is emitted
     * @param view the view on which color has been modified
     */
    void viewBrushForegroundColorUsed(ManagedColor *managedColor, View *view);

    /**
     * @brief viewMirrorChanged is emitted when current mirror mode is modified in any way
     * It can be activation, position, lock status, ...
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param view the view on which mirror mode has been modified
     */
    void viewMirrorChanged(MirrorAxisConfig *mirrorAxisConfig, View *view);

    /**
     * @brief viewBrushOpacityChanged is emitted when current brush opacity is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param opacity the current opacity defined for brush
     * @param view the view on which brush property has been modified
     */
    void viewBrushOpacityChanged(qreal opacity, View *view);

    /**
     * @brief viewBrushPresetChanged is emitted when current brush preset is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param resource the current preset defined for brush (Resource type = 'preset')
     * @param view the view on which brush property has been modified
     */
    void viewBrushPresetChanged(Resource *resource, View *view);

    /**
     * @brief viewBrushBlendingModeChanged is emitted when current brush blending mode is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param blendingMode the current blending mode mode for current brush
     * @param view the view on which brush property has been modified
     */
    void viewBrushBlendingModeChanged(const QString &blendingMode, View *view);

    /**
     * @brief viewBrushEraserModeChanged is emitted when current brush eraser mode is activated/deactivated
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param eraserModeActive True if eraser mode is active, False otherwise
     * @param view the view on which brush property has been modified
     */
    void viewBrushEraserModeChanged(const bool eraserModeActive, View *view);

    /**
     * @brief viewBrushFlowChanged is emitted when current brush flow is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param flow the current flow value for current brush
     * @param view the view on which brush property has been modified
     */
    void viewBrushFlowChanged(qreal flow, View *view);

    /**
     * @brief viewBrushSizeChanged is emitted when current brush size is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param size the current size value for current brush
     * @param view the view on which brush property has been modified
     */
    void viewBrushSizeChanged(qreal size, View *view);

    /**
     * @brief viewBrushRotationChanged is emitted when current brush rotation is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param rotation the current rotation value for current brush (provided in degrees)
     * @param view the view on which brush property has been modified
     */
    void viewBrushRotationChanged(qreal rotation, View *view);

    /**
     * @brief viewBrushPatternSizeChanged is emitted when current brush pattern size is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param size the current pattern size value for current brush (1.00 = 100%)
     * @param view the view on which brush property has been modified
     */
    void viewBrushPatternSizeChanged(qreal size, View *view);

    /**
     * @brief viewBrushGlobalAlphaLockChanged is emitted when current brush global alpha lock is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param isLocked True if the current global alpha is locked for current brush, otherwise False
     * @param view the view on which brush property has been modified
     */
    void viewBrushGlobalAlphaLockChanged(bool isLocked, View *view);

    /**
     * @brief viewBrushDisabledPressureChanged is emitted when current brush pressure is disabled/enabled
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param isDisabled True if the pressure is disabled for current brush, otherwise False
     * @param view the view on which brush property has been modified
     */
    void viewBrushDisabledPressureChanged(bool isDisabled, View *view);

    /**
     * @brief viewResourceGradientChanged is emitted when current active gradient is changed
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param resource the current gradient defined (Resource type = 'gradient')
     * @param view the view on which gradient has been selected
     */
    void viewResourceGradientChanged(Resource *resource, View *view);

    /**
     * @brief viewResourcePatternChanged is emitted when current active pattern is changed
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param resource the current pattern defined (Resource type = 'pattern')
     * @param view the view on which pattern has been selected
     */
    void viewResourcePatternChanged(Resource *resource, View *view);

    /**
     * @brief viewHDRExposureChanged is emitted when current HDR Exposure is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param hdrExposure the current HDR exposure value
     * @param view the view on which HDR exposure has been modified
     */
    void viewHDRExposureChanged(float hdrExposure, View *view);

    /**
     * @brief viewHDRGammaChanged is emitted when current HDR Gamma is modified
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param hdrGamma the current HDR Gamma value
     * @param view the view on which HDR Gamma has been modified
     */
    void viewHDRGammaChanged(float hdrGamma, View *view);

    /**
     * @brief viewNodeChanged is emitted when current Nodes is changed
     *
     * Note: If view's document is in batch mode, signal is not emitted
     *
     * @param node the current selected node
     * @param view the view on which node has been selected
     */
    void viewNodeChanged(Node *node, View *view);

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
    void slotViewChanged(KisView *view);

    void slotViewBrushForegroundColorChanged(KisView *view, const KoColor &color);
    void slotViewBrushForegroundColorUsed(KisView *view, const KoColor &color);
    void slotViewBrushBackgroundColorChanged(KisView *view, const KoColor &color);
    void slotViewBrushOpacityChanged(KisView *view, qreal opacity);
    void slotViewResourceGradientChanged(KisView *view, const KoAbstractGradientSP resource);
    void slotViewResourcePatternChanged(KisView *view, const KoPatternSP resource);
    void slotViewBrushPresetChanged(KisView *view, const KisPaintOpPresetSP resource);
    void slotViewBrushBlendingModeChanged(KisView *view, const QString &composite);
    void slotViewBrushEraserModeChanged(KisView *view, const bool eraserModeActive);
    void slotViewBrushFlowChanged(KisView *view, qreal flow);
    void slotViewBrushSizeChanged(KisView *view, qreal size);
    void slotViewBrushRotationChanged(KisView *view, qreal rotation);
    void slotViewBrushPatternSizeChanged(KisView *view, qreal size);
    void slotViewBrushGlobalAlphaLockChanged(KisView *view, bool isLocked);
    void slotViewBrushDisabledPressureChanged(KisView *view, bool isDisabled);
    void slotViewHDRExposureChanged(KisView *view, float hdrExposure);
    void slotViewHDRGammaChanged(KisView *view, float hdrGamma);
    void slotViewNodeChanged(KisView *view, const KisImageSP image, const KisNodeSP node);
    void slotViewMirrorChanged(KisView *view);

    void windowIsBeingCreated(KisMainWindow *window);

private:
    struct Private;
    Private *const d;

};

#endif // LIBKIS_NOTIFIER_H
