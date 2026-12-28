#include "GizmoMath.h"

#include <QtMath>

#include <algorithm>
#include <limits>

qreal GizmoMath::closestOnAxis(const QVector3D &rayOrigin, const QVector3D &rayDirection,
                               const QVector3D &axisOrigin, const QVector3D &axisDirection) const
{
    // Minimises |axisOrigin + s * axis - (rayOrigin + t * ray)| over s and t.
    const qreal a = QVector3D::dotProduct(axisDirection, axisDirection);
    const qreal b = QVector3D::dotProduct(axisDirection, rayDirection);
    const qreal c = QVector3D::dotProduct(rayDirection, rayDirection);
    const QVector3D w = axisOrigin - rayOrigin;
    const qreal d = QVector3D::dotProduct(axisDirection, w);
    const qreal e = QVector3D::dotProduct(rayDirection, w);

    const qreal denominator = a * c - b * b;
    if (denominator <= 1e-9 * a * c) {
        return std::numeric_limits<qreal>::quiet_NaN();
    }
    // Position along the ray. Behind its origin means behind the camera.
    const qreal t = (a * e - b * d) / denominator;
    if (t <= 0) {
        return std::numeric_limits<qreal>::quiet_NaN();
    }
    return (b * e - c * d) / denominator;
}

QVector3D GizmoMath::intersectPlane(const QVector3D &rayOrigin, const QVector3D &rayDirection,
                                    const QVector3D &planePoint, const QVector3D &planeNormal) const
{
    const qreal along = QVector3D::dotProduct(rayDirection, planeNormal);
    if (qAbs(along) <= 1e-9 * rayDirection.length() * planeNormal.length()) {
        const float nan = std::numeric_limits<float>::quiet_NaN();
        return {nan, nan, nan};
    }
    // Position along the ray. Behind its origin means behind the camera.
    const qreal t = QVector3D::dotProduct(planePoint - rayOrigin, planeNormal) / along;
    if (t <= 0) {
        const float nan = std::numeric_limits<float>::quiet_NaN();
        return {nan, nan, nan};
    }
    return rayOrigin + rayDirection * t;
}

qreal GizmoMath::distanceToSegment(const QPointF &point, const QPointF &from, const QPointF &to) const
{
    const QPointF line = to - from;
    const qreal lengthSquared = QPointF::dotProduct(line, line);
    // Where the closest point lies along the segment: 0 at from, 1 at to.
    const qreal k = lengthSquared > 0 ? std::clamp(QPointF::dotProduct(point - from, line) / lengthSquared, 0.0, 1.0) : 0.0;
    const QPointF gap = point - (from + line * k);
    return qSqrt(QPointF::dotProduct(gap, gap));
}

qreal GizmoMath::distanceToPolyline(const QPointF &point, const QList<QPointF> &points) const
{
    qreal best = std::numeric_limits<qreal>::infinity();
    for (qsizetype i = 1; i < points.size(); ++i) {
        best = std::min(best, distanceToSegment(point, points[i - 1], points[i]));
    }
    return best;
}

QPointF GizmoMath::projectOntoLine(const QPointF &point, const QPointF &from, const QPointF &to) const
{
    const QPointF line = to - from;
    const qreal lengthSquared = QPointF::dotProduct(line, line);
    if (lengthSquared < 1) {
        const qreal nan = std::numeric_limits<qreal>::quiet_NaN();
        return {nan, nan};
    }
    return from + line * (QPointF::dotProduct(point - from, line) / lengthSquared);
}

qreal GizmoMath::sweepAngle(const QPointF &centre, const QPointF &from, const QPointF &to) const
{
    const QPointF a = from - centre;
    const QPointF b = to - centre;
    if (QPointF::dotProduct(a, a) < 1 || QPointF::dotProduct(b, b) < 1) {
        return std::numeric_limits<qreal>::quiet_NaN();
    }
    return qRadiansToDegrees(std::atan2(a.x() * b.y() - a.y() * b.x(), QPointF::dotProduct(a, b)));
}
