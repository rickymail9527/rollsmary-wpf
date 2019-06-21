SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCreditHistoryPreset]
(
	/*
		SUN CRM 1.21 GetAgentCreditHistory

		exec [apiGet].[SUNCRM_GetAgentCreditHistoryPreset] '1000010180'
	*/

	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    --For dbml
	--DECLARE @sTemp TABLE(
	--	RowNum					INT,
	--	wCurrCode				VARCHAR(3),
	--	wCreditStartDate		DATETIME2(7),
	--	wCreditEndDate			DATETIME2(7),
	--	wRemark					NVARCHAR(50),
	--	wCreditCapitalAmt		NUMERIC(18,4)
	--)
	--SELECT * FROM @sTemp
	--RETURN;

	SET NOCOUNT ON;

	CREATE TABLE #sCreditTranPresetLst (
		RowID					BIGINT,
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1),
		wCreditStartDate		DATETIME2(7),
		wCreditEndDate			DATETIME2(7),
		wRemark					NVARCHAR(50),
		wCreditCapitalAmt		NUMERIC(18,4)
	)

	INSERT INTO #sCreditTranPresetLst
	exec [spq].[GetAgentCreditPreset_AgentCodeIn] @pAgentCodeIn

	SELECT CONVERT(INT,ROW_NUMBER() OVER (
			ORDER BY wCreditStartDate ASC
			)) AS RowNum
		--,RowID
		--,wAgentCodeIn
		,wCurrCode
		--,wStatus
		,wCreditStartDate
		,wCreditEndDate
		,wRemark
		,wCreditCapitalAmt
	FROM #sCreditTranPresetLst

	IF OBJECT_ID('tempdb..#sCreditTranPresetLst') IS NOT NULL
		DROP TABLE #sCreditTranPresetLst
END
GO
