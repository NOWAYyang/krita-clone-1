class GridConfig : QObject
{
%TypeHeaderCode
#include "GridConfig.h"
%End
    GridConfig(const GridConfig & __0);
public:
    bool operator==(const GridConfig &other) const;
    bool operator!=(const GridConfig &other) const;
public:
    GridConfig(QObject*  parent /TransferThis/ = 0);
    virtual ~GridConfig();

public Q_SLOTS:
    bool visible() const;
    void setVisible(bool visible);

    bool snap() const;
    void setSnap(bool snap);

    QPoint offset() const;
    void setOffset(QPoint offset);

    QPoint spacing() const;
    void setSpacing(QPoint spacing);

    int subdivision() const;
    void setSubdivision(int subdivision);

    qreal angleLeft() const;
    void setAngleLeft(qreal angleLeft);

    qreal angleRight() const;
    void setAngleRight(qreal angleRight);

    int cellSpacing() const;
    void setCellSpacing(int cellSpacing);

    QString type() const;
    void setType(const QString &gridType);

    bool offsetAspectLocked() const;
    void setOffsetAspectLocked(bool offsetAspectLocked);

    bool spacingAspectLocked() const;
    void setSpacingAspectLocked(bool spacingAspectLocked);

    QString lineTypeMain() const;
    void setLineTypeMain(const QString &lineType);

    QString lineTypeSubdivision() const;
    void setLineTypeSubdivision(const QString &lineType);

    QColor colorMain() const;
    void setColorMain(QColor colorMain);

    QColor colorSubdivision() const;
    void setColorSubdivision(QColor colorSubdivision);

    bool fromXml(const QString &xmlContent) const;
    QString toXml() const;

private:
};
