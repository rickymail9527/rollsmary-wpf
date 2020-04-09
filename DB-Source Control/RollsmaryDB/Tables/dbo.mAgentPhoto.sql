CREATE TABLE [dbo].[mAgentPhoto]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentPho__wComp__1DD1FC8E] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentPho__wCage__1EC620C7] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentPho__wAgen__1FBA4500] DEFAULT (''),
[wPhoto] [varbinary] (max) NULL,
[wIDCopy] [varbinary] (max) NULL,
[wPassport] [varbinary] (max) NULL,
[wAppForm] [varbinary] (max) NULL,
[wSignature] [varbinary] (max) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentPho__wUpdD__20AE6939] DEFAULT ([dbo].[fnUTC8Now]()),
[wPhotoDt] [datetime2] NULL,
[wIDCopyDt] [datetime2] NULL,
[wPassportDt] [datetime2] NULL,
[wAppFormDt] [datetime2] NULL,
[wSignatureDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentPhoto] ADD CONSTRAINT [PK__mAgentPhoto__3864608B] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
