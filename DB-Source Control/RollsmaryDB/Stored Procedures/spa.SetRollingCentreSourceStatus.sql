SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRollingCentreSourceStatus]
    (
	  @pBaseJson NVARCHAR(MAX),
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'SetRollingCentreDtl' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now()
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		
		----------Base Param------------------------------------
		DECLARE @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetRollingCentreSourceStatus
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetRollingCentreSourceStatus sbdssrt)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(sbdssrt.TestMode, 0),
				@sNonceToken = ISNULL(sbdssrt.NonceToken, ''),
				@sLastUpdDT = ISNULL(@sLastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetRollingCentreSourceStatus sbdssrt
		END
		
		-------------------------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetRollingCentreSourceStatus
		FROM OPENJSON(@pJson) WITH (
				RowID  BIGINT '$.RowID'
				,wUpdBy  BIGINT '$.wUpdBy'
				,wUpdDt	DATETIME2 '$.wUpdDt'
			);

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--Checking-------------------------------------------------------
			IF NOT EXISTS(
			SELECT 1 FROM [dbo].[eRollingCentreDtl] rt 
			INNER JOIN #sDataSet_SetRollingCentreSourceStatus ds
			ON rt.RowID = ds.RowID
			WHERE rt.wStatus = 'O')
			BEGIN
				SET @pErrCode = 10023001
				SET @pErrMsg = N'記錄不存在'
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF EXISTS(
			SELECT 1 FROM [dbo].[eRollingCentreDtl] rt 
			INNER JOIN #sDataSet_SetRollingCentreSourceStatus ds
			ON rt.RowID = ds.RowID
			WHERE rt.wStatus <> 'O')
			BEGIN
				SET @pErrCode = 10023001
				SET @pErrMsg = N'記錄不存在'
				RAISERROR (@pErrMsg, 16, 1);
			END
			
			--------------------------------------------------------------------------------------------------------------
	
			DECLARE @sXMLDtlStr				XML
				
			SELECT @sXMLDtlStr = (
				SELECT * FROM (
					SELECT rt.RowID,
						   rt.wCompNo,
						   rt.wCageCodeIn,
						   rt.wCurDateTime,
						   rt.wBatchGuid,
						   rt.wGuid,
						   rt.wRefRid,
						   rt.wRefNo,
						   rt.wType,
						   rt.wTranType,
						   rt.wCurrCode,
						   rt.wAmount,
						   rt.wTotSetAmt,
						   rt.wSourceType,
						   'C' AS wStatus,
						   rt.wRemark,
						   rt.wCurrCode_Org,
						   rt.wFxRate,
						   rt.wCompNo_Org,
						   rt.wCageCodeIn_Org,
						   rt.wAgentCodeIn_Org,
						   rt.wAmount_Org,
						   rt.wSettleRid,
						   rt.wTotSetAmt_Org,
						   rt.wRollingXML,
						   rt.wTransferXML,
						   'U' AS RecordStage
					FROM [dbo].[eRollingCentreDtl] rt 
					INNER JOIN #sDataSet_SetRollingCentreSourceStatus ds
					ON rt.RowID = ds.RowID
					WHERE rt.wStatus = 'O'

					UNION ALL

					SELECT 0,
						   rt.wCompNo,
						   rt.wCageCodeIn,
						   rt.wCurDateTime,
						   rt.wBatchGuid,
						   rt.wGuid,
						   rt.wRefRid,
						   rt.wRefNo,
						   'USE_' + rt.wType ,
						   rt.wTranType,
						   rt.wCurrCode,
						   rt.wAmount,
						   rt.wTotSetAmt,
						   rt.wSourceType,
						   'L' AS wStatus,
						   rt.wRemark,
						   rt.wCurrCode_Org,
						   rt.wFxRate,
						   rt.wCompNo_Org,
						   rt.wCageCodeIn_Org,
						   rt.wAgentCodeIn_Org,
						   rt.wAmount_Org,
						   rt.wSettleRid,
						   rt.wTotSetAmt_Org,
						   @pJson AS wRollingXML,
						   rt.wTransferXML,
						   'I' AS RecordStage
					FROM [dbo].[eRollingCentreDtl] rt 
					INNER JOIN #sDataSet_SetRollingCentreSourceStatus ds
					ON rt.RowID = ds.RowID
					WHERE rt.wStatus = 'O') a

				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetRollingCentreDtl] @sXMLDtlStr, @pMainCompNo, @sNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'

			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END	

		
			------------------------------------------------------------------------------------------------------------------------------------------	
				  

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetRollingCentreSourceStatus;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			--SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @pErrCode, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
           			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_SetRollingCentreSourceStatus') IS NOT NULL
            DROP TABLE #sDataSet_SetRollingCentreSourceStatus;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetRollingCentreSourceStatus') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetRollingCentreSourceStatus
    END;









GO
