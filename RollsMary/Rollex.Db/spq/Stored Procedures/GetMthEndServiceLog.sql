CREATE PROCEDURE [spq].[GetMthEndServiceLog]
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10),
	@pAgentCodeIn	VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON

	;WITH cteData
	AS (
		SELECT sl.RowID,
			wProcessName,
			wLocationGrp,
			wTryRun,
			sl.wLineGrp,
			wYearMth,
			wStartDateTime,
			wEndDateTime,
			sl.wUpdBy,
			u.wCName AS wUpdByName,
			sl.wAgentCodeIn
		FROM eServiceLog sl
		LEFT JOIN mUsr u
			ON u.RowID = sl.wUpdBy
		)
	SELECT *
	FROM cteData
	WHERE (wProcessName = 'spa.SetMthEndInfo')
		AND (wLocationGrp = @pLocationGrp)
		AND (wYearMth = @pYearMth)
		AND (wLineGrp = @pLineGrp)
		AND wAgentCodeIn = @pAgentCodeIn

END

