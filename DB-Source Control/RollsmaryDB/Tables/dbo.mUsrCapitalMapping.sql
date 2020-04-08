CREATE TABLE [dbo].[mUsrCapitalMapping]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCapitalTranRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRid] [bigint] NOT NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mUsrCapit__wIsVo__1554272B] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mUsrCapit__wUpdD__16484B64] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mUsrCapitalMapping] ADD CONSTRAINT [PK_mUsrCapitalMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
