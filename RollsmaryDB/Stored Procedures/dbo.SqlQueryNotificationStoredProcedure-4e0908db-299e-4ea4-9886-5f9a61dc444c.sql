SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SqlQueryNotificationStoredProcedure-4e0908db-299e-4ea4-9886-5f9a61dc444c] AS BEGIN BEGIN TRANSACTION; RECEIVE TOP(0) conversation_handle FROM [SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c]; IF (SELECT COUNT(*) FROM [SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c] WHERE message_type_name = 'http://schemas.microsoft.com/SQL/ServiceBroker/DialogTimer') > 0 BEGIN if ((SELECT COUNT(*) FROM sys.services WHERE name = 'SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c') > 0)   DROP SERVICE [SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c]; if (OBJECT_ID('SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c', 'SQ') IS NOT NULL)   DROP QUEUE [SqlQueryNotificationService-4e0908db-299e-4ea4-9886-5f9a61dc444c]; DROP PROCEDURE [SqlQueryNotificationStoredProcedure-4e0908db-299e-4ea4-9886-5f9a61dc444c]; END COMMIT TRANSACTION; END
GO
