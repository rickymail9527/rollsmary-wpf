SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranInstantDtlSum_Report] (
	/*	
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '1000010180'
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '3000013387'
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTranInstant VARCHAR(1),
				@sUseArchMthEndFxRate VARCHAR(1);

		SET @sTable = 'eSettleTranInstant';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTranInstant OUTPUT;	--varchar(1)

		SET @sTable = 'eMthEndFxRate';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchMthEndFxRate OUTPUT;	--varchar(1)
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wFxRateDivide NUMERIC(12, 6),
		wFxRateDaily NUMERIC(12, 6),
		wFxRateDivideDaily NUMERIC(12, 6)
		);

     WITH cteAllMthEndFxRate AS (
	   SELECT
		  emefr.wCurrCode,
		  emefr.wToCurrCode,
		  emefr.wFxRate,
		  emefr.wFxRateDivide,
		  emefr.wFxRateDaily,
		  emefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT
		  vmefr.wCurrCode,
		  vmefr.wToCurrCode,
		  vmefr.wFxRate,
		  vmefr.wFxRateDivide,
		  vmefr.wFxRateDaily,
		  vmefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
     )
	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wToCurrCode,
		emefr.wFxRate,
		emefr.wFxRateDivide,
		emefr.wFxRateDaily,
		emefr.wFxRateDivideDaily
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'INSTANT_SETTLE';

     WITH cteAllMthEndFxRate AS (
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
     )
	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wCurrCode,
		1,
		1,
		1,
		1
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'INSTANT_SETTLE'
	GROUP BY emefr.wCurrCode

	---------------
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wRollType, wRolling, wComm, wExpDeduct, wBFExpDeduct,
		wSettleTranNo, wTranType 
		FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wRollType, wRolling, wComm, wExpDeduct, wBFExpDeduct,
		wSettleTranNo, wTranType  
		FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock) WHERE @sUseArchSettleTranInstant = 'Y'
	), cteAllSettleTranInstant AS (
		SELECT RowID, wAgentCodeIn, wSettleTranNo, wType, wYearMth FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSettleTranNo, wType, wYearMth FROM arch.vwSettleTranInstant AS vsti WITH (nolock) WHERE @sUseArchSettleTranInstant = 'Y'
	)
	SELECT estids.wAgentCodeIn,
		estids.wCurrCode,
		smefr.wFxRateDivide,
		estids.wSettleCompNo,
		mc.wCName AS wCompCName,
		estids.wSettleCageCodeIn,
		cg.wCName AS wCageCName,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN estids.wRolling ELSE 0 END) AS wAgentC_RollOrg,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN (estids.wRolling / smefr.wFxRateDivide) ELSE 0 END) AS wAgentC_RollOrgHKD,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN estids.wRolling ELSE 0 END) AS wAgentMI_RollOrg,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN (estids.wRolling / smefr.wFxRateDivide) ELSE 0 END) AS wAgentMI_RollOrgHKD,
		SUM(estids.wRolling) AS wAllAgent_RollOrg,
		SUM((estids.wRolling / smefr.wFxRateDivide)) AS wAllAgent_RollOrgHKD,

		SUM(CASE WHEN (estids.wRollType = 'C') THEN (estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) ELSE 0 END) AS wAgentC_CommOrg,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN ((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) ELSE 0 END) AS wAgentC_CommOrgHKD,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN (estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) ELSE 0 END) AS wAgentMI_CommOrg,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN ((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) ELSE 0 END) AS wAgentMI_CommOrgHKD,
		SUM((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct)) AS wAllAgent_CommOrg,
		SUM((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) AS wAllAgent_CommOrgHKD
	FROM cteAllSettleTranInstant esti
	INNER JOIN cteAllSettleTranInstantDtlSum estids
		ON estids.wAgentCodeIn = esti.wAgentCodeIn
			AND estids.wSettleTranNo = esti.wSettleTranNo
	LEFT JOIN dbo.mCompany mc
		ON estids.wSettleCompNo = mc.wCompNo
	LEFT JOIN dbo.mCage cg
		ON estids.wSettleCageCodeIn = cg.wCageCodeIn
	LEFT JOIN @sMthEndFxRate smefr
		ON estids.wCurrCode = smefr.wCurrCode
			AND smefr.wToCurrCode = 'HKD'
	WHERE esti.wType = 'NORMAL'
		AND estids.wTranType = 'D'
		AND esti.wYearMth = @pYearMth
		AND esti.wAgentCodeIn = @pAgentCodeIn
	GROUP BY estids.wAgentCodeIn,
		estids.wCurrCode,
		smefr.wFxRateDivide,
		estids.wSettleCompNo,
		estids.wSettleCageCodeIn,
		mc.wCompNo,
		mc.wCName,
		cg.wCageCodeIn,
		cg.wCName
	ORDER BY estids.wCurrCode,
		mc.wCompNo, cg.wCageCodeIn
END
GO
