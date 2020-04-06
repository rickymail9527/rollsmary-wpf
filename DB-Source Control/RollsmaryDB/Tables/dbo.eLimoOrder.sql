CREATE TABLE [dbo].[eLimoOrder]
(
[RowID] [bigint] NOT NULL,
[wOrderID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wServiceTime] [datetime2] NOT NULL,
[wStartDate] [datetime2] NULL,
[wEndDate] [datetime2] NULL,
[wPlateNo] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDomainCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPassengerLst] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNumPassengers] [int] NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreateDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eLimoOrder] ADD CONSTRAINT [PK_eLimoOrder] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eLimoOrder_02] ON [dbo].[eLimoOrder] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eLimoOrder_01] ON [dbo].[eLimoOrder] ([wServiceTime], [wStatus]) INCLUDE ([RowID], [wAgentCodeIn]) ON [OLTP_IFG]
GO
