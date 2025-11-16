#ifndef KO_GENERAL_CANVAS_OBSERVER_BASE_H
#define KO_GENERAL_CANVAS_OBSERVER_BASE_H

class KoCanvasBase;
class KoCanvasObserverBasePrivate;

#include "kritaflake_export.h"
#include <QString>
#include <QMainWindow>
#include "KoMainCanvasObserverBase.h"

/**
 * An abstract canvas observer interface class.
 * Dockers that want to be notified of the active canvas changes,
 * including the main and non-main canvases,
 * should implement that interface so that the tool controller
 * can give them the active canvas.
 * 
 * If you only want to observe the main canvas changes,
 * please inherit from KoMainCanvasObserverBase instead.
 */
class KRITAFLAKE_EXPORT KoGeneralCanvasObserverBase : public KoMainCanvasObserverBase
{
};

#endif // KO_GENERAL_CANVAS_OBSERVER_BASE_H
