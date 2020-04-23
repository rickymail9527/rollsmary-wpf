SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingAmtDtl] (
	/*
		exec spq.GetAgentSummary_RollingAmtDtl '1000010180', '201510', 0, '', 'HKD', 'HKD', ''
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT,
	@pLocationGrp VARCHAR(15),
	@pCurrCode VARCHAR(3),
	@pChipCode VARCHAR(10),
	@pShowType VARCHAR(3) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = LEFT(@pYearMth, 4)
	SET @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 		

	;With cteAllRollTran AS
	(
		Select wTranNo, wAgentCodeIn, wCompNo, wShowType, wCurrCode, wChipCode from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select wTranNo, wAgentCodeIn, wCompNo, wShowType, wCurrCode, wChipCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select wCompNo, wRolling, wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select wCompNo, wRolling, wTranNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT ertd.wCompNo,
		mc.wCName AS wCompCName,
		SUM(isnull(ertd.wRolling, 0)) AS wRollingAmt
	FROM cteAllRollTran ert With (nolock)
	LEFT JOIN cteAllRollTranDtl ertd With (nolock)
		ON ert.wTranNo = ertd.wTranNo
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = ertd.wCompNo
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
		AND ertd.wYear = @sYear
		AND ertd.wMonth = @sMonth
		AND (
			ert.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		--AND (
		--	isnull(ert.wShowType, '') IN ('', 'BX')
		--	OR @pShowType = 'B'
		--	)
		--AND (
		--	isnull(ert.wShowType, '') IN ('B','BG')
		--	OR @pShowType = 'A'
		--	)
		AND (
			(@pShowType = 'B' AND isnull(ert.wShowType, '') IN ('B','BG', 'BE'))
			OR
			(@pShowType = 'A' AND isnull(ert.wShowType, '') IN ('', 'BX', 'E'))
			)
		AND (
			mc.wLocationGrp = @pLocationGrp
			OR @pLocationGrp = ''
			)
		AND (
			ert.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
			)
		AND (
			ert.wChipCode = @pChipCode
			OR @pChipCode = ''
			)
	GROUP BY ertd.wCompNo,
		mc.wCName
END






GO
