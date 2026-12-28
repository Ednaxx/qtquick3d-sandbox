#pragma once

#include <QList>
#include <QObject>
#include <QPointF>
#include <QVector3D>
#include <QtQml/qqmlregistration.h>

// Vector maths for Gizmo.qml and ObjectInput.qml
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

    // Where the ray meets the plane through planePoint with normal planeNormal.
    // NaN coordinates when the ray is parallel to the plane, or meets it behind the ray's origin.
    Q_INVOKABLE QVector3D intersectPlane(const QVector3D &rayOrigin, const QVector3D &rayDirection,
                                         const QVector3D &planePoint, const QVector3D &planeNormal) const;

    // Distance from point to the segment between from and to.
    Q_INVOKABLE qreal distanceToSegment(const QPointF &point, const QPointF &from, const QPointF &to) const;

    // Distance from point to the line through points, in order. Infinity when there are fewer than two points.
    Q_INVOKABLE qreal distanceToPolyline(const QPointF &point, const QList<QPointF> &points) const;

    // The point on the infinite line through from and to that is closest to point.
    // NaN coordinates when from and to are less than 1 apart, as the line's direction is then unreliable.
    Q_INVOKABLE QPointF projectOntoLine(const QPointF &point, const QPointF &from, const QPointF &to) const;

    // Signed angle in degrees, between -180 and 180, that turns the direction from centre to from onto the direction
    // from centre to to. Positive is clockwise on screen, where y points down.
    // NaN when from or to is less than 1 from centre, as the direction is then unreliable.
    Q_INVOKABLE qreal sweepAngle(const QPointF &centre, const QPointF &from, const QPointF &to) const;
};
