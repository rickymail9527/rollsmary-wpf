CREATE TABLE [dbo].[eCreditTranPreset] (
    [RowID]                 BIGINT          NOT NULL,
    [wCompNo]               INT             NOT NULL,
    [wAgentCodeIn]          VARCHAR (14)    NOT NULL,
    [wCurrCode]             VARCHAR (3)     NOT NULL,
    [wStatus]               CHAR (1)        NOT NULL,
    [wCreditStartDate]      DATE            NOT NULL,
    [wCreditEndDate]        DATE            NOT NULL,
    [wCreditCapitalAmt]     NUMERIC (18, 4) NOT NULL,
    [wURemark]              VARCHAR (20)    NOT NULL,
    [wCreditCapitalAmt_Org] NUMERIC (18, 4) CONSTRAINT [DF_eCreditTranPreset_wCreditCapitalAmt_Org] DEFAULT ((0)) NOT NULL,
    [wURemark_Org]          VARCHAR (20)    CONSTRAINT [DF_eCreditTranPreset_wURemark_Org] DEFAULT ('') NOT NULL,
    [wRemark]               NVARCHAR (1000) NOT NULL,
    [wUpdBy]                BIGINT          NOT NULL,
    [wUpdDt]                DATETIME2 (7)   NOT NULL,
    [wAuthBy]               BIGINT          CONSTRAINT [DF_eCreditTranPreset_wAuthBy] DEFAULT ((0)) NOT NULL,
    [wCreditTranRefRID]     BIGINT          NULL,
    [wCreditPresetEndRID]   BIGINT          NULL
) ON [PRIMARY];






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'P = Pending / A = Active / C = Cancel / D = Done', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditTranPreset', @level2type = N'COLUMN', @level2name = N'wStatus';

