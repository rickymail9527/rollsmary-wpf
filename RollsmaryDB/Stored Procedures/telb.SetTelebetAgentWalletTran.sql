SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetAgentWalletTran]
(
	@pXML XML ,      
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64) ,
	@pRtnTable CHAR(1) = 'N',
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

    DECLARE @sThisTableName VARCHAR(50) = 'eTelebetAgentWalletTran' ,
        @sBeginTranCount	INT = 0 ,
        @sDocHandle			INT,
        @sRecCount			INT = 0,
	    @sCurrIndex			INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@pOrgXML		    XML,
		@pNewXML            XML;

	CREATE TABLE #sDataSet_SetTelebetAgentWalletTranOrg(
		RowID BIGINT, wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wDate DATE, 
		wShift CHAR(1), 
		wCurDateTime DATETIME2, 
		wAgentCodeIn VARCHAR(14), 
		wTranType VARCHAR(2), 
		wActionType VARCHAR(20), 
		wType VARCHAR(20), 
		wCurrCode VARCHAR(3), 
		wRatio NUMERIC,
		wAmount NUMERIC, 
		wAmount_C NUMERIC, 
		wAmount_S NUMERIC, 
		wAmount_I NUMERIC, 
		wAmount_CI NUMERIC, 
		wAmount_MI NUMERIC, 
		wGuid VARCHAR(30), 
		wChipGuid VARCHAR(30), 
		wIOUGuid VARCHAR(30), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2, 
		wRemark NVARCHAR(1500), 
		wAuthBy BIGINT, 
		wCapitalType VARCHAR(10), 
		wStatus VARCHAR(2)
	)
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
    SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
            *
    INTO    #sDataSet_SetTelebetAgentWalletTran
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATE, wShift CHAR(1), wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), wTranType VARCHAR(2), wActionType VARCHAR(20), wType VARCHAR(20), wCurrCode VARCHAR(3), wRatio NUMERIC, wAmount NUMERIC, wAmount_C NUMERIC, wAmount_S NUMERIC, wAmount_I NUMERIC, wAmount_CI NUMERIC, wAmount_MI NUMERIC, wGuid VARCHAR(30), wChipGuid VARCHAR(30), wIOUGuid VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, wRemark NVARCHAR(1500), wAuthBy BIGINT, wCapitalType VARCHAR(10), wStatus VARCHAR(2), RecordState VARCHAR(1));        
    BEGIN TRY	                
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

		INSERT INTO #sDataSet_SetTelebetAgentWalletTranOrg (RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType,
		                                                     wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid,
		                                                     wUpdBy, wUpdDt, wRemark, wAuthBy, wCapitalType, wStatus)
		SELECT orgt.RowID, orgt.wCompNo, orgt.wCageCodeIn, orgt.wDate, orgt.wShift, orgt.wCurDateTime, orgt.wAgentCodeIn, orgt.wTranType, orgt.wActionType, orgt.wType,
		    orgt.wCurrCode, orgt.wRatio, orgt.wAmount, orgt.wAmount_C, orgt.wAmount_S, orgt.wAmount_I, orgt.wAmount_CI, orgt.wAmount_MI, orgt.wGuid, orgt.wChipGuid, orgt.wIOUGuid,
		    orgt.wUpdBy, orgt.wUpdDt, orgt.wRemark, orgt.wAuthBy, orgt.wCapitalType, orgt.wStatus
		FROM #sDataSet_SetTelebetAgentWalletTran newt
		INNER JOIN telb.eTelebetAgentWalletTran orgt ON orgt.RowID = newt.RowID
		WHERE newt.RecordState IN ('U','D')
        		
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTran
					WHERE   RecordState = 'I' )
            BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetTelebetAgentWalletTran
				SET RowID = 0 WHERE RecordState = 'I';

				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTelebetAgentWalletTran

				WHILE @sCurrIndex <= @sRecCount BEGIN
						IF EXISTS ( SELECT 1 FROM #sDataSet_SetTelebetAgentWalletTran
									WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
						BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetTelebetAgentWalletTran
							SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
						END
					SET @sCurrIndex = @sCurrIndex + 1;
				END	

                INSERT  INTO [telb].[eTelebetAgentWalletTran]
                        ( RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, wUpdDt, wRemark, wAuthBy, wCapitalType, wStatus)
                        SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, ISNULL(wUpdDt,@sNow), wRemark, wAuthBy, wCapitalType, wStatus FROM #sDataSet_SetTelebetAgentWalletTran
						WHERE   RecordState = 'I';
            END;
			
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTran
					WHERE RecordState = 'U' )
            BEGIN
                UPDATE tawt_t SET wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wDate = tmp.wDate, wShift = tmp.wShift, wCurDateTime = tmp.wCurDateTime, wAgentCodeIn = tmp.wAgentCodeIn, wTranType = tmp.wTranType, wActionType = tmp.wActionType, wType = tmp.wType, wCurrCode = tmp.wCurrCode, wRatio = tmp.wRatio, wAmount = tmp.wAmount, wAmount_C = tmp.wAmount_C, wAmount_S = tmp.wAmount_S, wAmount_I = tmp.wAmount_I, wAmount_CI = tmp.wAmount_CI, wAmount_MI = tmp.wAmount_MI, wGuid = tmp.wGuid, wChipGuid = tmp.wChipGuid, wIOUGuid = tmp.wIOUGuid, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wRemark = tmp.wRemark, wAuthBy = tmp.wAuthBy, wCapitalType = tmp.wCapitalType, wStatus = tmp.wStatus FROM [telb].[eTelebetAgentWalletTran] tawt_t INNER JOIN #sDataSet_SetTelebetAgentWalletTran tmp ON tawt_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

        IF EXISTS ( SELECT  1
                    FROM #sDataSet_SetTelebetAgentWalletTran
					WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
				UPDATE  tawt_t
                SET     wStatus = 'X' ,
                        wUpdDt = @sNow
                FROM    [telb].[eTelebetAgentWalletTran] tawt_t
                        INNER JOIN #sDataSet_SetTelebetAgentWalletTran tmp ON tawt_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END;

		SELECT @pOrgXML = (SELECT orgt.RowID, orgt.wCompNo, orgt.wCageCodeIn, orgt.wAgentCodeIn, orgt.wTranType,
								  orgt.wActionType, orgt.wType, orgt.wCurrCode, orgt.wRatio, orgt.wAmount, orgt.wAmount_C, 
								  orgt.wAmount_S, orgt.wAmount_I, orgt.wAmount_CI, orgt.wAmount_MI, orgt.wStatus
						FROM #sDataSet_SetTelebetAgentWalletTran newt
						INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'U' AND (newt.wStatus = 'C' OR orgt.wStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.wStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));
			
		SELECT @pNewXML = (SELECT newt.RowID, newt.wCompNo, newt.wCageCodeIn, newt.wAgentCodeIn, newt.wTranType,
								  newt.wActionType, newt.wType, newt.wCurrCode, newt.wRatio, newt.wAmount, newt.wAmount_C, 
								  newt.wAmount_S, newt.wAmount_I, newt.wAmount_CI, newt.wAmount_MI, newt.wStatus, newt.RecordState
						FROM #sDataSet_SetTelebetAgentWalletTran newt
						LEFT JOIN #sDataSet_SetTelebetAgentWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'I' AND newt.wStatus = 'C') OR
							  (newt.RecordState = 'U' AND (newt.wStatus = 'C' OR orgt.wStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.wStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));           

		--SELECT @pOrgXML AS wOrgXML, @pNewXML AS wNewXML

		EXEC telb.RecalTelebetAgentWalletBal @pOrgXML = @pOrgXML,
		    @pNewXML = @pNewXML,
		    @pMainCompNo = @pMainCompNo,
		    @pTestMode = @pTestMode,
		    @pNonceToken = @pNonceToken,
		    @pErrCode = @pErrCode OUTPUT,
		    @pErrMsg = @pErrMsg OUTPUT

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
            END;

		-- Return RowID List
		IF @pRtnTable = 'Y'
		BEGIN
			SELECT  RowID
			FROM #sDataSet_SetTelebetAgentWalletTran;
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
		SET @pErrCode = ERROR_NUMBER();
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
                IF @xstate != 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
					@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;             			
                              
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTran') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTran;
	IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTranOrg') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTranOrg;
END;
GO
