SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- exec [spq].[GetTargetRolling] '201704'
CREATE PROCEDURE [spq].[GetTargetRolling] (
	--版面：會計報表>會計總表
	@pYearMth varchar(6) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllTargetRolling AS (
		SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wTargetAmt, wStatus, wUpdBy, wUpdDt FROM dbo.eTargetRolling AS etr WITH (nolock)
		--UNION ALL
		--SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wTargetAmt, wStatus, wUpdBy, wUpdDt FROM arch.vwTargetRolling AS vtr WITH (nolock)
	)
	SELECT	etr.RowID,
			etr.wYearMth,
			etr.wCompNo,
			etr.wCageCodeIn,
			mc.wCName as wCompCName,
			mc.wCName AS wCageCName,
			etr.wTargetAmt,
			etr.wStatus,
			mu.wCName as wUpdByCName,
			etr.wUpdBy,
			etr.wUpdDt,
			CASE WHEN mc.wLocation = 'macau' THEN 'N'ELSE 'Y'END as wIsForeign,
			'' AS RecordState

	FROM cteAllTargetRolling etr
	inner join mCompany mc on mc.wCompNo = etr.wCompNo
	INNER JOIN dbo.mCage mca ON etr.wCageCodeIn = mca.wCageCodeIn
	inner join mUsr mu on mu.RowID = etr.wUpdBy
	WHERE (
			@pYearMth = ''
			OR @pYearMth = etr.wYearMth
			)
			and etr.wStatus = 'A'


END



GO
