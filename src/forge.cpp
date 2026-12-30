#include "forge.h"

#include <QClipboard>
#include <QGuiApplication>
#include <QMimeData>
#include <gmpxx.h>
#include <sodium.h>

namespace {
const QByteArray alphabets[] = {
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
    "abcdefghijklmnopqrstuvwxyz",
    "0123456789",
    R"symbols(!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~)symbols"
};

bool valid(int length, int groups)
{
    return length >= 4 && length <= 64 && groups >= 1 && groups <= 15;
}
}

QStringList Forge::generate(int length, int quantity, int groups) const
{
    if (!valid(length, groups) || quantity < 1 || quantity > 20)
        return {};

    QByteArray pool;
    QByteArray membership;
    for (int i = 0; i < 4; ++i) {
        if (groups & (1 << i)) {
            pool += alphabets[i];
            membership += QByteArray(alphabets[i].size(), char(1 << i));
        }
    }

    // Reject the entire candidate if any required set is missing. This gives
    // every valid password the same probability, even for short lengths.
    QStringList passwords;
    QString candidate(length, Qt::Uninitialized);
    while (passwords.size() < quantity) {
        int seen = 0;
        for (auto &character : candidate) {
            const auto index = randombytes_uniform(pool.size());
            character = QLatin1Char(pool.at(index));
            seen |= membership.at(index);
        }
        if (seen == groups)
            passwords.append(candidate);
    }
    return passwords;
}

static mpz_class countPasswords(int length, int groups)
{
    if (!valid(length, groups))
        return 0;

    // Inclusion-exclusion counts the same set of strings accepted above.
    mpz_class count = 0;
    mpz_class power;
    for (int subset = groups; subset; subset = (subset - 1) & groups) {
        int size = 0;
        for (int i = 0; i < 4; ++i)
            if (subset & (1 << i))
                size += alphabets[i].size();

        const auto missing = qPopulationCount(unsigned(groups ^ subset));
        mpz_ui_pow_ui(power.get_mpz_t(), size, length);
        if (missing % 2)
            count -= power;
        else
            count += power;
    }
    return count;
}

int Forge::bits(int length, int groups) const
{
    const auto count = countPasswords(length, groups);
    return int(mpz_sizeinbase(count.get_mpz_t(), 2)) - 1;
}

QString Forge::combinations(int length, int groups) const
{
    // Keep every digit when passing the count to QML.
    return QString::fromStdString(countPasswords(length, groups).get_str());
}

void Forge::copy(const QString &text) const
{
    auto *data = new QMimeData;
    data->setText(text);
#ifdef Q_OS_WIN
    // Ask Windows to omit this clipboard entry from history and cloud sync.
    data->setData("application/x-qt-windows-mime;value=\"ExcludeClipboardContentFromMonitorProcessing\"", "1");
#else
    data->setData("application/x-kde-passwordManagerHint", "secret");
#endif
    QGuiApplication::clipboard()->setMimeData(data);
}
