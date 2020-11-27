SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetIVR]
(
	/*
		版面: API, 重設交易認證密碼/修改交易認證密碼
		Remark: 參考[RollsMary].[apiSet].[SUN_SetIVR]

		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[Finance_SetProcessAppsLoginInfoDtl] 
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46"
		}',
		N'{
			"LicenseKey":"cc944270-fa49-404b-b602-1473f6e117dd",
			"RequestId":99000000010244,
			"AgentCodeIn":"1000031235",
			"IVR_Old":"EKJwEST4CvUwVKLBD35YjQ==",
			"IVR_New":"EKJwEST4CvUwVKLBD35YjQ==",
			"IVR_Confirm":"EKJwEST4CvUwVKLBD35YjQ=="
		}',0,@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/	
	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;;

	DECLARE  @sBeginTranCount		INT = 0,
			 @sNow					DATETIME2(7) = dbo.fnUTC8Now(),
			 @sTestMode				INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			 @sNonceToken			VARCHAR(64) = '',			 
			 @sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			 @sAgentUpdBy			BIGINT = 0,
			 @sRequestId			BIGINT,
			 @sXMLStr				XML,
			 @sGuid					VARCHAR(30) = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'SFA'),
			 @sApiReceiveTran_Json	NVARCHAR(MAX);
		

	SET @sBeginTranCount = @@trancount;
    SET @pErrCode = 0;
    SET @pErrMsg = '';

    --------------------CREATE  TABLE  ------------------------------

	CREATE TABLE #sBaseDataSet_FinanceApps_SetIVR(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_FinanceApps_SetIVR(
		LicenseKey VARCHAR(100),
		RequestId BIGINT,
		AgentCodeIn VARCHAR(14),
		IVR_Old VARCHAR(64),
		IVR_New VARCHAR(64),
		IVR_Confirm VARCHAR(64)
	);        

	CREATE TABLE #sReturnRowID(
	    RowID BIGINT
	)
	--------------------CREATE  TABLE  END---------------------------

	INSERT INTO #sBaseDataSet_FinanceApps_SetIVR
	(
	    TestMode,
	    NonceToken,
	    LastUpdDT
	)
	SELECT TestMode, 
		   NonceToken, 
		   LastUpdDT 
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_FinanceApps_SetIVR ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_FinanceApps_SetIVR ds
	END

	INSERT INTO #sDataSet_FinanceApps_SetIVR
	(
		LicenseKey,
		RequestId,
	    AgentCodeIn,
	    IVR_Old,
	    IVR_New,
	    IVR_Confirm
	)
	SELECT LicenseKey,
		   RequestId,
		   AgentCodeIn,
		   IVR_Old,
		   IVR_New,
		   IVR_Confirm
	FROM OPENJSON(@pJson) 		
	WITH (
		LicenseKey VARCHAR(100),
		RequestId BIGINT,
		AgentCodeIn VARCHAR(14),
		IVR_Old VARCHAR(64),
		IVR_New VARCHAR(64),
		IVR_Confirm VARCHAR(64)
	);

	BEGIN TRY

		--------------------------------------------------------------------------------------------------
		IF EXISTS(SELECT 1 
				  FROM #sDataSet_FinanceApps_SetIVR
				  WHERE ISNULL(LicenseKey,'') = '' OR
						ISNULL(RequestId,0) = 0 OR 
						ISNULL(AgentCodeIn,'') = '' OR
						--ISNULL(IVR_Old,'') = '' OR  --IVR_Old先不用判断
						ISNULL(IVR_New,'') = '' OR
						ISNULL(IVR_Confirm,'') = ''
				  )
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END	

		IF EXISTS (SELECT 1 
				   FROM #sDataSet_FinanceApps_SetIVR ds
				   LEFT JOIN dbo.SysTable st ON st.ItemCode = 'FINANCEAPPS_API_LICENSE_KEY' AND st.ItemValue = ds.LicenseKey
				   WHERE st.RowID IS NULL)
		BEGIN
			SET @pErrCode = 8001;
			SET @pErrMsg = N'ERR_LICENSE_KEY_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS (SELECT 1 
				   FROM #sDataSet_FinanceApps_SetIVR ds
				   GROUP BY ds.RequestId
				   HAVING COUNT(1) > 1)
		BEGIN
			SET @pErrCode = 8011;
			SET @pErrMsg = N'ERR_ONLY_CAN_UPDATE_ONE_RECORD';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT 1
				  FROM Rollsmary.dbo.mAgent ma
				  INNER JOIN #sDataSet_FinanceApps_SetIVR ds ON ds.AgentCodeIn = ma.wAgentCodeIn 
				  WHERE ISNULL(ds.IVR_Old,'') <> ISNULL(ma.wIVRPwd,'') OR 
					    ISNULL(ds.IVR_New,'') <> ISNULL(ds.IVR_Confirm,''))
		BEGIN
			SET @pErrCode = 8025;
			SET @pErrMsg = N'ERR_IVR_NOT_MATCH';
			RAISERROR(@pErrMsg,16,1);
		END

		--------------------------------------------------------------------------------------------------

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		--------------------------------------------------------------------------------------------------

		SELECT @sRequestId = ds.RequestId
		FROM #sDataSet_FinanceApps_SetIVR ds

		--------------------------------------------------------------------------------------------------

		SET @sApiReceiveTran_Json =	(
			SELECT RowID = 0,
				   CrtTimestamp = dbo.fnUTC8Now(), 
				   ApiName = 'FinanceApps/SetIVR', 
				   CheckKey = @sRequestId, 
				   UUID = @sGuid,
				   RecordState = 'I'
			FOR JSON PATH
		);	

		EXEC spa.SetFinanceAppsApiReceiveTran @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                           @pJson = @sApiReceiveTran_Json,                 -- nvarchar(max)
		                           @pMainCompNo = @pMainCompNo,             -- int
		                           @pReturnResultSet = 'N',       -- char(1)
		                           @pErrCode = @pErrCode OUTPUT, -- int
		                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							
		IF (@pErrCode <> 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END

		--------------------------------------------------------------------------------------------------

		SELECT TOP 1 @sAgentUpdBy = etr.wUpdBy
		FROM dbo.FinanceAppsApiAuthTran aat
		INNER JOIN Rollsmary.dbo.eTelRequest etr ON etr.wKey = aat.ReferGuid
		WHERE aat.RowID = @sRequestId
		ORDER BY etr.wUpdDt DESC

		SELECT *
		INTO #sTmpAgent
		FROM Rollsmary.dbo.mAgent ma
		INNER JOIN #sDataSet_FinanceApps_SetIVR ds ON ds.AgentCodeIn = ma.wAgentCodeIn AND ISNULL(ds.IVR_Old,'') = ISNULL(ma.wIVRPwd,'')

		UPDATE ma
		SET ma.wIVRPwd = ds.IVR_New,
			ma.wUpdBy = @sAgentUpdBy
        FROM #sTmpAgent ma
		INNER JOIN #sDataSet_FinanceApps_SetIVR ds ON ds.AgentCodeIn = ma.wAgentCodeIn AND ISNULL(ds.IVR_Old,'') = ISNULL(ma.wIVRPwd,'')

		SET @sXMLStr = ''

		SET @sXMLStr = (
			SELECT *
			FROM #sTmpAgent
			FOR XML RAW('Record'),ROOT('DataSet')
		);

		INSERT INTO #sReturnRowID(RowID)
		EXEC Rollsmary.spa.SetAgent @pXML = @sXMLStr,                 -- xml
		                            @pActionType = 'U',            -- char(1)
		                            @pMainCompNo = @pMainCompNo,             -- int
		                            @pNonceToken = '',            -- varchar(64)
		                            @pErrCode = @pErrCode OUTPUT, -- int
		                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF (@pErrCode <> 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END

		--------------------------------------------------------------------------------------------------

		EXEC spa.SetFinanceAppsApiAuthDone @pRequestID = @sRequestId,              -- bigint
		                        @pUUID = @sGuid,                  -- varchar(30)
		                        @pIsSuccess = 'Y',             -- char(1)
		                        @pQueryStr = N'',             -- nvarchar(max)
		                        @pErrCode = @pErrCode OUTPUT, -- int
		                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(1000)
		
		IF (@pErrCode <> 0)
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END
		--------------------------------------------------------------------------------------------------
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END

    END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT ,
			@sCatchErrorMessage NVARCHAR(4000) ,
			@xstate INT ,
			@sProcedureName VARCHAR(100) ,
			@sRtnCodeLog INT ,
			@sErrMessageLog NVARCHAR(4000);
        
		SET @sErrorNum = ERROR_NUMBER();
		SET @sCatchErrorMessage = ERROR_MESSAGE();
		SET @xstate = XACT_STATE();
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 70001;
			END;

		SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0
			BEGIN
				IF @xstate <> 0
					ROLLBACK;

				DECLARE @sErrCodeLog INT,  
					    @sErrMsgLog  NVARCHAR(1000)

				EXEC spa.SetFinanceAppsApiAuthDone @pRequestID = @sRequestId,              -- bigint
				                        @pUUID = @sGuid,                  -- varchar(30)
				                        @pIsSuccess = 'F',             -- char(1)
				                        @pQueryStr = @pErrMsg,             -- nvarchar(max)
				                        @pErrCode = @sErrCodeLog OUTPUT, -- int
				                        @pErrMsg = @sErrMsgLog OUTPUT    -- nvarchar(1000)
				
				-- Write Log	
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

				--Log Json SP Param  ***s***
				EXEC spa.WriteJsonSpLog  @sProcedureName, @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
			END;
		ELSE
			THROW;  
	END CATCH

    IF OBJECT_ID('tempdb..#sBaseDataSet_FinanceApps_SetIVR') IS NOT NULL
        DROP TABLE #sBaseDataSet_FinanceApps_SetIVR

    IF OBJECT_ID('tempdb..#sDataSet_FinanceApps_SetIVR') IS NOT NULL
        DROP TABLE #sDataSet_FinanceApps_SetIVR;

	IF OBJECT_ID('tempdb..#sReturnRowID') IS NOT NULL
        DROP TABLE #sReturnRowID;

	IF OBJECT_ID('tempdb..#sTmpAgent') IS NOT NULL
        DROP TABLE #sTmpAgent;
		
END







GO
