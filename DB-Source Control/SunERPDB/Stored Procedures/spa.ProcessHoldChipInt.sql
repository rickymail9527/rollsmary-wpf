SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[ProcessHoldChipInt] (
	@pAgentAppRowID BIGINT,
	@pExaminedBy	BIGINT,
	@pAgentCodeIn   VARCHAR(14),
	@pJsonData		NVARCHAR(MAX),
	@pErrCode		INT = 0	 OUTPUT,
	@pErrMsg		NVARCHAR(1000) OUTPUT
	/*
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(1000);
EXEC [spa].[ProcessHoldChipInt] @pAgentAppRowID = 10000000011476,          -- bigint
                                @pExaminedBy = 1000000124,             -- bigint
                                @pAgentCodeIn = '1000010180',           -- varchar(14)
                                @pJsonData = N'[{"RowID":642,"wYear":"2020","wMonth":"12","wAgentCodeIn":"1000010180","wCurrCode":"CNY","wFxRate":1.053753,"wInterest":39060.0000,"wNormInterst":39060.0000,"wLocationGrp":"philip02"},{"RowID":643,"wYear":"2020","wMonth":"12","wAgentCodeIn":"1000010180","wCurrCode":"HKD","wFxRate":1.000000,"wInterest":8320.0000,"wNormInterst":8320.0000,"wLocationGrp":"mac01"}]',             -- nvarchar(max)
                                @pErrCode = @pErrCode OUTPUT, -- int
                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(1000)
select @pErrCode, @pErrMsg
	*/
)
AS
BEGIN

    DECLARE @TransferCentreResult AS TABLE
    (
        TranID INT,
        DtlID INT,
        wTranSeq INT,
        wTranSubSeq INT,
        wTransferTranType VARCHAR(6),
        wTranType VARCHAR(6),
        wTransferType VARCHAR(20),
        wType VARCHAR(10),
        wStoreType VARCHAR(10),
        wRefNo VARCHAR(20),
        RowID BIGINT,
        wTranAgentCodeIn VARCHAR(14),
        wTranAgentCode NVARCHAR(20),
        wTranAgentCode_Display NVARCHAR(30),
        wRelateAgentCodeIn VARCHAR(14),
        wRelateAgentCode NVARCHAR(20),
        wCompNo INT,
        wCompCName NVARCHAR(20),
        wLocationGrp VARCHAR(15),
        wCageCodeIn VARCHAR(14),
        wCageCName NVARCHAR(30),
        wCounter VARCHAR(2),
        wCurrCode VARCHAR(3),
        wCurDateTime DATETIME2,
        wRemark NVARCHAR(1500),
        wSysRemark NVARCHAR(1500),
        wIsInternalTran CHAR(1),
        wAmount NUMERIC(18, 4),
        wAmountHKD NUMERIC(18, 4),
        wFxRate NUMERIC(12, 6),
        wFxRateToHKD NUMERIC(12, 6),
        wPenalty NUMERIC(18, 4),
        wPenaltyHKD NUMERIC(18, 4),
        wAction CHAR(1),
        wCustomerRID BIGINT,
        wCustomer NVARCHAR(50),
        wPrtPage INT,
        wGuid VARCHAR(30)
    );
    --SELECT * FROM  @Result	RETURN
	--RETURN;
	
	SELECT @pErrCode = 0,
        @pErrMsg = '';

	--  Set Transfer From SB  RECORD
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
		0 AS wCompNo,
		CAST('' AS VARCHAR(14)) AS wCageCodeIn, 
	    *
	INTO
	    #sDataSet_HoldChipIntData
	FROM OPENJSON(@pJsonData) 
	WITH (
		RowID			BIGINT,
		wYear			VARCHAR(4),
		wMonth			VARCHAR(2),
		wAgentCodeIn	VARCHAR(14),
		wCurrCode		VARCHAR(3),
		wFxRate			NUMERIC(18,4),
		wInterest		NUMERIC(18,4),
		wNormInterst	NUMERIC(18,4),
		wLocationGrp	VARCHAR(15)
	)
	--SELECT * FROM #sDataSet_HoldChipIntData
	
	--- CHECKING
	IF (SELECT COUNT(1) 
		FROM #sDataSet_HoldChipIntData sdshcid
		LEFT JOIN Rollsmary.dbo.eChipIntTmp ecit
			ON ecit.RowID = sdshcid.RowID
		WHERE ecit.RowID IS NULL
		) > 0
	BEGIN 
		SET @pErrCode = 1
		SET @pErrMsg = 'Invalid Data'
		RETURN;
	END

	IF (SELECT COUNT(1) 
		FROM #sDataSet_HoldChipIntData sdshcid
		LEFT JOIN Rollsmary.dbo.eChipIntTmp ecit
			ON ecit.RowID = sdshcid.RowID
		WHERE ecit.wRecType <> 'HOLD_INT' OR ecit.wRecType = 'C'
		) > 0
	BEGIN 
		SET @pErrCode = 1
		SET @pErrMsg = 'Invalid Data'
		RETURN;
	END

	--- End CHECKING

	-- UPDATE CompNo and CageCodeIn
	;WITH cteMain
	AS (
		SELECT mc.wLocationGrp,
			mc.wCompNo
		FROM RollsMary.dbo.mCompany mc
		WHERE mc.wMain = 1
			AND mc.wStatus = 'A'
		),
	cteNotMain
	AS (
		SELECT mc.wLocationGrp,
			mc.wCompNo
		FROM RollsMary.dbo.mCompany mc
		WHERE mc.wMain != 1
			AND mc.wStatus = 'A'
			AND mc.wSortSeq IN (
				SELECT MIN(mc2.wSortSeq)
				FROM RollsMary.dbo.mCompany mc2
				WHERE mc2.wMain != 1
					AND mc2.wStatus = 'A'
				GROUP BY mc2.wLocationGrp
				)
		GROUP BY mc.wLocationGrp,
			mc.wCompNo
		),
	cteCompany
	AS (
		SELECT *
		FROM cteNotMain
		WHERE wLocationGrp NOT IN (
				SELECT cm.wLocationGrp
				FROM cteMain cm
				)

		UNION

		SELECT *
		FROM cteMain cm
	)
	--SELECT * FROM cteCompany
	Update ti SET ti.wCompNo = cc.wCompNo, ti.wCageCodeIn = mc.wCageCodeIn
	From #sDataSet_HoldChipIntData ti 
	INNER JOIN cteCompany cc ON cc.wLocationGrp = ti.wLocationGrp 
	INNER JOIN RollsMary.dbo.mCage mc ON cc.wCompNo = mc.wCompNo AND mc.wCageCode = '001'

	--Jay Request 如果 LINEGRP 係無野而係星際度做回贈 就把個澳門回贈 由星際轉做中央
	Update ti SET wCompNo = 95, wCageCodeIn = '9500000001'
	From #sDataSet_HoldChipIntData ti WHERE ti.wLocationGrp = 'mac01'

	-- Nick: 2018-05-01, 因為馬尼拉TWD問題, 由晨麗1轉做菲律賓中央帳房
	-- 2020-09-29 OP#38622 [Cage] 菲律賓存入場館更改
	Update ti SET wCompNo = 41, wCageCodeIn = '4100000001'
	From #sDataSet_HoldChipIntData ti WHERE ti.wLocationGrp = 'philip02'
	
	--SELECT * FROM #sDataSet_HoldChipIntData

	DECLARE @sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(95,'HCI'),
			@sBeginTranCount INT = 0,
	        @sXMLStr NVARCHAR(MAX) = '',
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sLoopCnt INT,
			@sLoopIndex INT = 1

	DECLARE @sHoldIntAgentCodeIn varchar(14) = ''
	SELECT @sHoldIntAgentCodeIn = wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'SYSHOLDINT_ACC'
	
	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
	    IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
		END
		SELECT @sLoopCnt = COUNT(1), @sLoopIndex = 1 FROM #sDataSet_HoldChipIntData 
			
		SET @sXMLStr = N'';
			
		WHILE (@sLoopIndex <= @sLoopCnt)
		BEGIN
			SET @sXMLStr =
			(
				SELECT
					(
						SELECT wMainCompNo = ert.wCompNo,
								wMainCageCodeIn = ert.wCageCodeIn,
								wMainCounter = 1,
								wCompNo = ert.wCompNo,
								wCageCodeIn = ert.wCageCodeIn,
								wCounter = 1,
								wUpdBy = 1000000000,
								wAuthBy = 1000000000,
								wDepositor = ma.wCName,
								wCustomerRid = 0,
								wIDNo = '',
								wFuncCd = 'spa.ProcessHoldChipInt',
								wAgentCodeIn = ert.wAgentCodeIn,
								wSearchOverSea = 'N'
						FROM #sDataSet_HoldChipIntData ert
							INNER JOIN RollsMary.dbo.mAgent ma
								ON ert.wAgentCodeIn = ma.wAgentCodeIn
						WHERE ert.wRowNum = @sLoopIndex
						FOR XML RAW('TransferModel'), TYPE
					),
					(
						SELECT RunData = 'Y',
								TranID = '1',
								DtlID = '1',
								wTranSeq = '1',
								RowID = 0,
								wAgentCodeIn = @sHoldIntAgentCodeIn,--HOLD 息卡,
								wTransferTranType = 'FROM',
								wTransferType = 'CHIP',
								wType = 'B',
								wCompNo = ert.wCompNo,               
								wCageCodeIn = ert.wCageCodeIn,          
								wCounter = '1',
								wAmount = ert.wInterest,
								wCurrCode = ert.wCurrCode, 
								wFxRate = 1,               
								wFxRateToHKD = ert.wFxRate,
								wRefNo = '',
								wRemark = N'審批回贈申請',
								wSysRemark = N'審批回贈申請'
						FROM #sDataSet_HoldChipIntData ert
						WHERE ert.wRowNum = @sLoopIndex
						FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
						SELECT DtlID = '1',
								wStoreType = 'WIN_N',
								wIsInterest = 'Y',
								wInterestYearMth = CONCAT(ert.wYear,ert.wMonth)
						FROM #sDataSet_HoldChipIntData ert
						WHERE ert.wRowNum = @sLoopIndex
						FOR XML RAW('ChipTranDtl'), TYPE
					),
					(
						SELECT RunData = 'Y',
								TranID = '1',
								DtlID = '2',
								wTranSeq = '2',
								RowID = 0,
								wAgentCodeIn = ert.wAgentCodeIn,
								wTransferTranType = 'TO',
								wTransferType = 'CHIP',
								wType = 'B',
								wCompNo = ert.wCompNo,
								wCageCodeIn = ert.wCageCodeIn,
								wCounter = '1',
								wAmount = ert.wInterest,
								wCurrCode = ert.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = ert.wFxRate,
								wRefNo = '',
								wRemark = N'審批回贈申請',
								wSysRemark = N'審批回贈申請'
						FROM #sDataSet_HoldChipIntData ert
						WHERE ert.wRowNum = @sLoopIndex
						FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
						SELECT DtlID = '2',
								wStoreType = 'WIN_N',
								wIsInterest = 'Y',
								wInterestYearMth = CONCAT(ert.wYear,ert.wMonth)
						FROM #sDataSet_HoldChipIntData ert
						WHERE ert.wRowNum = @sLoopIndex
						FOR XML RAW('ChipTranDtl'), TYPE
					)
				FOR XML PATH('DataSet')
			);

			--SELECT @sXMLStr
			INSERT INTO @TransferCentreResult
			(
				TranID,
				DtlID,
				wTranSeq,
				wTranSubSeq,
				wTransferTranType,
				wTranType,
				wTransferType,
				wType,
				wStoreType,
				wRefNo,
				RowID,
				wTranAgentCodeIn,
				wTranAgentCode,
				wTranAgentCode_Display,
				wRelateAgentCodeIn,
				wRelateAgentCode,
				wCompNo,
				wCompCName,
				wLocationGrp,
				wCageCodeIn,
				wCageCName,
				wCounter,
				wCurrCode,
				wCurDateTime,
				wRemark,
				wSysRemark,
				wIsInternalTran,
				wAmount,
				wAmountHKD,
				wFxRate,
				wFxRateToHKD,
				wPenalty,
				wPenaltyHKD,
				wAction,
				wCustomerRID,
				wCustomer,
				wPrtPage
			)
			EXEC RollsMary.spa.SetTransferCentre @sXMLStr,
										'N', --@pTryRun,
										'',
										'Y',
										@sUUID OUTPUT,
										@pErrCode OUTPUT,
										@pErrMsg OUTPUT;
				
			SELECT @pErrCode, @pErrMsg
			IF @pErrCode != 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			SET @sLoopIndex = @sLoopIndex + 1
		END
			
		IF @pErrCode = 0
		BEGIN
			-- Update eChipIntTmp wBatch
			UPDATE ecit
			SET ecit.wBatch = @sUUID, ecit.wStatus = 'C'
			FROM #sDataSet_HoldChipIntData sdshcid
			INNER JOIN Rollsmary.dbo.eChipIntTmp ecit
				ON ecit.RowID = sdshcid.RowID

			-- Call SMS
			DECLARE @sRowID BIGINT
			SELECT TOP 1 @sRowID = s.RowID FROM #sDataSet_HoldChipIntData s
			EXEC RollsMary.spa.SetQueProcsChipIntTmpBatchNo_App @pChipIntTmpRowID = @sRowID,        -- bigint
																@pBatchNo = @sUUID,              -- nvarchar(30)
																@pErrCode = @pErrCode OUTPUT, -- int
																@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	

			-- Update Rebate application RecStatus to M
			EXEC apiSet.SUN_SetAgentApplication @pAgARowID = @pAgentAppRowID,
												@pAgARecType = 'REBATE_APP',
												@pAgASubRecType = 'REBATE_APP',
												@pAgAExecutedBy = @pExaminedBy,
												@pAgAAgentCodeIn = @pAgentCodeIn,
												@pAgARecStatus = 'M',
												@pAgAAppliedReason = NULL,
												@pAgAExaminedReason = NULL,
												@pAgADeptRemark = N'',
												@pActionType = 'U',
												@pIsExamined = 0,
												@pMainCompNo = 95,
												@pIndividualJson = NULL,
												@pDtlJson = NULL,
												@pNeedReturnResult = 0,
												@pTestMode = 0,
												@pErrCode = @pErrCode OUTPUT,
												@pErrMsg = @pErrMsg OUTPUT
			--SELECT @pErrCode, @pErrMsg
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;

        ---- Write Log
        --EXEC spa.WriteErrorLog @pMainCompNo,
        --                       @pMainCompNo,
        --                       @sProcedureName,
        --                       @pErrMsg,
        --                       @sRtnCodeLog OUTPUT,
        --                       @sErrMessageLog OUTPUT;
    END CATCH;
	
	IF object_id('tempdb..#sDataSet_HoldChipIntData') IS NOT NULL
		DROP TABLE #sDataSet_HoldChipIntData

END

GO
