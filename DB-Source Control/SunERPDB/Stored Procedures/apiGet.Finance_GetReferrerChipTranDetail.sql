SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetReferrerChipTranDetail]
(
	/*
       Finance App
		30.4 Get Referrer Chip Tran Detail 推薦人戶口概況-存款回贈結餘明細

		EXEC [apiGet].[Finance_GetReferrerChipTranDetail]  '10000000015857',''
	    EXEC [apiGet].[Finance_GetReferrerChipTranDetail]  '1000023465','HKD'
	*/

	@pReferrerID	VARCHAR(14),
	@pCurrCode		VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    RowNum  INT IDENTITY(1,1), 
		JsonType     VARCHAR(10),        -- 'DATALIST'/'AGENT'
	    ReferrerID  VARCHAR(14),
		ReferrerCName   NVARCHAR(20),    
		TotalBalance NUMERIC(18,4) NOT NULL,     -- 存款結餘
		CurDateTime  DATETIME2(7),      -- 日期
		TranType     VARCHAR(2),        -- 交易類型(CR/CS,  CR=提取, CS=存入)
		CustCName    NVARCHAR(20) ,     -- 存款人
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
	


    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 



	--insert datalist
	INSERT INTO @sRtnLst (
		JsonType ,
	    ReferrerID ,
		ReferrerCName ,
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
	VALUES
	( 'DATALIST', '10000000015926', N'ZZ29984', 0.0000, N'2020-11-16T10:35:53.9239804', 'CS', N'abc', 'OTHER', 101.0000, 101.0000, N'澳門中央', N'ACS.IT Admin', N'存款' ), 
	( 'DATALIST', '10000000015926', N'ZZ29984', 0.0000, N'2020-11-16T10:35:53.9239804', 'CS', N'def', 'OTHER', 101.0000, 101.0000, N'澳門中央', N'ACS.IT Admin', N'存款' ), 
	( 'TOTAL', '1000000001', N'過數卡', 719514476.0000, NULL, NULL, NULL, NULL, 0.0000, 0.0000, NULL, NULL, NULL )


	SELECT * FROM @sRtnLst

END

GO
