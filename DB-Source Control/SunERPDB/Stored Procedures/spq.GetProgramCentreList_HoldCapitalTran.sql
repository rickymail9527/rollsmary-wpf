SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_HoldCapitalTran]
/*
	Description:
	************
	單場單次 ／ 客人編輯 -> 凍結單 list

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetProgramCentreList_HoldCapitalTran] 10000000010025

	*/
    @pProgramCentreRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID
	
	/*
	DECLARE @sResult TABLE
	(
		RefNo	VARCHAR(15), -- 單號
		FreezeHKD NUMERIC(18,4), -- 凍結數(萬)
		CurDateTime DATETIME2(7), -- 凍結時間
		UpdByCName	NVARCHAR(50)-- 操作人
	)
	*/

	SELECT 
	ect.wRefNo AS RefNo,
	ect.wAmountHKD AS FreezeHKD,
	wCurDateTime AS CurDateTime,
	ISNULL(mu.wCName, N'') AS UpdByCName
	FROM dbo.ProgramCentreDtl pcd
	INNER JOIN  RollsMary.dbo.eCapitalTran ect 
		ON ect.RowID = pcd.RefRID 
		AND 
		pcd.RecType = 'HOLD'
	LEFT JOIN Rollsmary.dbo.mUsr mu
		ON mu.RowID = ect.wUpdBy
	WHERE 
	ect.wType = 'H'
	AND 
	ect.wTranType = 'CS' -- 睇存入only
	AND 
	pcd.ProgramCentreRID = @sProgramCentreRID
	AND
	pcd.RecStatus = 'A'
	ORDER BY ect.wCurDateTime


END
GO
