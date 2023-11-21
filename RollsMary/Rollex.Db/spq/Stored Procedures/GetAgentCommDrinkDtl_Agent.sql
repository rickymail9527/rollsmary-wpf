
CREATE PROCEDURE [spq].[GetAgentCommDrinkDtl_Agent] (
/*查數易*/
	/*
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000010180', '201410', 'HKD', ''
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000031235', '201410', 'HKD', '0'
		exec [spq].[GetAgentCommDrinkDtl_Agent] '1000031235', '201410', 'HKD', '1'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pYearMth AS VARCHAR(6),
	@pCurrCode AS VARCHAR(3),
	@pType AS VARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	SELECT eacdd.RowID,
		eacdd.wCompNo,
		mc.wCName AS wCompCName,
		eacdd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName AS wAgentCName,
		eacdd.wDnAgentCodeIn,
		ma2.wAgentCode AS wDnAgentCode,
		ma2.wCName AS wDnAgentCName,
		eacdd.wYearMth,
		eacdd.wRollTypeCode,
		mrt.wCName AS wRollTypeCodeCName,
		eacdd.wChipCode,
		eacdd.wCurr AS wCurrCode,
		eacdd.wCommRate,
		eacdd.wDrinkRate,
		eacdd.wRollingOrg,
		eacdd.wCommOrg,
		eacdd.wDrinkShareOrg,
		eacdd.wDrinkNonShareOrg,
		(CASE WHEN (eacdd.wDrinkGrp = 1) THEN N'永利' ELSE N'共通' END) AS wDrinkGrpStr,
		eacdd.wIsBonus,
		(CASE WHEN (eacdd.wIsLocalCapital = 'Y') THEN N'是' ELSE N'否' END) AS wIsLocalCapitalStr,
		cg.wCName AS wCageCName
	FROM dbo.eAgentCommDrinkDtl eacdd
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = eacdd.wCompNo
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eacdd.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma2
		ON ma2.wAgentCodeIn = eacdd.wDnAgentCodeIn
	LEFT JOIN dbo.mCage cg
		ON cg.wCompNo = ma.wCompNo
		AND cg.wCageCode = '001'
	LEFT JOIN dbo.mRollType mrt
		ON mrt.wRollTypeCode = eacdd.wRollTypeCode
			AND mrt.wCompNo = 10
	WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		AND eacdd.wYearMth = @pYearMth
		AND eacdd.wCurr = @pCurrCode
		AND (
			(@pType = '')
			OR (
				@pType = '0'
				AND eacdd.wDrinkGrp = 0
				)
			OR (
				@pType = '1'
				AND eacdd.wDrinkGrp = 1
				)
			)
END