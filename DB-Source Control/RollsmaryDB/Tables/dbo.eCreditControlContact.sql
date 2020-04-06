CREATE TABLE [dbo].[eCreditControlContact]
(
[RowID] [bigint] NOT NULL,
[wSeq] [varchar] (26) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlContact_wSeq] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__7584DF69] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContactPersonRID] [bigint] NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wRefN__767903A2] DEFAULT (''),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCallNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wContactDate] [date] NOT NULL,
[wIOURefNo] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResponse] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wResp__776D27DB] DEFAULT (''),
[wSolution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wSolu__78614C14] DEFAULT (''),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wRema__7955704D] DEFAULT (''),
[wFollowDateTime] [datetime2] NULL,
[wAppointmentDate] [date] NULL,
[wSolutionExpDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wStat__7A499486] DEFAULT ('A'),
[wIOUOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__7B3DB8BF] DEFAULT ((0)),
[wIOUOutstandingF] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__7C31DCF8] DEFAULT ((0)),
[wIOUOutstandingY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__7D260131] DEFAULT ((0)),
[wIOUOverdue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wIOUO__7E1A256A] DEFAULT ((0)),
[wPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditCo__wPena__7F0E49A3] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__00026DDC] DEFAULT ([dbo].[fnUTC8Now]()),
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
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlContact] ADD CONSTRAINT [PK__eCreditC__FFEE745101375642] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact04] ON [dbo].[eCreditControlContact] ([wAgentCodeIn], [wSeq] DESC) INCLUDE ([wAppointmentDate], [wAppointmentStatus], [wRefNo], [wSolution], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact03] ON [dbo].[eCreditControlContact] ([wSeq]) INCLUDE ([RowID], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact01] ON [dbo].[eCreditControlContact] ([wStatus], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact02] ON [dbo].[eCreditControlContact] ([wStatus], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'NONE 未安排
SUGGEST 建議
INPROGRESS 安排中
FAIL 失敗
SUCCESS 已安排', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wAppointmentStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'延期天數', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wSolutionExtDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'MEETING/PHONE/DATE', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlContact', 'COLUMN', N'wType'
GO
