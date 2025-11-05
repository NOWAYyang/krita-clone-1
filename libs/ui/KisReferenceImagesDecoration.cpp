/*
 * SPDX-FileCopyrightText: 2016 Boudewijn Rempt <boud@valdyas.org>
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

#include "KisReferenceImagesDecoration.h"

#include "KoShapeManager.h"

#include "KisDocument.h"
#include "KisReferenceImagesCanvas.h"
#include "KisReferenceImagesLayer.h"
#include "kis_algebra_2d.h"
#include "kis_layer_utils.h"
#include <kis_canvas_controller.h>

struct KisReferenceImagesDecoration::Private {
    KisReferenceImagesDecoration *q;

    KisWeakSharedPtr<KisReferenceImagesLayer> layer;
    QImage buffer;
    QTransform previousTransform;
    QSizeF previousViewSize;

    explicit Private(KisReferenceImagesDecoration *q)
        : q(q)
    {
    }

    void updateBuffer(const QRectF &dirtyCanvasRect)
    {
        QRectF dirtyWidgetRect =
            q->view()->referenceImagesCanvas()->coordinatesConverter()->documentToWidget(dirtyCanvasRect);
        updateBufferImpl(dirtyWidgetRect);
    }

    void updateBuffer()
    {
        updateBufferImpl(q->view()->rect());
    }

private:
    void updateBufferImpl(QRectF widgetRect)
    {
        const KisCoordinatesConverter *viewConverter = q->view()->referenceImagesCanvas()->coordinatesConverter();
        QTransform transform = viewConverter->documentToWidgetTransform();
        qDebug() << "Updating reference images buffer for rect" << widgetRect;

        // to ensure that buffer is big enough for all the pixels on high dpi displays
        // BUG 411118
        qreal devicePixelRatioF = q->view()->devicePixelRatioF();
        QSize minimumRequiredSize = widgetRect.size().toSize() * devicePixelRatioF;
        if (buffer.isNull() || buffer.size().width() < minimumRequiredSize.width()
            || buffer.size().height() < minimumRequiredSize.height()) {
            qDebug() << "Reallocating reference images buffer to size" << minimumRequiredSize << buffer.size();
            widgetRect = q->view()->rect();
            buffer = QImage(q->view()->size(), QImage::Format_ARGB32);
            buffer.setDevicePixelRatio(devicePixelRatioF);
        }

        QPainter gc(&buffer);

        gc.save();
        gc.setCompositionMode(QPainter::CompositionMode_Source);
        gc.fillRect(widgetRect, Qt::transparent);
        gc.restore();

        gc.setClipRect(widgetRect);
        gc.setTransform(transform, true);

        layer->paintReferences(gc);
    }
};

KisReferenceImagesDecoration::KisReferenceImagesDecoration(QPointer<KisView> parent,
                                                           KisDocument *document,
                                                           bool viewReady)
    : KisCanvasDecoration("referenceImagesDecoration", parent)
    , d(new Private(this))
{
    connect(document->image().data(),
            SIGNAL(sigNodeAddedAsync(KisNodeSP, KisNodeAdditionFlags)),
            this,
            SLOT(slotNodeAdded(KisNodeSP, KisNodeAdditionFlags)));
    connect(document->image().data(), SIGNAL(sigRemoveNodeAsync(KisNodeSP)), this, SLOT(slotNodeRemoved(KisNodeSP)));
    connect(document->image().data(), SIGNAL(sigLayersChangedAsync()), this, SLOT(slotLayersChanged()));
    connect(document,
            &KisDocument::sigReferenceImagesLayerChanged,
            this,
            qOverload<KisNodeSP>(&KisReferenceImagesDecoration::slotNodeAdded));
    connect(view()->referenceImagesCanvas(),
            &KisReferenceImagesCanvas::sigLinkedToMainCanvasChanged,
            this,
            &KisReferenceImagesDecoration::updateEntireBuffer);
    connect(view()->referenceImagesCanvas(), &KisReferenceImagesCanvas::sigCanvasStateChanged, this, [this]() {
        if (view()->referenceImagesCanvas()->isLinkedToMainCanvas()
            || view()->canvasController()->canvas() == view()->referenceImagesCanvas()) {
            updateEntireBuffer();
        }
    });
    connect(view()->canvasBase(), &KisCanvas2::sigCanvasStateChanged, this, [this]() {
        if (view()->referenceImagesCanvas()->isLinkedToMainCanvas()
            && view()->canvasController()->canvas() == view()->canvasBase()) {
            updateEntireBuffer();
        }
    });

    auto referenceImageLayer = document->referenceImagesLayer();
    if (referenceImageLayer) {
        setReferenceImageLayer(referenceImageLayer, /* updateCanvas = */ viewReady);
    }
}

KisReferenceImagesDecoration::~KisReferenceImagesDecoration()
{
}

void KisReferenceImagesDecoration::addReferenceImage(KisReferenceImage *referenceImage)
{
    KUndo2Command *cmd = KisReferenceImagesLayer::addReferenceImages(view()->document(), {referenceImage});
    view()->canvasBase()->addCommand(cmd);
}

bool KisReferenceImagesDecoration::documentHasReferenceImages() const
{
    return view()->document()->referenceImagesLayer() != nullptr;
}

void KisReferenceImagesDecoration::drawDecoration(QPainter &gc,
                                                  const QRectF & /*updateRect*/,
                                                  const KisCoordinatesConverter *converter,
                                                  KisCanvas2 * /*canvas*/)
{
    KisSharedPtr<KisReferenceImagesLayer> layer = d->layer.toStrongRef();

    if (!layer.isNull()) {
        QSizeF viewSize = view()->size();

        if (d->previousViewSize != viewSize) {
            d->previousViewSize = viewSize;
            d->updateBuffer();
        }

        if (!d->buffer.isNull()) {
            gc.drawImage(QPoint(0, 0), d->buffer);
        }
    }
}

void KisReferenceImagesDecoration::updateEntireBuffer()
{
    d->updateBuffer();
}

void KisReferenceImagesDecoration::slotNodeAdded(KisNodeSP node)
{
    slotNodeAdded(node, KisNodeAdditionFlag::None);
}

void KisReferenceImagesDecoration::slotNodeAdded(KisNodeSP node, KisNodeAdditionFlags flags)
{
    Q_UNUSED(flags)

    KisReferenceImagesLayer *referenceImagesLayer = dynamic_cast<KisReferenceImagesLayer *>(node.data());

    if (referenceImagesLayer) {
        setReferenceImageLayer(referenceImagesLayer, /* updateCanvas = */ true);
    }
}

void KisReferenceImagesDecoration::slotNodeRemoved(KisNodeSP node)
{
    KisReferenceImagesLayer *referenceImagesLayer = dynamic_cast<KisReferenceImagesLayer *>(node.data());

    if (referenceImagesLayer && referenceImagesLayer == d->layer) {
        setReferenceImageLayer(0, true);
    }
}

void KisReferenceImagesDecoration::slotLayersChanged()
{
    KisImageSP image = view()->image();

    KisReferenceImagesLayer *referenceImagesLayer =
        KisLayerUtils::findNodeByType<KisReferenceImagesLayer>(image->root());

    setReferenceImageLayer(referenceImagesLayer, true);
}

void KisReferenceImagesDecoration::slotReferenceImagesChanged(const QRectF &dirtyRect)
{
    d->updateBuffer(dirtyRect);

    view()->canvasBase()->updateCanvasDecorations(dirtyRect);
}

void KisReferenceImagesDecoration::setReferenceImageLayer(KisSharedPtr<KisReferenceImagesLayer> layer,
                                                          bool updateCanvas)
{
    if (d->layer != layer.data()) {
        KisSharedPtr<KisReferenceImagesLayer> oldLayer = d->layer.toStrongRef();
        if (oldLayer) {
            oldLayer->disconnect(this);
        }

        d->layer = layer;

        if (layer) {
            connect(layer.data(), SIGNAL(sigUpdateCanvas(QRectF)), this, SLOT(slotReferenceImagesChanged(QRectF)));

            const QRectF dirtyRect = layer->boundingRect();

            // If the view is not ready yet (because this is being constructed
            // from view.d's ctor and thus view.d is not available now),
            // do not update canvas because it will lead to a crash.
            if (updateCanvas
                && !dirtyRect.isEmpty()) { // in case the reference layer is just being loaded from the .kra file
                slotReferenceImagesChanged(dirtyRect);
            }
        }
    }
}
