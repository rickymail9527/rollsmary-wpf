SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCompCommSetList]
(
	/*
		單場單次Comp Comm List
	*/
	@pProgramRID		BIGINT
)
AS
BEGIN
	DECLARE 
		@sProgramRID		BIGINT = @pProgramRID

	/*
		DECLARE @sResult TABLE (
			ProgramRID			BIGINT,
			CompNo				INT,
			CageCodeIn			VARCHAR(14),
			CommRate			NUMERIC(12,6),
			RewardsRate			NUMERIC(12,6),
			RangeStart			INT,
			RangeEnd			INT
		)
	--*/

	SELECT 
		p.RowID AS ProgramRID,
		pcs.CompNo,
		pcs.CageCodeIn,
		pcs2.CommRate,
		pcs2.RewardsRate,
		pcs2.RangeStart,
		pcs2.RangeEnd
	FROM dbo.ProgramGroup pg
	INNER JOIN dbo.Program p
		ON p.ProgramGroupRID = pg.RowID
	INNER JOIN dbo.ProgramDtl pd
		ON pd.ProgramRID = p.RowID
	INNER JOIN dbo.ProgramCompSet pcs
		ON pd.RowID = pcs.ProgramDtlRID
	INNER JOIN dbo.ProgramCommSet pcs2
		ON pd.RowID = pcs2.ProgramDtlRID
	WHERE 
		pd.RecStatus = 'A'
		AND (p.RowID = @sProgramRID OR @sProgramRID = 0)

END
GO
