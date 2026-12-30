#include "OrbitState.h"

#include <QtMath>

#include <algorithm>

namespace {
constexpr qreal DegreesPerPixel = 0.3;
constexpr qreal MaxPitch = 90;
constexpr qreal MinDistance = 0.01;
constexpr qreal MaxDistance = 1000;
}

QVector3D OrbitState::position() const
{
    // Cameras look along -Z, so stepping back from the target is +Z.
    return m_target + rotation().rotatedVector(QVector3D(0, 0, m_distance));
}

QQuaternion OrbitState::rotation() const
{
    return QQuaternion::fromEulerAngles(m_pitch, m_yaw, 0);
}

qreal OrbitState::clipNear() const
{
    return m_distance * 0.01;
}

qreal OrbitState::clipFar() const
{
    return m_distance * 100;
}

void OrbitState::orbit(qreal dx, qreal dy)
{
    m_yaw -= dx * DegreesPerPixel;
    m_pitch = std::clamp(m_pitch - dy * DegreesPerPixel, -MaxPitch, MaxPitch);
    Q_EMIT changed();
}

void OrbitState::pan(qreal dx, qreal dy)
{
    if (m_viewHeight <= 0) {
        return;
    }

    // Size of one pixel at the target, in scene units.
    const qreal unitsPerPixel = 2 * m_distance * qTan(qDegreesToRadians(m_fieldOfView / 2)) / m_viewHeight;

    // The camera moves against the drag, so the scene follows the pointer.
    // Screen y points down and scene y points up, hence the sign of dy.
    m_target += rotation().rotatedVector(QVector3D(-dx, dy, 0) * unitsPerPixel);
    Q_EMIT changed();
}

void OrbitState::zoom(qreal factor)
{
    m_distance = std::clamp(m_distance * factor, MinDistance, MaxDistance);
    Q_EMIT changed();
}
