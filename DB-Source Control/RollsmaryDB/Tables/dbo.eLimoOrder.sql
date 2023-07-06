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
[wUpdBy] [bigint] NOT NULL,
[wTripNo] [int] NOT NULL CONSTRAINT [DF_eLimoOrder_wTripNo] DEFAULT ('0'),
[wManualTripNo] [int] NOT NULL CONSTRAINT [DF_eLimoOrder_wManualTripNo] DEFAULT ('0')
)
GO
ALTER TABLE [dbo].[eLimoOrder] ADD CONSTRAINT [PK_eLimoOrder] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eLimoOrder_02] ON [dbo].[eLimoOrder] ([wAgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [PI_eLimoOrder_01] ON [dbo].[eLimoOrder] ([wServiceTime], [wStatus]) INCLUDE ([RowID], [wAgentCodeIn])
GO
