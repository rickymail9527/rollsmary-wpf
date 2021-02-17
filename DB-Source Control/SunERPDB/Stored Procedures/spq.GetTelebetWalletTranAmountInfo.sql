SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetWalletTranAmountInfo] 
(
/*
版面:好E投錢包管理V3--> Click 客人錢包點數(萬) -->POPUP的頁面(電投登入戶口 &  客人錢包點數)

exec [spq].[GetTelebetWalletTranAmountInfo]  '1000049894','CNY', 50, null, 1, 20
*/
 @pAgentCodeIn	VARCHAR(14),
 @pCurrCode		VARCHAR(3),
 @pRatio		NUMERIC(18,4),
 @pSort			AS VARCHAR(20),
 @pPageNum		AS INT,
 @pPageSize		AS INT
)
AS
BEGIN
    --Return dbml
	--DECLARE @rtnTable AS TABLE(
	--	 RowNum BIGINT,
	--	 TelbCustomerID  VARCHAR(14),
	--	 CustCName  NVARCHAR(50),
	--	 Amount  NUMERIC(18,4),
	--	 WinLossAmount NUMERIC(18,4),
	--	 RecordCount INT
	--);
	--SELECT *  FROM @rtnTable;
	--End Return dbml

	SET NOCOUNT ON;

	CREATE TABLE #sGameHistWinLoss (
		AdmissionID		BIGINT,
		TelbCustomerID		VARCHAR(14),
		CustCName		NVARCHAR(50),
		UpdDT			DATETIME2(7),
		WinlossAmt		DECIMAL(18,4),
		Amount			DECIMAL(18,4)
	)

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

	--先獲取在場的SessionID和佔成比例等
	INSERT INTO #sGameHistWinLoss ( AdmissionID, TelbCustomerID, CustCName, UpdDT, WinlossAmt, Amount )		
	SELECT 
		tt.AdmissionID, 
		c.wTelbCustomerID,
		c.wCustCName,
		tt.UpdDT,
		0,
		0
	FROM dbo.TelebetTran tt
	LEFT JOIN RollsMary.dbo.mCustomer c 
		ON tt.CustomerRID = c.RowID
	WHERE tt.SysStatus = 'O'
		AND (@pAgentCodeIn = '' OR tt.AgentCodeIn = @pAgentCodeIn) 
		AND tt.CurrCode = @pCurrCode 
		AND tt.Ratio = @pRatio
		AND tt.AdmissionID > 0 -- wSessionID <= 0的數據不需要Get
	GROUP BY tt.AdmissionID, c.wTelbCustomerID, c.wCustCName, tt.UpdDT


	;WITH cteWinLoss AS (
		SELECT tgh.AdmissionID, SUM(tgh.WinlossAmt) AS WinLossAmt
		FROM #sGameHistWinLoss ghw
		INNER JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = ghw.AdmissionID
		WHERE tgh.TranTypeCd = 'BH'
		GROUP BY tgh.AdmissionID
	),cteTelebetAmt AS (
		SELECT ttd.AdmissionID,
			   SUM(CASE WHEN ttd.ActionType = 'FUND_IN' THEN 1 ELSE - 1 END * ttd.Amount) AS Amount
		FROM #sGameHistWinLoss ghw
		INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = ghw.AdmissionID
		WHERE ttd.ActionType IN ('FUND_IN', 'FUND_OUT')
		GROUP BY ttd.AdmissionID
	)
	UPDATE ghw
	SET ghw.WinlossAmt = ISNULL(cw.WinLossAmt,0), ghw.Amount = ISNULL(ct.Amount,0)
	FROM #sGameHistWinLoss ghw
	LEFT JOIN cteWinLoss cw ON cw.AdmissionID = ghw.AdmissionID
	LEFT JOIN cteTelebetAmt ct ON ct.AdmissionID = ghw.AdmissionID

	;WITH cteResult AS(
		SELECT 
			CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY MAX(ghw.UpdDT) DESC)
			END AS RowNum,
			ghw.TelbCustomerID,
			ghw.CustCName,
			SUM(ghw.Amount + ghw.WinlossAmt) AS Amount,
			SUM(ghw.WinlossAmt) AS WinLossAmount		 
		FROM #sGameHistWinLoss ghw
		GROUP BY ghw.TelbCustomerID, ghw.CustCName
	), cteCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteResult
	)
	SELECT cteResult.*, RecordCount
	FROM cteResult,cteCount
	ORDER BY RowNum
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
