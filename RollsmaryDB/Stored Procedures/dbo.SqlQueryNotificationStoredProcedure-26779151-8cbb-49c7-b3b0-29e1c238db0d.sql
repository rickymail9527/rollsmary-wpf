SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SqlQueryNotificationStoredProcedure-26779151-8cbb-49c7-b3b0-29e1c238db0d] AS BEGIN BEGIN TRANSACTION; RECEIVE TOP(0) conversation_handle FROM [SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d]; IF (SELECT COUNT(*) FROM [SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d] WHERE message_type_name = 'http://schemas.microsoft.com/SQL/ServiceBroker/DialogTimer') > 0 BEGIN if ((SELECT COUNT(*) FROM sys.services WHERE name = 'SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d') > 0)   DROP SERVICE [SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d]; if (OBJECT_ID('SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d', 'SQ') IS NOT NULL)   DROP QUEUE [SqlQueryNotificationService-26779151-8cbb-49c7-b3b0-29e1c238db0d]; DROP PROCEDURE [SqlQueryNotificationStoredProcedure-26779151-8cbb-49c7-b3b0-29e1c238db0d]; END COMMIT TRANSACTION; END
GO
