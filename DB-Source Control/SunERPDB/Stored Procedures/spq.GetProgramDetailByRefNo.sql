SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramDetailByRefNo]
	@pRefNo		    VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRefNo        VARCHAR(14) = @pRefNo;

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
		   p.RecStatus AS ProgramRecStatus,
		   p.CurrCode,
		   p.ShowType,
		   p.CapitalType,
		   p.CapitalAmt,
		   p.RollingMultipleSet,
		   p.UpdBy,
		   p.UpdDT,
		   ISNULL(pd.RowID,0) AS ProgramDtlRID,
		   ISNULL(pd.ProgramDtlName,'') AS ProgramDtlName,
		   ISNULL(pcps.RowID,0) AS ProgramCompSetRID,
		   ISNULL(pcps.CompNo,0) AS CompNo,
		   ISNULL(pcps.CageCodeIn,'') AS CageCodeIn,
		   ISNULL(mCage.wCName,'') AS CompCName,
		   ISNULL(pcms.RowID,0) AS ProgramCommSetRID,
		   ISNULL(pcms.CommRate,0) AS CommRate,
		   ISNULL(pcms.RewardsRate,0) AS RewardsRate,
		   ISNULL(pcms.RangeStart,0) AS RangeStart,
		   ISNULL(pcms.RangeEnd,0) AS RangeEnd,
		   pg.RecStatus AS GroupRecStatus
	FROM dbo.Program p
	INNER JOIN dbo.ProgramGroup pg ON p.ProgramGroupRID = pg.RowID
	left JOIN dbo.ProgramDtl pd ON p.RowID = pd.ProgramRID AND (pd.RecStatus='A'  or (p.RecStatus='T' and pd.RecStatus='T' ))
	LEFT JOIN dbo.ProgramCompSet pcps ON pd.RowID = pcps.ProgramDtlRID
	LEFT JOIN dbo.ProgramCommSet pcms ON pd.RowID = pcms.ProgramDtlRID
	LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pcps.CompNo
    LEFT JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pcps.CageCodeIn	 
	

	WHERE 
		@sRefNo = '' OR p.RefNo = @sRefNo
END


GO
