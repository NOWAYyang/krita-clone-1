# !/bin/zsh

# False positive to be checked manually:
# QApplication -> qApp
# QVariant -> QVariantList
# QDebug -> qDebug
# QColor -> Qrgb
# test if QtTest can be replaced by QTest (it will be less heavy on includes)
#keywords=(QString QList QWidget QVector QPointer QRect QPointF QMap QSharedPointer QStringList QImage QTransform QPainter QMutex QHash QPair QIcon QPainterPath QPolygonF QUrl QSet)

#done: QComboBox QBitArray QFrame QToolButton QTimer QByteArray QLabel QDialog
#wip: QDockWidget QScopedPointer
keywords=(QList QPair QMutex QHash QSet QStyledItemDelegate QScroller)
for f in **/*.{h,hpp}; do
    for keyword in $keywords; do
        found=`grep -wr $keyword $f`;
        if [[ ! -z $found && `echo $found | wc -l` -eq 1 ]]; then
            if [ `grep -o "include" <<< "$found"` ]; then
                echo "$f - $found";
                sed -i "/.*#include . *$keyword.*/d" $f;
            fi
        fi
    done
done

for f in **/*.{cc,cpp}; do
    for keyword in $keywords; do
        found=`grep -r $keyword $f`;
        if [[ ! -z $found && `echo $found | wc -l` -eq 1 ]]; then
            if [ `grep -o "include" <<< "$found"` ]; then
                echo "$f - $found";
                sed -i "/.*#include . *$keyword.*/d" $f;
            fi
        fi
    done
done
