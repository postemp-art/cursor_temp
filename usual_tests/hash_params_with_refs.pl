#!/usr/bin/perl
#
# Пример: параметры функции передаются через хеш.
# В хеш кладут и обычные значения, и ссылки (на скаляр, массив, хеш, код).
#

use strict;
use warnings;
use utf8;
use Data::Dumper;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Indent   = 1;

binmode STDOUT, ':encoding(UTF-8)';

# ---------------------------------------------------------------------------
# Функция принимает ОДИН аргумент — ссылку на хеш параметров.
# Значения копируются (изменения внутри не видны снаружи).
# Ссылки позволяют читать/менять исходные структуры.
# ---------------------------------------------------------------------------
sub process_user {
    my ($params) = @_;

    # Обычные скалярные значения (копии)
    my $name  = $params->{name}  // 'unknown';
    my $age   = $params->{age}   // 0;
    my $debug = $params->{debug} // 0;

    # Ссылки
    my $counter_ref = $params->{counter_ref};  # \$scalar
    my $tags_ref    = $params->{tags_ref};     # \@array
    my $meta_ref    = $params->{meta_ref};     # \%hash
    my $logger      = $params->{logger};       # \&coderef (опционально)

    print "=== process_user ===\n";
    print "name=$name, age=$age\n";

    # Через ссылку на скаляр можно изменить переменную снаружи
    if (defined $counter_ref) {
        $$counter_ref++;
        print "counter (через ссылку) = $$counter_ref\n";
    }

    # Через ссылку на массив — читаем и дополняем исходный массив
    if (defined $tags_ref) {
        push @{$tags_ref}, 'processed';
        print "tags = [@{$tags_ref}]\n";
    }

    # Через ссылку на хеш — меняем исходный хеш
    if (defined $meta_ref) {
        $meta_ref->{status} = 'ok';
        $meta_ref->{name}   = $name;
        print "meta = ", Dumper($meta_ref);
    }

    # Ссылка на код — callback
    if (defined $logger && ref($logger) eq 'CODE') {
        $logger->("обработан пользователь: $name");
    }

    # Локальное изменение копии age НЕ влияет на внешнюю переменную
    $age = $age + 100;
    print "age внутри функции (копия) = $age\n";

    return 1;
}

# ============================ вызов ============================

my $name    = 'Alice';
my $age     = 30;
my $counter = 0;
my @tags    = ('admin', 'vip');
my %meta    = ( role => 'user', city => 'Moscow' );

# Передаём хеш параметров:
#   - name, age, debug  — обычные значения (копии)
#   - counter_ref       — ссылка на скаляр  (\$counter)
#   - tags_ref          — ссылка на массив  (\@tags)
#   - meta_ref          — ссылка на хеш     (\%meta)
#   - logger            — ссылка на функцию (\&...)
process_user({
    name        => $name,
    age         => $age,
    debug       => 1,
    counter_ref => \$counter,
    tags_ref    => \@tags,
    meta_ref    => \%meta,
    logger      => sub {
        my ($msg) = @_;
        print "[LOG] $msg\n";
    },
});

print "\n=== после вызова (снаружи) ===\n";
print "age снаружи (не изменился, была копия) = $age\n";
print "counter снаружи (изменился через ссылку) = $counter\n";
print "tags снаружи = [@tags]\n";
print "meta снаружи = ", Dumper(\%meta);

# Тот же стиль, что в FILE_TOOLS::get_file_stat({ filename => ..., ... })
# Можно сначала собрать хеш, потом передать ссылку на него:
my %args = (
    name        => 'Bob',
    age         => 25,
    counter_ref => \$counter,
    tags_ref    => \@tags,
    meta_ref    => \%meta,
);
process_user(\%args);

exit 0;
