#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuick3D>
#include <QSurfaceFormat>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QSurfaceFormat::setDefaultFormat(QQuick3D::idealSurfaceFormat());

    QQmlApplicationEngine engine;
    engine.loadFromModule("Sandbox", "Main");

    return app.exec();
}
