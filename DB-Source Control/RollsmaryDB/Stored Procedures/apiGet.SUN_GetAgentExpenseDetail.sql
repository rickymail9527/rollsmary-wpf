SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetAgentExpenseDetail]
(	
	/*
	Uo Apps 2015, 
	1.6   Get Agent Expense Detail (戶口消費明細)
	-- exec apiGet.SUN_GetAgentExpenseDetail '1000010180', '', '201510','Exp'
	-- exec apiGet.SUN_GetAgentExpenseDetail '1000010180', '', '201509'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)='',
	@pYearMth	VARCHAR(6)='',
	@pExpType	VARCHAR(7)=''		--  exp_type: Exp,CardExp   -- API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示: 把本月消費拆開消費/卡消費顯示 20180223
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	wCurDateTime    DATETIME2(7),   --	日期時間		
	--	wCustName       NVARCHAR(30),   --	消費者
	--	wCompNo_TT      VARCHAR(50),    --  wCompNo translate type
	--	wCompNo         INT,            --	公司No.
	--	wCompCName      NVARCHAR(30),   --	公司
	--	wCageCodeIn_TT  VARCHAR(50),    --  wCageCodeIn translate type
	--	wCageCodeIn     VARCHAR(14),    --	CageCodeIn
	--	wCageCName      NVARCHAR(30),   --  Cage
	--	wVoucherNo      NVARCHAR(400),  --	單號 (Voucher No)
	--	wCurrCode_TT    VARCHAR(50),    --	wCurrCode translate type
	--	wCurrCode       VARCHAR(3),     --  交易貨幣	
	--	wAmount         NUMERIC(18, 4), --	金額
	--	wExpTypeCode_TT VARCHAR(50),    --	wExpTypeCode translate type
	--	wExpTypeCode    VARCHAR(30),    --	消費類型Code
	--	wExpTypeDesc    NVARCHAR(30),   --	消費類型
	--	wShopName       NVARCHAR(30),   --	商店名稱
	--	wBonusPtType_TT VARCHAR(50),    --	wBonusPtType translate type
	--	wBonusPtType    INT,             --  0 for 扣減共通積分, 1 for 扣減永利積分
	--	wExpType		VARCHAR(2)
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	

	declare @sYearMth varchar(6)
	declare @sStartDate datetime
	declare	@sEndDate	DATETIME
    --DECLARE @sExpType VARCHAR(2)

	If @pYearMth !=''	
		-- User Assigned YYYYMM
		Set @sYearMth = @pYearMth
	ELSE
		-- Get Current Date of Shift
		SET @sYearMth = CONVERT(VARCHAR(6), GETDATE(),112)
	
	--SET @sExpType = IIF(@pExpType = 'CardExp','UO','');
	

	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201510'
	--END

	;WITH cteTran AS(
		SELECT 
		   (CASE WHEN (e.wExpGroup = 'UO' AND e.wExpType In ('E')) THEN 'CardExp' ELSE 'Exp' END) AS wExpType,  -- 返回wExpType 20180313
			e.wAgentCodeIn,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurDateTime,
			e.wCustName,
			e.wVoucherNo,
			e.wCurCode AS wCurrCode,
			e.wAmount,
			e.wExpTypeCode,
			e.wShopName					 		
		FROM 
			eExpTran e WITH (NOLOCK) 
		INNER JOIN 
			mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn=e.wPeriodCodeIn
		WHERE 
			wAgentCodeIn = @pAgentCodeIn		
			AND (wCurCode=@pCurrCode OR @pCurrCode='')
			AND m.wYear+m.wMonth=@sYearMth
			AND ((@pExpType = 'CardExp' AND  e.wExpGroup = 'UO' AND e.wExpType = 'E') 
				  OR (@pExpType = 'Exp' AND (ISNULL(e.wExpGroup,'') <> 'UO' OR (e.wExpGroup = 'UO' AND e.wExpType = 'I')))
				  OR (ISNULL(@pExpType,'') = ''))			-- @pExpType 可選填或全部 20180312  API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示
	)
	SELECT 
		c.wCurDateTime,								-- 日期時間	
		c.wExpType,									-- 返回wExpType 20180313
		(CASE WHEN ISNULL(c.wCustName,'')<>'' THEN 
					c.wCustName 
				ELSE 
					m.wCName END) AS wCustName,		--消費者
		'TT_COMPANY' AS wCompNo_TT,
		comp.wCompNo,
		comp.wCName AS wCompCName,					--公司
		'TT_CAGE' AS wCageCodeIn_TT,
		mc.wCageCodeIn,
		mc.wCName AS wCageCName,
		c.wVoucherNo,								--單號 (Voucher No)
		'TT_CURRENCY' AS wCurrCode_TT,
		c.wCurrCode,		
		c.wAmount,
		'TT_EXPENSE_TYPE' AS wExpTypeCode_TT,
		ISNULL(c.wExpTypeCode,'EXPENSE_CARD') AS wExpTypeCode,
		ISNULL(ex.wCName,N'消費卡') AS wExpTypeDesc,
		c.wShopName,
		'TT_BONUS_PT_TYPE' AS wBonusPtType_TT,
		comp.wDrinkGrp AS wBonusPtType
	FROM 
		cteTran c
	INNER JOIN 
		mAgent m WITH (NOLOCK) ON m.wAgentCodeIn=c.wAgentCodeIn
	INNER JOIN 
		mCompany comp WITH (NOLOCK) ON comp.wCompNo=c.wCompNo 
	LEFT JOIN 
		mExpense ex WITH (NOLOCK) ON ex.wExpTypeCode=c.wExpTypeCode AND ex.wCompNo=10 AND ex.wLevel=0 AND ex.wType='TYPE'
	INNER JOIN 
		dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = c.wCageCodeIn
	ORDER BY 
		c.wCurrCode, c.wCurDateTime DESC
END







GO
