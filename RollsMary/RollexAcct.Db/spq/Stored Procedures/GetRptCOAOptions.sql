------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spq].[GetVouList]
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptCOAOptions] (
   @pYearMth NVARCHAR(6)
)
AS
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
	SELECT [RowID]
		,[wAcctCode]
		,[wParentAcctCode]
		,[wLevel]
		,[wAcctGrp]
		,[wBankAcct]
		,[wAcctNo]
		,[wAcctName]
		,[wHidden]
		,[wAcctType]
		,[wRepType]
		,[wNormBal]
		,[wTotalLvl]
		,[wExtraLine]
		,[wSplAcct]
		,[wSysFlag]
		,[wCurrCode]
		,[wEffectYearMth]
		,[wExpireYearMth]
		,[wUpdBy]
		,[wUpdDt]
	FROM GlCoa
	WHERE wAcctCode NOT IN (
			SELECT DISTINCT (wParentAcctCode)
			FROM GlCoa
			)
		AND (
			@pYearMth = ''
			OR (
				IsNull(wEffectYearMth, '') <= @pYearMth
				AND (
					IsNull(wExpireYearMth, '') = ''
					OR wExpireYearMth >= @pYearMth
					)
				)
			)

	RETURN 0
END TRY

BEGIN CATCH
	RETURN - 1
END CATCH