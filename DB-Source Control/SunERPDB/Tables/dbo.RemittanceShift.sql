CREATE TABLE [dbo].[RemittanceShift]
(
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RemittanceDate] [date] NOT NULL,
[RemittanceYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RemittanceMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[StartDT] [datetime2] NOT NULL,
[EndDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[AuthBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[RemittanceShift] ADD CONSTRAINT [PK_RemittanceShift] PRIMARY KEY CLUSTERED  ([CageCodeIn], [RemittanceDate] DESC) ON [OLTP_DFG]
GO
