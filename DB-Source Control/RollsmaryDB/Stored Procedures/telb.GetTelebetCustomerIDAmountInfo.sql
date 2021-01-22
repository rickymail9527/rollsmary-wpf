SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetTelebetCustomerIDAmountInfo] 
(
/*
版面:  Click 客人錢包點數(萬) -->POPUP的頁面(電投登入戶口 &  客人錢包點數)

exec [telb].[GetTelebetCustomerIDAmountInfo]  '1000049894','CNY', 50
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
	-- wRowNum BIGINT,
	-- wTelbCustomerID  VARCHAR(30),
	-- wCustCName  NVARCHAR(30),
	-- wAmount  NUMERIC(18,4),
	-- wWinLossAmount NUMERIC(18,4),
	-- wRecordCount INT
	--);
	--SELECT *  FROM @rtnTable;
	--End Return dbml

	SET NOCOUNT ON;

	CREATE TABLE #sGameHistWinLoss (
		wSessionID		BIGINT,
		wTelbCustomerID VARCHAR(30),
		wCustCName		NVARCHAR(30),
		wUpdDt			DATETIME2(7),
		wWinlossAmt		DECIMAL(18,4),
		wAmount			DECIMAL(18,4)
	)

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

	--先獲取在場的SessionID和佔成比例等
	INSERT INTO #sGameHistWinLoss ( wSessionID, wTelbCustomerID, wCustCName, wUpdDt, wWinlossAmt, wAmount )		
	SELECT 
		ett.wSessionID, 
		c.wTelbCustomerID,
		c.wCustCName,
		ett.wUpdDt,
		0,
		0
	FROM dbo.eTelebetTran ett
	LEFT JOIN dbo.mCustomer c 
		ON ett.wCustomerRid = c.RowID
	WHERE ett.wStatus = 'O'
		AND (@pAgentCodeIn = '' OR ett.wAgentCodeIn = @pAgentCodeIn) 
		AND ett.wCurrCode = @pCurrCode 
		AND ett.wRatio = @pRatio
		AND ett.wSessionID > 0 -- wSessionID <= 0的數據不需要Get
	GROUP BY ett.wSessionID, c.wTelbCustomerID, c.wCustCName, ett.wUpdDt


	;WITH cteWinLoss AS (
		SELECT eebgh.wSessionID, SUM(eebgh.wWinlossAmt) AS wWinLoss
		FROM #sGameHistWinLoss ghw
		INNER JOIN telb.eEasyBetGameHist eebgh ON eebgh.wSessionID = ghw.wSessionID
		WHERE eebgh.wTranType = 'BH'
		GROUP BY eebgh.wSessionID
	),cteTelebetAmt AS (
		SELECT ett.wSessionID,
		SUM(CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE - 1 END * ettd.wAmount) AS wAmount
		FROM #sGameHistWinLoss ghw
		INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ghw.wSessionID
		INNER JOIN dbo.eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
		WHERE wtype IN ('FUND_IN', 'FUND_OUT')
		GROUP BY ett.wSessionID
	)
	UPDATE ghw
	SET ghw.wWinlossAmt = ISNULL(cw.wWinLoss,0), ghw.wAmount = ISNULL(ct.wAmount,0)
	FROM #sGameHistWinLoss ghw
	LEFT JOIN cteWinLoss cw ON cw.wSessionID = ghw.wSessionID
	LEFT JOIN cteTelebetAmt ct ON ct.wSessionID = ghw.wSessionID

	;WITH cteResult AS(
		SELECT 
			CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY MAX(ghw.wUpdDt) DESC)
			END AS wRowNum,
			ghw.wTelbCustomerID,
			ghw.wCustCName,
			SUM(ghw.wAmount + ghw.wWinlossAmt) AS wAmount,
			SUM(ghw.wWinlossAmt) AS wWinLossAmount		 
		FROM #sGameHistWinLoss ghw
		GROUP BY ghw.wTelbCustomerID, ghw.wCustCName
	), cteCount AS (
		SELECT COUNT(*) AS wRecordCount FROM cteResult
	)
	SELECT cteResult.*, wRecordCount
	FROM cteResult,cteCount
	ORDER BY wRowNum
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
