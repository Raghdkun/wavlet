// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetBudgetCollection on Isar {
  IsarCollection<int, Budget> get budgets => this.collection();
}

const BudgetSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'Budget',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(
        name: 'categoryKey',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'limitAmount',
        type: IsarType.double,
      ),
      IsarPropertySchema(
        name: 'currency',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'period',
        type: IsarType.byte,
        enumMap: {"weekly": 0, "monthly": 1},
      ),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<int, Budget>(
    serialize: serializeBudget,
    deserialize: deserializeBudget,
    deserializeProperty: deserializeBudgetProp,
  ),
  embeddedSchemas: [],
);

@isarProtected
int serializeBudget(IsarWriter writer, Budget object) {
  IsarCore.writeString(writer, 1, object.categoryKey);
  IsarCore.writeDouble(writer, 2, object.limitAmount);
  IsarCore.writeString(writer, 3, object.currency);
  IsarCore.writeByte(writer, 4, object.period.index);
  return object.id;
}

@isarProtected
Budget deserializeBudget(IsarReader reader) {
  final object = Budget();
  object.id = IsarCore.readId(reader);
  object.categoryKey = IsarCore.readString(reader, 1) ?? '';
  object.limitAmount = IsarCore.readDouble(reader, 2);
  object.currency = IsarCore.readString(reader, 3) ?? '';
  {
    if (IsarCore.readNull(reader, 4)) {
      object.period = BudgetPeriod.weekly;
    } else {
      object.period =
          _budgetPeriod[IsarCore.readByte(reader, 4)] ?? BudgetPeriod.weekly;
    }
  }
  return object;
}

@isarProtected
dynamic deserializeBudgetProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readDouble(reader, 2);
    case 3:
      return IsarCore.readString(reader, 3) ?? '';
    case 4:
      {
        if (IsarCore.readNull(reader, 4)) {
          return BudgetPeriod.weekly;
        } else {
          return _budgetPeriod[IsarCore.readByte(reader, 4)] ??
              BudgetPeriod.weekly;
        }
      }
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _BudgetUpdate {
  bool call({
    required int id,
    String? categoryKey,
    double? limitAmount,
    String? currency,
    BudgetPeriod? period,
  });
}

class _BudgetUpdateImpl implements _BudgetUpdate {
  const _BudgetUpdateImpl(this.collection);

  final IsarCollection<int, Budget> collection;

  @override
  bool call({
    required int id,
    Object? categoryKey = ignore,
    Object? limitAmount = ignore,
    Object? currency = ignore,
    Object? period = ignore,
  }) {
    return collection.updateProperties([
          id
        ], {
          if (categoryKey != ignore) 1: categoryKey as String?,
          if (limitAmount != ignore) 2: limitAmount as double?,
          if (currency != ignore) 3: currency as String?,
          if (period != ignore) 4: period as BudgetPeriod?,
        }) >
        0;
  }
}

sealed class _BudgetUpdateAll {
  int call({
    required List<int> id,
    String? categoryKey,
    double? limitAmount,
    String? currency,
    BudgetPeriod? period,
  });
}

class _BudgetUpdateAllImpl implements _BudgetUpdateAll {
  const _BudgetUpdateAllImpl(this.collection);

  final IsarCollection<int, Budget> collection;

  @override
  int call({
    required List<int> id,
    Object? categoryKey = ignore,
    Object? limitAmount = ignore,
    Object? currency = ignore,
    Object? period = ignore,
  }) {
    return collection.updateProperties(id, {
      if (categoryKey != ignore) 1: categoryKey as String?,
      if (limitAmount != ignore) 2: limitAmount as double?,
      if (currency != ignore) 3: currency as String?,
      if (period != ignore) 4: period as BudgetPeriod?,
    });
  }
}

extension BudgetUpdate on IsarCollection<int, Budget> {
  _BudgetUpdate get update => _BudgetUpdateImpl(this);

  _BudgetUpdateAll get updateAll => _BudgetUpdateAllImpl(this);
}

sealed class _BudgetQueryUpdate {
  int call({
    String? categoryKey,
    double? limitAmount,
    String? currency,
    BudgetPeriod? period,
  });
}

class _BudgetQueryUpdateImpl implements _BudgetQueryUpdate {
  const _BudgetQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<Budget> query;
  final int? limit;

  @override
  int call({
    Object? categoryKey = ignore,
    Object? limitAmount = ignore,
    Object? currency = ignore,
    Object? period = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (categoryKey != ignore) 1: categoryKey as String?,
      if (limitAmount != ignore) 2: limitAmount as double?,
      if (currency != ignore) 3: currency as String?,
      if (period != ignore) 4: period as BudgetPeriod?,
    });
  }
}

extension BudgetQueryUpdate on IsarQuery<Budget> {
  _BudgetQueryUpdate get updateFirst => _BudgetQueryUpdateImpl(this, limit: 1);

  _BudgetQueryUpdate get updateAll => _BudgetQueryUpdateImpl(this);
}

class _BudgetQueryBuilderUpdateImpl implements _BudgetQueryUpdate {
  const _BudgetQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<Budget, Budget, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? categoryKey = ignore,
    Object? limitAmount = ignore,
    Object? currency = ignore,
    Object? period = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (categoryKey != ignore) 1: categoryKey as String?,
        if (limitAmount != ignore) 2: limitAmount as double?,
        if (currency != ignore) 3: currency as String?,
        if (period != ignore) 4: period as BudgetPeriod?,
      });
    } finally {
      q.close();
    }
  }
}

extension BudgetQueryBuilderUpdate
    on QueryBuilder<Budget, Budget, QOperations> {
  _BudgetQueryUpdate get updateFirst =>
      _BudgetQueryBuilderUpdateImpl(this, limit: 1);

  _BudgetQueryUpdate get updateAll => _BudgetQueryBuilderUpdateImpl(this);
}

const _budgetPeriod = {
  0: BudgetPeriod.weekly,
  1: BudgetPeriod.monthly,
};

extension BudgetQueryFilter on QueryBuilder<Budget, Budget, QFilterCondition> {
  QueryBuilder<Budget, Budget, QAfterFilterCondition> idEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> idGreaterThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> idGreaterThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> idLessThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> idLessThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 0,
          lower: lower,
          upper: upper,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      categoryKeyGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      categoryKeyLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> categoryKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> limitAmountEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 2,
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> limitAmountGreaterThan(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 2,
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      limitAmountGreaterThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 2,
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> limitAmountLessThan(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 2,
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      limitAmountLessThanOrEqualTo(
    double value, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 2,
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> limitAmountBetween(
    double lower,
    double upper, {
    double epsilon = Filter.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      currencyGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 3,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 3,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 3,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> currencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 3,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> periodEqualTo(
    BudgetPeriod value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 4,
          value: value.index,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> periodGreaterThan(
    BudgetPeriod value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 4,
          value: value.index,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition>
      periodGreaterThanOrEqualTo(
    BudgetPeriod value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 4,
          value: value.index,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> periodLessThan(
    BudgetPeriod value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 4,
          value: value.index,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> periodLessThanOrEqualTo(
    BudgetPeriod value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 4,
          value: value.index,
        ),
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterFilterCondition> periodBetween(
    BudgetPeriod lower,
    BudgetPeriod upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 4,
          lower: lower.index,
          upper: upper.index,
        ),
      );
    });
  }
}

extension BudgetQueryObject on QueryBuilder<Budget, Budget, QFilterCondition> {}

extension BudgetQuerySortBy on QueryBuilder<Budget, Budget, QSortBy> {
  QueryBuilder<Budget, Budget, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByCategoryKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        1,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByCategoryKeyDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        1,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByLimitAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByLimitAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByCurrency(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        3,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByCurrencyDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        3,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByPeriod() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> sortByPeriodDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }
}

extension BudgetQuerySortThenBy on QueryBuilder<Budget, Budget, QSortThenBy> {
  QueryBuilder<Budget, Budget, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByCategoryKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByCategoryKeyDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByLimitAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByLimitAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByCurrency(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByCurrencyDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByPeriod() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4);
    });
  }

  QueryBuilder<Budget, Budget, QAfterSortBy> thenByPeriodDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc);
    });
  }
}

extension BudgetQueryWhereDistinct on QueryBuilder<Budget, Budget, QDistinct> {
  QueryBuilder<Budget, Budget, QAfterDistinct> distinctByCategoryKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterDistinct> distinctByLimitAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2);
    });
  }

  QueryBuilder<Budget, Budget, QAfterDistinct> distinctByCurrency(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Budget, Budget, QAfterDistinct> distinctByPeriod() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4);
    });
  }
}

extension BudgetQueryProperty1 on QueryBuilder<Budget, Budget, QProperty> {
  QueryBuilder<Budget, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<Budget, String, QAfterProperty> categoryKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<Budget, double, QAfterProperty> limitAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<Budget, String, QAfterProperty> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<Budget, BudgetPeriod, QAfterProperty> periodProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension BudgetQueryProperty2<R> on QueryBuilder<Budget, R, QAfterProperty> {
  QueryBuilder<Budget, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<Budget, (R, String), QAfterProperty> categoryKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<Budget, (R, double), QAfterProperty> limitAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<Budget, (R, String), QAfterProperty> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<Budget, (R, BudgetPeriod), QAfterProperty> periodProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}

extension BudgetQueryProperty3<R1, R2>
    on QueryBuilder<Budget, (R1, R2), QAfterProperty> {
  QueryBuilder<Budget, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<Budget, (R1, R2, String), QOperations> categoryKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<Budget, (R1, R2, double), QOperations> limitAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<Budget, (R1, R2, String), QOperations> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<Budget, (R1, R2, BudgetPeriod), QOperations> periodProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }
}
