/*
 *  SPDX-FileCopyrightText: 2024 Grum999 <grum999@grum.fr>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */
#ifndef LIBKIS_MIRRORAXISCONFIG_H
#define LIBKIS_MIRRORAXISCONFIG_H

#include <QObject>
#include "KisMirrorAxisConfig.h"

#include "kritalibkis_export.h"
#include "libkis.h"

/**
 * The MirrorAxisConfig class encapsulates a Krita Mirror Axis configuration.
 *
 *
 * Note: the way mirror axis is managed in Krita is not simple
 * - It's an information stored into the document, that can be saved/loaded with document
 * - It's internally managed as a resource (through KisCanvasResourceProvider) an is linked to view
 *
 * This "means" that in theory, each view for document can have different settings for mirror axis but at the end, only
 * one of this resource state is saved in document (which one?)
 *
 * To simplify API implementation and usage, access to Mirror Axis configuration is made through Document rather than View.
 * -> methods: Document.mirrorAxisConfig() and Document.setMirrorAxisConfig()
 *
 */
class KRITALIBKIS_EXPORT MirrorAxisConfig : public QObject
{
    Q_OBJECT

public:
    MirrorAxisConfig(KisMirrorAxisConfig *mirrorAxisConfig);

    /**
     * Create a new, empty MirrorAxisConfig.
     */
    explicit MirrorAxisConfig(QObject *parent = 0);
    ~MirrorAxisConfig() override;

    bool operator==(const MirrorAxisConfig &other) const;
    bool operator!=(const MirrorAxisConfig &other) const;

public Q_SLOTS:

    /**
     * @return true if the horizontal mirror axis is active.
     */
    bool horizontal() const;

    /**
     * @brief set horizontal mirror axis active or inactive.
     *
     * @param state set to True to activate horizontal mirror axis, False to deactivate it.
     */
    void setHorizontal(bool state);

    /**
     * @return true if the vertical mirror axis is active.
     */
    bool vertical() const;

    /**
     * @brief set vertical mirror axis active or inactive.
     *
     * @param state set to True to activate vertical mirror axis, False to deactivate it.
     */
    void setVertical(bool state);

    /**
     * @return true if the horizontal mirror axis is locked.
     */
    bool horizontalLock() const;

    /**
     * @brief set horizontal mirror axis locked or unlocked.
     *
     * @param state set to True to lock horizontal mirror axis, False to unlock it.
     */
    void setHorizontalLock(bool state);

    /**
     * @return true if the vertical mirror axis is locked.
     */
    bool verticalLock() const;

    /**
     * @brief set vertical mirror axis locked or unlocked.
     *
     * @param state set to True to lock vertical mirror axis, False to unlock it.
     */
    void setVerticalLock(bool state);

    /**
     * @return true if the horizontal mirror axis is hidden.
     */
    bool horizontalDecorationHidden() const;

    /**
     * @brief set horizontal mirror axis visible or hidden.
     *
     * @param state set to True to hide horizontal mirror axis, False to show it.
     */
    void setHorizontalDecorationHidden(bool state);

    /**
     * @return true if the vertical mirror axis is hidden.
     */
    bool verticalDecorationHidden() const;

    /**
     * @brief set vertical mirror axis visible or hidden.
     *
     * @param state set to True to hide vertical mirror axis, False to show it.
     */
    void setVerticalDecorationHidden(bool state);

    /**
     * @return mirror axis handle size in pixels
     */
    float handleSize() const;

    /**
     * @brief set mirror axis handle size.
     *
     * @param size handle size, in pixels.
     */
    void setHandleSize(float size);

    /**
     * @brief the handle position is not the axis position, use `horizontalAxisPosition()` instead
     *
     * @return horizontal mirror axis handle position, in pixels.
     */
    float horizontalHandlePosition() const;

    /**
     * @brief the handle position is not the axis position, use `setHorizontalAxisPosition()` instead
     *
     * @param position horizontal mirror axis handle position, in pixels.
     */
    void setHorizontalHandlePosition(float position);

    /**
     * @brief the handle position is not the axis position, use `verticalAxisPosition()` instead
     *
     * @return vertical mirror axis handle position, in pixels.
     */
    float verticalHandlePosition() const;

    /**
     * @brief the handle position is not the axis position, use `setVerticalAxisPosition()` instead
     *
     * @param position vertical mirror axis handle position, in pixels.
     */
    void setVerticalHandlePosition(float position);

    /**
     * @return the horizontal mirror axis position, in pixels.
     */
    float horizontalAxisPosition() const;

    /**
     * @brief Define the horizontal mirror axis position.
     *
     * @param position position, in pixels.
     */
    void setHorizontalAxisPosition(float position);

    /**
     * @return the vertical mirror axis position, in pixels.
     */
    float verticalAxisPosition() const;

    /**
     * @brief Define the vertical mirror axis position.
     *
     * @param position position, in pixels.
     */
    void setVerticalAxisPosition(float position);

    /**
     * @brief define the horinzontal & vertical mirror axis setups from a XML string
     *
     * @param xmlContent the XML definition of mirror axis
     */
    bool fromXml(const QString &xmlContent) const;

    /**
     * @return the mirror axis setup as a XML string
     */
    QString toXml() const;

private:
    friend class Document;

    KisMirrorAxisConfig mirrorAxisConfig() const;

private:
    struct Private;
    Private *d;
};

#endif // LIBKIS_MIRRORAXISCONFIG_H
