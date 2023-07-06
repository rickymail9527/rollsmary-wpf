CREATE TABLE [dbo].[AgentChipIntType]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChipIntType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[AgentChipIntType] ADD CONSTRAINT [PK_AgentChipIntType] PRIMARY KEY CLUSTERED ([AgentCodeIn], [YearMth])
GO
