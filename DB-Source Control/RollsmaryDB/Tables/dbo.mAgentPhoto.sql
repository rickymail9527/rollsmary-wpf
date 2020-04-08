CREATE TABLE [dbo].[mAgentPhoto]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentPho__wComp__395884C4] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentPho__wCage__3A4CA8FD] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentPho__wAgen__3B40CD36] DEFAULT (''),
[wPhoto] [varbinary] (max) NULL,
[wIDCopy] [varbinary] (max) NULL,
[wPassport] [varbinary] (max) NULL,
[wAppForm] [varbinary] (max) NULL,
[wSignature] [varbinary] (max) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentPho__wUpdD__1AC9DC03] DEFAULT ([dbo].[fnUTC8Now]()),
[wPhotoDt] [datetime2] NULL,
[wIDCopyDt] [datetime2] NULL,
[wPassportDt] [datetime2] NULL,
[wAppFormDt] [datetime2] NULL,
[wSignatureDt] [datetime2] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentPhoto] ADD CONSTRAINT [PK__mAgentPhoto__3864608B] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
