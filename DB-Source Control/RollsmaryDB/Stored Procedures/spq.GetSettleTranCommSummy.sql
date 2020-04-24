SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranCommSummy] (

	@pYearMth VARCHAR(6),
	@pUserLineGrp NVARCHAR(10),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	--- Get Original data  -------------------------------------
	DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	IF (@pYearMth = '')
	BEGIN
		SELECT @pYearMth = max(s.wYear + s.wMonth)
		FROM eCompShift cs
		INNER JOIN mSettlePeriod s
			ON s.wCompNo = cs.wCompNo
				AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
		WHERE wComplete = 0

		--SELECT @pYearMth
		IF (@pUserLineGrp = '')
		BEGIN
			SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
			FROM mCompanyLineGrp mclg
			WHERE mclg.wLineGrp = @pUserLineGrp
				AND mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth)
		END
	END

	SELECT 
		est.wGuid,
		est.wAgentCodeIn,
		estds.wSettleCurrCode AS wCurrCode,
		mc2.wCName AS wCurrCodeCName,
		sum(estds.wComm) as wPaidComm
	FROM dbo.eSettleTran_TryRun est
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
		ON est.wGuid = estds.wGuid
			AND est.wAgentCodeIn = estds.wAgentCodeIn
			AND estds.wSettleTranNo = est.wSettleTranNo
			AND estds.wTranType = 'H_Paid'
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = est.wAgentCodeIn
	LEFT JOIN dbo.mCurrency mc2
		ON mc2.wCurrCode = estds.wSettleCurrCode
	WHERE est.wYearMth = @pYearMth
		AND est.wStatus <> 'X'
		AND (
			(
				(
					est.wSettleLineGrp = @pUserLineGrp
					OR ma.wViewGrp = @pUserLineGrp
					)
				AND @pUserLineGrp <> '')
			OR (
				(
					@sSettleExcludeLineGrp NOT LIKE '%' + wSettleLineGrp + '%'
					OR wSettleLineGrp = ''
					)
				AND @pUserLineGrp = '')
			)
		AND (
			est.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = '')
	GROUP BY 
		est.wGuid,
		est.wAgentCodeIn,
		estds.wSettleCurrCode,
		mc2.wCName
END
GO
