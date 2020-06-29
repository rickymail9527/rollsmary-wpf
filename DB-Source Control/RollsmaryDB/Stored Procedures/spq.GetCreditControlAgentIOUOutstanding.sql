SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- exec  [spq].[GetCreditControlAgentIOUOutstanding] '5000010508','N','Y','N','N',20,1
CREATE PROCEDURE [spq].[GetCreditControlAgentIOUOutstanding] (
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	@pAgentCodeIn			VARCHAR(14),
    @pIncludeSubsidiary		CHAR(1) = 'N',
    @pOverdueOnly			CHAR(1) = 'N',
    @pPenaltyOnly			CHAR(1) = 'N',
	@pBadDebtOnly			CHAR(1) = 'N', -- Y = 只有壞帳 N = 非壞帳 B = BOTH
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

    IF @pPageSize = -1 BEGIN
    	SET @pPageSize = 9999999;
    END

	DECLARE
	@sAgentCodeIn			VARCHAR(14)	 = @pAgentCodeIn,
	@sIncludeSubsidiary		CHAR(1) = @pIncludeSubsidiary,
	@sOverdueOnly			CHAR(1) = @pOverdueOnly,
	@sPenaltyOnly			CHAR(1) = @pPenaltyOnly,
	@sBadDebtOnly			CHAR(1) = @pBadDebtOnly


    /*
    -- For VS DBML/EDMX
    SELECT
    	RowID			= CAST(0 AS BIGINT),
        wAgentCodeIn	= CAST('' AS VARCHAR(14)),
        wAgentCode		= CAST('' AS NVARCHAR(20)),
		wAgentCode_Display		= CAST('' AS NVARCHAR(50)),
        wAgentCName		= CAST('' AS NVARCHAR(50)),
    	wCompCName		= CAST('' AS NVARCHAR(10)),
		wCageCName		= CAST('' AS NVARCHAR(10)),
    	wCurDateTime	= CAST(GETDATE() AS DATETIME2),
        wRefNo			= CAST('' AS VARCHAR(20)),
        wCustomerRid	= CAST(0 AS	BIGINT), 
        wCurrCode		= CAST('HKD' AS	VARCHAR(3)),
        wMType			= CAST('' AS VARCHAR(10)),
		wTranType		= CAST('' AS VARCHAR(10)),
        wAmount			= CAST(0 AS NUMERIC(18, 4)),
        wAmountHKD		= CAST(0 AS NUMERIC(18, 4)),
        wOutstanding	= CAST(0 AS NUMERIC(18, 4)),
        wOutstandingHKD	= CAST(0 AS NUMERIC(18, 4)),
		wOverdue		= CAST(0 AS NUMERIC(18, 4)), 
        wOverdueHKD		= CAST(0 AS NUMERIC(18, 4)),
        wCustCName		= CAST('' AS NVARCHAR(50)),
		wIsCertification = CAST('' AS CHAR(1)),
		wPlaceCustCName	= CAST('' AS NVARCHAR(50)),
        wRemark			= CAST('' AS NVARCHAR(1000)),
        wPenalty		= CAST(0 AS NUMERIC(18, 4)),
        wPenaltyHKD		= CAST(0 AS NUMERIC(18, 4)),
		wCreditDay		= CAST(0 AS INT),
        wDayPassed		= CAST(0 AS INT),
        wLastSettleDate	= CAST(GETDATE() AS DATE),
        wIsAlmostDue	= CAST('N' AS CHAR(1)),
        wIsOverdue		= CAST('N' AS CHAR(1)),
		wBadDebt		= CAST('N' AS CHAR(1)),
        wUpdByCName		= CAST('' AS NVARCHAR(20)),
		wStatus			= CAST('O' AS CHAR(1)),
		wTotIOURateDiffAmount = CAST(0 AS NUMERIC(18, 4))  --2018-08-29  OP#21412 UI加上佣差
    RETURN;
    --*/
    
    CREATE TABLE #sRtn (
    	RowID					BIGINT,
        wAgentCodeIn			VARCHAR(14),
        wAgentCode				NVARCHAR(20),
		wAgentCode_Display		NVARCHAR(50),
        wAgentCName				NVARCHAR(50),
    	wCompCName				NVARCHAR(10),
		wCageCName				NVARCHAR(10),
    	wCurDateTime			DATETIME2, 
        wRefNo 					VARCHAR(20), 
        wCustomerRid			BIGINT DEFAULT 0, 
        wCurrCode				CHAR(3), 
        wMType					VARCHAR(10),
		wTranType				VARCHAR(10),
        wAmount					NUMERIC(18, 4) DEFAULT 0,
        wAmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        wOutstanding			NUMERIC(18, 4) DEFAULT 0, 
        wOutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		wOverdue				NUMERIC(18, 4) DEFAULT 0, 
        wOverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        wCustCName				NVARCHAR(50) DEFAULT '',
		wIsCertification		CHAR(1), 
		wPlaceCustCName			NVARCHAR(50) DEFAULT '',
        wRemark					NVARCHAR(1000) DEFAULT '',
        wPenalty				NUMERIC(18, 4) DEFAULT 0,
        wPenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        wCreditDay				INT	DEFAULT 0,
        wDayPassed				INT DEFAULT 0,
        wLastSettleDate			DATE,
        wIsAlmostDue			CHAR(1) DEFAULT 'N',
        wIsOverdue				CHAR(1) DEFAULT 'N',
		wBadDebt				CHAR(1) DEFAULT 'N',
        wUpdByCName				NVARCHAR(20) DEFAULT '',
		wStatus					CHAR(1) DEFAULT 'O',
		wTotIOURateDiffAmount   NUMERIC(18, 4) DEFAULT 0   --2018-08-29  OP#21412 UI加上佣差
        --PRIMARY KEY(wMType, RowID)
    )
    
	DECLARE @sTotIOURateDiffAmount NUMERIC(18,4) = 0, --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	        @sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
		    @sBase INT = 10000,
	        @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
			@sCutOffDate DATETIME, --用于計算Marker 單是否過期
			@sCurDate DATE = CONVERT(date, GETDATE()) --2018-09-05 加上Rolling過濾,只顯示本月的

	DECLARE @sAgentFilter TABLE (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )
    
    DECLARE @sNow AS DATETIME2
    SET @sNow = dbo.fnUTC8Now();

	DECLARE @sPlaceCustCName NVARCHAR(500)
    
    IF @sIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM dbo.mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @sAgentFilter (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @sAgentCodeIn

    END
    ELSE BEGIN
    	INSERT INTO @sAgentFilter(wAgentCodeIn) SELECT @sAgentCodeIn
	END

	--------------------
	SELECT 
		fil.wAgentCodeIn, a.wLineGrp
	INTO
		#sAgent  
	FROM 
		dbo.mAgentIOU miou
	INNER JOIN
		@sAgentFilter fil ON miou.wAgentCodeIn = fil.wAgentCodeIn 
	LEFT JOIN
		dbo.mAgent a ON a.wAgentCodeIn = miou.wAgentCodeIn
	WHERE 
		(miou.wCheckOutDateTime IS NOT NULL)
	--AND
	--	(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
	--				AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)))
	GROUP BY fil.wAgentCodeIn, a.wLineGrp

	--------------------
    ;WITH cteAllIOUTran AS (
		SELECT RowID, wAgentCodeIn, wIOUType, wTranType, wCurDateTime, wRefNo, wCustomerRid, wCurrCode, wAmount, wAmountHKD, 
		wTotSetAmtHKD, wTotSetAmt, wCreditDay, wCheckOutDateTime, wLastSettleDate, wRemark, wBadDebt, wStatus, wCompNo, wCageCodeIn 
		FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wIOUType, wTranType, wCurDateTime, wRefNo, wCustomerRid, wCurrCode, wAmount, wAmountHKD, 
		wTotSetAmtHKD, wTotSetAmt, wCreditDay, wCheckOutDateTime, wLastSettleDate, wRemark, wBadDebt, wStatus, wCompNo, wCageCodeIn  
		FROM arch.vwIOUTran AS vit
    ), cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wType, wTranType, wCurDateTime, wRefNo, wCustomerRid, wCurrCode, wAmount, wAmountHKD, 
		wTotSetAmtHKD, wTotSetAmt, wCreditDay, wCheckOutDateTime, wLastSettleDate, wRemark, wBadDebt, wStatus, wCompNo, wCageCodeIn
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wType, wTranType, wCurDateTime, wRefNo, wCustomerRid, wCurrCode, wAmount, wAmountHKD, 
		wTotSetAmtHKD, wTotSetAmt, wCreditDay, wCheckOutDateTime, wLastSettleDate, wRemark, wBadDebt, wStatus, wCompNo, wCageCodeIn 
		FROM arch.vwSpecialIOUTran AS vsit
	)
    INSERT INTO
    	#sRtn(
        	RowID, wAgentCodeIn, wCompCName, wCageCName, wMType, wTranType, wCurDateTime, wRefNo, 
	        wCustomerRid, wCurrCode, wAmount, wAmountHKD, wOutstanding, 
    	    wOutstandingHKD, wOverdue, wOverdueHKD, wCreditDay, wDayPassed, 
			wLastSettleDate, wRemark, wIsAlmostDue, wIsOverdue, wBadDebt,wStatus, wIsCertification, wPlaceCustCName
        )

    -- IOU 
   SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, cg.wCName,
    	wMType = CASE iou.wIOUType WHEN 'CH' THEN 'CH' ELSE 'IOU' END, iou.wTranType,
    	iou.wCurDateTime, iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		 
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1 , ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, iou.wCurDateTime, @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 <= ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus,
		ich.wIsCertification,
		CASE WHEN ich.wIsUpdate = 'Y' THEN ich.wCustomerCName ELSE '' END AS wPlaceCustCName
    FROM
    	cteAllIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
	LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory ich
		ON ich.wIOURefNo = iou.wRefNo AND wIOURefTable = 'eIOUTran'
    LEFT JOIN
    	dbo.mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN
		dbo.mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
	
	
    WHERE
    	iou.wTranType IN ('SO','IO','CIO','PO') 
	AND
		(ISNULL(@sBadDebtOnly,'N') = 'B' OR ISNULL(iou.wBadDebt,'N') = ISNULL(@sBadDebtOnly,'N'))
	AND (
			(
				fil.wLineGrp = 'Q'
				AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND iou.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)			
    --AND
    --	iou.wStatus = 'O'
    UNION
    -- Operate / Foreign IOU
    SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, cg.wCName,
    	wMType = CONCAT(iou.wType,'IOU'),iou.wTranType,
    	iou.wCurDateTime, iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		wOutstanding = 
		(iou.wAmount - iou.wTotSetAmt), 
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),


		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), CAST(@sNow AS DATE)) + 1 < ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @sNow AND iou.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus,
		ich.wIsCertification,
		CASE WHEN ich.wIsUpdate = 'Y' THEN ich.wCustomerCName ELSE '' END AS wPlaceCustCName
    FROM
    	cteAllSpecialIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
	LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory ich
		ON ich.wIOURefNo = iou.wRefNo AND wIOURefTable = 'eSpecialIOUTran'
    LEFT JOIN
    	dbo.mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN 
		dbo.mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
	
    WHERE
    	iou.wTranType IN ('SO','IO','CIO') 
    --AND
    --	iou.wStatus = 'O'
    AND
    	iou.wCheckOutDateTime IS NOT NULL
  	AND
		(ISNULL(@sBadDebtOnly,'N') = 'B' OR ISNULL(iou.wBadDebt,'N') = ISNULL(@sBadDebtOnly,'N'))   
	AND (
			(
				fil.wLineGrp = 'Q'
				AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND iou.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)			  
        
	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------
	-- Special add empty row to join empty refno in eIOUPenalty ---------------------------------
	;WITH cteAllIOUPenalty AS 
	(
	   SELECT
		  wAgentCodeIn, wCurrCode, wRefNo, wCompNo, wCageCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
		  wDisable_Permanent, wStatus
	   FROM dbo.eIOUPenalty AS eip
	--    UNION ALL
	--    SELECT
	-- 	  wAgentCodeIn, wCurrCode, wRefNo, wCompNo, wCageCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
	-- 	  wDisable_Permanent, wStatus
	--    FROM arch.vwIOUPenalty AS vip
     ),
	cteEmptyRefNo AS (
		SELECT 
		ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn,
		wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
		wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)) 
		FROM cteAllIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O' AND ISNULL(ip.wRefNo,'') = ''
		GROUP BY ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn
	)

	INSERT INTO #sRtn (RowID,wAgentCodeIn,wAgentCode,wAgentCode_Display
	,wAgentCName,wCompCName, wCageCName,  wCurDateTime,wRefNo,wCustomerRid,wCurrCode
	,wMType,wTranType,wAmount,wAmountHKD,wOutstanding,wOutstandingHKD
	,wOverdue,wOverdueHKD,wCustCName, wIsCertification, wRemark,wPenalty,wPenaltyHKD,wCreditDay
	,wDayPassed,wLastSettleDate,wIsAlmostDue,wIsOverdue,wBadDebt,wUpdByCName,wStatus)
	SELECT 0,ern.wAgentCodeIn,ag.wAgentCode,ag.wAgentCode_Display
	,wAgentCName = ag.wCName,wCompCName = mc.wCName, cg.wCName, NULL, '', '', ern.wCurrCode
	,'','',0,0,0,0
	,0,0,'','N','',ern.wIOUPenalty,ern.wIOUPenaltyHKD,0
	,0,NULL,'N','Y','N',NULL,'O'
	FROM cteEmptyRefNo ern 
	INNER JOIN dbo.mAgent ag 
	ON ern.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mCompany mc 
	ON ern.wCompNo = mc.wCompNo
	INNEr JOIN dbo.mCage cg
	ON cg.wCageCodeIn = ern.wCageCodeIn
	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------

	-- Penalty
    ;WITH cteAllIOUPenalty AS 
	(
	   SELECT
		  wRefNo, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus
	   FROM dbo.eIOUPenalty AS eip
	--    UNION ALL
	--    SELECT
	-- 	  wRefNo, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus
	--    FROM arch.vwIOUPenalty AS vip
     ),
	cteIOUPenalty AS (
		SELECT 
        	ip.wRefNo,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	cteAllIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	ip.wRefNo
    )

	UPDATE
    	rtn
    SET
    	rtn.wCustCName = ISNULL(c.wCustCName, ''),
		rtn.wIsCertification = ISNULL(c.wIsCertification,'N'),
        rtn.wPenalty = ISNULL(wIOUPenalty, 0),
        rtn.wPenaltyHKD = ISNULL(wIOUPenaltyHKD, 0),
        rtn.wAgentCode = a.wAgentCode,
		rtn.wAgentCode_Display = a.wAgentCode_Display,
        rtn.wAgentCName = a.wCName
    FROM
    	#sRtn rtn
    LEFT JOIN
    	dbo.mAgent a ON rtn.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	dbo.mCustomer c ON rtn.wCustomerRid = c.RowID
    LEFT JOIN
    	cteIOUPenalty ioup ON rtn.wRefNo = ioup.wRefNo
	WHERE rtn.RowID != 0




        		   
	DELETE FROM #sRtn
	WHERE wStatus = 'C' AND wPenaltyHKD = 0;

	/*2018-08-29 OP#21412 以下Code為算佣差金額*/
	SET @sCutOffDate = CONVERT(date, GETDATE());
	SELECT @sIsDisableCheckStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
	SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';
  
  	--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM dbo.mSettlePeriod 
			WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And --wYear + wMonth = @pYearMth
			@sCurDate BETWEEN wStartDate AND wEndDate --2018-10-04 原本月結的Logic用的是@pYearMth的, 現時是某張單的用了時間作Check, 參考了下面的cteCurYearMonth Rolling過濾

		;WITH cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran WITH(NOLOCK)  
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran WITH(NOLOCK) 
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, iou.wRefNo,
						iou.wCurDateTime,
						iou.wRollSource,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
					INNER JOIN #sRtn rtn ON iou.wRefNo = rtn.wRefNo
				WHERE  iou.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM dbo.mSettlePeriod WHERE @sCurDate BETWEEN wStartDate AND wEndDate
		),
		cteAllRollTranDtl AS(
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM arch.vwRollTranDtl WITH(NOLOCK) 
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode,iou.wCurDateTime,iou.wIsIOUOverdue
			FROM dbo.eRollTranDtlIOURatio rtdi INNER JOIN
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

		SELECT * 
		INTO #sRollTranDtlIOURatio
		FROM cteRollTranDtlIOURatio

		;WITH cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM dbo.eCreditTran e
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
			FROM dbo.eSettleItemSetV2 esis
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
					--esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN dbo.eSettleItemSetV2 esis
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
				SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
				FROM cteAllIOURateDiff aird
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode			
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
					--AND esis.wPlayType = rtdir.wPlayType 
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				 ird.wIOURefNo
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wIOURefNo	
		 )
		 UPDATE s
			SET s.wTotIOURateDiffAmount = irda.wTotIOURateDiffAmount
			 FROM #sRtn s 
				INNER JOIN cteIOURateDiffAmt AS irda ON s.wRefNo = irda.wIOURefNo;
	/*End 2018-08-29 OP#21412*/

    ;WITH cteResult AS (
    	SELECT * FROM #sRtn
        WHERE
        	(@sOverdueOnly = 'N' OR (wIsOverdue = 'Y' OR wIsAlmostDue = 'Y'))
        AND
        	(@sPenaltyOnly = 'N' OR wPenaltyHKD > 0)
    ), cteCount AS (
    	SELECT wRecordCount = COUNT(*) FROM cteResult
    )
    
    
    SELECT * FROM cteResult, cteCount
    ORDER BY
    	cteResult.wCurDateTime DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT @pPageSize ROWS ONLY


	
	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
		DROP TABLE #sRollTranDtlIOURatio
END


GO
