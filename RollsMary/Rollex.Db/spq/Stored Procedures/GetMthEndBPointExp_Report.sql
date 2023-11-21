
/*
	戶口B分消費明細
*/
CREATE PROCEDURE [spq].[GetMthEndBPointExp_Report] (
	/*
		exec [spq].[GetMthEndBPointExp_Report] '2016', '1000010180', 'Y'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON
	/*
	Declare @sRtn table(
		wDnLvlAgentCode NVARCHAR(20),
		wBPlayRefNo VARCHAR(20),
		wRemark NVARCHAR(100),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4)
	)
	select * from @sRtn 
	return
	--*/
	CREATE TABLE #sRtn (
		wDnLvlAgentCode NVARCHAR(20),
		wBPlayRefNo VARCHAR(20),
		wRemark NVARCHAR(100),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4)
	)

	INSERT INTO #sRtn
	        ( wDnLvlAgentCode ,
	          wBPlayRefNo ,
	          wRemark ,
	          wCurrCode ,
	          wAmount
	        )
	SELECT ma.wAgentCode,
		ebpts.wRefNo,
		N'',
		ebpts.wSettleCurrCode,
		ebpts.wSettleDrink
	FROM dbo.eBPlayTranSettle ebpts
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebpts.wCompNo
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = ebpts.wRefNo
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ebpt.wAgentCodeIn
	WHERE ebpts.wType = 'POINTPAY'
		AND ebpts.wRollTranYearMth = @pYearMth
		AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
	ORDER BY ebpts.wSettleCurrCode, ebpts.wCurDateTime

	IF (@pTryRunMode = 'Y')
	BEGIN 
		;WITH cteBPointChip AS (
			-- 當月B分消費
			SELECT ebpts.wSettleCurrCode AS wCurrCode,
				SUM(ebpts.wSettleDrink) AS wAmount
			FROM dbo.eBPlayTranSettle ebpts
			WHERE ebpts.wType = 'POINTPAY'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			GROUP BY ebpts.wSettleCurrCode

			UNION ALL

			-- 當月月結對扣B分消費
			SELECT estds.wCurrCode,
				(SUM(estds.wExpense) * - 1) AS wAmount
			FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BPOINT_EXP')
				AND estds.wTranType = 'H_PointDeExp'
			GROUP BY estds.wCurrCode
		)
		INSERT INTO #sRtn (
			wDnLvlAgentCode,
			wBPlayRefNo,
			wRemark,
			wCurrCode,
			wAmount
			)
		SELECT '',
			'',
			N'本月B分實扣白卡',
			cpc.wCurrCode,
			SUM(cpc.wAmount) * -1
		FROM cteBPointChip cpc
		GROUP BY cpc.wCurrCode

	END
	ELSE
	BEGIN
		;WITH cteBPointChip AS (
			-- 當月B分消費
			SELECT ebpts.wSettleCurrCode AS wCurrCode,
				SUM(ebpts.wSettleDrink) AS wAmount
			FROM dbo.eBPlayTranSettle ebpts
			WHERE ebpts.wType = 'POINTPAY'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			GROUP BY ebpts.wSettleCurrCode

			UNION ALL

			-- 當月月結對扣B分消費
			SELECT estds.wCurrCode,
				(SUM(estds.wExpense) * - 1) AS wAmount
			FROM dbo.eSettleTran esttr WITH (NOLOCK)
			INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BPOINT_EXP')
				AND estds.wTranType = 'H_PointDeExp'
			GROUP BY estds.wCurrCode
		)
		INSERT INTO #sRtn (
			wDnLvlAgentCode,
			wBPlayRefNo,
			wRemark,
			wCurrCode,
			wAmount
			)
		SELECT '',
			'',
			N'本月B分實扣白卡',
			cpc.wCurrCode,
			SUM(cpc.wAmount) * -1
		FROM cteBPointChip cpc
		GROUP BY cpc.wCurrCode
	END

	-------------------------------------------------------------------
	SELECT sr.wDnLvlAgentCode ,
           sr.wBPlayRefNo ,
           sr.wRemark ,
           sr.wCurrCode ,
           sr.wAmount 
	FROM #sRtn sr
	ORDER BY sr.wCurrCode, sr.wDnLvlAgentCode DESC 
	-------------------------------------------------------------------

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	DROP TABLE #sRtn
END