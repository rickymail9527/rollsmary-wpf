SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummaryCredit_IOUPenalty_V2](
	/*
		版面:查數易-->信貸額概況V2顯示罰息明細
		Remark:參考sp:GetAgentSummaryCredit_UpLvl_V2
		2020-06-29_15:33:50 OP#38950 新增現金M單利息到期日  
		
		EXEC [spq].[GetAgentSummaryCredit_IOUPenalty_V2] '1000010180','Y','F', 'CNY'
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pIsUpAgent CHAR(1) = 'N',
	@pMType	VARCHAR(5) = '',  --IOU/CH, Y, F,  CH: wMType = 'IOU' AND  eIOUTran.wIOUType = 'CH'
	@pToCurrCode VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIOUType VARCHAR(10) = '';--wMType = 'IOU' AND  eIOUTran.wIOUType = 'CH'

	IF @pMType = 'CH'
	BEGIN
		SET @pMType = 'IOU'
		SET @sIOUType = 'CH'	
	END
	ELSE IF @pMType = 'IOU'
	BEGIN
		SET @sIOUType = 'IOU' --因爲原本的罰息去掉個人借貸, 所以Poup也要去掉
	END

	DECLARE @sUpAgentCodeIn VARCHAR(14),
			@sTopAgentLevel INT

	DECLARE @tmpCurrRate TABLE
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

	DECLARE @tmpAgentLvl_ASCV2 TABLE(
		wAgentCodeIn VARCHAR(14),
		wAgentLevel INT,
		wUpLvlAgentCodeIn VARCHAR(14),
		wIsDirectCreditAcc CHAR(1),
		wLvlAgentCodeIn VARCHAR(14)				
	)

	DECLARE @tmpAgentCredit TABLE
	(
		wAgentCodeIn VARCHAR(14),
		wAgentLevel INT
	)


	DECLARE @tmpAgentIOUPenalty TABLE(
		wAgentCodeIn VARCHAR(14),
		wCompCName NVARCHAR (30),
		wYearMth VARCHAR(6),
		wAgentCode_Display NVARCHAR (30),
		wAgentCName  NVARCHAR (50),
		wRefNo VARCHAR (15),
		wPenaltyStartDate DATE,
		wCurrCode VARCHAR (3),
		wToCurrCode VARCHAR (3),
		wBFRemain NUMERIC (18, 4),
		wBFRemain_RatedTo NUMERIC (18, 4),
		wRtnAmt NUMERIC (18, 4),
		wRtnAmt_RatedTo NUMERIC (18, 4),
		wRtnDate DATE,
		wPenaltyDays INT,
		wPenaltyRate NUMERIC (18, 4),
		wInAmt NUMERIC (18, 4),
		wInAmt_RatedTo NUMERIC (18, 4),
		wOutstandAmt NUMERIC (18, 4),
		wOutstandAmt_RatedTo NUMERIC (18, 4),
		wIOUPenalty NUMERIC (18, 4), --信貸額概況V2罰息顯示的值，這裡稱之為罰息扣結算金額
		wIOUPenalty_RatedTo NUMERIC (18, 4), --信貸額概況V2罰息顯示的值，這裡稱之為罰息扣結算金額
		wRemark NVARCHAR (500),
		wUpdCName NVARCHAR (30), 
		wBorrowerDate DATETIME2, --借款日期 = wCheckOutDateTime
		wIOUPenalty_CH_ExpiryDate DATE --OP#38950 罰息到期日
	)

	
	INSERT INTO @tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', @pToCurrCode, '', '')
	
	------------------------------------------------------------------------------------------

	INSERT INTO @tmpAgentLvl_ASCV2(wAgentCodeIn, wAgentLevel, wUpLvlAgentCodeIn, wIsDirectCreditAcc,wLvlAgentCodeIn)
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn, ISNULL(ag.wIsDirectCreditAcc,'N'),lv.wLvlAgentCodeIn
	FROM dbo.mAgentLevel lv WITH (NOLOCK)
	INNER JOIN dbo.mAgent ag WITH (NOLOCK)
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn
	AND lv.wExpireYearMth = ''	

	------------------------------------------------------------------------------------------

	INSERT INTO @tmpAgentCredit(wAgentCodeIn, wAgentLevel)
	SELECT lv.wAgentCodeIn, lv.wAgentLevel
	FROM @tmpAgentLvl_ASCV2 lv
	GROUP BY lv.wAgentCodeIn, lv.wAgentLevel;

	WITH cteAllIOUPenalty AS 
	(
	   SELECT RowID, wPeriodCodeIn, wRefNo, wPenaltyStartDate, wCurrCode, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate,  
	   wInAmt, wCurPenalty, wTotSettleAmt, wRemark, wAgentCodeIn, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wCompNo,
	   wUpdBy, wMType, wIOURid
	   FROM dbo.eIOUPenalty AS eip
	--    UNION ALL
	--    SELECT RowID, wPeriodCodeIn, wRefNo, wPenaltyStartDate, wCurrCode, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, 
	--    wInAmt, wCurPenalty, wTotSettleAmt, wRemark, wAgentCodeIn, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wCompNo,
	--    wUpdBy, wMType 
	--    FROM arch.vwIOUPenalty AS vip
     ), 
	 cteIOUTran AS (
		SELECT iou.RowID, iou.wRefNo, iou.wIOUType, iou.wCreditDay, iou.wPeriodCodeIn, iou.wCheckOutDateTime, iou.wCurDateTime
			FROM dbo.eIOUTran AS iou
		UNION ALL
		SELECT vit.RowID, vit.wRefNo, vit.wIOUType, vit.wCreditDay, vit.wPeriodCodeIn, vit.wCheckOutDateTime, vit.wCurDateTime
			FROM arch.vwIOUTran AS vit
	 )
	INSERT INTO @tmpAgentIOUPenalty
	(
		wAgentCodeIn,
		wCompCName,
		wYearMth,
		wAgentCode_Display,
		wAgentCName,
		wRefNo,
		wPenaltyStartDate,
		wCurrCode,
		wToCurrCode,
		wBFRemain,
		wBFRemain_RatedTo,
		wRtnAmt,
		wRtnAmt_RatedTo,
		wRtnDate,
		wPenaltyDays,
		wPenaltyRate,
		wInAmt,
		wInAmt_RatedTo,
		wOutstandAmt,
		wOutstandAmt_RatedTo,
		wIOUPenalty,
		wIOUPenalty_RatedTo,
		wRemark,
		wUpdCName,
		wBorrowerDate,
		wIOUPenalty_CH_ExpiryDate
	)
	SELECT al.wAgentCodeIn,
       c.wCName AS wCompCName,
       SUBSTRING(eip.wPeriodCodeIn, 4, 6) AS wYearMth,
       ma.wAgentCode_Display,
       ma.wCName AS wAgentCName,
       eip.wRefNo,
       eip.wPenaltyStartDate,
       eip.wCurrCode,
       @pToCurrCode AS wToCurrCode,
       eip.wBFRemain,
       ISNULL((eip.wBFRemain) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END, 0),
       eip.wRtnAmt,
       ISNULL((eip.wRtnAmt) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END, 0),
       eip.wRtnDate,
       eip.wPenaltyDays,
       eip.wPenaltyRate,
       eip.wInAmt,
       ISNULL((eip.wInAmt) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END, 0),
       (eip.wCurPenalty - eip.wTotSettleAmt) AS wOutstandAmt,
       ISNULL((eip.wCurPenalty - eip.wTotSettleAmt) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END, 0),
       (eip.wInAmt - eip.wTotSettleAmt) AS wIOUPenalty,
       ISNULL((eip.wInAmt - eip.wTotSettleAmt) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END, 0) AS wIOUPenalty_RatedTo,
       eip.wRemark,
       ISNULL(u.wCName, '') AS wUpdCName,
       ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime),
       wIOUPenalty_CH_ExpiryDate = 
			IIF(iou.wIOUType = 'CH',
			CAST(DATEADD(MONTH,1, DATEADD(DAY,iou.wCreditDay,
			IIF(eip.RowID IS NOT NULL,--有罰息
				DATEADD(MONTH,DATEDIFF(MONTH,CAST(SUBSTRING(iou.wPeriodCodeIn,4,6) +'01' AS DATE),CAST(SUBSTRING(eip.wPeriodCodeIn,4,6) + '01' AS DATE)),ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)), --借款日期 + 罰息週期的月份差
			ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)))) AS DATE), --沒有罰息直接用借款日期
			NULL)
	FROM @tmpAgentCredit al
	INNER JOIN cteAllIOUPenalty eip 
	ON al.wAgentCodeIn = eip.wAgentCodeIn
	AND ISNULL(eip.wActionType,'') = ''
	AND eip.wStatus = 'O'
	AND eip.wDisable_Permanent != 1
	AND eip.wDisable_Current != 1

	LEFT JOIN dbo.eIOUTran iou
		ON RIGHT(iou.wTranType, 1) = 'O'
		AND iou.wRefNo = eip.wRefNo
	LEFT JOIN @tmpCurrRate curr
		ON curr.wCurrCode = @pToCurrCode
		AND curr.wToCurrCode = iou.wCurrCode
	LEFT JOIN @tmpCurrRate currSrc
		ON currSrc.wCurrCode = @pToCurrCode
	AND currSrc.wToCurrCode = iou.wSourceCurrCode

	LEFT JOIN mCompany(NOLOCK) c ON eip.wCompNo = c.wCompNo
	LEFT JOIN mAgent(NOLOCK) ma ON ma.wAgentCodeIn = eip.wAgentCodeIn 
	LEFT JOIN mUsr AS u(NOLOCK) ON eip.wUpdBy = u.RowID
	WHERE (CASE WHEN isnull(eip.wMType,'') = '' THEN 'IOU' ELSE eip.wMType END) = @pMType AND 
			(@sIOUType = '' OR (@sIOUType = 'IOU' AND ISNULL(iou.wIOUType,'') <> 'CH') OR  (@sIOUType = 'CH' AND iou.wIOUType = @sIOUType)); --加上個人借貸的Popup， 原本的罰息去掉個人的


	IF(@pIsUpAgent = 'Y')
	BEGIN
		SELECT ac.wAgentCodeIn,ac.wAgentLevel,ac.wAgentCodeIn, taip.wCompCName, taip.wYearMth, taip.wAgentCode_Display, taip.wAgentCName, 
			   taip.wRefNo, taip.wPenaltyStartDate, taip.wCurrCode, taip.wToCurrCode, taip.wBFRemain, taip.wBFRemain_RatedTo, taip.wRtnAmt, taip.wRtnAmt_RatedTo, taip.wRtnDate, 
			   taip.wPenaltyDays, taip.wPenaltyRate, taip.wInAmt, taip.wInAmt_RatedTo, taip.wOutstandAmt, taip.wOutstandAmt_RatedTo, ISNULL(taip.wIOUPenalty,0) AS wIOUPenalty, ISNULL(taip.wIOUPenalty_RatedTo,0) AS wIOUPenalty_RatedTo,
			   taip.wRemark, taip.wUpdCName, taip.wBorrowerDate,taip.wIOUPenalty_CH_ExpiryDate
		FROM @tmpAgentCredit ac
		LEFT JOIN @tmpAgentIOUPenalty taip ON ac.wAgentCodeIn = taip.wAgentCodeIn
		WHERE ISNULL(taip.wIOUPenalty,0) <> 0
			  
	END
	ELSE
	BEGIN
		SELECT ac.wAgentCodeIn, taip.wCompCName, taip.wYearMth, taip.wAgentCode_Display, taip.wAgentCName, 
			   taip.wRefNo, taip.wPenaltyStartDate, taip.wCurrCode, taip.wToCurrCode, taip.wBFRemain, taip.wBFRemain_RatedTo, taip.wRtnAmt, taip.wInAmt_RatedTo, taip.wRtnDate, 
			   taip.wPenaltyDays, taip.wPenaltyRate, taip.wInAmt, taip.wInAmt_RatedTo, taip.wOutstandAmt, taip.wOutstandAmt_RatedTo, ISNULL(taip.wIOUPenalty,0) AS wIOUPenalty,
			   ISNULL(taip.wIOUPenalty_RatedTo,0) AS wIOUPenalty_RatedTo, taip.wRemark, taip.wUpdCName, taip.wBorrowerDate,taip.wIOUPenalty_CH_ExpiryDate
		FROM @tmpAgentCredit ac
		LEFT JOIN @tmpAgentIOUPenalty taip ON ac.wAgentCodeIn = taip.wAgentCodeIn
		WHERE ac.wAgentCodeIn = @pAgentCodeIn AND ISNULL(taip.wIOUPenalty,0) <> 0
	END
END

GO
