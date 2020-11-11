SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanPenaltyProblem_ByRowID]
(
	--exec [spq].[GetCashLoanPenaltyProblem_ByRowID] '10000000010001'
	@pRowID BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sRowID BIGINT = @pRowID;
	
	/*
		CREATE TABLE @resultTable (
			RowID				BIGINT,
			RefNo				VARCHAR(15),
			CrtTimestamp		DATETIME2(7),
			InputDate			DATE, -- 日期
			PenaltyRemark		nvarchar(2000), -- 利息問題 
			CurrCode			VARCHAR(3), -- 貨幣
			Amount				NUMERIC(18, 4), -- 利息 (萬) 
			RecType				VARCHAR(20),
			RecStatus			CHAR(1),
			UpdBy				BIGINT,
			UpdDT				DATETIME2(7)

		)

		SELECT * from @resultTable RETURN;
	*/

	SELECT 
		cle.RowID,
		cle.RefNo,
		cle.CrtTimestamp,
		cle.InputDate,
        cle.ExtContent AS PenaltyRemark,
		cle.CurrCode,
		cle.Amount,
		cle.RecType,
		cle.RecStatus,
        cle.UpdBy,
        cle.UpdDT
	FROM dbo.CashLoanExt cle WITH (nolock)
	WHERE RowID = @sRowID

END 

GO
