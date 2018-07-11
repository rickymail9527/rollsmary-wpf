
CREATE PROCEDURE [spq].[GetCreditControlRollingChart]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201506',''
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pLocation			VARCHAR(15),
	@pYearMth			VARCHAR(6),
	@pCurrCode			VARCHAR(3)
	
)
AS
BEGIN
	SET NOCOUNT ON	
	--SELECT 
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio ELSE 0 END),0) AS wMIOURoll
	--	 FROM 
	--		dbo.eRollTranDtl erd 
	--	INNER JOIN 
	--		dbo.eRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
	--	INNER JOIN 
	--		dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
	--	WHERE 
	--		erd.wCurrCode = @pCurrCode
	--	AND 
	--		erd.wAgentCodeIn = @pAgentCodeIn
	--	AND
	--		mc.wLocation = @pLocation
	--	AND 
	--		erd.wYear + erd.wMonth = @pYearMth

	IF (@pCurrCode = '') BEGIN

		SELECT 
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wMIOURoll
		 FROM 
			dbo.eRollTranDtl erd 
		INNER JOIN 
			dbo.eRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
		WHERE 
		
			erd.wAgentCodeIn = @pAgentCodeIn
		AND
			mc.wLocation = @pLocation
		AND 
			erd.wYear + erd.wMonth = @pYearMth

	END
	ELSE BEGIN
		SELECT 
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio ELSE 0 END),0) AS wMIOURoll
		 FROM 
			dbo.eRollTranDtl erd 
		INNER JOIN 
			dbo.eRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
		WHERE 
			erd.wCurrCode = @pCurrCode
		AND 
			erd.wAgentCodeIn = @pAgentCodeIn
		AND
			mc.wLocation = @pLocation
		AND 
			erd.wYear + erd.wMonth = @pYearMth

	END
	
	

END