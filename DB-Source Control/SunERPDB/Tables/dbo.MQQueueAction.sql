CREATE TABLE [dbo].[MQQueueAction]
(
[MQQueueID] [bigint] NOT NULL,
[ActionControllerClassName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MQQueueAction_ActionControllerClassName] DEFAULT (''),
[ActionControllerMethodName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MQQueueAction_ActionControllerMethodName] DEFAULT (''),
[ServerUrl] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MQQueueAction_ServerUrl] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[MQQueueAction] ADD CONSTRAINT [PK_MQQueueAction] PRIMARY KEY CLUSTERED ([MQQueueID])
GO
ALTER TABLE [dbo].[MQQueueAction] ADD CONSTRAINT [FK_MQQueueAction_MQQueue] FOREIGN KEY ([MQQueueID]) REFERENCES [dbo].[MQQueueV3] ([MQQueueID])
GO
