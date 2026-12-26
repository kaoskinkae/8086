DefinitionBlock ("", "SSDT", 2, "Apple", "8086", 0x00000001)
{
    External (_SB_.PCI0, DeviceObj)

    Device (_SB.PCI0.THTC)
    {
        Name (_ADR, 0x00120000)  // _ADR: Address
        Method (_DSM, 4, NotSerialized)  // _DSM: Device-Specific Method
        {
            If (Arg2 == Zero) { Return (Buffer () { 0x03 }) }
            If (Arg2 != One) { Return (Buffer () { Zero }) }
            Return (Package ()
            {
                "AAPL,slot-name",
                "Internal@0,18,0",
                "model",
                Buffer () { "Intel Corporation, Series Chipset PCH Thermal Controller" },

                "name",
                Buffer () { "Signal Processing Controller" },

                "device_type",
                Buffer () { "Signal Processing Controller" }
            })
        }

        Method (_STA, 0, NotSerialized)  // _STA: Status
        {
            If (_OSI ("Darwin"))
            {
                Return (0x0F)
            }
            Else
            {
                Return (Zero)
            }
        }
    }

    Device (_SB.PCI0.SRAM)
    {
        Name (_ADR, 0x00140002)  // _ADR: Address
        Method (_DSM, 4, NotSerialized)  // _DSM: Device-Specific Method
        {
            If (Arg2 == Zero) { Return (Buffer () { 0x03 }) }
            If (Arg2 != One) { Return (Buffer () { Zero }) }
            Return (Package ()
            {
                "AAPL,slot-name",
                "Internal@0,20,2",
                "model",
                Buffer () { "Intel Corporation, Series Chipset PCH Shared SRAM" },

                "name",
                Buffer () { "RAM Memory" },

                "device_type",
                Buffer () { "RAM Memory" }
            })
        }

        Method (_STA, 0, NotSerialized)  // _STA: Status
        {
            If (_OSI ("Darwin"))
            {
                Return (0x0F)
            }
            Else
            {
                Return (Zero)
            }
        }
    }

    Device (_SB.PCI0.XSPI)
    {
        Name (_ADR, 0x001F0005)  // _ADR: Address
        Method (_DSM, 4, NotSerialized)  // _DSM: Device-Specific Method
        {
            If (Arg2 == Zero) { Return (Buffer () { 0x03 }) }
            If (Arg2 != One) { Return (Buffer () { Zero }) }
            Return (Package ()
            {
                "AAPL,slot-name",
                "Internal@0,31,5",
                "name",
                Buffer () { "Serial Bus Controller" },
                "model",
                Buffer () { "Intel Corporation, Series Chipset SPI Controller" },

                "device_type",
                Buffer () { "Serial Bus Controller" }
            })
        }

        Method (_STA, 0, NotSerialized)  // _STA: Status
        {
            If (_OSI ("Darwin"))
            {
                Return (0x0F)
            }
            Else
            {
                Return (Zero)
            }
        }
    }
}

