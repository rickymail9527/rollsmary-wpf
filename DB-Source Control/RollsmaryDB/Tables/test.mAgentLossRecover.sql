CREATE TABLE [test].[mAgentLossRecover]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[w90DaysLost] [int] NOT NULL,
[w180DaysLost] [int] NOT NULL,
[wRecovery] [int] NOT NULL,
[wLastRollDate] [date] NULL,
[wDaysPassAfterLastRoll] [int] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentLossRecover_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[mAgentLossRecover] ADD CONSTRAINT [PK_mAgentLossRecover] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO
