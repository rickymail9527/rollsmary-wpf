-- =============================================
-- Author:          ACS
-- Create date: 2011-12-29
-- Description:     Insert ErrorMsg to EventLog Table
-- =============================================
CREATE PROCEDURE [spa].[WriteErrorLog]
    @pLogCode     varchar(50)='',  -- Name of stored procedure or predined event code
    @pLogInfo     nvarchar(4000)='', -- User define log message
    @pRtnCode     int = 0 output,
    @pErrMsg nvarchar(2000) = '' Output
AS
Begin Try
	declare @vRowNo bigint
     -- SET NOCOUNT ON added to prevent extra result sets from
	Set Nocount On;
	set @pRtnCode = 0; 
	-- Insert statements for procedure here
	Set @pErrMsg =     '<ERR PROC: ' + error_procedure() +'>' + char(13) + char(10) 
				+ '<LINE:' + cast(error_line() as varchar(10)) + '>' + char(13) + char(10) 
				+ '<MSG:' + substring(error_message(), 0, 1500) + '>'
	
	--exec dbo.spaGetRowID 10, 'eErrorLog', 1, @vRowNo output

	insert into dbo.SysErrorLog (wCurDateTime, wFormID, wError)
		values (getdate(), @pLogCode, @pErrMsg + char(13) + char(10) + @pLogInfo)
    
	Return 0
     
End Try
Begin Catch
     Set @pRtnCode = -1
     RaisError(@pErrMsg, 10, 1) with Log, NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch