SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SqlQueryNotificationStoredProcedure-595d6974-ceff-42bd-bc47-61a551a23708] AS BEGIN BEGIN TRANSACTION; RECEIVE TOP(0) conversation_handle FROM [SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708]; IF (SELECT COUNT(*) FROM [SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708] WHERE message_type_name = 'http://schemas.microsoft.com/SQL/ServiceBroker/DialogTimer') > 0 BEGIN if ((SELECT COUNT(*) FROM sys.services WHERE name = 'SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708') > 0)   DROP SERVICE [SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708]; if (OBJECT_ID('SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708', 'SQ') IS NOT NULL)   DROP QUEUE [SqlQueryNotificationService-595d6974-ceff-42bd-bc47-61a551a23708]; DROP PROCEDURE [SqlQueryNotificationStoredProcedure-595d6974-ceff-42bd-bc47-61a551a23708]; END COMMIT TRANSACTION; END
GO
