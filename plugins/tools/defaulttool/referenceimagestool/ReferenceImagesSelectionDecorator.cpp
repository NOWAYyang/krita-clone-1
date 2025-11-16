/* This file is part of the KDE project

   SPDX-FileCopyrightText: 2006 Thorsten Zachmann <zachmann@kde.org>
   SPDX-FileCopyrightText: 2006-2007 Thomas Zander <zander@kde.org>

   SPDX-License-Identifier: LGPL-2.0-or-later
*/

#include "ReferenceImagesSelectionDecorator.h"

#include <QPainterPath>

#include "kis_algebra_2d.h"
#include <KoResourcePaths.h>
#include <KoSelection.h>
#include <KoShape.h>

#include "kis_debug.h"
#include <KisHandlePainterHelper.h>
#include <KisQPainterStateSaver.h>
#include <KoCanvasBase.h>
#include <KoCanvasResourceProvider.h>
#include <KoSvgTextShape.h>

#include "kis_coordinates_converter.h"
#include "kis_icon_utils.h"
#include "kis_painting_tweaks.h"

#define HANDLE_DISTANCE 10

ReferenceImagesSelectionDecorator::ReferenceImagesSelectionDecorator(KoCanvasResourceProvider *resourceManager)
    : m_hotPosition(KoFlake::Center)
    , m_handleRadius(7)
    , m_decorationThickness(1)
{
    m_hotPosition = KoFlake::AnchorPosition(resourceManager->resource(KoFlake::HotPosition).toInt());
}

void ReferenceImagesSelectionDecorator::setSelection(KoSelection *selection)
{
    m_selection = selection;
}

void ReferenceImagesSelectionDecorator::setHandleRadius(int radius)
{
    m_handleRadius = radius;
}

void ReferenceImagesSelectionDecorator::setDecorationThickness(int thickness)
{
    m_decorationThickness = thickness;
}

void ReferenceImagesSelectionDecorator::paint(QPainter &painter, const KoViewConverter &converter)
{
    QList<KoShape *> selectedShapes = m_selection->selectedVisibleShapes();
    if (selectedShapes.isEmpty())
        return;

    const bool haveOnlyOneEditableShape =
        m_selection->selectedEditableShapes().size() == 1 && selectedShapes.size() == 1;

    bool editable = false;
    bool forceBoundingRubberLine = false;

    Q_FOREACH (KoShape *shape, KoShape::linearizeSubtree(selectedShapes)) {
        if (!haveOnlyOneEditableShape) {
            KisHandlePainterHelper helper = KoShape::createHandlePainterHelperView(&painter,
                                                                                   shape,
                                                                                   converter,
                                                                                   m_handleRadius,
                                                                                   m_decorationThickness);

            helper.setHandleStyle(KisHandleStyle::secondarySelection());

            // if (!m_forceShapeOutlines) {
                helper.drawRubberLine(shape->outlineRect());
            // } else {
            //     QList<QPolygonF> polys = shape->outline().toSubpathPolygons();

            //     if (polys.size() == 1) {
            //         const QPolygonF poly1 = polys[0];
            //         const QPolygonF poly2 = QPolygonF(polys[0].boundingRect());
            //         const QPolygonF nonoverlap = poly2.subtracted(poly1);

            //         forceBoundingRubberLine |= !nonoverlap.isEmpty();
            //     }

            //     Q_FOREACH (const QPolygonF &poly, polys) {
            //         helper.drawRubberLine(poly);
            //     }
            // }
        }

        if (shape->isShapeEditable()) {
            editable = true;
        }
    }

    const QRectF handleArea = m_selection->outlineRect();

    // draw extra rubber line around all the shapes
    if (selectedShapes.size() > 1 || forceBoundingRubberLine) {
        KisHandlePainterHelper helper = KoShape::createHandlePainterHelperView(&painter,
                                                                               m_selection,
                                                                               converter,
                                                                               m_handleRadius,
                                                                               m_decorationThickness);

        helper.setHandleStyle(KisHandleStyle::primarySelection());
        helper.drawRubberLine(handleArea);
    }

    // if we have no editable shape selected there
    // is no need drawing the selection handles
    if (editable) {
        KisHandlePainterHelper helper = KoShape::createHandlePainterHelperView(&painter,
                                                                               m_selection,
                                                                               converter,
                                                                               m_handleRadius,
                                                                               m_decorationThickness);
        helper.setHandleStyle(KisHandleStyle::primarySelection());

        QPolygonF outline = handleArea;

        {
            helper.drawHandleRect(outline.value(0));
            helper.drawHandleRect(outline.value(1));
            helper.drawHandleRect(outline.value(2));
            helper.drawHandleRect(outline.value(3));
            helper.drawHandleRect(0.5 * (outline.value(0) + outline.value(1)));
            helper.drawHandleRect(0.5 * (outline.value(1) + outline.value(2)));
            helper.drawHandleRect(0.5 * (outline.value(2) + outline.value(3)));
            helper.drawHandleRect(0.5 * (outline.value(3) + outline.value(0)));

            QPointF hotPos = KoFlake::anchorToPoint(m_hotPosition, handleArea);
            helper.setHandleStyle(KisHandleStyle::highlightedPrimaryHandles());
            helper.drawHandleRect(hotPos);
        }
    }
}
