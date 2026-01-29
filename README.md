# Sistema de Gestión Institucional - Base de Datos
## Asociación de Sordos del Uruguay (ASUR)

---

## 📌 Sobre el Proyecto

Este proyecto implementa una **solución completa de base de datos** para el Sistema de Gestión Institucional de ASUR, compuesto por:

- **Base de Datos Operacional (OLTP)**: Gestiona las operaciones diarias del sistema
- **Data Warehouse (DW)**: Permite análisis histórico y generación de reportes estratégicos

El diseño combina principios de **integridad referencial**, **escalabilidad** y **seguridad**, implementando un modelo relacional normalizado para transacciones y un modelo dimensional para análisis de negocio.

---

## 👥 Equipo de Desarrollo

**Grupo Puentes Digitales** - UTEC Uruguay
- Naim Cáceres
- Eduardo Coyto  
- Evelyn Morales
- Eric Rodríguez
- María Lucía Rodríguez

---

## 🛠️ Stack Tecnológico

- **PostgreSQL 15+** - Motor de base de datos
- **PgAdmin 4** - Administración y modelado
- **Looker Studio** - Visualización y BI
- **Railway** - Hosting en la nube
- **Extensiones**: dblink, unaccent

---

## 📊 Base de Datos Operacional (OLTP)

### ¿Qué hace?

Gestiona todas las operaciones transaccionales del sistema ASUR:

- ✅ **Gestión de usuarios y perfiles** (Administradores, Socios, No Socios)
- ✅ **Reservas de espacios** (salones, aulas, canchas)
- ✅ **Actividades e inscripciones** (cursos, talleres, eventos)
- ✅ **Gestión financiera** (pagos, cuotas mensuales)
- ✅ **Subcomisiones** y asignación de socios
- ✅ **Sistema de permisos** granular por funcionalidad
- ✅ **Auditoría completa** de todas las operaciones

### ¿Por qué es una buena base de datos operacional?

#### 🔐 Integridad de Datos
- **Normalización en 3FN**: Elimina redundancia y anomalías
- **Restricciones robustas**: PKs, FKs, UNIQUE, CHECK en todas las tablas
- **Validaciones de negocio**: Estados válidos, fechas coherentes, rangos permitidos

#### 🎯 Diseño Orientado al Negocio
- **98 funcionalidades** implementadas cubriendo todos los procesos de ASUR
- **Sistema de roles** con permisos diferenciados (4 perfiles)
- **Trazabilidad completa**: Tabla de auditorías registra todas las acciones

#### 📈 Escalabilidad
- **Estructura modular**: Fácil agregar nuevas entidades
- **Secuencias automáticas**: IDs únicos sin colisiones
- **Preparada para crecimiento**: Diseño permite particionamiento futuro

#### 🔒 Seguridad
- **Restricciones a nivel de BD**: No depende solo de la aplicación
- **Validación de formatos**: Emails, teléfonos, documentos
- **Control de estados**: Estados transaccionales bien definidos

---

## 📈 Data Warehouse (DW)

### ¿Qué hace?

Analiza históricamente las **reservas de espacios** para identificar patrones, tendencias y soportar decisiones estratégicas.

**Preguntas que responde**:
- ¿Cuáles son los espacios más utilizados por período?
- ¿Qué espacios tienen mayor tasa de cancelación?
- ¿Cómo evolucionan las reservas a lo largo del tiempo?
- ¿Qué trimestres tienen mayor demanda?

### ¿Por qué es un buen Data Warehouse?

#### 🏗️ Arquitectura en Capas (ETL)
El proceso de transformación de datos sigue una arquitectura profesional de 3 capas:

1. **STAGE** - Extracción limpia desde OLTP
   - Copia fiel de los datos operacionales
   - Usa `dblink` para conexión entre bases

2. **ODS** - Normalización y calidad
   - Limpieza de datos (UPPER, TRIM, UNACCENT)
   - **4 vistas de control de calidad** detectan anomalías
   - Eliminación de duplicados

3. **DW** - Modelo analítico
   - Datos listos para análisis de negocio
   - Optimizado para consultas rápidas

#### ⭐ Modelo Dimensional en Estrella
- **1 Tabla de Hechos**: `ht_reservas` (agregación diaria)
- **3 Dimensiones**: Espacios, Estados, Tiempo
- **Granularidad diaria**: Balance entre detalle y performance
- **Claves subrogadas**: Independencia del sistema operacional

#### 📊 Análisis Listo para Usar
- **3 vistas analíticas** responden preguntas de negocio específicas
- **Integración nativa con Looker Studio** para dashboards
- **Cálculos pre-optimizados**: Porcentajes, rankings, tendencias

#### 🔄 Proceso ETL Automatizado
- **Procedimientos almacenados** para carga incremental
- **Carga por trimestres**: Eficiencia en actualizaciones
- **Auditoría de cargas**: Registro de qué se cargó y cuándo

#### 🔍 Control de Calidad
- **Vistas de validación** en ODS detectan:
  - Espacios inexistentes
  - Estados inválidos
  - Fechas futuras anómalas
  - Datos inconsistentes

#### 📝 Trazabilidad Completa
- **Auditoría de dimensiones**: Triggers registran todos los cambios
- **Historial de cargas**: Tabla `hist_cargas_ht` documenta el proceso ETL
- **Campos de control**: fec_alta, fec_modificacion en todas las dimensiones

#### 🔐 Seguridad por Roles
- **Separación de permisos**: Admin, Analista, Looker
- **Acceso granular**: Solo lectura para analistas
- **Privilegios por defecto**: Objetos futuros heredan permisos

---

## 🎯 Puntos Destacados del Proyecto

### Base de Datos Operacional
✅ **15+ tablas** con modelo relacional normalizado  
✅ **98 funcionalidades** implementadas para todas las operaciones de ASUR  
✅ **Sistema de permisos robusto** con 4 perfiles diferenciados  
✅ **Integridad referencial** garantizada con restricciones de BD  
✅ **Auditoría completa** de todas las transacciones  

### Data Warehouse
✅ **Arquitectura ETL profesional** en 3 capas bien definidas  
✅ **Modelo dimensional en estrella** optimizado para análisis  
✅ **Control de calidad** con vistas de validación automática  
✅ **Proceso de carga documentado** y reproducible  
✅ **Auditoría de transformaciones** y cambios en dimensiones  
✅ **Integración lista** con herramientas de BI (Looker Studio)  

### Características Generales
✅ **Documentación exhaustiva** de todo el proceso  
✅ **Código limpio y bien organizado**  
✅ **Nomenclatura consistente** en español  
✅ **Scripts ejecutables** y replicables  
✅ **Buenas prácticas** de diseño de bases de datos  

---

## 📁 Estructura del Repositorio

```
📂 proyecto-bdd-asur/
│
├── 📄 Sentencias_BDD_Operacional.sql
│   └── Script completo de la base de datos OLTP
│       • Creación de esquema y tablas
│       • Restricciones de integridad
│       • Datos iniciales (perfiles, funcionalidades, permisos)
│
├── 📄 Sentencias_DW.sql
│   └── Script completo del Data Warehouse
│       • Creación de 3 esquemas (stage, ods, dw)
│       • Tablas de dimensiones y hechos
│       • Procedimientos de carga ETL
│       • Vistas analíticas
│       • Configuración de seguridad y auditoría
│
└── 📄 README.md
    └── Esta documentación
```

---

## 🚀 Cómo Usar

### 1. Crear Base de Datos Operacional
```sql
CREATE DATABASE asursemilla;
\c asursemilla
\i Sentencias_BDD_Operacional.sql
```

### 2. Crear Data Warehouse
```sql
CREATE DATABASE datawarehouse;
\c datawarehouse
\i Sentencias_DW.sql
```

### 3. Verificar Instalación
```sql
-- Verificar OLTP
SELECT COUNT(*) FROM proyecto.perfiles;
SELECT COUNT(*) FROM proyecto.funcionalidades;

-- Verificar DW
SELECT * FROM dw.v_resumen_espacio_trimestre;
SELECT * FROM dw.v_espacio_mas_reservado_trimestre;
```

---

## 📊 Visualización de Datos

**Dashboard en Looker Studio**: [Ver dashboard](https://lookerstudio.google.com/reporting/f43a6867-e286-43af-84a2-a940f7cd7ba3)

El dashboard consume las vistas analíticas del DW y muestra:
- Tendencias de reservas por trimestre
- Ranking de espacios más utilizados
- Análisis de cancelaciones
- Distribución temporal de uso

---

## 🎓 Principios de Diseño Aplicados

### OLTP (Base Operacional)
- **Normalización**: Evita redundancia y garantiza consistencia
- **ACID**: Transacciones atómicas, consistentes, aisladas y durables
- **Integridad**: Restricciones a nivel de base de datos
- **Escalabilidad**: Diseño modular y extensible

### DW (Data Warehouse)
- **Modelo Kimball**: Esquema en estrella para análisis dimensional
- **ETL robusto**: Extracción, transformación y carga bien definidas
- **Calidad de datos**: Validaciones y normalizaciones automáticas
- **Separación de responsabilidades**: OLTP para transacciones, DW para análisis

---

## 🏆 ¿Qué hace a este proyecto una buena solución?

### 1. **Separación Clara de Responsabilidades**
- Base operacional optimizada para transacciones rápidas
- Data Warehouse optimizado para consultas analíticas complejas
- Cada una cumple su propósito específico sin comprometer al otro

### 2. **Calidad de Datos**
- Validaciones en múltiples niveles
- Limpieza y normalización automática en ETL
- Vistas de control detectan anomalías

### 3. **Trazabilidad**
- Auditoría completa en base operacional
- Registro de cargas ETL en DW
- Auditoría de cambios en dimensiones

### 4. **Facilidad de Análisis**
- Vistas pre-calculadas responden preguntas de negocio
- Modelo dimensional intuitivo
- Integración simple con herramientas de BI

### 5. **Mantenibilidad**
- Código bien documentado
- Procedimientos almacenados reutilizables
- Scripts organizados y ejecutables

### 6. **Seguridad**
- Roles bien definidos
- Permisos granulares
- Acceso controlado por funcionalidad


