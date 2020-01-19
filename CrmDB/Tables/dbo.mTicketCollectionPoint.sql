CREATE TABLE [dbo].[mTicketCollectionPoint]
(
[RowID] [bigint] NOT NULL,
[wCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsFerryTic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsAirTic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsCheckInService] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsShowTic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTicketCollectionPoint_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsVisa] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTicketCo__wIsVi__7A9D0393] DEFAULT ('N'),
[wAddress] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mTicketCollectionPoint] ADD CONSTRAINT [PK_mTicketCollectionPoint] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
