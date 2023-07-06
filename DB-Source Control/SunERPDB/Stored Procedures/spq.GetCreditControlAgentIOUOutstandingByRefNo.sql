SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetCreditControlAgentIOUOutstandingByRefNo] (
	@pIOURefNo			VARCHAR(MAX)
	/*
	信貸監控開會版面 --> 已簽及過期數明細
	參考[spq].[GetCreditControlAgentIOUOutstanding] 
	EXEC [spq].[GetCreditControlAgentIOUOutstandingByRefNo] 'A237856'
	OP 42467
	拎GetCreditControlIOUTranByYearMth 既refNoList做Param 

	2021-08-05 OP#43347 場面實名客人: 此欄名稱改為場面實名



	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	/*

		CREATE TABLE #resultTable (
    	RowID					BIGINT,
        AgentCodeIn				VARCHAR(14),
        AgentCode				NVARCHAR(20),
		AgentCode_Display		NVARCHAR(50),
        AgentCName				NVARCHAR(50),
    	CompCName				NVARCHAR(10),
		CageCName				NVARCHAR(10),
    	CrtTimestamp			DATETIME2, 
		CheckOutDateTime		DATETIME2,
        RefNo 					VARCHAR(20), 
        CustomerRid				BIGINT DEFAULT 0, 
        CurrCode				CHAR(3), 
        MType					VARCHAR(10),
		TranType				VARCHAR(10),
        Amount					NUMERIC(18, 4) DEFAULT 0,
        AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        Outstanding				NUMERIC(18, 4) DEFAULT 0, 
        OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		Overdue					NUMERIC(18, 4) DEFAULT 0, 
        OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        CustCName				NVARCHAR(50) DEFAULT '',
		IsCertification			CHAR(1), 
		PlaceCustCName			NVARCHAR(50) DEFAULT '',
        Remark					NVARCHAR(1000) DEFAULT '',
        Penalty					NUMERIC(18, 4) DEFAULT 0,
        PenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        CreditDay				INT	DEFAULT 0,
        DayPassed				INT DEFAULT 0,
        LastSettleDate			DATE,
        IsAlmostDue				CHAR(1) DEFAULT 'N',
        IsOverdue				CHAR(1) DEFAULT 'N',
		BadDebt					CHAR(1) DEFAULT 'N',
		FreezeAmt				NUMERIC(18, 6),
        UpdByCName				NVARCHAR(20) DEFAULT '',
		RecordStatus			CHAR(1) DEFAULT 'O',
		TotIOURateDiffAmount    NUMERIC(18, 4) DEFAULT 0   ,
		PitTranRealCustCName	NVARCHAR(1000), -- add on 05/08/2021 OP#43347 場面實名客人: 此欄名稱改為場面實名
		RecordCount				INT
    )
	SELECT * FROM #resultTable
	*/

	
	DECLARE @sIOURefNo VARCHAR(MAX) = @pIOURefNo

	--DECLARE
	--@sAgentCodeIn			VARCHAR(14)	 = @pAgentCodeIn,
	--@sIncludeSubsidiary		CHAR(1) = @pIncludeSubsidiary,
	--@sOverdueOnly			CHAR(1) = @pOverdueOnly,
	--@sPenaltyOnly			CHAR(1) = @pPenaltyOnly,
	--@sBadDebtOnly			CHAR(1) = @pBadDebtOnly,
	--@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	--@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	CREATE TABLE #sIOURefNoList 
	(
	RefNo VARCHAR(15)
	)
	CREATE TABLE #sRollTranDtlIOURatio
	(
		wRollTypeCode VARCHAR(5),
		wPlayType VARCHAR(10),
		wRatio NUMERIC(12, 6),
		wAmount NUMERIC(18, 4),
		wIOURefNo VARCHAR(15),
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wCurDateTime DATETIME2(7),
		wIsIOUOverdue CHAR(1)
	)
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sCurrRate
	(
		CurrCode	VARCHAR(3),
		FxRate		DECIMAL(18,6),
		ToCurrCode	VARCHAR(3)
	);

	CREATE TABLE #sTempIOU (
		wRefNo VARCHAR(15),
		wRateType CHAR(1),
		wSourceFxRate NUMERIC(12,6),
		wCurrCode VARCHAR(3),
		wSourceCurrCode VARCHAR(3)
	)

	CREATE TABLE #sRtn (
    	RowID					BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
        AgentCodeIn				VARCHAR(14),
        AgentCode				NVARCHAR(20),
		AgentCode_Display		NVARCHAR(50),
        AgentCName				NVARCHAR(50),
    	CompCName				NVARCHAR(10),
		CageCName				NVARCHAR(10),
    	CrtTimestamp			DATETIME2, 
		CheckOutDateTime		DATETIME2, 
        RefNo 					VARCHAR(20), 
        CustomerRid				BIGINT DEFAULT 0, 
        CurrCode				CHAR(3), 
        MType					VARCHAR(10),
		TranType				VARCHAR(10),
        Amount					NUMERIC(18, 4) DEFAULT 0,
        AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        Outstanding				NUMERIC(18, 4) DEFAULT 0, 
        OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		Overdue					NUMERIC(18, 4) DEFAULT 0, 
        OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        CustCName				NVARCHAR(50) DEFAULT '',
		IsCertification			CHAR(1), 
		PlaceCustCName			NVARCHAR(50) DEFAULT '',
        Remark					NVARCHAR(1000) DEFAULT '',
        Penalty					NUMERIC(18, 4) DEFAULT 0,
        PenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        CreditDay				INT	DEFAULT 0,
        DayPassed				INT DEFAULT 0,
        LastSettleDate			DATE,
        IsAlmostDue				CHAR(1) DEFAULT 'N',
        IsOverdue				CHAR(1) DEFAULT 'N',
		BadDebt					CHAR(1) DEFAULT 'N',
		FreezeAmt				NUMERIC(18, 6),
        UpdByCName				NVARCHAR(20) DEFAULT '',
		RecordStatus			CHAR(1) DEFAULT 'O',
		TotIOURateDiffAmount   NUMERIC(18, 4) DEFAULT 0   --2018-08-29  OP#21412 UI加上佣差
        --PRIMARY KEY(wMType, RowID)
    )


	-- add on 05/08/2021 OP#43347
	CREATE TABLE #sPitTranRealCustCNames (
		IOURefNo		VARCHAR(20), 
		PitTranRealCustCName	NVARCHAR(1000)
	)


	
	INSERT INTO #sIOURefNoList
	(
	    RefNo
	)
	select value
	FROM STRING_SPLIT(@sIOURefNo, ',')


	DECLARE @sTotIOURateDiffAmount NUMERIC(18,4) = 0, --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	        @sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
		    @sBase INT = 10000,
	        @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
			@sCutOffDate DATETIME, --用于計算Marker 單是否過期
			@sCurDate DATE = CONVERT(date, GETDATE()) --2018-09-05 加上Rolling過濾,只顯示本月的

	--DECLARE @sAgentFilter TABLE (
 --   	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
 --   )

    DECLARE @sNow AS DATETIME2
    SET @sNow = dbo.fnUTC8Now();
	DECLARE @sPlaceCustCName NVARCHAR(500)

    --IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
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

	-- added on 19/10/2020
	INSERT INTO #sCurrRate
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')



	--------------------
    ;WITH cteAllIOUTran AS (
		SELECT 
			eit.RowID, 
			eit.wAgentCodeIn, 
			eit.wIOUType, 
			eit.wTranType, 
			eit.wCurDateTime, 
			eit.wRefNo, 
			eit.wCustomerRid,
			eit.wCurrCode, 
			ISNULL(eit.wAmount, 0) AS wAmount, 
			ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS wAmountHKD, 
			--ISNULL(eit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD, 
			--ISNULL(eit.wTotSetAmt, 0) AS wTotSetAmt, 
			ISNULL(eit.wTotSetAmt, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS wTotSetAmtHKD, 
			ISNULL(eit.wTotSetAmt, 0) AS wTotSetAmt,
			eit.wCreditDay, 
			eit.wCheckOutDateTime, 
			eit.wLastSettleDate, 
			eit.wRemark, 
			eit.wBadDebt, 
			eit.wStatus, 
			eit.wCompNo, 
			eit.wCageCodeIn 
		FROM #sIOURefNoList AS sirnl
		INNER JOIN 
		Rollsmary.dbo.eIOUTran eit ON sirnl.RefNo = eit.wRefNo 
		LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
		WHERE
    	eit.wTranType IN ('SO','IO','CIO','PO') 
		--AND
		--	(ISNULL(@sBadDebtOnly,'N') = '' OR ISNULL(eit.wBadDebt,'N') = ISNULL(@sBadDebtOnly,'N'))
		--AND (
		--		(
		--			fil.wLineGrp = 'Q'
		--			AND eit.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
		--			)
		--		OR (
		--			fil.wLineGrp = 'R'
		--			AND eit.wCompNo <> 29
		--			)
		--		OR (fil.wLineGrp Not In ('Q','R'))
		--	)			

    ), cteAllSpecialIOUTran AS (
		SELECT 
			esit.RowID, 
			esit.wAgentCodeIn, 
			esit.wType, 
			esit.wTranType, 
			esit.wCurDateTime, 
			esit.wRefNo, 
			esit.wCustomerRid, 
			esit.wCurrCode, 
			ISNULL(esit.wAmount, 0) AS wAmount, 
			ISNULL(esit.wAmount, 0) * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS wAmountHKD, 
			--ISNULL(esit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD, 
			--ISNULL(esit.wTotSetAmt, 0) AS wTotSetAmt, 
			ISNULL(esit.wTotSetAmtHKD, 0) * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS wTotSetAmtHKD, 
			ISNULL(esit.wTotSetAmt, 0) AS wTotSetAmt,
			esit.wCreditDay, 
			esit.wCheckOutDateTime, 
			esit.wLastSettleDate, 
			esit.wRemark, 
			esit.wBadDebt, 
			esit.wStatus, 
			esit.wCompNo, 
			esit.wCageCodeIn
		FROM #sIOURefNoList AS sirnl
		INNER JOIN 
		Rollsmary.dbo.eSpecialIOUTran esit ON sirnl.RefNo = esit.wRefNo 
		LEFT JOIN #sCurrRate_IOU scr 
		ON esit.wCurrCode = scr.CurrCode
		WHERE
    	esit.wTranType IN ('SO','IO','CIO') 

		AND
    		esit.wCheckOutDateTime IS NOT NULL	
	)


    INSERT INTO
    	#sRtn ( RowID ,
    	        CompNo ,
    	        CageCodeIn ,
    	     	AgentCodeIn, 
				CompCName, 
				CageCName, 
				MType, 
				TranType, 
				CrtTimestamp, 
				CheckOutDateTime,
				RefNo, 
				CustomerRid, 
				CurrCode, 
				Amount,
				AmountHKD, 
				Outstanding, 
    			OutstandingHKD, 
				Overdue, 
				OverdueHKD,
				CreditDay, 
				DayPassed, 
				LastSettleDate, 
				Remark, 
				IsAlmostDue, 
				IsOverdue, 
				BadDebt,
				RecordStatus, 
				IsCertification, 
				PlaceCustCName
			)


    -- IOU 
   SELECT
    	iou.RowID, 
		iou.wCompNo, 
		iou.wCageCodeIn,
		iou.wAgentCodeIn, 
		--c.wCName, 
		--cg.wCName,
		'',
		'',
    	wMType = CASE iou.wIOUType WHEN 'CH' THEN 'CH' ELSE 'IOU' END, 
		iou.wTranType,
    	iou.wCurDateTime, 
		iou.wCheckOutDateTime,
		iou.wRefNo, 
		iou.wCustomerRid, 
		iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1 , ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,
		iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, iou.wCurDateTime, @sNow) + 1,
        iou.wLastSettleDate, 
		iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 <= ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus,
		'',
		''
    FROM cteAllIOUTran iou	

    UNION
    -- Operate / Foreign IOU
    SELECT
    	iou.RowID, 
		iou.wCompNo, 
		iou.wCageCodeIn,
		iou.wAgentCodeIn, 
		'',
		'',
    	wMType = CONCAT(iou.wType,'IOU'),
		iou.wTranType,
    	iou.wCurDateTime, 
		iou.wCheckOutDateTime,
		iou.wRefNo, 
		iou.wCustomerRid, 
		iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,
		
		iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), @sNow) + 1,
        iou.wLastSettleDate, 
		iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), CAST(@sNow AS DATE)) + 1 < ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus,
		'',
		''
    FROM cteAllSpecialIOUTran iou



	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------

	INSERT INTO #sTempIOU
	(
	    wRefNo,
	    wRateType,
	    wSourceFxRate,
	    wCurrCode,
	    wSourceCurrCode
	)
	SELECT
    iou.wRefNo, 
	iou.wRateType,
	iou.wSourceFxRate,
	iou.wCurrCode,
	iou.wSourceCurrCode
	FROM  RollsMary.dbo.eIOUTran iou
	INNER JOIN #sIOURefNoList AS sirnl  
		ON iou.wRefNo = sirnl.RefNo
	WHERE 
	RIGHT(iou.wTranType, 1) = 'O'
	UNION ALL
	SELECT
    esit.wRefNo,
	esit.wRateType,
	esit.wSourceFxRate,
	esit.wCurrCode,
	esit.wSourceCurrCode
	FROM  RollsMary.dbo.eSpecialIOUTran AS esit
	INNER JOIN #sIOURefNoList AS sirnl  
		ON esit.wRefNo = sirnl.RefNo
	WHERE 
	RIGHT(esit.wTranType, 1) = 'O'



	-- Penalty

    ;WITH cteAllIOUPenalty AS 
	(
	   SELECT
		  eip.wRefNo, 
		  eip.wCurPenalty, 
		  eip.wTotSettleAmt, 
		  eip.wCurPenaltyHKD, 
		  eip.wTotSettleAmtHKD, 
		  eip.wAgentCodeIn, 
		  eip.wActionType, 
		  eip.wDisable_Current, 
		  eip.wDisable_Permanent, 
		  eip.wStatus
	   FROM RollsMary.dbo.eIOUPenalty AS eip
	   INNER JOIN
			#sIOURefNoList AS sirnl 
		ON
			eip.wRefNo = sirnl.RefNo
		WHERE 
        	eip.wActionType = '' AND eip.wDisable_Current <> 1 AND eip.wDisable_Permanent <> 1 AND eip.wStatus = 'O'

     ),
	cteIOUPenalty AS (
		SELECT 
        	ip.wRefNo,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM((ISNULL(ip.wCurPenalty,0) - ISNULL(ip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END) -- (reference [spq].[GetAgentSummary_AmountByCurrCode])
		FROM 
        	cteAllIOUPenalty ip 
		LEFT JOIN #sTempIOU iou
			ON iou.wRefNo = ip.wRefNo
		LEFT JOIN #sCurrRate curr
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
        GROUP BY
        	ip.wRefNo
    )

	UPDATE
    	rtn
    SET
    	rtn.CustCName = ISNULL(c.wCustCName, ''),
		rtn.IsCertification = ISNULL(c.wIsCertification,'N'),
        rtn.Penalty = ISNULL(wIOUPenalty, 0),
        rtn.PenaltyHKD = ISNULL(wIOUPenaltyHKD, 0),
        rtn.AgentCode = a.wAgentCode,
		rtn.AgentCode_Display = a.wAgentCode_Display,
        rtn.AgentCName = a.wCName
    FROM
    	#sRtn rtn
    LEFT JOIN
    	RollsMary.dbo.mAgent a ON rtn.AgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCustomer c ON rtn.CustomerRid = c.RowID
    LEFT JOIN
    	cteIOUPenalty ioup ON rtn.RefNo = ioup.wRefNo
	WHERE rtn.RowID <> 0




	--不用delete
	--DELETE FROM #sRtn
	--WHERE RecordStatus = 'C' AND PenaltyHKD = 0;

	/*2018-08-29 OP#21412 以下Code為算佣差金額*/
	SET @sCutOffDate = CONVERT(date, GETDATE());
	SELECT @sIsDisableCheckStartDate = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
	SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM RollsMary.dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';

  	--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM RollsMary.dbo.mSettlePeriod 
			WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And --wYear + wMonth = @pYearMth
			@sCurDate BETWEEN wStartDate AND wEndDate --2018-10-04 原本月結的Logic用的是@pYearMth的, 現時是某張單的用了時間作Check, 參考了下面的cteCurYearMonth Rolling過濾

		;WITH cteAllIOUTran AS (
			SELECT 
					eiou.wAgentCodeIn, 
					eiou.wCompNo,
					eiou.wCageCodeIn,
					eiou.wCurrCode, 
					eiou.wRefNo, 
					eiou.RowID, 
					eiou.wTranType, 
					eiou.wCurDateTime,
					eiou.wCreditDay,
					eiou.wRollSource 
			FROM RollsMary.dbo.eIOUTran eiou WITH(NOLOCK) 
			INNER JOIN #sRtn rtn ON eiou.wRefNo = rtn.RefNo
				WHERE  eiou.wTranType IN ('SO', 'IO', 'CIO', 'PO') 
			UNION ALL
			SELECT 
					viou.wAgentCodeIn,
					viou.wCompNo,
					viou.wCageCodeIn,
					viou.wCurrCode, 
					viou.wRefNo, 
					viou.RowID, 
					viou.wTranType,
					viou.wCurDateTime,
					viou.wCreditDay,
					viou.wRollSource 
			FROM RollsMary.arch.vwIOUTran viou WITH(NOLOCK) 
			INNER JOIN #sRtn rtn ON viou.wRefNo = rtn.RefNo
				WHERE  viou.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,
						iou.wCompNo, 
						iou.wCageCodeIn, 
						iou.wCurrCode, 
						iou.wRefNo,
						iou.wCurDateTime,
						iou.wRollSource,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT 
						wPeriodCodeIn,
						wStartDateTime,
						wEndDateTime,
						wCompNo,
						wCageCodeIn,
						wYear + wMonth AS wYearMth
					FROM RollsMary.dbo.mSettlePeriod WHERE @sCurDate BETWEEN wStartDate AND wEndDate
		),
		cteAllRollTranDtl AS(
				SELECT  
					RowID, 
					wCompNo, 
					wCageCodeIn,
					wTranNo, 
					wYear + wMonth AS wYearMth, 
					wPeriodCodeIn 
				FROM RollsMary.dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT  
					RowID, 
					wCompNo, 
					wCageCodeIn,
					wTranNo, 
					wYear + wMonth AS wYearMth, 
					wPeriodCodeIn 
				FROM RollsMary.arch.vwRollTranDtl WITH(NOLOCK) 
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM RollsMary.dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM RollsMary.arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT 
				rtdi.wRollTypeCode,
				rt.wPlayType,
				rtdi.wRatio,
				rtdi.wAmount,
				rtdi.wIOURefNo,
				iou.wAgentCodeIn,
				iou.wCompNo,
				iou.wCageCodeIn,
				iou.wCurrCode,
				iou.wCurDateTime,
				iou.wIsIOUOverdue
			FROM RollsMary.dbo.eRollTranDtlIOURatio rtdi INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				 cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
				 cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
			WHERE   
					iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
				AND 
					rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		)
		INSERT INTO #sRollTranDtlIOURatio (
			wRollTypeCode,
            wPlayType,
            wRatio,
            wAmount,
            wIOURefNo,
            wAgentCodeIn,
            wCompNo,
            wCageCodeIn,
            wCurrCode,
            wCurDateTime,
            wIsIOUOverdue 
		)
		SELECT cteRollTranDtlIOURatio.wRollTypeCode,
               cteRollTranDtlIOURatio.wPlayType,
               cteRollTranDtlIOURatio.wRatio,
               cteRollTranDtlIOURatio.wAmount,
               cteRollTranDtlIOURatio.wIOURefNo,
               cteRollTranDtlIOURatio.wAgentCodeIn,
               cteRollTranDtlIOURatio.wCompNo,
               cteRollTranDtlIOURatio.wCageCodeIn,
               cteRollTranDtlIOURatio.wCurrCode,
               cteRollTranDtlIOURatio.wCurDateTime,
               cteRollTranDtlIOURatio.wIsIOUOverdue 
		FROM cteRollTranDtlIOURatio

		;WITH cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM RollsMary.dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM RollsMary.dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
			),
		cteSettleItemSet 
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
				esis.wCommRate10
			FROM RollsMary.dbo.eSettleItemSet esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY 	esis.wCompNo,  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,
				esis.wCommRate10
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    RollsMary.dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					RollsMary.dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN RollsMary.dbo.eSettleItemSet esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					 esis.wExpireYearMth = ''
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'		
			),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				SELECT  
					aird.wCompNo,
					aird.wCageCodeIn,
					aird.wAgentCodeIn,
					aird.wCurrCode,
					aird.wRollTypeCode,
					aird.wPlayType,
					MAX(aird.wBasicRate) AS wBasicRate,
					MAX(aird.wIOURateDiff) AS wIOURateDiff
				FROM cteAllIOURateDiff aird
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
				),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
				esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN #sRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType 
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				 ird.wIOURefNo
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wIOURefNo	
		 )
		 UPDATE s
			SET s.TotIOURateDiffAmount = irda.wTotIOURateDiffAmount
			 FROM #sRtn s 
				INNER JOIN cteIOURateDiffAmt AS irda ON s.RefNo = irda.wIOURefNo;
	/*End 2018-08-29 OP#21412*/

	--update 凍結數
	;WITH cteCapitalTranFreezeDtl AS (
		SELECT ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
		FROM Rollsmary.dbo.eCapitalTranFreezeDtl ectfd
		INNER JOIN #sIOURefNoList AS sirnl
		ON sirnl.RefNo = ectfd.wIOURefNo
		WHERE
			ectfd.wEndDate IS NULL
		GROUP BY
			ectfd.wIOURefNo
	)
	,cteFreezeDtl AS (
		SELECT 
			ectfd.wFreezeAmt, 
			ectfd.wIOURefNo,
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END AS wDayPassed
		FROM Rollsmary.dbo.mAgentIOU miou WITH (nolock)
		LEFT JOIN cteCapitalTranFreezeDtl ectfd WITH (nolock)
			ON miou.wRefNo = ectfd.wIOURefNo		
		WHERE 
			(ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
			AND miou.wMType <> 'CH'		
	)
	--upadte 凍結數
	UPDATE
    	rtn
    SET
    	FreezeAmt = ISNULL(cfd.wFreezeAmt, 0)
    FROM
    	#sRtn rtn
    LEFT JOIN cteFreezeDtl cfd 
		ON rtn.RefNo = cfd.wIOURefNo

	UPDATE
    	rtn
    SET
    	rtn.IsCertification  = ich.wIsCertification,
		rtn.PlaceCustCName = CASE WHEN ich.wIsUpdate = 'Y' THEN ich.wCustomerCName ELSE '' END 
    FROM
    	#sRtn rtn
	LEFT JOIN RollsMary.dbo.eIOUNewCreditDayUpdateHistory ich
		ON ich.wIOURefNo = rtn.RefNo AND wIOURefTable = 'eIOUTran'
	WHERE IsCertification != 'N'


	
	-- add on 05/08/2021 OP#43347
	;WITH cteRefNo AS (
		SELECT
		sr.RefNo
		FROM #sRtn AS sr 
	), ctePitTranRealCustNameRaw AS (
		SELECT DISTINCT -- avoid duplicates in RollTranSection
		ertdi.wIOURefNo AS IOURefNo,
		c.CustName AS PitTranRealCustCName
		FROM cteRefNo sr
		INNER JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi
			ON ertdi.wIOURefNo = sr.RefNo
		INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
			ON ertd.RowID = ertdi.wReferRID
		INNER JOIN dbo.PitTran pt
			ON pt.RollTranNo = ertd.wTranNo AND pt.RollTranSection = ertd.wSection
		INNER JOIN dbo.PitTranCust ptc
			ON ptc.PitTranRID = pt.RowID
		INNER JOIN dbo.Customer AS c
			ON c.RowID = ptc.ReferRID
		WHERE 
		ptc.CustType = 'CUST' 
		AND ptc.IsCust = 'Y'
		AND pt.RecStatus <> 'D'
		
	)
	INSERT INTO #sPitTranRealCustCNames
	(
	    IOURefNo,
	    PitTranRealCustCName
	)
	SELECT
	IOURefNo,
	STRING_AGG(PitTranRealCustCName, N', ') AS PitTranRealCustCName
	FROM ctePitTranRealCustNameRaw AS cptrccnr
	GROUP BY cptrccnr.IOURefNo




    ;WITH cteResult AS (
    	SELECT sr.RowID ,
               CompNo ,
               CageCodeIn ,
               AgentCodeIn ,
               AgentCode ,
               AgentCode_Display ,
               AgentCName ,
			   ISNULL(c.wCName, '') AS CompCName, 
			   ISNULL(cg.wCName, '') AS CageCName,
               CrtTimestamp ,
			   CheckOutDateTime ,
               RefNo ,
               CustomerRid ,
               CurrCode ,
               MType ,
               TranType ,
               Amount ,
               AmountHKD ,
               Outstanding ,
               OutstandingHKD ,
               Overdue ,
               OverdueHKD,
               CustCName ,
               IsCertification ,
               PlaceCustCName ,
               Remark ,
               Penalty ,
               PenaltyHKD ,
               CreditDay ,
               DayPassed ,
               LastSettleDate ,
               IsAlmostDue ,
               IsOverdue ,
               BadDebt ,
               FreezeAmt ,
               UpdByCName ,
               RecordStatus ,
               TotIOURateDiffAmount,
			   ISNULL(PitTranRealCustCName, N'') AS PitTranRealCustCName -- add on 05/08/2021 OP#43347
		FROM #sRtn sr
		LEFT JOIN
		   	RollsMary.dbo.mCompany c ON sr.CompNo = c.wCompNo
		LEFT JOIN
			RollsMary.dbo.mCage cg ON cg.wCageCodeIn = sr.CageCodeIn
		LEFT JOIN #sPitTranRealCustCNames AS sptrccn -- add on 05/08/2021 OP#43347
			ON sptrccn.IOURefNo = sr.RefNo
    ), cteCount AS (
    	SELECT RecordCount = COUNT(*) FROM cteResult
    )


    SELECT cteResult.RowID,
           cteResult.AgentCodeIn,
           cteResult.AgentCode,
           ISNULL(cteResult.AgentCode_Display, '') AS AgentCode_Display,
           ISNULL(cteResult.AgentCName, '') AS AgentCName,
           cteResult.CompCName,
           cteResult.CageCName,
           cteResult.CrtTimestamp,
		   cteResult.CheckOutDateTime,
           ISNULL(cteResult.RefNo, '') AS RefNo,
           ISNULL(cteResult.CustomerRid, 0) AS CustomerRid,
           cteResult.CurrCode,
           ISNULL(cteResult.MType, '') AS MType,
           cteResult.TranType,
           cteResult.Amount,
           cteResult.AmountHKD,
           cteResult.Outstanding,
           cteResult.OutstandingHKD,
           cteResult.Overdue,
           cteResult.OverdueHKD,
           ISNULL(cteResult.CustCName, '') AS CustCName,
           cteResult.IsCertification,
           cteResult.PlaceCustCName,
           ISNULL(cteResult.Remark , '') AS Remark,
           cteResult.Penalty,
           cteResult.PenaltyHKD,
           cteResult.CreditDay,
           cteResult.DayPassed,
           cteResult.LastSettleDate,
           cteResult.IsAlmostDue,
           cteResult.IsOverdue,
           ISNULL(cteResult.BadDebt, '') AS BadDebt,
		   cteResult.FreezeAmt,
           cteResult.UpdByCName,
           cteResult.RecordStatus,
           cteResult.TotIOURateDiffAmount,
		   cteResult.PitTranRealCustCName, -- add on 05/08/2021 OP#43347
           cteCount.RecordCount 
	FROM cteResult, cteCount
    ORDER BY
    cteResult.CrtTimestamp DESC



	IF OBJECT_ID('tempdb..#sIOURefNoList') IS NOT NULL
		DROP TABLE #sIOURefNoList
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
		DROP TABLE #sRollTranDtlIOURatio
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
	IF OBJECT_ID('tempdb..#sTempIOU') IS NOT NULL
		DROP TABLE #sTempIOU;
	-- add on 05/08/2021 OP#43347
	IF OBJECT_ID('tempdb..#sPitTranRealCustCNames') IS NOT NULL
		DROP TABLE #sPitTranRealCustCNames;

END


GO
