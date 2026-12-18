DefinitionBlock ("", "SSDT", 2, "Apple", "8086", 0x00000000)
{
    External (_SB_.PCI0, DeviceObj)

    Device (_SB.PCI0.THTC)
    {
        Name (_ADR, 0x00120000)  // _ADR: Address
        Method (_DSM, 4, NotSerialized)  // _DSM: Device-Specific Method
        {
            If ((Arg2 == Zero))
            {
                Return (Buffer (One)
                {
                     0x03                                             // .
                })
            }

            Return (Package (0x08)
            {
                "AAPL,slot-name",
                "Internal@0,18,0",
                "model",
                Buffer (0x3A)
                {
                    "Intel Corporation, Series Chipset PCH Thermal Controller"
                },

                "name",
                Buffer (0x1D)
                {
                    "Signal Processing Controller"
                },

                "device_type",
                Buffer (0x1D)
                {
                    "Signal Processing Controller"
                }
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

