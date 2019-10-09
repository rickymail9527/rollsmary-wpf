SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranCommSummary] (
	@pYearMth VARCHAR(6),
	@pUserLineGrp NVARCHAR(10),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

	--- Get Original data  -------------------------------------
	DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	IF (@pYearMth = '')
	BEGIN
		SELECT @pYearMth = max(s.wYear + s.wMonth)
		FROM eCompShift cs
		INNER JOIN mSettlePeriod s
			ON s.wCompNo = cs.wCompNo
				AND s.wCageCodeIn = cs.wCageCodeIn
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

	;WITH cteAllSettleTranDtlSum_TryRun AS (
		SELECT RowID, wSettleCurrCode, wComm, wGuid, wAgentCodeIn, wSettleTranNo, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCurrCode, wComm, wGuid, wAgentCodeIn, wSettleTranNo, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
	),
	cteAllSettleTran_TryRun AS (
	   SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus,wSettleLineGrp FROM dbo.eSettleTran_TryRun AS esttr
	   UNION ALL
	   SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus,wSettleLineGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	)
	SELECT 
		est.wGuid,
		est.wAgentCodeIn,
		estds.wSettleCurrCode AS wCurrCode,
		mc2.wCName AS wCurrCodeCName,
		sum(estds.wComm) as wPaidComm
	FROM cteAllSettleTran_TryRun est
	INNER JOIN cteAllSettleTranDtlSum_TryRun estds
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
