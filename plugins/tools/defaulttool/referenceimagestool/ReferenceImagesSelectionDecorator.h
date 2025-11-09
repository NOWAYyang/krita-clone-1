#ifndef REFERENCE_IMAGES_SELECTION_DECORATOR_H
#define REFERENCE_IMAGES_SELECTION_DECORATOR_H

#include <KoFlake.h>

#include <QPainter>

class KoSelection;
class KoCanvasResourceProvider;
class KisCoordinatesConverter;
class KisHandlePainterHelper;

/**
 * The ReferenceImagesSelectionDecorator is used to paint extra user-interface items on top of a selection.
 */
class ReferenceImagesSelectionDecorator
{
public:
    /**
     * Constructor.
     * @param arrows the direction that needs highlighting. (currently unused)
     * @param rotationHandles if true; the rotation handles will be drawn
     * @param shearHandles if true; the shearhandles will be drawn
     */
    ReferenceImagesSelectionDecorator(KoCanvasResourceProvider *resourceManager);

    /**
     * paint the decorations.
     * @param painter the painter to paint to.
     * @param converter to convert between internal and view coordinates.
     */
    void paint(QPainter &painter, const KisCoordinatesConverter &converter);

    /**
     * set the selection that is to be painted.
     * @param selection the current selection.
     */
    void setSelection(KoSelection *selection);

    /**
     * set the radius of the selection handles
     * @param radius the new handle radius
     */
    void setHandleRadius(int radius);

    /**
     * set the thickness of decoration lines, used for HiDPI support.
     * @param thickness -- the new thickness
     */
    void setDecorationThickness(int thickness);

private:
    KoFlake::AnchorPosition m_hotPosition;
    KoSelection *m_selection{nullptr};
    int m_handleRadius{7};
    int m_decorationThickness{1};

    KisHandlePainterHelper
    createHandlePainterHelper(QPainter *painter, KoShape *shape, const KisCoordinatesConverter &converter);
};

#endif
