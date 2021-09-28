SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentSummary_RollingAmtDtl] (
	/*
		exec spqGetAgentSummary_RollingAmtDtl '1000010180', '201410', 0, '', 'HKD', 'HKD', 'A'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT,
	@pLocationGrp VARCHAR(15),
	@pCurrCode varchar(3),
	@pChipCode VARCHAR(10),
	@pShowType VARCHAR(3) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = SUBSTRING(@pYearMth, 1, 4)
	SET @sMonth = SUBSTRING(@pYearMth, 5, 2)

	SELECT ertd.wCompNo,
		mc.wCName,
		mcg.wCName AS wCageCName,
		SUM(isnull(ertd.wRolling, 0)) AS wRollingAmt
	FROM dbo.eRollTran ert
	LEFT JOIN dbo.eRollTranDtl ertd
		ON ert.wTranNo = ertd.wTranNo
	LEFT JOIN dbo.mCompany mc
		ON mc.wCompNo = ertd.wCompNo
	LEFT JOIN dbo.mCage mcg 
		ON mcg.wCageCodeIn = ert.wCageCodeIn
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
		AND ertd.wYear = @sYear
		AND ertd.wMonth = @sMonth
		AND (
			ert.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			isnull(ert.wShowType, '') IN ('', 'BX','E')
			OR @pShowType = 'B'
			)
		AND (
			isnull(ert.wShowType, '') IN ('B', 'BX')
			OR @pShowType = 'A'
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
		mc.wCName,
		mcg.wCName
END



GO
