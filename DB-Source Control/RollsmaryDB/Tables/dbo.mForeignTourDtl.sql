CREATE TABLE [dbo].[mForeignTourDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTourRID] [bigint] NOT NULL,
[wCustomerRid] [bigint] NULL,
[wCapitalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignT__wCapi__320F9613] DEFAULT ((0)),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mForeignT__wUpdD__15D01CBC] DEFAULT ([dbo].[fnUTC8Now]()),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wCustExtID] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mForeignTourDtl] ADD CONSTRAINT [PK_mForeignTourDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
