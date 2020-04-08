SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:          ACS
-- CREATE date: 2011-12-29
-- Description:     Insert ErrorMsg to EventLog Table
-- =============================================
CREATE PROCEDURE [spa].[WriteErrorLog]
	/*
		select top 100 * from Rollex_Sync.dbo.eErrorLog2 order by wCurDateTime desc
		exec spa.WriteErrorLog 10, 10, N'測試1', N'測試2',0,0
	*/
    @pMainCompNo INT ,
    @pCompNo INT ,
    @pLogCode NVARCHAR(50) = '' ,  -- Name of stored procedure or predined event code
    @pLogInfo NVARCHAR(MAX) = '' , -- User define log message
    @pRtnCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(2000) = '' OUTPUT
AS
    DECLARE @sDbName AS VARCHAR(100) ,
        @sSql AS NVARCHAR(MAX)
    
    SELECT  @sDbName = DB_NAME();

    BEGIN TRY
        DECLARE @vRowNo BIGINT
     -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
        SET @pRtnCode = 0; 
	-- Insert statements for procedure here
        SET @pErrMsg = '<ERR PROC: ' + ERROR_PROCEDURE() + '>' + CHAR(13) + CHAR(10) + '<LINE:' + CAST(ERROR_LINE() AS VARCHAR(10)) + '>' + CHAR(13) + CHAR(10) + '<MSG:' + SUBSTRING(ERROR_MESSAGE(), 0, 1500) + '>'
	
        SET @sSql = 'INSERT INTO ' + @sDbName + '_Log.dbo.eErrorLog (wCompNo,wCurDateTime, wFormID, wError) 
    	VALUES (' + --CAST (ISNULL(@pMainCompNo,0) AS VARCHAR(100)) + ', ' +
            CAST(ISNULL(@pCompNo, 0) AS VARCHAR(100)) + ', ' + 'GETDATE(), ' + 'N' + '''' + ISNULL(@pLogCode, '') + ''', ' + 'N' + '''' + REPLACE(ISNULL(@pErrMsg + CHAR(13) + CHAR(10), ''), '''', '''''') + REPLACE(ISNULL(@pLogInfo + CHAR(13) + CHAR(10), ''), '''', '''''') + ''')'
	--PRINT (@sSql)  
        EXECUTE(@sSql)
	--exec dbo.spaGetRowID 10, 'eErrorLog', 1, @vRowNo output
	/*
	insert into dbo.eErrorLog2 (wMainCompNo, wCompNo,wCurDateTime, wFormID, wError)
		values (@pMainCompNo, @pCompNo, getdate(), @pLogCode, isnull(@pErrMsg + char(13) + char(10),'') + @pLogInfo)
    */
        RETURN 0
     
    END TRY
    BEGIN CATCH
        SET @pRtnCode = -1
        RAISERROR(@pErrMsg, 10, 1) WITH NOWAIT;  -- Write The Error Message in The Windows Application Event Log
    END CATCH




GO
