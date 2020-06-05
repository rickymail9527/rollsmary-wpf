SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetTran]
/*
	版面: 客人轉碼確認, API
*/
(
    @pXML					XML,
	@pXMLCheckOutData		XML,
    @pActionType			CHAR(1), -- I(Insert)/O(Fund_Out Request)/P(Fund_Out Process)/E(Exit)/R(ROLLING)/X(Exchange)/C(RollBack),M(MTH_END_SETTLE)
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pTelebetTranRid		BIGINT OUTPUT,
	@pTelebetTranDtlRid		BIGINT OUTPUT

	/*	
		--New Customer and buy chip
		exec [spa].[SetProcessTelebetTran] 
			@pXML = '<DataSet>
		  <Record wCompNo="10" wCageCodeIn="1000000001" wType="BUYCHIP" wCurrCode="HKD" wAgentCodeIn="1000049270" wCustomerRid="26000000010033" wTelbTranVer="2" wAmount="100000" wWinLossAmt="0" wRollTranRid="0" wUpdBy="1000000000"/>
		</DataSet>', -- xml
			@pActionType = 'I', -- char(1)
			@pUpdBy = '1000000000',
			@pMainCompNo = 10, -- int
			@pNonceToken = null, -- varchar(64)
			@pErrCode = 0, -- int
			@pErrMsg = N'', -- nvarchar(200)
			@pTelebetTranRid = 0 -- bigint
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eTelebetTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sDocHandle				INT

	DECLARE 
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),  
		@sAgentCodeIn			VARCHAR(14),
		@sDate					DATE,
		@sShift					CHAR(1),
		@sCustomerRID			BIGINT,      
		@sTelebetTranRid		BIGINT,      
		@sLastRequestRid		BIGINT,   
		@sXMLStr				NVARCHAR(MAX),	-- For Update Record
		@sCustCurrCode			VARCHAR(3),
		@sMainCageCodeIn		varchar(14)

	DECLARE 
		@sIsNewCustomer			BIT = 0,
        @sHasTelebetTran		BIT = 0,
		@sHasBuyChipRequest		BIT = 0
        
	DECLARE @sSessionID BIGINT
	DECLARE @sTotTableCheckOutAmt DECIMAL(18,4)
	DECLARE @sTotRollingAmt DECIMAL(18,4)
	DECLARE @sBPlayRefNo VARCHAR(30)
	DECLARE @sBPlayTranDtlRid BIGINT
	DECLARE @sIsNewFlow VARCHAR(1) = 'N'
	DECLARE @sCheckSumNotMatchCount INT = 0

    DECLARE @sReturnRowID TABLE (
    	wCustomerRid			BIGINT,
		wTelebetTranRid			BIGINT
    )

	CREATE TABLE #sTelebetTableBal (
		wSessionID		BIGINT,
		wTableBal		NUMERIC(18,4)
	)

	CREATE TABLE #sCustCurTableBal (
		wSessionID		BIGINT,
		wCurTableBal		NUMERIC(18,4)
	)
	
	--DECLARE @vLogInfo NVARCHAR(4000)
	--SET @vLogInfo = CONCAT('pXML=', CAST(@pXML AS NVARCHAR(1000))
	--				,'pXMLCheckOutData=', CAST(@pXMLCheckOutData AS NVARCHAR(4000))
	--				);
	--dbml 
	/*
	SELECT wCustomerRid ,
           wTelebetTranRid
	FROM @sReturnRowID
	RETURN;
    --*/
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
    -- 
    SELECT
    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
        *
    INTO
    	#sDataSetProcess
    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wCustomerID NVARCHAR(50),
		wCustomerRid bigint,
		wType VARCHAR(20),
		wAmount NUMERIC(18, 4),
		wAmount_C NUMERIC(18,4),
		wAmount_S NUMERIC(18,4),
		wAmount_I NUMERIC(18,4),
		wAmount_CI NUMERIC(18,4),
		wAmount_MI NUMERIC(18,4),
		wCurrCode varchar(3),
		wChipCode varchar(10),
		wWinLossAmt NUMERIC(18, 4),
		wSysStage VARCHAR(5),
		wSysStatus CHAR(1),
		wTelbTranVer int,
		wTelebetTranRid BIGINT,
		wRollTranRid BIGINT,
		wSessionID bigint,
		wGuid VARCHAR(30),
		wUpdBy BIGINT,
		wAgentTotCustCurTableBal_HKD numeric(18,4),
		wAgentTotCustCurTableBal_CNY numeric(18,4),
		wAgentTotCustCurTableBal_PHP numeric(18,4),
		wRatio NUMERIC(18,4),
		wWithdrawal_Capital NUMERIC(18,4),
		wWithdrawal_Win NUMERIC(18,4),
		wRefRid BIGINT,
		wZoneCD VARCHAR(5),
		wCustCurTableBal numeric(18,4)
    )

	--------------------------------------------------------
	-- Normal local use varable
	--SELECT @sAgentCodeIn = mst.wValue 
	--FROM dbo.mSysTable mst
	--WHERE mst.wItemCode = 'CUST_EXTERNAL_ROLLING_AGENT'

	SELECT @sDate = ecs.wDate,
		@sShift = ecs.wShift 
	FROM dbo.eCompShift ecs
	INNER JOIN #sDataSetProcess sdsp
		ON sdsp.wCompNo = ecs.wCompNo AND sdsp.wCageCodeIn = ecs.wCageCodeIn
	WHERE ecs.wComplete = 0

	SELECT TOP 1 @sMainCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @pMainCompNo
	
	SELECT TOP 1 @sIsNewFlow = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_EASYBET_V2'
	--------------------------------------------------------
	/* 
		Checking
		1. Check CompNo is not exist.
		2. Check CageCodeIn is not exist.
		3. Check customer is not exist.
		4. Check current customer rolling request table.
		5. Check playexit action cannot repeat.
		6. Check currency code
		7. Check sessionID does not exit
		8. Check sysStage is 1 to fund_in
		9. Check exchange record
		10. Check exchange not exist
		11. Check sysStage is 8 to add Rolling tran
		12. Check tran already EXIT
		13. Check play exit SysStage
		14. Check play exit holdcard exist
		15. Check fundout request rowid duplicate.
		16. Check same sessionID just only one active FundOut request.
		17. Check allow EasyBet comp and cage
		18. Check Fund_Out not complete, can not Fund_In
		19. Check Fund_In not complete, can not Fund_Out
		20. Check sum
	*/
	--------------------------------------------------------
	-- 1. Check CompNo is not exist.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCompany mc 
			ON mc.wCompNo = sdsp.wCompNo) = 0 
		AND
			@pActionType = 'I'
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_COMP_NOT_EXIST'
		RETURN;
	END

	-- 2. Check CageCodeIn is not exist.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCage mc 
			ON mc.wCompNo = sdsp.wCompNo AND mc.wCageCodeIn = sdsp.wCageCodeIn) = 0
		AND
			@pActionType = 'I'
	BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = 'ERR_CAGE_NOT_EXIST'
		RETURN;
	END

	-- 3. Check customer does not exist
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc
			ON mc.RowID = sdsp.wCustomerRid) = 0
	BEGIN

		SELECT TOP 1 @sCustomerRID = mc.RowID, @sCustCurrCode = mc.wTelbCurrCode
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc
			ON mc.wTelbCustomerID = sdsp.wCustomerID

	END
	ELSE
	BEGIN

		SELECT TOP 1 @sCustomerRID = sdsp.wCustomerRid, @sCustCurrCode = mc.wTelbCurrCode
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.mCustomer mc ON sdsp.wCustomerRid = mc.RowID
	END

	-- 4. Check current customer rolling request table
	IF (SELECT COUNT(1) 
		FROM dbo.eTelebetTran ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
		) > 0
	BEGIN 
		SET @sHasTelebetTran = 1

		SELECT @sTelebetTranRid = ecer.RowID
		FROM dbo.eTelebetTran ecer
		WHERE ecer.wStatus = 'O'
			AND ecer.wCustomerRid = @sCustomerRID
	END

	IF (@pActionType <> 'I')
	BEGIN
		SELECT @sTelebetTranRid = ett.RowID,
			@sCustomerRID = ett.wCustomerRid 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.eTelebetTran ett
			ON ett.wSessionID = sdsp.wSessionID
	END 

	-- 5. Check playexit action cannot repeat.
	IF (SELECT COUNT(1) 
		FROM #sDataSetProcess sdsp
		INNER JOIN dbo.eTelebetTran ecer
			ON ecer.wCompNo = sdsp.wCompNo AND ecer.wCageCodeIn = sdsp.wCageCodeIn
		INNER JOIN dbo.eTelebetTranDtl ecerd
			ON ecerd.wTelebetTranRid = ecer.RowID
		WHERE ecerd.wTelebetTranRid = @sTelebetTranRid
			AND ecerd.wType IN ('PLAYEXIT')
		) > 0
	BEGIN 
		SET @pErrCode = 0
		SET @pErrMsg = ''

		RETURN;
	END

	-- 6. Check currency code
	IF (SELECT TOP 1 wCurrCode FROM #sDataSetProcess) <> @sCustCurrCode BEGIN
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_INCORRECT_CURRCODE'

		RETURN;
	END

	-- 7. Check sessionID does not exit
	IF (
			(@pActionType <> 'I')
			AND (
				SELECT COUNT(1)
				FROM #sDataSetProcess s
				INNER JOIN eTelebetTran ttb
					ON ttb.wSessionID = s.wSessionID
				) = 0
			)
	BEGIN
		SET @pErrCode = 1007
		SET @pErrMsg = 'ERR_SESSION_ID_NOT_EXIST'

		RETURN;
	END

	-- 8. Check sysStage is 1 to fund_in
	--IF (@sHasTelebetTran = 1 AND @sHasBuyChipRequest = 0) BEGIN
	IF (@sHasTelebetTran = 1 AND @pActionType = 'I') BEGIN
		IF (SELECT TOP 1 ett.wSysStage FROM #sDataSetProcess s
				INNER JOIN dbo.eTelebetTran ett ON s.wSessionID = ett.wSessionID) <> (CASE WHEN (@sIsNewFlow = 'Y') THEN '203' ELSE '3' END) BEGIN
			
			SET @pErrCode = 1008
			SET @pErrMsg = 'ERR_STAGE_CANNOT_FUND_IN'

			RETURN;
				
			END
	END

	-- 9. Check exchange record
	IF (
			@pActionType = 'X'
			AND (
				SELECT COUNT(1)
				FROM #sDataSetProcess s
				INNER JOIN dbo.eTelebetTran ett
					ON s.wSessionID = ett.wSessionID
				WHERE ett.wSysStage <> (CASE WHEN (@sIsNewFlow = 'Y') THEN '208' ELSE '8' END)
				) = 1
			)
	BEGIN
		SET @pErrCode = 1009
		SET @pErrMsg = 'ERR_EXCHANGE'

		RETURN;
	END

	-- 10. Check exchange not exist
	IF (
			@pActionType = 'C'
			AND (
				SELECT COUNT(1)
				FROM #sDataSetProcess s
				INNER JOIN dbo.eTelebetTran ett
					ON s.wSessionID = ett.wSessionID
				WHERE ett.wSysStage <> (CASE WHEN (@sIsNewFlow = 'Y') THEN '209' ELSE '9' END)
				) = 1
			)
	BEGIN
		SET @pErrCode = 1010
		SET @pErrMsg = 'ERR_NOT_EXIST_EXCHANGE'

		RETURN;
	END

	-- 11. Check sysStage is 8 to add Rolling tran
	IF (
			@pActionType = 'R'
			AND (
				SELECT COUNT(1)
				FROM #sDataSetProcess s
				INNER JOIN dbo.eTelebetTran ett
					ON s.wSessionID = ett.wSessionID
				INNER JOIN dbo.eTelebetTranDtl ettd
					ON ettd.wTelebetTranRid = ett.RowID
				WHERE ettd.wType = 'ROLLING'
				) > 0
			)
	BEGIN
		SET @pErrCode = 1011
		SET @pErrMsg = 'ERR_ROLLING'

		RETURN;
	END

	-- 12. Check tran already EXIT
	IF (@pActionType = 'E'
		AND (SELECT COUNT(1) FROM #sDataSetProcess s
		INNER JOIN dbo.eTelebetTran ett ON s.wSessionID = ett.wSessionID
				INNER JOIN dbo.eTelebetTranDtl ettd ON ett.RowID = ettd.wTelebetTranRid AND ettd.wType = 'PLAYEXIT') > 0)
	BEGIN
		SET @pErrCode = 1012
		SET @pErrMsg = 'ERR_ALREADY_EXIT'

		RETURN;
	END

	-- 13. Check play exit SysStage
	IF (@pActionType = 'E' AND 
		(SELECT COUNT(1) FROM #sDataSetProcess s
		INNER JOIN dbo.eTelebetTran ett 
			ON s.wSessionID = ett.wSessionID 
		WHERE ett.wSysStage <> (CASE WHEN (@sIsNewFlow = 'Y') THEN '203' ELSE '3' END)) > 0
		)
	BEGIN
		SET @pErrCode = 1013
		SET @pErrMsg = 'ERR_SYS_STAGE'
	END 

	-- 14. Check play exit holdcard exist
	IF ((@pActionType = 'E' OR (@sHasTelebetTran = 1 AND @pActionType = 'I'))
		AND (SELECT COUNT(1) FROM #sDataSetProcess s
		INNER JOIN dbo.eTelebetTran ett ON s.wSessionID = ett.wSessionID
				INNER JOIN dbo.eTelebetTranDtl ettd ON ett.RowID = ettd.wTelebetTranRid AND ettd.wType = 'FUND_IN'
				WHERE ISNULL(ettd.wHoldRefNo,'') = '' AND ettd.wBPlayRefNo <> '') > 0)
	BEGIN
		SET @pErrCode = 1014
		SET @pErrMsg = 'ERR_HOLD_CARD'

		RETURN;
	END

	-- 15. Check fundout request rowid duplicate.
	IF ((@pActionType = 'O') AND 
		(SELECT COUNT(1)
		FROM #sDataSetProcess s
		INNER JOIN dbo.eTelebetTran ett
			ON s.wSessionID = ett.wSessionID
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'FUND_OUT'
		WHERE s.wRefRid = ettd.wRefRid
		) > 0)
	BEGIN
		SET @pErrCode = 1015
		SET @pErrMsg = 'ERR_ALREADY_FUND_OUT'

		RETURN;
	END

	-- 16. Check same sessionID just only one active FundOut request.
	--IF ((@pActionType = 'O') AND 
	--	(SELECT COUNT(1)
	--	FROM #sDataSetProcess s
	--	INNER JOIN dbo.eTelebetTran ett
	--		ON s.wSessionID = ett.wSessionID
	--	INNER JOIN dbo.eTelebetTranDtl ettd
	--		ON ett.RowID = ettd.wTelebetTranRid
	--			AND ettd.wType = 'FUND_OUT'
	--	WHERE ettd.wSysStatus = 'O'
	--	) > 0)
	--BEGIN
	--	SET @pErrCode = 1016
	--	SET @pErrMsg = 'ERR_ALREADY_FUND_OUT'

	--	RETURN;
	--END
	
	-- 17. Check allow EasyBet Comp and Cage
	--IF (
	--		(@pActionType <> 'I')
	--		AND (
	--			SELECT COUNT(1)
	--			FROM #sDataSetProcess s
	--			WHERE s.wCompNo NOT IN (30, 34)
	--			) = 0
	--	)
	--BEGIN
	--	SET @pErrCode = 1017
	--	SET @pErrMsg = 'ERR_WRONG_ZONE'

	--	RETURN;
	--END

	--18. Check Fund_Out not complete
	IF ((@pActionType = 'I') AND 
		(SELECT COUNT(1)
		FROM #sDataSetProcess s
		INNER JOIN dbo.eTelebetTran ett
			ON s.wSessionID = ett.wSessionID
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
				AND ettd.wType = 'FUND_OUT'
		WHERE ettd.wSysStatus = 'O' AND s.wSessionID <> 0
		) > 0)
	BEGIN
		SET @pErrCode = 1018
		SET @pErrMsg = 'ERR_FUND_OUT_NOT_COMPLETE'

		RETURN;
	END

	--19. Check Fund_In not complete, can not Fund_Out
	IF (@pActionType = 'O') BEGIN
		IF (SELECT TOP 1 ett.wSysStage FROM #sDataSetProcess s
				INNER JOIN dbo.eTelebetTran ett ON s.wSessionID = ett.wSessionID) <> (CASE WHEN (@sIsNewFlow = 'Y') THEN '203' ELSE '3' END) BEGIN
			
			SET @pErrCode = 1019
			SET @pErrMsg = 'ERR_STAGE_CANNOT_FUND_OUT'

			RETURN;
				
			END
	END

	-- 20. Check sum
	DECLARE @sIsCheckSum VARCHAR(1) = 'N'
	SELECT @sIsCheckSum = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_SCM_CHECKSUM_ON'

	IF @sIsCheckSum = 'Y' BEGIN
		IF (@pActionType = 'O' OR @pActionType = 'E') BEGIN		
			-- 拎Fund-in, Fund-out同winLoss數
			;WITH cteSessionID AS (
				SELECT DISTINCT sdsp.wSessionID
				FROM #sDataSetProcess sdsp
			)
			,cteTelebetAmtBal AS (
				SELECT 
					eebgh.wSessionID, 
					0 AS wAmountBal,
					SUM(eebgh.wWinlossAmt) AS wWinlossAmt 
				FROM telb.eEasyBetGameHist eebgh
				INNER JOIN cteSessionID sdsp
					ON sdsp.wSessionID = eebgh.wSessionID
				WHERE 
					eebgh.wTranType = 'BH'
				GROUP BY
					eebgh.wSessionID

				UNION ALL
				
				SELECT 
					ett.wSessionID,
					SUM(ettd.wAmount * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmountBal,
					0 AS wWinlossAmt
				FROM dbo.eTelebetTranDtl ettd
				INNER JOIN dbo.eTelebetTran ett
					ON ett.RowID = ettd.wTelebetTranRid
				INNER JOIN cteSessionID sdsp
					ON sdsp.wSessionID = ett.wSessionID
				WHERE 
					ettd.wType IN ('FUND_IN', 'FUND_OUT')
				GROUP BY 
					ett.wSessionID
			)
			INSERT INTO #sTelebetTableBal ( wSessionID, wTableBal )				
			SELECT 
				ctb.wSessionID, 
				SUM(ctb.wAmountBal + ctb.wWinlossAmt) AS wTableBal
			FROM cteTelebetAmtBal ctb
			GROUP BY ctb.wSessionID

			IF (@pActionType = 'O') BEGIN
				INSERT INTO #sCustCurTableBal ( wSessionID, wCurTableBal )
				SELECT 
					sdsp.wSessionID, 
					(SUM(sdsp.wWithdrawal_Capital) + SUM(sdsp.wWithdrawal_Win) + MAX(sdsp.wCustCurTableBal)) AS wCurTableBal
				FROM #sDataSetProcess sdsp
				GROUP BY
					sdsp.wSessionID
			END
			ELSE IF (@pActionType = 'E') BEGIN
				;WITH cteWithdrawal AS (
					SELECT 
						tmp.value('@wSessionID', 'bigint') AS wSessionID,
						tmp.value('@wWithdrawal_Capital', 'NUMERIC(18,4)') AS wWithdrawal_Capital,
						tmp.value('@wWithdrawal_Win', 'NUMERIC(18,4)') AS wWithdrawal_Win
					FROM @pXMLCheckOutData.nodes('/DataSet/Record') AS T (tmp)
					WHERE 
						tmp.value('@wIsExit', 'CHAR(1)') = 'Y'
				)
				INSERT INTO #sCustCurTableBal ( wSessionID, wCurTableBal )
				SELECT 
					cw.wSessionID, 
					SUM(cw.wWithdrawal_Capital + cw.wWithdrawal_Win) AS wCurTableBal
				FROM cteWithdrawal cw
				GROUP BY 
					cw.wSessionID
			END

			SELECT @sCheckSumNotMatchCount = COUNT(scctb.wSessionID) FROM #sTelebetTableBal sttb
			INNER JOIN #sCustCurTableBal scctb
				ON scctb.wSessionID = sttb.wSessionID
			WHERE sttb.wTableBal <> scctb.wCurTableBal

			DECLARE @sAmountBal NUMERIC(18,4), @cSessionID BIGINT
			SELECT TOP 1 @sAmountBal = sttb.wTableBal, @cSessionID = sttb.wSessionID FROM #sTelebetTableBal sttb
		
			IF (@sCheckSumNotMatchCount > 0) BEGIN
				SET @pErrCode = 7081
				SET @pErrMsg = 'Check sum not match, (' + CAST(@cSessionID AS VARCHAR(10)) + ' : ' + CAST(@sAmountBal AS VARCHAR(20)) + ')'
			
				RETURN;
			END
		END 
	END
	

	--------------------------------------------------------
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		--------------------------------------------------------

		IF @pActionType = 'I'
		BEGIN
			--Add New Customer buy chip record (header and details)
			IF (@sHasTelebetTran = 0 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--New Buychip request
				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo,
							s.wCageCodeIn,
							@sDate AS wDate,
							@sShift AS wShift,
							@sNow AS wCurDateTime,
							s.wAgentCodeIn AS wAgentCodeIn,
							@sCustomerRID AS wCustomerRid,
							s.wTelbTranVer,
							ISNULL(s.wSessionID, 0) AS wSessionID,
							s.wRollTranRid AS wRollTranRid,
							s.wCurrCode AS wCurrCode,
							s.wChipCode AS wChipCode,
							0 AS wTotRollingAmt,
							0 AS wTotWinLoss, 
							'O' AS wStatus,
							(CASE WHEN (@sIsNewFlow = 'Y') THEN ISNULL(s.wSysStage, '201') ELSE '1' END) AS wSysStage,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt,
							s.wRatio AS wRatio
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				
				EXEC [spa].[SetTelebetTran] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo AS wCompNo,
							s.wCageCodeIn AS wCageCodeIn,
							@sTelebetTranRid AS wTelebetTranRid,
							@sNow AS wCurDateTime,
							'FUND_IN' AS wType,
							s.wAmount AS wAmount,
							s.wAmount_C AS wAmount_C,
							s.wAmount_S AS wAmount_S,
							s.wAmount_I AS wAmount_I,
							s.wAmount_CI AS wAmount_CI,
							s.wAmount_MI AS wAmount_MI,
							'' AS wHoldRefNo,
							'' AS wBPlayRefNo,	
							'' AS wIOUGuid,
							ISNULL(s.wGuid, '') AS wGuid,						
							'O' AS wSysStatus,
							'O' AS wResponseStatus,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt,
							ISNULL(s.wAgentTotCustCurTableBal_HKD, 0) AS wAgentTotCustCurTableBal_HKD,
							ISNULL(s.wAgentTotCustCurTableBal_CNY, 0) AS wAgentTotCustCurTableBal_CNY,
							ISNULL(s.wAgentTotCustCurTableBal_PHP, 0) AS wAgentTotCustCurTableBal_PHP,
							0 AS wWithdrawal_Capital,
							0 AS wWithdrawal_Win,
							ISNULL(s.wRefRid, 0) AS wRefRid,
							0 AS wCustCurTableBal
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				
				EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
			ELSE IF (@sHasTelebetTran = 1 AND @sHasBuyChipRequest = 0)
			BEGIN 
				--Add capital buychip request
				SELECT @sXMLStr = (
						SELECT @sTelebetTranRid AS RowID,
							(CASE WHEN (@sIsNewFlow = 'Y') THEN ISNULL(s.wSysStage, '201') ELSE '1' END) AS wSysStage,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				
				EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

				SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo AS wCompNo,
							s.wCageCodeIn AS wCageCodeIn,
							@sTelebetTranRid AS wTelebetTranRid,
							@sNow AS wCurDateTime,
							'FUND_IN' AS wType,
							s.wAmount AS wAmount,
							s.wAmount_C AS wAmount_C,
							s.wAmount_S AS wAmount_S,
							s.wAmount_I AS wAmount_I,
							s.wAmount_CI AS wAmount_CI,
							s.wAmount_MI AS wAmount_MI,
							'' AS wHoldRefNo,
							'' AS wBPlayRefNo,		
							'' AS wIOUGuid,
							ISNULL(s.wGuid, '') AS wGuid,						
							'O' AS wSysStatus,
							'O' AS wResponseStatus,
							@pUpdBy AS wUpdBy,
							@sNow AS wUpdDt,
							ISNULL(s.wAgentTotCustCurTableBal_HKD, 0) AS wAgentTotCustCurTableBal_HKD,
							ISNULL(s.wAgentTotCustCurTableBal_CNY, 0) AS wAgentTotCustCurTableBal_CNY,
							ISNULL(s.wAgentTotCustCurTableBal_PHP, 0) AS wAgentTotCustCurTableBal_PHP,
							0 AS wWithdrawal_Capital,
							0 AS wWithdrawal_Win,
							ISNULL(s.wRefRid, 0) AS wRefRid,
							0 AS wCustCurTableBal
						FROM #sDataSetProcess s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
				
				EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			END
            
		END
		ELSE IF @pActionType = 'O'
		BEGIN
			UPDATE s
			SET s.wCompNo = mtcs.wCompNo,
				s.wCageCodeIn = mtcs.wCageCodeIn
			FROM #sDataSetProcess s
			INNER JOIN dbo.mTelebetCompSet mtcs
				ON mtcs.wZoneCD = s.wZoneCD

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						s.wCompNo AS wCompNo,
						s.wCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'FUND_OUT' AS wType,
						(s.wWithdrawal_Capital + s.wWithdrawal_Win) AS wAmount,
						ISNULL(s.wAmount_C, 0) AS wAmount_C,
						ISNULL(s.wAmount_S, 0) AS wAmount_S,
						ISNULL(s.wAmount_I, 0) AS wAmount_I,
						ISNULL(s.wAmount_CI, 0) AS wAmount_CI,
						ISNULL(s.wAmount_MI, 0) AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						ISNULL(s.wGuid, '') AS wGuid,
						ISNULL(s.wSysStatus, 'O') AS wSysStatus,
						'O' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						s.wAgentTotCustCurTableBal_HKD AS wAgentTotCustCurTableBal_HKD,
						s.wAgentTotCustCurTableBal_CNY AS wAgentTotCustCurTableBal_CNY,
						s.wAgentTotCustCurTableBal_PHP AS wAgentTotCustCurTableBal_PHP,
						s.wWithdrawal_Capital AS wWithdrawal_Capital,
						s.wWithdrawal_Win AS wWithdrawal_Win,
						s.wRefRid AS wRefRid,
						s.wCustCurTableBal AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
		END
        ELSE IF @pActionType = 'E'
		BEGIN 
			--Add capital play exit request
			SELECT @sXMLStr = (
					SELECT ttb.RowID AS RowID,
						ttb.wCompNo,
						ttb.wCageCodeIn,
						ttb.wDate,
						ttb.wShift,
						ttb.wCurDateTime,
						ttb.wAgentCodeIn,
						ttb.wCustomerRid,
						ttb.wTelbTranVer,
						ttb.wSessionID,
						ttb.wRollTranRid,
						ttb.wCurrCode,
						ttb.wChipCode,
						ttb.wTotRollingAmt,
						s.wWinLossAmt AS wTotWinLoss,
						'C' AS wStatus,
						(CASE WHEN (@sIsNewFlow = 'Y') THEN '208' ELSE '8' END) AS wSysStage,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ttb.wRatio
					FROM #sDataSetProcess s
					INNER JOIN eTelebetTran ttb ON ttb.wSessionID = s.wSessionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'PLAYEXIT' AS wType,
						s.wWinLossAmt AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						'' AS wGuid,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						s.wAgentTotCustCurTableBal_HKD AS wAgentTotCustCurTableBal_HKD,
						s.wAgentTotCustCurTableBal_CNY AS wAgentTotCustCurTableBal_CNY,
						s.wAgentTotCustCurTableBal_PHP AS wAgentTotCustCurTableBal_PHP,
						0 AS wWithdrawal_Capital,
						0 AS wWithdrawal_Win,
						0 AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

			-- 離場Data Insert
			EXEC spa.SetTelebetTranCheckOut @pXMLCheckOutData, 'I', @pMainCompNo, @pNonceToken, @pErrCode, @pErrMsg

			SELECT 
				@sSessionID = ettco.wSessionID,
				@sTotTableCheckOutAmt = SUM(ettco.wTableCheckOutAmt),
				@sTotRollingAmt = SUM(ettco.wRolling)
			FROM #sDataSetProcess s
			INNER JOIN dbo.eTelebetTranCheckOut ettco
				ON ettco.wSessionID = s.wSessionID
			GROUP BY ettco.wSessionID

			SELECT @sTotRollingAmt = @sTotRollingAmt + SUM(ISNULL(ettieb.wRolling, 0))
			FROM #sDataSetProcess s
			INNER JOIN dbo.eTelebetTranInfo_EasyBet ettieb
				ON ettieb.wSessionID = s.wSessionID
			WHERE ettieb.wType = 'MTH_END_SETTLE'
			GROUP BY ettieb.wSessionID

			SELECT TOP 1 @sBPlayRefNo = ettd.wBPlayRefNo
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @sSessionID
				AND ettd.wBPlayRefNo <> ''

			IF (@sBPlayRefNo IS NOT NULL)
			BEGIN
				SELECT TOP 1 @sBPlayTranDtlRid = ebptd.RowID 
				FROM dbo.eBPlayTran ebpt
				INNER JOIN dbo.eBPlayTranDtl ebptd
					ON ebptd.wBPlayTranRID = ebpt.RowID
				WHERE ebpt.wRefNo = @sBPlayRefNo
				ORDER BY ebptd.wSeqNo DESC 
				
				UPDATE ebptd
				SET ebptd.wTableCheckOutAmt = @sTotTableCheckOutAmt,
					ebptd.wRolling = @sTotRollingAmt
				FROM dbo.eBPlayTranDtl ebptd
				WHERE RowID = @sBPlayTranDtlRid
			END
		END
		ELSE IF @pActionType = 'R'
		BEGIN
			--Exchange Record
			SELECT @sXMLStr = (
					SELECT ttb.RowID AS RowID,
						ttb.wCompNo,
						ttb.wCageCodeIn,
						ttb.wDate,
						ttb.wShift,
						ttb.wCurDateTime,
						ttb.wAgentCodeIn,
						ttb.wCustomerRid,
						ttb.wTelbTranVer,
						ttb.wSessionID,
						ttb.wRollTranRid,
						ttb.wCurrCode,
						ttb.wChipCode,
						ttb.wTotRollingAmt,
						ttb.wTotWinLoss,
						--ttb.wSysStage,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ttb.wRatio
					FROM #sDataSetProcess s
					INNER JOIN eTelebetTran ttb ON ttb.wSessionID = s.wSessionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'ROLLING' AS wType,
						0 AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						0 AS wAgentTotCustCurTableBal_HKD,
						0 AS wAgentTotCustCurTableBal_CNY,
						0 AS wAgentTotCustCurTableBal_PHP,
						0 AS wWithdrawal_Capital,
						0 AS wWithdrawal_Win,
						0 AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			PRINT @sXMLStr
            
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END 
		ELSE IF @pActionType = 'P'
		BEGIN
			--FundOut Record Update
			SELECT @sXMLStr = (
					SELECT ettd.RowID AS RowID,
						ettd.wCompNo AS wCompNo,
						ettd.wCageCodeIn AS wCageCodeIn,
						ettd.wTelebetTranRid AS wTelebetTranRid,
						ettd.wCurDateTime AS wCurDateTime,
						ettd.wType AS wType,
						ettd.wAmount AS wAmount,
						ettd.wAmount_C AS wAmount_C,
						ettd.wAmount_S AS wAmount_S,
						ettd.wAmount_I AS wAmount_I,
						ettd.wAmount_CI AS wAmount_CI,
						ettd.wAmount_MI AS wAmount_MI,
						ettd.wHoldRefNo AS wHoldRefNo,
						ettd.wBPlayRefNo AS wBPlayRefNo,
						ettd.wIOUGuid AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						ettd.wResponseStatus AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ettd.wAgentTotCustCurTableBal_HKD AS wAgentTotCustCurTableBal_HKD,
						ettd.wAgentTotCustCurTableBal_CNY AS wAgentTotCustCurTableBal_CNY,
						ettd.wAgentTotCustCurTableBal_PHP AS wAgentTotCustCurTableBal_PHP,
						ettd.wWithdrawal_Capital AS wWithdrawal_Capital,
						ettd.wWithdrawal_Win AS wWithdrawal_Win,
						s.wRefRid AS wRefRid,
						ettd.wCustCurTableBal AS wCustCurTableBal
					FROM #sDataSetProcess s
					INNER JOIN dbo.eTelebetTranDtl ettd
						ON ettd.wRefRid = s.wRefRid
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT
			
			--FundOut process Record
			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'FUND_OUT_PROCESS' AS wType,
						0 AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						'O' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						0 AS wAgentTotCustCurTableBal_HKD,
						0 AS wAgentTotCustCurTableBal_CNY,
						0 AS wAgentTotCustCurTableBal_PHP,
						s.wWithdrawal_Capital AS wWithdrawal_Capital,
						s.wWithdrawal_Win AS wWithdrawal_Win,
						s.wRefRid AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			PRINT @sXMLStr
            
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END 
		ELSE IF @pActionType = 'X'
		BEGIN
			--Exchange Record
			SELECT @sXMLStr = (
					SELECT ttb.RowID AS RowID,
						ttb.wCompNo,
						ttb.wCageCodeIn,
						ttb.wDate,
						ttb.wShift,
						ttb.wCurDateTime,
						ttb.wAgentCodeIn,
						ttb.wCustomerRid,
						ttb.wTelbTranVer,
						ttb.wSessionID,
						ttb.wRollTranRid,
						ttb.wCurrCode,
						ttb.wChipCode,
						ttb.wTotRollingAmt,
						ttb.wTotWinLoss,
						'C' AS wStatus,
						(CASE WHEN (@sIsNewFlow = 'Y') THEN '209' ELSE '9' END) AS wSysStage,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ttb.wRatio
					FROM #sDataSetProcess s
					INNER JOIN eTelebetTran ttb ON ttb.wSessionID = s.wSessionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'EXCHANGE' AS wType,
						0 AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						0 AS wAgentTotCustCurTableBal_HKD,
						0 AS wAgentTotCustCurTableBal_CNY,
						0 AS wAgentTotCustCurTableBal_PHP,
						0 AS wWithdrawal_Capital,
						0 AS wWithdrawal_Win,
						0 AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			PRINT @sXMLStr
            
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END 
        ELSE IF @pActionType = 'C'
		BEGIN
			--Rollback Record
			SELECT @sXMLStr = (
					SELECT ttb.RowID AS RowID,
						ttb.wCompNo,
						ttb.wCageCodeIn,
						ttb.wDate,
						ttb.wShift,
						ttb.wCurDateTime,
						ttb.wAgentCodeIn,
						ttb.wCustomerRid,
						ttb.wTelbTranVer,
						ttb.wSessionID,
						ttb.wRollTranRid,
						ttb.wCurrCode,
						ttb.wChipCode,
						ttb.wTotRollingAmt,
						ttb.wTotWinLoss,
						'C' AS wStatus,
						(CASE WHEN (@sIsNewFlow = 'Y') THEN '208' ELSE '8' END) AS wSysStage,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ttb.wRatio
					FROM #sDataSetProcess s
					INNER JOIN eTelebetTran ttb ON ttb.wSessionID = s.wSessionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'ROLLBACK' AS wType,
						0 AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						0 AS wAgentTotCustCurTableBal_HKD,
						0 AS wAgentTotCustCurTableBal_CNY,
						0 AS wAgentTotCustCurTableBal_PHP,
						0 AS wWithdrawal_Capital,
						0 AS wWithdrawal_Win,
						0 AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END 
		ELSE IF @pActionType = 'M'
		BEGIN
			--Exchange Record
			SELECT @sXMLStr = (
					SELECT ttb.RowID AS RowID,
						ttb.wCompNo,
						ttb.wCageCodeIn,
						ttb.wDate,
						ttb.wShift,
						ttb.wCurDateTime,
						ttb.wAgentCodeIn,
						ttb.wCustomerRid,
						ttb.wTelbTranVer,
						ttb.wSessionID,
						ttb.wRollTranRid,
						ttb.wCurrCode,
						ttb.wChipCode,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						ttb.wRatio
					FROM #sDataSetProcess s
					INNER JOIN eTelebetTran ttb ON ttb.wSessionID = s.wSessionID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			
			EXEC [spa].[SetTelebetTran] @sXMLStr, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sTelebetTranRid OUTPUT

			SELECT @sXMLStr = (
					SELECT 0 AS RowID,
						@pMainCompNo AS wCompNo,
						@sMainCageCodeIn AS wCageCodeIn,
						@sTelebetTranRid AS wTelebetTranRid,
						@sNow AS wCurDateTime,
						'MTH_END_SETTLE' AS wType,
						0 AS wAmount,
						0 AS wAmount_C,
						0 AS wAmount_S,
						0 AS wAmount_I,
						0 AS wAmount_CI,
						0 AS wAmount_MI,
						'' AS wHoldRefNo,
						'' AS wBPlayRefNo,
						'' AS wIOUGuid,
						s.wGuid AS wGuid,
						'C' AS wSysStatus,
						'C' AS wResponseStatus,
						@pUpdBy AS wUpdBy,
						@sNow AS wUpdDt,
						0 AS wAgentTotCustCurTableBal_HKD,
						0 AS wAgentTotCustCurTableBal_CNY,
						0 AS wAgentTotCustCurTableBal_PHP,
						0 AS wWithdrawal_Capital,
						0 AS wWithdrawal_Win,
						0 AS wRefRid,
						0 AS wCustCurTableBal
					FROM #sDataSetProcess s
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			PRINT @sXMLStr
            
			EXEC [spa].[SetTelebetTranDtl] @sXMLStr, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sLastRequestRid OUTPUT

		END 
		--------------------------------------------------------
		-- Set output value
		SET @pTelebetTranRid = @sTelebetTranRid
		SET @pTelebetTranDtlRid = @sLastRequestRid

		INSERT INTO @sReturnRowID
		        ( wCustomerRid, wTelebetTranRid )
		VALUES  ( @sCustomerRID, -- wCustomerRid - bigint
		          @sTelebetTranRid  -- wTelebetTranRid - bigint
		          )

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END
		
		--------------------------------------------------------
		-- Write API log
		--EXEC [spa].[WriteApiLog]
		--		@pCompNo = 0,
		--		@pApiName = N'SetProcessTelebetTran',
		--		@pQueryStr = 'Insert',
		--		@pPostData = @vLogInfo,
		--		@pTranType = 'O',
		--		@pSrc = 'Rollex',
		--		@pResponse = @pErrMsg,
		--		@pFailCnt = 0,
		--		@pReferRID = @sLastRequestRid,
		--		@pStatus = 'C',
		--		@pActionDt = NULL,
		--		@pType = ''
		--------------------------------------------------------
		-- Return data
		SELECT srri.wCustomerRid,
			srri.wTelebetTranRid
		FROM @sReturnRowID srri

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

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sTelebetTableBal') IS NOT NULL
		DROP TABLE #sTelebetTableBal

	IF OBJECT_ID('tempdb..#sCustCurTableBal') IS NOT NULL
		DROP TABLE #sCustCurTableBal

	IF OBJECT_ID('tempdb..#sDataSetProcess') IS NOT NULL
		DROP TABLE #sDataSetProcess
END
GO
