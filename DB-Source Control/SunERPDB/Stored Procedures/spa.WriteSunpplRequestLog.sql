SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteSunpplRequestLog]
	@pUsrRid		BIGINT = 0,
	@pOperateName	VARCHAR(200) = '',
    @pParams		NVARCHAR(MAX)='', 
	@pIp			VARCHAR(200) = ''

-- Example call:
-- EXEC [spa].[WriteRequestLog] 'TEST','TEST',1,'REQUEST','TEST','TEST','TEST', 0, 0, '00:00:00', 'TRACEID','IP', '2018-01-01 11:12:13.398764';
AS
Set Nocount On;

DECLARE
	@vNow		AS		DATETIME2,
	@sErrMsg	AS		NVARCHAR(MAX)
	    
SET @vNow = dbo.fnUTC8Now();
SET @pParams = LTRIM(RTRIM(@pParams));

Begin TRY
	
	INSERT INTO SUNERP_Log.dbo.SunpplEnquiryLog
	(
	    UsrRid,
	    wCurDateTime,
	    wOperateName,
	    wParams,
	    wIP
	)
	VALUES
	(   ISNULL(@pUsrRid,0),
	    @vNow, 
		@pOperateName,
	    @pParams,           
	    ISNULL(@pIp,'')       
	    )
   
	
	RETURN 0
     
End Try
Begin CATCH

	Set @sErrMsg =     '<ERR PROC: ' + error_procedure() +'>' + char(13) + char(10) 
				+ '<LINE:' + cast(error_line() as varchar(10)) + '>' + char(13) + char(10) 
				+ '<MSG:' + substring(error_message(), 0, 1500) + '>'

	PRINT @sErrMsg

     RaisError(@sErrMsg, 10, 1) With NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch





GO
