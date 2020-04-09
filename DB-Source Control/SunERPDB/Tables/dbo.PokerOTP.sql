CREATE TABLE [dbo].[PokerOTP]
(
[RowID] [bigint] NOT NULL,
[PokerAgentRID] [bigint] NOT NULL,
[OTP] [int] NOT NULL,
[FailCount] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStage] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerOTP_Tel] DEFAULT (''),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerOTP_DialCode] DEFAULT (''),
[Captcha] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerOTP_Captcha] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerOTP] ADD CONSTRAINT [PK_PokerOTP] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
