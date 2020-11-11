CREATE TABLE [dbo].[mAgentAssistance]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBdGroup] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSecResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSecResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMarketResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMarketResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseaResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseaResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSenseResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSenseResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMainResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMainResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [int] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentAss__wUpdD__392FFE40] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentAssistance] ADD CONSTRAINT [PK_mAgentAssistance] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO
