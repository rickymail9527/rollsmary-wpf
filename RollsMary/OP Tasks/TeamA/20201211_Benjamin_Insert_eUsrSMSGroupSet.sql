/*------------------------------------------------------------------------------------------------------------------------
	Purpose : 
		Clone a set of records of 'SMS_GRP_STORE' to new Grp 'SMS_GRP_MTHINT'
----------------------------------------------------------------------------------------------------------------------------*/
BEGIN	
DECLARE 
	@sBeginTranCount INT = 0,
	@sRecCount INT = 0,
	@sStartRID BIGINT,
	@sRowID BIGINT,
	@sNow DATETIME2 = dbo.fnUTC8Now(),

	@sRuningIndex INT = 1,
	@pErrCode INT = 0,
	@pErrMsg	NVARCHAR(200),

	@pMainCompNo INT = 10,
	@sThisTableName	VARCHAR(50) = 'eUsrSMSGroupSet'

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
    DROP TABLE #sDataSet;

    SET @sBeginTranCount = @@trancount;

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY usgs.RowID), 
		usgs.wAgentCodeIn,
		usgs.wCustomerRid,
		usgs.wOutputType,
		wStatus = CASE WHEN usgs.wOutputType IN ('SMS_UO', 'APP_UO') THEN usgs.wStatus ELSE 'T' END,
		ma.wCompNo
	INTO #sDataSet
	FROM dbo.eUsrSMSGroupSet usgs INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = usgs.wAgentCodeIn
	WHERE usgs.wSMSGrp ='SMS_GRP_STORE' 
		AND NOT EXISTS (SELECT 1 FROM dbo.eUsrSMSGroupSet usgs2 WHERE usgs2.wSMSGrp ='SMS_GRP_MTHINT' 
				AND usgs2.wAgentCodeIn=usgs.wAgentCodeIn AND usgs2.wOutputType=usgs.wOutputType
		)

	--SELECT * FROM #sDataSet


	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
        SELECT @sRecCount = COUNT(1) FROM #sDataSet;

        EXEC spa.GetRowID_MutV2
                @pCompNo = 99,
                @pTableName = @sThisTableName, -- varchar(50)
                @pRecNum = @sRecCount,        -- bigint
                @pReturnRID = @sRowID OUTPUT; -- bigint
        
		SET @sStartRID = @sRowID - (@sRecCount)

		/* INSERT */
		INSERT INTO dbo.eUsrSMSGroupSet
		(
			RowID,
			wSMSGrp,
			wAgentCodeIn,
			wCustomerRid,
			wOutputType,
			wStatus,
			wUpdBy,
			wUpdDt
		)
        SELECT 
			RowID = @sStartRID + ds.wRowNum,
			'SMS_GRP_MTHINT',
			wAgentCodeIn,
			wCustomerRid,
			wOutputType,
			wStatus,
			0,
			@sNow
        FROM #sDataSet ds

		-- Return RowID affected
		SELECT RecordAffected = @sRecCount
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
			
	END TRY

	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH


	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
    DROP TABLE #sDataSet;

END

