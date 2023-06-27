CREATE TABLE [dbo].[QueryNotificationTargetRabbit]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationTargetRabbit_RecStatus] DEFAULT ('A'),
[QueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RabbitID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationTargetRabbit_RabbitID] DEFAULT (''),
[Exchange] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationTargetRabbit_Exchange] DEFAULT (''),
[RoutingKey] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationTargetRabbit_RoutingKey] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[QueryNotificationTargetRabbit] ADD CONSTRAINT [PK_QueryNotificationTargetRabbit] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_QueryNotificationTargetRabbit_QueryName_RabbitID] ON [dbo].[QueryNotificationTargetRabbit] ([QueryName], [RabbitID]) WHERE ([RecStatus]='A')
GO
ALTER TABLE [dbo].[QueryNotificationTargetRabbit] ADD CONSTRAINT [FK_QueryNotificationTargetRabbit_QueryNotification] FOREIGN KEY ([QueryName]) REFERENCES [dbo].[QueryNotificationV3] ([QueryName]) ON DELETE CASCADE ON UPDATE CASCADE
GO
