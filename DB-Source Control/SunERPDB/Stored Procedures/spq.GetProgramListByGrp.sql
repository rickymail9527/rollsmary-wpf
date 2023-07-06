SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramListByGrp]
(
	/*
		單場單次 - 客人新增/編輯, Program List
	*/
	@pProgramGroup		BIGINT
)
AS
BEGIN
	DECLARE
		@sProgramGroup		BIGINT = @pProgramGroup

	/*
		DECLARE @sResult TABLE (
			ProgramGroupRID		BIGINT,
			ProgramRID			BIGINT,
			RefNo				VARCHAR(14),
			CurrCode			VARCHAR(3),
			ProgramName			NVARCHAR(20),
			ShowType			VARCHAR(5),
			CapitalType			VARCHAR(10),
			RecStatus			VARCHAR(1),
			HaveReferrer		VARCHAR(1)
		)
	--*/
	

	;WITH cteReferrerCommSet AS (
		SELECT 
			rcsd.ProgramGroupRID, COUNT(*) AS SetCount
		FROM dbo.ReferrerCommSetDtl rcsd
		WHERE
			(rcsd.ProgramGroupRID = @sProgramGroup OR @sProgramGroup = 0)
		GROUP BY rcsd.ProgramGroupRID
	)
	SELECT 
		p.ProgramGroupRID, 
		p.RowID AS ProgramRID, 
		p.RefNo, 
		p.CurrCode,
		p.ProgramName,
		p.ShowType,
		p.CapitalType,
		p.RecStatus,
		CASE WHEN ISNULL(crcs.SetCount, 0) = 0 THEN 'N' ELSE 'Y' END AS HaveReferrer
	FROM dbo.ProgramGroup pg
	INNER JOIN dbo.Program p
		ON p.ProgramGroupRID = pg.RowID
	LEFT JOIN cteReferrerCommSet crcs
		ON crcs.ProgramGroupRID = p.ProgramGroupRID
	WHERE
		(p.ProgramGroupRID = @sProgramGroup OR @sProgramGroup = 0)

END
GO
