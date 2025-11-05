#include "KisReferenceImagesCanvas.h"

class KisReferenceImagesCanvas::Private
{
public:
    Private(KisCanvas2 *parent)
        : parent(parent)
    {
    }

    KisCanvas2 *parent;
    bool linkedToMainCanvas {true};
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

const KisCoordinatesConverter* KisReferenceImagesCanvas::coordinatesConverter() const
{
    return d->linkedToMainCanvas ? d->parent->coordinatesConverter() : KisCanvas2::coordinatesConverter();
}

const KoViewConverter *KisReferenceImagesCanvas::viewConverter() const
{
    return d->linkedToMainCanvas ? d->parent->viewConverter() : KisCanvas2::viewConverter();
}

KoViewConverter *KisReferenceImagesCanvas::viewConverter()
{
    return d->linkedToMainCanvas ? d->parent->viewConverter() : KisCanvas2::viewConverter();
}

void KisReferenceImagesCanvas::setLinkedToMainCanvas(bool linked)
{
    d->linkedToMainCanvas = linked;
}

bool KisReferenceImagesCanvas::isLinkedToMainCanvas() const
{
    return d->linkedToMainCanvas;
}
