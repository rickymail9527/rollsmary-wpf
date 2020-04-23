SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_Settle]
/*
	Description:
	************
	單場單次 ／ 客人編輯 -> 結算 list

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetProgramCentreList_Settle] 10000000010095

	*/
    @pProgramCentreRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID
	
	
		--DECLARE @sResult TABLE
		--(
		--	[RowID] BIGINT,
		--	[CrtTimestamp] DATETIME2(7),
		--	[ProgramCentreRID] BIGINT,
		--	[RecStatus] CHAR(1),
		--	[CurrCode] VARCHAR(3),
		--	[RollingAmt] DECIMAL(18, 4),--總轉碼
		--	[CommAmt] DECIMAL(18, 4),--佣金
		--	[RewardsAmt] DECIMAL(18, 4),--可禮遇
		--	[ExpFreeAmt] DECIMAL(18, 4),--消費特批
		--	[ExpAmt] DECIMAL(18, 4),--總消費
		--	[NetCommAmt] DECIMAL(18, 4),--實出佣
		--	[UpdBy] BIGINT,
		--	[UpdDT] DATETIME2(7),
		--	[UpdByCName] NVARCHAR(30)
		--);
	

		SELECT pcs.RowID,
			   pcs.CrtTimestamp,
			   pcs.ProgramCentreRID,
			   pcs.RecStatus,
			   pcs.CurrCode,
			   pcs.RollingAmt,
			   pcs.CommAmt,
			   pcs.RewardsAmt,
			   pcs.ExpFreeAmt,
			   pcs.ExpAmt,
			   pcs.NetCommAmt,
			   pcs.UpdBy,
			   pcs.UpdDT,
			   mu.wCName AS UpdByCName 
		FROM dbo.ProgramCentreSettle pcs 
		INNER JOIN RollsMary.dbo.mUsr mu
		ON pcs.UpdBy = mu.RowID
		WHERE pcs.ProgramCentreRID = @sProgramCentreRID
		AND pcs.RecStatus = 'A'


END
GO
