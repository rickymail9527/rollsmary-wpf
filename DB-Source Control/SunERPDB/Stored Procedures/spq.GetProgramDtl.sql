SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramDtl]
	@pRowID	        BIGINT = 0,
	@pProgramRID    BIGINT = 0,
	@pRecStatus     CHAR(1) = 'N' -- N - All / A - Active / T - Terminate
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID      BIGINT = @pRowID,
        @sProgramRID BIGINT = @pProgramRID,
		@sRecStatus  CHAR(1) = @pRecStatus
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramRID          BIGINT,
		ProgramDtlName      NVARCHAR(20),
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7)
	)
	--*/

    SELECT pd.RowID,    
		   pd.CrtTimestamp,
		   pd.ProgramRID,
		   pd.ProgramDtlName,
		   pd.RecStatus,
		   pd.UpdBy,
		   pd.UpdDt
	FROM dbo.ProgramDtl pd
	WHERE 
		(@sRowID = 0 OR pd.RowID = @sRowID)
		AND (@sProgramRID = 0 OR pd.ProgramRID = @pProgramRID)
		AND (@sRecStatus = 'N' OR pd.RecStatus = @sRecStatus)
       
END


GO
