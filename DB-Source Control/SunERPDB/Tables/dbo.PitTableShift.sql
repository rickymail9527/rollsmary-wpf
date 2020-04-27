CREATE TABLE [dbo].[PitTableShift]
(
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitShift_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_CageCodeIn] DEFAULT (''),
[PitDate] [date] NOT NULL CONSTRAINT [DF_PitShift_Date] DEFAULT ([dbo].[fnUTC8Now]()),
[TableRID] [bigint] NOT NULL CONSTRAINT [DF_PitShift_TableRID] DEFAULT ((0)),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_Year] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitShift_Month] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[StartDT] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_StartDT] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTableShift_EndDT] DEFAULT ('2099-12-31 00:00:00'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitShift_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitShift_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PitTableShift] ADD CONSTRAINT [PK_PitTableShift] PRIMARY KEY CLUSTERED  ([CompNo], [CageCodeIn], [PitDate], [TableRID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [PitTableShift_idx01] ON [dbo].[PitTableShift] ([CompNo], [CageCodeIn], [PitDate], [TableRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
