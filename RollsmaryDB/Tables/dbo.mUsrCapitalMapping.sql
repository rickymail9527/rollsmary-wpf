CREATE TABLE [dbo].[mUsrCapitalMapping]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCapitalTranRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRid] [bigint] NOT NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mUsrCapitalMapping_wIsVoid] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mUsrCapitalMapping_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mUsrCapitalMapping] ADD CONSTRAINT [PK_mUsrCapitalMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'wRefNo', 'SCHEMA', N'dbo', 'TABLE', N'mUsrCapitalMapping', 'COLUMN', N'wCapitalTranRefNo'
GO
