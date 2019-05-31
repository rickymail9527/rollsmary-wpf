SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[WriteSysRetryProcess]
	/*
		版面:場面管理-->右邊List離場-->Popup點擊離場， 轉碼管理-->新增轉碼記錄，
		     帳房轉碼-->保存
	    備註：上面這些RollsMary call RollsMary_Operate出現問題后不影響當前操作，
		     寫入eSysRetryProcess,再Retry
		
	*/
	@pCompNo		INT,
   	@pProcessName 	VARCHAR(50), 
	@pState 		VARCHAR(10),
	@pTranNo 		VARCHAR(14),
	@pRefNo	        VARCHAR(200),
    @pQueryStr 		NVARCHAR(MAX), 
    @pPostData 		NVARCHAR(MAX), 
    @pResponse 		NVARCHAR(MAX), 
    @pFailCnt 		INT, 
    @pStatus 		CHAR(1),
    @pRtnCode		INT = 0 OUTPUT,
    @pErrMsg	    NVARCHAR(2000) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sDbName AS 		VARCHAR(100),
	    @sSql AS			NVARCHAR(MAX),
    	@sTableName AS		VARCHAR(100) = 'eSysRetryProcess',
		@sType AS VARCHAR(20)

	--RollsMary.SysRetryProcess https://redmine.acsdev.net/issues/23378
	IF @pProcessName LIKE 'RollsMary_to_OP%'
		SET @sType='RollsMary_to_OP'
	ELSE IF @pProcessName LIKE 'OP_to_RollsMary%'
		SET @sType='OP_to_RollsMary'
	ELSE
		SET @sType = 'OTHER'
    
    SELECT @sDbName = DB_NAME();
	SET @pCompNo = (CASE WHEN @pCompNo = -1 THEN 95 ELSE @pCompNo END)

	IF (@pStatus = 'C') BEGIN
    	SELECT @sTableName = 'eSysRetryProcessDone';

		 SET @sSql = 
   			'INSERT INTO ' + @sDbName + '.dbo.' + @sTableName + ' (wCurDateTime, wType, wProcessName, wState, wTranNo, wRefNo, wQueryStr, wPostData, wResponse, wFailCnt, wStatus, wUpdDt) 
	   		VALUES (' + 
				'SYSDATETIME(), ' + 
				'''' + REPLACE(ISNULL(@sType,''), '''', '''''') + ''', ' + 
   	    	    'N''' + REPLACE(ISNULL(@pProcessName,''), '''', '''''') + ''', ' +
				'''' + REPLACE(ISNULL(@pState,''), '''', '''''') + ''', ' + 
				'''' + REPLACE(ISNULL(@pTranNo,''), '''', '''''') + ''', ' + 
				'''' + REPLACE(ISNULL(@pRefNo,''), '''', '''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pQueryStr,''),'''','''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pPostData,''),'''','''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pResponse,''),'''','''''') + ''', ' + 
	           	CAST (ISNULL(@pFailCnt,0) AS VARCHAR(100)) + ', ' +
				'''' + REPLACE(ISNULL(@pStatus,''), '''', '''''') + ''', ' + 
	            'SYSDATETIME())'
         --PRINT @sSql;
    END	
    ELSE BEGIN
   		DECLARE @sRowID AS			BIGINT;

	    SET @sTableName = 'eSysRetryProcess';
        EXEC spa.GetRowID @pCompNo, @sTableName, @sRowID OUTPUT
    	SET @sSql = 
   			'INSERT INTO ' + @sDbName + '.dbo.' + @sTableName + ' (RowID, wCurDateTime, wType, wProcessName, wState, wTranNo, wRefNo, wQueryStr, wPostData, wResponse, wFailCnt, wStatus, wUpdDt) 
	   		VALUES (' + 
    	    	CAST (@sRowID AS VARCHAR(100)) + ', ' +
   	    	    'SYSDATETIME(), ' + 
				'''' + REPLACE(ISNULL(@sType,''), '''', '''''') + ''', ' + 
   	    	    'N''' + REPLACE(ISNULL(@pProcessName,''), '''', '''''') + ''', ' +
				'''' + REPLACE(ISNULL(@pState,''), '''', '''''') + ''', ' + 
				'''' + REPLACE(ISNULL(@pTranNo,''), '''', '''''') + ''', ' + 
				'''' + REPLACE(ISNULL(@pRefNo,''), '''', '''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pQueryStr,''),'''','''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pPostData,''),'''','''''') + ''', ' + 
				'N''' + REPLACE(ISNULL(@pResponse,''),'''','''''') + ''', ' + 
	           	CAST (ISNULL(@pFailCnt,0) AS VARCHAR(100)) + ', ' +
				'''' + REPLACE(ISNULL(@pStatus,''), '''', '''''') + ''', ' + 
	            'SYSDATETIME())'
        --PRINT @sSql;

    END
	SET @pRtnCode = 0; 	
	BEGIN TRY
    	--EXEC spaGetRowID @pCompNo, 'eApiLog', 1, @sRowID OUTPUT
	    --PRINT CAST(@sRowID AS varchar(100))
		-----------------------------------------------------------------------------------------------------------	
		-- Insert statements for procedure here   

		--PRINT (@sSql)  
	    EXECUTE(@sSql)
		RETURN ISNULL(@@IDENTITY,0)
End Try
Begin Catch
     Set @pRtnCode = -1
     RaisError(@pErrMsg, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
	 /*
	 SELECT
			ERROR_NUMBER() AS ErrorNumber,
			ERROR_SEVERITY() AS ErrorSeverity,
			ERROR_STATE() AS ErrorState,
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_LINE() AS ErrorLine,
			ERROR_MESSAGE() AS ErrorMessage
	*/
End Catch
ExitWrite:
END
GO
