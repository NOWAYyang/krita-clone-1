/*
 * SPDX-FileCopyrightText: 2017 Jouni Pentikäinen <joupent@gmail.com>
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

#include <KoKeepShapesSelectedCommand.h>
#include <KoSelection.h>
#include <KoShapeCreateCommand.h>
#include <KoShapeDeleteCommand.h>
#include <kis_node_visitor.h>
#include <kis_processing_visitor.h>
#include <kis_shape_layer_canvas.h>

#include "KisDocument.h"
#include "KisReferenceImage.h"
#include "KisReferenceImagesCanvas.h"
#include "KisReferenceImagesLayer.h"
#include "kis_default_bounds.h"
#include <KoCanvasController.h>
#include <KoViewConverter.h>
#include <KoViewTransformStillPoint.h>
#include <kis_dom_utils.h>

struct AddReferenceImagesCommand : KoShapeCreateCommand {
    AddReferenceImagesCommand(KisDocument *document,
                              KisSharedPtr<KisReferenceImagesLayer> layer,
                              const QList<KoShape *> referenceImages,
                              KUndo2Command *parent = nullptr)
        : KoShapeCreateCommand(layer->shapeController(),
                               referenceImages,
                               layer.data(),
                               parent,
                               kundo2_i18n("Add reference image"))
        , m_document(document)
        , m_layer(layer)
    {
    }

    void redo() override
    {
        auto layer = m_document->referenceImagesLayer();
        KIS_SAFE_ASSERT_RECOVER_NOOP(!layer || layer == m_layer);

        if (!layer) {
            m_document->setReferenceImagesLayer(m_layer, true);
        }

        KoShapeCreateCommand::redo();
    }

    void undo() override
    {
        KoShapeCreateCommand::undo();

        if (m_layer->shapeCount() == 0) {
            m_document->setReferenceImagesLayer(nullptr, true);
        }
    }

private:
    KisDocument *m_document;
    KisSharedPtr<KisReferenceImagesLayer> m_layer;
};

struct RemoveReferenceImagesCommand : KoShapeDeleteCommand {
    RemoveReferenceImagesCommand(KisDocument *document,
                                 KisSharedPtr<KisReferenceImagesLayer> layer,
                                 QList<KoShape *> referenceImages,
                                 KUndo2Command *parent = nullptr)
        : KoShapeDeleteCommand(layer->shapeController(), referenceImages, parent)
        , m_document(document)
        , m_layer(layer)
    {
    }

    void redo() override
    {
        KoShapeDeleteCommand::redo();

        if (m_layer->shapeCount() == 0) {
            m_document->setReferenceImagesLayer(nullptr, true);
        }
    }

    void undo() override
    {
        auto layer = m_document->referenceImagesLayer();
        KIS_SAFE_ASSERT_RECOVER_NOOP(!layer || layer == m_layer);

        if (!layer) {
            m_document->setReferenceImagesLayer(m_layer, true);
        }

        KoShapeDeleteCommand::undo();
    }

private:
    KisDocument *m_document;
    KisSharedPtr<KisReferenceImagesLayer> m_layer;
};

class ReferenceImagesShapeLayerCanvas : public KisShapeLayerCanvasBase
{
    Q_OBJECT
public:
    ReferenceImagesShapeLayerCanvas(const KoColorSpace *cs,
                                    KisDefaultBoundsBaseSP defaultBounds,
                                    KisReferenceImagesLayer *parent)
        : KisShapeLayerCanvasBase(parent)
        , m_layer(parent)
        , m_fallbackProjection(new KisPaintDevice(parent, cs, defaultBounds))
        , m_compressor(KisThreadSafeSignalCompressor(25, KisSignalCompressor::FIRST_ACTIVE))
    {
        connect(&m_compressor, SIGNAL(timeout()), this, SLOT(slotAsyncRepaint()));
    }

    ReferenceImagesShapeLayerCanvas(const ReferenceImagesShapeLayerCanvas &rhs, KisReferenceImagesLayer *parent)
        : KisShapeLayerCanvasBase(rhs, parent)
        , m_layer(parent)
        , m_fallbackProjection(new KisPaintDevice(*rhs.m_fallbackProjection))
        , m_compressor(KisThreadSafeSignalCompressor(25, KisSignalCompressor::FIRST_ACTIVE))
    {
        connect(&m_compressor, SIGNAL(timeout()), this, SLOT(slotAsyncRepaint()));
    }

    void updateCanvas(const QRectF &rect) override
    {
        if (!m_layer->image() || m_isDestroying) {
            return;
        }

        m_dirtyRect |= rect;

        m_compressor.start();
        m_hasUpdateInCompressor = true;
    }

    void forceRepaint() override
    {
        m_layer->signalUpdate(m_layer->boundingRect());
    }

    bool hasPendingUpdates() const override
    {
        return m_hasUpdateInCompressor;
    }

    void rerenderAfterBeingInvisible() override
    {
    }

    void resetCache(const KoColorSpace *colorSpace) override
    {
        Q_UNUSED(colorSpace);
    }

    KisPaintDeviceSP projection() const override
    {
        return m_fallbackProjection;
    }
private Q_SLOTS:
    void slotAsyncRepaint()
    {
        QRectF r = viewConverter()->documentToView(m_dirtyRect);
        m_layer->signalUpdate(r);
        m_dirtyRect = QRectF();
        m_hasUpdateInCompressor = false;
    }

private:
    KisReferenceImagesLayer *m_layer;
    KisPaintDeviceSP m_fallbackProjection;
    KisThreadSafeSignalCompressor m_compressor;
    QRectF m_dirtyRect;
    volatile bool m_hasUpdateInCompressor = false;
};

class KisReferenceImagesLayer::Private
{
public:
    KisReferenceImagesCanvas *canvas = nullptr;

    // These values are cached before the canvas is created
    // Don't used them when saving to xml!
    bool linkedToMainCanvas = true;
    float documentOffsetX = 0.0f;
    float documentOffsetY = 0.0f;
    float rotation = 0.0f;
    float scale = 1.0f;
};

KisReferenceImagesLayer::KisReferenceImagesLayer(KoShapeControllerBase *shapeController, KisImageWSP image)
    : KisShapeLayer(
          shapeController,
          image,
          i18n("Reference images"),
          OPACITY_OPAQUE_U8,
          [&]() {
              return new ReferenceImagesShapeLayerCanvas(image->colorSpace(), new KisDefaultBounds(image), this);
          })
    , d(new Private())
{
}

KisReferenceImagesLayer::KisReferenceImagesLayer(const KisReferenceImagesLayer &rhs)
    : KisShapeLayer(rhs,
                    rhs.shapeController(),
                    [&]() {
                        const ReferenceImagesShapeLayerCanvas *referenceImagesCanvas =
                            dynamic_cast<const ReferenceImagesShapeLayerCanvas *>(rhs.canvas());
                        KIS_ASSERT(referenceImagesCanvas);
                        return new ReferenceImagesShapeLayerCanvas(*referenceImagesCanvas, this);
                    })
    , d(new Private(*rhs.d))
{
}

KisReferenceImagesLayer::~KisReferenceImagesLayer()
{
    delete d;
}

void KisReferenceImagesLayer::toXml(QDomElement &layerElement) const
{
    KIS_ASSERT(d->canvas);
    layerElement.setAttribute("linkedToMainCanvas", d->canvas->isLinkedToMainCanvas());
    if (!d->canvas->isLinkedToMainCanvas()) {
        layerElement.setAttribute("documentOffsetX", d->canvas->coordinatesConverter()->documentOffset().x());
        layerElement.setAttribute("documentOffsetY", d->canvas->coordinatesConverter()->documentOffset().y());
        layerElement.setAttribute("rotation", d->canvas->coordinatesConverter()->rotationAngle());
        layerElement.setAttribute("scale", d->canvas->coordinatesConverter()->zoom());
    }
}

void KisReferenceImagesLayer::applyXml(const QDomElement &layerElement)
{
    d->linkedToMainCanvas = KisDomUtils::toBool(layerElement.attribute("linkedToMainCanvas", "true"));
    if (!d->linkedToMainCanvas) {
        d->documentOffsetX = KisDomUtils::toDouble(layerElement.attribute("documentOffsetX", "0.0"));
        d->documentOffsetY = KisDomUtils::toDouble(layerElement.attribute("documentOffsetY", "0.0"));
        d->rotation = KisDomUtils::toDouble(layerElement.attribute("rotation", "0.0"));
        d->scale = KisDomUtils::toDouble(layerElement.attribute("scale", "1.0"));
    }
}

void KisReferenceImagesLayer::setCanvas(KisReferenceImagesCanvas *canvas)
{
    d->canvas = canvas;
    d->canvas->setLinkedToMainCanvas(d->linkedToMainCanvas);
    if (!d->linkedToMainCanvas) {
        KisCoordinatesConverter *c = const_cast<KisCoordinatesConverter *>(d->canvas->coordinatesConverter());
        c->setZoom(1.0);
        c->resetRotation(std::nullopt);
        c->setDocumentOffset(QPointF(0.0, 0.0));

        c->setZoom(d->scale);
        c->rotate(std::nullopt, d->rotation);
        c->setDocumentOffset(QPointF(d->documentOffsetX, d->documentOffsetY));
    }
}

KUndo2Command *KisReferenceImagesLayer::addReferenceImages(KisDocument *document,
                                                           const QList<KoShape *> referenceImages)
{
    KisSharedPtr<KisReferenceImagesLayer> layer = document->referenceImagesLayer();
    if (!layer) {
        layer = new KisReferenceImagesLayer(document->shapeController(), document->image());
    }

    KUndo2Command *parentCommand = new KUndo2Command();

    new KoKeepShapesSelectedCommand(layer->shapeManager()->selection()->selectedShapes(),
                                    {},
                                    layer->selectedShapesProxy(),
                                    KisCommandUtils::FlipFlopCommand::State::INITIALIZING,
                                    parentCommand);
    AddReferenceImagesCommand *cmd = new AddReferenceImagesCommand(document, layer, referenceImages, parentCommand);
    parentCommand->setText(cmd->text());
    new KoKeepShapesSelectedCommand({},
                                    referenceImages,
                                    layer->selectedShapesProxy(),
                                    KisCommandUtils::FlipFlopCommand::State::FINALIZING,
                                    parentCommand);

    return parentCommand;
}

KUndo2Command *KisReferenceImagesLayer::removeReferenceImages(KisDocument *document, QList<KoShape *> referenceImages)
{
    return new RemoveReferenceImagesCommand(document, this, referenceImages);
}

QVector<KisReferenceImage *> KisReferenceImagesLayer::referenceImages() const
{
    QVector<KisReferenceImage *> references;

    Q_FOREACH (auto shape, shapes()) {
        KisReferenceImage *referenceImage = dynamic_cast<KisReferenceImage *>(shape);
        if (referenceImage) {
            references.append(referenceImage);
        }
    }
    return references;
}

void KisReferenceImagesLayer::paintReferences(QPainter &painter)
{
    shapeManager()->paint(painter);
}

bool KisReferenceImagesLayer::allowAsChild(KisNodeSP) const
{
    return false;
}

bool KisReferenceImagesLayer::accept(KisNodeVisitor &visitor)
{
    return visitor.visit(this);
}

void KisReferenceImagesLayer::accept(KisProcessingVisitor &visitor, KisUndoAdapter *undoAdapter)
{
    visitor.visit(this, undoAdapter);
}

bool KisReferenceImagesLayer::isFakeNode() const
{
    return true;
}

KUndo2Command *KisReferenceImagesLayer::setProfile(const KoColorProfile *profile)
{
    // references should not be converted with the image
    Q_UNUSED(profile);
    return 0;
}

KUndo2Command *KisReferenceImagesLayer::convertTo(const KoColorSpace *dstColorSpace,
                                                  KoColorConversionTransformation::Intent renderingIntent,
                                                  KoColorConversionTransformation::ConversionFlags conversionFlags)
{
    // references should not be converted with the image
    Q_UNUSED(dstColorSpace);
    Q_UNUSED(renderingIntent);
    Q_UNUSED(conversionFlags);
    return 0;
}

void KisReferenceImagesLayer::signalUpdate(const QRectF &rect)
{
    Q_EMIT sigUpdateCanvas(rect);
}

QRectF KisReferenceImagesLayer::boundingImageRect() const
{
    return converter()->documentToView(boundingRect());
}

QColor KisReferenceImagesLayer::getPixel(QPointF position) const
{
    const QPointF docPoint = converter()->viewToDocument(position);

    KoShape *shape = shapeManager()->shapeAt(docPoint);

    if (shape) {
        auto *reference = dynamic_cast<KisReferenceImage *>(shape);
        KIS_SAFE_ASSERT_RECOVER_RETURN_VALUE(reference, QColor());

        return reference->getPixel(docPoint);
    }

    return QColor();
}

#include "KisReferenceImagesLayer.moc"
