CREATE TABLE [test].[TelebetRollTran_WrongData]
(
[RowID] [bigint] NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_TelebetRollTran_WrongData_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetRollTran_WrongData_CageCodeIn] DEFAULT (''),
[PitDate] [date] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[TelebetRollTran_WrongData] ADD CONSTRAINT [PK_TelebetRollTran_WrongData] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
