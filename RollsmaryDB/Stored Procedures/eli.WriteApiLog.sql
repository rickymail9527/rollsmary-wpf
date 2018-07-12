SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [eli].[WriteApiLog]
	/*
		select top 100 * from Rollex_Sync.dbo.eApiLog order by wCurDateTime desc
		exec eli.WriteApiLog 10, 'test',N'測試1',N'測試2','O',N'測試3',0,'','O', 0, ''
	*/
	@pCompNo		INT,
   	@pApiName 		NVARCHAR(50), 
    @pQueryStr 		NVARCHAR(MAX), 
    @pPostData 		NVARCHAR(MAX), 
    @pTranType 		VARCHAR(1),    
    @pResponse 		NVARCHAR(MAX), 
    @pFailCnt 		INT, 
    @pReferRID 		BIGINT, 
    @pStatus 		VARCHAR(1),
    @pRtnCode int = 0 output,
    @pErrMsg nvarchar(2000) = '' Output
AS
BEGIN
--- SET NOCOUNT ON added to prevent extra result sets from
Set Nocount On;

DECLARE
	@sDbName AS 		NVARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
SELECT @sDbName = db_name();
SET @pRtnCode = 0; 	
DECLARE @sRowID AS			BIGINT;
Begin Try
    exec spaGetRowID @pCompNo, 'eApiLog', 1, @sRowID output
    --PRINT CAST(@sRowID AS varchar(100))
	-----------------------------------------------------------------------------------------------------------	
	-- Insert statements for procedure here   
    SET @sSql = 
   		'INSERT INTO ' + @sDbName + '_Sync.dbo.eApiLog (RowID, wApiName, wCurDateTime, wFailCnt, wPostData, wQueryStr, wReferRID, wResponse, wSrc, wStatus, wTranType, wUpdDt) 
   		VALUES (' + 
        	CAST (@sRowID AS VARCHAR(100)) + ', ' +
   	        'N'+'''' + ISNULL(@pApiName,'') + ''', ' +
       	    'GETDATE(), ' + 
           	CAST (ISNULL(@pFailCnt,0) AS VARCHAR(100)) + ', ' +
            'N'+'''' + REPLACE(ISNULL(@pPostData,''),'''','''''') + ''', ' + 
            'N'+'''' + REPLACE(ISNULL(@pQueryStr,''),'''','''''') + ''', ' + 
            CAST (ISNULL(@pReferRID,0) AS VARCHAR(100)) + ', ' +
  	        'N'+'''' + REPLACE(ISNULL(@pResponse,''),'''','''''') + ''', ' + 
       	    '''' + REPLACE('ELI','''','''''') + ''', ' + 
           	'''' + ISNULL(@pStatus,'') + ''', ' + 
            '''' + ISNULL(@pTranType,'') + ''', ' + 
            'GETDATE())'
	--PRINT (@sSql)  
    EXECUTE(@sSql)

	SET @pErrMsg = 'OK'
	Return ISNULL(@@IDENTITY,0)
End Try
Begin Catch
     Set @pRtnCode = -1
	 --Print('Err:' + ERROR_MESSAGE())
	 set @pErrMsg = error_message()
     RaisError(@pErrMsg, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch
END



GO
