SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlPenaltyProblem_ByAgentCodeIn]
    (
	/*
	版面: 信貸 - 聯絡紀錄 - 利息問題
	EXEC spq.GetCreditControlPenaltyProblem_ByAgentCodeIn '1000010180', 1, 20
	*/
      @pAgentCodeIn VARCHAR(14) ,
	  @pPageNum				INT,
	  @pPageSize				INT
    )
AS
    BEGIN
        SET NOCOUNT ON;

	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
			/*
	DECLARE @sRtnLst TABLE
	(
		RowID				BIGINT,
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14), 
    	InputDate			DATE, -- 日期
		PenaltyRemark		nvarchar(2000), -- 利息問題 
		CurrCode			VARCHAR(3), -- 貨幣
		Amount				NUMERIC(18, 4), -- 利息 (萬) 
		RecType				VARCHAR(20),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdByCName			nvarchar(30), -- 經手人
		UpdDT				DATETIME2(7),
		RecordCount			INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	;WITH cteCreditControlExt AS (
		SELECT
			cce.RowID,
			cce.CompNo,
			cce.CageCodeIn,
			cce.CrtTimestamp,
			cce.AgentCodeIn,
			cce.InputDate,
			cce.Content AS PenaltyRemark,
			cce.CurrCode,
			cce.Amount,
			cce.RecType,
			cce.RecStatus,
			cce.UpdBy,
			mu.wCName AS UpdByCName,
			cce.UpdDT
        FROM dbo.CreditControlExt cce
		INNER JOIN RollsMary.dbo.mUsr mu ON cce.UpdBy = mu.RowID 
		WHERE cce.AgentCodeIn = @pAgentCodeIn
		AND cce.RecType = 'PENALTY'



	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlExt
	)
	SELECT 
	ccce.RowID,
	ccce.CompNo,
	ccce.CageCodeIn,
	ccce.CrtTimestamp,
	ccce.AgentCodeIn,
	ccce.InputDate,
	ccce.PenaltyRemark,
	ccce.CurrCode,
	ccce.Amount,
	ccce.RecType,
	ccce.RecStatus,
	ccce.UpdBy,
	ccce.UpdByCName,
	ccce.UpdDT,
	cnt.RecordCount
    FROM cteCreditControlExt ccce , tCount cnt
	ORDER BY ccce.InputDate DESC
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;

    END





GO
