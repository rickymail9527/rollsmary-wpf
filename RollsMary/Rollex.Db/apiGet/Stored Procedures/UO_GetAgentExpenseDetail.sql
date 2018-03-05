
CREATE PROCEDURE  [apiGet].[UO_GetAgentExpenseDetail]
(	
	/*
	Uo Apps 2015, 
	1.6   Get Agent Expense Detail (戶口消費明細)
	-- exec apiGet.UO_GetAgentExpenseDetail '1000010180', 'HKD', '201510'
	-- exec apiGet.UO_GetAgentExpenseDetail '1000010180', '', '201509'
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)='',
	@pYearMth	varchar(6)=''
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
	--	wCageCodeIn_TT  VARCHAR(50),    --	wCageCodeIn translate type
	--	wCageCodeIn     VARCHAR(14),    --  CageCodeIn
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
	--	wBonusPtType    INT             --  0 for 扣減共通積分, 1 for 扣減永利積分
	--);
	--select * from @sRtnLst
	--return
	

	declare @sYearMth varchar(6)
	declare @sStartDate datetime
	declare	@sEndDate	datetime

	If @pYearMth !=''	
		-- User Assigned YYYYMM
		Set @sYearMth = @pYearMth
	else
		-- Get Current Date of Shift
		Set @sYearMth = CONVERT(varchar(6), Getdate(),112)
	

	

	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201510'
	--END

	;with cteTran as(
		select 
			e.wAgentCodeIn,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurDateTime,
			e.wCustName,
			e.wVoucherNo,
			e.wCurCode as wCurrCode,
			e.wAmount,
			e.wExpTypeCode,
			e.wShopName					 		
		from 
			eExpTran e with (nolock) 
		inner join 
			mSettlePeriod m with (nolock) on m.wPeriodCodeIn=e.wPeriodCodeIn
		where 
			wAgentCodeIn = @pAgentCodeIn		
			and (wCurCode=@pCurrCode or @pCurrCode='')
			and m.wYear+m.wMonth=@sYearMth
	)
	Select 
		c.wCurDateTime,								-- 日期時間		
		(case when isnull(c.wCustName,'')<>'' then 
					c.wCustName 
				else 
					m.wCName end) as wCustName,		--消費者
		'TT_COMPANY' as wCompNo_TT,
		comp.wCompNo,
		comp.wCName as wCompCName,					--公司
		'TT_CAGE' AS wCageCodeIn_TT,
		mc.wCageCodeIn,
		mc.wCName AS wCageCName,					--Cage
		c.wVoucherNo,								--單號 (Voucher No)
		'TT_CURRENCY' as wCurrCode_TT,
		c.wCurrCode,		
		c.wAmount,
		'TT_EXPENSE_TYPE' as wExpTypeCode_TT,
		isnull(c.wExpTypeCode,'EXPENSE_CARD') as wExpTypeCode,
		isnull(ex.wCName,N'消費卡') as wExpTypeDesc,
		c.wShopName,
		'TT_BONUS_PT_TYPE' as wBonusPtType_TT,
		comp.wDrinkGrp as wBonusPtType
	from 
		cteTran c
	inner join 
		mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn
	inner join 
		mCompany comp with (nolock) on comp.wCompNo=c.wCompNo 
	INNER JOIN
		dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = c.wCageCodeIn
	left join 
		mExpense ex with (nolock) on ex.wExpTypeCode=c.wExpTypeCode and ex.wCompNo=10 and ex.wLevel=0 and ex.wType='TYPE'	
	order by 
		c.wCurrCode, c.wCurDateTime desc
END