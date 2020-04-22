SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author: Jay.ACS
-- CREATE date: 2018-10-29
-- Description:     Insert ErrorMsg to EventLog Table
-- =============================================
CREATE PROCEDURE [spa].[WriteErrorLog]
	/*
		select top 100 * from Rollex_Sync.dbo.eErrorLog2 order by wCurDateTime desc
		exec spa.WriteErrorLog 10, 10, N'測試1', N'測試2',0,0
	*/
	@pMainCompNo int,
	@pCompNo int,
	@pSourceApplication VARCHAR(50) = '',
	@pCategory	  VARCHAR(10) = '',
    @pLogCode     VARCHAR(500)='',  -- Name of stored procedure or predefined event code
    @pLogInfo     NVARCHAR(MAX)='', -- User define log message
    @pRtnCode     int = 0 output,
    @pErrMsg nvarchar(2000) = '' Output
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vNow AS DATETIME2
	SET @vNow = SUNERP.[dbo].[fnUTC8Now]();
	SET @pErrMsg = ISNULL(@pErrMsg,'')

	BEGIN TRY
		INSERT INTO
			SUNERP_LOG.dbo.ErrorLog (CrtTimestamp, SourceApplication, MainCompNo, CompNo, Category, LogCode, LogInfo)
		VALUES
			(@vNow, @pSourceApplication, @pMainCompNo, @pCompNo, @pCategory, @pLogCode, @pLogInfo);

		SET @pRtnCode = 0;
	END TRY
	BEGIN CATCH
		SET @pRtnCode = 1;

		SET @pErrMsg = '<ERR PROC: ' + error_procedure() +'>' + CHAR(13) + CHAR(10) 
				+ '<LINE:' + cast(error_line() AS VARCHAR(10)) + '>' + CHAR(13) + CHAR(10) 
				+ '<MSG:' + substring(error_message(), 0, 1500) + '>' + CHAR(13) + CHAR(10) 

		RAISERROR(@pErrMsg, 10, 1) WITH NOWAIT;  -- Write The Error Message in The Windows Application Event Log
	END CATCH;
END


GO
