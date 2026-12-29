#pragma once

#include <QObject>
#include <QStringList>

class Forge : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

    Q_INVOKABLE QStringList generate(int length, int quantity, int groups) const;
    Q_INVOKABLE int bits(int length, int groups) const;
    Q_INVOKABLE QString combinations(int length, int groups) const;
    Q_INVOKABLE void copy(const QString &text) const;
};
