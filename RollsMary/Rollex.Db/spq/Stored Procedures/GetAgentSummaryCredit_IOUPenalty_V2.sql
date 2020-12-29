CREATE PROCEDURE [spq].[GetAgentSummaryCredit_IOUPenalty_V2](
	/*
		版面:查數易-->信貸額概況V2顯示罰息明細
		Remark:參考sp:GetAgentSummaryCredit_UpLvl_V2
		
		EXEC [spq].[GetAgentSummaryCredit_IOUPenalty_V2] '1000010180','Y','F'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pIsUpAgent CHAR(1) = 'N',
	@pMType	VARCHAR(5)
)
AS
BEGIN
	SET NOCOUNT ON;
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

	DECLARE @tmpAgentCredit_Dtl TABLE
	(
		wAgentCodeIn VARCHAR(14),
		wAgentLevel INT,
		wTTLIOUPenalty_Y DECIMAL(18,6)
	)

	DECLARE @tmpAgentIOUPenalty TABLE(
		wAgentCodeIn VARCHAR(14),
		wCompCName NVARCHAR (30),
		wYearMth VARCHAR(6),
		wAgentCode_Display NVARCHAR (30),
		wAgentCName  NVARCHAR (30),
		wRefNo VARCHAR (15),
		wPenaltyStartDate DATE,
		wCurrCode VARCHAR (3),
		wBFRemain NUMERIC (18, 4),
		wRtnAmt NUMERIC (18, 4),
		wRtnDate DATE,
		wPenaltyDays INT,
		wPenaltyRate NUMERIC (18, 4),
		wInAmt NUMERIC (18, 4),
		wOutstandAmt NUMERIC (18, 4),
		wIOUPenalty NUMERIC (18, 4), --信貸額概況V2罰息顯示的值，這裡稱之為罰息扣結算金額
		wRemark NVARCHAR (500),
		wUpdCName NVARCHAR (30)
	)
	
	SELECT TOP 1 @sTopAgentLevel = mal.wAgentLevel 
	FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma
	ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
	AND ISNULL(mal.wExpireYearMth,'') = ''
	WHERE mal.wAgentCodeIn = @pAgentCodeIn
	AND ma.wIsDirectCreditAcc = 'Y'
	ORDER BY mal.wAgentLevel DESC

	SELECT TOP 1 @sUpAgentCodeIn = wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = @sTopAgentLevel AND ISNULL(wExpireYearMth,'') = ''

	INSERT INTO @tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	INSERT INTO @tmpAgentLvl_ASCV2(wAgentCodeIn, wAgentLevel, wUpLvlAgentCodeIn, wIsDirectCreditAcc,wLvlAgentCodeIn)
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn, ISNULL(ag.wIsDirectCreditAcc,'N'),lv.wLvlAgentCodeIn
	FROM dbo.mAgentLevel lv
	INNER JOIN dbo.mAgent ag
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = CASE WHEN @pIsUpAgent = 'Y' THEN @sUpAgentCodeIn ELSE @pAgentCodeIn END
	AND lv.wExpireYearMth = ''

	INSERT INTO @tmpAgentCredit(wAgentCodeIn, wAgentLevel)
	SELECT lv.wAgentCodeIn, lv.wAgentLevel
	FROM @tmpAgentLvl_ASCV2 lv
	GROUP BY lv.wAgentCodeIn, lv.wAgentLevel

	INSERT INTO @tmpAgentIOUPenalty(wAgentCodeIn, wCompCName, wYearMth, wAgentCode_Display, wAgentCName, wRefNo, wPenaltyStartDate, wCurrCode,
									wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wInAmt, wOutstandAmt, wIOUPenalty, wRemark, wUpdCName)
	SELECT al.wAgentCodeIn, c.wCName AS wCompCName, SUBSTRING(eip.wPeriodCodeIn, 4, 6) AS wYearMth,
	ma.wAgentCode_Display, ma.wCName AS wAgentCName, eip.wRefNo, eip.wPenaltyStartDate, eip.wCurrCode, eip.wBFRemain,
	eip.wRtnAmt, eip.wRtnDate, eip.wPenaltyDays, eip.wPenaltyRate, eip.wInAmt, (eip.wCurPenalty - eip.wTotSettleAmt) AS wOutstandAmt, 
	ISNULL((eip.wInAmt - eip.wTotSettleAmt) * curr.wFxRate,0) AS wIOUPenalty, eip.wRemark, u.wCName AS wUpdCName 
	FROM @tmpAgentCredit al
	INNER JOIN dbo.eIOUPenalty eip 
	ON al.wAgentCodeIn = eip.wAgentCodeIn
	AND ISNULL(eip.wActionType,'') = ''
	AND eip.wStatus = 'O'
	AND eip.wDisable_Permanent != 1
	AND eip.wDisable_Current != 1
	LEFT JOIN @tmpCurrRate curr
	ON eip.wCurrCode = curr.wCurrCode
	AND curr.wToCurrCode = 'HKD'
	LEFT JOIN mCompany(NOLOCK) c ON eip.wCompNo = c.wCompNo
	LEFT JOIN mAgent(NOLOCK) ma ON ma.wAgentCodeIn = eip.wAgentCodeIn 
	LEFT JOIN mUsr AS u(NOLOCK) ON eip.wUpdBy = u.RowID
	WHERE (CASE WHEN isnull(eip.wMType,'') = '' THEN 'IOU' ELSE eip.wMType END) = @pMType 

	IF(@pIsUpAgent = 'Y')
	BEGIN
	    DECLARE @sAgentCodeIn VARCHAR(14)

		;WITH cteLvAgent AS (
			SELECT wLvlAgentCodeIn 
			FROM dbo.mAgentLevel 
			WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wExpireYearMth,'') = ''
		)

		SELECT TOP 1 @sAgentCodeIn = ac.wAgentCodeIn
		FROM @tmpAgentCredit ac
		INNER JOIN @tmpAgentLvl_ASCV2 lv ON ac.wAgentCodeIn =lv.wAgentCodeIn
		INNER JOIN cteLvAgent la ON ac.wAgentCodeIn = la.wLvlAgentCodeIn
		ORDER BY ac.wAgentLevel DESC

		--如果wAgentCodeIn 的 wIsDirectCreditAcc = 'N',那其下線就算是wIsDirectCreditAcc = 'Y'也不需要顯示
		;WITH cteNoDirectCreditAcc AS(
			SELECT lv.wAgentCodeIn
			FROM @tmpAgentLvl_ASCV2 lv
			WHERE lv.wIsDirectCreditAcc <> 'N' AND
				  lv.wAgentCodeIn <> @sAgentCodeIn
		),cteDownNoDirectCreditAcc AS(
			SELECT lv.wAgentCodeIn
			FROM dbo.mAgentLevel lv
			INNER JOIN cteNoDirectCreditAcc ndca
			ON ndca.wAgentCodeIn = lv.wLvlAgentCodeIn
			WHERE lv.wExpireYearMth = ''
		)

		SELECT ac.wAgentCodeIn,ac.wAgentLevel,ac.wAgentCodeIn, taip.wCompCName, taip.wYearMth, taip.wAgentCode_Display, taip.wAgentCName, 
			   taip.wRefNo, taip.wPenaltyStartDate, taip.wCurrCode, taip.wBFRemain, taip.wRtnAmt, taip.wRtnDate, 
			   taip.wPenaltyDays, taip.wPenaltyRate, taip.wInAmt, taip.wOutstandAmt, ISNULL(taip.wIOUPenalty,0) AS wIOUPenalty, taip.wRemark, taip.wUpdCName
		FROM @tmpAgentCredit ac
		INNER JOIN @tmpAgentLvl_ASCV2 lv
		ON ac.wAgentCodeIn = lv.wAgentCodeIn
		LEFT JOIN @tmpAgentIOUPenalty taip ON ac.wAgentCodeIn = taip.wAgentCodeIn
		LEFT JOIN cteDownNoDirectCreditAcc dn ON ac.wAgentCodeIn = dn.wAgentCodeIn
		WHERE (((lv.wLvlAgentCodeIn = @sAgentCodeIn ) AND (lv.wIsDirectCreditAcc = 'N' OR @sTopAgentLevel = 1) AND dn.wAgentCodeIn IS NULL) OR ac.wAgentCodeIn = @sAgentCodeIn)
			  AND ISNULL(taip.wIOUPenalty,0) <> 0
			  
	END
	ELSE
	BEGIN
		SELECT ac.wAgentCodeIn, taip.wCompCName, taip.wYearMth, taip.wAgentCode_Display, taip.wAgentCName, 
			   taip.wRefNo, taip.wPenaltyStartDate, taip.wCurrCode, taip.wBFRemain, taip.wRtnAmt, taip.wRtnDate, 
			   taip.wPenaltyDays, taip.wPenaltyRate, taip.wInAmt, taip.wOutstandAmt, ISNULL(taip.wIOUPenalty,0) AS wIOUPenalty, taip.wRemark, taip.wUpdCName
		FROM @tmpAgentCredit ac
		LEFT JOIN @tmpAgentIOUPenalty taip ON ac.wAgentCodeIn = taip.wAgentCodeIn
		WHERE ac.wAgentCodeIn = @pAgentCodeIn
	END
END
