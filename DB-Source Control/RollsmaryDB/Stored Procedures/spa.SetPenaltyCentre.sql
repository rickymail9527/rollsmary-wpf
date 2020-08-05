SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetPenaltyCentre]
	/*
	版面:	月結->罰息調整管理
	Remark:  		@SaveData  function

	EXEC  [spa].[SetPenaltyCentre] '</DataSet>','</DataSet>','U',10,NULL,NULL,NULL,NULL,NULL,NULL,NULL
	*/
    @pXML					XML,
	@pXMLDtl				XML,
	@pActionType			CHAR(1), -- I = Insert | U = Update | D = Delete | R = Return | B = RollBack Return
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pRtnTable				CHAR(1),	-- Y | N
	@pUpdBy					BIGINT,
	@pAuthBy				BIGINT,
	@pUpdDt					DATETIME2,
	@pGuid					VARCHAR(30),
	@pIsCageProcess			VARCHAR(1) = 'Y', -- Y = Insert Chip Tran | N = Not
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pRtnRemark				NVARCHAR(MAX) OUTPUT
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

    DECLARE 
	@sRtnXML				XML,
	@sRtnDocHandle			INT,
	@sBeginTranCount		INT,
	@sDocHandle				INT,
	@sFlow					INT = 1,
	@sLoopCount				INT = 0,
	@sLoopStart				INT = 0,
	@sTmpRtnPenalty			NUMERIC(18,4),
	@sTmpRtnPenalty_Org		NUMERIC(18,4),
	@sXMLStr				NVARCHAR(MAX),
	@sIOURemark				NVARCHAR(2000),
	@sDisable_Penalty		SMALLINT
	/*
	DECLARE @sDataSet_RtnData AS TABLE(
		RowID BIGINT,
		TmpID BIGINT
	)
	
	SELECT RowID FROM @sDataSet_RtnData
	RETURN;
	--*/
	CREATE TABLE #sXMLIOUPenalty(
		TmpID BIGINT,
		wRowNum INT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCounter VARCHAR(2),
		RowID BIGINT,
		wRefNo VARCHAR(15),
		wIOURid BIGINT,
		wPenalty NUMERIC(18,4),
		wPenaltyRtnCurr NUMERIC(18,4),
		wRtnPenaltyOrg NUMERIC(18,4),
		wRtnPenalty NUMERIC(18,4),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateToHKD NUMERIC(12,6),
		wRtnCurrCode VARCHAR(3),
		wIOUPenaltyeCardCodeIn VARCHAR(14),
		wRemark nvarchar(1500),
		wSysRemark nvarchar(1500),
		wIOUType VARCHAR(10),
		wAgentCodeIn VARCHAR(14)

	)

	CREATE TABLE #sDataSet_RtnData(
		RowID BIGINT,
		TmpID BIGINT
	)

	SET @sBeginTranCount = @@trancount
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @sReturnIOUPenaltyDtl TABLE
	(
		RowID BIGINT, wPenaltyRID BIGINT, wYearMth VARCHAR(6), 
		wDate DATETIME, wIOURid BIGINT,--wCurrCode NVARCHAR(5),wFxRate NUMERIC(18,4),
		wBFRemain NUMERIC(18,4), --wBFRemainHKD NUMERIC(18,4), 
		wRtnAmt NUMERIC(18,4),wRtnDate DATETIME, wPenaltyDays INT, --wRtnAmtHKD NUMERIC(18,4),
		wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), --wCurPenaltyHKD NUMERIC(18,4), 
		wRemainAmt NUMERIC(18,4), --wRemainAmtHKD NUMERIC(18,4),
		wStatus VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME, wType VARCHAR(5),wRecordState INT, wMType VARCHAR(10)
	)

	--------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
		    
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wRefNo), 
	    *
	INTO
	    #sDataSet_SetPenaltyCentre
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		-- Return
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wCounter VARCHAR(2), wRefNo varchar(15), wIOURid BIGINT, wIOUType varchar(10), wCurrCode varchar(3), wFxRate numeric(12, 6), 
		wPenaltyRtnAmount NUMERIC(18, 4), wAgentCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE, wDepositor NVARCHAR(50), wCustomerRid BIGINT,
		wDebutAgentCodeIn VARCHAR(14), wPenaltyRID BIGINT, wGuid VARCHAR(30), wRemark nvarchar(1500), wSysRemark nvarchar(1500),

		-- For Insert 
		wCurPenalty NUMERIC(18, 4), wCurPenaltyHKD NUMERIC(18, 4), 
		wAmount NUMERIC(18, 4), wAmountHKD NUMERIC(18, 4), wOutAmt NUMERIC(18, 4), wOutAmtHKD NUMERIC(18, 4), wPeriodCodeIn VARCHAR(14),
		wCreateDate DATE, wBFRemain NUMERIC(18, 4), wBFRemainHKD NUMERIC(18, 4) , wPenaltyStartDate DATE , wRtnAmt NUMERIC(18, 4) , wRtnAmtHKD NUMERIC(18, 4),
		wPenaltyDays INT, wPenaltyRate NUMERIC(12,6), wYearMth VARCHAR(6), wMType varchar(10), wActionType VARCHAR(10), wDisable_Permanent SMALLINT, wDisable_Current SMALLINT,
		wDisable_Penalty  SMALLINT, wItemType VARCHAR(15)
	)

	UPDATE ds SET ds.wPeriodCodeIn = msp.wPeriodCodeIn
	FROM #sDataSet_SetPenaltyCentre ds
	LEFT JOIN dbo.mSettlePeriod msp
		ON msp.wCompNo = ds.wCompNo
		AND msp.wCageCodeIn = ds.wCageCodeIn
	WHERE 
		msp.wYear + msp.wMonth = ds.wYearMth

			  
	EXEC sp_xml_removedocument @sDocHandle  

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDtl

		SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_eIOUPenaltyDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wPenaltyRID bigint,wYearMth varchar(6),wDate date,wIOURid bigint,
	        wCurrCode varchar(3),wFxRate numeric(12, 6),wBFRemain numeric(18, 4),wBFRemainHKD numeric(18, 4),wRtnAmt numeric(18, 4),
	        wRtnAmtHKD numeric(18, 4),wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),wCurPenalty numeric(18, 4),
	        wCurPenaltyHKD numeric(18, 4),wRemainAmt numeric(18, 4),wRemainAmtHKD numeric(18, 4),wStatus char(1),wUpdBy bigint,
	        wUpdDt datetime2(7),wType varchar(5),wRefNo varchar(15),wSystem varchar(1),wMType varchar(10),wRecordState int
	    )

	EXEC sp_xml_removedocument @sDocHandle


	--SELECT * FROM #sDataSet_SetPenaltyCentre
	--SELECT * FROM #sDataSet_eIOUPenaltyDtl

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM dbo.fnGetCurrList_All('', '', '', '')

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'SPC') ELSE @pGUID END
	SET @pUpdDt = CASE WHEN ISNULL(@pUpdDt,'') = '' THEN dbo.fnUTC8Now() ELSE @pUpdDt END

	--------------------------------------------------------------------------

	/*
		Return Penalty  
		Flow 1 (By RefNo)
			Case when wRefNo Not NULL

		Flow 2 (By Agent)
			Case when wRefNo is Null
			Loop and Search Penalty by Agent by Seq		
			
		Flow 3 (By Record)
			Case when Action Mode = I and ActionType = Adj and wPenaltyRID "Not" Null
			Change Action Mode to R	and Insert into #sXMLIOUPenalty

		Flow 4 (By Agent)
			Case when Action Mode = I and ActionType = Adj and wPenaltyRID "IS" Null
			Change Action Mode to R	and Flow to 2

		RollBack
			RollBack by Rowid

	*/

	SELECT @sFlow = 2 FROM #sDataSet_SetPenaltyCentre WHERE ISNULL(wRefNo,'') = '' AND @pActionType = 'R'
	SELECT @sFlow = 3 FROM #sDataSet_SetPenaltyCentre WHERE ISNULL(wActionType,'') = 'ADJ' AND ISNULL(wPenaltyRID,'') <> '' AND @pActionType = 'I'
	SELECT @sFlow = 4 FROM #sDataSet_SetPenaltyCentre WHERE ISNULL(wActionType,'') = 'ADJ' AND ISNULL(wPenaltyRID,'') = '' AND @pActionType = 'I'
	SELECT @sDisable_Penalty=wDisable_Penalty FROM #sDataSet_SetPenaltyCentre WHERE @pActionType='U';

	IF (@sFlow = 4 AND @pActionType = 'I')
	BEGIN
		SET @pActionType = 'R'  

		UPDATE #sDataSet_SetPenaltyCentre SET wIOUType = wMType, wPenaltyRtnAmount = wOutAmt

		SET @sFlow = 2
	END  


	IF (@sFlow = 1 AND @pActionType = 'R')
	BEGIN
		--Get Data and Gen SetIOUPenalty | SetIOUPenaltySettle | ChipTran
		INSERT INTO #sXMLIOUPenalty 
		SELECT TmpID = ROW_NUMBER() OVER(ORDER BY ds.wRowNum,ioup.wCurDateTime),
		ds.wRowNum,ds.wCompNo,ds.wCageCodeIn,ds.wCounter,
		ioup.RowID,ds.wRefNo,ioup.wIOURid,ioup.wInAmt - ioup.wTotSettleAmt AS wPenalty, ioup.wInAmt - ioup.wTotSettleAmt AS wPenaltyRtnCurr,
		0 AS wRtnPenaltyOrg, 0 AS wRtnPenalty, ioup.wCurrCode, ds.wFxRate,crHKD.wFxRate AS wFxRateToHKD, ds.wCurrCode,

		/*** 存卡 (戶口[過期M],名[過期M息咭]) ***/
		-- 海外 (use 華1 card only)
		CASE WHEN ds.wIOUType = 'F' THEN (select wValue from mSysTable where wItemCode = 'IOUPENALTY_F_CHIPB')
		WHEN ds.wIOUType = 'CH' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOUPENALTY_CH_CHIPB')
		WHEN ds.wIOUType = 'Y' THEN 
			-- 營運卡
			CASE WHEN siou.wCheckOutDatetime IS NULL OR siou.wCheckOutDatetime >= '20140301' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01')
			-- 太股3388
			WHEN siou.wCheckOutDatetime BETWEEN '20131201' AND '20140228' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02')
			-- 2柜 OP#1484          
			ELSE (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB03') END 
		ELSE 
		(SELECT wValue From mSysTable s Where wItemCode = 'IOUPENALTY_CHIPB') 
		END
		AS wIOUPenaltyeCardCodeIn,
		ds.wRemark,ds.wSysRemark,ds.wIOUType,ioup.wAgentCodeIn		

		FROM #sDataSet_SetPenaltyCentre ds
		INNER JOIN dbo.eIOUPenalty ioup
		ON ds.wRefNo = ioup.wRefNo
		AND ioup.wStatus = 'O'
		AND ioup.wInAmt - ioup.wTotSettleAmt > 0
		AND ioup.wDisable_Permanent = 0 
		AND ioup.wDisable_Current = 0
		AND ioup.wCurrCode = ds.wCurrCode
		--AND ioup.wAgentCodeIn = ds.wAgentCodeIn
		INNER JOIN #tmpCurrRate crHKD
		ON crHKD.wCurrCode = ioup.wCurrCode
		AND crHKD.wToCurrCode = 'HKD'
		LEFT JOIN eSpecialIOUTran siou ON
		ioup.wIOURid = siou.RowID  
  		
	END

	IF (@sFlow = 2 AND @pActionType = 'R')
	BEGIN

		SELECT TmpID = ROW_NUMBER() OVER(ORDER BY ds.wRowNum
		,CASE WHEN mc.wLocationGrp = mc2.wLocationGrp THEN 1 ELSE 2 END 
		,CASE WHEN ioup.wCurrCode = ds.wCurrCode THEN 1 ELSE 2 END
		,ioup.wCurDateTime), 
			ioup.RowID,
            ioup.wCompNo,
            ioup.wCageCodeIn,
            ioup.wDate,
            ioup.wShift,
            ioup.wCurDateTime,
            ioup.wPeriodCodeIn,
            ioup.wTranNo,
            ioup.wAgentCodeIn,
            ioup.wInAmt,
            ioup.wOutAmt,
            ioup.wSettleTranNo,
            ioup.wTotSettleAmt,
            ioup.wItemType,
            --ioup.wRemark,
            ioup.wUpdBy,
            ioup.wUpdDt,
            ioup.wRefNo,
            ioup.wIOURid,
            ioup.wCreateDate,
            ioup.wAmount,
            ioup.wCreditDays,
            ioup.wPenaltyStartDate,
            ioup.wBFRemain,
            ioup.wRtnAmt,
            ioup.wRtnDate,
            ioup.wPenaltyDays,
            ioup.wPenaltyRate,
            ioup.wCurPenalty,
            ioup.wRemainAmt,
            ioup.wDisable_Permanent,
            ioup.wDisable_Current,
            ioup.wStatus,
            ioup.wActionType,
            ioup.wLastSettleDate,
            ioup.wPenaltyRID,
            ioup.wSystem,
            ioup.wYearMth,
            ioup.wLastGenDate,
            ioup.wSettleInstantTranNo,
            ioup.wMType,
            ioup.wSettleType,
            ioup.wCurrCode,
            ioup.wFxRate,
            ioup.wInAmtHKD,
            ioup.wOutAmtHKD,
            ioup.wTotSettleAmtHKD,
            ioup.wAmountHKD,
            ioup.wBFRemainHKD,
            ioup.wRtnAmtHKD,
            ioup.wCurPenaltyHKD,
            ioup.wRemainAmtHKD,
            ioup.wGuid,
            ioup.wDisable_Penalty, 
			ds.wRowNum, 
			ds.wCurrCode AS wRtnCurrCode, 
			ds.wIOUType,
			ds.wRemark,
			ds.wSysRemark
			INTO #sIOUPenalty_Flow2
			FROM 
			#sDataSet_SetPenaltyCentre ds
			INNER JOIN dbo.mCompany mc
			ON ds.wCompNo = mc.wCompNo
			INNER JOIN dbo.eIOUPenalty ioup WITH (INDEX(PI_eIOUPenalty03))
			ON ioup.wAgentCodeIn = ds.wAgentCodeIn
			AND ioup.wStatus = 'O'				
			AND ioup.wDisable_Permanent = 0 
			AND ioup.wDisable_Current = 0
			AND ioup.wInAmt - ioup.wTotSettleAmt > 0 
			AND (ioup.wMType = ds.wMType OR ISNULL(ds.wMType,'') = '')
			INNER JOIN dbo.mCompany mc2
			ON ioup.wCompNo = mc2.wCompNo

		--Get Data and Gen SetIOUPenalty | SetIOUPenaltySettle | ChipTran			
		;WITH cte_IOUPenalty AS(
			SELECT ioup.TmpID,
			ioup.wRowNum,ioup.wCurDateTime,
			ISNULL(iou.wCompNo,siou.wCompNo) AS wCompNo,ISNULL(iou.wCageCodeIn,siou.wCageCodeIn) AS wCageCodeIn,ISNULL(iou.wCounter,siou.wCounter) AS wCounter,
			ioup.RowID,ioup.wRefNo,ioup.wIOURid,ioup.wMType,ioup.wCurrCode,cr.wFxRate,crHKD.wFxRate AS wFxRateToHKD,ioup.wRtnCurrCode,
			--CurrCode Seq
			CASE WHEN ioup.wCurrCode = ioup.wRtnCurrCode THEN 1 ELSE 2 END AS wCurrSeq,
			ioup.wInAmt - ioup.wTotSettleAmt AS wPenalty,
			(ioup.wInAmt - ioup.wTotSettleAmt) / cr.wFxRate AS wPenaltyRtnCurr, 
			0 AS wRtnPenaltyOrg, 0 AS wRtnPenalty,		

			/*** 存卡 (戶口[過期M],名[過期M息咭]) ***/
			-- 海外 (use 華1 card only)
			CASE WHEN ioup.wIOUType = 'F' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOUPENALTY_F_CHIPB')
			WHEN ioup.wIOUType = 'Y' THEN 
				-- 營運卡
				CASE WHEN siou.wCheckOutDatetime IS NULL OR siou.wCheckOutDatetime >= '20140301' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01')
				-- 太股3388
				WHEN siou.wCheckOutDatetime BETWEEN '20131201' AND '20140228' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02')
				-- 2柜 OP#1484          
				ELSE (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB03') END 
			ELSE 
			(SELECT wValue FROM mSysTable s WHERE wItemCode = 'IOUPENALTY_CHIPB') 
			END
			AS wIOUPenaltyeCardCodeIn,
			ioup.wRemark,ioup.wSysRemark,ioup.wAgentCodeIn

			FROM #sIOUPenalty_Flow2 ioup

			INNER JOIN #tmpCurrRate cr
			ON cr.wCurrCode = ioup.wRtnCurrCode
			AND cr.wToCurrCode = ioup.wCurrCode

			INNER JOIN #tmpCurrRate crHKD
			ON crHKD.wCurrCode = ioup.wCurrCode
			AND crHKD.wToCurrCode = 'HKD'

			INNER JOIN #tmpCurrRate crRtn
			ON crRtn.wCurrCode = ioup.wCurrCode
			AND crRtn.wToCurrCode = ioup.wRtnCurrCode

			LEFT JOIN eSpecialIOUTran siou 
			ON ioup.wIOURid = siou.RowID
			AND ioup.wRefNo = siou.wRefNo

			LEFT JOIN dbo.eIOUTran iou 
			ON ioup.wIOURid = iou.RowID      
			AND ioup.wRefNo = iou.wRefNo
		)

		INSERT INTO #sXMLIOUPenalty 
		SELECT TmpID ,
			   wRowNum ,
			   wCompNo,
			   wCageCodeIn,
			   wCounter,
			   RowID ,
			   wRefNo ,
			   wIOURid ,
			   wPenalty ,
			   wPenaltyRtnCurr,
			   wRtnPenaltyOrg ,
			   wRtnPenalty ,
			   wCurrCode,
			   wFxRate,
			   wFxRateToHKD,
			   wRtnCurrCode,
			   wIOUPenaltyeCardCodeIn,
			   wRemark,
			   wSysRemark,
			   wMType AS wIOUType,
			   wAgentCodeIn
			  FROM  cte_IOUPenalty		
		ORDER BY cte_IOUPenalty.TmpID
			  
	END
  
	IF (@sFlow = 3 AND @pActionType = 'I')
	BEGIN
		SET @pActionType = 'R'

		UPDATE ds SET 
		wIOUType = ds.wMType, 
		wPenaltyRtnAmount = ds.wOutAmt, 
		wRefNo = ioup.wRefNo
		FROM #sDataSet_SetPenaltyCentre ds 
		INNER JOIN dbo.eIOUPenalty ioup
		ON ds.wPenaltyRID = ioup.RowID

		INSERT INTO #sXMLIOUPenalty 
		SELECT TmpID = ROW_NUMBER() OVER(ORDER BY ds.wRowNum,ioup.wCurDateTime),
		ds.wRowNum,ds.wCompNo,ds.wCageCodeIn,ds.wCounter,
		ioup.RowID,ioup.wRefNo,ioup.wIOURid,ioup.wInAmt - ioup.wTotSettleAmt AS wPenalty,ioup.wInAmt - ioup.wTotSettleAmt AS wPenaltyRtnCurr, 
		0 AS wRtnPenaltyOrg, 0 AS wRtnPenalty, ioup.wCurrCode, ds.wFxRate,crHKD.wFxRate AS wFxRateToHKD, ds.wCurrCode,

		/*** 存卡 (戶口[過期M],名[過期M息咭]) ***/
		-- 海外 (use 華1 card only)
		CASE WHEN ds.wIOUType = 'F' THEN (select wValue from mSysTable where wItemCode = 'IOUPENALTY_F_CHIPB')
		WHEN ds.wIOUType = 'Y' THEN 
			-- 營運卡
			CASE WHEN siou.wCheckOutDatetime IS NULL OR siou.wCheckOutDatetime >= '20140301' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01')
			-- 太股3388
			WHEN siou.wCheckOutDatetime BETWEEN '20131201' AND '20140228' THEN (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02')
			-- 2柜 OP#1484          
			ELSE (SELECT wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB03') END 
		ELSE  
		(SELECT wValue From mSysTable s Where wItemCode = 'IOUPENALTY_CHIPB') 
		END
		AS wIOUPenaltyeCardCodeIn,
		ds.wRemark,ds.wSysRemark,ds.wIOUType,ioup.wAgentCodeIn		

		FROM #sDataSet_SetPenaltyCentre ds
		INNER JOIN dbo.eIOUPenalty ioup
		ON ds.wPenaltyRID = ioup.RowID
		AND ioup.wStatus = 'O'
		AND ioup.wInAmt - ioup.wTotSettleAmt > 0
		AND ioup.wDisable_Permanent = 0 
		AND ioup.wDisable_Current = 0
		AND ioup.wCurrCode = ds.wCurrCode
		AND ioup.wAgentCodeIn = ds.wAgentCodeIn
		INNER JOIN #tmpCurrRate crHKD
		ON crHKD.wCurrCode = ioup.wCurrCode
		AND crHKD.wToCurrCode = 'HKD'
		LEFT JOIN eSpecialIOUTran siou ON
		ioup.wIOURid = siou.RowID  
		
		IF (SELECT COUNT(1) FROM #sXMLIOUPenalty) = 0
		BEGIN
			SET @pErrCode = 10010001          
			SET @pErrMsg = N'還款出錯'	
			RAISERROR (@pErrMsg, 16, 1);		      
		END      
	END  
	
	--SELECT * FROM #sXMLIOUPenalty  
	--SELECT * FROM #sDataSet_SetPenaltyCentre
  
	-- Update Return Amount and Remark
	IF (@pActionType = 'R')
	BEGIN
    
		--Checking if no penalty
		IF (SELECT COUNT(*) FROM #sXMLIOUPenalty) = 0
		BEGIN
			SET @pErrCode = 10010002          
			SET @pErrMsg = N'戶口沒有罰息記錄'
			RAISERROR (@pErrMsg, 16, 1);
		END

		SELECT @sLoopCount =  COUNT(*) FROM #sDataSet_SetPenaltyCentre
		SET @sLoopStart = 1   
		
		DECLARE @sTmpPenaltySum NUMERIC(18,4)

		-- Loop and fill Return Amount
		WHILE @sLoopStart <= @sLoopCount
		BEGIN

			SET @sTmpRtnPenalty = 0
			SELECT @sTmpRtnPenalty_Org = wPenaltyRtnAmount, @sTmpRtnPenalty = wPenaltyRtnAmount FROM #sDataSet_SetPenaltyCentre WHERE wRowNum = @sLoopStart

			SELECT @sTmpPenaltySum = SUM(wPenaltyRtnCurr) FROM #sXMLIOUPenalty WHERE wRowNum = @sLoopStart
			SET @sTmpPenaltySum = CEILING(@sTmpPenaltySum)

			IF (@sTmpRtnPenalty_Org > @sTmpPenaltySum)
			BEGIN
				SET @pErrCode = 10010003          
				SET @pErrMsg = N'還息金額過大 SetPenaltyCentre'
				RAISERROR (@pErrMsg, 16, 1);
			END 

			--Check & Update Return Penalty
			IF @pErrCode = 0
			BEGIN
				;WITH cte_IOUPenalty AS (
					SELECT TOP 1000000 * FROM #sXMLIOUPenalty WHERE wRowNum = @sLoopStart ORDER BY TmpID 
				)
			
				UPDATE cte_IOUPenalty
				SET 
				wRtnPenaltyOrg = (@sTmpRtnPenalty_Org - @sTmpRtnPenalty)  
				,wRtnPenalty = ROUND(CASE WHEN wPenalty >= CEILING((@sTmpRtnPenalty_Org - @sTmpRtnPenalty) * wFxRate) THEN CEILING((@sTmpRtnPenalty_Org - @sTmpRtnPenalty) * wFxRate) ELSE wPenalty END,0)
				,@sTmpRtnPenalty_Org = CASE WHEN  @sTmpRtnPenalty_Org = @sTmpRtnPenalty THEN @sTmpRtnPenalty_Org ELSE @sTmpRtnPenalty END 
				,@sTmpRtnPenalty = ROUND(CASE WHEN wPenalty >= @sTmpRtnPenalty * wFxRate THEN 0 ELSE @sTmpRtnPenalty - CEILING(wPenalty / wFxRate) END,0)

			END      
			 
			SET @sLoopStart = @sLoopStart + 1			      
		END      

		-- Delete Data when 0
		DELETE FROM #sXMLIOUPenalty WHERE wRtnPenalty = 0

		-- Sorting
		UPDATE ioup SET ioup.TmpID = ioup2.SortOrder 
		FROM #sXMLIOUPenalty ioup
				INNER JOIN	(SELECT ROW_NUMBER() OVER (ORDER BY TmpID) AS SortOrder, 
								ioup.* 
							FROM  #sXMLIOUPenalty ioup
						) ioup2 ON ioup.TmpID = ioup2.TmpID;

		---------------------------------------------------------------------------------------
		--Update Remark
		SELECT @sIOURemark = wRemark FROM #sDataSet_SetPenaltyCentre

		/*
		
		REPLACE(wRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT(@sLoopPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50)) ELSE '' END + '<wPenalty>'
		
		*/
		SELECT @sLoopCount = COUNT(*) FROM #sXMLIOUPenalty
		SET @sLoopStart = 1  
		
		WHILE @sLoopStart <= @sLoopCount
		BEGIN
        
			SELECT @sIOURemark = REPLACE(@sIOURemark,'[wPenalty]', N'借貸單 ' + wRefNo + N' 扣減 ' + wCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT(wRtnPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN wCurrCode != wRtnCurrCode THEN N' 兌' + wRtnCurrCode +  N'匯率:' + CAST( wFxRate AS VARCHAR(50)) ELSE '' END + '[wPenalty]')
			FROM #sXMLIOUPenalty WHERE TmpID = @sLoopStart

			SET @sLoopStart = @sLoopStart + 1
		END

		SET @sIOURemark = REPLACE(@sIOURemark,'[wPenalty]','');

		SET @pRtnRemark = @sIOURemark

		UPDATE #sDataSet_SetPenaltyCentre SET wRemark = @sIOURemark, wSysRemark = @sIOURemark
		UPDATE #sXMLIOUPenalty SET wRemark = @sIOURemark, wSysRemark = @sIOURemark

		--SELECT * FROM #sDataSet_SetPenaltyCentre
		--SELECT * FROM #sXMLIOUPenalty
	END   

	--SELECT * FROM #sXMLIOUPenalty  
	--SELECT * FROM #sDataSet_SetPenaltyCentre

	--Check if Update record had settle before
	IF (@pErrCode = 0 AND @pActionType IN ('U','D') )
	BEGIN
		IF (SELECT wTotSettleAmt FROM dbo.eIOUPenalty ioup
		INNER JOIN #sDataSet_SetPenaltyCentre ds
		ON ioup.RowID = ds.RowID
		AND ioup.wInAmt <> ds.wCurPenalty) > 0
		BEGIN
			IF @sDisable_Penalty=0
			BEGIN
				SET @pErrCode = 10010004
				SET @pErrMsg = N'已有還息記錄,不能修改或刪除'		
				RAISERROR (@pErrMsg, 16, 1);
			END
			ELSE
			BEGIN
			   	IF (SELECT COUNT(0) FROM dbo.eIOUPenalty ioup
				INNER JOIN #sDataSet_SetPenaltyCentre ds
				ON ioup.RowID = ds.RowID
				AND ioup.wInAmt <> ds.wCurPenalty AND ds.wCurPenalty<(ioup.wInAmt - ioup.wTotSettleAmt) ) > 0
				BEGIN
					SET @pErrCode = 10010005
					SET @pErrMsg = N'已有還息記錄,罰息金額不能小於罰息餘額'	
					RAISERROR (@pErrMsg, 16, 1);
				END 
			END
		END 
	END

	--Check if Update Settle Record Amount
	IF (@pErrCode = 0 AND @pActionType = 'U')
	BEGIN
		IF (SELECT ds.wActionType FROM dbo.eIOUPenalty ioup
		INNER JOIN #sDataSet_SetPenaltyCentre ds
		ON ioup.RowID = ds.RowID
		AND ioup.wOutAmt <> ds.wOutAmt) = 'ADJ'
		BEGIN

			SET @pErrCode = 10010006
			SET @pErrMsg = N'還息記錄,不能修改金額'	
			RAISERROR (@pErrMsg, 16, 1);

		END 
	END




	--Insert--------------------------------------------------------------------------------------------------------------------------------------------------

	BEGIN TRY  
  
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
	    END  
		IF (@pErrCode = 0 AND @pActionType IN ('I','U','D'))
		BEGIN
  
			SET @sXMLStr = ''

			SET @sXMLStr = (
			SELECT 
			ds.RowID AS RowID
			,1 AS TmpID
			,ds.wCompNo AS wCompNo
			,ISNULL(ioup.wCageCodeIn,cs.wCageCodeIn) AS wCageCodeIn
			,ISNULL(ioup.wDate,cs.wDate) AS wDate
			,ISNULL(ioup.wShift,cs.wShift) AS wShift
			,ISNULL(ioup.wCurDateTime,ds.wCurDateTime) AS wCurDateTime
			,ISNULL(ds.wPeriodCodeIn,sp.wPeriodCodeIn) AS wPeriodCodeIn
			,ds.RowID AS wTranNo
			,ds.wAgentCodeIn AS wAgentCodeIn
			,ds.wCurPenalty AS wInAmt
			,ISNULL(ds.wOutAmt,'0') as wOutAmt
			,ISNULL(ioup.wSettleTranNo,'') AS wSettleTranNo
			,ISNULL(ioup.wTotSettleAmt,0) AS wTotSettleAmt
			,ISNULL(ds.wItemType,'') AS wItemType
			,ds.wRemark AS wRemark
			,@pUpdBy AS wUpdBy
			,@pUpdDt AS wUpdDt
			,ds.wRefNo AS wRefNo
			,ds.wIOURid AS wIOURid
			,ds.wCreateDate AS wCreateDate
			,ISNULL(ds.wAmount,0) AS wAmount
			,ioup.wCreditDays AS wCreditDays
			,ds.wPenaltyStartDate AS wPenaltyStartDate
			,ds.wBFRemain AS wBFRemain
			,ds.wRtnAmt AS wRtnAmt
			,ioup.wRtnDate AS wRtnDate
			,ds.wPenaltyDays AS wPenaltyDays
			,ds.wPenaltyRate AS wPenaltyRate
			,ds.wCurPenalty AS wCurPenalty
			,ioup.wRemainAmt AS wRemainAmt
			,ds.wDisable_Permanent AS wDisable_Permanent
			,ds.wDisable_Current AS wDisable_Current
			,ds.wDisable_Penalty AS wDisable_Penalty
			,ISNULL(ioup.wStatus,'O') AS wStatus
			,ISNULL(ioup.wActionType,'') AS wActionType
			,ioup.wLastSettleDate AS wLastSettleDate
			,ioup.wPenaltyRID AS wPenaltyRID
			,ISNULL(ioup.wSystem,'') AS wSystem
			,ds.wYearMth AS wYearMth
			,ioup.wLastGenDate AS wLastGenDate
			,ioup.wSettleInstantTranNo AS wSettleInstantTranNo
			,ds.wMType AS wMType
			,ISNULL(ioup.wSettleType,'') AS wSettleType
			,ds.wCurrCode AS wCurrCode
			,ds.wFxRate AS wFxRate
			,ds.wCurPenaltyHKD AS wInAmtHKD
			,ISNULL(ds.wOutAmtHKD,0) AS wOutAmtHKD
			,ISNULL(ioup.wTotSettleAmtHKD,0) AS wTotSettleAmtHKD
			,ISNULL(ds.wAmountHKD,'0') AS wAmountHKD
			,ds.wBFRemainHKD AS wBFRemainHKD
			,ds.wRtnAmtHKD AS wRtnAmtHKD
			,ds.wCurPenaltyHKD AS wCurPenaltyHKD
			,ioup.wRemainAmtHKD AS wRemainAmtHKD
			,ISNULL(ioup.wGuid,@pGuid) AS wGuid

			FROM #sDataSet_SetPenaltyCentre ds	
			LEFT JOIN dbo.eIOUPenalty ioup
			ON ds.RowID = ioup.RowID		
			INNER JOIN dbo.eCompShift cs
			ON ds.wCompNo = cs.wCompNo
			AND ds.wCageCodeIn = cs.wCageCodeIn
			AND cs.wComplete = 0
			INNER JOIN mSettlePeriod sp 
			ON sp.wCompNo = ds.wCompNo
			AND sp.wCageCodeIn = ds.wCageCodeIn
			AND cs.wDate between sp.wStartDate And sp.wEndDate
			FOR XML RAW('Record'), ROOT('DataSet') )      

			EXEC [spa].[SetIOUPenalty] @sXMLStr, @pActionType, @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnXML OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
			END
						
			-- Get Back RowID---------------------------------------------------------------
			EXEC sp_xml_preparedocument @sRtnDocHandle OUTPUT, @sRtnXML 
		
			INSERT INTO #sDataSet_RtnData
			SELECT *			
			FROM OPENXML (@sRtnDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, TmpID BIGINT
			)     

			EXEC sp_xml_removedocument @sRtnDocHandle  			
			
			-- Update eMonthlyInterest wPenaltyID
			UPDATE #sDataSet_eIOUPenaltyDtl SET wPenaltyRID = (SELECT TOP 1 RowID FROM #sDataSet_RtnData) 
			-------------------------------------------------------------------------------

			IF	(SELECT COUNT(1) FROM #sDataSet_eIOUPenaltyDtl WHERE wRecordState = 0 AND wCurPenalty > 0) > 0
			BEGIN
            
				SET @sXMLStr = ''

				-- Insert
				SET @sXMLStr = (
					SELECT
						RowID = ds.RowID,
						wPenaltyRID = ds.wPenaltyRID,
						wYearMth = ds.wYearMth,
						wDate = ds.wDate,
						wIOURid = ds.wIOURid,
						wCurrCode = ds.wCurrCode,
						wFxRate = ds.wFxRate,
						wBFRemain = ds.wBFRemain,
						wBFRemainHKD = ds.wBFRemainHKD,
						wRtnAmt = ds.wRtnAmt,
						wRtnAmtHKD = ds.wRtnAmtHKD,
						wRtnDate = ds.wRtnDate,
						wPenaltyDays = ds.wPenaltyDays,
						wPenaltyRate = ds.wPenaltyRate,
						wCurPenalty = ds.wCurPenalty,
						wCurPenaltyHKD = ds.wCurPenaltyHKD,
						wRemainAmt = ds.wRemainAmt,
						wRemainAmtHKD = ds.wRemainAmtHKD,
						wStatus = ds.wStatus,
						wMType = ds.wMType,--set in client
						wUpdBy = @pUpdBy,--set in client
						wUpdDt = @pUpdDt,
						wType = 'D',
						wRecordState = ds.wRecordState--set in client
				FROM #sDataSet_eIOUPenaltyDtl ds WHERE ds.wRecordState = 0
				FOR XML RAW('Record'), ROOT('DataSet')) 

				EXEC [spa].[SetIOUPenaltyDtl] @sXMLStr,'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
               
			    IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END

			IF	(SELECT COUNT(1) FROM #sDataSet_eIOUPenaltyDtl WHERE wRecordState = 1) > 0
			BEGIN
				SET @sXMLStr = ''

				-- Update
				SET @sXMLStr = (
					SELECT
						RowID = ds.RowID,
						wPenaltyRID = ds.wPenaltyRID,
						wYearMth = ds.wYearMth,
						wDate = ds.wDate,
						wIOURid = ds.wIOURid,
						wCurrCode = ds.wCurrCode,
						wFxRate = ds.wFxRate,
						wBFRemain = ds.wBFRemain,
						wBFRemainHKD = ds.wBFRemainHKD,
						wRtnAmt = ds.wRtnAmt,
						wRtnAmtHKD = ds.wRtnAmtHKD,
						wRtnDate = ds.wRtnDate,
						wPenaltyDays = ds.wPenaltyDays,
						wPenaltyRate = ds.wPenaltyRate,
						wCurPenalty = ds.wCurPenalty,
						wCurPenaltyHKD = ds.wCurPenaltyHKD,
						wRemainAmt = ds.wRemainAmt,
						wRemainAmtHKD = ds.wRemainAmtHKD,
						wStatus = ds.wStatus,
						wMType = ds.wMType,--set in client
						wUpdBy = @pUpdBy,--set in client
						wUpdDt = @pUpdDt,
						wType = 'D',
						wRecordState = ds.wRecordState--set in client
				FROM #sDataSet_eIOUPenaltyDtl ds WHERE ds.wRecordState = 1
				FOR XML RAW('Record'), ROOT('DataSet')) 

				EXEC [spa].[SetIOUPenaltyDtl] @sXMLStr,'U', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

			END
            
			IF	(SELECT COUNT(1) FROM #sDataSet_eIOUPenaltyDtl WHERE wRecordState = 2) > 0
			BEGIN
				SET @sXMLStr = ''

				-- Delete 
				SET @sXMLStr = (
					SELECT
						RowID = ds.RowID,
						wPenaltyRID = ds.wPenaltyRID,
						wYearMth = ds.wYearMth,
						wDate = ds.wDate,
						wIOURid = ds.wIOURid,
						wCurrCode = ds.wCurrCode,
						wFxRate = ds.wFxRate,
						wBFRemain = ds.wBFRemain,
						wBFRemainHKD = ds.wBFRemainHKD,
						wRtnAmt = ds.wRtnAmt,
						wRtnAmtHKD = ds.wRtnAmtHKD,
						wRtnDate = ds.wRtnDate,
						wPenaltyDays = ds.wPenaltyDays,
						wPenaltyRate = ds.wPenaltyRate,
						wCurPenalty = ds.wCurPenalty,
						wCurPenaltyHKD = ds.wCurPenaltyHKD,
						wRemainAmt = ds.wRemainAmt,
						wRemainAmtHKD = ds.wRemainAmtHKD,
						wStatus = ds.wStatus,
						wMType = ds.wMType,--set in client
						wUpdBy = @pUpdBy,--set in client
						wUpdDt = @pUpdDt,
						wType = 'D',
						wRecordState = ds.wRecordState--set in client
				FROM #sDataSet_eIOUPenaltyDtl ds WHERE ds.wRecordState = 2
				FOR XML RAW('Record'), ROOT('DataSet')) 

				EXEC [spa].[SetIOUPenaltyDtl] @sXMLStr,'D', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END          


			IF (@pActionType = 'D')
			BEGIN
				-- Gen Delete to IOU Penalty Agent Detail ------------------------------------------------------------------
				SET @sXMLStr = ''

				SET @sXMLStr = (
				SELECT 
				ioupad.RowID 
				,ioupad.wPenaltyRID
				,ioupad.wPenaltyDtlRID
				,ioupad.wPenaltySettleRID
				,ioupad.wFreezeDtlRID
				FROM dbo.eIOUPenaltyAgentDtlTran ioupad
				INNER JOIN #sDataSet_SetPenaltyCentre ds
				ON (ioupad.wPenaltyRID = ds.wPenaltyRID OR ISNULL(ds.wPenaltyRID,'') = '')
				AND ioupad.wPenaltySettleRID = ds.RowID
				AND ioupad.wType = 'ADJ'
				FOR XML RAW('Record'), ROOT('DataSet') )
				
				EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sXMLStr, 'D', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				
				--------------------------------------------------------------------------------------------------					
				-- Gen Insert to IOU Penalty Settle------------------------------------------------------------------
				SET @sXMLStr = ''

				SET @sXMLStr = (
				SELECT 
				-1 AS RowID
				,ioups.wCompNo
				,ioups.wCageCodeIn
				,ioups.wPenaltyRID
				,ioups.wSettleRID 
				,ioups.wCurrCode
				,ioups.wFxRate
				,ioups.wAmount * -1 AS wAmount
				,ioups.wAmountHKD * -1 AS wAmountHKD 
				,ioups.wType
				,@pUpdBy AS wUpdBy
				,@pUpdDt AS wUpdDt
				,ioups.wSettleInstantTranNo
				,ioups.wMType
				,ioups.wAmountOrg * -1 AS wAmountOrg

				FROM dbo.eIOUPenaltySettle ioups
				INNER JOIN #sDataSet_SetPenaltyCentre ds
				ON ioups.wSettleRID = ds.RowID
				INNER JOIN dbo.eCompShift cs
				ON ioups.wCompNo = cs.wCompNo
				AND ioups.wCageCodeIn = cs.wCageCodeIn
				AND cs.wComplete = 0
				INNER JOIN mSettlePeriod sp 
				ON sp.wCompNo = ioups.wCompNo
				AND sp.wCageCodeIn = ioups.wCageCodeIn
				AND cs.wDate between sp.wStartDate And sp.wEndDate
				FOR XML RAW('Record'), ROOT('DataSet') )

				EXEC [spa].[SetIOUPenaltySettle] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
								
			END

		END      
		ELSE IF (@pErrCode = 0 AND @pActionType = 'R')
		BEGIN
		
			-- Gen Insert to IOU Penalty------------------------------------------------------------------
			IF @sFlow IN (1,3)
			BEGIN
				SET @sXMLStr = ''

				SET @sXMLStr = (
				SELECT 
				ds.RowID AS RowID
				,ioup.TmpID AS TmpID
				,ioup.wCompNo AS wCompNo
				,ioup.wCageCodeIn AS wCageCodeIn
				,cs.wDate AS wDate
				,cs.wShift AS wShift
				,ds.wCurDateTime AS wCurDateTime
				,ISNULL(ds.wPeriodCodeIn,sp.wPeriodCodeIn) AS wPeriodCodeIn
				,ds.RowID AS wTranNo
				,ISNULL(ioup.wAgentCodeIn,ds.wAgentCodeIn) AS wAgentCodeIn
				,0 AS wInAmt
				,ioup.wRtnPenalty AS wOutAmt
				,'' AS wSettleTranNo
				,0 AS wTotSettleAmt
				,ds.wItemType AS wItemType
				,ioup.wRemark AS wRemark
				,@pUpdBy AS wUpdBy
				,@pUpdDt AS wUpdDt
				,ioup.wRefNo AS wRefNo
				,ioup.wIOURid AS wIOURid
				,NULL AS wCreateDate
				,NULL AS wAmount
				,NULL AS wCreditDays
				,NULL AS wPenaltyStartDate
				, 0 AS wBFRemain
				,NULL AS wRtnAmt
				,NULL AS wRtnDate
				,NULL AS wPenaltyDays
				,NULL AS wPenaltyRate
				,NULL AS wCurPenalty
				,NULL AS wRemainAmt
				,0 AS wDisable_Permanent
				,0 AS wDisable_Current
				,'O' AS wStatus
				,'ADJ' AS wActionType
				,NULL AS wLastSettleDate
				,ds.wPenaltyRID AS wPenaltyRID
				,'' AS wSystem
				,NULL AS wYearMth
				,NULL AS wLastGenDate
				,NULL AS wSettleInstantTranNo
				,ds.wIOUType AS wMType
				,ds.wIOUType AS wSettleType
				,ds.wCurrCode AS wCurrCode
				,ds.wFxRate AS wFxRate
				, 0 AS wInAmtHKD
				,ioup.wRtnPenalty * ds.wFxRate AS wOutAmtHKD
				,0 AS wTotSettleAmtHKD
				,NULL AS wAmountHKD
				,0 AS wBFRemainHKD
				,NULL AS wRtnAmtHKD
				,NULL AS wCurPenaltyHKD
				,NULL AS wRemainAmtHKD
				,@pGuid AS wGuid

				FROM  #sXMLIOUPenalty ioup
				INNER JOIN #sDataSet_SetPenaltyCentre ds
				ON ds.wRefNo = ioup.wRefNo
				AND ds.wRowNum = ioup.wRowNum
				INNER JOIN dbo.eCompShift cs
				ON ioup.wCompNo = cs.wCompNo
				AND ioup.wCageCodeIn = cs.wCageCodeIn
				AND cs.wComplete = 0
				INNER JOIN mSettlePeriod sp 
				ON sp.wCompNo = ioup.wCompNo
				AND sp.wCageCodeIn = ioup.wCageCodeIn
				AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
				WHERE ioup.wRtnPenalty > 0
				FOR XML RAW('Record'), ROOT('DataSet') )
					  	
			END
			ELSE
			BEGIN
				--Group Amount

				SET @sXMLStr = ''

				SET @sXMLStr = (
				SELECT 
				ds.RowID AS RowID
				,1 AS TmpID
				,ds.wCompNo AS wCompNo
				,ds.wCageCodeIn AS wCageCodeIn
				,cs.wDate AS wDate
				,cs.wShift AS wShift
				,ds.wCurDateTime AS wCurDateTime
				,ISNULL(ds.wPeriodCodeIn,sp.wPeriodCodeIn) AS wPeriodCodeIn
				,ds.RowID AS wTranNo
				,ds.wAgentCodeIn AS wAgentCodeIn
				,0 AS wInAmt
				,SUM(ioup.wRtnPenaltyOrg) AS wOutAmt
				,'' AS wSettleTranNo
				,0 AS wTotSettleAmt
				,ds.wItemType AS wItemType
				,ds.wRemark AS wRemark
				,@pUpdBy AS wUpdBy
				,@pUpdDt AS wUpdDt
				,'' AS wRefNo
				,'' AS wIOURid
				,NULL AS wCreateDate
				,NULL AS wAmount
				,NULL AS wCreditDays
				,NULL AS wPenaltyStartDate
				, 0 AS wBFRemain
				,NULL AS wRtnAmt
				,NULL AS wRtnDate
				,NULL AS wPenaltyDays
				,NULL AS wPenaltyRate
				,NULL AS wCurPenalty
				,NULL AS wRemainAmt
				,0 AS wDisable_Permanent
				,0 AS wDisable_Current
				,'O' AS wStatus
				,'ADJ' AS wActionType
				,NULL AS wLastSettleDate
				,NULL AS wPenaltyRID
				,'' AS wSystem
				,NULL AS wYearMth
				,NULL AS wLastGenDate
				,NULL AS wSettleInstantTranNo
				,ioup.wIOUType AS wMType
				,'INT' AS wSettleType
				,ds.wCurrCode AS wCurrCode
				,ds.wFxRate AS wFxRate
				, 0 AS wInAmtHKD
				,SUM(ioup.wRtnPenalty * ds.wFxRate) AS wOutAmtHKD
				,0 AS wTotSettleAmtHKD
				,NULL AS wAmountHKD
				,0 AS wBFRemainHKD
				,NULL AS wRtnAmtHKD
				,NULL AS wCurPenaltyHKD
				,NULL AS wRemainAmtHKD
				,@pGuid AS wGuid

				FROM  #sXMLIOUPenalty ioup
				INNER JOIN #sDataSet_SetPenaltyCentre ds
				ON ISNULL(ds.wRefNo,'') = ''
				AND ds.wRowNum = ioup.wRowNum
				INNER JOIN dbo.eCompShift cs
				ON ds.wCompNo = cs.wCompNo
				AND ds.wCageCodeIn = cs.wCageCodeIn
				AND cs.wComplete = 0
				INNER JOIN mSettlePeriod sp 
				ON sp.wCompNo = ds.wCompNo
				AND sp.wCageCodeIn = ds.wCageCodeIn
				AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
				WHERE ioup.wRtnPenalty > 0
				GROUP BY ds.RowID, ds.wCompNo, ds.wCageCodeIn, cs.wCageCodeIn, cs.wDate, cs.wShift, ds.wCurDateTime, ISNULL(ds.wPeriodCodeIn,sp.wPeriodCodeIn), ds.wAgentCodeIn, ds.wRemark, ds.wCurrCode, ds.wFxRate, ioup.wIOUType, ds.wItemType
				FOR XML RAW('Record'), ROOT('DataSet') )				
				
			END   
			
			EXEC [spa].[SetIOUPenalty] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnXML OUTPUT  
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END     

			-- Get Back RowID---------------------------------------------------------------
			EXEC sp_xml_preparedocument @sRtnDocHandle OUTPUT, @sRtnXML 
		
			INSERT INTO #sDataSet_RtnData
			SELECT *			
			FROM OPENXML (@sRtnDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, TmpID BIGINT
			)     

			EXEC sp_xml_removedocument @sRtnDocHandle  
			
			-- Update eMonthlyInterest wPenaltyID
			UPDATE dbo.eMonthlyInterest SET wPenaltyID = (SELECT TOP 1 RowID FROM #sDataSet_RtnData) WHERE wGuid = @pGuid
			--------------------------------------------------------------------------------------------------
			--Loop Gen Insert to IOU Penalty AgentDtl Tran------------------------------------------------------------------

			SELECT *, CONVERT(BIGINT,0) AS wAdjRowID INTO #sIOUPenaltyAgentDtlTran FROM dbo.eIOUPenaltyAgentDtlTran WHERE 1 = 0

			CREATE TABLE #sIOUPenaltyAgentDtlTranReturn ( 
			wSeq INT, RowID bigint, wPenaltyRID bigint, wPenaltyDtlRID bigint, wPenaltySettleRID bigint, wAgentCodeIn varchar(14), wDate DATE,
			wFreezeRate decimal(12,6), wCurrCode varchar(3), wFxRate decimal(12,6), wAmount decimal(18,4), wAmountHKD decimal(18,4),
			wRtnPenalty decimal(18,4),wFreezeDtlRID BIGINT)

			SELECT @sLoopCount =  COUNT(*) FROM #sXMLIOUPenalty
			SET @sLoopStart = 1  
			
			WHILE @sLoopStart <= @sLoopCount
			BEGIN
				
				TRUNCATE TABLE #sIOUPenaltyAgentDtlTranReturn
				
				SET @sTmpRtnPenalty_Org = 0
				SET @sTmpRtnPenalty = 0
				SELECT @sTmpRtnPenalty_Org = wRtnPenalty, @sTmpRtnPenalty = wRtnPenalty FROM #sXMLIOUPenalty WHERE TmpID = @sLoopStart
				
				IF (@sTmpRtnPenalty > 0) BEGIN									

					INSERT INTO #sIOUPenaltyAgentDtlTranReturn (
					wSeq
					,RowID
					,wPenaltyRID
					,wPenaltyDtlRID
					,wPenaltySettleRID
					,wAgentCodeIn
					,wDate
					,wFreezeRate
					,wCurrCode
					,wFxRate
					,wAmount
					,wAmountHKD
					,wRtnPenalty
					,wFreezeDtlRID)
					SELECT
					ROW_NUMBER() OVER (ORDER BY ioupad.wAgentCodeIn,ioupd.wDate,ioupad.wFreezeRate DESC)
					,ioupad.RowID
					,ioupad.wPenaltyRID
					,ioupad.wPenaltyDtlRID
					,ISNULL(rds.RowID,(SELECT TOP 1 RowID FROM #sDataSet_RtnData)) AS wPenaltySettleRID
					,ioupad.wAgentCodeIn
					,ioupd.wDate
					,ioupad.wFreezeRate
					,ioupad.wCurrCode
					,ioupad.wFxRate
					,ioupad.wAmount - ioupad.wTotSettleAmt
					,ioupad.wAmountHKD - ioupad.wTotSettleAmtHKD
					,0
					,ioupad.wFreezeDtlRID
					FROM dbo.eIOUPenaltyAgentDtlTran ioupad
					INNER JOIN dbo.eIOUPenaltyDtl ioupd
					ON ioupd.RowID = ioupad.wPenaltyDtlRID
					INNER JOIN #sXMLIOUPenalty ioup
					ON ioup.RowID = ioupad.wPenaltyRID
					LEFT JOIN #sDataSet_RtnData rds
					ON rds.TmpID = ioup.TmpID
					WHERE ioup.TmpID = @sLoopStart
					AND ioupad.wType != 'ADJ'
					AND ioupad.wStatus = 'O'
					AND ioupad.wAmount > ioupad.wTotSettleAmt				

					UPDATE #sIOUPenaltyAgentDtlTranReturn
					SET 
					wRtnPenalty = CASE WHEN wAmount >= @sTmpRtnPenalty_Org - @sTmpRtnPenalty THEN @sTmpRtnPenalty_Org - @sTmpRtnPenalty ELSE wAmount END
					,@sTmpRtnPenalty_Org = CASE WHEN  @sTmpRtnPenalty_Org = @sTmpRtnPenalty THEN @sTmpRtnPenalty_Org ELSE @sTmpRtnPenalty END 
					,@sTmpRtnPenalty = CASE WHEN wAmount >= @sTmpRtnPenalty THEN 0 ELSE @sTmpRtnPenalty - wAmount END

					--SELECT * FROM #sIOUPenaltyAgentDtlTranReturn
					--ORDER BY wDate,wFreezeRate DESC					
                    
					INSERT INTO #sIOUPenaltyAgentDtlTran(
					RowID
					,wPenaltyRID
					,wPenaltyDtlRID
					,wPenaltySettleRID
					,wAgentCodeIn
					,wCurDateTime
					,wFreezeRate
					,wCurrCode
					,wFxRate
					,wAmount
					,wAmountHKD
					,wType
					,wStatus
					,wTotSettleAmt
					,wTotSettleAmtHKD
					,wUpdBy
					,wUpdDt
					,wFreezeDtlRID
					,wAdjRowID					
					)
					SELECT 
					0 AS RowID
					,wPenaltyRID
					,wPenaltyDtlRID
					,wPenaltySettleRID
					,wAgentCodeIn
					,dbo.fnUTC8Now() AS wCurDateTime
					,wFreezeRate
					,wCurrCode
					,wFxRate
					,wRtnPenalty AS wAmount
					,wRtnPenalty * wFxRate AS wAmountHKD
					,'ADJ' AS wType
					,'C' AS  wStatus
					,0 AS wTotSettleAmt
					,0 AS wTotSettleAmtHKD
					,@pUpdBy AS wUpdBy
					,@pUpdDt AS wUpdDt
					,wFreezeDtlRID
					,RowID AS wAdjRowID					
					FROM #sIOUPenaltyAgentDtlTranReturn
					WHERE wRtnPenalty > 0
										
				END

				SET @sLoopStart = @sLoopStart + 1
			END

			--SELECT * FROM #sIOUPenaltyAgentDtlTran

			SET @sXMLStr = ''
			SET @sXMLStr = (
			SELECT * FROM #sIOUPenaltyAgentDtlTran
			FOR XML RAW('Record'), ROOT('DataSet') )

			EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--------------------------------------------------------------------------------------------------
			-- Gen Insert to IOU Penalty Settle------------------------------------------------------------------
			SET @sXMLStr = ''

			SET @sXMLStr = (
			SELECT 
			ds.RowID
			,ioup.wCompNo
			,ioup.wCageCodeIn
			,ioup.RowID AS wPenaltyRID
			,ISNULL(rds.RowID,(SELECT TOP 1 RowID FROM #sDataSet_RtnData)) AS wSettleRID
			,ioup.wCurrCode
			,ioup.wFxRateToHKD AS wFxRate
			,ioup.wRtnPenalty AS wAmount
			,ioup.wRtnPenalty * ioup.wFxRateToHKD AS wAmountHKD
			,'ADJ' AS wType
			,@pUpdBy AS wUpdBy
			,@pUpdDt AS wUpdDt
			,NULL AS wSettleInstantTranNo
			,ioup.wIOUType AS wMType
			,ioup.wRtnPenaltyOrg AS wAmountOrg

			FROM #sXMLIOUPenalty ioup
			INNER JOIN #sDataSet_SetPenaltyCentre ds
			ON (ds.wRefNo = ioup.wRefNo OR ISNULL(ds.wRefNo,'') = '')
			AND ds.wRowNum = ioup.wRowNum
			INNER JOIN dbo.eCompShift cs
			ON ioup.wCompNo = cs.wCompNo
			AND ioup.wCageCodeIn = cs.wCageCodeIn
			AND cs.wComplete = 0
			INNER JOIN mSettlePeriod sp 
			ON sp.wCompNo = ioup.wCompNo
			AND sp.wCageCodeIn = ioup.wCageCodeIn
			AND cs.wDate between sp.wStartDate And sp.wEndDate
			LEFT JOIN #sDataSet_RtnData rds
			ON rds.TmpID = ioup.TmpID
			WHERE ioup.wRtnPenalty > 0
			FOR XML RAW('Record'), ROOT('DataSet') )

			EXEC [spa].[SetIOUPenaltySettle] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--------------------------------------------------------------------------------------------------
			-- Gen Insert to Chip Tran------------------------------------------------------------------
			SELECT @sLoopCount =  COUNT(*) FROM #sXMLIOUPenalty WHERE @pIsCageProcess = 'Y'
			SET @sLoopStart = 1   
		
			-- Loop and fill Return Amount
			WHILE @sLoopStart <= @sLoopCount
			BEGIN
  
				IF (SELECT wRtnPenalty FROM #sXMLIOUPenalty WHERE TmpID = @sLoopStart) > 0 BEGIN

					SET @sXMLStr = '';
										
					IF @sFlow = 1
					BEGIN																																																																	
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = ioup.wCompNo 	
						,wCageCodeIn = ioup.wCageCodeIn
						,wCounter = ioup.wCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = 0
						,wDepositor	= (SELECT TOP 1 wCName FROM dbo.mAgent WHERE wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn)
						,wCustomerRid = ''
						,wIDNo = ''
						,wFuncCd = 'spa.SetPenaltyCentre'	
						,wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON ds.wRefNo = ioup.wRefNo 
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CASH'
						,wType = 'CASH'
						,wCompNo = 0
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = ioup.wRtnPenalty
						,wCurrCode = ds.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = ds.wFxRate
						,wRefNo = ds.wRefNo

						,wRemark = ioup.wRemark
						,wSysRemark = ioup.wSysRemark

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON ds.wRefNo = ioup.wRefNo 
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = ioup.wCompNo
						,wCageCodeIn = ioup.wCageCodeIn
						,wCounter = ioup.wCounter
						,wAmount = ioup.wRtnPenalty
						,wCurrCode = ds.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = ds.wFxRate
						,wRefNo = ds.wRefNo

						,wRemark = ioup.wRemark
						,wSysRemark = ioup.wSysRemark

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON ds.wRefNo = ioup.wRefNo
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModelDtl'), TYPE), 
							
						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
					END
					ELSE 
					BEGIN
  
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = ds.wCompNo 
						,wCageCodeIn = ds.wCageCodeIn	
						,wCounter = ds.wCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = 0
						,wDepositor	= (SELECT TOP 1 wCName FROM dbo.mAgent WHERE wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn)
						,wCustomerRid = ''
						,wIDNo = ''
						,wFuncCd = 'spa.SetPenaltyCentre'	
						,wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON (ds.wRefNo = ioup.wRefNo OR ISNULL(ds.wRefNo,'') = '')
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = ISNULL(ds.wDebutAgentCodeIn,ds.wAgentCodeIn)
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = ds.wCompNo
						,wCageCodeIn = ds.wCageCodein
						,wCounter = ds.wCounter
						,wAmount = ioup.wRtnPenaltyOrg
						,wCurrCode = ds.wCurrCode
						,wFxRate = ioup.wFxRate
						,wFxRateToHKD = ds.wFxRate
						,wRefNo = ds.wRefNo

						,wRemark = ioup.wRemark
						,wSysRemark = ioup.wSysRemark

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON (ds.wRefNo = ioup.wRefNo OR ISNULL(ds.wRefNo,'') = '')
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModelDtl'), TYPE), 
						
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = ioup.wIOUPenaltyeCardCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = ioup.wCompNo
						,wCageCodeIn = ioup.wCageCodeIn
						,wCounter = ioup.wCounter
						,wAmount = ioup.wRtnPenalty
						,wCurrCode = ioup.wCurrCode
						,wFxRate = ioup.wFxRate
						,wFxRateToHKD = ioup.wFxRateToHKD
						,wRefNo = ds.wRefNo

						,wRemark = ioup.wRemark
						,wSysRemark = ioup.wSysRemark

						FROM #sXMLIOUPenalty ioup
						INNER JOIN #sDataSet_SetPenaltyCentre ds
						ON (ds.wRefNo = ioup.wRefNo OR ISNULL(ds.wRefNo,'') = '')
						AND ds.wRowNum = ioup.wRowNum
						WHERE ioup.TmpID = @sLoopStart
						FOR XML RAW('TransferModelDtl'), TYPE), 
							
						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE),

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
                    
					END                  
					
					--SELECT @sXMLStr

					EXEC [spa].[SetTransferCentre] @sXMLStr,'N' ,'', 'N',@pGuid output,@pErrCode output,@pErrMsg OUTPUT

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				SET @sLoopStart = @sLoopStart + 1
			END 
			--------------------------------------------------------------------------------------------------
		END  
		ELSE IF (@pErrCode = 0 AND @pActionType = 'B')
		BEGIN

			SET @sXMLStr = ''

			SET @sXMLStr = (
			SELECT 
			-1 AS RowID
			,ioup.RowID AS TmpID
			,ioup.wCompNo
			,ioup.wCageCodeIn AS wCageCodeIn
			,cs.wDate AS wDate
			,cs.wShift AS wShift
			,ds.wCurDateTime
			,ISNULL(ds.wPeriodCodeIn, sp.wPeriodCodeIn) AS wPeriodCodeIn
			,-1 AS wTranNo
			,ioup.wAgentCodeIn
			,ioup.wInAmt
			,ioup.wOutAmt * -1 AS wOutAmt
			,ioup.wSettleTranNo
			,ioup.wTotSettleAmt
			,ioup.wItemType
			,ds.wRemark
			,@pUpdBy AS wUpdBy
			,@pUpdDt AS wUpdDt
			,ioup.wRefNo
			,ioup.wIOURid
			,ioup.wCreateDate
			,ioup.wAmount
			,ioup.wCreditDays
			,ioup.wPenaltyStartDate
			,ioup.wBFRemain
			,ioup.wRtnAmt
			,ioup.wRtnDate
			,ioup.wPenaltyDays
			,ioup.wPenaltyRate
			,ioup.wCurPenalty
			,ioup.wRemainAmt
			,ioup.wDisable_Permanent
			,ioup.wDisable_Current
			,ioup.wDisable_Penalty
			,ioup.wStatus
			,ioup.wActionType
			,ioup.wLastSettleDate
			,ioup.wPenaltyRID
			,ioup.wSystem
			,ioup.wYearMth
			,ioup.wLastGenDate
			,ioup.wSettleInstantTranNo
			,ioup.wMType
			,ioup.wSettleType
			,ioup.wCurrCode
			,ioup.wFxRate
			,ioup.wInAmtHKD
			,ioup.wOutAmtHKD * -1 AS wOutAmtHKD
			,ioup.wTotSettleAmtHKD
			,ioup.wAmountHKD
			,ioup.wBFRemainHKD
			,ioup.wRtnAmtHKD
			,ioup.wCurPenaltyHKD
			,ioup.wRemainAmtHKD
			,@pGuid AS wGuid

			FROM  #sDataSet_SetPenaltyCentre ds
			INNER JOIN eIOUPenalty ioup
			ON ioup.RowID = ds.wPenaltyRID
			INNER JOIN dbo.eCompShift cs
			ON ioup.wCompNo = cs.wCompNo
			AND ioup.wCageCodeIn = cs.wCageCodeIn
			AND cs.wComplete = 0
			INNER JOIN mSettlePeriod sp 
			ON sp.wCompNo = ioup.wCompNo
			AND sp.wCageCodeIn = ioup.wCageCodeIn
			AND cs.wDate between sp.wStartDate And sp.wEndDate
			FOR XML RAW('Record'), ROOT('DataSet') )			
			
			EXEC [spa].[SetIOUPenalty] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnXML OUTPUT       

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			-- Get Back RowID---------------------------------------------------------------
			EXEC sp_xml_preparedocument @sRtnDocHandle OUTPUT, @sRtnXML 
		
			INSERT INTO #sDataSet_RtnData
			SELECT *			
			FROM OPENXML (@sRtnDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, TmpID BIGINT
			)     

			
			-- Update eMonthlyInterest wPenaltyID
			UPDATE dbo.eMonthlyInterest SET wPenaltyID = (SELECT TOP 1 RowID FROM #sDataSet_RtnData) WHERE wGuid = @pGuid
			-------------------------------------------------------------------------------

			-- Gen Delete to IOU Penalty Agent Detail ------------------------------------------------------------------
			SET @sXMLStr = ''

			SET @sXMLStr = (
			SELECT 
			ioupad.RowID 
			,ioupad.wPenaltyRID
			,ioupad.wPenaltyDtlRID
			,ioupad.wPenaltySettleRID
			,ioupad.wFreezeDtlRID
			FROM dbo.eIOUPenaltyAgentDtlTran ioupad
			INNER JOIN #sDataSet_SetPenaltyCentre ds
			ON ioupad.wPenaltySettleRID = ds.wPenaltyRID
			AND ioupad.wType = 'ADJ'
			FOR XML RAW('Record'), ROOT('DataSet') )
				
			EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sXMLStr, 'D', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
				
			--------------------------------------------------------------------------------------------------					
			-- Gen Insert to IOU Penalty Settle------------------------------------------------------------------
			SET @sXMLStr = ''

			SET @sXMLStr = (
			SELECT 
			-1 AS RowID
			,ioups.wCompNo
			,ioups.wCageCodeIn
			,ioups.wPenaltyRID
			,rds.RowID AS wSettleRID
			,ioups.wCurrCode
			,ioups.wFxRate
			,ioups.wAmount * -1 AS wAmount
			,ioups.wAmountHKD * -1 AS wAmountHKD 
			,ioups.wType
			,@pUpdBy AS wUpdBy
			,@pUpdDt AS wUpdDt
			,ioups.wSettleInstantTranNo
			,ioups.wMType
			,ioups.wAmountOrg * -1 AS wAmountOrg

			FROM dbo.eIOUPenaltySettle ioups
			INNER JOIN #sDataSet_SetPenaltyCentre ds
			ON ioups.wSettleRID = ds.wPenaltyRID
			INNER JOIN dbo.eCompShift cs
			ON ioups.wCompNo = cs.wCompNo
			AND ioups.wCageCodeIn = cs.wCageCodeIn
			AND cs.wComplete = 0
			INNER JOIN mSettlePeriod sp 
			ON sp.wCompNo = ioups.wCompNo
			AND sp.wCageCodeIn = ioups.wCageCodeIn
			AND cs.wDate between sp.wStartDate And sp.wEndDate
			LEFT JOIN #sDataSet_RtnData rds
			ON rds.TmpID = ioups.wSettleRID
			FOR XML RAW('Record'), ROOT('DataSet') )

			EXEC [spa].[SetIOUPenaltySettle] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

		END      

		IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN	
			COMMIT
	    END

		RETURN 0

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

			RETURN -1

	END CATCH

	IF OBJECT_ID('tempdb..#sXMLIOUPenalty') IS NOT NULL
	DROP TABLE #sXMLIOUPenalty	
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate	
	IF OBJECT_ID('tempdb..#sIOUPenaltyAgentDtlTran') IS NOT NULL
	DROP TABLE #sIOUPenaltyAgentDtlTran	
	IF OBJECT_ID('tempdb..#sDataSet_RtnData') IS NOT NULL
	DROP TABLE #sDataSet_RtnData
	IF OBJECT_ID('tempdb..#sDataSet_SetPenaltyCentre') IS NOT NULL
	DROP TABLE #sDataSet_SetPenaltyCentre
	IF OBJECT_ID('tempdb..#sDataSet_eIOUPenaltyDtl') IS NOT NULL
	DROP TABLE #sDataSet_eIOUPenaltyDtl
	IF OBJECT_ID('tempdb..#sIOUPenalty_Flow2') IS NOT NULL
	DROP TABLE #sIOUPenalty_Flow2
END






GO
