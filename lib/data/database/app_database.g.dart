// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CuentasTable extends Cuentas with TableInfo<$CuentasTable, Cuenta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuentasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconoMeta = const VerificationMeta('icono');
  @override
  late final GeneratedColumn<String> icono = GeneratedColumn<String>(
    'icono',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<int> saldoInicial = GeneratedColumn<int>(
    'saldo_inicial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _divisaMeta = const VerificationMeta('divisa');
  @override
  late final GeneratedColumn<String> divisa = GeneratedColumn<String>(
    'divisa',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EUR'),
  );
  static const VerificationMeta _incluidaEnTotalMeta = const VerificationMeta(
    'incluidaEnTotal',
  );
  @override
  late final GeneratedColumn<bool> incluidaEnTotal = GeneratedColumn<bool>(
    'incluida_en_total',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("incluida_en_total" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _archivadaMeta = const VerificationMeta(
    'archivada',
  );
  @override
  late final GeneratedColumn<bool> archivada = GeneratedColumn<bool>(
    'archivada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archivada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    icono,
    color,
    saldoInicial,
    divisa,
    incluidaEnTotal,
    archivada,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuentas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cuenta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('icono')) {
      context.handle(
        _iconoMeta,
        icono.isAcceptableOrUnknown(data['icono']!, _iconoMeta),
      );
    } else if (isInserting) {
      context.missing(_iconoMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    }
    if (data.containsKey('divisa')) {
      context.handle(
        _divisaMeta,
        divisa.isAcceptableOrUnknown(data['divisa']!, _divisaMeta),
      );
    }
    if (data.containsKey('incluida_en_total')) {
      context.handle(
        _incluidaEnTotalMeta,
        incluidaEnTotal.isAcceptableOrUnknown(
          data['incluida_en_total']!,
          _incluidaEnTotalMeta,
        ),
      );
    }
    if (data.containsKey('archivada')) {
      context.handle(
        _archivadaMeta,
        archivada.isAcceptableOrUnknown(data['archivada']!, _archivadaMeta),
      );
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cuenta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cuenta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      icono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icono'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      saldoInicial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo_inicial'],
      )!,
      divisa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}divisa'],
      )!,
      incluidaEnTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}incluida_en_total'],
      )!,
      archivada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archivada'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $CuentasTable createAlias(String alias) {
    return $CuentasTable(attachedDatabase, alias);
  }
}

class Cuenta extends DataClass implements Insertable<Cuenta> {
  final int id;
  final String nombre;
  final String icono;
  final int color;

  /// Dinero que había en la cuenta antes de empezar a usar TINO (céntimos).
  final int saldoInicial;

  /// Código ISO 4217 de la divisa (EUR, USD, GBP…).
  final String divisa;

  /// Si cuenta para el saldo total (p. ej., una hucha que no quiero sumar).
  final bool incluidaEnTotal;

  /// Las cuentas archivadas no se borran (tienen movimientos) pero se ocultan.
  final bool archivada;

  /// Posición en las listas (para poder reordenarlas).
  final int orden;
  const Cuenta({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    required this.saldoInicial,
    required this.divisa,
    required this.incluidaEnTotal,
    required this.archivada,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['icono'] = Variable<String>(icono);
    map['color'] = Variable<int>(color);
    map['saldo_inicial'] = Variable<int>(saldoInicial);
    map['divisa'] = Variable<String>(divisa);
    map['incluida_en_total'] = Variable<bool>(incluidaEnTotal);
    map['archivada'] = Variable<bool>(archivada);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CuentasCompanion toCompanion(bool nullToAbsent) {
    return CuentasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      icono: Value(icono),
      color: Value(color),
      saldoInicial: Value(saldoInicial),
      divisa: Value(divisa),
      incluidaEnTotal: Value(incluidaEnTotal),
      archivada: Value(archivada),
      orden: Value(orden),
    );
  }

  factory Cuenta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cuenta(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      icono: serializer.fromJson<String>(json['icono']),
      color: serializer.fromJson<int>(json['color']),
      saldoInicial: serializer.fromJson<int>(json['saldoInicial']),
      divisa: serializer.fromJson<String>(json['divisa']),
      incluidaEnTotal: serializer.fromJson<bool>(json['incluidaEnTotal']),
      archivada: serializer.fromJson<bool>(json['archivada']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'icono': serializer.toJson<String>(icono),
      'color': serializer.toJson<int>(color),
      'saldoInicial': serializer.toJson<int>(saldoInicial),
      'divisa': serializer.toJson<String>(divisa),
      'incluidaEnTotal': serializer.toJson<bool>(incluidaEnTotal),
      'archivada': serializer.toJson<bool>(archivada),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Cuenta copyWith({
    int? id,
    String? nombre,
    String? icono,
    int? color,
    int? saldoInicial,
    String? divisa,
    bool? incluidaEnTotal,
    bool? archivada,
    int? orden,
  }) => Cuenta(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    icono: icono ?? this.icono,
    color: color ?? this.color,
    saldoInicial: saldoInicial ?? this.saldoInicial,
    divisa: divisa ?? this.divisa,
    incluidaEnTotal: incluidaEnTotal ?? this.incluidaEnTotal,
    archivada: archivada ?? this.archivada,
    orden: orden ?? this.orden,
  );
  Cuenta copyWithCompanion(CuentasCompanion data) {
    return Cuenta(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      icono: data.icono.present ? data.icono.value : this.icono,
      color: data.color.present ? data.color.value : this.color,
      saldoInicial: data.saldoInicial.present
          ? data.saldoInicial.value
          : this.saldoInicial,
      divisa: data.divisa.present ? data.divisa.value : this.divisa,
      incluidaEnTotal: data.incluidaEnTotal.present
          ? data.incluidaEnTotal.value
          : this.incluidaEnTotal,
      archivada: data.archivada.present ? data.archivada.value : this.archivada,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cuenta(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('divisa: $divisa, ')
          ..write('incluidaEnTotal: $incluidaEnTotal, ')
          ..write('archivada: $archivada, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    icono,
    color,
    saldoInicial,
    divisa,
    incluidaEnTotal,
    archivada,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cuenta &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.icono == this.icono &&
          other.color == this.color &&
          other.saldoInicial == this.saldoInicial &&
          other.divisa == this.divisa &&
          other.incluidaEnTotal == this.incluidaEnTotal &&
          other.archivada == this.archivada &&
          other.orden == this.orden);
}

class CuentasCompanion extends UpdateCompanion<Cuenta> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> icono;
  final Value<int> color;
  final Value<int> saldoInicial;
  final Value<String> divisa;
  final Value<bool> incluidaEnTotal;
  final Value<bool> archivada;
  final Value<int> orden;
  const CuentasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.icono = const Value.absent(),
    this.color = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.divisa = const Value.absent(),
    this.incluidaEnTotal = const Value.absent(),
    this.archivada = const Value.absent(),
    this.orden = const Value.absent(),
  });
  CuentasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String icono,
    required int color,
    this.saldoInicial = const Value.absent(),
    this.divisa = const Value.absent(),
    this.incluidaEnTotal = const Value.absent(),
    this.archivada = const Value.absent(),
    this.orden = const Value.absent(),
  }) : nombre = Value(nombre),
       icono = Value(icono),
       color = Value(color);
  static Insertable<Cuenta> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? icono,
    Expression<int>? color,
    Expression<int>? saldoInicial,
    Expression<String>? divisa,
    Expression<bool>? incluidaEnTotal,
    Expression<bool>? archivada,
    Expression<int>? orden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (icono != null) 'icono': icono,
      if (color != null) 'color': color,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (divisa != null) 'divisa': divisa,
      if (incluidaEnTotal != null) 'incluida_en_total': incluidaEnTotal,
      if (archivada != null) 'archivada': archivada,
      if (orden != null) 'orden': orden,
    });
  }

  CuentasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? icono,
    Value<int>? color,
    Value<int>? saldoInicial,
    Value<String>? divisa,
    Value<bool>? incluidaEnTotal,
    Value<bool>? archivada,
    Value<int>? orden,
  }) {
    return CuentasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      icono: icono ?? this.icono,
      color: color ?? this.color,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      divisa: divisa ?? this.divisa,
      incluidaEnTotal: incluidaEnTotal ?? this.incluidaEnTotal,
      archivada: archivada ?? this.archivada,
      orden: orden ?? this.orden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (icono.present) {
      map['icono'] = Variable<String>(icono.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<int>(saldoInicial.value);
    }
    if (divisa.present) {
      map['divisa'] = Variable<String>(divisa.value);
    }
    if (incluidaEnTotal.present) {
      map['incluida_en_total'] = Variable<bool>(incluidaEnTotal.value);
    }
    if (archivada.present) {
      map['archivada'] = Variable<bool>(archivada.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuentasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('divisa: $divisa, ')
          ..write('incluidaEnTotal: $incluidaEnTotal, ')
          ..write('archivada: $archivada, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconoMeta = const VerificationMeta('icono');
  @override
  late final GeneratedColumn<String> icono = GeneratedColumn<String>(
    'icono',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoCategoria, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoCategoria>($CategoriasTable.$convertertipo);
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivadaMeta = const VerificationMeta(
    'archivada',
  );
  @override
  late final GeneratedColumn<bool> archivada = GeneratedColumn<bool>(
    'archivada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archivada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    icono,
    color,
    tipo,
    orden,
    archivada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('icono')) {
      context.handle(
        _iconoMeta,
        icono.isAcceptableOrUnknown(data['icono']!, _iconoMeta),
      );
    } else if (isInserting) {
      context.missing(_iconoMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    if (data.containsKey('archivada')) {
      context.handle(
        _archivadaMeta,
        archivada.isAcceptableOrUnknown(data['archivada']!, _archivadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      icono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icono'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      tipo: $CategoriasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      archivada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archivada'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoCategoria, String, String> $convertertipo =
      const EnumNameConverter<TipoCategoria>(TipoCategoria.values);
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final String nombre;
  final String icono;
  final int color;
  final TipoCategoria tipo;
  final int orden;
  final bool archivada;
  const Categoria({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    required this.tipo,
    required this.orden,
    required this.archivada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['icono'] = Variable<String>(icono);
    map['color'] = Variable<int>(color);
    {
      map['tipo'] = Variable<String>(
        $CategoriasTable.$convertertipo.toSql(tipo),
      );
    }
    map['orden'] = Variable<int>(orden);
    map['archivada'] = Variable<bool>(archivada);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      icono: Value(icono),
      color: Value(color),
      tipo: Value(tipo),
      orden: Value(orden),
      archivada: Value(archivada),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      icono: serializer.fromJson<String>(json['icono']),
      color: serializer.fromJson<int>(json['color']),
      tipo: $CategoriasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      orden: serializer.fromJson<int>(json['orden']),
      archivada: serializer.fromJson<bool>(json['archivada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'icono': serializer.toJson<String>(icono),
      'color': serializer.toJson<int>(color),
      'tipo': serializer.toJson<String>(
        $CategoriasTable.$convertertipo.toJson(tipo),
      ),
      'orden': serializer.toJson<int>(orden),
      'archivada': serializer.toJson<bool>(archivada),
    };
  }

  Categoria copyWith({
    int? id,
    String? nombre,
    String? icono,
    int? color,
    TipoCategoria? tipo,
    int? orden,
    bool? archivada,
  }) => Categoria(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    icono: icono ?? this.icono,
    color: color ?? this.color,
    tipo: tipo ?? this.tipo,
    orden: orden ?? this.orden,
    archivada: archivada ?? this.archivada,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      icono: data.icono.present ? data.icono.value : this.icono,
      color: data.color.present ? data.color.value : this.color,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      orden: data.orden.present ? data.orden.value : this.orden,
      archivada: data.archivada.present ? data.archivada.value : this.archivada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('tipo: $tipo, ')
          ..write('orden: $orden, ')
          ..write('archivada: $archivada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, icono, color, tipo, orden, archivada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.icono == this.icono &&
          other.color == this.color &&
          other.tipo == this.tipo &&
          other.orden == this.orden &&
          other.archivada == this.archivada);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> icono;
  final Value<int> color;
  final Value<TipoCategoria> tipo;
  final Value<int> orden;
  final Value<bool> archivada;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.icono = const Value.absent(),
    this.color = const Value.absent(),
    this.tipo = const Value.absent(),
    this.orden = const Value.absent(),
    this.archivada = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String icono,
    required int color,
    required TipoCategoria tipo,
    this.orden = const Value.absent(),
    this.archivada = const Value.absent(),
  }) : nombre = Value(nombre),
       icono = Value(icono),
       color = Value(color),
       tipo = Value(tipo);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? icono,
    Expression<int>? color,
    Expression<String>? tipo,
    Expression<int>? orden,
    Expression<bool>? archivada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (icono != null) 'icono': icono,
      if (color != null) 'color': color,
      if (tipo != null) 'tipo': tipo,
      if (orden != null) 'orden': orden,
      if (archivada != null) 'archivada': archivada,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? icono,
    Value<int>? color,
    Value<TipoCategoria>? tipo,
    Value<int>? orden,
    Value<bool>? archivada,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      icono: icono ?? this.icono,
      color: color ?? this.color,
      tipo: tipo ?? this.tipo,
      orden: orden ?? this.orden,
      archivada: archivada ?? this.archivada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (icono.present) {
      map['icono'] = Variable<String>(icono.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $CategoriasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (archivada.present) {
      map['archivada'] = Variable<bool>(archivada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('tipo: $tipo, ')
          ..write('orden: $orden, ')
          ..write('archivada: $archivada')
          ..write(')'))
        .toString();
  }
}

class $RecurrentesTable extends Recurrentes
    with TableInfo<$RecurrentesTable, Recurrente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurrentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoMovimiento, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoMovimiento>($RecurrentesTable.$convertertipo);
  static const VerificationMeta _importeMeta = const VerificationMeta(
    'importe',
  );
  @override
  late final GeneratedColumn<int> importe = GeneratedColumn<int>(
    'importe',
    aliasedName,
    false,
    check: () => ComparableExpr(importe).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<int> cuentaId = GeneratedColumn<int>(
    'cuenta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _cuentaDestinoIdMeta = const VerificationMeta(
    'cuentaDestinoId',
  );
  @override
  late final GeneratedColumn<int> cuentaDestinoId = GeneratedColumn<int>(
    'cuenta_destino_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _importeDestinoMeta = const VerificationMeta(
    'importeDestino',
  );
  @override
  late final GeneratedColumn<int> importeDestino = GeneratedColumn<int>(
    'importe_destino',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Frecuencia, String> frecuencia =
      GeneratedColumn<String>(
        'frecuencia',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Frecuencia>($RecurrentesTable.$converterfrecuencia);
  static const VerificationMeta _intervaloMeta = const VerificationMeta(
    'intervalo',
  );
  @override
  late final GeneratedColumn<int> intervalo = GeneratedColumn<int>(
    'intervalo',
    aliasedName,
    false,
    check: () => ComparableExpr(intervalo).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _fechaInicioMeta = const VerificationMeta(
    'fechaInicio',
  );
  @override
  late final GeneratedColumn<DateTime> fechaInicio = GeneratedColumn<DateTime>(
    'fecha_inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proximaFechaMeta = const VerificationMeta(
    'proximaFecha',
  );
  @override
  late final GeneratedColumn<DateTime> proximaFecha = GeneratedColumn<DateTime>(
    'proxima_fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaFinMeta = const VerificationMeta(
    'fechaFin',
  );
  @override
  late final GeneratedColumn<DateTime> fechaFin = GeneratedColumn<DateTime>(
    'fecha_fin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    importe,
    cuentaId,
    cuentaDestinoId,
    importeDestino,
    categoriaId,
    nota,
    frecuencia,
    intervalo,
    fechaInicio,
    proximaFecha,
    fechaFin,
    activo,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurrentes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recurrente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('importe')) {
      context.handle(
        _importeMeta,
        importe.isAcceptableOrUnknown(data['importe']!, _importeMeta),
      );
    } else if (isInserting) {
      context.missing(_importeMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaIdMeta);
    }
    if (data.containsKey('cuenta_destino_id')) {
      context.handle(
        _cuentaDestinoIdMeta,
        cuentaDestinoId.isAcceptableOrUnknown(
          data['cuenta_destino_id']!,
          _cuentaDestinoIdMeta,
        ),
      );
    }
    if (data.containsKey('importe_destino')) {
      context.handle(
        _importeDestinoMeta,
        importeDestino.isAcceptableOrUnknown(
          data['importe_destino']!,
          _importeDestinoMeta,
        ),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('intervalo')) {
      context.handle(
        _intervaloMeta,
        intervalo.isAcceptableOrUnknown(data['intervalo']!, _intervaloMeta),
      );
    }
    if (data.containsKey('fecha_inicio')) {
      context.handle(
        _fechaInicioMeta,
        fechaInicio.isAcceptableOrUnknown(
          data['fecha_inicio']!,
          _fechaInicioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaInicioMeta);
    }
    if (data.containsKey('proxima_fecha')) {
      context.handle(
        _proximaFechaMeta,
        proximaFecha.isAcceptableOrUnknown(
          data['proxima_fecha']!,
          _proximaFechaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proximaFechaMeta);
    }
    if (data.containsKey('fecha_fin')) {
      context.handle(
        _fechaFinMeta,
        fechaFin.isAcceptableOrUnknown(data['fecha_fin']!, _fechaFinMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recurrente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recurrente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tipo: $RecurrentesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      importe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importe'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuenta_id'],
      )!,
      cuentaDestinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuenta_destino_id'],
      ),
      importeDestino: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importe_destino'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      )!,
      frecuencia: $RecurrentesTable.$converterfrecuencia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frecuencia'],
        )!,
      ),
      intervalo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervalo'],
      )!,
      fechaInicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_inicio'],
      )!,
      proximaFecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proxima_fecha'],
      )!,
      fechaFin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_fin'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $RecurrentesTable createAlias(String alias) {
    return $RecurrentesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoMovimiento, String, String> $convertertipo =
      const EnumNameConverter<TipoMovimiento>(TipoMovimiento.values);
  static JsonTypeConverter2<Frecuencia, String, String> $converterfrecuencia =
      const EnumNameConverter<Frecuencia>(Frecuencia.values);
}

class Recurrente extends DataClass implements Insertable<Recurrente> {
  final int id;
  final TipoMovimiento tipo;
  final int importe;
  final int cuentaId;
  final int? cuentaDestinoId;
  final int? importeDestino;
  final int? categoriaId;
  final String nota;

  /// Se repite cada [intervalo] días, semanas, meses o años.
  final Frecuencia frecuencia;
  final int intervalo;

  /// Primera repetición de la serie. En los mensuales y anuales su día es
  /// el que manda: si empieza un 31, en febrero se apunta el 28 y en marzo
  /// vuelve al 31.
  final DateTime fechaInicio;

  /// Siguiente repetición que falta por apuntar.
  final DateTime proximaFecha;

  /// Si se indica, la última repetición es como muy tarde este día.
  final DateTime? fechaFin;

  /// false = pausado: no se apunta nada hasta que se reactive.
  final bool activo;
  final DateTime creadoEn;
  const Recurrente({
    required this.id,
    required this.tipo,
    required this.importe,
    required this.cuentaId,
    this.cuentaDestinoId,
    this.importeDestino,
    this.categoriaId,
    required this.nota,
    required this.frecuencia,
    required this.intervalo,
    required this.fechaInicio,
    required this.proximaFecha,
    this.fechaFin,
    required this.activo,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['tipo'] = Variable<String>(
        $RecurrentesTable.$convertertipo.toSql(tipo),
      );
    }
    map['importe'] = Variable<int>(importe);
    map['cuenta_id'] = Variable<int>(cuentaId);
    if (!nullToAbsent || cuentaDestinoId != null) {
      map['cuenta_destino_id'] = Variable<int>(cuentaDestinoId);
    }
    if (!nullToAbsent || importeDestino != null) {
      map['importe_destino'] = Variable<int>(importeDestino);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<int>(categoriaId);
    }
    map['nota'] = Variable<String>(nota);
    {
      map['frecuencia'] = Variable<String>(
        $RecurrentesTable.$converterfrecuencia.toSql(frecuencia),
      );
    }
    map['intervalo'] = Variable<int>(intervalo);
    map['fecha_inicio'] = Variable<DateTime>(fechaInicio);
    map['proxima_fecha'] = Variable<DateTime>(proximaFecha);
    if (!nullToAbsent || fechaFin != null) {
      map['fecha_fin'] = Variable<DateTime>(fechaFin);
    }
    map['activo'] = Variable<bool>(activo);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  RecurrentesCompanion toCompanion(bool nullToAbsent) {
    return RecurrentesCompanion(
      id: Value(id),
      tipo: Value(tipo),
      importe: Value(importe),
      cuentaId: Value(cuentaId),
      cuentaDestinoId: cuentaDestinoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaDestinoId),
      importeDestino: importeDestino == null && nullToAbsent
          ? const Value.absent()
          : Value(importeDestino),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      nota: Value(nota),
      frecuencia: Value(frecuencia),
      intervalo: Value(intervalo),
      fechaInicio: Value(fechaInicio),
      proximaFecha: Value(proximaFecha),
      fechaFin: fechaFin == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaFin),
      activo: Value(activo),
      creadoEn: Value(creadoEn),
    );
  }

  factory Recurrente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recurrente(
      id: serializer.fromJson<int>(json['id']),
      tipo: $RecurrentesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      importe: serializer.fromJson<int>(json['importe']),
      cuentaId: serializer.fromJson<int>(json['cuentaId']),
      cuentaDestinoId: serializer.fromJson<int?>(json['cuentaDestinoId']),
      importeDestino: serializer.fromJson<int?>(json['importeDestino']),
      categoriaId: serializer.fromJson<int?>(json['categoriaId']),
      nota: serializer.fromJson<String>(json['nota']),
      frecuencia: $RecurrentesTable.$converterfrecuencia.fromJson(
        serializer.fromJson<String>(json['frecuencia']),
      ),
      intervalo: serializer.fromJson<int>(json['intervalo']),
      fechaInicio: serializer.fromJson<DateTime>(json['fechaInicio']),
      proximaFecha: serializer.fromJson<DateTime>(json['proximaFecha']),
      fechaFin: serializer.fromJson<DateTime?>(json['fechaFin']),
      activo: serializer.fromJson<bool>(json['activo']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipo': serializer.toJson<String>(
        $RecurrentesTable.$convertertipo.toJson(tipo),
      ),
      'importe': serializer.toJson<int>(importe),
      'cuentaId': serializer.toJson<int>(cuentaId),
      'cuentaDestinoId': serializer.toJson<int?>(cuentaDestinoId),
      'importeDestino': serializer.toJson<int?>(importeDestino),
      'categoriaId': serializer.toJson<int?>(categoriaId),
      'nota': serializer.toJson<String>(nota),
      'frecuencia': serializer.toJson<String>(
        $RecurrentesTable.$converterfrecuencia.toJson(frecuencia),
      ),
      'intervalo': serializer.toJson<int>(intervalo),
      'fechaInicio': serializer.toJson<DateTime>(fechaInicio),
      'proximaFecha': serializer.toJson<DateTime>(proximaFecha),
      'fechaFin': serializer.toJson<DateTime?>(fechaFin),
      'activo': serializer.toJson<bool>(activo),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  Recurrente copyWith({
    int? id,
    TipoMovimiento? tipo,
    int? importe,
    int? cuentaId,
    Value<int?> cuentaDestinoId = const Value.absent(),
    Value<int?> importeDestino = const Value.absent(),
    Value<int?> categoriaId = const Value.absent(),
    String? nota,
    Frecuencia? frecuencia,
    int? intervalo,
    DateTime? fechaInicio,
    DateTime? proximaFecha,
    Value<DateTime?> fechaFin = const Value.absent(),
    bool? activo,
    DateTime? creadoEn,
  }) => Recurrente(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    importe: importe ?? this.importe,
    cuentaId: cuentaId ?? this.cuentaId,
    cuentaDestinoId: cuentaDestinoId.present
        ? cuentaDestinoId.value
        : this.cuentaDestinoId,
    importeDestino: importeDestino.present
        ? importeDestino.value
        : this.importeDestino,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    nota: nota ?? this.nota,
    frecuencia: frecuencia ?? this.frecuencia,
    intervalo: intervalo ?? this.intervalo,
    fechaInicio: fechaInicio ?? this.fechaInicio,
    proximaFecha: proximaFecha ?? this.proximaFecha,
    fechaFin: fechaFin.present ? fechaFin.value : this.fechaFin,
    activo: activo ?? this.activo,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Recurrente copyWithCompanion(RecurrentesCompanion data) {
    return Recurrente(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      importe: data.importe.present ? data.importe.value : this.importe,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      cuentaDestinoId: data.cuentaDestinoId.present
          ? data.cuentaDestinoId.value
          : this.cuentaDestinoId,
      importeDestino: data.importeDestino.present
          ? data.importeDestino.value
          : this.importeDestino,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      nota: data.nota.present ? data.nota.value : this.nota,
      frecuencia: data.frecuencia.present
          ? data.frecuencia.value
          : this.frecuencia,
      intervalo: data.intervalo.present ? data.intervalo.value : this.intervalo,
      fechaInicio: data.fechaInicio.present
          ? data.fechaInicio.value
          : this.fechaInicio,
      proximaFecha: data.proximaFecha.present
          ? data.proximaFecha.value
          : this.proximaFecha,
      fechaFin: data.fechaFin.present ? data.fechaFin.value : this.fechaFin,
      activo: data.activo.present ? data.activo.value : this.activo,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recurrente(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('importe: $importe, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('importeDestino: $importeDestino, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('nota: $nota, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('intervalo: $intervalo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('proximaFecha: $proximaFecha, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('activo: $activo, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    importe,
    cuentaId,
    cuentaDestinoId,
    importeDestino,
    categoriaId,
    nota,
    frecuencia,
    intervalo,
    fechaInicio,
    proximaFecha,
    fechaFin,
    activo,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recurrente &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.importe == this.importe &&
          other.cuentaId == this.cuentaId &&
          other.cuentaDestinoId == this.cuentaDestinoId &&
          other.importeDestino == this.importeDestino &&
          other.categoriaId == this.categoriaId &&
          other.nota == this.nota &&
          other.frecuencia == this.frecuencia &&
          other.intervalo == this.intervalo &&
          other.fechaInicio == this.fechaInicio &&
          other.proximaFecha == this.proximaFecha &&
          other.fechaFin == this.fechaFin &&
          other.activo == this.activo &&
          other.creadoEn == this.creadoEn);
}

class RecurrentesCompanion extends UpdateCompanion<Recurrente> {
  final Value<int> id;
  final Value<TipoMovimiento> tipo;
  final Value<int> importe;
  final Value<int> cuentaId;
  final Value<int?> cuentaDestinoId;
  final Value<int?> importeDestino;
  final Value<int?> categoriaId;
  final Value<String> nota;
  final Value<Frecuencia> frecuencia;
  final Value<int> intervalo;
  final Value<DateTime> fechaInicio;
  final Value<DateTime> proximaFecha;
  final Value<DateTime?> fechaFin;
  final Value<bool> activo;
  final Value<DateTime> creadoEn;
  const RecurrentesCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.importe = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.importeDestino = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.nota = const Value.absent(),
    this.frecuencia = const Value.absent(),
    this.intervalo = const Value.absent(),
    this.fechaInicio = const Value.absent(),
    this.proximaFecha = const Value.absent(),
    this.fechaFin = const Value.absent(),
    this.activo = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  RecurrentesCompanion.insert({
    this.id = const Value.absent(),
    required TipoMovimiento tipo,
    required int importe,
    required int cuentaId,
    this.cuentaDestinoId = const Value.absent(),
    this.importeDestino = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.nota = const Value.absent(),
    required Frecuencia frecuencia,
    this.intervalo = const Value.absent(),
    required DateTime fechaInicio,
    required DateTime proximaFecha,
    this.fechaFin = const Value.absent(),
    this.activo = const Value.absent(),
    this.creadoEn = const Value.absent(),
  }) : tipo = Value(tipo),
       importe = Value(importe),
       cuentaId = Value(cuentaId),
       frecuencia = Value(frecuencia),
       fechaInicio = Value(fechaInicio),
       proximaFecha = Value(proximaFecha);
  static Insertable<Recurrente> custom({
    Expression<int>? id,
    Expression<String>? tipo,
    Expression<int>? importe,
    Expression<int>? cuentaId,
    Expression<int>? cuentaDestinoId,
    Expression<int>? importeDestino,
    Expression<int>? categoriaId,
    Expression<String>? nota,
    Expression<String>? frecuencia,
    Expression<int>? intervalo,
    Expression<DateTime>? fechaInicio,
    Expression<DateTime>? proximaFecha,
    Expression<DateTime>? fechaFin,
    Expression<bool>? activo,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (importe != null) 'importe': importe,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (cuentaDestinoId != null) 'cuenta_destino_id': cuentaDestinoId,
      if (importeDestino != null) 'importe_destino': importeDestino,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (nota != null) 'nota': nota,
      if (frecuencia != null) 'frecuencia': frecuencia,
      if (intervalo != null) 'intervalo': intervalo,
      if (fechaInicio != null) 'fecha_inicio': fechaInicio,
      if (proximaFecha != null) 'proxima_fecha': proximaFecha,
      if (fechaFin != null) 'fecha_fin': fechaFin,
      if (activo != null) 'activo': activo,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  RecurrentesCompanion copyWith({
    Value<int>? id,
    Value<TipoMovimiento>? tipo,
    Value<int>? importe,
    Value<int>? cuentaId,
    Value<int?>? cuentaDestinoId,
    Value<int?>? importeDestino,
    Value<int?>? categoriaId,
    Value<String>? nota,
    Value<Frecuencia>? frecuencia,
    Value<int>? intervalo,
    Value<DateTime>? fechaInicio,
    Value<DateTime>? proximaFecha,
    Value<DateTime?>? fechaFin,
    Value<bool>? activo,
    Value<DateTime>? creadoEn,
  }) {
    return RecurrentesCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      importe: importe ?? this.importe,
      cuentaId: cuentaId ?? this.cuentaId,
      cuentaDestinoId: cuentaDestinoId ?? this.cuentaDestinoId,
      importeDestino: importeDestino ?? this.importeDestino,
      categoriaId: categoriaId ?? this.categoriaId,
      nota: nota ?? this.nota,
      frecuencia: frecuencia ?? this.frecuencia,
      intervalo: intervalo ?? this.intervalo,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      proximaFecha: proximaFecha ?? this.proximaFecha,
      fechaFin: fechaFin ?? this.fechaFin,
      activo: activo ?? this.activo,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $RecurrentesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (importe.present) {
      map['importe'] = Variable<int>(importe.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<int>(cuentaId.value);
    }
    if (cuentaDestinoId.present) {
      map['cuenta_destino_id'] = Variable<int>(cuentaDestinoId.value);
    }
    if (importeDestino.present) {
      map['importe_destino'] = Variable<int>(importeDestino.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (frecuencia.present) {
      map['frecuencia'] = Variable<String>(
        $RecurrentesTable.$converterfrecuencia.toSql(frecuencia.value),
      );
    }
    if (intervalo.present) {
      map['intervalo'] = Variable<int>(intervalo.value);
    }
    if (fechaInicio.present) {
      map['fecha_inicio'] = Variable<DateTime>(fechaInicio.value);
    }
    if (proximaFecha.present) {
      map['proxima_fecha'] = Variable<DateTime>(proximaFecha.value);
    }
    if (fechaFin.present) {
      map['fecha_fin'] = Variable<DateTime>(fechaFin.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurrentesCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('importe: $importe, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('importeDestino: $importeDestino, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('nota: $nota, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('intervalo: $intervalo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('proximaFecha: $proximaFecha, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('activo: $activo, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $MovimientosTable extends Movimientos
    with TableInfo<$MovimientosTable, Movimiento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimientosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoMovimiento, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoMovimiento>($MovimientosTable.$convertertipo);
  static const VerificationMeta _importeMeta = const VerificationMeta(
    'importe',
  );
  @override
  late final GeneratedColumn<int> importe = GeneratedColumn<int>(
    'importe',
    aliasedName,
    false,
    check: () => ComparableExpr(importe).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<int> cuentaId = GeneratedColumn<int>(
    'cuenta_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _cuentaDestinoIdMeta = const VerificationMeta(
    'cuentaDestinoId',
  );
  @override
  late final GeneratedColumn<int> cuentaDestinoId = GeneratedColumn<int>(
    'cuenta_destino_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _importeDestinoMeta = const VerificationMeta(
    'importeDestino',
  );
  @override
  late final GeneratedColumn<int> importeDestino = GeneratedColumn<int>(
    'importe_destino',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _recurrenteIdMeta = const VerificationMeta(
    'recurrenteId',
  );
  @override
  late final GeneratedColumn<int> recurrenteId = GeneratedColumn<int>(
    'recurrente_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurrentes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    importe,
    cuentaId,
    cuentaDestinoId,
    importeDestino,
    categoriaId,
    fecha,
    nota,
    recurrenteId,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Movimiento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('importe')) {
      context.handle(
        _importeMeta,
        importe.isAcceptableOrUnknown(data['importe']!, _importeMeta),
      );
    } else if (isInserting) {
      context.missing(_importeMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaIdMeta);
    }
    if (data.containsKey('cuenta_destino_id')) {
      context.handle(
        _cuentaDestinoIdMeta,
        cuentaDestinoId.isAcceptableOrUnknown(
          data['cuenta_destino_id']!,
          _cuentaDestinoIdMeta,
        ),
      );
    }
    if (data.containsKey('importe_destino')) {
      context.handle(
        _importeDestinoMeta,
        importeDestino.isAcceptableOrUnknown(
          data['importe_destino']!,
          _importeDestinoMeta,
        ),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('recurrente_id')) {
      context.handle(
        _recurrenteIdMeta,
        recurrenteId.isAcceptableOrUnknown(
          data['recurrente_id']!,
          _recurrenteIdMeta,
        ),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Movimiento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Movimiento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tipo: $MovimientosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      importe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importe'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuenta_id'],
      )!,
      cuentaDestinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuenta_destino_id'],
      ),
      importeDestino: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importe_destino'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      )!,
      recurrenteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrente_id'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $MovimientosTable createAlias(String alias) {
    return $MovimientosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoMovimiento, String, String> $convertertipo =
      const EnumNameConverter<TipoMovimiento>(TipoMovimiento.values);
}

class Movimiento extends DataClass implements Insertable<Movimiento> {
  final int id;
  final TipoMovimiento tipo;
  final int importe;
  final int cuentaId;

  /// Solo en transferencias: cuenta que recibe el dinero.
  final int? cuentaDestinoId;

  /// Solo en transferencias entre cuentas de distinta divisa: lo que llega
  /// a la cuenta destino, en su divisa (fase 7).
  final int? importeDestino;

  /// Nula en las transferencias, que no tienen categoría.
  final int? categoriaId;
  final DateTime fecha;
  final String nota;

  /// Si lo generó un recurrente. Si se borra el recurrente, el movimiento
  /// se queda pero pierde el enlace (SET NULL).
  final int? recurrenteId;
  final DateTime creadoEn;
  const Movimiento({
    required this.id,
    required this.tipo,
    required this.importe,
    required this.cuentaId,
    this.cuentaDestinoId,
    this.importeDestino,
    this.categoriaId,
    required this.fecha,
    required this.nota,
    this.recurrenteId,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['tipo'] = Variable<String>(
        $MovimientosTable.$convertertipo.toSql(tipo),
      );
    }
    map['importe'] = Variable<int>(importe);
    map['cuenta_id'] = Variable<int>(cuentaId);
    if (!nullToAbsent || cuentaDestinoId != null) {
      map['cuenta_destino_id'] = Variable<int>(cuentaDestinoId);
    }
    if (!nullToAbsent || importeDestino != null) {
      map['importe_destino'] = Variable<int>(importeDestino);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<int>(categoriaId);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    map['nota'] = Variable<String>(nota);
    if (!nullToAbsent || recurrenteId != null) {
      map['recurrente_id'] = Variable<int>(recurrenteId);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  MovimientosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      importe: Value(importe),
      cuentaId: Value(cuentaId),
      cuentaDestinoId: cuentaDestinoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaDestinoId),
      importeDestino: importeDestino == null && nullToAbsent
          ? const Value.absent()
          : Value(importeDestino),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      fecha: Value(fecha),
      nota: Value(nota),
      recurrenteId: recurrenteId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenteId),
      creadoEn: Value(creadoEn),
    );
  }

  factory Movimiento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Movimiento(
      id: serializer.fromJson<int>(json['id']),
      tipo: $MovimientosTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      importe: serializer.fromJson<int>(json['importe']),
      cuentaId: serializer.fromJson<int>(json['cuentaId']),
      cuentaDestinoId: serializer.fromJson<int?>(json['cuentaDestinoId']),
      importeDestino: serializer.fromJson<int?>(json['importeDestino']),
      categoriaId: serializer.fromJson<int?>(json['categoriaId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      nota: serializer.fromJson<String>(json['nota']),
      recurrenteId: serializer.fromJson<int?>(json['recurrenteId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipo': serializer.toJson<String>(
        $MovimientosTable.$convertertipo.toJson(tipo),
      ),
      'importe': serializer.toJson<int>(importe),
      'cuentaId': serializer.toJson<int>(cuentaId),
      'cuentaDestinoId': serializer.toJson<int?>(cuentaDestinoId),
      'importeDestino': serializer.toJson<int?>(importeDestino),
      'categoriaId': serializer.toJson<int?>(categoriaId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'nota': serializer.toJson<String>(nota),
      'recurrenteId': serializer.toJson<int?>(recurrenteId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  Movimiento copyWith({
    int? id,
    TipoMovimiento? tipo,
    int? importe,
    int? cuentaId,
    Value<int?> cuentaDestinoId = const Value.absent(),
    Value<int?> importeDestino = const Value.absent(),
    Value<int?> categoriaId = const Value.absent(),
    DateTime? fecha,
    String? nota,
    Value<int?> recurrenteId = const Value.absent(),
    DateTime? creadoEn,
  }) => Movimiento(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    importe: importe ?? this.importe,
    cuentaId: cuentaId ?? this.cuentaId,
    cuentaDestinoId: cuentaDestinoId.present
        ? cuentaDestinoId.value
        : this.cuentaDestinoId,
    importeDestino: importeDestino.present
        ? importeDestino.value
        : this.importeDestino,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    fecha: fecha ?? this.fecha,
    nota: nota ?? this.nota,
    recurrenteId: recurrenteId.present ? recurrenteId.value : this.recurrenteId,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Movimiento copyWithCompanion(MovimientosCompanion data) {
    return Movimiento(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      importe: data.importe.present ? data.importe.value : this.importe,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      cuentaDestinoId: data.cuentaDestinoId.present
          ? data.cuentaDestinoId.value
          : this.cuentaDestinoId,
      importeDestino: data.importeDestino.present
          ? data.importeDestino.value
          : this.importeDestino,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      nota: data.nota.present ? data.nota.value : this.nota,
      recurrenteId: data.recurrenteId.present
          ? data.recurrenteId.value
          : this.recurrenteId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Movimiento(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('importe: $importe, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('importeDestino: $importeDestino, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('recurrenteId: $recurrenteId, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    importe,
    cuentaId,
    cuentaDestinoId,
    importeDestino,
    categoriaId,
    fecha,
    nota,
    recurrenteId,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Movimiento &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.importe == this.importe &&
          other.cuentaId == this.cuentaId &&
          other.cuentaDestinoId == this.cuentaDestinoId &&
          other.importeDestino == this.importeDestino &&
          other.categoriaId == this.categoriaId &&
          other.fecha == this.fecha &&
          other.nota == this.nota &&
          other.recurrenteId == this.recurrenteId &&
          other.creadoEn == this.creadoEn);
}

class MovimientosCompanion extends UpdateCompanion<Movimiento> {
  final Value<int> id;
  final Value<TipoMovimiento> tipo;
  final Value<int> importe;
  final Value<int> cuentaId;
  final Value<int?> cuentaDestinoId;
  final Value<int?> importeDestino;
  final Value<int?> categoriaId;
  final Value<DateTime> fecha;
  final Value<String> nota;
  final Value<int?> recurrenteId;
  final Value<DateTime> creadoEn;
  const MovimientosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.importe = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.importeDestino = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.nota = const Value.absent(),
    this.recurrenteId = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  MovimientosCompanion.insert({
    this.id = const Value.absent(),
    required TipoMovimiento tipo,
    required int importe,
    required int cuentaId,
    this.cuentaDestinoId = const Value.absent(),
    this.importeDestino = const Value.absent(),
    this.categoriaId = const Value.absent(),
    required DateTime fecha,
    this.nota = const Value.absent(),
    this.recurrenteId = const Value.absent(),
    this.creadoEn = const Value.absent(),
  }) : tipo = Value(tipo),
       importe = Value(importe),
       cuentaId = Value(cuentaId),
       fecha = Value(fecha);
  static Insertable<Movimiento> custom({
    Expression<int>? id,
    Expression<String>? tipo,
    Expression<int>? importe,
    Expression<int>? cuentaId,
    Expression<int>? cuentaDestinoId,
    Expression<int>? importeDestino,
    Expression<int>? categoriaId,
    Expression<DateTime>? fecha,
    Expression<String>? nota,
    Expression<int>? recurrenteId,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (importe != null) 'importe': importe,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (cuentaDestinoId != null) 'cuenta_destino_id': cuentaDestinoId,
      if (importeDestino != null) 'importe_destino': importeDestino,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (fecha != null) 'fecha': fecha,
      if (nota != null) 'nota': nota,
      if (recurrenteId != null) 'recurrente_id': recurrenteId,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  MovimientosCompanion copyWith({
    Value<int>? id,
    Value<TipoMovimiento>? tipo,
    Value<int>? importe,
    Value<int>? cuentaId,
    Value<int?>? cuentaDestinoId,
    Value<int?>? importeDestino,
    Value<int?>? categoriaId,
    Value<DateTime>? fecha,
    Value<String>? nota,
    Value<int?>? recurrenteId,
    Value<DateTime>? creadoEn,
  }) {
    return MovimientosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      importe: importe ?? this.importe,
      cuentaId: cuentaId ?? this.cuentaId,
      cuentaDestinoId: cuentaDestinoId ?? this.cuentaDestinoId,
      importeDestino: importeDestino ?? this.importeDestino,
      categoriaId: categoriaId ?? this.categoriaId,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
      recurrenteId: recurrenteId ?? this.recurrenteId,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $MovimientosTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (importe.present) {
      map['importe'] = Variable<int>(importe.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<int>(cuentaId.value);
    }
    if (cuentaDestinoId.present) {
      map['cuenta_destino_id'] = Variable<int>(cuentaDestinoId.value);
    }
    if (importeDestino.present) {
      map['importe_destino'] = Variable<int>(importeDestino.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (recurrenteId.present) {
      map['recurrente_id'] = Variable<int>(recurrenteId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('importe: $importe, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('importeDestino: $importeDestino, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('recurrenteId: $recurrenteId, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $PresupuestosTable extends Presupuestos
    with TableInfo<$PresupuestosTable, Presupuesto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresupuestosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _importeMeta = const VerificationMeta(
    'importe',
  );
  @override
  late final GeneratedColumn<int> importe = GeneratedColumn<int>(
    'importe',
    aliasedName,
    false,
    check: () => ComparableExpr(importe).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, importe, orden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presupuestos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Presupuesto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('importe')) {
      context.handle(
        _importeMeta,
        importe.isAcceptableOrUnknown(data['importe']!, _importeMeta),
      );
    } else if (isInserting) {
      context.missing(_importeMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Presupuesto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Presupuesto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      importe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importe'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $PresupuestosTable createAlias(String alias) {
    return $PresupuestosTable(attachedDatabase, alias);
  }
}

class Presupuesto extends DataClass implements Insertable<Presupuesto> {
  final int id;

  /// Límite de cada mes (céntimos). Lo que sobra no pasa al siguiente.
  final int importe;
  final int orden;
  const Presupuesto({
    required this.id,
    required this.importe,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['importe'] = Variable<int>(importe);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  PresupuestosCompanion toCompanion(bool nullToAbsent) {
    return PresupuestosCompanion(
      id: Value(id),
      importe: Value(importe),
      orden: Value(orden),
    );
  }

  factory Presupuesto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Presupuesto(
      id: serializer.fromJson<int>(json['id']),
      importe: serializer.fromJson<int>(json['importe']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'importe': serializer.toJson<int>(importe),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Presupuesto copyWith({int? id, int? importe, int? orden}) => Presupuesto(
    id: id ?? this.id,
    importe: importe ?? this.importe,
    orden: orden ?? this.orden,
  );
  Presupuesto copyWithCompanion(PresupuestosCompanion data) {
    return Presupuesto(
      id: data.id.present ? data.id.value : this.id,
      importe: data.importe.present ? data.importe.value : this.importe,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Presupuesto(')
          ..write('id: $id, ')
          ..write('importe: $importe, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, importe, orden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Presupuesto &&
          other.id == this.id &&
          other.importe == this.importe &&
          other.orden == this.orden);
}

class PresupuestosCompanion extends UpdateCompanion<Presupuesto> {
  final Value<int> id;
  final Value<int> importe;
  final Value<int> orden;
  const PresupuestosCompanion({
    this.id = const Value.absent(),
    this.importe = const Value.absent(),
    this.orden = const Value.absent(),
  });
  PresupuestosCompanion.insert({
    this.id = const Value.absent(),
    required int importe,
    this.orden = const Value.absent(),
  }) : importe = Value(importe);
  static Insertable<Presupuesto> custom({
    Expression<int>? id,
    Expression<int>? importe,
    Expression<int>? orden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (importe != null) 'importe': importe,
      if (orden != null) 'orden': orden,
    });
  }

  PresupuestosCompanion copyWith({
    Value<int>? id,
    Value<int>? importe,
    Value<int>? orden,
  }) {
    return PresupuestosCompanion(
      id: id ?? this.id,
      importe: importe ?? this.importe,
      orden: orden ?? this.orden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (importe.present) {
      map['importe'] = Variable<int>(importe.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresupuestosCompanion(')
          ..write('id: $id, ')
          ..write('importe: $importe, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }
}

class $PresupuestoCategoriasTable extends PresupuestoCategorias
    with TableInfo<$PresupuestoCategoriasTable, PresupuestoCategoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresupuestoCategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _presupuestoIdMeta = const VerificationMeta(
    'presupuestoId',
  );
  @override
  late final GeneratedColumn<int> presupuestoId = GeneratedColumn<int>(
    'presupuesto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES presupuestos (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [categoriaId, presupuestoId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presupuesto_categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresupuestoCategoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('presupuesto_id')) {
      context.handle(
        _presupuestoIdMeta,
        presupuestoId.isAcceptableOrUnknown(
          data['presupuesto_id']!,
          _presupuestoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presupuestoIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoriaId};
  @override
  PresupuestoCategoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresupuestoCategoria(
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      )!,
      presupuestoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}presupuesto_id'],
      )!,
    );
  }

  @override
  $PresupuestoCategoriasTable createAlias(String alias) {
    return $PresupuestoCategoriasTable(attachedDatabase, alias);
  }
}

class PresupuestoCategoria extends DataClass
    implements Insertable<PresupuestoCategoria> {
  final int categoriaId;
  final int presupuestoId;
  const PresupuestoCategoria({
    required this.categoriaId,
    required this.presupuestoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['categoria_id'] = Variable<int>(categoriaId);
    map['presupuesto_id'] = Variable<int>(presupuestoId);
    return map;
  }

  PresupuestoCategoriasCompanion toCompanion(bool nullToAbsent) {
    return PresupuestoCategoriasCompanion(
      categoriaId: Value(categoriaId),
      presupuestoId: Value(presupuestoId),
    );
  }

  factory PresupuestoCategoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresupuestoCategoria(
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      presupuestoId: serializer.fromJson<int>(json['presupuestoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoriaId': serializer.toJson<int>(categoriaId),
      'presupuestoId': serializer.toJson<int>(presupuestoId),
    };
  }

  PresupuestoCategoria copyWith({int? categoriaId, int? presupuestoId}) =>
      PresupuestoCategoria(
        categoriaId: categoriaId ?? this.categoriaId,
        presupuestoId: presupuestoId ?? this.presupuestoId,
      );
  PresupuestoCategoria copyWithCompanion(PresupuestoCategoriasCompanion data) {
    return PresupuestoCategoria(
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      presupuestoId: data.presupuestoId.present
          ? data.presupuestoId.value
          : this.presupuestoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresupuestoCategoria(')
          ..write('categoriaId: $categoriaId, ')
          ..write('presupuestoId: $presupuestoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoriaId, presupuestoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresupuestoCategoria &&
          other.categoriaId == this.categoriaId &&
          other.presupuestoId == this.presupuestoId);
}

class PresupuestoCategoriasCompanion
    extends UpdateCompanion<PresupuestoCategoria> {
  final Value<int> categoriaId;
  final Value<int> presupuestoId;
  const PresupuestoCategoriasCompanion({
    this.categoriaId = const Value.absent(),
    this.presupuestoId = const Value.absent(),
  });
  PresupuestoCategoriasCompanion.insert({
    this.categoriaId = const Value.absent(),
    required int presupuestoId,
  }) : presupuestoId = Value(presupuestoId);
  static Insertable<PresupuestoCategoria> custom({
    Expression<int>? categoriaId,
    Expression<int>? presupuestoId,
  }) {
    return RawValuesInsertable({
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (presupuestoId != null) 'presupuesto_id': presupuestoId,
    });
  }

  PresupuestoCategoriasCompanion copyWith({
    Value<int>? categoriaId,
    Value<int>? presupuestoId,
  }) {
    return PresupuestoCategoriasCompanion(
      categoriaId: categoriaId ?? this.categoriaId,
      presupuestoId: presupuestoId ?? this.presupuestoId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (presupuestoId.present) {
      map['presupuesto_id'] = Variable<int>(presupuestoId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresupuestoCategoriasCompanion(')
          ..write('categoriaId: $categoriaId, ')
          ..write('presupuestoId: $presupuestoId')
          ..write(')'))
        .toString();
  }
}

class $TiposCambioTable extends TiposCambio
    with TableInfo<$TiposCambioTable, TipoCambio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TiposCambioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _divisaMeta = const VerificationMeta('divisa');
  @override
  late final GeneratedColumn<String> divisa = GeneratedColumn<String>(
    'divisa',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eurosPorUnidadMeta = const VerificationMeta(
    'eurosPorUnidad',
  );
  @override
  late final GeneratedColumn<double> eurosPorUnidad = GeneratedColumn<double>(
    'euros_por_unidad',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [divisa, eurosPorUnidad, actualizadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tipos_cambio';
  @override
  VerificationContext validateIntegrity(
    Insertable<TipoCambio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('divisa')) {
      context.handle(
        _divisaMeta,
        divisa.isAcceptableOrUnknown(data['divisa']!, _divisaMeta),
      );
    } else if (isInserting) {
      context.missing(_divisaMeta);
    }
    if (data.containsKey('euros_por_unidad')) {
      context.handle(
        _eurosPorUnidadMeta,
        eurosPorUnidad.isAcceptableOrUnknown(
          data['euros_por_unidad']!,
          _eurosPorUnidadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eurosPorUnidadMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {divisa};
  @override
  TipoCambio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TipoCambio(
      divisa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}divisa'],
      )!,
      eurosPorUnidad: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}euros_por_unidad'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $TiposCambioTable createAlias(String alias) {
    return $TiposCambioTable(attachedDatabase, alias);
  }
}

class TipoCambio extends DataClass implements Insertable<TipoCambio> {
  final String divisa;

  /// Cuántos euros vale 1 unidad de [divisa] (1 USD → 0,92).
  final double eurosPorUnidad;
  final DateTime actualizadoEn;
  const TipoCambio({
    required this.divisa,
    required this.eurosPorUnidad,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['divisa'] = Variable<String>(divisa);
    map['euros_por_unidad'] = Variable<double>(eurosPorUnidad);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  TiposCambioCompanion toCompanion(bool nullToAbsent) {
    return TiposCambioCompanion(
      divisa: Value(divisa),
      eurosPorUnidad: Value(eurosPorUnidad),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory TipoCambio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TipoCambio(
      divisa: serializer.fromJson<String>(json['divisa']),
      eurosPorUnidad: serializer.fromJson<double>(json['eurosPorUnidad']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'divisa': serializer.toJson<String>(divisa),
      'eurosPorUnidad': serializer.toJson<double>(eurosPorUnidad),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  TipoCambio copyWith({
    String? divisa,
    double? eurosPorUnidad,
    DateTime? actualizadoEn,
  }) => TipoCambio(
    divisa: divisa ?? this.divisa,
    eurosPorUnidad: eurosPorUnidad ?? this.eurosPorUnidad,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  TipoCambio copyWithCompanion(TiposCambioCompanion data) {
    return TipoCambio(
      divisa: data.divisa.present ? data.divisa.value : this.divisa,
      eurosPorUnidad: data.eurosPorUnidad.present
          ? data.eurosPorUnidad.value
          : this.eurosPorUnidad,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TipoCambio(')
          ..write('divisa: $divisa, ')
          ..write('eurosPorUnidad: $eurosPorUnidad, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(divisa, eurosPorUnidad, actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TipoCambio &&
          other.divisa == this.divisa &&
          other.eurosPorUnidad == this.eurosPorUnidad &&
          other.actualizadoEn == this.actualizadoEn);
}

class TiposCambioCompanion extends UpdateCompanion<TipoCambio> {
  final Value<String> divisa;
  final Value<double> eurosPorUnidad;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const TiposCambioCompanion({
    this.divisa = const Value.absent(),
    this.eurosPorUnidad = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TiposCambioCompanion.insert({
    required String divisa,
    required double eurosPorUnidad,
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : divisa = Value(divisa),
       eurosPorUnidad = Value(eurosPorUnidad);
  static Insertable<TipoCambio> custom({
    Expression<String>? divisa,
    Expression<double>? eurosPorUnidad,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (divisa != null) 'divisa': divisa,
      if (eurosPorUnidad != null) 'euros_por_unidad': eurosPorUnidad,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TiposCambioCompanion copyWith({
    Value<String>? divisa,
    Value<double>? eurosPorUnidad,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return TiposCambioCompanion(
      divisa: divisa ?? this.divisa,
      eurosPorUnidad: eurosPorUnidad ?? this.eurosPorUnidad,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (divisa.present) {
      map['divisa'] = Variable<String>(divisa.value);
    }
    if (eurosPorUnidad.present) {
      map['euros_por_unidad'] = Variable<double>(eurosPorUnidad.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TiposCambioCompanion(')
          ..write('divisa: $divisa, ')
          ..write('eurosPorUnidad: $eurosPorUnidad, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final String valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? clave, String? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CuentasTable cuentas = $CuentasTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $RecurrentesTable recurrentes = $RecurrentesTable(this);
  late final $MovimientosTable movimientos = $MovimientosTable(this);
  late final $PresupuestosTable presupuestos = $PresupuestosTable(this);
  late final $PresupuestoCategoriasTable presupuestoCategorias =
      $PresupuestoCategoriasTable(this);
  late final $TiposCambioTable tiposCambio = $TiposCambioTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final Index idxMovimientosFecha = Index(
    'idx_movimientos_fecha',
    'CREATE INDEX idx_movimientos_fecha ON movimientos (fecha)',
  );
  late final Index idxMovimientosCuenta = Index(
    'idx_movimientos_cuenta',
    'CREATE INDEX idx_movimientos_cuenta ON movimientos (cuenta_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cuentas,
    categorias,
    recurrentes,
    movimientos,
    presupuestos,
    presupuestoCategorias,
    tiposCambio,
    ajustes,
    idxMovimientosFecha,
    idxMovimientosCuenta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recurrentes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movimientos', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categorias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('presupuesto_categorias', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'presupuestos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('presupuesto_categorias', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CuentasTableCreateCompanionBuilder = CuentasCompanion Function({
  Value<int> id,
  required String nombre,
  required String icono,
  required int color,
  Value<int> saldoInicial,
  Value<String> divisa,
  Value<bool> incluidaEnTotal,
  Value<bool> archivada,
  Value<int> orden,
});
typedef $$CuentasTableUpdateCompanionBuilder = CuentasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> icono,
  Value<int> color,
  Value<int> saldoInicial,
  Value<String> divisa,
  Value<bool> incluidaEnTotal,
  Value<bool> archivada,
  Value<int> orden,
});

final class $$CuentasTableReferences
    extends BaseReferences<_$AppDatabase, $CuentasTable, Cuenta> {
  $$CuentasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurrentesTable, List<Recurrente>>
  _recurrentesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrentes,
    aliasName: 'cuentas__id__recurrentes__cuenta_id',
  );

  $$RecurrentesTableProcessedTableManager get recurrentesRefs {
    final manager = $$RecurrentesTableTableManager(
      $_db,
      $_db.recurrentes,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurrentesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecurrentesTable, List<Recurrente>>
  _recurrentesDestinoTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrentes,
    aliasName: 'cuentas__id__recurrentes__cuenta_destino_id',
  );

  $$RecurrentesTableProcessedTableManager get recurrentesDestino {
    final manager = $$RecurrentesTableTableManager(
      $_db,
      $_db.recurrentes,
    ).filter((f) => f.cuentaDestinoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurrentesDestinoTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>>
  _movimientosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'cuentas__id__movimientos__cuenta_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>>
  _movimientosDestinoTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'cuentas__id__movimientos__cuenta_destino_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosDestino {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.cuentaDestinoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosDestinoTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CuentasTableFilterComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icono => $composableBuilder(
    column: $table.icono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get divisa => $composableBuilder(
    column: $table.divisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get incluidaEnTotal => $composableBuilder(
    column: $table.incluidaEnTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurrentesRefs(
    Expression<bool> Function($$RecurrentesTableFilterComposer f) f,
  ) {
    final $$RecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurrentesDestino(
    Expression<bool> Function($$RecurrentesTableFilterComposer f) f,
  ) {
    final $$RecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.cuentaDestinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosDestino(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaDestinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableOrderingComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icono => $composableBuilder(
    column: $table.icono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get divisa => $composableBuilder(
    column: $table.divisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get incluidaEnTotal => $composableBuilder(
    column: $table.incluidaEnTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CuentasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get divisa =>
      $composableBuilder(column: $table.divisa, builder: (column) => column);

  GeneratedColumn<bool> get incluidaEnTotal => $composableBuilder(
    column: $table.incluidaEnTotal,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archivada =>
      $composableBuilder(column: $table.archivada, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  Expression<T> recurrentesRefs<T extends Object>(
    Expression<T> Function($$RecurrentesTableAnnotationComposer a) f,
  ) {
    final $$RecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurrentesDestino<T extends Object>(
    Expression<T> Function($$RecurrentesTableAnnotationComposer a) f,
  ) {
    final $$RecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.cuentaDestinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosDestino<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaDestinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuentasTable,
          Cuenta,
          $$CuentasTableFilterComposer,
          $$CuentasTableOrderingComposer,
          $$CuentasTableAnnotationComposer,
          $$CuentasTableCreateCompanionBuilder,
          $$CuentasTableUpdateCompanionBuilder,
          (Cuenta, $$CuentasTableReferences),
          Cuenta,
          PrefetchHooks Function({
            bool recurrentesRefs,
            bool recurrentesDestino,
            bool movimientosRefs,
            bool movimientosDestino,
          })
        > {
  $$CuentasTableTableManager(_$AppDatabase db, $CuentasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuentasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuentasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuentasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> icono = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> saldoInicial = const Value.absent(),
                Value<String> divisa = const Value.absent(),
                Value<bool> incluidaEnTotal = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                Value<int> orden = const Value.absent(),
              }) => CuentasCompanion(
                id: id,
                nombre: nombre,
                icono: icono,
                color: color,
                saldoInicial: saldoInicial,
                divisa: divisa,
                incluidaEnTotal: incluidaEnTotal,
                archivada: archivada,
                orden: orden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String icono,
                required int color,
                Value<int> saldoInicial = const Value.absent(),
                Value<String> divisa = const Value.absent(),
                Value<bool> incluidaEnTotal = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                Value<int> orden = const Value.absent(),
              }) => CuentasCompanion.insert(
                id: id,
                nombre: nombre,
                icono: icono,
                color: color,
                saldoInicial: saldoInicial,
                divisa: divisa,
                incluidaEnTotal: incluidaEnTotal,
                archivada: archivada,
                orden: orden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuentasTable, Cuenta>(table),
                  $$CuentasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recurrentesRefs = false,
                recurrentesDestino = false,
                movimientosRefs = false,
                movimientosDestino = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurrentesRefs) db.recurrentes,
                    if (recurrentesDestino) db.recurrentes,
                    if (movimientosRefs) db.movimientos,
                    if (movimientosDestino) db.movimientos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurrentesRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Recurrente,
                          $RecurrentesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._recurrentesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).recurrentesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (recurrentesDestino)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Recurrente,
                          $RecurrentesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._recurrentesDestinoTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).recurrentesDestino,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_destino_id',
                          typedResults: items,
                        ),
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Movimiento,
                          $MovimientosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (movimientosDestino)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Movimiento,
                          $MovimientosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._movimientosDestinoTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosDestino,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_destino_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CuentasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuentasTable,
      Cuenta,
      $$CuentasTableFilterComposer,
      $$CuentasTableOrderingComposer,
      $$CuentasTableAnnotationComposer,
      $$CuentasTableCreateCompanionBuilder,
      $$CuentasTableUpdateCompanionBuilder,
      (Cuenta, $$CuentasTableReferences),
      Cuenta,
      PrefetchHooks Function({
        bool recurrentesRefs,
        bool recurrentesDestino,
        bool movimientosRefs,
        bool movimientosDestino,
      })
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  required String nombre,
  required String icono,
  required int color,
  required TipoCategoria tipo,
  Value<int> orden,
  Value<bool> archivada,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> icono,
  Value<int> color,
  Value<TipoCategoria> tipo,
  Value<int> orden,
  Value<bool> archivada,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurrentesTable, List<Recurrente>>
  _recurrentesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrentes,
    aliasName: 'categorias__id__recurrentes__categoria_id',
  );

  $$RecurrentesTableProcessedTableManager get recurrentesRefs {
    final manager = $$RecurrentesTableTableManager(
      $_db,
      $_db.recurrentes,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurrentesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>>
  _movimientosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'categorias__id__movimientos__categoria_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PresupuestoCategoriasTable,
    List<PresupuestoCategoria>
  >
  _presupuestoCategoriasRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.presupuestoCategorias,
        aliasName: 'categorias__id__presupuesto_categorias__categoria_id',
      );

  $$PresupuestoCategoriasTableProcessedTableManager
  get presupuestoCategoriasRefs {
    final manager = $$PresupuestoCategoriasTableTableManager(
      $_db,
      $_db.presupuestoCategorias,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _presupuestoCategoriasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icono => $composableBuilder(
    column: $table.icono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoCategoria, TipoCategoria, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurrentesRefs(
    Expression<bool> Function($$RecurrentesTableFilterComposer f) f,
  ) {
    final $$RecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> presupuestoCategoriasRefs(
    Expression<bool> Function($$PresupuestoCategoriasTableFilterComposer f) f,
  ) {
    final $$PresupuestoCategoriasTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.presupuestoCategorias,
          getReferencedColumn: (t) => t.categoriaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PresupuestoCategoriasTableFilterComposer(
                $db: $db,
                $table: $db.presupuestoCategorias,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icono => $composableBuilder(
    column: $table.icono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoCategoria, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<bool> get archivada =>
      $composableBuilder(column: $table.archivada, builder: (column) => column);

  Expression<T> recurrentesRefs<T extends Object>(
    Expression<T> Function($$RecurrentesTableAnnotationComposer a) f,
  ) {
    final $$RecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> presupuestoCategoriasRefs<T extends Object>(
    Expression<T> Function($$PresupuestoCategoriasTableAnnotationComposer a) f,
  ) {
    final $$PresupuestoCategoriasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.presupuestoCategorias,
          getReferencedColumn: (t) => t.categoriaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PresupuestoCategoriasTableAnnotationComposer(
                $db: $db,
                $table: $db.presupuestoCategorias,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({
            bool recurrentesRefs,
            bool movimientosRefs,
            bool presupuestoCategoriasRefs,
          })
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> icono = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<TipoCategoria> tipo = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nombre: nombre,
                icono: icono,
                color: color,
                tipo: tipo,
                orden: orden,
                archivada: archivada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String icono,
                required int color,
                required TipoCategoria tipo,
                Value<int> orden = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nombre: nombre,
                icono: icono,
                color: color,
                tipo: tipo,
                orden: orden,
                archivada: archivada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recurrentesRefs = false,
                movimientosRefs = false,
                presupuestoCategoriasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurrentesRefs) db.recurrentes,
                    if (movimientosRefs) db.movimientos,
                    if (presupuestoCategoriasRefs) db.presupuestoCategorias,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurrentesRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          Recurrente,
                          $RecurrentesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._recurrentesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).recurrentesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          Movimiento,
                          $MovimientosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                      if (presupuestoCategoriasRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          PresupuestoCategoria,
                          $PresupuestoCategoriasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._presupuestoCategoriasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).presupuestoCategoriasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({
        bool recurrentesRefs,
        bool movimientosRefs,
        bool presupuestoCategoriasRefs,
      })
    >;
typedef $$RecurrentesTableCreateCompanionBuilder =
    RecurrentesCompanion Function({
      Value<int> id,
      required TipoMovimiento tipo,
      required int importe,
      required int cuentaId,
      Value<int?> cuentaDestinoId,
      Value<int?> importeDestino,
      Value<int?> categoriaId,
      Value<String> nota,
      required Frecuencia frecuencia,
      Value<int> intervalo,
      required DateTime fechaInicio,
      required DateTime proximaFecha,
      Value<DateTime?> fechaFin,
      Value<bool> activo,
      Value<DateTime> creadoEn,
    });
typedef $$RecurrentesTableUpdateCompanionBuilder =
    RecurrentesCompanion Function({
      Value<int> id,
      Value<TipoMovimiento> tipo,
      Value<int> importe,
      Value<int> cuentaId,
      Value<int?> cuentaDestinoId,
      Value<int?> importeDestino,
      Value<int?> categoriaId,
      Value<String> nota,
      Value<Frecuencia> frecuencia,
      Value<int> intervalo,
      Value<DateTime> fechaInicio,
      Value<DateTime> proximaFecha,
      Value<DateTime?> fechaFin,
      Value<bool> activo,
      Value<DateTime> creadoEn,
    });

final class $$RecurrentesTableReferences
    extends BaseReferences<_$AppDatabase, $RecurrentesTable, Recurrente> {
  $$RecurrentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('recurrentes__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaId {
    final $_column = $_itemColumn<int>('cuenta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CuentasTable _cuentaDestinoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('recurrentes__cuenta_destino_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaDestinoId {
    final $_column = $_itemColumn<int>('cuenta_destino_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaDestinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('recurrentes__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>>
  _movimientosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'recurrentes__id__movimientos__recurrente_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.recurrenteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurrentesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurrentesTable> {
  $$RecurrentesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoMovimiento, TipoMovimiento, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Frecuencia, Frecuencia, String>
  get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get intervalo => $composableBuilder(
    column: $table.intervalo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaDestinoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.recurrenteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurrentesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurrentesTable> {
  $$RecurrentesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalo => $composableBuilder(
    column: $table.intervalo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaDestinoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurrentesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurrentesTable> {
  $$RecurrentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoMovimiento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get importe =>
      $composableBuilder(column: $table.importe, builder: (column) => column);

  GeneratedColumn<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Frecuencia, String> get frecuencia =>
      $composableBuilder(
        column: $table.frecuencia,
        builder: (column) => column,
      );

  GeneratedColumn<int> get intervalo =>
      $composableBuilder(column: $table.intervalo, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaFin =>
      $composableBuilder(column: $table.fechaFin, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaDestinoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.recurrenteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurrentesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurrentesTable,
          Recurrente,
          $$RecurrentesTableFilterComposer,
          $$RecurrentesTableOrderingComposer,
          $$RecurrentesTableAnnotationComposer,
          $$RecurrentesTableCreateCompanionBuilder,
          $$RecurrentesTableUpdateCompanionBuilder,
          (Recurrente, $$RecurrentesTableReferences),
          Recurrente,
          PrefetchHooks Function({
            bool cuentaId,
            bool cuentaDestinoId,
            bool categoriaId,
            bool movimientosRefs,
          })
        > {
  $$RecurrentesTableTableManager(_$AppDatabase db, $RecurrentesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurrentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurrentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurrentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TipoMovimiento> tipo = const Value.absent(),
                Value<int> importe = const Value.absent(),
                Value<int> cuentaId = const Value.absent(),
                Value<int?> cuentaDestinoId = const Value.absent(),
                Value<int?> importeDestino = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<String> nota = const Value.absent(),
                Value<Frecuencia> frecuencia = const Value.absent(),
                Value<int> intervalo = const Value.absent(),
                Value<DateTime> fechaInicio = const Value.absent(),
                Value<DateTime> proximaFecha = const Value.absent(),
                Value<DateTime?> fechaFin = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => RecurrentesCompanion(
                id: id,
                tipo: tipo,
                importe: importe,
                cuentaId: cuentaId,
                cuentaDestinoId: cuentaDestinoId,
                importeDestino: importeDestino,
                categoriaId: categoriaId,
                nota: nota,
                frecuencia: frecuencia,
                intervalo: intervalo,
                fechaInicio: fechaInicio,
                proximaFecha: proximaFecha,
                fechaFin: fechaFin,
                activo: activo,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TipoMovimiento tipo,
                required int importe,
                required int cuentaId,
                Value<int?> cuentaDestinoId = const Value.absent(),
                Value<int?> importeDestino = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<String> nota = const Value.absent(),
                required Frecuencia frecuencia,
                Value<int> intervalo = const Value.absent(),
                required DateTime fechaInicio,
                required DateTime proximaFecha,
                Value<DateTime?> fechaFin = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => RecurrentesCompanion.insert(
                id: id,
                tipo: tipo,
                importe: importe,
                cuentaId: cuentaId,
                cuentaDestinoId: cuentaDestinoId,
                importeDestino: importeDestino,
                categoriaId: categoriaId,
                nota: nota,
                frecuencia: frecuencia,
                intervalo: intervalo,
                fechaInicio: fechaInicio,
                proximaFecha: proximaFecha,
                fechaFin: fechaFin,
                activo: activo,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurrentesTable, Recurrente>(table),
                  $$RecurrentesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentaId = false,
                cuentaDestinoId = false,
                categoriaId = false,
                movimientosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movimientosRefs) db.movimientos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$RecurrentesTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$RecurrentesTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaDestinoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaDestinoId,
                            referencedTable: $$RecurrentesTableReferences
                                ._cuentaDestinoIdTable(db),
                            referencedColumn: $$RecurrentesTableReferences
                                ._cuentaDestinoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$RecurrentesTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$RecurrentesTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Recurrente,
                          $RecurrentesTable,
                          Movimiento,
                          $MovimientosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurrentesTableReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurrentesTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recurrente_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecurrentesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurrentesTable,
      Recurrente,
      $$RecurrentesTableFilterComposer,
      $$RecurrentesTableOrderingComposer,
      $$RecurrentesTableAnnotationComposer,
      $$RecurrentesTableCreateCompanionBuilder,
      $$RecurrentesTableUpdateCompanionBuilder,
      (Recurrente, $$RecurrentesTableReferences),
      Recurrente,
      PrefetchHooks Function({
        bool cuentaId,
        bool cuentaDestinoId,
        bool categoriaId,
        bool movimientosRefs,
      })
    >;
typedef $$MovimientosTableCreateCompanionBuilder =
    MovimientosCompanion Function({
      Value<int> id,
      required TipoMovimiento tipo,
      required int importe,
      required int cuentaId,
      Value<int?> cuentaDestinoId,
      Value<int?> importeDestino,
      Value<int?> categoriaId,
      required DateTime fecha,
      Value<String> nota,
      Value<int?> recurrenteId,
      Value<DateTime> creadoEn,
    });
typedef $$MovimientosTableUpdateCompanionBuilder =
    MovimientosCompanion Function({
      Value<int> id,
      Value<TipoMovimiento> tipo,
      Value<int> importe,
      Value<int> cuentaId,
      Value<int?> cuentaDestinoId,
      Value<int?> importeDestino,
      Value<int?> categoriaId,
      Value<DateTime> fecha,
      Value<String> nota,
      Value<int?> recurrenteId,
      Value<DateTime> creadoEn,
    });

final class $$MovimientosTableReferences
    extends BaseReferences<_$AppDatabase, $MovimientosTable, Movimiento> {
  $$MovimientosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('movimientos__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaId {
    final $_column = $_itemColumn<int>('cuenta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CuentasTable _cuentaDestinoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('movimientos__cuenta_destino_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaDestinoId {
    final $_column = $_itemColumn<int>('cuenta_destino_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaDestinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('movimientos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecurrentesTable _recurrenteIdTable(_$AppDatabase db) =>
      db.recurrentes.createAlias('movimientos__recurrente_id__recurrentes__id');

  $$RecurrentesTableProcessedTableManager? get recurrenteId {
    final $_column = $_itemColumn<int>('recurrente_id');
    if ($_column == null) return null;
    final manager = $$RecurrentesTableTableManager(
      $_db,
      $_db.recurrentes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurrenteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimientosTableFilterComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoMovimiento, TipoMovimiento, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaDestinoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrentesTableFilterComposer get recurrenteId {
    final $$RecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenteId,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableOrderingComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaDestinoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrentesTableOrderingComposer get recurrenteId {
    final $$RecurrentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenteId,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableOrderingComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoMovimiento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get importe =>
      $composableBuilder(column: $table.importe, builder: (column) => column);

  GeneratedColumn<int> get importeDestino => $composableBuilder(
    column: $table.importeDestino,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaDestinoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurrentesTableAnnotationComposer get recurrenteId {
    final $$RecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurrenteId,
      referencedTable: $db.recurrentes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovimientosTable,
          Movimiento,
          $$MovimientosTableFilterComposer,
          $$MovimientosTableOrderingComposer,
          $$MovimientosTableAnnotationComposer,
          $$MovimientosTableCreateCompanionBuilder,
          $$MovimientosTableUpdateCompanionBuilder,
          (Movimiento, $$MovimientosTableReferences),
          Movimiento,
          PrefetchHooks Function({
            bool cuentaId,
            bool cuentaDestinoId,
            bool categoriaId,
            bool recurrenteId,
          })
        > {
  $$MovimientosTableTableManager(_$AppDatabase db, $MovimientosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimientosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovimientosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovimientosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TipoMovimiento> tipo = const Value.absent(),
                Value<int> importe = const Value.absent(),
                Value<int> cuentaId = const Value.absent(),
                Value<int?> cuentaDestinoId = const Value.absent(),
                Value<int?> importeDestino = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> nota = const Value.absent(),
                Value<int?> recurrenteId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => MovimientosCompanion(
                id: id,
                tipo: tipo,
                importe: importe,
                cuentaId: cuentaId,
                cuentaDestinoId: cuentaDestinoId,
                importeDestino: importeDestino,
                categoriaId: categoriaId,
                fecha: fecha,
                nota: nota,
                recurrenteId: recurrenteId,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TipoMovimiento tipo,
                required int importe,
                required int cuentaId,
                Value<int?> cuentaDestinoId = const Value.absent(),
                Value<int?> importeDestino = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                required DateTime fecha,
                Value<String> nota = const Value.absent(),
                Value<int?> recurrenteId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => MovimientosCompanion.insert(
                id: id,
                tipo: tipo,
                importe: importe,
                cuentaId: cuentaId,
                cuentaDestinoId: cuentaDestinoId,
                importeDestino: importeDestino,
                categoriaId: categoriaId,
                fecha: fecha,
                nota: nota,
                recurrenteId: recurrenteId,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovimientosTable, Movimiento>(table),
                  $$MovimientosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentaId = false,
                cuentaDestinoId = false,
                categoriaId = false,
                recurrenteId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$MovimientosTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaDestinoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaDestinoId,
                            referencedTable: $$MovimientosTableReferences
                                ._cuentaDestinoIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._cuentaDestinoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$MovimientosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recurrenteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recurrenteId,
                            referencedTable: $$MovimientosTableReferences
                                ._recurrenteIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._recurrenteIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MovimientosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovimientosTable,
      Movimiento,
      $$MovimientosTableFilterComposer,
      $$MovimientosTableOrderingComposer,
      $$MovimientosTableAnnotationComposer,
      $$MovimientosTableCreateCompanionBuilder,
      $$MovimientosTableUpdateCompanionBuilder,
      (Movimiento, $$MovimientosTableReferences),
      Movimiento,
      PrefetchHooks Function({
        bool cuentaId,
        bool cuentaDestinoId,
        bool categoriaId,
        bool recurrenteId,
      })
    >;
typedef $$PresupuestosTableCreateCompanionBuilder =
    PresupuestosCompanion Function({
      Value<int> id,
      required int importe,
      Value<int> orden,
    });
typedef $$PresupuestosTableUpdateCompanionBuilder =
    PresupuestosCompanion Function({
      Value<int> id,
      Value<int> importe,
      Value<int> orden,
    });

final class $$PresupuestosTableReferences
    extends BaseReferences<_$AppDatabase, $PresupuestosTable, Presupuesto> {
  $$PresupuestosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $PresupuestoCategoriasTable,
    List<PresupuestoCategoria>
  >
  _presupuestoCategoriasRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.presupuestoCategorias,
        aliasName: 'presupuestos__id__presupuesto_categorias__presupuesto_id',
      );

  $$PresupuestoCategoriasTableProcessedTableManager
  get presupuestoCategoriasRefs {
    final manager = $$PresupuestoCategoriasTableTableManager(
      $_db,
      $_db.presupuestoCategorias,
    ).filter((f) => f.presupuestoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _presupuestoCategoriasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PresupuestosTableFilterComposer
    extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> presupuestoCategoriasRefs(
    Expression<bool> Function($$PresupuestoCategoriasTableFilterComposer f) f,
  ) {
    final $$PresupuestoCategoriasTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.presupuestoCategorias,
          getReferencedColumn: (t) => t.presupuestoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PresupuestoCategoriasTableFilterComposer(
                $db: $db,
                $table: $db.presupuestoCategorias,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PresupuestosTableOrderingComposer
    extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importe => $composableBuilder(
    column: $table.importe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PresupuestosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get importe =>
      $composableBuilder(column: $table.importe, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  Expression<T> presupuestoCategoriasRefs<T extends Object>(
    Expression<T> Function($$PresupuestoCategoriasTableAnnotationComposer a) f,
  ) {
    final $$PresupuestoCategoriasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.presupuestoCategorias,
          getReferencedColumn: (t) => t.presupuestoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PresupuestoCategoriasTableAnnotationComposer(
                $db: $db,
                $table: $db.presupuestoCategorias,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PresupuestosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresupuestosTable,
          Presupuesto,
          $$PresupuestosTableFilterComposer,
          $$PresupuestosTableOrderingComposer,
          $$PresupuestosTableAnnotationComposer,
          $$PresupuestosTableCreateCompanionBuilder,
          $$PresupuestosTableUpdateCompanionBuilder,
          (Presupuesto, $$PresupuestosTableReferences),
          Presupuesto,
          PrefetchHooks Function({bool presupuestoCategoriasRefs})
        > {
  $$PresupuestosTableTableManager(_$AppDatabase db, $PresupuestosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresupuestosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresupuestosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresupuestosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> importe = const Value.absent(),
            Value<int> orden = const Value.absent(),
          }) => PresupuestosCompanion(id: id, importe: importe, orden: orden),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int importe,
                Value<int> orden = const Value.absent(),
              }) => PresupuestosCompanion.insert(
                id: id,
                importe: importe,
                orden: orden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PresupuestosTable, Presupuesto>(table),
                  $$PresupuestosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({presupuestoCategoriasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (presupuestoCategoriasRefs) db.presupuestoCategorias,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (presupuestoCategoriasRefs)
                    await $_getPrefetchedDataByColumns<
                      Presupuesto,
                      $PresupuestosTable,
                      PresupuestoCategoria,
                      $PresupuestoCategoriasTable
                    >(
                      currentTable: table,
                      referencedTable: $$PresupuestosTableReferences
                          ._presupuestoCategoriasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PresupuestosTableReferences(
                            db,
                            table,
                            p0,
                          ).presupuestoCategoriasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'presupuesto_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PresupuestosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresupuestosTable,
      Presupuesto,
      $$PresupuestosTableFilterComposer,
      $$PresupuestosTableOrderingComposer,
      $$PresupuestosTableAnnotationComposer,
      $$PresupuestosTableCreateCompanionBuilder,
      $$PresupuestosTableUpdateCompanionBuilder,
      (Presupuesto, $$PresupuestosTableReferences),
      Presupuesto,
      PrefetchHooks Function({bool presupuestoCategoriasRefs})
    >;
typedef $$PresupuestoCategoriasTableCreateCompanionBuilder =
    PresupuestoCategoriasCompanion Function({
      Value<int> categoriaId,
      required int presupuestoId,
    });
typedef $$PresupuestoCategoriasTableUpdateCompanionBuilder =
    PresupuestoCategoriasCompanion Function({
      Value<int> categoriaId,
      Value<int> presupuestoId,
    });

final class $$PresupuestoCategoriasTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PresupuestoCategoriasTable,
          PresupuestoCategoria
        > {
  $$PresupuestoCategoriasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) => db.categorias
      .createAlias('presupuesto_categorias__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PresupuestosTable _presupuestoIdTable(_$AppDatabase db) => db
      .presupuestos
      .createAlias('presupuesto_categorias__presupuesto_id__presupuestos__id');

  $$PresupuestosTableProcessedTableManager get presupuestoId {
    final $_column = $_itemColumn<int>('presupuesto_id')!;

    final manager = $$PresupuestosTableTableManager(
      $_db,
      $_db.presupuestos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_presupuestoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PresupuestoCategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $PresupuestoCategoriasTable> {
  $$PresupuestoCategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PresupuestosTableFilterComposer get presupuestoId {
    final $$PresupuestosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.presupuestoId,
      referencedTable: $db.presupuestos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PresupuestosTableFilterComposer(
            $db: $db,
            $table: $db.presupuestos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestoCategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $PresupuestoCategoriasTable> {
  $$PresupuestoCategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PresupuestosTableOrderingComposer get presupuestoId {
    final $$PresupuestosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.presupuestoId,
      referencedTable: $db.presupuestos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PresupuestosTableOrderingComposer(
            $db: $db,
            $table: $db.presupuestos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestoCategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $PresupuestoCategoriasTable> {
  $$PresupuestoCategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PresupuestosTableAnnotationComposer get presupuestoId {
    final $$PresupuestosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.presupuestoId,
      referencedTable: $db.presupuestos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PresupuestosTableAnnotationComposer(
            $db: $db,
            $table: $db.presupuestos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestoCategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresupuestoCategoriasTable,
          PresupuestoCategoria,
          $$PresupuestoCategoriasTableFilterComposer,
          $$PresupuestoCategoriasTableOrderingComposer,
          $$PresupuestoCategoriasTableAnnotationComposer,
          $$PresupuestoCategoriasTableCreateCompanionBuilder,
          $$PresupuestoCategoriasTableUpdateCompanionBuilder,
          (PresupuestoCategoria, $$PresupuestoCategoriasTableReferences),
          PresupuestoCategoria,
          PrefetchHooks Function({bool categoriaId, bool presupuestoId})
        > {
  $$PresupuestoCategoriasTableTableManager(
    _$AppDatabase db,
    $PresupuestoCategoriasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresupuestoCategoriasTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PresupuestoCategoriasTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PresupuestoCategoriasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> categoriaId = const Value.absent(),
                Value<int> presupuestoId = const Value.absent(),
              }) => PresupuestoCategoriasCompanion(
                categoriaId: categoriaId,
                presupuestoId: presupuestoId,
              ),
          createCompanionCallback:
              ({
                Value<int> categoriaId = const Value.absent(),
                required int presupuestoId,
              }) => PresupuestoCategoriasCompanion.insert(
                categoriaId: categoriaId,
                presupuestoId: presupuestoId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PresupuestoCategoriasTable,
                    PresupuestoCategoria
                  >(table),
                  $$PresupuestoCategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoriaId = false, presupuestoId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable:
                                $$PresupuestoCategoriasTableReferences
                                    ._categoriaIdTable(db),
                            referencedColumn:
                                $$PresupuestoCategoriasTableReferences
                                    ._categoriaIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (presupuestoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.presupuestoId,
                            referencedTable:
                                $$PresupuestoCategoriasTableReferences
                                    ._presupuestoIdTable(db),
                            referencedColumn:
                                $$PresupuestoCategoriasTableReferences
                                    ._presupuestoIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PresupuestoCategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresupuestoCategoriasTable,
      PresupuestoCategoria,
      $$PresupuestoCategoriasTableFilterComposer,
      $$PresupuestoCategoriasTableOrderingComposer,
      $$PresupuestoCategoriasTableAnnotationComposer,
      $$PresupuestoCategoriasTableCreateCompanionBuilder,
      $$PresupuestoCategoriasTableUpdateCompanionBuilder,
      (PresupuestoCategoria, $$PresupuestoCategoriasTableReferences),
      PresupuestoCategoria,
      PrefetchHooks Function({bool categoriaId, bool presupuestoId})
    >;
typedef $$TiposCambioTableCreateCompanionBuilder =
    TiposCambioCompanion Function({
      required String divisa,
      required double eurosPorUnidad,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });
typedef $$TiposCambioTableUpdateCompanionBuilder =
    TiposCambioCompanion Function({
      Value<String> divisa,
      Value<double> eurosPorUnidad,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });

class $$TiposCambioTableFilterComposer
    extends Composer<_$AppDatabase, $TiposCambioTable> {
  $$TiposCambioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get divisa => $composableBuilder(
    column: $table.divisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get eurosPorUnidad => $composableBuilder(
    column: $table.eurosPorUnidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TiposCambioTableOrderingComposer
    extends Composer<_$AppDatabase, $TiposCambioTable> {
  $$TiposCambioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get divisa => $composableBuilder(
    column: $table.divisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eurosPorUnidad => $composableBuilder(
    column: $table.eurosPorUnidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TiposCambioTableAnnotationComposer
    extends Composer<_$AppDatabase, $TiposCambioTable> {
  $$TiposCambioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get divisa =>
      $composableBuilder(column: $table.divisa, builder: (column) => column);

  GeneratedColumn<double> get eurosPorUnidad => $composableBuilder(
    column: $table.eurosPorUnidad,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$TiposCambioTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TiposCambioTable,
          TipoCambio,
          $$TiposCambioTableFilterComposer,
          $$TiposCambioTableOrderingComposer,
          $$TiposCambioTableAnnotationComposer,
          $$TiposCambioTableCreateCompanionBuilder,
          $$TiposCambioTableUpdateCompanionBuilder,
          (
            TipoCambio,
            BaseReferences<_$AppDatabase, $TiposCambioTable, TipoCambio>,
          ),
          TipoCambio,
          PrefetchHooks Function()
        > {
  $$TiposCambioTableTableManager(_$AppDatabase db, $TiposCambioTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TiposCambioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TiposCambioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TiposCambioTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> divisa = const Value.absent(),
                Value<double> eurosPorUnidad = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TiposCambioCompanion(
                divisa: divisa,
                eurosPorUnidad: eurosPorUnidad,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String divisa,
                required double eurosPorUnidad,
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TiposCambioCompanion.insert(
                divisa: divisa,
                eurosPorUnidad: eurosPorUnidad,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TiposCambioTable, TipoCambio>(table),
                  BaseReferences<_$AppDatabase, $TiposCambioTable, TipoCambio>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TiposCambioTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TiposCambioTable,
      TipoCambio,
      $$TiposCambioTableFilterComposer,
      $$TiposCambioTableOrderingComposer,
      $$TiposCambioTableAnnotationComposer,
      $$TiposCambioTableCreateCompanionBuilder,
      $$TiposCambioTableUpdateCompanionBuilder,
      (
        TipoCambio,
        BaseReferences<_$AppDatabase, $TiposCambioTable, TipoCambio>,
      ),
      TipoCambio,
      PrefetchHooks Function()
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$AppDatabase db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CuentasTableTableManager get cuentas =>
      $$CuentasTableTableManager(_db, _db.cuentas);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$RecurrentesTableTableManager get recurrentes =>
      $$RecurrentesTableTableManager(_db, _db.recurrentes);
  $$MovimientosTableTableManager get movimientos =>
      $$MovimientosTableTableManager(_db, _db.movimientos);
  $$PresupuestosTableTableManager get presupuestos =>
      $$PresupuestosTableTableManager(_db, _db.presupuestos);
  $$PresupuestoCategoriasTableTableManager get presupuestoCategorias =>
      $$PresupuestoCategoriasTableTableManager(_db, _db.presupuestoCategorias);
  $$TiposCambioTableTableManager get tiposCambio =>
      $$TiposCambioTableTableManager(_db, _db.tiposCambio);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
}
