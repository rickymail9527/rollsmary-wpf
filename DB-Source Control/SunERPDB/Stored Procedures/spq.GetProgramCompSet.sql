SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramCompSet]
	@pRowID	        BIGINT = 0,
	@pCompNo        INT = 0,
	@pCageCodeIn    VARCHAR(14)='',
	@pProgramDtlRID	BIGINT = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID         BIGINT = @pRowID,
        @sCompNo        INT = @pCompNo,
	    @sCageCodeIn    VARCHAR(14) = @pCageCodeIn,
     	@sProgramDtlRID	BIGINT = @pProgramDtlRID
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,    
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		ProgramDtlRID       BIGINT,
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7)
	)
	--*/

    SELECT RowID,    
		   CompNo,
		   CageCodeIn,
		   CrtTimestamp,
		   ProgramDtlRID,
		   UpdBy,
		   UpdDT 
	FROM dbo.ProgramCompSet pcs
	WHERE 
		(@sRowID = 0 OR pcs.RowID = @sRowID)
		AND (@sCompNo = 0 OR pcs.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pcs.CageCodeIn = @sCageCodeIn)
        AND (@sProgramDtlRID = 0 OR pcs.ProgramDtlRID = @sProgramDtlRID)
END


GO
