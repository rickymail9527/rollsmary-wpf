CREATE TABLE [dbo].[eAgentRelation]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelation] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentRel__wUpdD__3846C6FF] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentRel__wStat__393AEB38] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentRelation] ADD CONSTRAINT [PK__eAgentRe__FFEE74519BB9C80D] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
