SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[RecalTelebetAgentWalletBal]
(
	@pOrgXML XML , 
	@pNewXML XML ,      
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64) ,
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @sBeginTranCount		INT = 0 ,
        @sOrgDocHandle				INT,
		@sNewDocHandle				INT;

	CREATE TABLE #sDataSet_SetTelebetAgentWalletBalRecal(
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wAgentCodeIn VARCHAR(14), 
		--wTranType VARCHAR(2),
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
		RecordState VARCHAR(1)
	)

        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sOrgDocHandle OUTPUT, @pOrgXML;
    
    SELECT  *
    INTO    #sDataSet_SetTelebetAgentWalletTranOrgRecal
    FROM    OPENXML (@sOrgDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14), wTranType VARCHAR(2), wActionType VARCHAR(20), wType VARCHAR(20), wCurrCode VARCHAR(3), wRatio NUMERIC, wAmount NUMERIC, wAmount_C NUMERIC, wAmount_S NUMERIC, wAmount_I NUMERIC, wAmount_CI NUMERIC, wAmount_MI NUMERIC, wStatus VARCHAR(2));        

	EXEC sp_xml_preparedocument @sNewDocHandle OUTPUT, @pNewXML;
    
    SELECT  *
    INTO    #sDataSet_SetTelebetAgentWalletTranNewRecal
    FROM    OPENXML (@sNewDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14), wTranType VARCHAR(2), wActionType VARCHAR(20), wType VARCHAR(20), wCurrCode VARCHAR(3), wRatio NUMERIC, wAmount NUMERIC, wAmount_C NUMERIC, wAmount_S NUMERIC, wAmount_I NUMERIC, wAmount_CI NUMERIC, wAmount_MI NUMERIC, wStatus VARCHAR(2), RecordState VARCHAR(1));    

    BEGIN TRY	                
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

		--去掉一些不需要處理到的記錄
		DELETE newr
		FROM #sDataSet_SetTelebetAgentWalletTranNewRecal newr
		LEFT JOIN #sDataSet_SetTelebetAgentWalletTranOrgRecal oldr ON oldr.RowID = newr.RowID
		WHERE (newr.RecordState = 'I' AND newr.wStatus <> 'C') AND
			  (newr.RecordState = 'U' AND newr.wStatus <> 'C' AND oldr.wStatus <> 'C') AND
			  (newr.RecordState = 'D' AND oldr.wStatus <> 'C')

		--SELECT '#sDataSet_SetTelebetAgentWalletTranNewRecal',*
		--FROM #sDataSet_SetTelebetAgentWalletTranNewRecal

		--SELECT '#sDataSet_SetTelebetAgentWalletTranOrgRecal',*
		--FROM #sDataSet_SetTelebetAgentWalletTranOrgRecal
        		
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTranNewRecal
					WHERE   RecordState = 'I' )
            BEGIN
				INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal (wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
				SELECT  wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, SUM(ISNULL(wAmount,0) * IIF(wTranType = 'CR',-1,1)), 
					    SUM(ISNULL(wAmount_C,0) * IIF(wTranType = 'CR',-1,1)), SUM(ISNULL(wAmount_S,0) * IIF(wTranType = 'CR',-1,1)), 
						SUM(ISNULL(wAmount_I,0) * IIF(wTranType = 'CR',-1,1)), SUM(ISNULL(wAmount_CI,0) * IIF(wTranType = 'CR',-1,1)), 
						SUM(ISNULL(wAmount_MI,0) * IIF(wTranType = 'CR',-1,1)), 'I'
				FROM #sDataSet_SetTelebetAgentWalletTranNewRecal
				WHERE RecordState = 'I' AND wStatus = 'C'
				GROUP BY wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio
            END;
			
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTranNewRecal
					WHERE RecordState = 'U' )
            BEGIN
				--group by 條件不變的情況
				INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal ( wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
				SELECT newr.wCompNo, newr.wCageCodeIn, newr.wAgentCodeIn, newr.wActionType, newr.wType, newr.wCurrCode, newr.wRatio,
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount,0),0) * IIF(orgr.wTranType = 'CR',-1,1)),
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount_C,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount_C,0),0) * IIF(orgr.wTranType = 'CR',-1,1)), 
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount_S,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount_S,0),0) * IIF(orgr.wTranType = 'CR',-1,1)), 
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount_I,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount_I,0),0) * IIF(orgr.wTranType = 'CR',-1,1)), 
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount_CI,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount_CI,0),0) * IIF(orgr.wTranType = 'CR',-1,1)), 
						SUM(IIF(newr.wStatus = 'C',ISNULL(newr.wAmount_MI,0),0) * IIF(newr.wTranType = 'CR',-1,1) - IIF(orgr.wStatus = 'C',ISNULL(orgr.wAmount_MI,0),0) * IIF(orgr.wTranType = 'CR',-1,1))
						, 'U' 
				FROM #sDataSet_SetTelebetAgentWalletTranNewRecal newr
				INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrgRecal orgr ON orgr.RowID = newr.RowID
				WHERE newr.RecordState = 'U' AND
					  ISNULL(newr.wCompNo,0) = ISNULL(orgr.wCompNo,0) AND
					  ISNULL(newr.wCageCodeIn,'') = ISNULL(orgr.wCageCodeIn,'') AND
					  ISNULL(newr.wAgentCodeIn,'') = ISNULL(orgr.wAgentCodeIn,'') AND
					  ISNULL(newr.wActionType,'') = ISNULL(orgr.wActionType,'') AND
					  ISNULL(newr.wType,'') = ISNULL(orgr.wType,'') AND
					  ISNULL(newr.wCurrCode,'') = ISNULL(orgr.wCurrCode,'') AND
					  ISNULL(newr.wRatio,0) = ISNULL(orgr.wRatio,0) AND
					  (newr.wStatus = 'C' OR orgr.wStatus <> 'C')
				GROUP BY newr.wCompNo, newr.wCageCodeIn, newr.wAgentCodeIn, newr.wActionType, newr.wType, newr.wCurrCode, newr.wRatio

				--group by 條件變的情況
				INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal ( wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
				SELECT newr.wCompNo, newr.wCageCodeIn, newr.wAgentCodeIn, newr.wActionType, newr.wType, newr.wCurrCode, newr.wRatio,
						SUM(ISNULL(newr.wAmount,0) * IIF(newr.wTranType = 'CR',-1,1)),
						SUM(ISNULL(newr.wAmount_C,0) * IIF(newr.wTranType = 'CR',-1,1)), 
						SUM(ISNULL(newr.wAmount_S,0) * IIF(newr.wTranType = 'CR',-1,1)), 
						SUM(ISNULL(newr.wAmount_I,0) * IIF(newr.wTranType = 'CR',-1,1)), 
						SUM(ISNULL(newr.wAmount_CI,0) * IIF(newr.wTranType = 'CR',-1,1)), 
						SUM(ISNULL(newr.wAmount_MI,0) * IIF(newr.wTranType = 'CR',-1,1))
						, 'U' 
				FROM #sDataSet_SetTelebetAgentWalletTranNewRecal newr
				INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrgRecal orgr ON orgr.RowID = newr.RowID
				WHERE newr.RecordState = 'U' AND
					  (ISNULL(newr.wCompNo,0) <> ISNULL(orgr.wCompNo,0) OR
					   ISNULL(newr.wCageCodeIn,'') <> ISNULL(orgr.wCageCodeIn,'') OR
					   ISNULL(newr.wAgentCodeIn,'') <> ISNULL(orgr.wAgentCodeIn,'') OR
					   ISNULL(newr.wActionType,'') <> ISNULL(orgr.wActionType,'') OR
					   ISNULL(newr.wType,'') <> ISNULL(orgr.wType,'') OR
					   ISNULL(newr.wCurrCode,'') <> ISNULL(orgr.wCurrCode,'') OR
					   ISNULL(newr.wRatio,0) <> ISNULL(orgr.wRatio,0)) AND
					   newr.wStatus = 'C'
				GROUP BY newr.wCompNo, newr.wCageCodeIn, newr.wAgentCodeIn, newr.wActionType, newr.wType, newr.wCurrCode, newr.wRatio

				INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal ( wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
				SELECT orgr.wCompNo, orgr.wCageCodeIn, orgr.wAgentCodeIn, orgr.wActionType, orgr.wType, orgr.wCurrCode, orgr.wRatio,
						SUM(ISNULL(orgr.wAmount,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1),
						SUM(ISNULL(orgr.wAmount_C,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_S,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_I,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_CI,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_MI,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1)
						, 'U' 
				FROM #sDataSet_SetTelebetAgentWalletTranNewRecal newr
				INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrgRecal orgr ON orgr.RowID = newr.RowID
				WHERE newr.RecordState = 'U' AND
					  (ISNULL(newr.wCompNo,0) <> ISNULL(orgr.wCompNo,0) OR
					   ISNULL(newr.wCageCodeIn,'') <> ISNULL(orgr.wCageCodeIn,'') OR
					   ISNULL(newr.wAgentCodeIn,'') <> ISNULL(orgr.wAgentCodeIn,'') OR
					   ISNULL(newr.wActionType,'') <> ISNULL(orgr.wActionType,'') OR
					   ISNULL(newr.wType,'') <> ISNULL(orgr.wType,'') OR
					   ISNULL(newr.wCurrCode,'') <> ISNULL(orgr.wCurrCode,'') OR
					   ISNULL(newr.wRatio,0) <> ISNULL(orgr.wRatio,0)) AND
					   orgr.wStatus = 'C'
				GROUP BY orgr.wCompNo, orgr.wCageCodeIn, orgr.wAgentCodeIn, orgr.wActionType, orgr.wType, orgr.wCurrCode, orgr.wRatio

				PRINT('U')
            END;

        IF EXISTS ( SELECT  1
                    FROM #sDataSet_SetTelebetAgentWalletTranNewRecal
					WHERE RecordState = 'D' )
            BEGIN
				INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal (wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
				SELECT  orgr.wCompNo, orgr.wCageCodeIn, orgr.wAgentCodeIn, orgr.wActionType, orgr.wType, orgr.wCurrCode, orgr.wRatio,
						SUM(ISNULL(orgr.wAmount,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_C,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_S,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1),
						SUM(ISNULL(orgr.wAmount_I,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_CI,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 
						SUM(ISNULL(orgr.wAmount_MI,0) * IIF(orgr.wTranType = 'CR',-1,1)) * (-1), 'D' 
				FROM #sDataSet_SetTelebetAgentWalletTranNewRecal newr
				INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrgRecal orgr ON orgr.RowID = newr.RowID
				WHERE newr.RecordState = 'D' AND orgr.wStatus = 'C'
				GROUP BY orgr.wCompNo, orgr.wCageCodeIn, orgr.wAgentCodeIn, orgr.wActionType, orgr.wType, orgr.wCurrCode, orgr.wRatio
            END;


		--SUM
		INSERT INTO #sDataSet_SetTelebetAgentWalletBalRecal ( wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C,
				                                                      wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, RecordState)
		SELECT wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio,
				SUM(ISNULL(wAmount,0)), SUM(ISNULL(wAmount_C,0)), SUM(ISNULL(wAmount_S,0)), 
				SUM(ISNULL(wAmount_I,0)), SUM(ISNULL(wAmount_CI,0)), SUM(ISNULL(wAmount_MI,0)),'S'
		FROM #sDataSet_SetTelebetAgentWalletBalRecal
		GROUP BY wCompNo, wCageCodeIn, wAgentCodeIn, wActionType, wType, wCurrCode, wRatio

		--SELECT '#sDataSet_SetTelebetAgentWalletBalRecal',* FROM #sDataSet_SetTelebetAgentWalletBalRecal
		
		--delete temp dtl data
		DELETE FROM #sDataSet_SetTelebetAgentWalletBalRecal WHERE RecordState <> 'S'


		--update data to telb.eTelebetAgentWalletBal  注意：需要先update 再 Insert，不然的話會重複update
		UPDATE orgb
		SET orgb.wAmount = orgb.wAmount + newb.wAmount, orgb.wAmount_C = orgb.wAmount_C + newb.wAmount_C,
			orgb.wAmount_S = orgb.wAmount_S + newb.wAmount_S, orgb.wAmount_I = orgb.wAmount_I + newb.wAmount_I,
			orgb.wAmount_CI = orgb.wAmount_CI + newb.wAmount_CI, orgb.wAmount_MI = orgb.wAmount_MI + newb.wAmount_MI
		FROM #sDataSet_SetTelebetAgentWalletBalRecal newb
		LEFT JOIN telb.eTelebetAgentWalletBal orgb ON orgb.wCompNo = newb.wCompNo AND 
													  orgb.wCageCodeIn = newb.wCageCodeIn AND
													  orgb.wAgentCodeIn = newb.wAgentCodeIn AND
													  orgb.wActionType = newb.wActionType AND
													  orgb.wType = newb.wType AND
													  orgb.wCurrCode = newb.wCurrCode AND
													  orgb.wRatio = newb.wRatio
		WHERE orgb.wAgentCodeIn IS NOT NULL   

		INSERT INTO telb.eTelebetAgentWalletBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wRatio, wActionType, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI)
		SELECT newb.wAgentCodeIn, newb.wCompNo, newb.wCageCodeIn, newb.wCurrCode, newb.wRatio, newb.wActionType, newb.wType, newb.wAmount, newb.wAmount_C, newb.wAmount_S, newb.wAmount_I, newb.wAmount_CI, newb.wAmount_MI
		FROM #sDataSet_SetTelebetAgentWalletBalRecal newb
		LEFT JOIN telb.eTelebetAgentWalletBal orgb ON orgb.wCompNo = newb.wCompNo AND 
													  orgb.wCageCodeIn = newb.wCageCodeIn AND
													  orgb.wAgentCodeIn = newb.wAgentCodeIn AND
													  orgb.wActionType = newb.wActionType AND
													  orgb.wType = newb.wType AND
													  orgb.wCurrCode = newb.wCurrCode AND
													  orgb.wRatio = newb.wRatio
		WHERE orgb.wAgentCodeIn IS NULL

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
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

    EXEC sp_xml_removedocument @sOrgDocHandle;
	EXEC sp_xml_removedocument @sNewDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTranOrgRecal') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTranOrgRecal;

    IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTranNewRecal') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTranNewRecal;

	IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletBalRecal') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletBalRecal;
END;
GO
