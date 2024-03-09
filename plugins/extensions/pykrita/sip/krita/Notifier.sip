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
    void imageSaved(const QString &filename);
    void imageClosed(const QString &filename);

    void documentCreated(Document* document);
    void documentSaved(const QString &filename, Document *document);
    void documentIsBeingSaved(const QString &filename, Document *document);
    void documentClosed(const QString &filename);
    void documentModified(bool modified, Document *document);
    void documentUpdated(Document *document);
    void documentGuidesUpdated(Document *document);
    void documentGridUpdated(Document *document);
    void documentAudioLevelUpdated(Document *document);
    void documentAudioTracksUpdated(Document *document);

    void viewCreated(View *view);
    void viewClosed(View *view);

    void windowIsBeingCreated(Window *window);
    void windowCreated();

    void configurationChanged();
};
