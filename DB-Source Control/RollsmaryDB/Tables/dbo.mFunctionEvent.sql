CREATE TABLE [dbo].[mFunctionEvent]
(
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckField] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOperator] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFunctionEvent] ADD CONSTRAINT [PK_mFunctionEvent] PRIMARY KEY CLUSTERED  ([wFunctionCd], [wActionType], [wCheckField], [wValue], [wEventType]) ON [OLTP_DFG]
GO
