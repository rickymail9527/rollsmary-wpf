SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetProcessTelebetAgentWalletTran]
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

	/* for demo	
	DECLARE @sRtnTable AS TABLE(
		RowID BIGINT
	)
	SELECT * FROM @sRtnTable;
	RETURN;
	 */

	DECLARE @sDocHandleProcess	INT,
			@sBeginTranCount	INT = 0,
			@sGuid VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TWI')--暫時先用TWI

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';


	EXEC sp_xml_preparedocument @sDocHandleProcess OUTPUT, @pXML

	SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
            *
    INTO    #sDataSet_SetProcessTelebetAgentWalletTran
    FROM    OPENXML (@sDocHandleProcess, 'DataSet/Record', 1)
	WITH (
        RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATE, wShift CHAR(1), wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), 
		wTranType VARCHAR(2), wActionType VARCHAR(20), wType VARCHAR(20), wCurrCode VARCHAR(3), wRatio NUMERIC, wAmount NUMERIC, wAmount_C NUMERIC, wAmount_S NUMERIC, 
		wAmount_I NUMERIC, wAmount_CI NUMERIC, wAmount_MI NUMERIC, wGuid VARCHAR(30), wChipGuid VARCHAR(30), wIOUGuid VARCHAR(30), wUpdBy BIGINT, 
		wUpdDt DATETIME2, wRemark NVARCHAR(1500), wAuthBy BIGINT, wCapitalType VARCHAR(10), wStatus VARCHAR(2), RecordState VARCHAR(1)
	);    

	BEGIN TRY	                
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		--------------------------------------------------------
		/* 
			Checking
			1. Check Has record to update.
			2. Check CompNo is not exist.
			3. Check CageCodeIn is not exist.
			4. Check AgentCodeIn is not exist.
			5. Check Currency code is not exist.
			6. Check Record is not exist.
			7. Check Record cannot be null
			8. Check Record can not be updated. (wUpdBy,wUpdDt,wRemark,wAuthBy can be updated)
			9. Check Ratio and Currcode is not mapping.
		*/
		--------------------------------------------------------
		-- 1. Check Has record to update.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt) = 0 
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_NOT_RECORD_TO_UPDATE'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 2. Check CompNo is not exist.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = tawt.wCompNo) = 0 
		BEGIN
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_COMP_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 3. Check CageCodeIn is not exist.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			INNER JOIN dbo.mCage mc 
				ON mc.wCompNo = tawt.wCompNo AND mc.wCageCodeIn = tawt.wCageCodeIn) = 0
		BEGIN
			SET @pErrCode = 1003
			SET @pErrMsg = 'ERR_CAGE_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 4. Check AgentCodeIn is not exist.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			INNER JOIN dbo.mAgent ma 
				ON ma.wAgentCodeIn = tawt.wAgentCodeIn) = 0
		BEGIN
			SET @pErrCode = 1004
			SET @pErrMsg = 'ERR_AGENTCODEIN_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 5. Check Currency code is not exist.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			INNER JOIN dbo.mCurrency mc 
				ON mc.wCurrCode = tawt.wCurrCode) = 0
		BEGIN
			SET @pErrCode = 1005
			SET @pErrMsg = 'ERR_CURRCODE_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 6. Check Record is not exist.
		IF EXISTS (SELECT 1
			FROM #sDataSet_SetProcessTelebetAgentWalletTran ptawt
			LEFT JOIN telb.eTelebetAgentWalletTran  tawt ON tawt.RowID = ptawt.RowID
			WHERE ptawt.RecordState IN ('U','D') AND
					tawt.RowID IS NULL)
		BEGIN
			SET @pErrCode = 1006
			SET @pErrMsg = 'ERR_RECORD_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 7. Check Record cannot be null
		IF EXISTS (SELECT 1 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran ptawt
			WHERE ptawt.RecordState IN ('I','U') AND
					(ptawt.wCompNo IS NULL OR
					ptawt.wCageCodeIn IS NULL OR
					ptawt.wDate IS NULL OR
					ptawt.wShift IS NULL OR
					ptawt.wCurDateTime IS NULL OR 
					ptawt.wAgentCodeIn IS NULL OR 
					ptawt.wTranType IS NULL OR 
					ptawt.wActionType IS NULL OR 
					ptawt.wType IS NULL OR 
					ptawt.wCurrCode IS NULL OR 
					ptawt.wRatio IS NULL OR
					ptawt.wAmount IS NULL OR 
					ptawt.wAmount_C IS NULL OR 
					ptawt.wAmount_S IS NULL OR
					ptawt.wAmount_I IS NULL OR 
					ptawt.wAmount_CI IS NULL OR 
					ptawt.wAmount_MI IS NULL OR
					ptawt.wGuid IS NULL OR 
					ptawt.wChipGuid IS NULL OR 
					ptawt.wIOUGuid IS NULL OR
					ptawt.wUpdBy IS NULL OR 
					ptawt.wUpdDt IS NULL OR 
					ptawt.wRemark IS NULL OR
					ptawt.wAuthBy IS NULL OR
					ptawt.wCapitalType IS NULL OR
					ptawt.wStatus IS NULL))
		BEGIN
			SET @pErrCode = 1007
			SET @pErrMsg = 'ERR_RECORD_CANNOT_BE_NULL'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 8. Check Record can not be updated. (wUpdBy,wUpdDt,wRemark,wAuthBy can be updated)
		IF EXISTS (SELECT 1 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran ptawt
			LEFT JOIN telb.eTelebetAgentWalletTran  tawt ON tawt.RowID = ptawt.RowID
			WHERE ptawt.RecordState = 'U' AND
					tawt.wStatus = 'C' AND
					(ptawt.wCompNo <> tawt.wCompNo OR
					ptawt.wCageCodeIn <> tawt.wCageCodeIn OR
					ptawt.wDate <> tawt.wDate OR
					ptawt.wShift <> tawt.wShift OR
					ptawt.wCurDateTime <> tawt.wCurDateTime OR 
					ptawt.wAgentCodeIn <> tawt.wAgentCodeIn OR 
					ptawt.wTranType <> tawt.wTranType OR 
					ptawt.wActionType <> tawt.wActionType OR 
					ptawt.wType <> tawt.wType OR 
					ptawt.wCurrCode <> tawt.wCurrCode OR 
					ptawt.wRatio <> tawt.wRatio OR 
					ptawt.wAmount <> tawt.wAmount OR 
					ptawt.wAmount_C <> tawt.wAmount_C OR 
					ptawt.wAmount_S <> tawt.wAmount_S OR
					ptawt.wAmount_I <> tawt.wAmount_I OR 
					ptawt.wAmount_CI <> tawt.wAmount_CI OR 
					ptawt.wAmount_MI <> tawt.wAmount_MI OR
					ptawt.wGuid <> tawt.wGuid OR 
					ptawt.wChipGuid <> tawt.wChipGuid OR 
					ptawt.wIOUGuid <> tawt.wIOUGuid OR
					ptawt.wCapitalType <> tawt.wCapitalType OR
					ptawt.wStatus <> tawt.wStatus))
		BEGIN
			SET @pErrCode = 1008
			SET @pErrMsg = 'ERR_RECORD_CANNOT_BE_UPDATED'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 9. Check Ratio and Currcode is not mapping.
		IF (SELECT COUNT(1) 
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			LEFT JOIN telb.eTelebetAgentWalletTran otawt ON otawt.RowID = tawt.RowID
			WHERE (tawt.wCurrCode = 'HKD' AND tawt.wTranType = 'CS' AND (CAST(tawt.wRatio AS INT) NOT IN(0,50,80,86) OR (CAST(ISNULL(otawt.wRatio,0) AS INT) != 86 AND CAST(tawt.wRatio AS INT) = 86))) OR
				  (tawt.wCurrCode = 'HKD' AND tawt.wTranType = 'CR' AND CAST(tawt.wRatio AS INT) NOT IN(0,50,80,86)) OR
				  (tawt.wCurrCode = 'CNY' AND tawt.wTranType = 'CS' AND (CAST(tawt.wRatio AS INT) NOT IN(0,50,85,88) OR (CAST(ISNULL(otawt.wRatio,0) AS INT) != 88 AND CAST(tawt.wRatio AS INT) = 88))) OR
				  (tawt.wCurrCode = 'CNY' AND tawt.wTranType = 'CR' AND CAST(tawt.wRatio AS INT) NOT IN(0,50,85,88))) > 0
		BEGIN
			SET @pErrCode = 1009
			SET @pErrMsg = 'ERR_RATIO_CURRCODE_NOT_MAPPING'
			RAISERROR(@pErrMsg,16,1)
		END

		--Insert data的時候如果wGuid為空,要Gen一下新的
		IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessTelebetAgentWalletTran WHERE RecordState = 'I' AND ISNULL(wGuid,'') = '')
		BEGIN
			UPDATE #sDataSet_SetProcessTelebetAgentWalletTran
			SET wGuid = @sGuid
			WHERE RecordState = 'I' AND 
				  ISNULL(wGuid,'') = ''
		END

		--如果wIOUGuid不為空update eTelebetAgentWalletTran wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,因為插入的時候不會有wIOUGuid的,所以不需要處理, 
		IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessTelebetAgentWalletTran WHERE RecordState = 'U' AND ISNULL(wIOUGuid,'') <> '')
		BEGIN
			;WITH cteAmount AS (
				SELECT 
					ptawt.RowID,
					MAX(ptawt.wAmount) AS wAmount,
					MAX(ptawt.wRatio) AS wRatio,
					SUM(CASE WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM') THEN iou.wAmount ELSE 0 END) AS wAmount_S, -- 'HOLD_STORE' 計入CASH
 					SUM(CASE WHEN iou.wRollSource IN ('IOU') THEN iou.wAmount ELSE 0 END) AS wAmount_I,
					SUM(CASE WHEN iou.wRollSource IN ('CIO') THEN iou.wAmount ELSE 0 END) AS wAmount_CI,
					SUM(CASE WHEN iou.wRollSource IN ('MTHINT') THEN iou.wAmount ELSE 0 END) AS wAmount_MI
				FROM #sDataSet_SetProcessTelebetAgentWalletTran ptawt
				LEFT JOIN eIOUTran iou ON iou.wGuid = ptawt.wIOUGuid
				WHERE iou.wTranType IN ('SO', 'IO', 'CIO','PO') AND
						ptawt.RecordState = 'U' AND
						ISNULL(ptawt.wIOUGuid,'') <> ''
				GROUP BY ptawt.RowID
			),cteAllAmount AS(
				SELECT ca.RowID, (ca.wAmount - (ISNULL(ca.wAmount_S,0) + ISNULL(ca.wAmount_I,0) + ISNULL(ca.wAmount_CI,0) + ISNULL(ca.wAmount_MI,0))/(1 - ca.wRatio/100)) AS wAmount_C , 
						(ca.wAmount_S/(1 - ca.wRatio/100)) AS wAmount_S, (ca.wAmount_I/(1 - ca.wRatio/100)) AS wAmount_I, (ca.wAmount_CI/(1 - ca.wRatio/100)) AS wAmount_CI, (ca.wAmount_MI/(1 - ca.wRatio/100)) AS wAmount_MI
				FROM cteAmount ca
			)

			UPDATE tawt
			SET tawt.wAmount_C = ISNULL(aa.wAmount_C,0), tawt.wAmount_S = ISNULL(aa.wAmount_S,0), 
				tawt.wAmount_I = ISNULL(aa.wAmount_I,0), tawt.wAmount_CI = ISNULL(aa.wAmount_CI,0), 
				tawt.wAmount_MI = ISNULL(aa.wAmount_MI,0)
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
			INNER JOIN cteAllAmount aa ON aa.RowID = tawt.RowID

		END

		--如果wChipGuid不為空update eTelebetAgentWalletTran wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI 20180404
		IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessTelebetAgentWalletTran WHERE RecordState = 'U' AND ISNULL(wChipGuid,'') <> '' )
		BEGIN

			--Check ChipTran GUID EXISTS
			IF ((SELECT COUNT(*)
			FROM #sDataSet_SetProcessTelebetAgentWalletTran ptawt
			INNER JOIN dbo.eChipTran ct ON ptawt.wChipGuid = ct.wGuid
			WHERE ptawt.RecordState = 'U' AND ISNULL(wChipGuid,'') <> '' ) = 0)
			BEGIN
				SET @pErrCode = 1006
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST'
				RAISERROR(@pErrMsg,16,1)
			END

			
			-- 參考[spa].[SetTelebetTranDtl] 

		   --因為卡錢,即存款 wAmount = wAmount_C 所以直接Update  2018-04-26
		  ;WITH cteTotalChip AS(
				SELECT SUM(ISNULL(c.wCashChip,0)) AS wAmount_C, tmp.RowID --因為卡錢,即存款 wAmount = wAmount_C 所以直接Update  2018-04-26
	  			FROM #sDataSet_SetProcessTelebetAgentWalletTran tmp
					INNER JOIN telb.eTelebetAgentWalletTran ett ON tmp.RowID = ett.RowID
					INNER JOIN dbo.eChipTran AS c ON tmp.wChipGuid = c.wGuid AND  c.wIsInternal = 'N'  AND c.wTranType = 'CS'
					WHERE tmp.wCapitalType = 'CHIPB' AND ISNULL(tmp.wChipGuid,'') <> '' 
					GROUP BY tmp.RowID
			  )
			UPDATE tmp 
			SET wAmount_C = c.wAmount_C/ (1- tmp.wRatio/100)
			FROM #sDataSet_SetProcessTelebetAgentWalletTran tmp
			INNER JOIN  cteTotalChip AS c ON tmp.RowID = c.RowID;
	
		END

		SELECT @pXML = (SELECT tawt.RowID, tawt.wCompNo, tawt.wCageCodeIn, tawt.wDate, tawt.wShift, tawt.wCurDateTime,
								tawt.wAgentCodeIn, tawt.wTranType, tawt.wActionType, tawt.wType, tawt.wCurrCode, tawt.wRatio,
								tawt.wAmount, tawt.wAmount_C, tawt.wAmount_S, tawt.wAmount_I, tawt.wAmount_CI, tawt.wAmount_MI,
								tawt.wGuid, tawt.wChipGuid, tawt.wIOUGuid, tawt.wUpdBy, tawt.wUpdDt, tawt.wRemark, tawt.wAuthBy,
								tawt.wCapitalType, tawt.wStatus, tawt.RecordState
					FROM #sDataSet_SetProcessTelebetAgentWalletTran tawt
					FOR XML RAW('Record'), ROOT('DataSet'));

		--update eTelebetAgentWalletTran
		EXEC [telb].[SetTelebetAgentWalletTran] @pXML = @pXML,@pMainCompNo = @pMainCompNo, @pTestMode = @pTestMode, @pNonceToken = @pNonceToken,@pRtnTable = @pRtnTable,@pErrCode = @pErrCode OUTPUT,@pErrMsg = @pErrMsg OUTPUT;

		IF(ISNULL(@pErrCode,0) <> 0 AND ISNULL(@pErrMsg,'') <> '')
		BEGIN
			RAISERROR(@pErrMsg,11,1)
		END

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

    EXEC sp_xml_removedocument @sDocHandleProcess;

    IF OBJECT_ID('tempdb..#sDataSet_SetProcessTelebetAgentWalletTran') IS NOT NULL
        DROP TABLE #sDataSet_SetProcessTelebetAgentWalletTran;
END




GO
