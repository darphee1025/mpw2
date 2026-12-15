/*=====================================================================
Project    : JWQ79803
File       : monitor_map_pkg.sv
Author     : dfxiao
Date       : 2026-07-16
Function   : Standalone monitor action and status mapping definitions
Description: Defines independent action/status number spaces and the fixed
             0x41-0x4D software-visible status register layout.
=======================================================================*/
`timescale 1ns/10ps

`ifndef MONITOR_MAP_PKG_SV
`define MONITOR_MAP_PKG_SV

package monitor_map_pkg;

    // verilator lint_off UNUSEDPARAM
    localparam integer ACTION_FAULT_NUM = 32                ;
    localparam integer STATUS_REG_NUM   = 13                ;
    localparam integer DETAIL_REG_NUM   = 12                ;
    localparam integer DETAIL_FAULT_NUM = DETAIL_REG_NUM * 8;
    localparam integer STATUS_BIT_NUM   = STATUS_REG_NUM * 8;

    // Normalized action IDs. Multiple detailed status bits may map to one
    // action ID; action and software status number spaces are independent.
    localparam integer ACTION_VS_UV         = 0 ;
    localparam integer ACTION_VS_OV         = 1 ;
    localparam integer ACTION_VDHP_UV       = 2 ;
    localparam integer ACTION_VDHP_OV       = 3 ;
    localparam integer ACTION_VCC_UV        = 4 ;
    localparam integer ACTION_VCC_OV        = 5 ;
    localparam integer ACTION_CB_UV         = 6 ;
    localparam integer ACTION_CB_OV         = 7 ;
    localparam integer ACTION_CP            = 8 ;
    localparam integer ACTION_OT_WARNING    = 9 ;
    localparam integer ACTION_OT_SHUTDOWN   = 10;
    localparam integer ACTION_CLOCK         = 11;
    localparam integer ACTION_CONFIG        = 12;
    localparam integer ACTION_CONTROL_ECC   = 13;
    localparam integer ACTION_SCD_HB1       = 14;
    localparam integer ACTION_SCD_HB2       = 15;
    localparam integer ACTION_SCD_HB3       = 16;
    localparam integer ACTION_OSF_HB1       = 17;
    localparam integer ACTION_OSF_HB2       = 18;
    localparam integer ACTION_OSF_HB3       = 19;
    localparam integer ACTION_DDP           = 20;
    localparam integer ACTION_INPUT_PATTERN = 21;
    localparam integer ACTION_OUTPUT_PIN    = 22;
    localparam integer ACTION_SPI_COMM      = 23;
    localparam integer ACTION_EFUSE         = 24;
    localparam integer ACTION_CSA_OC1       = 25;
    localparam integer ACTION_CSA_OC2       = 26;
    localparam integer ACTION_CSA_OC3       = 27;
    localparam integer ACTION_PFB           = 28;
    localparam integer ACTION_INTERNAL      = 29;
    localparam integer ACTION_WWD           = 30;
    localparam integer ACTION_FSM           = 31;

    localparam integer STATUS_REG_ERR_OVER    = 0 ;
    localparam integer STATUS_REG_SER         = 1 ;
    localparam integer STATUS_REG_ERR_I_1     = 2 ;
    localparam integer STATUS_REG_ERR_I_2     = 3 ;
    localparam integer STATUS_REG_ERR_E       = 4 ;
    localparam integer STATUS_REG_ERR_SD      = 5 ;
    localparam integer STATUS_REG_ERR_SCD     = 6 ;
    localparam integer STATUS_REG_ERR_INDIAG  = 7 ;
    localparam integer STATUS_REG_ERR_OSF     = 8 ;
    localparam integer STATUS_REG_ERR_SPICONF = 9 ;
    localparam integer STATUS_REG_ERR_OP_12   = 10;
    localparam integer STATUS_REG_ERR_OP_3    = 11;
    localparam integer STATUS_REG_ERR_OUTP    = 12;

    localparam integer DETAIL_SER_BASE         = 0 ;
    localparam integer DETAIL_ERR_I_1_BASE     = 8 ;
    localparam integer DETAIL_ERR_I_2_BASE     = 16;
    localparam integer DETAIL_ERR_E_BASE       = 24;
    localparam integer DETAIL_ERR_SD_BASE      = 32;
    localparam integer DETAIL_ERR_SCD_BASE     = 40;
    localparam integer DETAIL_ERR_INDIAG_BASE  = 48;
    localparam integer DETAIL_ERR_OSF_BASE     = 56;
    localparam integer DETAIL_ERR_SPICONF_BASE = 64;
    localparam integer DETAIL_ERR_OP_12_BASE   = 72;
    localparam integer DETAIL_ERR_OP_3_BASE    = 80;
    localparam integer DETAIL_ERR_OUTP_BASE    = 88;

    // 0x42 SER
    localparam integer STATUS_OT_WARNING   = DETAIL_SER_BASE + 7;
    localparam integer STATUS_LFW          = DETAIL_SER_BASE + 6;
    localparam integer STATUS_CTRL_INVALID = DETAIL_SER_BASE + 5;
    localparam integer STATUS_GTM          = DETAIL_SER_BASE + 4;
    localparam integer STATUS_APC_ACTIVE   = DETAIL_SER_BASE + 3;
    localparam integer STATUS_LIMP_ACTIVE  = DETAIL_SER_BASE + 1;
    localparam integer STATUS_ROM_OCCURRED = DETAIL_SER_BASE + 0;
    // 0x43 ERR_I_1
    localparam integer STATUS_UV_CB      = DETAIL_ERR_I_1_BASE + 6;
    localparam integer STATUS_UV_REG5    = DETAIL_ERR_I_1_BASE + 5;
    localparam integer STATUS_UV_REG6    = DETAIL_ERR_I_1_BASE + 4;
    localparam integer STATUS_OV_REG6    = DETAIL_ERR_I_1_BASE + 3;
    localparam integer STATUS_UV_REG4    = DETAIL_ERR_I_1_BASE + 2;
    localparam integer STATUS_UV_VCC_ROM = DETAIL_ERR_I_1_BASE + 1;
    localparam integer STATUS_OV_REG1    = DETAIL_ERR_I_1_BASE + 0;
    // 0x44 ERR_I_2
    localparam integer STATUS_OV_BS1 = DETAIL_ERR_I_2_BASE + 7;
    localparam integer STATUS_OV_BS2 = DETAIL_ERR_I_2_BASE + 6;
    localparam integer STATUS_OV_BS3 = DETAIL_ERR_I_2_BASE + 5;
    localparam integer STATUS_CP1    = DETAIL_ERR_I_2_BASE + 4;
    localparam integer STATUS_CP2    = DETAIL_ERR_I_2_BASE + 3;
    localparam integer STATUS_UV_BS1 = DETAIL_ERR_I_2_BASE + 2;
    localparam integer STATUS_UV_BS2 = DETAIL_ERR_I_2_BASE + 1;
    localparam integer STATUS_UV_BS3 = DETAIL_ERR_I_2_BASE + 0;
    // 0x45 ERR_E
    localparam integer STATUS_OV_LD_VDH = DETAIL_ERR_E_BASE + 6;
    localparam integer STATUS_OV_VCC    = DETAIL_ERR_E_BASE + 5;
    localparam integer STATUS_UV_VCC    = DETAIL_ERR_E_BASE + 4;
    localparam integer STATUS_UV_VS     = DETAIL_ERR_E_BASE + 3;
    localparam integer STATUS_OV_VS     = DETAIL_ERR_E_BASE + 2;
    localparam integer STATUS_UV_VDH    = DETAIL_ERR_E_BASE + 1;
    localparam integer STATUS_OV_VDH    = DETAIL_ERR_E_BASE + 0;
    // 0x46 ERR_SD
    localparam integer STATUS_SD_OT     = DETAIL_ERR_SD_BASE + 7;
    localparam integer STATUS_SD_OV_VS  = DETAIL_ERR_SD_BASE + 6;
    localparam integer STATUS_SD_OV_VDH = DETAIL_ERR_SD_BASE + 5;
    localparam integer STATUS_SD_UV_CB  = DETAIL_ERR_SD_BASE + 4;
    localparam integer STATUS_SD_CLOCK  = DETAIL_ERR_SD_BASE + 3;
    localparam integer STATUS_SD_OV_CP  = DETAIL_ERR_SD_BASE + 2;
    localparam integer STATUS_SD_CP1    = DETAIL_ERR_SD_BASE + 1;
    localparam integer STATUS_SD_DDP    = DETAIL_ERR_SD_BASE + 0;
    // 0x47 ERR_SCD
    localparam integer STATUS_SCD_HS1 = DETAIL_ERR_SCD_BASE + 7;
    localparam integer STATUS_SCD_HS2 = DETAIL_ERR_SCD_BASE + 6;
    localparam integer STATUS_SCD_HS3 = DETAIL_ERR_SCD_BASE + 5;
    localparam integer STATUS_SCD_LS1 = DETAIL_ERR_SCD_BASE + 4;
    localparam integer STATUS_SCD_LS2 = DETAIL_ERR_SCD_BASE + 3;
    localparam integer STATUS_SCD_LS3 = DETAIL_ERR_SCD_BASE + 2;
    // 0x48 ERR_INDIAG
    localparam integer STATUS_IND_HS1 = DETAIL_ERR_INDIAG_BASE + 7;
    localparam integer STATUS_IND_HS2 = DETAIL_ERR_INDIAG_BASE + 6;
    localparam integer STATUS_IND_HS3 = DETAIL_ERR_INDIAG_BASE + 5;
    localparam integer STATUS_IND_LS1 = DETAIL_ERR_INDIAG_BASE + 4;
    localparam integer STATUS_IND_LS2 = DETAIL_ERR_INDIAG_BASE + 3;
    localparam integer STATUS_IND_LS3 = DETAIL_ERR_INDIAG_BASE + 2;
    // 0x49 ERR_OSF uses the PDF-defined reverse phase order.
    localparam integer STATUS_OSF_HS3 = DETAIL_ERR_OSF_BASE + 7;
    localparam integer STATUS_OSF_HS2 = DETAIL_ERR_OSF_BASE + 6;
    localparam integer STATUS_OSF_HS1 = DETAIL_ERR_OSF_BASE + 5;
    localparam integer STATUS_OSF_LS3 = DETAIL_ERR_OSF_BASE + 4;
    localparam integer STATUS_OSF_LS2 = DETAIL_ERR_OSF_BASE + 3;
    localparam integer STATUS_OSF_LS1 = DETAIL_ERR_OSF_BASE + 2;
    // 0x4a ERR_SPICONF
    localparam integer STATUS_CONFIG_INVALID = DETAIL_ERR_SPICONF_BASE + 6;
    localparam integer STATUS_CONFIG_TIMEOUT = DETAIL_ERR_SPICONF_BASE + 5;
    localparam integer STATUS_SPI_ADDR       = DETAIL_ERR_SPICONF_BASE + 4;
    localparam integer STATUS_SPI_CRC        = DETAIL_ERR_SPICONF_BASE + 3;
    localparam integer STATUS_SPI_WD         = DETAIL_ERR_SPICONF_BASE + 2;
    localparam integer STATUS_SPI_TIMEOUT    = DETAIL_ERR_SPICONF_BASE + 1;
    localparam integer STATUS_SPI_FRAME      = DETAIL_ERR_SPICONF_BASE + 0;
    // 0x4b/0x4c CSA
    localparam integer STATUS_OP2_CALIB = DETAIL_ERR_OP_12_BASE + 7;
    localparam integer STATUS_OP2_OV    = DETAIL_ERR_OP_12_BASE + 6;
    localparam integer STATUS_OP2_UV    = DETAIL_ERR_OP_12_BASE + 5;
    localparam integer STATUS_OC_OP2    = DETAIL_ERR_OP_12_BASE + 4;
    localparam integer STATUS_OP1_CALIB = DETAIL_ERR_OP_12_BASE + 3;
    localparam integer STATUS_OP1_OV    = DETAIL_ERR_OP_12_BASE + 2;
    localparam integer STATUS_OP1_UV    = DETAIL_ERR_OP_12_BASE + 1;
    localparam integer STATUS_OC_OP1    = DETAIL_ERR_OP_12_BASE + 0;
    localparam integer STATUS_OP3_CALIB = DETAIL_ERR_OP_3_BASE + 3 ;
    localparam integer STATUS_OP3_OV    = DETAIL_ERR_OP_3_BASE + 2 ;
    localparam integer STATUS_OP3_UV    = DETAIL_ERR_OP_3_BASE + 1 ;
    localparam integer STATUS_OC_OP3    = DETAIL_ERR_OP_3_BASE + 0 ;
    // 0x4d ERR_OUTP
    localparam integer STATUS_OUTP_PFB3 = DETAIL_ERR_OUTP_BASE + 4;
    localparam integer STATUS_OUTP_PFB2 = DETAIL_ERR_OUTP_BASE + 3;
    localparam integer STATUS_OUTP_PFB1 = DETAIL_ERR_OUTP_BASE + 2;
    localparam integer STATUS_OUTP_MISO = DETAIL_ERR_OUTP_BASE + 1;
    localparam integer STATUS_OUTP_ERRN = DETAIL_ERR_OUTP_BASE + 0;

    localparam integer OVER_INT12  = 7;
    localparam integer OVER_EXT    = 6;
    localparam integer OVER_OUTP   = 5;
    localparam integer OVER_INDIAG = 4;
    localparam integer OVER_SD     = 3;
    localparam integer OVER_SCD    = 2;
    localparam integer OVER_OP     = 1;
    localparam integer OVER_OSF    = 0;

    localparam logic [2:0] FAULT_BEHAVIOR_WARNING = 3'b000;
    localparam logic [2:0] FAULT_BEHAVIOR_ERROR   = 3'b001;
    localparam logic [2:0] FAULT_BEHAVIOR_BRAKE   = 3'b010;
    localparam logic [2:0] FAULT_BEHAVIOR_ARE     = 3'b011;
    localparam logic [2:0] FAULT_BEHAVIOR_LE1     = 3'b100;
    localparam logic [2:0] FAULT_BEHAVIOR_LE2     = 3'b101;

    localparam logic [2:0] FAULT_SCOPE_NONE   = 3'b000;
    localparam logic [2:0] FAULT_SCOPE_ALL    = 3'b001;
    localparam logic [2:0] FAULT_SCOPE_HB     = 3'b010;
    localparam logic [2:0] FAULT_SCOPE_HS     = 3'b011;
    localparam logic [2:0] FAULT_SCOPE_LS     = 3'b100;
    localparam logic [2:0] FAULT_SCOPE_ALL_HS = 3'b101;
    localparam logic [2:0] FAULT_SCOPE_ALL_LS = 3'b110;
    // verilator lint_on UNUSEDPARAM

endpackage

`endif
