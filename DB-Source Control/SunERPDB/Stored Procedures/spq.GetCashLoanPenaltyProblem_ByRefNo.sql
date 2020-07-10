SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanPenaltyProblem_ByRefNo]
    (
	/*
	版面: 現金借貸 - 聯絡紀錄 - 利息問題
	EXEC spq.GetCashLoanPenaltyProblem_ByRefNo 'A146156', 1, 20
	*/
      @pRefNo			VARCHAR(15) ,
	  @pPageNum			INT,
	  @pPageSize		INT
    )
AS
    BEGIN
        SET NOCOUNT ON;

	DECLARE 
	@sRefNo VARCHAR(14) = @pRefNo,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
			/*
	DECLARE @sRtnLst TABLE
	(
		RowID				BIGINT,
    	InputDate			DATE, -- 日期
		PenaltyRemark		nvarchar(2000), -- 利息問題 
		CurrCode			VARCHAR(3), -- 貨幣
		Amount				NUMERIC(18, 4), -- 利息 (萬) 
		UpdByCName			nvarchar(30), -- 經手人
		RecordCount			INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	;WITH cteCashLoanExt AS (
		SELECT
			cle.RowID,
			cle.InputDate,
			cle.ExtContent AS PenaltyRemark,
			cle.CurrCode,
			cle.Amount,
			ISNULL(mu.wCName, N'') AS UpdByCName
        FROM dbo.CashLoanExt cle
		LEFT JOIN RollsMary.dbo.mUsr mu ON cle.UpdBy = mu.RowID 
		WHERE cle.RefNo = @sRefNo
		AND cle.RecType = 'PENALTY'



	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCashLoanExt
	)
	SELECT 
	ccle.RowID,
	ccle.InputDate,
	ccle.PenaltyRemark,
	ccle.CurrCode,
	ccle.Amount,
	ccle.UpdByCName,
	cnt.RecordCount
    FROM cteCashLoanExt ccle , tCount cnt
	ORDER BY ccle.InputDate DESC
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;

    END





GO
