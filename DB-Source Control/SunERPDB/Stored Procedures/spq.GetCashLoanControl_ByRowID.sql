SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanControl_ByRowID]
/*
	Description:
	************


	Remarks: 
	********
	現金借貸 : 到期日紀錄POPUP
	Example Execution:
	******************
	exec [spq].[GetCashLoanControl_ByRowID] 10000000010000
	*/
    @pRowID			BIGINT -- necessary
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		RefNo				Varchar(15),
		CrtTimestamp		DATETIME2(7),
		RecDate				DATE,
		DueDate				DATE
		RecStatus			CHAR(1),	
		SignStatus			CHAR(1)
	)
	*/
	DECLARE @sRowID BIGINT = @pRowID


	SELECT 
	clc.RowID,
	clc.RefNo,
	clc.CrtTimestamp,
	clc.RecDate,
	clc.DueDate,
	clc.RecStatus,
	clc.SignStatus
	FROM dbo.CashLoanControl AS clc
	WHERE clc.RowID = @sRowID
	
	
	
END
GO
