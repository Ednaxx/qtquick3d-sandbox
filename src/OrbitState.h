#pragma once

#include <QObject>
#include <QQuaternion>
#include <QVector3D>
#include <QtQml/qqmlregistration.h>

// State and maths behind OrbitCamera.qml.
class OrbitState : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    // Set by the view, so that pan() can follow the pointer.
    Q_PROPERTY(qreal viewHeight MEMBER m_viewHeight)
    Q_PROPERTY(qreal fieldOfView MEMBER m_fieldOfView)

    Q_PROPERTY(QVector3D position READ position NOTIFY changed)
    Q_PROPERTY(QQuaternion rotation READ rotation NOTIFY changed)
    Q_PROPERTY(qreal clipNear READ clipNear NOTIFY changed)
    Q_PROPERTY(qreal clipFar READ clipFar NOTIFY changed)

public:
    using QObject::QObject;

    QVector3D position() const;
    QQuaternion rotation() const;
    qreal clipNear() const;
    qreal clipFar() const;

    // dx and dy are pointer movement in pixels.
    Q_INVOKABLE void orbit(qreal dx, qreal dy);
    Q_INVOKABLE void pan(qreal dx, qreal dy);
    // Multiplies the distance: below 1 moves closer, above 1 moves away.
    Q_INVOKABLE void zoom(qreal factor);

Q_SIGNALS:
    void changed();

private:
    QVector3D m_target;
    qreal m_yaw = 0;
    qreal m_pitch = -25;
    qreal m_distance = 400;

    qreal m_viewHeight = 0;
    qreal m_fieldOfView = 60; // vertical, in degrees
};
