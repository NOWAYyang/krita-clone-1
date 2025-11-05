#include "KisReferenceImagesCanvas.h"

class KisReferenceImagesCanvas::Private
{
public:
    Private(KisCanvas2 *parent)
        : parent(parent)
    {
    }

    KisCanvas2 *parent;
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
    connect(this, &KisCanvas2::sigCanvasStateChanged, this, [this]() {
        // TODO: disgusting, optimize this
        auto decoration =
            dynamic_cast<KisReferenceImagesDecoration *>(d->parent->decoration("referenceImagesDecoration").data());
        if (decoration) {
            decoration->updateEntireBuffer();
        }
        d->parent->canvasWidget()->update();
        const_cast<KisCoordinatesConverter *>(coordinatesConverter())
            ->setCanvasWidgetSizeKeepZoom(d->parent->canvasWidget()->size());
    });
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

void KisReferenceImagesCanvas::setCursor(const QCursor &cursor)
{
    d->parent->setCursor(cursor);
}

QWidget *KisReferenceImagesCanvas::canvasWidget()
{
    return d->parent->canvasWidget();
}

const QWidget *KisReferenceImagesCanvas::canvasWidget() const
{
    return d->parent->canvasWidget();
}

QWidget *KisReferenceImagesCanvas::actualCanvasWidget()
{
    return KisCanvas2::canvasWidget();
}

const KisCoordinatesConverter* KisReferenceImagesCanvas::coordinatesConverter() const
{
    return d->parent->coordinatesConverter();
}

const KoViewConverter *KisReferenceImagesCanvas::viewConverter() const
{
    return d->parent->viewConverter();
}

KoViewConverter *KisReferenceImagesCanvas::viewConverter()
{
    return d->parent->viewConverter();
}
