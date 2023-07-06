CREATE TABLE [dbo].[SupremeMQQueue]
(
[MQQueueID] [bigint] NOT NULL IDENTITY(1, 1),
[QueueName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ServiceType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeMQQueue_ServiceType] DEFAULT (''),
[Durable] [bit] NOT NULL CONSTRAINT [DF_SupremeMQQueue_Durable] DEFAULT ((1)),
[Exclusive] [bit] NOT NULL CONSTRAINT [DF_SupremeMQQueue_Exclusive] DEFAULT ((0)),
[AutoDelete] [bit] NOT NULL CONSTRAINT [DF_SupremeMQQueue_AutoDelete] DEFAULT ((0)),
[Exchange] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BindingKey] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PrefetchCount] [int] NOT NULL CONSTRAINT [DF_SupremeMQQueue_PrefetchCount] DEFAULT ((0)),
[AutoAck] [bit] NOT NULL CONSTRAINT [DF_SupremeMQQueue_AutoAck] DEFAULT ((0)),
[RequeueOnFailure] [bit] NOT NULL CONSTRAINT [DF_SupremeMQQueue_RequeueOnFailure] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[SupremeMQQueue] ADD CONSTRAINT [PK_SupremeMQQueue] PRIMARY KEY CLUSTERED ([MQQueueID])
GO
