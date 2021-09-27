CREATE TABLE [dbo].[eCreditControlContact]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__2F1C8421] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContactPersonRID] [bigint] NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCallNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wContactDate] [date] NOT NULL,
[wIOURefNo] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResponse] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wResp__776D27DB] DEFAULT (''),
[wSolution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wSolu__78614C14] DEFAULT (''),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wRema__7955704D] DEFAULT (''),
[wFollowDateTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wStat__32ED1505] DEFAULT ('A'),
[wIOUOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__33E1393E] DEFAULT ((0)),
[wIOUOverdue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__34D55D77] DEFAULT ((0)),
[wPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wPena__35C981B0] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__36BDA5E9] DEFAULT ([dbo].[fnUTC8Now]()),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wRefN__1F702C3D] DEFAULT (''),
[wAppointmentDate] [date] NULL,
[wSolutionExpDate] [date] NULL,
[wIOUOutstandingF] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__741BB9E4] DEFAULT ((0)),
[wIOUOutstandingY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__750FDE1D] DEFAULT ((0)),
[wSeq] [varchar] (26) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wSeq] DEFAULT ((0)),
[wAppointmentStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wAppo__41D03139] DEFAULT ('NONE'),
[wSolutionExtDay] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wSolu__42C45572] DEFAULT ((0)),
[wResponseStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wResp__531B8423] DEFAULT (''),
[wExpContactDate] [date] NULL,
[wCannotContactDate] [date] NULL,
[wAppointmentDay] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wAppo__52275FEA] DEFAULT ((0)),
[wIsNotice] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsNotice] DEFAULT ('0'),
[wIsSolution] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsSolution] DEFAULT ('0'),
[wIsFailSolution] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsFailSolution] DEFAULT ('0'),
[wIsCreditContract] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsCreditContract] DEFAULT ('0'),
[wIsCashCheckNotice] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsCashCheckNotice] DEFAULT ('0'),
[wIsCheckNotice] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsCheckNotice] DEFAULT ('0'),
[wIsPromissoryNote] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsPromissoryNote] DEFAULT ('0'),
[wIsCheck] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wIsCheck] DEFAULT ('0')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditControlContact] ADD CONSTRAINT [PK__eCreditC__FFEE745108DFC837] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact04] ON [dbo].[eCreditControlContact] ([wAgentCodeIn], [wSeq] DESC) INCLUDE ([wAppointmentDate], [wAppointmentStatus], [wRefNo], [wSolution], [wStatus]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact03] ON [dbo].[eCreditControlContact] ([wSeq]) INCLUDE ([RowID], [wAgentCodeIn]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact01] ON [dbo].[eCreditControlContact] ([wStatus], [wAgentCodeIn]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact02] ON [dbo].[eCreditControlContact] ([wStatus], [wRefNo]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'MEETING/PHONE/DATE', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wType'
GO
