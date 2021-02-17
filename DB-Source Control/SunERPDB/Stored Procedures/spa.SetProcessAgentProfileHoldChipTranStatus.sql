SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spa].[SetProcessAgentProfileHoldChipTranStatus]
(
   /*
	 版面: RollsMary - 凍結下線存款- 解凍後更改狀態
	 2019-07-25 OP#31889,更改僅用與解凍
	 2019-07-31 OP#31889,參數改為傳CapitalTranRefNo,如果沒有對應app單，也返回OK

	    DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [spa].[SetProcessAgentProfileHoldChipTranStatus]
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46"
	    }',
		N'{
		    "CapitalTranRefNo": "0",
            "UUID": ""
		}',0,0,'','Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
	  @pJson NVARCHAR(MAX), 
	  @pMainCompNo INT,  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

		DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileHoldChipTran', -- For RowID
        @sBeginTranCount	INT = 0 ,
        @sRecCount			INT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now();
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

    ----------Base Param------------------------------------
	DECLARE 
		@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sNonceToken VARCHAR(64) = '',			
		@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

	SELECT * 
	INTO #sBaseDataSet_SetProcessAgentProfileHoldChipTranStatus
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7) 
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTranStatus ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTranStatus ds
	END
	---------- END Base Param------------------------------------

	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CapitalTranRefNo) ,
            *
    INTO    #sDataSet_SetProcessAgentProfileHoldChipTranStatus 
    FROM    
		OPENJSON(@pJson)		
	WITH (CapitalTranRefNo VARCHAR(15), UUID VARCHAR(30));    
	
	BEGIN TRY
		IF EXISTS(SELECT 1 FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph 
				INNER JOIN RollsMary.dbo.eCapitalTran ct ON aph.FreezeUUID = ct.wGuid AND ct.wTranType = 'CS' AND ct.wStatus = 'C'
				INNER JOIN #sDataSet_SetProcessAgentProfileHoldChipTranStatus ds ON ds.CapitalTranRefNo = ct.wRefNo WHERE aph.RecStatus = 'A')
	    BEGIN        
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus WHERE UUID NOT IN (SELECT wGuid FROM RollsMary.dbo.eCapitalTran WHERE wTranType = 'CR' AND wStatus = 'C'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'UUID not found'
				RAISERROR(@pErrMsg,16,1);
			END

			IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus ds 
			        INNER JOIN RollsMary.dbo.eCapitalTran ct ON ds.CapitalTranRefNo = ct.wRefNo AND ct.wTranType = 'CS' AND ct.wStatus = 'C'
					INNER JOIN [SUNERP].[dbo].[AgentProfileHoldChipTran] aph ON aph.FreezeUUID = ct.wGuid 
					WHERE aph.RecStatus = 'A' AND aph.HoldStatus = 'O' AND ISNULL(FreezeUUID,'') <> '' AND ISNULL(UnFreezeUUID,'') = ''
			)
			BEGIN
				SET @pErrCode = 1001;
				SET @pErrMsg = N'本單狀態不能解凍'
				RAISERROR(@pErrMsg,16,1);
			END

			DECLARE @sProcessJson NVARCHAR(MAX);	
            SELECT @sProcessJson =  ( SELECT * FROM (
			    SELECT aph.RowID, aph.CrtTimestamp, aph.AgentCodeIn, aph.RequestRefNo, aph.HoldType, 
					aph.ExpiryType, aph.ExpiryDate, aph.CurrCode, aph.HoldChipAmt, 
					aph.FreezeUUID  AS FreezeUUID, 
					ds.UUID AS UnFreezeUUID, 
					aph.ConfirmBy, aph.ConfirmCompNo, 
					HoldStatus = 'C', RecStatus = 'A', UpdDT = @sNow,RecordState = 'U'
				FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus ds 
				INNER JOIN RollsMary.dbo.eCapitalTran ct ON ds.CapitalTranRefNo = ct.wRefNo AND ct.wTranType = 'CS' AND ct.wStatus = 'C'
				INNER JOIN [SUNERP].[dbo].[AgentProfileHoldChipTran] aph ON aph.FreezeUUID = ct.wGuid AND aph.RecStatus = 'A'
				--UNION ALL  --如果部分解凍，生成一個新的單
				--SELECT RowID = 0, @sNow AS CrtTimestamp, aph.AgentCodeIn, RequestRefNo = '', aph.HoldType, 
				--	aph.ExpiryType, aph.ExpiryDate, aph.CurrCode, ct.wAmount AS HoldChipAmt, 
				--	ds.UUID  AS FreezeUUID, 
				--	'' AS UnFreezeUUID, 
				--	aph.ConfirmBy, aph.ConfirmCompNo, 
				--	HoldStatus = 'O', RecStatus = 'A', UpdDT = @sNow,RecordState = 'I'
				--FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus ds 
				--INNER JOIN [SUNERP].[dbo].[AgentProfileHoldChipTran] aph ON ds.RowID = aph.RowID
				--INNER JOIN RollsMary.dbo.eCapitalTran ct ON ct.wGuid = ds.UUID AND ct.wTranType = 'CS' AND  ct.wStatus = 'O' 
			) AS data FOR JSON PATH);

			SELECT @pBaseJson = (SELECT @sTestMode AS TestMode, @sNonceToken AS NonceToken , @sLastUpdDT AS LastUpdDT ,UpdDataSource = 'MARY_UNFREEZE_HOLD_CHIP_TRAN' FOR JSON PATH)

			EXEC [spa].[SetProcessAgentProfileHoldChipTran] @pBaseJson,@sProcessJson, @pMainCompNo ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
		END	  	
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET  @sErrorNum = ERROR_NUMBER();
        SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
        SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;
		
                -- Write Log
                EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;
	END CATCH

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileHoldChipTranStatus') IS NOT NULL
        DROP TABLE #sBaseDataSet_SetProcessAgentProfileHoldChipTranStatus;	
	IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileHoldChipTranStatus') IS NOT NULL
        DROP TABLE #sDataSet_SetProcessAgentProfileHoldChipTranStatus;	        
END
GO
