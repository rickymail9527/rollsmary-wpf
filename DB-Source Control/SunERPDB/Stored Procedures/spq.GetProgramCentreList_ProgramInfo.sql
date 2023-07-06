SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_ProgramInfo]
	/*
		單場單次 - Program資料
		exec [spq].[GetProgramCentreList_ProgramInfo] @pProgramCentreRID = 1
	*/
	@pProgramCentreRID		BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID

	/*
	DECLARE @sResult TABLE (
		ProgramCentreRID BIGINT,
		CompNo	  int,
		CageCodeIn varchar(14),
		CrtTimestamp datetime7(2),
		ProgramGroupRID bigint,
		ProgramRID bigint,
		ProgramName	Nvarchar(20),
		RefNo varchar(30),
		CustomerRID bigint,
		NickName  NVARCHAR(50),
		CurrCode varchar(3),				
		CapitalAmt			numeric(18,4), 
		StartDate			Date,
		EndDate				Date,
		IsExpFree			CHAR(1), --數類
		ExpFreeAmt			numeric(18,4),--種類
		Remark				nvarchar(1000)		,
		RecStatus			CHAR(1)
	)	

	--*/


	SELECT 
		pc.RowID AS ProgramCentreRID,
		pc.CompNo,
		pc.CageCodeIn,
		pc.CrtTimestamp,
		pc.ProgramGroupRID,
		pc.ProgramRID,
		p.ProgramName,
		pc.RefNo,
		pc.CustomerRID,
		pc.NickName,
		pc.CurrCode,
		pc.CapitalAmt,
		pc.StartDate ,
		pc.EndDate ,
		CASE WHEN pc.ExpFreeAmt = 0 THEN 'N'
		    ELSE 'Y'
		END AS IsExpFree,
		pc.ExpFreeAmt ,      
		pc.Remark,
		CASE WHEN pc.ReferrerRID = 0 THEN 'N'
			ELSE 'Y'
		END AS HaveReferrer,
		pc.ReferrerRID,
		pc.ReferrerRecStatus,
		pc.RecStatus
	FROM dbo.ProgramCentre pc
    INNER JOIN dbo.Program p 
		ON pc.ProgramRID = p.RowID
	WHERE pc.RowID = @sProgramCentreRID
	

END
GO
