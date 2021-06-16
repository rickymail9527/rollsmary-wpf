SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRegisterList]
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pMachineName	NVARCHAR(100) = ''   -- ALL / 有pass野
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sMachineName	NVARCHAR(100) = @pMachineName   -- ALL / 有pass野

	/*
	DECLARE @sResult TABLE (
		RowID		BIGINT, 
		MacAddress	VARCHAR(100), 
		MachineName NVARCHAR(100), 
		CompNo		INT, 
		CageCodeIn	VARCHAR(14), 
		UpdBy		BIGINT, 
		UpdByName	NVARCHAR(30),
		UpdDT		DATETIME2(7)
	)
	--*/

  
	SELECT 
		pr.RowID,
        pr.MacAddress,
        pr.MachineName,
        pr.CompNo,
        pr.CageCodeIn,
        pr.UpdBy,
		ISNULL(mu.wCName, '') AS UpdByName,
        pr.UpdDT
	FROM dbo.PitRegister pr
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = pr.UpdBy
	WHERE 
		(@sCompNo = 0 OR @sCompNo = pr.CompNo)
		AND (@sCageCodeIn = '' OR @sCageCodeIn = pr.CageCodeIn)
		AND (@sMachineName = '' OR pr.MachineName LIKE '%' + @sMachineName + '%')		
	
END

GO
