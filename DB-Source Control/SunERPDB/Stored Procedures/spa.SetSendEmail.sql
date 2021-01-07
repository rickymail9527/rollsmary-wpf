SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

		SET FMTONLY OFF;
		
		EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
		@Subject = @sSubject,
		@body = @sMessage,
		@body_format = 'TEXT';

	END

GO
