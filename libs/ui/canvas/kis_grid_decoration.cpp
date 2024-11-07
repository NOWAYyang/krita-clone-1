/*
 * This file is part of Krita
 *
 *  SPDX-FileCopyrightText: 2006 Cyrille Berger <cberger@cberger.net>
 *  SPDX-FileCopyrightText: 2014 Sven Langkamp <sven.langkamp@gmail.com>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "kis_grid_decoration.h"

#include <QPainter>
#include <QPen>
#include <QtMath>
#include <klocalizedstring.h>

#include <KoUnit.h>

#include "kis_grid_config.h"
#include "kis_coordinates_converter.h"

#define MIN_WIDGET_SIZE 3

struct KisGridDecoration::Private
{
    KisGridConfig config;
};

KisGridDecoration::KisGridDecoration(KisView* parent)
    : KisCanvasDecoration("grid", parent),
      m_d(new Private)
{
    setPriority(0);
}

KisGridDecoration::~KisGridDecoration()
{

}

void KisGridDecoration::setGridConfig(const KisGridConfig &config)
{
    m_d->config = config;
}

void KisGridDecoration::drawDecoration(QPainter& gc, const QRectF& updateArea, const KisCoordinatesConverter* converter, KisCanvas2* canvas)
{
    if (!m_d->config.showGrid()) return;

    Q_UNUSED(canvas);

    QTransform transform = converter->imageToWidgetTransform();

    QPen mainPen = m_d->config.penMain();
    QPen subdivisionPen = m_d->config.penSubdivision();

    gc.save();
    gc.setTransform(transform);

    const QRect imageRectInImagePixels = converter->imageRectInImagePixels();
    const QRectF updateRectInImagePixels =
        converter->documentToImage(updateArea) &
        imageRectInImagePixels;

    // for angles. This will later be a combobox to select different types of options
    // also add options to hide specific lines (vertical, horizontal, angle 1, etc
    KisGridConfig::GridType gridType = m_d->config.gridType();

    const KisGridConfig::TrigoCache trigoCache = m_d->config.trigoCache();

    if (gridType == KisGridConfig::GRID_RECTANGULAR) {
        // spacing for RECTANGULAR and ISOMETRIC are not the same -> need to use different value for space
        // also spacing X and Y are not the same, then need to calculate values separatly to determinate
        // subdivision & scalecoeff
        const QPointF spacing = m_d->config.trigoCache().spacingPx;
        const qreal scale = KoUnit::approxTransformScale(transform);

        int scaleCoeffX = 1;
        int scaleCoeffY = 1;
        quint32 subdivisionX = m_d->config.subdivision();
        quint32 subdivisionY = m_d->config.subdivision();

        bool needToCalculateX = (qFloor(scale * scaleCoeffX * spacing.x()) <= MIN_WIDGET_SIZE);
        bool needToCalculateY = (qFloor(scale * scaleCoeffY * spacing.y()) <= MIN_WIDGET_SIZE);
        while (needToCalculateX || needToCalculateY) {
            if (needToCalculateX) {
                if (subdivisionX > 1) {
                    scaleCoeffX = subdivisionX;
                    subdivisionX = 1;
                } else {
                    scaleCoeffX = scaleCoeffX << 1;
                }

                if (scaleCoeffX > 32768) {
                    qWarning() << "WARNING: Grid ScaleX Coeff is too high! That is surely a bug!";
                    gc.restore();
                    return;
                }
                needToCalculateX = (qFloor(scale * scaleCoeffX * spacing.x()) <= MIN_WIDGET_SIZE);
            }
            if (needToCalculateY) {
                if (subdivisionY > 1) {
                    scaleCoeffY = subdivisionY;
                    subdivisionY = 1;
                } else {
                    scaleCoeffY = scaleCoeffY << 1;
                }

                if (scaleCoeffY > 32768) {
                    qWarning() << "WARNING: Grid ScaleY Coeff is too high! That is surely a bug!";
                    gc.restore();
                    return;
                }
                needToCalculateY = (qFloor(scale * scaleCoeffY * spacing.y()) <= MIN_WIDGET_SIZE);
            }
        }

        gc.setRenderHints(QPainter::Antialiasing, false);
        qreal x1, y1, x2, y2;
        updateRectInImagePixels.getCoords(&x1, &y1, &x2, &y2);

        // compensate the fact the getCoordt returns off-by-one pixel
        // at the bottom right of the rect.
        x2++;
        y2++;

        if (m_d->config.xSpacingActive()) {
            // vertical lines
            qreal offset = 0;
            if (m_d->config.offsetActive()) {
                offset = trigoCache.offsetPx.x();
            }
            const qreal step = scaleCoeffX * trigoCache.spacingPx.x();
            const int lineIndexFirst = qCeil((x1 - offset) / step);
            const int lineIndexLast = qFloor((x2 - offset) / step);

            if (mainPen.style() != Qt::SolidLine) {
                mainPen.setDashOffset(y1 * scale);
            }
            if (subdivisionPen.style() != Qt::SolidLine) {
                subdivisionPen.setDashOffset(y1 * scale);
            }

            for (int i = lineIndexFirst; i <= lineIndexLast; i++) {
                qreal w = offset + i * step;

                gc.setPen(i % subdivisionX == 0 ? mainPen : subdivisionPen);
                // we adjusted y2 to draw the grid correctly, clip it now...
                gc.drawLine(QPointF(w, y1),QPointF(w, qMin(y2, qreal(imageRectInImagePixels.bottom() + 1))));
            }
        }

        if (m_d->config.ySpacingActive()) {
            // horizontal lines
            qreal offset = 0;
            if (m_d->config.offsetActive()) {
                offset = trigoCache.offsetPx.y();
            }
            const qreal step = scaleCoeffY * trigoCache.spacingPx.y();
            const int lineIndexFirst = qCeil((y1 - offset) / step);
            const int lineIndexLast = qFloor((y2 - offset) / step);

            if (mainPen.style() != Qt::SolidLine) {
                mainPen.setDashOffset(x1 * scale);
            }
            if (subdivisionPen.style() != Qt::SolidLine) {
                subdivisionPen.setDashOffset(x1 * scale);
            }

            for (int i = lineIndexFirst; i <= lineIndexLast; i++) {
                qreal w = offset + i * step;

                gc.setPen(i % subdivisionY == 0 ? mainPen : subdivisionPen);
                // we adjusted x2 to draw the grid correctly, clip it now...
                gc.drawLine(QPointF(x1, w),QPointF(qMin(x2, qreal(imageRectInImagePixels.right() + 1)), w));
            }
        }

    } else if (gridType == KisGridConfig::GRID_ISOMETRIC_LEGACY)  {
        qreal x1, y1, x2, y2;

        // get true coordinates, not just the updateArea
        QRectF trueImageRect = converter->imageRectInImagePixels();
        trueImageRect.getCoords(&x1, &y1, &x2, &y2);

        // compensate the fact the getCoordt returns off-by-one pixel
        // at the bottom right of the rect.
        x2++;
        y2++;

        qreal offsetX = 0;
        qreal offsetY = 0;
        if (m_d->config.offsetActive()) {
            offsetX = trigoCache.offsetPx.x();
            offsetY = trigoCache.offsetPx.y();
        }

        gc.setClipping(true);
        gc.setClipRect(updateRectInImagePixels, Qt::IntersectClip);

        // left angle
        if (m_d->config.angleLeftActive()) {
            const qreal gridXAngle = m_d->config.angleLeft();
            const qreal bottomRightOfImageY = y2; // this should be the height of the image
            qreal finalY = 0.0;

            // figure out the spacing based off the angle. The spacing needs to be perpendicular to the angle,
            // so we need to do a bit of trig to get the correct spacing.
            qreal correctedAngleSpacing = trigoCache.cellSpacingPx;
            if (gridXAngle > 0.0) {
                correctedAngleSpacing = trigoCache.cellSpacingPx / qCos(qDegreesToRadians(gridXAngle));
                gc.setRenderHints(QPainter::Antialiasing, true);
            } else {
                // horizontal line: don't want to be antialiased
                gc.setRenderHints(QPainter::Antialiasing, false);
            }

            qreal counter = qFloor((-(offsetX + offsetY)) / correctedAngleSpacing);

            while (finalY < bottomRightOfImageY) {

                const qreal w = (counter * correctedAngleSpacing) + offsetY + offsetX;
                gc.setPen(mainPen);

                // calculate where the ending point will be based off the angle
                const qreal startingY = w;
                const qreal horizontalDistance = x2;

                // qTan takes radians, so convert first before sending it
                const qreal length2 = qTan(qDegreesToRadians(gridXAngle)) * x2;

                finalY = startingY - length2;

                gc.drawLine(QPointF(x1, w), QPointF(horizontalDistance, finalY));

                counter = counter + 1.0;
            }
        }

        // right angle (almost the same thing, except starting the lines on the right side)
        if (m_d->config.angleRightActive()) {
            const qreal gridXAngle = m_d->config.angleRight(); // TODO: add another angle property
            const qreal bottomLeftOfImageY = y2;

            // figure out the spacing based off the angle
            qreal correctedAngleSpacing = trigoCache.cellSpacingPx;
            if (gridXAngle > 0.0) {
                correctedAngleSpacing = trigoCache.cellSpacingPx / qCos(qDegreesToRadians(gridXAngle));
                gc.setRenderHints(QPainter::Antialiasing, true);
            } else {
                // horizontal line: don't want to be antialiased
                gc.setRenderHints(QPainter::Antialiasing, false);
            }

            // distance is the same (width of the image)
            const qreal horizontalDistance = x2;
            // qTan takes radians, so convert first before sending it
            const qreal length2 = qTan(qDegreesToRadians(gridXAngle)) * horizontalDistance;

            // let's get x, y of the line that starts in the top right corder
            const qreal yLower = 0.0;
            const qreal yHigher = yLower - length2;

            const qreal yLeftFirst = qCeil(yHigher / correctedAngleSpacing) * correctedAngleSpacing;
            const qreal additionalOffset = yLeftFirst - yHigher;
            qreal finalY = 0.0;
            qreal counter = qFloor((-(offsetY - offsetX)) / correctedAngleSpacing);

            while (finalY < bottomLeftOfImageY) {

                const qreal w = (counter * correctedAngleSpacing) + offsetY - offsetX + additionalOffset;
                gc.setPen(mainPen);

                // calculate where the ending point will be based off the angle
                const qreal startingY = w;

                finalY = startingY - length2;

                gc.drawLine(QPointF(x2, w), QPointF(0.0, finalY));

                counter = counter + 1.0;
            }
        }
    } else if (gridType == KisGridConfig::GRID_ISOMETRIC)  {
        // spacing for RECTANGULAR and ISOMETRIC are not the same -> need to use different value for space
        // also spacing X and Y are not the same, then need to calculate values separatly to determinate
        // subdivision & scalecoeff
        const qreal scale = KoUnit::approxTransformScale(transform);

        int scaleCoeffX = 1;
        int scaleCoeffY = 1;
        quint32 subdivisionX = m_d->config.subdivision();
        quint32 subdivisionY = m_d->config.subdivision();

        bool needToCalculateX = (qFloor(scale * scaleCoeffX * trigoCache.correctedAngleLeftCellSize) <= MIN_WIDGET_SIZE);
        bool needToCalculateY = (qFloor(scale * scaleCoeffY * trigoCache.correctedAngleRightCellSize) <= MIN_WIDGET_SIZE);
        while (needToCalculateX || needToCalculateY) {
            if (needToCalculateX) {
                if (subdivisionX > 1) {
                    scaleCoeffX = subdivisionX;
                    subdivisionX = 1;
                } else {
                    scaleCoeffX = scaleCoeffX << 1;
                }

                if (scaleCoeffX > 32768) {
                    qWarning() << "WARNING: Grid Scale Coeff is too high! That is surely a bug!";
                    gc.restore();
                    return;
                }
                needToCalculateX = (qFloor(scale * scaleCoeffX * trigoCache.correctedAngleLeftCellSize) <= MIN_WIDGET_SIZE);
            }
            if (needToCalculateY) {
                if (subdivisionY > 1) {
                    scaleCoeffY = subdivisionY;
                    subdivisionY = 1;
                } else {
                    scaleCoeffY = scaleCoeffY << 1;
                }

                if (scaleCoeffY > 32768) {
                    qWarning() << "WARNING: Grid Scale Coeff is too high! That is surely a bug!";
                    gc.restore();
                    return;
                }
                needToCalculateY = (qFloor(scale * scaleCoeffY * trigoCache.correctedAngleRightCellSize) <= MIN_WIDGET_SIZE);
            }
        }

        qreal x1, y1, xRight, yBottom;

        // get true coordinates, not just the updateArea
        QRectF trueImageRect = converter->imageRectInImagePixels();
        trueImageRect.getCoords(&x1, &y1, &xRight, &yBottom);

        // compensate the fact the getCoords returns off-by-one pixel
        // at the bottom right of the rect.
        //xRight++;  // --> when set, there's a weird offset for isometric grid (not centered)
        yBottom++;

        qreal offsetX = 0;
        qreal offsetY = 0;
        if (m_d->config.offsetActive()) {
            offsetX = trigoCache.correctedAngleRightOffsetX;
            offsetY = trigoCache.offsetPx.y();
        }

        gc.setClipping(true);
        gc.setClipRect(updateRectInImagePixels, Qt::IntersectClip);

        // left angle
        if (trigoCache.correctedAngleLeftCellSize > 0 && m_d->config.angleLeftActive()) {
            if (m_d->config.angleLeft() > 0.0) {
                gc.setRenderHints(QPainter::Antialiasing, true);
            } else {
                // horizontal line: don't want to be antialiased
                gc.setRenderHints(QPainter::Antialiasing, false);
            }

            const qreal length2 = trigoCache.tanAngleLeft * xRight;

            // let's get x, y of the line that starts in the top right corner
            const qreal yLower = 0.0;
            const qreal yHigher = yLower - length2;

            const qreal yLeftFirst = (yHigher / trigoCache.correctedAngleLeftCellSize) * trigoCache.correctedAngleLeftCellSize;
            const qreal additionalOffset = yLeftFirst - yHigher;

            qreal finalY = 0.0;

            // define line number used to determinate if is a subdivision or not
            int subdivisionIndex = qCeil(yHigher / trigoCache.correctedAngleLeftCellSize);

            qreal startingY = yLeftFirst + offsetY + offsetX + additionalOffset;

            while (finalY < yBottom) {
                // calculate where the ending point will be based off the angle
                finalY = startingY - length2;

                gc.setPen(qAbs(subdivisionIndex) % subdivisionX == 0 ? mainPen : subdivisionPen);
                gc.drawLine(QPointF(0.0, startingY), QPointF(xRight, finalY));

                subdivisionIndex++;
                startingY += scaleCoeffX * trigoCache.correctedAngleLeftCellSize;
            }
        }

        // right angle (almost the same thing, except starting the lines on the right side)
        if (trigoCache.correctedAngleRightCellSize > 0 && m_d->config.angleRightActive()) {
            if (m_d->config.angleRight() > 0.0) {
                gc.setRenderHints(QPainter::Antialiasing, true);
            } else {
                // horizontal line: don't want to be antialiased
                gc.setRenderHints(QPainter::Antialiasing, false);
            }

            const qreal length2 = trigoCache.tanAngleRight * xRight;

            // let's get x, y of the line that starts in the top right corner
            const qreal yLower = 0.0;
            const qreal yHigher = yLower - length2;

            const qreal yLeftFirst = (yHigher / trigoCache.correctedAngleRightCellSize) * trigoCache.correctedAngleRightCellSize;
            const qreal additionalOffset = yLeftFirst - yHigher;

            qreal finalY = 0.0;

            // define line number used to determinate if is a subdivision or not
            int subdivisionIndex = qCeil(yHigher / trigoCache.correctedAngleRightCellSize);

            qreal startingY = yLeftFirst + offsetY - offsetX + additionalOffset;

            while (finalY < yBottom) {
                // calculate where the ending point will be based off the angle
                finalY = startingY - length2;

                gc.setPen(qAbs(subdivisionIndex) % subdivisionY == 0 ? mainPen : subdivisionPen);
                gc.drawLine(QPointF(xRight, startingY), QPointF(0.0, finalY));

                subdivisionIndex++;
                startingY += scaleCoeffY * trigoCache.correctedAngleRightCellSize;
            }
        }

        // vertical
        if (trigoCache.verticalSpace > 0) {
            QPen verticalPen = m_d->config.penVertical();
            if (verticalPen.style() != Qt::SolidLine) {
                verticalPen.setDashOffset(updateRectInImagePixels.top() * scale);
            }
            gc.setPen(verticalPen);
            gc.setRenderHints(QPainter::Antialiasing, false);

            int offset = 0;
            if (m_d->config.offsetActive()) {
                offset = trigoCache.offsetPx.x();
            }

            qreal pX = (xRight - x1)/(2*trigoCache.verticalSpace);
            pX = offset + (pX - qFloor(pX)) * trigoCache.verticalSpace;
            pX = pX - trigoCache.verticalSpace * qFloor(pX/trigoCache.verticalSpace);

            while(pX <= updateRectInImagePixels.right()) {
                if (pX > updateRectInImagePixels.left()) {
                    gc.drawLine(QPointF(pX, updateRectInImagePixels.top()),QPointF(pX, qMin(yBottom, qreal(updateRectInImagePixels.bottom() + 1))));
                }
                pX += scaleCoeffX * trigoCache.verticalSpace;
            }
        }
    }

    gc.restore();
}
