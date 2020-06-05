SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [test].[UO_GetAgentExpenseDetail]
(	
	/*
	Uo Apps 2015, 
	1.6   Get Agent Expense Detail (戶口消費明細)
	-- exec test.UO_GetAgentExpenseDetail '1000010180', 'HKD'
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)=''
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
		wCurDateTime	datetime2(7),			--	日期時間		
		wCustName		nvarchar(30),			--	消費者
		wCompNo			int,					--	公司No.
		wCompCName		nvarchar(30),			--	公司
		wVoucherNo		nvarchar(400),			--	單號 (Voucher No)
		wCurrCode		varchar(3),				--  交易貨幣	
		wAmount			numeric(18,4),			--	金額
		wExpTypeCode	varchar(30),			--	消費類型Code
		wExpTypeDesc	nvarchar(30),			--	消費類型
		wShopName		nvarchar(30),			--	商店名稱
		wBonusPtType	int						--  0 for 扣減共通積分, 1 for 扣減永利積分
	)
	select * from @sRtnLst
	return
	*/

	declare @sYearMth varchar(6)
	declare @sStartDate datetime
	declare	@sEndDate	datetime
	Set @sYearMth = CONVERT(varchar(6), Getdate(),112)

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYearMth = '201510'
	END

	;with cteTran as(
		select 
			e.wAgentCodeIn,
			e.wCompNo,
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
		comp.wCompNo,
		comp.wCName as wCompCName,					--公司
		c.wVoucherNo,								--單號 (Voucher No)
		c.wCurrCode,		
		c.wAmount,
		isnull(c.wExpTypeCode,'EXPENSE_CARD') as wExpTypeCode,
		isnull(ex.wCName,N'消費卡') as wExpTypeDesc,
		c.wShopName,
		comp.wDrinkGrp as wBonusPtType
	from cteTran c
	inner join 
		mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn
	inner join 
		mCompany comp with (nolock) on comp.wCompNo=c.wCompNo 
	left join 
		mExpense ex with (nolock) on ex.wExpTypeCode=c.wExpTypeCode and ex.wCompNo=10 and ex.wLevel=0 and ex.wType='TYPE'	
	order by 
		c.wCurrCode, c.wCurDateTime desc
END

GO
