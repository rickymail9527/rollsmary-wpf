CREATE TABLE [test].[zKeep_eIOUPenalty_Correct]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wPenaltyRID] [bigint] NULL,
[wCompNo_Org] [int] NOT NULL,
[wCageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo_New] [int] NOT NULL,
[wCageCodeIn_New] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
