CREATE TABLE [dbo].[eTrainOperation]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingDateTime] [datetime2] NOT NULL,
[wOnDateTime] [datetime2] NULL,
[wOffDateTime] [datetime2] NULL,
[wCarNum] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustNameLst] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustCount] [int] NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreateDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTrainOperation] ADD CONSTRAINT [PK_eTrainOperation] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
