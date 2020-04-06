CREATE TABLE [dbo].[eCreditControlAppointment]
(
[RowID] [bigint] NOT NULL,
[wSeq] [varchar] (26) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wAppointmentContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlAppointment] ADD CONSTRAINT [PK_eCreditControlAppointment] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditAppointment01] ON [dbo].[eCreditControlAppointment] ([wSeq], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
