#include "IconImageProvider.h"
#include <QFile>
#include <QIcon>
#include <QSize>
#include <QPainter>
#include <QPixmap>

IconImageProvider::IconImageProvider() : QQuickImageProvider(QQuickImageProvider::Pixmap) {}

QPixmap IconImageProvider::requestPixmap(const QString &id, QSize *size, const QSize &requestedSize)
{
    const QSize targetSize = requestedSize.isValid() ? requestedSize : QSize(64, 64);
    if (size) *size = targetSize;
    const QStringList paths = {
        QStringLiteral(":/qt/qml/Celestial/icons/Celestial-Dark/places/256/%1.png").arg(id),
        QStringLiteral(":/qt/qml/Celestial/icons/Celestial-Dark/places/scalable/%1.svg").arg(id),
        QStringLiteral(":/qt/qml/Celestial/icons/Celestial-Dark/mimetypes/scalable/%1.svg").arg(id)
    };
    for (const QString &p : paths) {
        if (QFile::exists(p)) {
            QPixmap pm = QIcon(p).pixmap(targetSize);
            if (!pm.isNull()) return pm;
        }
    }
    QIcon icon = QIcon::fromTheme(id, QIcon::fromTheme("application-x-executable"));
    QPixmap pixmap = icon.pixmap(targetSize);
    if (!pixmap.isNull()) return pixmap;
    pixmap = QPixmap(targetSize);
    pixmap.fill(QColor("#4A3568"));
    return pixmap;
}
