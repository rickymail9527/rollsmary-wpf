CREATE TABLE [dbo].[MQQueueV3]
(
[MQQueueID] [bigint] NOT NULL IDENTITY(1, 1),
[QueueName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ServiceType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MQQueueV3_ServiceType] DEFAULT (''),
[Durable] [bit] NOT NULL CONSTRAINT [DF_MQQueueV3_Durable] DEFAULT ((1)),
[Exclusive] [bit] NOT NULL CONSTRAINT [DF_MQQueueV3_Exclusive] DEFAULT ((0)),
[AutoDelete] [bit] NOT NULL CONSTRAINT [DF_MQQueueV3_AutoDelete] DEFAULT ((0)),
[Exchange] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BindingKey] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PrefetchCount] [int] NOT NULL CONSTRAINT [DF_MQQueueV3_PrefetchCount] DEFAULT ((0)),
[AutoAck] [bit] NOT NULL CONSTRAINT [DF_MQQueueV3_AutoAck] DEFAULT ((0)),
[RequeueOnFailure] [bit] NOT NULL CONSTRAINT [DF_MQQueueV3_RequeueOnFailure] DEFAULT ((0)),
[RabbitID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MQQueue_RabbitID] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[MQQueueV3] ADD CONSTRAINT [PK_MQQueueV3] PRIMARY KEY CLUSTERED ([MQQueueID])
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_MQQueueV3_01] ON [dbo].[MQQueueV3] ([QueueName])
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_MQQueue_01] ON [dbo].[MQQueueV3] ([RabbitID], [QueueName])
GO
CREATE NONCLUSTERED INDEX [PI_MQQueueV3_ServiceType] ON [dbo].[MQQueueV3] ([ServiceType])
GO
