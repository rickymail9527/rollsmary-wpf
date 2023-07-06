SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentChipTranDtl]
(	
	/*
	API>SUNV2  18.1.1 Get Agent Chip Tran Dtl 存款結賒Details (參考 [RollsMary].[apiGet].[SUN_GetAgentSavingDetail])
	-- exec apiGet.SUN_GetAgentChipTranDtl '1000010180', 'HKD'

	2019-07-03 RefCompCName改爲Remark
	2019-08-04 15:40:41 INNER Join mUsr時改爲 LEFT JOIN, 因爲當mUsr刪除時, 找不出存款記錄, 跟查數易不一致

	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode  VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sYearMth VARCHAR(6);

	SELECT @sYearMth = msp.wYear + msp.wMonth
	FROM [RollsMary].dbo.mSettlePeriod msp WITH(NOLOCK)
	WHERE msp.wCompNo = 95 AND GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF ISNULL(@sYearMth,'') = ''BEGIN
	  SET @sYearMth = CONVERT(VARCHAR(6), dbo.fnUTC8Now(),112)
	END

    ;WITH cteTran AS(
	SELECT  
	    e.RowID,
		e.wAgentCodeIn,							-- Agent
		e.wCustomerRid,							--  存款人
		e.wCurrCode,								-- Currency
		e.wTranType,
		(CASE e.wTranType
			WHEN 'CS' THEN N'存入' 
			ELSE N'提取' END) AS wAction,		-- 存/取
		(CASE e.wStoreType
			WHEN 'STORE_C' THEN 'STORE_C' 
			WHEN 'WIN'	   THEN 'WIN'
			WHEN 'STORE_C_N' THEN 'STORE_C' 
			WHEN 'WIN_N'  THEN 'WIN'
			ELSE N'OTHER' END ) AS wStoreTypeCode,	-- Store Cash/Win/Other
		(CASE e.wStoreType
			WHEN 'STORE_C' THEN N'存C' 
			WHEN 'WIN'	   THEN N'嬴錢'
			WHEN 'STORE_C_N' THEN N'存C' 
			WHEN 'WIN_N'	   THEN N'嬴錢'
			ELSE N'其他' END) AS wStoreDesc,	-- 存C/嬴錢/其他'
		e.wCashChip,							--  存取金額
		--wTotSetAmt_Cash,						--  結餘
		e.wGrpTotAmt_Cash,						--  結餘
		e.wCompNo,								-- 公司
		e.wCurDateTime ,						-- 日期時間
		e.wUpdBy,								-- 經手人
		e.wRemark								-- 備註	
	FROM [RollsMary].dbo.eChipTran e WITH (NOLOCK)	
	WHERE e.wAgentCodeIn = @pAgentCodeIn AND e.wCurrCode = @pCurrCode
	    AND  e.wType='B'
		AND e.wIsInternal ='N'
		AND CONVERT(VARCHAR(6), e.wCurDateTime, 112) <= @sYearMth
	)
	SELECT 
	    c.RowID,
		c.wAgentCodeIn,	
		m.wCName AS AgentCName,  
	    c.wTranType AS TranType,
		c.wCurDateTime AS CurDateTime,
		c.wCustomerRid AS CustomerRid,
		(CASE WHEN ISNULL(cust.wCustCName,'')<>'' THEN cust.wCustCName ELSE m.wCName END) AS CustCName,
		c.wStoreTypeCode AS StoreTypeCode,
		c.wCashChip AS CashChip,					-- 存入金額
		c.wGrpTotAmt_Cash AS Balance,				-- 結餘
		comp.wCompNo AS CompNo,					-- 公司No.
		comp.wCName AS CompCName,		-- 公司
		c.wUpdBy AS  UpdBy,
		u.wCName AS UpdByCName,		-- 經手人
		c.wRemark AS Remark  --備註  2019-07-03
	FROM 
		cteTran c
	INNER JOIN 
		[RollsMary].dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn=c.wAgentCodeIn
	INNER JOIN 
		[RollsMary].dbo.mCompany comp WITH (NOLOCK) ON comp.wCompNo=c.wCompNo 
	LEFT JOIN 
		[RollsMary].dbo.mUsr u WITH (NOLOCK) ON u.RowID = c.wUpdBy --2019-08-04 15:40:41 INNER Join mUsr時改爲 LEFT JOIN, 因爲當mUsr刪除時, 找不出存款記錄, 跟查數易不一致
	LEFT JOIN 
		[RollsMary].dbo.mCustomer cust WITH (NOLOCK) ON cust.RowID= c.wCustomerRid
	ORDER BY c.wCurDateTime

END
GO
