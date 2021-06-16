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
			CapitalType			VARCHAR(10)
		)
	--*/

	SELECT 
		p.ProgramGroupRID, 
		p.RowID AS ProgramRID, 
		p.RefNo, 
		p.CurrCode,
		p.ProgramName,
		p.ShowType,
		p.CapitalType
	FROM dbo.ProgramGroup pg
	INNER JOIN dbo.Program p
		ON p.ProgramGroupRID = pg.RowID
	WHERE
		(p.ProgramGroupRID = @sProgramGroup OR @pProgramGroup = 0)

END
GO
