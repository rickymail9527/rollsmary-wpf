CREATE TABLE [dbo].[eChipIntTmp_Dtl] (
    [RowID]                       INT             IDENTITY (1, 1) NOT NULL,
    [wPeriod]                     CHAR (6)        NULL,
    [wAgentCodeIn]                VARCHAR (14)    NULL,
    [wDate]                       DATE            NULL,
    [wShift1_Open]                NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__17C67F82] DEFAULT ((0)) NULL,
    [wShift1_Close]               NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__18BAA3BB] DEFAULT ((0)) NULL,
    [wShift2_Open]                NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__19AEC7F4] DEFAULT ((0)) NULL,
    [wShift2_Close]               NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1AA2EC2D] DEFAULT ((0)) NULL,
    [wShift3_Open]                NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1B971066] DEFAULT ((0)) NULL,
    [wShift3_Close]               NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1C8B349F] DEFAULT ((0)) NULL,
    [wShift1_Interest]            NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1D7F58D8] DEFAULT ((0)) NULL,
    [wShift2_Interest]            NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1E737D11] DEFAULT ((0)) NULL,
    [wShift3_Interest]            NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__1F67A14A] DEFAULT ((0)) NULL,
    [wShift1_OverDueIOUAmt]       NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__205BC583] DEFAULT ((0)) NULL,
    [wShift2_OverDueIOUAmt]       NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__214FE9BC] DEFAULT ((0)) NULL,
    [wShift3_OverDueIOUAmt]       NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wShif__22440DF5] DEFAULT ((0)) NULL,
    [wShift1_IOUAmt]              NUMERIC (18, 4) CONSTRAINT [DF_eChipIntTmp_Dtl_wShift1_IOUAmt] DEFAULT ((0)) NULL,
    [wShift2_IOUAmt]              NUMERIC (18, 4) CONSTRAINT [DF_eChipIntTmp_Dtl_wShift2_IOUAmt] DEFAULT ((0)) NULL,
    [wShift3_IOUAmt]              NUMERIC (18, 4) CONSTRAINT [DF_eChipIntTmp_Dtl_wShift3_IOUAmt] DEFAULT ((0)) NULL,
    [wTotalInterest]              NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wTota__2338322E] DEFAULT ((0)) NULL,
    [wTotalInterestOverDueDeduct] NUMERIC (18, 4) CONSTRAINT [DF__eChipIntT__wTota__242C5667] DEFAULT ((0)) NULL,
    [wCurrCode]                   VARCHAR (3)     NULL,
    [wFxRate]                     NUMERIC (12, 6) NULL,
    [wUserLineGrp]                NVARCHAR (10)   CONSTRAINT [DF_eChipIntTmp_Dtl_wUserLineGrp] DEFAULT ('') NULL
);








GO
CREATE CLUSTERED INDEX [PI_eChipIntTmp_Dtl01]
    ON [dbo].[eChipIntTmp_Dtl]([wPeriod] ASC, [wAgentCodeIn] ASC, [wDate] ASC) WITH (DATA_COMPRESSION = PAGE);

