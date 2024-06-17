class MirrorAxisConfig : QObject
{
%TypeHeaderCode
#include "MirrorAxisConfig.h"
%End

%ConvertToSubClassCode
  // Need to add sub class conversion, otherwise a MirrorAxisConfig passed to a Signal is provided as a QObject instead of
  // a MirrorAxisConfig object
  // (not sure why, but explicit conversion here fix the problem)
  MirrorAxisConfig* mc = qobject_cast<MirrorAxisConfig*>(sipCpp);
  sipType = 0;
  if (mc) {
      sipType = sipType_MirrorAxisConfig;
  }
%End

    MirrorAxisConfig(const MirrorAxisConfig & __0);
public:
    bool operator==(const MirrorAxisConfig &other) const;
    bool operator!=(const MirrorAxisConfig &other) const;
public:
    MirrorAxisConfig(QObject*  parent /TransferThis/ = 0);
    virtual ~MirrorAxisConfig();

public Q_SLOTS:
    bool horizontal() const;
    void setHorizontal(bool state);

    bool vertical() const;
    void setVertical(bool state);

    bool horizontalLock() const;
    void setHorizontalLock(bool state);

    bool verticalLock() const;
    void setVerticalLock(bool state);

    bool verticalDecorationHidden() const;
    void setVerticalDecorationHidden(bool state);

    bool horizontalDecorationHidden() const;
    void setHorizontalDecorationHidden(bool state);

    float handleSize() const;
    void setHandleSize(float size);

    float horizontalHandlePosition() const;
    void setHorizontalHandlePosition(float position);

    float verticalHandlePosition() const;
    void setVerticalHandlePosition(float position);

    float horizontalAxisPosition() const;
    void setHorizontalAxisPosition(float position);

    float verticalAxisPosition() const;
    void setVerticalAxisPosition(float position);

    bool fromXml(const QString &xmlContent) const;
    QString toXml() const;

private:

};
