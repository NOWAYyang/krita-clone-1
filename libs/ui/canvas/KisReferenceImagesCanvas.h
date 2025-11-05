#ifndef KIS_REFERENCE_IMAGE_CANVAS_H
#define KIS_REFERENCE_IMAGE_CANVAS_H

#include <kis_canvas2.h>
#include <kritaui_export.h>

class KisCoordinatesConverter;
class KoCanvasResourceProvider;
class KisMainWindow;

class KRITAUI_EXPORT KisReferenceImagesCanvas : public KisCanvas2
{
public:
    KisReferenceImagesCanvas(KisCoordinatesConverter *coordConverter,
                             KoCanvasResourceProvider *resourceManager,
                             KisMainWindow *mainWindow,
                             KisView *view,
                             KoShapeControllerBase *sc,
                             KisCanvas2 *parent);
    ~KisReferenceImagesCanvas() override;

    KisCanvasRole canvasRole() const override;
    KisPaintingAssistantsDecorationSP paintingAssistantsDecoration() const override;
    void setCursor(const QCursor &cursor) override;
    QWidget *canvasWidget() override;
    const QWidget *canvasWidget() const override;
    const KisCoordinatesConverter *coordinatesConverter() const override;
    const KoViewConverter *viewConverter() const override;
    KoViewConverter *viewConverter() override;
    void setLinkedToMainCanvas(bool linked);
    bool isLinkedToMainCanvas() const;

private:
    class Private;
    QScopedPointer<Private> d;
};

#endif // KIS_REFERENCE_IMAGE_CANVAS_H
