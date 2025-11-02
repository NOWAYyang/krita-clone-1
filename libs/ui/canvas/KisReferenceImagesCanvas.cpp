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
}

KisReferenceImagesCanvas::~KisReferenceImagesCanvas()
{
}

KisPaintingAssistantsDecorationSP KisReferenceImagesCanvas::paintingAssistantsDecoration() const
{
    return d->parent->paintingAssistantsDecoration();
}

void KisReferenceImagesCanvas::setCursor(const QCursor &cursor)
{
    d->parent->setCursor(cursor);
}
