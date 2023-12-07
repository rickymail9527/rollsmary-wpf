CREATE TABLE [dbo].[eBirthdayGift]
(
[RowID] [bigint] NOT NULL,
[wBirthdayRid] [bigint] NOT NULL,
[wGiftReason] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGiftDescription] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBudgetCurrency] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBudgetAmt] [numeric] (18, 4) NULL,
[wCostCurrency] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCostAmt] [numeric] (18, 4) NULL,
[wContactWay] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelNumber] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWhatsappNumber] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWeChatNumber] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWeChatName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSource] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[eBirthdayGift] ADD CONSTRAINT [PK__eBirthda__FFEE74516FA8986F] PRIMARY KEY CLUSTERED ([RowID])
GO
