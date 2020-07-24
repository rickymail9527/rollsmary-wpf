SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitNotificationCount]
(
	@pCompNo		BIGINT,
	@pCageCodeIn	VARCHAR(14),
	@pFollowBy		BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	DECLARE 
	@sCompNo		BIGINT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sFollowBy		BIGINT = @pFollowBy

	/*
	DECLARE @sResult TABLE (
		CompNo				BIGINT, 
		CageCodeIn			VARCHAR(14), 
		FollowBy			BIGINT,
		RecCount			INT
	)
	--*/

    DECLARE @sShiftEndDate		DATETIME2(7) = dbo.fnShiftCurrEndDT()

	;WITH cteAllGroup AS (
		SELECT pn.CompNo, pn.CageCodeIn, pn.FollowBy, COUNT(pn.RowID) AS RecCount FROM dbo.PitNotification pn
		INNER JOIN dbo.PitShift ps
			ON ps.CompNo = pn.CompNo
			AND ps.CageCodeIn = pn.CageCodeIn
			AND ps.PitDate = pn.PitDate
		WHERE 
			pn.IsRead = 'N'
			AND ps.EndDT = @sShiftEndDate
			AND pn.CompNo = @sCompNo
			AND pn.CageCodeIn = @sCageCodeIn
			AND pn.FollowBy = 0
		GROUP BY 
			pn.CompNo,
			pn.CageCodeIn,
			pn.FollowBy

		UNION ALL
        
		SELECT pn.CompNo, pn.CageCodeIn, pn.FollowBy, COUNT(pn.RowID) AS RecCount FROM dbo.PitNotification pn
		INNER JOIN dbo.PitShift ps
			ON ps.CompNo = pn.CompNo
			AND ps.CageCodeIn = pn.CageCodeIn
			AND ps.PitDate = pn.PitDate
		WHERE 
			pn.IsRead = 'N'
			AND ps.EndDT = @sShiftEndDate
			AND pn.CompNo = @sCompNo
			AND pn.CageCodeIn = @sCageCodeIn
			AND pn.FollowBy = @sFollowBy
		GROUP BY 
			pn.CompNo,
			pn.CageCodeIn,
			pn.FollowBy
	)
	SELECT 
		cag.CompNo, 
		cag.CageCodeIn, 
		MAX(cag.FollowBy) AS FollowBy, 
		SUM(cag.RecCount) AS RecCount 
	FROM cteAllGroup cag		
	GROUP BY 
		cag.CompNo,
        cag.CageCodeIn

END;

GO
