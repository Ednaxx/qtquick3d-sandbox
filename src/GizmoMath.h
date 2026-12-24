#pragma once

#include <QObject>
#include <QPointF>
#include <QVector3D>
#include <QtQml/qqmlregistration.h>

// Vector maths for Gizmo.qml
class GizmoMath : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    using QObject::QObject;

    // The point on the axis line (axisOrigin + s * axisDirection) closest to the ray, returned as s.
    // NaN when the ray and the axis are parallel, or when they come closest behind the ray's origin.
    Q_INVOKABLE qreal closestOnAxis(const QVector3D &rayOrigin, const QVector3D &rayDirection,
                                    const QVector3D &axisOrigin, const QVector3D &axisDirection) const;

    // Distance from point to the segment between from and to.
    Q_INVOKABLE qreal distanceToSegment(const QPointF &point, const QPointF &from, const QPointF &to) const;

    // The point on the infinite line through from and to that is closest to point.
    // NaN coordinates when from and to are less than 1 apart, as the line's direction is then unreliable.
    Q_INVOKABLE QPointF projectOntoLine(const QPointF &point, const QPointF &from, const QPointF &to) const;
};
