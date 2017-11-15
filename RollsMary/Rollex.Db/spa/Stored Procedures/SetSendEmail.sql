	/****31- mBank ****/
	 CREATE PROCEDURE [spa].[SetSendEmail]
	(
	    @sRecipients		    varchar(200),
	    @sSubject				nvarchar(255),
	    @sMessage				nvarchar(max)
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		
		EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
		@Subject = @sSubject,
		@body = @sMessage,
		@body_format = 'TEXT';

	END