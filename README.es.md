# SSDT-8086 · Cómo personalicé los nombres PCI de mi Coffee Lake

> **[Prueba para Z390 UD · SSDT-8086-Z390.zip](https://raw.githubusercontent.com/kaoskinkae/8086/main/Testing/Z390/SSDT-8086-Z390.zip)** — Incluye THTC, SRAM y XSPI. Corrige la ranura de XSPI a Internal@0,31,5 y el tamaño del paquete. Comprueba las rutas ACPI y sustituye la tabla anterior. No cargues ambas. Arranque verificado en una Gigabyte Z390 UD con macOS Tahoe. Prueba primero en una EFI USB y conserva una copia funcional. [SHA-256](Testing/Z390/SHA256SUMS)

[🇬🇧 English](README.md) · 🇪🇸 Castellano

> **Créditos**  
> **Ben Baker (headkaze)** desarrolla [Hackintool](https://github.com/benbaker76/Hackintool), que utilicé para identificar los dispositivos. **[Dortania](https://dortania.github.io/Getting-Started-With-ACPI/Manual/compile.html)** documenta cómo compilar las tablas ACPI.

Personalicé los nombres que muestra macOS para reconocer los dispositivos de mi PC en IORegistry y Hackintool. Por ejemplo, ahora identifico `pci8086,a379` como controlador térmico del chipset. La SSDT conserva los identificadores PCI y no añade soporte de controladores.

[Descargar el ejemplo original de THTC](https://github.com/kaoskinkae/8086/releases/download/8086/SSDT-8086.aml.zip) · [Ver el código editable](Source/SSDT-8086.dsl)

## Qué veo en mi equipo

| ACPI | ID PCI | Dirección PCI | Nombre abreviado en IORegistry |
| --- | --- | --- | --- |
| THTC | `8086:A379` | `00:12.0` | PCH Thermal Controller |
| SRAM | `8086:A36F` | `00:14.2` | PCH Shared SRAM |
| XSPI | `8086:A324` | `00:1F.5` | PCH SPI Controller |

## Novedades de la tabla Z390 UD · revisión 1

La [tabla de prueba](Testing/Z390/SSDT-8086.dsl) incluye THTC, SRAM y XSPI. El ZIP original de la sección anterior solo incluye THTC.

En la tabla anterior, XSPI aparecía como `pci8086,a324`. La revisión mantiene su dirección ACPI `0x001F0005` y corrige la etiqueta a `Internal@0,31,5`. La función 0 pertenece a LPCB. El [kext de AmbientLED](https://github.com/kaoskinkae/AmbientLED/tree/main/Testing/0.5.1) identifica ese puente por separado. Esta tabla no requiere el kext.

El paquete de XSPI declaraba diez elementos para cuatro pares de propiedades. Ahora iASL calcula los tamaños de paquetes y búferes. Los tres métodos `_DSM` devuelven las propiedades para la función 1 y un búfer nulo de un byte para funciones no admitidas.

**Verificación** · iASL 20200925 compiló sin errores ni avisos. Al desensamblar el AML se confirmaron los tres paquetes de ocho elementos. Tras el arranque, Información del Sistema → PCI mostró THTC, SRAM y XSPI en las ranuras `Internal@0,18,0`, `Internal@0,20,2` e `Internal@0,31,5`, respectivamente. En los tres casos figuraba «No» en «Driver instalado». La tabla solo añade etiquetas. Tras arrancar, ejecuta `ioreg -r -n XSPI -d 1 -l` y compara `model`, `device_type` y `AAPL,slot-name` con Información del Sistema → PCI.

> **Antes de probar** — `8086` identifica a Intel. La tabla usa la ruta y la dirección ACPI sin comprobar el ID PCI. El método `_STA` devuelve `0x0F` para Darwin y cero en los demás casos. Evita cargar las dos tablas juntas porque ambas declaran THTC.

![Intel PCI device entries before customization](https://github.com/user-attachments/assets/6a5cf0a1-9698-4de1-a928-5d2a01e6cc09)

## ¿Sirve para otros procesadores?

El método se puede adaptar a otras plataformas Intel. El modelo de CPU por sí solo no determina la compatibilidad. Compara el chipset, la ruta del puente, la dirección y la función del dispositivo con los datos de tu placa. Incluso con el mismo procesador, el firmware puede declarar otros nombres ACPI.

Para adaptarlo, empieza con un solo dispositivo identificado en tu equipo. Si cambia la ruta, adapta el código antes de compilar. Si el dispositivo no existe, omítelo. Para aportar otra configuración, [abre una incidencia](https://github.com/kaoskinkae/8086/issues/new) con CPU, placa, chipset, versión de macOS, ID PCI, ruta ACPI y resultado antes y después. Omite números de serie y UUID.

## 1. Identificar el dispositivo

En **Hackintool → PCIe**, anota el ID, el bus, el dispositivo, la función y la ruta. En mi equipo el controlador térmico está en `PciRoot(0x0)/Pci(0x12,0x0)`. El número hexadecimal `0x12` equivale a 18 en decimal. De ahí sale la etiqueta `Internal@0,18,0`. Cambiar ese texto no modifica la dirección.

![PCI device details for the thermal controller example](https://github.com/user-attachments/assets/c4da1206-7479-45d8-a35a-0a61e9165bc3)

<details>
<summary>Ver las capturas de identificación y propiedades</summary>

![Device identification reference](https://github.com/user-attachments/assets/c8f5c3d0-bffc-47c1-b4a8-c971fe6e1890)

![Property values for the example device](https://github.com/user-attachments/assets/284aea0d-e1f4-4089-9ad8-1263ae92a07f)

</details>

## 2. Comprobar la dirección ACPI

Exporta los datos PCI desde Hackintool y abre `pcidevices.dsl`. Busca el dispositivo bajo el puente correcto. En `_ADR` los 16 bits superiores indican el dispositivo y los inferiores la función. Para `\_SB.PCI0.THTC` el valor es `0x00120000`.

![Hackintool PCI export and ACPI address](https://github.com/user-attachments/assets/d520b978-2a8f-4d1c-be57-e2e957b577ba)

Revisa las tablas del firmware y las SSDT activas. Si ya existe el dispositivo, respeta su ruta. Evita duplicar la dirección o el método `_DSM`. Si tienes dudas sobre la ruta, detente aquí.

## 3. Personalizar las propiedades

En el [código completo](Source/SSDT-8086.dsl), localiza el paquete que devuelve `_DSM`. Conserva las demás propiedades y modifica solo las claves que correspondan. Este fragmento ilustra el paquete y requiere el resto de la tabla para compilar.

```asl
Return (Package ()
{
    "AAPL,slot-name", "Internal@0,18,0",
    "model",          Buffer () { "Intel Corporation, Series Chipset PCH Thermal Controller" },
    "name", Buffer () { "Signal Processing Controller" },
    "device_type", Buffer () { "Signal Processing Controller" }
})
```

La siguiente captura muestra la personalización ampliada de mi equipo.

![Example SSDT containing property packages for multiple devices](https://github.com/user-attachments/assets/ecd798c1-fdb0-4f6c-bf11-daa5233442df)

## 4. Probar con OpenCore

1. Guarda una copia de tu EFI que permita arrancar. Prueba un dispositivo cada vez en una EFI de prueba.
2. En la carpeta del código completo, ejecuta `iasl SSDT-8086.dsl`. Resuelve los errores y revisa los avisos.
3. Copia `SSDT-8086.aml` a `EFI/OC/ACPI/`. En `EFI/OC/config.plist`, comprueba que haya una sola entrada en `ACPI → Add` con `Path` igual a `SSDT-8086.aml` y `Enabled` en `true`.
4. Valida con el `ocvalidate` de tu versión de OpenCore y arranca con la EFI de prueba.
5. Comprueba las cuatro propiedades en la misma ruta de IORegistryExplorer y vuelve a abrir Hackintool.

Si faltan propiedades, revisa el nombre del archivo, la entrada activa, el puente y `_ADR`. Si no arranca, recupera la EFI anterior desde la copia de seguridad.

## Referencias

- [ACPI specification, section 6.1.1 — Device address](https://uefi.org/specs/ACPI/6.5/06_Device_Configuration.html#adr-address)
- [Dortania — Compiling and decompiling ACPI tables](https://dortania.github.io/Getting-Started-With-ACPI/Manual/compile.html)
- [OpenCore configuration manual](https://github.com/acidanthera/OpenCorePkg/blob/master/Docs/Configuration.pdf)

[Verificar la suma de comprobación del ZIP original](https://github.com/kaoskinkae/kaoskinkae/blob/main/CHECKSUMS.md#8086) · [Directorio de autores](https://github.com/kaoskinkae/kaoskinkae/blob/main/CREDITS.md)

[![GitHub · kaoskinkae | YouTube · Hackintosh España — More than a club...](https://raw.githubusercontent.com/kaoskinkae/kaoskinkae/main/assets/signature.svg)](https://www.youtube.com/channel/UC9ZWGmlQehkUruNIhNRYwBw)
