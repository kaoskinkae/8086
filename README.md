# SSDT-8086 · My Coffee Lake PCI labels

> **[Z390 UD test build · SSDT-8086-Z390.zip](https://raw.githubusercontent.com/kaoskinkae/8086/main/Testing/Z390/SSDT-8086-Z390.zip)** — Includes THTC, SRAM and XSPI. Fixes the XSPI slot to Internal@0,31,5 and the package size. Check ACPI paths and replace the old table. Never load both. Boot verified on one Gigabyte Z390 UD running macOS Tahoe. Test on a USB EFI first and keep a working backup. [SHA-256](Testing/Z390/SHA256SUMS)

🇬🇧 English · [🇪🇸 Castellano](README.es.md)

> **Original work and credits**
>
> **headkaze (Ben Baker)** develops [Hackintool](https://github.com/benbaker76/Hackintool), used to identify PCI devices in this example. **[Dortania](https://dortania.github.io/Getting-Started-With-ACPI/Manual/compile.html)** documents the ACPI compilation process. The device labels below are specific to this example.

[![focus · Intel PCI](https://img.shields.io/badge/focus-Intel%20PCI-166b72?style=flat)](https://github.com/kaoskinkae/8086/releases) [![GitHub release downloads](https://img.shields.io/github/downloads/kaoskinkae/8086/total?label=downloads&color=385878)](https://github.com/kaoskinkae/8086/releases)

I customized how macOS displays Intel devices on my Coffee Lake PC so I could recognize them in IORegistry and Hackintool. For example, `pci8086,a379` now has a readable thermal controller label. The SSDT leaves PCI IDs unchanged and adds no driver support.

[Download the original THTC example](https://github.com/kaoskinkae/8086/releases/download/8086/SSDT-8086.aml.zip) · [View editable source](Source/SSDT-8086.dsl)

## What I see on my PC

| ACPI | PCI ID | PCI address | IORegistry label (shortened) |
| --- | --- | --- | --- |
| THTC | `8086:A379` | `00:12.0` | PCH Thermal Controller |
| SRAM | `8086:A36F` | `00:14.2` | PCH Shared SRAM |
| XSPI | `8086:A324` | `00:1F.5` | PCH SPI Controller |

## Z390 UD changes · revision 1

The [test table](Testing/Z390/SSDT-8086.dsl) covers THTC, SRAM and XSPI. The original ZIP above covers THTC only.

With the previous table, IORegistry showed XSPI as `pci8086,a324`. This revision keeps ACPI address `0x001F0005` and corrects the slot label to `Internal@0,31,5`. Function 0 belongs to LPCB. The [AmbientLED kext](https://github.com/kaoskinkae/AmbientLED/tree/main/Testing/0.5.1) labels that bridge separately. The SSDT works independently of the kext.

The XSPI package declared ten elements for four property pairs. iASL now calculates package and buffer sizes. All three `_DSM` methods return properties for function 1 and a single zero byte in a buffer for unsupported functions.

**Verification** · iASL 20200925 compiled the table without errors or warnings. Disassembly confirmed three eight-element packages. After boot, System Information → PCI displayed THTC, SRAM and XSPI in slots `Internal@0,18,0`, `Internal@0,20,2` and `Internal@0,31,5`, respectively. The three entries showed “Driver Installed: No”. These labels provide identification only. After boot, run `ioreg -r -n XSPI -d 1 -l` and compare `model`, `device_type` and `AAPL,slot-name` with System Information → PCI.

> **Before testing** — `8086` identifies Intel. The table targets an ACPI path and address without checking PCI IDs. Its `_STA` returns `0x0F` for Darwin and zero otherwise. Check your own firmware first. Never load both tables together because they define the same THTC device.

![Intel PCI device entries before customization](https://github.com/user-attachments/assets/6a5cf0a1-9698-4de1-a928-5d2a01e6cc09)

## Can I adapt this to another CPU?

The method can be adapted to other Intel platforms. CPU model alone cannot establish compatibility. Compare the chipset, parent bridge, device address and function against your own board. Even boards with the same CPU can use different ACPI names.

Start with one device you can identify. Adapt the source if the path differs and omit absent devices. To share another configuration, [open an issue](https://github.com/kaoskinkae/8086/issues/new) with your CPU, board, chipset, macOS version, PCI ID, ACPI path and before/after results. Leave out serial numbers and UUIDs.

## 1. Identify the device

Open **Hackintool → PCIe** and find the device you want to label. Record its PCI ID, bus, device number, function and PCI path. You can also check the path in **OpenCore Configurator → DeviceProperties**.

![PCI device details for the thermal controller example](https://github.com/user-attachments/assets/c4da1206-7479-45d8-a35a-0a61e9165bc3)

| Field | Example | Meaning |
| --- | --- | --- |
| PCI ID | `pci8086,a379` | Intel vendor ID and device ID |
| PCI path | `PciRoot(0x0)/Pci(0x12,0x0)` | Device 0x12, function 0 on this root |
| ACPI address | `0x00120000` | Device and function encoded in `_ADR` |
| ACPI device name | `THTC` | Name used in this example |
| Slot label | `Internal@0,18,0` | Decimal bus, device and function for this example |

**Why 18?** The PCI path uses hexadecimal. Device `0x12` is decimal `18`. A label ending in `0,31,0` would describe device `0x1F` under the same convention. The label is display text. Changing it does not change the PCI address.

<details>
<summary>View the original device and property screenshots</summary>

![Device identification reference](https://github.com/user-attachments/assets/c8f5c3d0-bffc-47c1-b4a8-c971fe6e1890)

![Property values for the example device](https://github.com/user-attachments/assets/284aea0d-e1f4-4089-9ad8-1263ae92a07f)

</details>

## 2. Check the ACPI address

The archived table declares `\_SB.PCI0.THTC` and returns a Darwin-specific status. It uses a string for the slot name and buffers for the model, name and device type. The short package in section 3 illustrates the labels. Compare the actual property types when adapting it.

Export the PCI information from Hackintool and open `pcidevices.dsl`. Search for the address under the correct parent bridge. For PCI devices, the upper 16 bits of `_ADR` hold the device number and the lower 16 bits hold the function number.

```asl
Name (_ADR, 0x00120000)
```

![Hackintool PCI export and ACPI address](https://github.com/user-attachments/assets/d520b978-2a8f-4d1c-be57-e2e957b577ba)

Check your firmware tables and enabled SSDTs before editing. If the device already exists under that parent, use its existing ACPI path. Avoid declaring a second device at the same address or adding a duplicate `_DSM` method. If you cannot confirm the target, stop here.

## 3. Set the display properties

In your SSDT source, locate the property package returned by the target device’s `_DSM` method. The example below shows the package for the property query only. It assumes you already have a working method that handles the supported-functions query separately.

```asl
Return (Package ()
{
    "AAPL,slot-name", "Internal@0,18,0",
    "model",          Buffer () { "Intel Corporation, Series Chipset PCH Thermal Controller" },
    "name", Buffer () { "Signal Processing Controller" },
    "device_type", Buffer () { "Signal Processing Controller" }
})
```

Replace the sample values with your own. If the package already contains other properties, preserve them and update matching keys in place. The snippet alone cannot be compiled as an SSDT.

![Example SSDT containing property packages for multiple devices](https://github.com/user-attachments/assets/ecd798c1-fdb0-4f6c-bf11-daa5233442df)

## 4. Load and verify with OpenCore

1. Back up your working EFI and keep a bootable recovery copy available. Test one device at a time.
2. Save the complete table as `SSDT-8086.dsl`. With ACPICA’s iASL installed, run `iasl SSDT-8086.dsl` in the same directory. Resolve compilation errors and review warnings before continuing.
3. Copy `SSDT-8086.aml` into `EFI/OC/ACPI/`. In `EFI/OC/config.plist`, add or update one entry under `ACPI → Add` with `Path` set to `SSDT-8086.aml` and `Enabled` set to `true`.
4. Check the configuration with `ocvalidate` from your OpenCore release. Reboot using the test EFI.
5. Find the same PCI path in IORegistryExplorer. Check the four properties against your source, then reopen Hackintool and inspect the PCIe entry.

If the properties are missing, check the enabled entry, filename, parent bridge and `_ADR`. If the system fails to boot, start from the recovery copy and restore the working EFI.

## References

- [ACPI specification, section 6.1.1 — Device address](https://uefi.org/specs/ACPI/6.5/06_Device_Configuration.html#adr-address)
- [Dortania — Compiling and decompiling ACPI tables](https://dortania.github.io/Getting-Started-With-ACPI/Manual/compile.html)
- [OpenCore configuration manual](https://github.com/acidanthera/OpenCorePkg/blob/master/Docs/Configuration.pdf)

[Verify the original ZIP checksum](https://github.com/kaoskinkae/kaoskinkae/blob/main/CHECKSUMS.md#8086) · [Creator directory](https://github.com/kaoskinkae/kaoskinkae/blob/main/CREDITS.md)

[![GitHub · kaoskinkae | YouTube · Hackintosh España — More than a club...](https://raw.githubusercontent.com/kaoskinkae/kaoskinkae/main/assets/signature.svg)](https://www.youtube.com/channel/UC9ZWGmlQehkUruNIhNRYwBw)
