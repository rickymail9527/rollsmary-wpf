SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [apiGet].[SUN_GetAgentSavingDetail]
(	
	/*
	Uo Apps 2015, 
	1.5   Get Agent Saving Detail (戶口存咭明細)
	-- exec apiGet.SUN_GetAgentSavingDetail '1000010180', 'AUD'
	 exec apiGet.SUN_GetAgentSavingDetail '1000010180', 'CNY', '201510'
	 exec apiGet.SUN_GetAgentSavingDetail '1000010180', 'CNY', '201410'
	 2020-02-11 只SHOW最近兩個月的記錄
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)='',
	@pYearMth  varchar(6)=''
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
	--	wDepositorCName NVARCHAR(30),
	--	wCurrCode_TT	VARCHAR(50),
	--	wCurrCode		VARCHAR(3),
	--	wActionCode_TT	VARCHAR(50),
	--	wActionCode		VARCHAR(2),
	--	wAction			NVARCHAR(10),
	--	wStoreTypeCode_TT VARCHAR(50),
	--	wStoreTypeCode	VARCHAR(10),
	--	wStoreDesc		NVARCHAR(10),
	--	wCashChip		NUMERIC(18,4) DEFAULT 0,
	--	wGrpTotAmt_Cash  NUMERIC(18,4) DEFAULT 0,
	--	wCompNo_TT		VARCHAR(50),
	--	wCompNo			INT,
	--	wCompCName		NVARCHAR(30),
	--	wCurDateTime	DATETIME2(7),	
	--	wUpdByCName		nvarchar(30),
	--	wRemark			nvarchar(1500)
	--)
	--select * from @sRtnLst
	--return
	
	declare @sCompShiftDate datetime
	declare @sMainCompNo int
	declare @sLastYearMth VARCHAR(6)

	if isnull(@pYearMth,'')=''
	begin		
		--set @pYearMth =convert(varchar (6), getdate(), 112) 
		--2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
		SELECT @pYearMth = msp.wYear + msp.wMonth
		FROM dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND getdate() BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	END

    IF ISNULL(@pYearMth,'')<>''
	BEGIN
	 SET @sLastYearMth = CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, -1, CAST(@pYearMth+'01' AS DATETIME2)) AS DATETIME2), 112)
	END 
	;with cteExcludeLineGrp AS (
		SELECT mclg.wCompNo FROM dbo.mCompanyLineGrp mclg
		INNER JOIN dbo.mAgent ma
			ON ma.wLineGrp = mclg.wLineGrp
		WHERE 
			mclg.wExpireYearMth = ''
			AND mclg.wHaveCounter = 1
			AND ma.wAgentCodeIn = @pAgentCodeIn
	), cteTran as(
	select  
		e.wAgentCodein,							-- Agent
		e.wCustomerRid,							--  存款人
		e.wCurrCode,								-- Currency
		e.wTranType as wActionCode,
		(case e.wTranType
			when 'CS' then N'存入' 
			else N'提取' end) as wAction,		-- 存/取
		(case e.wStoreType
			when 'STORE_C' then 'STORE_C' 
			when 'WIN'	   then 'WIN'
			when 'STORE_C_N' then 'STORE_C' 
			when 'WIN_N'	   then 'WIN'
			else N'OTHER' end ) as wStoreTypeCode,	-- Store Cash/Win/Other
		(case e.wStoreType
			when 'STORE_C' then N'存C' 
			when 'WIN'	   then N'嬴錢'
			when 'STORE_C_N' then N'存C' 
			when 'WIN_N'	   then N'嬴錢'
			else N'其他' end ) as wStoreDesc,	-- 存C/嬴錢/其他'
		e.wCashChip,							--  存入金額
		--wTotSetAmt_Cash,						--  結餘
		e.wGrpTotAmt_Cash,						--  結餘
		e.wCompNo,								-- 公司
		e.wCurDateTime ,						-- 日期時間
		e.wUpdBy,								-- 經手人
		e.wRemark								-- 備註	
	from 
		dbo.eChipTran e with (nolock)
	LEFT JOIN cteExcludeLineGrp cel
		ON cel.wCompNo = e.wCompNo	
	where e.wAgentCodeIn = @pAgentCodeIn
		and e.wType='B'
		and e.wIsInternal ='N'
		and convert(varchar(6), e.wCurDateTime, 112) IN (@pYearMth,@sLastYearMth)
		and (e.wCurrCode=@pCurrCode or @pCurrCode='')
		AND cel.wCompNo IS NULL
	)
	Select 
		(case when isnull(cust.wCustCName,'')<>'' then cust.wCustCName else m.wCName end) as wDepositorCName,
		'TT_CURRENCY' as wCurrCode_TT,
		c.wCurrCode,
		'TT_TRAN_TYPE' as wActionCode_TT,
		c.wActionCode,
		c.wAction,
		'TT_STORE_TYPE' as wStoreTypeCode_TT,
		c.wStoreTypeCode,
		c.wStoreDesc,
		c.wCashChip,					-- 存入金額
		c.wGrpTotAmt_Cash,				-- 結餘
		'TT_COMPANY' as wCompNo_TT,
		comp.wCompNo,					-- 公司No.
		comp.wCName as wCompCName,		-- 公司
		c.wCurDateTime,					-- 日期時間
		u.wCName as wUpdByCName,		-- 經手人
		c.wRemark						-- 備註
	from 
		cteTran c
	inner join 
		dbo.mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn
	inner join 
		dbo.mCompany comp with (nolock) on comp.wCompNo=c.wCompNo 
	inner join 
		dbo.mUsr u with (nolock) on u.RowID = c.wUpdBy
	left join 
		dbo.mCustomer cust with (nolock) on cust.RowID= c.wCustomerRid
	order by 
		c.wCurrCode, c.wCurDateTime

	--IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
	--	DROP TABLE #sRtnList
END



GO
