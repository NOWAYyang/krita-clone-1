#include <KoCanvasController.h>
#include <KoViewTransformStillPoint.h>

#include "KisReferenceImagesCanvas.h"
#include <kis_canvas_controller.h>

class KisReferenceImagesCanvas::Private
{
public:
    Private(KisCanvas2 *parent)
        : parent(parent)
    {
    }

    KisCanvas2 *parent;
    bool linkedToMainCanvas{true};
};

KisReferenceImagesCanvas::KisReferenceImagesCanvas(KisCoordinatesConverter *coordConverter,
                                                   KoCanvasResourceProvider *resourceManager,
                                                   KisMainWindow *mainWindow,
                                                   KisView *view,
                                                   KoShapeControllerBase *sc,
                                                   KisCanvas2 *parent)
    : KisCanvas2(coordConverter, resourceManager, mainWindow, view, sc)
    , d(new Private(parent))
{
}

KisReferenceImagesCanvas::~KisReferenceImagesCanvas()
{
}

KisCanvasRole KisReferenceImagesCanvas::canvasRole() const
{
    return KisCanvasRole::ReferenceCanvas;
}

KisPaintingAssistantsDecorationSP KisReferenceImagesCanvas::paintingAssistantsDecoration() const
{
    return d->parent->paintingAssistantsDecoration();
}

QWidget *KisReferenceImagesCanvas::canvasWidget()
{
    return d->parent->canvasWidget();
}

const QWidget *KisReferenceImagesCanvas::canvasWidget() const
{
    return d->parent->canvasWidget();
}

const KisCoordinatesConverter *KisReferenceImagesCanvas::coordinatesConverter() const
{
    return d->linkedToMainCanvas ? d->parent->coordinatesConverter() : KisCanvas2::coordinatesConverter();
    // return KisCanvas2::coordinatesConverter();
}

const KoViewConverter *KisReferenceImagesCanvas::viewConverter() const
{
    return d->linkedToMainCanvas ? d->parent->viewConverter() : KisCanvas2::viewConverter();
    // return KisCanvas2::viewConverter();
}

KoViewConverter *KisReferenceImagesCanvas::viewConverter()
{
    return d->linkedToMainCanvas ? d->parent->viewConverter() : KisCanvas2::viewConverter();
    // return KisCanvas2::viewConverter();
}

void KisReferenceImagesCanvas::setLinkedToMainCanvas(bool linked)
{
    if (d->linkedToMainCanvas == linked) {
        return;
    }

    d->linkedToMainCanvas = linked;
    KisCoordinatesConverter *converter = const_cast<KisCoordinatesConverter *>(KisCanvas2::coordinatesConverter());
    if (linked) {
        converter->copyFrom(KisCoordinatesConverter());
        converter->setImage(d->parent->image());
    } else {
        converter->copyFrom(*d->parent->coordinatesConverter());
    }
    KIS_ASSERT(dynamic_cast<KisCanvasController *>(canvasController()));
    canvasController()->switchToCanvas(canvasRole());

    Q_EMIT sigLinkedToMainCanvasChanged(linked);
}

bool KisReferenceImagesCanvas::isLinkedToMainCanvas() const
{
    return d->linkedToMainCanvas;
}
