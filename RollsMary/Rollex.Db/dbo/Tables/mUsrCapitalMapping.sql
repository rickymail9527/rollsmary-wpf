CREATE TABLE [dbo].[mUsrCapitalMapping] (
    [RowID]             BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCapitalTranRefNo] VARCHAR (15)  NOT NULL,
    [wUsrRid]           BIGINT        NOT NULL,
    [wIsVoid]           CHAR (1)      CONSTRAINT [DF_mUsrCapitalMapping_wIsVoid] DEFAULT ('N') NOT NULL,
    [wUpdBy]            BIGINT        NOT NULL,
    [wUpdDt]            DATETIME2 (7) CONSTRAINT [DF_mUsrCapitalMapping_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mUsrCapitalMapping] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'wRefNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mUsrCapitalMapping', @level2type = N'COLUMN', @level2name = N'wCapitalTranRefNo';

