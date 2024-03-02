class Notifier : QObject
{
%TypeHeaderCode
#include "Notifier.h"
%End
    Notifier(const Notifier & __0);
public:
    Notifier(QObject*  parent /TransferThis/ = 0);
    virtual ~Notifier();
    bool active() const;
    void setActive(bool value);
Q_SIGNALS:
    void applicationClosing();
    void imageCreated(Document* image);
    void imageSaved(const QString &filename, Document *image);
    void imageIsBeingSaved(const QString &filename, Document *image);
    void imageClosed(const QString &filename);
    void imageModified(bool modified, Document *image);
    void imageUpdated(Document *image);
    void imageGuidesUpdated(Document *image);
    void viewCreated(View *view);
    void viewClosed(View *view);
    void windowIsBeingCreated(Window *window);
    void windowCreated();
    void configurationChanged();
};
