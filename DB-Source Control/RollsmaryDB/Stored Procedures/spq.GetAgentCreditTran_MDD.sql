SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCreditTran_MDD]
	(
	  /*
	  版面: CRM Dashboard > 批額紀錄
	  exec [spq].[GetAgentCreditTran_MDD] '1000010180',1,20
	  */
	  @pAgentCodeIn VARCHAR(14),
	  @pPageNum		AS int,
	  @pPageSize	AS int
	)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

		-- For dbml
		--DECLARE @Result Table(
			--RowID				bigint,
			--wCreateDate			DATE,
			--wType				varchar(1),
			--wCurrCode			varchar(3),
			--wDiff				varchar(1),
			--wDiffAmt			NUMERIC (18,4),
			--wAmt				NUMERIC (18,4),
			--wUpdByCName			NVARCHAR(30),
			--wRecordCount		INT
		--)
		--SELECT * FROM @Result

		declare @sRtnList as TABLE
		(
			RowID				bigint,
    		wCreateDate			DATE,
			wType				varchar(1),
			wCurrCode			varchar(3),
			wDiff				varchar(1),
			wDiffAmt			NUMERIC (18,4),
			wAmt				NUMERIC (18,4),
			wUpdByCName			NVARCHAR(30),
			wCurDateTime		DATETIME2
		)

		;With cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wCurrCode, wCreditAmtDiff, wCreditAmt, wCurDateTime, wUpdBy, wAgentCodeIn, wCreditCapitalAmtDiff,
			wCreditCapitalAmt, wCapitalAmt, wCapitalAmtDiff, wForeignCapitalAmt, wForeignCapitalAmtDiff, wMthInterestAmt, wMthInterestAmtDiff,
			wCashLoanAmt, wCashLoanAmtDiff, wCreditAmtForeign, wCreditAmtForeignDiff, wCreditAmtYellow, wCreditAmtYellowDiff
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wCurrCode, wCreditAmtDiff, wCreditAmt, wCurDateTime, wUpdBy, wAgentCodeIn, wCreditCapitalAmtDiff,
			wCreditCapitalAmt, wCapitalAmt, wCapitalAmtDiff, wForeignCapitalAmt, wForeignCapitalAmtDiff, wMthInterestAmt, wMthInterestAmtDiff,
			wCashLoanAmt, wCashLoanAmtDiff, wCreditAmtForeign, wCreditAmtForeignDiff, wCreditAmtYellow, wCreditAmtYellowDiff 
			FROM arch.vwCreditTran AS vct WITH (nolock)
		),
		 cteCreditAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'C' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCreditAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCreditAmtDiff) AS wDiffAmt,
				ct.wCreditAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCreditAmtDiff <> 0
		),
		 cteCreditCapitalAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'U' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCreditCapitalAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCreditCapitalAmtDiff) AS wDiffAmt,
				ct.wCreditCapitalAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCreditCapitalAmtDiff <> 0
		),
		 cteCapitalAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'S' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCapitalAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCapitalAmtDiff) AS wDiffAmt,
				ct.wCapitalAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCapitalAmtDiff <> 0
		),
		 cteForeignCapitalAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'P' AS wType,
				ct.wCurrCode,
				CASE WHEN (wForeignCapitalAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wForeignCapitalAmtDiff) AS wDiffAmt,
				ct.wForeignCapitalAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wForeignCapitalAmtDiff <> 0
		),
		 cteMthInterestAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'M' AS wType,
				ct.wCurrCode,
				CASE WHEN (wMthInterestAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wMthInterestAmtDiff) AS wDiffAmt,
				ct.wMthInterestAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wMthInterestAmtDiff <> 0
		),
		 cteCashLoanAmt AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'L' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCashLoanAmtDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCashLoanAmtDiff) AS wDiffAmt,
				ct.wCashLoanAmt,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCashLoanAmtDiff <> 0
		),
		 cteCreditAmtYellow AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'Y' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCreditAmtYellowDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCreditAmtYellowDiff) AS wDiffAmt,
				ct.wCreditAmtYellow ,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCreditAmtYellowDiff <> 0
		),
		 cteCreditAmtForeign AS
		(
			Select 
				ct.RowID,
				ct.wCreateDate,
				'F' AS wType,
				ct.wCurrCode,
				CASE WHEN (wCreditAmtForeignDiff > 0) THEN '+' ELSE '-' END wDiff,
				ABS(ct.wCreditAmtForeignDiff) AS wDiffAmt,
				ct.wCreditAmtForeign,
				ISNULL(u.wCName,'') AS wUpdByCName,
				ct.wCurDateTime
			FROM cteAllCreditTran ct
			LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
			WHERE ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCreditAmtForeignDiff <> 0
		)
		INSERT INTO @sRtnList
		SELECT * FROM cteCapitalAmt
		UNION
		SELECT * FROM cteCashLoanAmt
		UNION
		SELECT * FROM cteCreditAmt
		UNION
		SELECT * FROM cteCreditAmtForeign
		UNION
		SELECT * FROM cteCreditAmtYellow
		UNION
		SELECT * FROM cteCreditCapitalAmt
		UNION
		SELECT * FROM cteForeignCapitalAmt
		UNION
		SELECT * FROM cteMthInterestAmt

		;WITH cteCnt
		AS (
		    SELECT count(cd.RowId) AS wRecordCount 
		    FROM @sRtnList cd			
		)
		Select r.RowID,
			   r.wAmt,
			   r.wCreateDate,
			   r.wCurrCode,
			   r.wDiff,
			   r.wDiffAmt,
			   r.wType,
			   r.wUpdByCName,
			   c.wRecordCount
		From @sRtnList r, cteCnt c
		ORDER BY wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
		OPTION(RECOMPILE);
	END;


GO
