SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetAgentDailySum] (
	@pAgentCodeIn AS VARCHAR(14),
	@pDate DATE = NULL
	/*
		exec [spq].[GetTelebetAgentDailySum] '1000010180', '2015-10-02'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sStartDateTime DATETIME2
	DECLARE @sEndDateTime DATETIME2

	SET @sEndDateTime = DATEADD(HOUR, 6, CONVERT(DATETIME2, @pDate, 121))
	SET @sStartDateTime = DATEADD(DAY, - 1, @sEndDateTime)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartDateTime)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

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
	cteAllRollTran 
	AS (
		Select RowID, wTranNo, wTelbSessionID from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wTelbSessionID from dbo.eRollTran WITH (nolock)
	), 
	cteAllRollTranDtl
	AS (
		Select RowID, wTranNo, wRolling, wCurrCode from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wRolling, wCurrCode from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllTelebetFundTran AS (
		SELECT RowID, wCurrCode, wTelbBPlayRatio, wAmount, wSessionID, wType FROM dbo.eTelebetFundTran AS etft WITH (nolock)
		UNION ALL
		SELECT RowID, wCurrCode, wTelbBPlayRatio, wAmount, wSessionID, wType FROM arch.vwTelebetFundTran AS vtft WITH (nolock)
	),
	cteRolling
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wSessionID,
			mctl.wRollTranID,
			ertd.wCurrCode,
			SUM(ertd.wRolling) AS wRollingAmt
		FROM cteTelebetTran mctl
		INNER JOIN cteAllRollTran ert
			ON ert.RowID = mctl.wRollTranID
				AND ert.wTelbSessionID = mctl.wSessionID
		INNER JOIN cteAllRollTranDtl ertd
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
		INNER JOIN cteAllTelebetFundTran etft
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
		SUBSTRING(ctt.wCustomerID, CHARINDEX('-', ctt.wCustomerID) + 1, LEN(ctt.wCustomerID)) AS wTelebetCustNum,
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
GO
