CREATE TABLE [dbo].[mAgentAssistance]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBdGroup] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPriResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wSecResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSecResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wMarketResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMarketResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wOverseaResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseaResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wSenseResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSenseResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wMainResponseStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMainResponseTel] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wUpdBy] [int] NOT NULL,
[wUpdDt] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[mAgentAssistance] ADD CONSTRAINT [PK_mAgentAssistance] PRIMARY KEY CLUSTERED ([wAgentCodeIn])
GO
