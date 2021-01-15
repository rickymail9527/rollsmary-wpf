SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranPokerComm_Report]
(
	/*
	   版面: OP#31645 [Poker] 糧單 ->Poker糧單明細
	  2019-07-30 14:57:51  Create SP eSettleTranPokerComm eSettleTranPokerComm_TryRun 裡面有的COLUMN 就是所有要SHOW 的COLUMN,需要加一個GET SP, PASS YEARMTH 進去 ***s***
	  2019-07-30 18:19:20 加上Group by &  eIOUTran wTranType = 'PO' 

		exec [spq].[GetSettleTranPokerComm_Report] '201907', '1000010180', 'Y'		
		exec [spq].[GetSettleTranPokerComm_Report] '201907', '1000010180', 'N'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranPokerComm_TryRun
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	--dbml 
	SELECT top 1 
				stpc.wCompNo, 
				stpc.wYearMth, 
				stpc.wUpLvlAgentCodeIn, 
				stpc.wAgentCodeIn,
				stpc.wPokerDate, --出碼日期
				maup.wCName AS wUpLvlAgentCName,--代理名稱
				ma.wCName AS wAgentCName,--下線代理名稱
				stpc.wIOURefNo,--M單編號
				CAST('' AS NVARCHAR(50)) AS wLocationGrpName, --地區
				CAST('' AS NVARCHAR(50)) AS wCompCName,--場館
				CAST('' AS NVARCHAR(50)) AS wBorrower, --借款人
				stpc.wCurrCode, --貨幣
			   stpc.wTotalCashAmt, --現金			   
			   stpc.wTotalIOUAmt, --簽碼
			   (stpc.wTotalCashCommAmt + stpc.wTotalIOUCommAmt) AS wTotalCommAmt, --佣金
			   stpc.wIOUCommRate,
			stpc.wCashCommRate
		FROM dbo.eSettleTranPokerComm_TryRun stpc WITH(NOLOCK) 
		LEFT JOIN  dbo.mAgent ma WITH(NOLOCK)  ON stpc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN  dbo.mAgent maup WITH(NOLOCK)  ON stpc.wUpLvlAgentCodeIn = maup.wAgentCodeIn
		--WHERE stpc.wYearMth = @pYearMth AND stpc.wUpLvlAgentCodeIn = @pAgentCodeIn 
		return;
	*/

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

    SELECT @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @sTable = 'eIOUTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');

	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	CREATE TABLE #sSettleTranPokerComm
	(
		RowID BIGINT, wCompNo INT, wYearMth VARCHAR(6), wUpLvlAgentCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14),wPokerDate DATE, 
		wIOURefNo VARCHAR(15),
		wCurrCode VARCHAR(3),  
		wTotalCashAmt NUMERIC(18,4), wTotalIOUAmt NUMERIC(18,4), wTotalCommAmt NUMERIC(18,4),wCashCommRate NUMERIC(18,4), wIOUCommRate NUMERIC(18,4)
	);
	IF (@pTryRunMode = 'Y')
	BEGIN 
		INSERT INTO #sSettleTranPokerComm(RowID, wCompNo, wYearMth, wUpLvlAgentCodeIn, wAgentCodeIn, wPokerDate, wIOURefNo, wCurrCode, wTotalCashAmt, wTotalIOUAmt, 
					wTotalCommAmt,wCashCommRate,wIOUCommRate)
		SELECT stpc.RowID, 
				stpc.wCompNo, 
				stpc.wYearMth, 
				stpc.wUpLvlAgentCodeIn, 
				stpc.wAgentCodeIn,
				stpc.wPokerDate, --出碼日期
				stpc.wIOURefNo,--M單編號
				stpc.wCurrCode, --貨幣
			   stpc.wTotalCashAmt, --現金			   
			   stpc.wTotalIOUAmt, --簽碼
			   (stpc.wTotalCashCommAmt + stpc.wTotalIOUCommAmt) AS wTotalCommAmt, --佣金
			   stpc.wCashCommRate,
			   stpc.wIOUCommRate
		FROM dbo.eSettleTranPokerComm_TryRun stpc WITH(NOLOCK) 
		WHERE stpc.wYearMth = @pYearMth AND (stpc.wUpLvlAgentCodeIn = @pAgentCodeIn  OR @pAgentCodeIn = '')
	END
	ELSE
    BEGIN
	INSERT INTO #sSettleTranPokerComm(RowID, wCompNo, wYearMth, wUpLvlAgentCodeIn, wAgentCodeIn, wPokerDate, wIOURefNo, wCurrCode, wTotalCashAmt, wTotalIOUAmt, wTotalCommAmt,wCashCommRate,wIOUCommRate)
		SELECT stpc.RowID, stpc.wCompNo, stpc.wYearMth, stpc.wUpLvlAgentCodeIn, stpc.wAgentCodeIn,
				stpc.wPokerDate, --出碼日期
				stpc.wIOURefNo,--M單編號
				stpc.wCurrCode, --貨幣
			   stpc.wTotalCashAmt, --現金			   
			   stpc.wTotalIOUAmt, --簽碼
			   (stpc.wTotalCashCommAmt + stpc.wTotalIOUCommAmt) AS wTotalCommAmt, --佣金
			   	stpc.wCashCommRate,
			   stpc.wIOUCommRate
		FROM dbo.eSettleTranPokerComm stpc WITH(NOLOCK) 
		WHERE stpc.wYearMth = @pYearMth AND (stpc.wUpLvlAgentCodeIn = @pAgentCodeIn  OR @pAgentCodeIn = '')
	END

	--return
		;WITH cteLocationGrpList AS
		(
			SELECT  wLocationGrpName = ISNULL(ml.wTitle, mc.wLocation),wLocationGrp = ISNULL(mc.wLocationGrp, '')
              FROM [RollsMary].dbo.mCompany mc WITH(NOLOCK)
              LEFT JOIN [RollsMary].dbo.mLookUp ml WITH(NOLOCK)
                     ON mc.wLocation = ml.wCode
              WHERE ml.wType = 'COUNTRY' AND ml.wActive = 'Y' AND mc.wStatus = 'A'
              GROUP BY ml.wSeqNo,ml.wTitle ,mc.wLocation ,mc.wLocationGrp
		),
		cteIOUTran AS (
			SELECT iou.wRefNo,iou.wBorrower,iou.wTranType FROM  dbo.eIOUTran iou WITH(NOLOCK)
			UNION ALL
			SELECT viou.wRefNo,viou.wBorrower,viou.wTranType  FROM  arch.vwIOUTran viou WITH(NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
		),
		cteList AS (
			SELECT stpc.RowID, stpc.wCompNo, stpc.wYearMth, stpc.wUpLvlAgentCodeIn, stpc.wAgentCodeIn, 
			stpc.wPokerDate, --出碼日期
			maup.wCName AS wUpLvlAgentCName,--代理名稱
			ma.wCName AS wAgentCName,--下線代理名稱
			stpc.wIOURefNo, 				
			loc.wLocationGrpName, --地區
			c.wCName AS wCompCName,--場館
			wBorrower = ISNULL((SELECT TOP 1 wBorrower FROM cteIOUTran iou WHERE iou.wRefNo = stpc.wIOURefNo AND iou.wTranType = 'PO' AND ISNULL(iou.wBorrower,'') <> ''),''), --借款人
			stpc.wCurrCode, --貨幣
			stpc.wTotalCashAmt, --現金			
			stpc.wTotalIOUAmt, --簽碼
			stpc.wTotalCommAmt, --佣金
			stpc.wCashCommRate,
			stpc.wIOUCommRate
		FROM #sSettleTranPokerComm stpc
		INNER JOIN  dbo.mCompany c WITH(NOLOCK) ON stpc.wCompNo = c.wCompNo
		LEFT JOIN  dbo.mAgent ma WITH(NOLOCK)  ON stpc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN  dbo.mAgent maup WITH(NOLOCK)  ON stpc.wUpLvlAgentCodeIn = maup.wAgentCodeIn
		LEFT JOIN cteLocationGrpList loc ON c.wLocationGrp = loc.wLocationGrp
	)
	SELECT  stpc.wCompNo, stpc.wYearMth, stpc.wUpLvlAgentCodeIn, stpc.wAgentCodeIn, wPokerDate = MAX(stpc.wPokerDate), stpc.wUpLvlAgentCName, stpc.wAgentCName, stpc.wIOURefNo, 
			stpc.wLocationGrpName, stpc.wCompCName, stpc.wBorrower, stpc.wCurrCode, wTotalCashAmt = SUM(stpc.wTotalCashAmt), 
				wTotalIOUAmt = SUM(stpc.wTotalIOUAmt),wTotalCommAmt = SUM(ISNULL(stpc.wTotalCommAmt,0)),stpc.wCashCommRate,
			stpc.wIOUCommRate,
			stpc.wCashCommRate
		FROM cteList stpc
		GROUP BY stpc.wCompNo, stpc.wYearMth, stpc.wUpLvlAgentCodeIn, stpc.wAgentCodeIn,  stpc.wUpLvlAgentCName, stpc.wAgentCName, stpc.wIOURefNo, 
				stpc.wLocationGrpName, stpc.wCompCName, stpc.wBorrower, stpc.wCurrCode,stpc.wCashCommRate,
			stpc.wIOUCommRate
		ORDER BY MAX(stpc.wPokerDate), stpc.wUpLvlAgentCName, stpc.wAgentCName, stpc.wIOURefNo


	IF OBJECT_ID('tempdb..#sSettleTranPokerComm') IS NOT NULL
		DROP TABLE #sSettleTranPokerComm;



END
GO
