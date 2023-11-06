SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetChipTran_NewStoreType]
	(
	    @pAgentCodeIn   VARCHAR(14) = '',
		@pUpdate		CHAR(1) = '',
		@pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT

	/*


	step 
	1  CREATE the seq tmp table
	2 find ALL agentCodeIn AND currcode need TO be cal
	3 use cursor to 對扣
	** agent wStoreNegative = 'Y' -->唔扣


	*/
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
		--@pUpdate		CHAR(1) = 'N',
		--@pAgentCodeIn   VARCHAR(14) = '2800021690',
		--@pErrCode		INT = 0 ,
		--@pErrMsg		NVARCHAR(200) = '',
		@sBeginTranCount		INT = 0
	       


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE 
	@sUpdate			   CHAR(1) = @pUpdate,
	@wSCC_Bal_AfterCal     NUMERIC(18,4),
	@wSCC_Bal_AfterCR	   NUMERIC(18,4),
	@sSeqNo				   INT,
	@sCurrCode			   VARCHAR(3),
	@sNow				   DATETIME2(7) = dbo.fnUTC8Now(),
	@sGuid					VARCHAR(30),
	@sAgentCodeIn			VARCHAR(14)

	CREATE TABLE #sSeq (
		CageCodeIn	VARCHAR(14),
		Seq_Cage	INT,
		Pocket		VARCHAR(30),
		Seq_Pocket	INT,
		StoreType	VARCHAR(10),
		StoreType_New VARCHAR(10)
	)
	
	CREATE TABLE #sPocketSeq (
		Pocket		VARCHAR(30),
		Seq_Pocket	INT,
		StoreType	VARCHAR(10),
		StoreType_New VARCHAR(10)
	)
	
	CREATE TABLE #sAgentToBeCal (
		wAgentCodeIn			VARCHAR(14),
		wSCC_Bal_AfterCal		DECIMAL(18, 4),
		wCurrCode				VARCHAR(3) 
	)

	
	CREATE TABLE #smAgentBalDtlCal(
		wAgentCodeIn			VARCHAR(14),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCurrCode				VARCHAR(3) ,
		wChip_S_Cash			NUMERIC(18, 6),
		wChip_S_CashChip		NUMERIC(18, 6),
		wChip_S_Cheque			NUMERIC(18, 6),
		wChip_W_Remittance		NUMERIC(18, 6),
		wChip_W_Comm			NUMERIC(18, 6),
		wChip_W_Win				NUMERIC(18, 6)
	)

	CREATE TABLE #sUpdateRec (
		wAgentCodeIn			VARCHAR(14),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wSCC_Bal_AfterCal		DECIMAL(18, 4),
		wSCC_Bal_AfterCR		DECIMAL(18, 4),
		wCurrCode				VARCHAR(3),
		Amt						DECIMAL(18,4),
		StoreType				VARCHAR(10),
		StoreType_New			VARCHAR(10),
		wGuid					VARCHAR(30) -- for chiptran
	)

	
	CREATE TABLE #stmp (
		wAgentCodeIn		VARCHAR(14),
		SeqNo				INT,
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wCurrCode			VARCHAR(3) ,
		RecType				VARCHAR(30),
		Amt					NUMERIC(18,4),
		StoreType			VARCHAR(10),
		StoreType_New		VARCHAR(10)
	)


	CREATE TABLE #sCurrRate ( --日RATE
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sDataSet_SetChipTran
	(RowNum int  , RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	wShift char(1),wOrgDate datetime2(7),wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(14),
	wDepositor nvarchar(50),wRefNo varchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),
	wCashChip_ToNew numeric(18, 4),wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType char(1),wRemark nvarchar(1500),
	wStatus char(1),wLastSettleDate date,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),
	wPrtPage int,wPrtRow int,wLinkRefNo varchar(15),wGuid varchar(30),wUpdBy bigint,
	wUpdDt datetime2(7),wGrpTotAmt_Cash numeric(18, 4),wIsInternal char(1),wIsInterest char(1),wInterestYearMth varchar(6),
	wAuthBy bigint,wIOURefNo varchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),
	wCurrCode varchar(3),wFxRate numeric(12, 6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer char(1),wSysRemark nvarchar(1500)
	)

	INSERT INTO #sPocketSeq
	(
	    Pocket,
	    Seq_Pocket,
	    StoreType,
	    StoreType_New
	)
	VALUES
	( 'wChip_S_Cash', 1 , 'STORE_C', 'STORE_C_N' ),
	( 'wChip_S_CashChip', 2  , 'STORE_CC', 'STORE_CC_N' ),
	( 'wChip_S_Cheque', 3  , 'STORE_CH', 'STORE_CH_N' ),
	( 'wChip_W_Remittance', 4 , 'WIN_R', 'WIN_R_N' ),
	( 'wChip_W_Comm', 5 , 'WIN_C', 'WIN_C_N' ),
	( 'wChip_W_Win', 6 , 'WIN', 'WIN_N' )

	;WITH cteCage AS (
	SELECT mc.wCageCodeIn, ROW_NUMBER() OVER (ORDER BY mc.wCompNo, mc.wCageCodeIn) AS Seq_Cage FROM dbo.mCage AS mc
	WHERE mc.wStatus = 'A'
	)

	INSERT INTO #sSeq
	(
	    CageCodeIn,
	    Seq_Cage,
	    Pocket,
	    Seq_Pocket,
	    StoreType,
	    StoreType_New
	)
	SELECT 
	c.wCageCodeIn,
	c.Seq_Cage,
	sps.Pocket,
	sps.Seq_Pocket,
	sps.StoreType,
	sps.StoreType_New
	FROM #sPocketSeq AS sps
	LEFT JOIN cteCage c
	ON 1 = 1
	

		INSERT INTO #sCurrRate
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sNow)

	--SELECT * FROM #sSeq
	--ORDER BY  Seq_Cage, Seq_Pocket


	INSERT #sAgentToBeCal
	(
	    wAgentCodeIn,
	    wSCC_Bal_AfterCal,
		wCurrCode
	)
	SELECT mabd.wAgentCodeIn,
	wSCC_Bal_After - case when wSCC_Bal_Before > 0 then 0 else wSCC_Bal_Before END,
	mabd.wCurrCode
	FROM dbo.mAgentBalDtl mabd
	INNER JOIN dbo.mAgent AS ma
	ON ma.wAgentCodeIn = mabd.wAgentCodeIn
	WHERE
	ma.wStoreNegative != 'Y'
	AND wSCC_Bal_After - case when wSCC_Bal_Before > 0 then 0 else wSCC_Bal_Before END > 0
	AND (@pAgentCodeIn = '' OR mabd.wAgentCodeIn = @pAgentCodeIn)
	
	INSERT INTO #smAgentBalDtlCal
	(
	    wAgentCodeIn,
	    wCompNo,
	    wCageCodeIn,
	    wCurrCode,
	    wChip_S_Cash,
	    wChip_S_CashChip,
	    wChip_S_Cheque,
	    wChip_W_Remittance,
	    wChip_W_Comm,
	    wChip_W_Win
	)
	SELECT mab.wAgentCodeIn,
	mab.wCompNo,
	mab.wCageCodeIn,
	mab.wCurrCode,
	mab.wChip_S_Cash,
	mab.wChip_S_CashChip,
	mab.wChip_S_Cheque,
	mab.wChip_W_Remittance,
	mab.wChip_W_Comm,
	mab.wChip_W_Win
FROM dbo.mAgentBal mab
	INNER JOIN #sAgentToBeCal AS satbc
	ON satbc.wAgentCodeIn = mab.wAgentCodeIn
	AND satbc.wCurrCode = mab.wCurrCode


	
	BEGIN TRY
	--cursor
	

		DECLARE logdk_cursor CURSOR FOR
		SELECT
			satbc.wAgentCodeIn,
			satbc.wSCC_Bal_AfterCal,
			satbc.wCurrCode
		FROM #sAgentToBeCal AS satbc 	
	OPEN logdk_cursor;
	FETCH NEXT FROM logdk_cursor INTO @sAgentCodeIn, @wSCC_Bal_AfterCal, @sCurrCode
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		TRUNCATE TABLE #stmp
		;WITH cteFinalSeq AS (
		select 
			unpiv.wAgentCodeIn,
			unpiv.wCompNo,
			unpiv.wCageCodeIn,
			unpiv.wCurrCode,
			RecType,
			Amt
		from #smAgentBalDtlCal 
		unpivot
		(
		  Amt
		  for RecType in (wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win)
		) unpiv
		WHERE wAgentCodeIn = @sAgentCodeIn
		AND wCurrCode = @sCurrCode
		AND unpiv.Amt > 0 
		)

		
		INSERT INTO #stmp
		(
		    wAgentCodeIn,
		    SeqNo,
		    wCompNo,
		    wCageCodeIn,
		    wCurrCode,
		    RecType,
		    Amt,
		    StoreType,
		    StoreType_New
		)
		SELECT 
			cfs.wAgentCodeIn,
			ROW_NUMBER() OVER (ORDER BY ss.Seq_Pocket, ss.Seq_Cage),
			cfs.wCompNo,
			cfs.wCageCodeIn,
			cfs.wCurrCode,
			cfs.RecType,
			cfs.Amt,
			ss.StoreType,
			ss.StoreType_New
			FROM cteFinalSeq AS cfs
		LEFT JOIN #sSeq AS ss
		ON cfs.wCageCodeIn = ss.CageCodeIn
		AND cfs.RecType = ss.Pocket

	

		--SELECT * FROM #stmp
		


		DECLARE enqdk_cursor CURSOR FOR
			SELECT  s.SeqNo
			FROM #stmp AS s
			WHERE @sAgentCodeIn = s.wAgentCodeIn
		OPEN enqdk_cursor;
		FETCH NEXT FROM enqdk_cursor INTO @sSeqNo
		WHILE @@FETCH_STATUS = 0
		BEGIN

		SELECT @wSCC_Bal_AfterCR = @wSCC_Bal_AfterCal
		WHERE @sSeqNo = 1

	
		INSERT INTO #sUpdateRec
		(
		    wAgentCodeIn,
		    wCompNo,
		    wCageCodeIn,
		    wSCC_Bal_AfterCal,
		    wSCC_Bal_AfterCR,
		    wCurrCode,
		    Amt,
		    StoreType,
		    StoreType_New,
			wGuid
		)
		SELECT 
		s.wAgentCodeIn,
		s.wCompNo,
		s.wCageCodeIn,
		@wSCC_Bal_AfterCal,
		CASE WHEN @wSCC_Bal_AfterCR - s.Amt >= 0 THEN @wSCC_Bal_AfterCR - s.Amt ELSE 0 END,
		s.wCurrCode,
		CASE WHEN @wSCC_Bal_AfterCR - s.Amt >= 0 THEN s.Amt ELSE @wSCC_Bal_AfterCR END,
		s.StoreType,
		s.StoreType_New,
		CASE WHEN @sUpdate = 'Y' THEN dbo.fnGetGuid(wCompNo, 'STC') ELSE '' end
		FROM #stmp AS s
		WHERE s.wAgentCodeIn = @sAgentCodeIn
		AND s.SeqNo = @sSeqNo
		AND @wSCC_Bal_AfterCR > 0

		SELECT @wSCC_Bal_AfterCR = CASE WHEN @wSCC_Bal_AfterCR - s.Amt >= 0 THEN @wSCC_Bal_AfterCR - s.Amt ELSE 0 END
		FROM #stmp AS s
		WHERE s.wAgentCodeIn = @sAgentCodeIn
		AND s.SeqNo = @sSeqNo
			
		IF (@wSCC_Bal_AfterCR = 0 ) 
				BEGIN	
					FETCH NEXT FROM enqdk_cursor INTO @sSeqNo
					BREAK;		
				END
	
		
			FETCH NEXT FROM enqdk_cursor INTO @sSeqNo
		END
		CLOSE enqdk_cursor;
		DEALLOCATE enqdk_cursor;

		FETCH NEXT FROM logdk_cursor INTO @sAgentCodeIn, @wSCC_Bal_AfterCal, @sCurrCode
	END
	CLOSE logdk_cursor;
	DEALLOCATE logdk_cursor;

	 IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END
	


	
	;WITH cteCustomer AS (
	SELECT 
	ROW_NUMBER() OVER (PARTITION BY mc.wAgentCodeIn ORDER BY mc.RowID) AS rowNum,
	ma.wAgentCodeIn,
	ma.wCName,
	mc.RowID AS CustomerRID
	FROM #sUpdateRec AS sur
	INNER JOIN dbo.mAgent AS ma
	ON ma.wAgentCodeIn = sur.wAgentCodeIn
	inner JOIN dbo.mCustomer AS mc
	ON ma.wAgentCodeIn = mc.wAgentCodeIn
	AND mc.wCustCName = ma.wCName	
	WHERE ma.wStatus = 'A'
	),
	cteXml AS ( --先存後提
	SELECT
			0 AS RowID,
            sur.wCompNo,
            sur.wCageCodeIn,
            cs.wDate AS wDate, 
            @sNow AS wCurDateTime,
            cs.wShift AS wShift,
             @sNow AS wOrgDate,
            1 AS wCounter,
            'CS' wTranType, --存
            sur.wAgentCodeIn,
            ma.wCName AS wDepositor,
            '' AS wRefNo,
            sur.wCurrCode AS wChipCode,
            sur.Amt AS wCashChip,
            0 as wNNChip,
            0 as wCashChip_ToNew,
            0 as wNNChip_ToNew,
            sur.StoreType_New AS wStoreType,
            'B' AS wType,
            '' AS wRemark,
            'O' AS wStatus,
            NULL AS wLastSettleDate,
            0 AS wTotSetAmt_Cash,
            0 AS wTotSetAmt_NN,
            sp.wPeriodCodeIn AS wPeriodCodeIn,
            1 as wPrtPage,
            1 as wPrtRow,
            NULL AS wLinkRefNo,
            sur.wGuid AS wGuid,
            1000000000 AS wUpdBy,
            @sNow AS wUpdDt,
            0 AS wGrpTotAmt_Cash,
            'N' as wIsInternal,
            'N' as wIsInterest,
            NULL as wInterestYearMth,
            1000000000 as wAuthBy,
            NULL as wIOURefNo,
            NULL as wGuidType,
            mc.CustomerRID AS wCustomerRid,
            NULL AS wSettleInstantTranNo,
            sur.wCurrCode AS wCurrCode,
            scr.FxRate AS wFxRate,
            NULL AS wMonthlyRowID,
            NULL AS wToken,
            'N' AS wIsTransfer,
            '' AS wSysRemark
			FROM #sUpdateRec AS sur
			INNER JOIN dbo.mAgent AS ma
			ON ma.wAgentCodeIn = sur.wAgentCodeIn
			INNER JOIN
            eCompShift cs (NOLOCK) ON sur.wCompNo = cs.wCompNo AND sur.wCageCodeIn = cs.wCageCodeIn AND cs.wComplete = 0
            INNER JOIN
            mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = sur.wCompNo AND sp.wCageCodeIn = sur.wCageCodeIn
			LEFT JOIN cteCustomer AS mc
			ON sur.wAgentCodeIn = mc.wAgentCodeIn AND mc.rowNum = 1
			LEFT JOIN #sCurrRate AS scr
			ON scr.CurrCode = sur.wCurrCode
			UNION 
			SELECT
			0 AS RowID,
            sur.wCompNo,
            sur.wCageCodeIn,
            cs.wDate AS wDate, 
             dbo.fnUTC8Now() AS wCurDateTime,
            cs.wShift AS wShift,
             dbo.fnUTC8Now() AS wOrgDate,
            1 AS wCounter,
            'CR' wTranType, --提
            sur.wAgentCodeIn,
            ma.wCName AS wDepositor,
            '' AS wRefNo,
            sur.wCurrCode AS wChipCode,
            sur.Amt AS wCashChip,
            0 as wNNChip,
            0 as wCashChip_ToNew,
            0 as wNNChip_ToNew,
            sur.StoreType AS wStoreType,
            'B' AS wType,
            '' AS wRemark,
            'O' AS wStatus,
            NULL AS wLastSettleDate,
            0 AS wTotSetAmt_Cash,
            0 AS wTotSetAmt_NN,
            sp.wPeriodCodeIn AS wPeriodCodeIn,
            1 as wPrtPage,
            1 as wPrtRow,
            NULL AS wLinkRefNo,
            sur.wGuid AS wGuid,
            1000000000 AS wUpdBy,
             dbo.fnUTC8Now() AS wUpdDt,
            0 AS wGrpTotAmt_Cash,
            'N' as wIsInternal,
            'N' as wIsInterest,
            NULL as wInterestYearMth,
            1000000000 as wAuthBy,
            NULL as wIOURefNo,
            NULL as wGuidType,
            mc.CustomerRID AS wCustomerRid,
            NULL AS wSettleInstantTranNo,
            sur.wCurrCode AS wCurrCode,
            scr.FxRate AS wFxRate,
            NULL AS wMonthlyRowID,
            NULL AS wToken,
            'N' AS wIsTransfer,
            '' AS wSysRemark
			FROM #sUpdateRec AS sur
			INNER JOIN dbo.mAgent AS ma
			ON ma.wAgentCodeIn = sur.wAgentCodeIn
			INNER JOIN
            eCompShift cs (NOLOCK) ON sur.wCompNo = cs.wCompNo AND sur.wCageCodeIn = cs.wCageCodeIn AND cs.wComplete = 0
            INNER JOIN
            mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = sur.wCompNo AND sp.wCageCodeIn = sur.wCageCodeIn
			LEFT JOIN cteCustomer AS mc
			ON sur.wAgentCodeIn = mc.wAgentCodeIn AND mc.rowNum = 1
			LEFT JOIN #sCurrRate AS scr
			ON scr.CurrCode = sur.wCurrCode
	)
	INSERT INTO #sDataSet_SetChipTran
	(
	    RowNum,
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wDate,
	    wCurDateTime,
	    wShift,
	    wOrgDate,
	    wCounter,
	    wTranType,
	    wAgentCodeIn,
	    wDepositor,
	    wRefNo,
	    wChipCode,
	    wCashChip,
	    wNNChip,
	    wCashChip_ToNew,
	    wNNChip_ToNew,
	    wStoreType,
	    wType,
	    wRemark,
	    wStatus,
	    wLastSettleDate,
	    wTotSetAmt_Cash,
	    wTotSetAmt_NN,
	    wPeriodCodeIn,
	    wPrtPage,
	    wPrtRow,
	    wLinkRefNo,
	    wGuid,
	    wUpdBy,
	    wUpdDt,
	    wGrpTotAmt_Cash,
	    wIsInternal,
	    wIsInterest,
	    wInterestYearMth,
	    wAuthBy,
	    wIOURefNo,
	    wGuidType,
	    wCustomerRid,
	    wSettleInstantTranNo,
	    wCurrCode,
	    wFxRate,
	    wMonthlyRowID,
	    wToken,
	    wIsTransfer,
	    wSysRemark
	)
	SELECT 
	ROW_NUMBER() OVER (order BY cteXml.wGuid, cteXml.wTranType desc) AS rowNum,
	cteXml.RowID,
           cteXml.wCompNo,
           cteXml.wCageCodeIn,
           cteXml.wDate,
           cteXml.wCurDateTime,
           cteXml.wShift,
           cteXml.wOrgDate,
           cteXml.wCounter,
           cteXml.wTranType,
           cteXml.wAgentCodeIn,
           cteXml.wDepositor,
           cteXml.wRefNo,
           cteXml.wChipCode,
           cteXml.wCashChip,
           cteXml.wNNChip,
           cteXml.wCashChip_ToNew,
           cteXml.wNNChip_ToNew,
           cteXml.wStoreType,
           cteXml.wType,
           cteXml.wRemark,
           cteXml.wStatus,
           cteXml.wLastSettleDate,
           cteXml.wTotSetAmt_Cash,
           cteXml.wTotSetAmt_NN,
           cteXml.wPeriodCodeIn,
           cteXml.wPrtPage,
           cteXml.wPrtRow,
           cteXml.wLinkRefNo,
           cteXml.wGuid,
           cteXml.wUpdBy,
           cteXml.wUpdDt,
           cteXml.wGrpTotAmt_Cash,
           cteXml.wIsInternal,
           cteXml.wIsInterest,
           cteXml.wInterestYearMth,
           cteXml.wAuthBy,
           cteXml.wIOURefNo,
           cteXml.wGuidType,
           cteXml.wCustomerRid,
           cteXml.wSettleInstantTranNo,
           cteXml.wCurrCode,
           cteXml.wFxRate,
           cteXml.wMonthlyRowID,
           cteXml.wToken,
           cteXml.wIsTransfer,
           cteXml.wSysRemark FROM cteXml


	IF @sUpdate = 'Y' BEGIN
		DECLARE @sRecCount INT, @sRuningIndex INT, @pMainCompNo INT = 99
		DECLARE
		@sThisTableName			VARCHAR(50) = 'eChipTran', -- For RowID
		@sRowID					BIGINT


		SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetChipTran
					WHILE @sRuningIndex <= @sRecCount BEGIN

				
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
						UPDATE #sDataSet_SetChipTran SET RowID = @sRowID WHERE RowNum = @sRuningIndex
						INSERT INTO 
						[dbo].[eChipTran](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
							wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
							wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
							wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
							wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
							wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
							wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
							wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
							wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
						RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
							wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
							wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
							wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
							wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
							wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
							wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
							wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
							wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark
					FROM
						#sDataSet_SetChipTran
						WHERE RowNum = @sRuningIndex
						SET @sRuningIndex = @sRuningIndex + 1;
					END
	
		
	END
	
	SELECT * FROM #sDataSet_SetChipTran AS sdssct
	--SELECT * FROM #sUpdateRec AS sur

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
			PRINT @pErrMsg
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
			
	      
	    END CATCH

	
	
	IF object_id('tempdb..#smAgentBalDtlCal') IS NOT NULL
	DROP TABLE #smAgentBalDtlCal
	
	IF object_id('tempdb..#sAgentToBeCal') IS NOT NULL
	DROP TABLE #sAgentToBeCal
	
	IF object_id('tempdb..#sSeq') IS NOT NULL
	DROP TABLE #sSeq
	
	IF object_id('tempdb..#sPocketSeq') IS NOT NULL
	DROP TABLE #sPocketSeq
	
	IF object_id('tempdb..#stmp') IS NOT NULL
	DROP TABLE #stmp	
		
	IF object_id('tempdb..#sUpdateRec') IS NOT NULL
	DROP TABLE #sUpdateRec	
			
	IF object_id('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate	
				
	IF object_id('tempdb..#sDataSet_SetChipTran') IS NOT NULL
	DROP TABLE #sDataSet_SetChipTran	
	END






GO
