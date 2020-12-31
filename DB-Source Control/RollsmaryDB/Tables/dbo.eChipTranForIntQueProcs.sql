CREATE TABLE [dbo].[eChipTranForIntQueProcs]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNotExistFixRateList] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wErrMsg] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[eChipTranForIntQueProcs] ADD CONSTRAINT [PK_eChipTranForIntQueProcs] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wDate])
GO
