SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentChipTranDetail]
(
    @pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pChipType		VARCHAR(5) = 'B',
	@pAppType		VARCHAR(20) = ''
	/*
       Finance App
		7.2 Get Agent Chip Tran Detail 戶口存款-存款結餘

		EXEC [apiGet].[Finance_GetAgentChipTranDetail]  '10000000015857',''
	    EXEC [apiGet].[Finance_GetAgentChipTranDetail]  '1000023465','HKD'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    RowNum  INT IDENTITY(1,1), 
		JsonType     VARCHAR(10),        -- 'DATALIST'/'AGENT'
	    AgentCodeIn  VARCHAR(14),
		AgentCName   NVARCHAR(50),    
		TotalBalance NUMERIC(18,4) NOT NULL,     -- 存款結餘
		CurDateTime  DATETIME2(7),      -- 日期
		TranType     VARCHAR(2),        -- 交易類型(CR/CS,  CR=提取, CS=存入)
		CustCName    NVARCHAR(50) ,     -- 存款人
		StoreType    VARCHAR(10),       -- 類別(WIN/STORE_C, WIN=WIN贏錢, STORE_C=存C)
		CashChipAmt  NUMERIC(18,4) NOT NULL,     -- 提取金額
		Balance      NUMERIC(18,4) NOT NULL,     -- 結賒
		CompCName    NVARCHAR(20),      -- 公司
		UpdByCName   NVARCHAR(20),      -- 經手人
		Remark       NVARCHAR(500)      -- 備註
	);

	--FOR DBML 
	
	  --Select * from @sRtnLst
	  --RETURN
	---------------------------------------------------------------------------------------------------
	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	
	
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	
	---------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')
		
	---------------------------------------------------------------------------------------------------
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	--insert datalist
	--If @pAppType = 'MACAU' show in HKD
	INSERT INTO @sRtnLst (
		JsonType ,
	    AgentCodeIn ,
		AgentCName ,
		TotalBalance,  
		CurDateTime,
		TranType  ,
		CustCName  ,
		StoreType  ,
		CashChipAmt,
		Balance    ,
		CompCName  ,
		UpdByCName ,
		Remark      	
	)
	 SELECT 
	    'DATALIST',
		m.wAgentCodeIn,	
		m.wCName AS AgentCName, 
		0,                                    --存款結餘
		e.wCurDateTime AS CurDateTime,        -- 日期           
	    e.wTranType AS TranType,              -- 交易類型(CR/CS,  CR=提取, CS=存入)
		CustCName = (CASE WHEN ISNULL(cust.wCustCName,'') <> '' THEN cust.wCustCName 
		                  ELSE m.wCName END), -- 存款人
		(CASE e.wStoreType WHEN 'STORE_C' THEN 'STORE_C' 
						   WHEN 'WIN' THEN 'WIN'
						   ELSE N'OTHER' END) AS StoreTypeCode,    -- 類別(WIN/STORE_C, WIN=WIN贏錢, STORE_C=存C)
		IIF(@pAppType = 'MACAU', e.wCashChip * tcr.wFxRate, e.wCashChip) AS CashChip,    -- 提取金額
		IIF(@pAppType = 'MACAU', ISNULL(e.wGrpTotAmt_Cash,0) * tcr.wFxRate, ISNULL(e.wGrpTotAmt_Cash,0)) AS Balance,	      -- 結餘
		comp.wCName AS CompCName,		      -- 公司
		u.wCName AS UpdByCName,	              -- 經手人
		e.wRemark AS Remark                   -- 備註
	FROM RollsMary.dbo.eChipTran e WITH (NOLOCK)
	INNER JOIN @sCompList scl ON scl.wCompNo = e.wCompNo
	INNER JOIN #tmpCurrRate tcr ON tcr.wCurrCode = e.wCurrCode
	INNER JOIN RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = e.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCompany comp WITH (NOLOCK) ON comp.wCompNo = e.wCompNo 
	LEFT JOIN RollsMary.dbo.mUsr u WITH (NOLOCK) ON u.RowID = e.wUpdBy 
	LEFT JOIN  RollsMary.dbo.mCustomer cust WITH (NOLOCK)  ON cust.RowID = e.wCustomerRid
	WHERE e.wAgentCodeIn = @sAgentCodeIn 
		AND (e.wCurrCode = @pCurrCode OR @pAppType = 'MACAU')
		AND e.wType = @pChipType 
		AND e.wIsInternal = 'N' --隻需要顯示非內部轉賬的
	ORDER BY e.wCurDateTime DESC 

	IF (@pAppType = 'MACAU')
	BEGIN
		--insert agent
		INSERT INTO @sRtnLst (
			JsonType ,
			AgentCodeIn ,
			AgentCName ,
			TotalBalance,  
			CurDateTime,
			TranType  ,
			CustCName  ,
			StoreType  ,
			CashChipAmt,
			Balance    ,
			CompCName  ,
			UpdByCName ,
			Remark      	
		)
		SELECT  'TOTAL', 
				 ma.wAgentCodeIn, 
				 ma.wCName,
				 SUM(IIF(@pChipType = 'B',mab.wStoreCashChip, mab.wStoreChip) * tcr.wFxRate), -- 存款結餘
				 NULL,        -- 日期
				 NULL,        -- 交易類型
				 NULL,        -- 存款人
				 NULL,        -- 類別
				 0,        -- 提取金額
				 0,        -- 結賒
				 NULL,        -- 公司
				 NULL,        -- 經手人
				 NULL         -- 備註
		FROM Rollsmary.dbo.mAgentBal mab 
		INNER JOIN @sCompList scl ON scl.wCompNo = mab.wCompNo
		INNER JOIN #tmpCurrRate tcr ON tcr.wCurrCode = mab.wCurrCode
		INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE mab.wAgentCodeIn = @sAgentCodeIn 
		GROUP BY ma.wAgentCodeIn, ma.wCName
	END
	ELSE IF (@pAppType = 'INTERNATIONAL')
	BEGIN
		--insert agent
		INSERT INTO @sRtnLst (
			JsonType ,
			AgentCodeIn ,
			AgentCName ,
			TotalBalance,  
			CurDateTime,
			TranType  ,
			CustCName  ,
			StoreType  ,
			CashChipAmt,
			Balance    ,
			CompCName  ,
			UpdByCName ,
			Remark      	
		)
		SELECT  'TOTAL', 
				 ma.wAgentCodeIn, 
				 ma.wCName,
				 SUM(IIF(@pChipType = 'B',mab.wStoreCashChip, mab.wStoreChip)), -- 存款結餘
				 NULL,        -- 日期
				 NULL,        -- 交易類型
				 NULL,        -- 存款人
				 NULL,        -- 類別
				 0,        -- 提取金額
				 0,        -- 結賒
				 NULL,        -- 公司
				 NULL,        -- 經手人
				 NULL         -- 備註
		FROM Rollsmary.dbo.mAgentBal mab 
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mab.wCompNo
		INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE mab.wAgentCodeIn = @sAgentCodeIn AND
				mab.wCurrCode = @pCurrCode
		GROUP BY ma.wAgentCodeIn, ma.wCName
	END

	SELECT * FROM @sRtnLst

END





GO
