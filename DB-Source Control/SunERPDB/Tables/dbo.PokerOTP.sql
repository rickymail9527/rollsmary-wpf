CREATE TABLE [dbo].[PokerOTP]
(
[RowID] [bigint] NOT NULL,
[PokerAgentRID] [bigint] NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerOTP_DialCode] DEFAULT (''),
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_PokerOTP_Tel] DEFAULT (''),
[OTP] [int] NOT NULL,
[FailCount] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStage] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[Captcha] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerOTP_Captcha] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[PokerOTP] ADD CONSTRAINT [PK_PokerOTP] PRIMARY KEY CLUSTERED ([RowID])
GO
