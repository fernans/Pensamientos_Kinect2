# Pensamientos Kinect 2

An Adobe AIR / ActionScript 3 interactive installation that displays floating speech bubbles (“thoughts”) over people detected by a Kinect for Windows v2 sensor. Configuration is loaded from `config.xml`, and the project includes third-party Kinect v2 ANE sources, packaged builds, and media assets.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of the project may have been edited or removed.

## Requirements / How to run

- ActionScript 3 / Adobe AIR application descriptor `19.0`.
- Adobe Animate / Flash Professional or FDT with an AIR 19 SDK to edit and publish `Pensamientos.swf`.
- Windows with Kinect for Windows SDK v2.0 and a Kinect v2 sensor.
- Bundled libraries: `airkinect-2-core-mssdk.ane`, `KV2_ANE_TK060515_v1.0.2_trial.ane`, `greensock.swc`, `as3corelib.swc`, `textLayout_2.0.0.232.swz`, and the Visual Gesture Builder DLLs.
- Open `Pensamientos.fla`, publish the SWF, then package it with `Pensamientos-app.xml` using the AIR `adt` tool or the FDT launch configurations under `refs/AIRKINECTV2_ANE_EXAMPLES/launch/`. The prebuilt `PensamientosK2.exe` can be run directly on a compatible Windows system.

## Disclaimer

The software is provided without any warranty of any kind. No liability is accepted for errors, data loss, or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

> **Large files / multimedia assets**: files larger than 100 MB are not stored in this repository due to size. Download `Pensamientos_Kinect2-assets.zip` from the **Releases** tab and extract it into `refs/` (the `refs` folder at the project root), preserving the folder structure.

---

# Pensamientos Kinect 2 (Español)

Una instalación interactiva en Adobe AIR / ActionScript 3 que muestra globos de diálogo (“pensamientos”) flotantes sobre las personas detectadas por un sensor Kinect for Windows v2. La configuración se carga desde `config.xml` y el proyecto incluye fuentes de un ANE de Kinect v2 de terceros, compilados empaquetados y recursos multimedia.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes se encuentren editadas o eliminadas.

## Requisitos / Cómo ejecutar

- ActionScript 3 / descriptor de aplicación Adobe AIR `19.0`.
- Adobe Animate / Flash Professional o FDT con un SDK de AIR 19 para editar y publicar `Pensamientos.swf`.
- Windows con Kinect for Windows SDK v2.0 y un sensor Kinect v2.
- Bibliotecas incluidas: `airkinect-2-core-mssdk.ane`, `KV2_ANE_TK060515_v1.0.2_trial.ane`, `greensock.swc`, `as3corelib.swc`, `textLayout_2.0.0.232.swz` y las DLL de Visual Gesture Builder.
- Abre `Pensamientos.fla`, publica el SWF y empaquétalo con `Pensamientos-app.xml` mediante la herramienta `adt` de AIR o las configuraciones de lanzamiento de FDT en `refs/AIRKINECTV2_ANE_EXAMPLES/launch/`. El ejecutable precompilado `PensamientosK2.exe` puede ejecutarse directamente en un sistema Windows compatible.

## Aviso

El software se ofrece sin ningún tipo de garantía. No se asume responsabilidad por errores, pérdida de datos o daños que puedan producir como consecuencia de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).

> **Archivos grandes / recursos multimedia**: los archivos de más de 100 MB no se incluyen en este repositorio por su tamaño. Descarga `Pensamientos_Kinect2-assets.zip` desde la pestaña **Releases** y extráelo en `refs/` (la carpeta `refs` de la raíz del proyecto), manteniendo la estructura de carpetas.
