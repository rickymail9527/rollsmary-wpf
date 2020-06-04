CREATE TABLE [dbo].[eShiftAuth]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthCompNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUserRID] [bigint] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eShiftAut__wUpdD__3747B5CE] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eShiftAuth_wAuthCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eShiftAuth] ADD CONSTRAINT [PK__eShiftAu__FFEE7451312FB51C] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
