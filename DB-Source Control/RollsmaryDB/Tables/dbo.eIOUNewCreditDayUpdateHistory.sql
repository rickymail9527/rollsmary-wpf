CREATE TABLE [dbo].[eIOUNewCreditDayUpdateHistory]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[wCustomerCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wCustomerIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wCustomerIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutDateTime] [datetime2] NOT NULL,
[wIOURefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefTable] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefRid] [bigint] NOT NULL,
[wPendingAmount] [numeric] (18, 4) NOT NULL,
[wOrgCreditDay] [int] NOT NULL,
[wNewCreditDay] [int] NOT NULL,
[wIsUpdate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUNewCreditDayUpdateHistory_wIsUpdate] DEFAULT ('Y'),
[wIsCertification] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUNewCreditDayUpdateHistory_wIsCertification] DEFAULT ('N'),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eIOUNewCreditDayUpdateHistory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eIOUNewCreditDayUpdateHistory_wUpdBy] DEFAULT ((1000000000))
)
GO
ALTER TABLE [dbo].[eIOUNewCreditDayUpdateHistory] ADD CONSTRAINT [PK_eIOUNewCreditDayUpdateHistory] PRIMARY KEY CLUSTERED ([RowID])
GO
