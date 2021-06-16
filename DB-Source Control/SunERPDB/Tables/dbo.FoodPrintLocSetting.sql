CREATE TABLE [dbo].[FoodPrintLocSetting]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[PrintLocationName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FoodPrintLocSetting_PrintLocationName] DEFAULT (''),
[PrintType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PrintLocation] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FoodPrintLocSetting_PrintLocation] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_FoodPrintLocSetting_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_FoodPrintLocSetting_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[FoodPrintLocSetting] ADD CONSTRAINT [PK_FoodPrintLocSetting] PRIMARY KEY CLUSTERED  ([RowID])
GO
