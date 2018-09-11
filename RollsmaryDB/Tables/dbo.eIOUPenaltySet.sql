CREATE TABLE [dbo].[eIOUPenaltySet]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eIOUPenal__wCurD__677F4227] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn_Group] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn_Share] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditDay_Share] [int] NULL CONSTRAINT [DF_eIOUPenaltySet_wCreditDay_Share] DEFAULT ((0)),
[wPenaltyRate_Share] [numeric] (18, 4) NULL CONSTRAINT [DF_eIOUPenaltySet_wPenaltyRate_Share] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditDay] [int] NULL CONSTRAINT [DF_eIOUPenaltySet_wCreditDay_Down] DEFAULT ((0)),
[wPenaltyRate] [numeric] (18, 4) NULL CONSTRAINT [DF_eIOUPenaltySet_wPenaltyRate_Down] DEFAULT ((0)),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eIOUPenal__wUpdD__68736660] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUPenaltySet_wCurrCode] DEFAULT (''),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUPenaltySet_wRollSource] DEFAULT ('')
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eIOUPenaltySet] ADD CONSTRAINT [PK__eIOUPenaltySet] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
