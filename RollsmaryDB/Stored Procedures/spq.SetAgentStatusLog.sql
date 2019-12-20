SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[SetAgentStatusLog] (
	/*
		版面: MD週期跟進管理
	*/	
	@pXML XML,
	@pMainCompNo INT,
	@pAuthBy BIGINT,
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN			
  DECLARE
	   @sBeginTranCount		INT = 0,
	   @sAgentStatusTableName	VARCHAR(50) = 'mAgentStatusLog',	  
	   @sAgentStatusRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now();  
	   
	    /*--for dbml
		SELECT RowID 
		FROM @sReturnRowID
		return*/ 

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    BEGIN TRY	
		  IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END


	   SELECT
		  wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		  *
	   INTO #sDataSet_SetAgentStatusLog
	   FROM
		  OPENXML(@sDocHandle, 'DataSet/Record', 1)
		  WITH ( RowID			BIGINT,
				 wAgentCodeIn	varchar(14),
				 wCompNo		INT,
				 wCageCodeIn	varchar(14),	
				 wStatus		varchar(1),
				 wStatus_org	varchar(1),
				 wAuthBy		BIGINT,
				 wUpdBy 		BIGINT,
				 wUpdDt			DATETIME2(7),
				 RecordState CHAR
			  );

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetAgentStatusLog))
	   BEGIN
	   EXEC spa.GetRowID @pMainCompNo, @sAgentStatusTableName, @sAgentStatusRowID OUTPUT;	   

	   INSERT INTO mAgentStatusLog (RowID,wAgentCodeIn,wCompNo,wCageCodeIn,wStatus,wStatus_org,wAuthBy,wUpdBy,wUpdDt)
	    SELECT	@sAgentStatusRowID,tmp.wAgentCodeIn,tmp.wCompNo,tmp.wCageCodeIn,tmp.wStatus,tmp.wStatus_org,@pAuthBy,@pUpdBy,@sUpdDt
			 FROM #sDataSet_SetAgentStatusLog tmp
			 WHERE wRowNum = @sLoopStart
				  AND ISNULL(RowID, 0) = 0;

	   END
	    SELECT tmp.RowID AS RowID FROM #sDataSet_SetAgentStatusLog tmp;

		  IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	      END

	 END TRY
	 BEGIN CATCH
	  DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);
		  	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;

	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;
	   	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
	END CATCH;
	
	 EXEC sp_xml_removedocument @sDocHandle;										
			
END



GO
