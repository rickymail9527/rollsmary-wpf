
CREATE PROCEDURE [spq].[GetTelebetAgentDailySum] (
	@pAgentCodeIn AS VARCHAR(14),
	@pDate DATE = NULL
	/*
		exec [spq].[GetTelebetAgentDailySum] '1000010180', '2016-01-01'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sStartDateTime DATETIME2
	DECLARE @sEndDateTime DATETIME2

	SET @sEndDateTime = DATEADD(HOUR, 6, CONVERT(DATETIME2, @pDate, 121))
	SET @sStartDateTime = DATEADD(DAY, - 1, @sEndDateTime)

	;WITH cteTelebetTran
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wCustomerID,
			mctl.wSessionID,
			mctl.wRollTranID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wCurDateTime BETWEEN @sStartDateTime AND @sEndDateTime
			AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
			AND ISNULL(mctl.wRollTranID, - 1) <> - 1
			AND mctl.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mctl.wAgentCodeIn,
			mctl.wCustomerID,
			mctl.wSessionID,
			mctl.wRollTranID
		),
	cteRolling
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wSessionID,
			mctl.wRollTranID,
			ertd.wCurrCode,
			SUM(ertd.wRolling) AS wRollingAmt
		FROM cteTelebetTran mctl
		INNER JOIN dbo.eRollTran ert
			ON ert.RowID = mctl.wRollTranID
				AND ert.wTelbSessionID = mctl.wSessionID
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		GROUP BY mctl.wAgentCodeIn,
			mctl.wSessionID,
			mctl.wRollTranID,
			ertd.wCurrCode
		),
	cteWinLoss
	AS (
		SELECT ctt.wAgentCodeIn,
			ctt.wSessionID,
			etft.wCurrCode,
			etft.wTelbBPlayRatio,
			SUM(etft.wAmount) AS wWinLossAmt
		FROM cteTelebetTran ctt
		INNER JOIN dbo.eTelebetFundTran etft
			ON etft.wSessionID = ctt.wSessionID
				AND etft.wType = 'WIN_LOSS'
		GROUP BY ctt.wAgentCodeIn,
			ctt.wSessionID,
			etft.wCurrCode,
			etft.wTelbBPlayRatio
		)
	SELECT ctt.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName AS wAgentCName,
		ma.wEName AS wAgentEName,
		ctt.wCustomerID,
		mc.wCustCName,
		mc.wCustEName,
		STUFF(ctt.wCustomerID, 1, Len(ctt.wCustomerID) + 1 - CHARINDEX('-', Reverse(ctt.wCustomerID)), '') AS wTelebetCustNum,
		cr.wCurrCode,
		ISNULL(cwl.wTelbBPlayRatio, 0) AS wTelbBPlayRatio,
		SUM(ISNULL(cr.wRollingAmt, 0)) AS wRollingAmt,
		SUM(ISNULL(cwl.wWinLossAmt, 0)) AS wWinLossAmt
	FROM cteTelebetTran ctt
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ctt.wAgentCodeIn
	LEFT JOIN dbo.mCustomer mc
		ON ctt.wCustomerID = mc.wTelbCustomerID
	LEFT JOIN cteRolling cr
		ON cr.wAgentCodeIn = ctt.wAgentCodeIn
			AND cr.wSessionID = ctt.wSessionID
	LEFT JOIN cteWinLoss cwl
		ON cwl.wAgentCodeIn = ctt.wAgentCodeIn
			AND cwl.wSessionID = ctt.wSessionID
	GROUP BY ctt.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		ma.wEName,
		ctt.wCustomerID,
		mc.wCustCName,
		mc.wCustEName,
		cr.wCurrCode,
		ISNULL(cwl.wTelbBPlayRatio, 0)
END