class Notifier : QObject
{
%TypeHeaderCode
#include "Notifier.h"
%End
    Notifier(const Notifier & __0);
public:
    Notifier(QObject*  parent /TransferThis/ = 0);
    virtual ~Notifier();
    bool active() const;
    void setActive(bool value);
Q_SIGNALS:
    void applicationClosing();
    void imageCreated(Document* image);
    void imageSaved(const QString &filename);
    void imageClosed(const QString &filename);

    void documentCreated(Document* document);
    void documentSaved(const QString &filename, Document *document);
    void documentIsBeingSaved(const QString &filename, Document *document);
    void documentClosed(const QString &filename);
    void documentModified(bool modified, Document *document);
    void documentUpdated(Document *document);
    void documentGuidesUpdated(Document *document);
    void documentGridUpdated(Document *document);
    void documentAudioLevelUpdated(Document *document);
    void documentAudioTracksUpdated(Document *document);

    void viewCreated(View *view);
    void viewClosed(View *view);
    void viewChanged(View *view);

    void viewBrushForegroundColorChanged(ManagedColor *managedColor, View *view);
    void viewBrushForegroundColorUsed(ManagedColor *managedColor, View *view);
    void viewBrushBackgroundColorChanged(ManagedColor *managedColor, View *view);
    void viewBrushOpacityChanged(qreal opacity, View *view);
    void viewResourceGradientChanged(Resource *resource, View *view);
    void viewResourcePatternChanged(Resource *resource, View *view);
    void viewBrushPresetChanged(Resource *resource, View *view);
    void viewBrushBlendingModeChanged(const QString &blendingMode, View *view);
    void viewBrushEraserModeChanged(const bool eraserModeActive, View *view);
    void viewBrushFlowChanged(qreal flow, View *view);
    void viewBrushSizeChanged(qreal size, View *view);
    void viewBrushRotationChanged(qreal rotation, View *view);
    void viewBrushPatternSizeChanged(qreal size, View *view);
    void viewBrushGlobalAlphaLockChanged(bool isLocked, View *view);
    void viewBrushDisabledPressureChanged(bool isDisabled, View *view);
    void viewHDRExposureChanged(float hdrExposure, View *view);
    void viewHDRGammaChanged(float hdrGamma, View *view);
    void viewNodeChanged(Node *node, View *view);
    void viewMirrorChanged(MirrorAxisConfig *mirrorAxisConfig, View *view);

    void windowIsBeingCreated(Window *window);
    void windowCreated();

    void configurationChanged();
};
