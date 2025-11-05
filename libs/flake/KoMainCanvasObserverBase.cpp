/* This file is part of the KDE project
 * SPDX-FileCopyrightText: 2007 Thomas Zander <zander@kde.org>
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

#include "KoMainCanvasObserverBase.h"
#include <QPointer>
#include <KoCanvasBase.h>

class KoMainCanvasObserverBasePrivate
{
public:
    KoMainCanvasObserverBasePrivate()
        : canvas(0)
    {}

    ~KoMainCanvasObserverBasePrivate()
    {}

    QPointer<KoCanvasBase> canvas;
};

KoMainCanvasObserverBase::KoMainCanvasObserverBase()
    : d(new KoMainCanvasObserverBasePrivate)
{
}

KoMainCanvasObserverBase::~KoMainCanvasObserverBase()
{
    delete d;
}

void KoMainCanvasObserverBase::setObservedCanvas(KoCanvasBase* canvas)
{
    d->canvas = canvas;
    setCanvas(canvas);
}

void KoMainCanvasObserverBase::unsetObservedCanvas()
{
    d->canvas = 0;
    unsetCanvas();
}

KoCanvasBase* KoMainCanvasObserverBase::observedCanvas() const
{
    return d->canvas;
}
