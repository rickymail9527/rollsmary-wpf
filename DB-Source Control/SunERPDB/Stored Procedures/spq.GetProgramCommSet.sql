SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramCommSet]
	@pRowID	        BIGINT = 0,
	@pProgramDtlRID	BIGINT = 0
	   
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID         BIGINT = @pRowID,
     	@sProgramDtlRID	BIGINT = @pProgramDtlRID
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		CommRate            NUMERIC(12,6),
		RewardsRate         NUMERIC(12,6),
		ProgramDtlRID        BIGINT,
		RangeStart          INT,
		RangeEnd            INT,
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7)
	)
	--*/

    SELECT  RowID,    
		    CrtTimestamp,
		    CommRate,
		    RewardsRate,
		    ProgramDtlRID,
		    RangeStart,
		    RangeEnd,
		    UpdBy,
		    UpdDT
	FROM dbo.ProgramCommSet pcs
	WHERE 
		(@sRowID = 0 OR pcs.RowID = @sRowID)
        AND (@sProgramDtlRID = 0 OR pcs.ProgramDtlRID = @sProgramDtlRID)
END


GO
