CREATE TABLE [dbo].[eMonthlyInterest]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalTranRid] [bigint] NOT NULL,
[wCustomerRid] [bigint] NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepositDateTime] [datetime2] NOT NULL,
[wInterestDate] [date] NOT NULL,
[wCapitalAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wCapi__4F544989] DEFAULT ((0)),
[wRate] [numeric] (7, 4) NULL,
[wInterestAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wInte__50486DC2] DEFAULT ((0)),
[wTtlPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wTtlP__513C91FB] DEFAULT ((0)),
[wChargePenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wChar__5230B634] DEFAULT ((0)),
[wRealPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wReal__5324DA6D] DEFAULT ((0)),
[wRealInterestAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wReal__5418FEA6] DEFAULT ((0)),
[wConfrimInterestAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wConf__550D22DF] DEFAULT ((0)),
[wConfrimPenalty] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonthlyI__wConf__56014718] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eMonthlyI__wUpdD__56F56B51] DEFAULT ([dbo].[fnUTC8Now]()),
[wPenaltyID] [bigint] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wTtlRolling] [numeric] (22, 4) NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTtlCapitalAmount] [numeric] (18, 4) NULL,
[wPoint] [numeric] (18, 4) NULL,
[wIsPartialPoint] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eMonthlyI__wIsPa__57E98F8A] DEFAULT ('N'),
[wPointID] [bigint] NULL,
[wOrgInterestAmount] [numeric] (18, 4) NULL,
[wConfrimPoint] [numeric] (18, 4) NULL,
[wOrgPoint] [numeric] (18, 4) NULL CONSTRAINT [DF_eMonthlyInterest_wOrgPoint] DEFAULT ((0)),
[wOrgChargePenalty] [numeric] (18, 4) NULL CONSTRAINT [DF_eMonthlyInterest_wOrgChargePenalty] DEFAULT ((0)),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFExpAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wBFExpAmount] DEFAULT ((0)),
[wRealBFExpAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wRealBFExpAmount] DEFAULT ((0)),
[wChargeBFExpAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wOrgBFExpAmount] DEFAULT ((0)),
[wConfrimBFExpAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wConfrimBFExpAmount] DEFAULT ((0)),
[wBFExpCardAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wBFExpCardAmount] DEFAULT ((0)),
[wRealBFExpCardAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wRealBFExpCardAmount] DEFAULT ((0)),
[wChargeBFExpCardAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wOrgBFExpCardAmount] DEFAULT ((0)),
[wConfrimBFExpCardAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyInterest_wConfrimBFExpCardAmount] DEFAULT ((0))
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eMonthlyInterest] ADD CONSTRAINT [eMonthlyInterest_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eMonthlyInterest_01] ON [dbo].[eMonthlyInterest] ([wAgentCodeIn], [wStatus]) ON [OLTP_IFG]
GO
