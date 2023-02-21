SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgram]
	@pRowID	        BIGINT = 0,
	@pRefNo		    VARCHAR(14) = '', 
	@pRecStatus     CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pShowType		VARCHAR(5)='',
	@pCapitalType   VARCHAR(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID        BIGINT      = @pRowID,
        @sRefNo        VARCHAR(14) = @pRefNo,
		@sRecStatus    CHAR(1)     = @pRecStatus,
		@sShowType     VARCHAR(5)  = @pShowType,
		@sCapitalType  VARCHAR(10) =	@pCapitalType
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramGroupRID     BIGINT,
		RefNo               VARCHAR(14),
		ProgramName         NVARCHAR(20),
		RecStatus           CHAR(1),
		CurrCode            VARCHAR(3),
		ShowType            VARCHAR(5),
		CapitalType         VARCHAR(10),
		CapitalAmt          NUMERIC(18,4),
		RollingMultipleSet  VARCHAR(50),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7)
	)
	--*/

    SELECT p.RowID,    
		   p.CrtTimestamp,
		   p.ProgramGroupRID,
		   p.RefNo,
		   p.ProgramName,
		   p.RecStatus,
		   p.CurrCode,
		   p.ShowType,
		   p.CapitalType,
		   p.CapitalAmt,
		   p.RollingMultipleSet,
		   p.UpdBy,
		   p.UpdDt
	FROM dbo.Program p
	WHERE 
		(@sRowID = 0 OR p.RowID = @sRowID)
		AND (@sRefNo = '' OR p.RefNo = @sRowID)
		AND (@sRecStatus = 'N' OR p.RecStatus = @sRecStatus)
		AND (@sShowType = '' OR p.ShowType = @sShowType)
		AND (@sCapitalType = '' OR p.CapitalType = @sCapitalType)
	   
END


GO
