CREATE TABLE [dbo].[mAgentLossRecoverDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecoveryDate] [date] NOT NULL,
[wDaysLost] [int] NOT NULL CONSTRAINT [DF_mAgentLossRecoverDtl_wDaysLost] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentLossRecoverDtl_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLossRecoverDtl] ADD CONSTRAINT [PK_mAgentLossRecoverDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
