#include <KoCanvasController.h>
#include <KoViewTransformStillPoint.h>
#include <kundo2command.h>
#include <KoToolProxy.h>
#include <kis_canvas_controller.h>
#include <KoToolManager.h>

#include "KisReferenceImagesCanvas.h"

class SetLinkedToMainCanvasCommand : public KUndo2Command
{
public:
    SetLinkedToMainCanvasCommand(KisReferenceImagesCanvas *canvas, bool newValue, KUndo2Command *parent = nullptr)
        : KUndo2Command(parent)
        , m_canvas(canvas)
        , m_newValue(newValue)
        , m_oldValue(canvas->isLinkedToMainCanvas())
    {
        setText(kundo2_i18n("Set reference images canvas link to main canvas"));
    }

    void redo() override
    {
        m_canvas->setLinkedToMainCanvas(m_newValue);
    }

    void undo() override
    {
        m_canvas->setLinkedToMainCanvas(m_oldValue);
    }

private:
    friend class KisReferenceImagesCanvas;
    KisReferenceImagesCanvas *m_canvas;
    bool m_newValue;
    bool m_oldValue;
};

class KisReferenceImagesCanvas::Private
{
public:
    Private(KisReferenceImagesCanvas *q, KisCanvas2 *parent)
        : parent(parent)
    {
    }

    KisReferenceImagesCanvas *q;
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
    , d(new Private(this, parent))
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

KUndo2Command *KisReferenceImagesCanvas::setLinkedToMainCanvasCommand(bool linked)
{
    if (d->linkedToMainCanvas == linked) {
        return nullptr;
    }
    return new SetLinkedToMainCanvasCommand(this, linked);
}

void KisReferenceImagesCanvas::setLinkedToMainCanvas(bool linked)
{
    d->linkedToMainCanvas = linked;
    KisCoordinatesConverter *converter = const_cast<KisCoordinatesConverter *>(KisCanvas2::coordinatesConverter());
    if (linked) {
        converter->copyFrom(KisCoordinatesConverter());
        converter->setImage(d->parent->image());
    } else {
        converter->copyFrom(*d->parent->coordinatesConverter());
    }
    KIS_ASSERT(dynamic_cast<KisCanvasController *>(canvasController()));
    if (KoToolManager::instance()->activeToolId() == "ToolReferenceImages") {
        canvasController()->switchToCanvas(KisCanvasRole::ReferenceCanvas);
    }

    Q_EMIT sigLinkedToMainCanvasChanged(linked);
}

bool KisReferenceImagesCanvas::isLinkedToMainCanvas() const
{
    return d->linkedToMainCanvas;
}
