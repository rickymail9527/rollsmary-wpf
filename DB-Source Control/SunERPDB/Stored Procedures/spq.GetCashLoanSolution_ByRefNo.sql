SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanSolution_ByRefNo]
/*
	Description:
	************
	聯絡紀錄 - 方案LIST
	This SP that's records from dbo.CashLoanSolution


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCashLoanSolution_ByRefNo] 'A146156', 1, 10

	*/
    @pRefNo					VARCHAR(15),
	@pPageNum				INT,
    @pPageSize				INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		StartDate			DATE,
		EndDate				DATE,
		Postpone			INT,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4),
		TargetPenaltyRtnAmt NUMERIC(18, 4),
		RealRtnAmt			NUMERIC(18, 4),
		RealPenaltyRtnAmt	NUMERIC(18, 4),
		UpdByCName			NVARCHAR(30),
	    UpdDT				DATETIME2(7)
	)
	*/

	DECLARE 
	@sRefNo		VARCHAR(15) = @pRefNo,
	@sPageSize	INT = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum	INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	;WITH cteCashLoanSolution AS (
		SELECT 
		cls.RowID,
		cls.CrtTimestamp, -- for sorting
		cls.StartDate,
		cls.EndDate,
		cls.Postpone,
		cls.SolutionStatus,
		cls.TargetRtnAmt,
		cls.TargetPenaltyRtnAmt,
		cls.RealRtnAmt,
		cls.RealPenaltyRtnAmt,
		ISNULL(mu.wCName, N'') AS UpdByCName,
		cls.UpdDT
		FROM dbo.CashLoanSolution cls
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON cls.UpdBy = mu.RowID
		WHERE cls.RefNo = @sRefNo
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCashLoanSolution
	)
	SELECT
		ccls.RowID,
		ccls.StartDate,
		ccls.EndDate,
		ccls.Postpone,
		ccls.SolutionStatus,
		ccls.TargetRtnAmt,
		ccls.TargetPenaltyRtnAmt,
		ccls.RealRtnAmt,
		ccls.RealPenaltyRtnAmt,
		ccls.UpdByCName,
		ccls.UpdDT,
		cnt.RecordCount
	FROM cteCashLoanSolution ccls, tCount cnt
	ORDER BY ccls.CrtTimestamp DESC
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;
END
GO
