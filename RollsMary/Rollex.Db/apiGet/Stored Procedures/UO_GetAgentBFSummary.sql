/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE  [apiGet].[UO_GetAgentBFSummary]
(	
	/*
	Uo Apps 2015, 
	1.8  Get Agent B/F Point Detail Summary  累計積分狀況明細 
	1.9  Get Agent B/F Expense Detail Summary 欠前消費明細 
	*/

	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'DRINK', '', 0, 'N', '201405'
	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'DRINK', '', 1, 'N'
	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'BFEXP', '', 0, '', '201405'
	
	@pAgentCodeIn		varchar(14),
	@pItemType			varchar(10),	
	@pCurrCode			varchar(3),
	@pDrinkGrp			int = 0, -- [0: Common, 1: Wynn]
	@pExpireType		varchar(1),		--C=Current Month, N=Not in Current Month Expiry
	@pYearMth			varchar(6)=''
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCodeIn   VARCHAR(14), -- 戶口
	--	wCompNo_TT     VARCHAR(50), -- wCompNo translate type
	--	wCompNo        INT,
	--	wCompCName     NVARCHAR(30),
	--	wCageCodeIn_TT VARCHAR(50), -- wCageCodeIn translate type
	--	wCageCodeIn    VARCHAR(14),
	--	wCageCName     NVARCHAR(30),
	--	wCurrCode_TT   VARCHAR(50), -- wCurrCode translate type
	--	wCurrCode      VARCHAR(3),  -- 貨幣
	--	wYearMth       VARCHAR(6),
	--	wBal           NUMERIC(18, 4),
	--	wExpirePeriod  VARCHAR(6),
	--	wItemType      VARCHAR(10),
	--	wDrinkGrp      INT,
	--	wExpireType    VARCHAR(1)
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;

	CREATE TABLE #sRtnLst (
		wAgentCodeIn   VARCHAR(14), -- 戶口
		wCompNo_TT     VARCHAR(50), -- wCompNo translate type
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn_TT VARCHAR(50), -- wCageCodeIn translate type
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wYearMth       VARCHAR(6),
		wCurrCode_TT   VARCHAR(50), -- wCurrCode translate type		
		wCurrCode      VARCHAR(3),  -- 貨幣		
		wBal           NUMERIC(18, 4),
		wExpirePeriod  VARCHAR(6),
		wItemType      VARCHAR(10),
		wDrinkGrp      INT,
		wExpireType    VARCHAR(1)
	);
	Declare @sYearMth varchar(6)
	-- Get Current Date of Shift
	if isnull(@pYearMth,'') =''	
		SET @sYearMth = CONVERT(varchar(6), getdate(),112)
	else
		SET @sYearMth = @pYearMth


	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--END			

	-- 本月到期積分/未到期積分
	if (@pItemType ='DRINK')
	begin
		;with cteSettle as (
			Select 
				e.RowID,
				sum(r.wAmount) as wSettleAmt
			from 
				dbo.eBFTranSettle r with (nolock)
			inner join 
				dbo.eBFTran e with (nolock) on e.RowID =r.wBFRID
			inner join 
				dbo.eBFTran s with (nolock) on s.RowID =r.wSettleRID
			inner join
				dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn =s.wPeriodCodeIn
			where
				m.wYear+m.wMonth <=@sYearMth
				and e.wAgentCodeIn=@pAgentCodeIn 
				and e.wItemGrp =@pItemType
			group by
				e.RowID
		)
	   insert into #sRtnLst (wAgentCodeIn, wCompNo, wCompCName , wCageCodeIn, wCageCName, wYearMth, wCurrCode , wBal , wExpirePeriod, wItemType, wDrinkGrp, wExpireType)
		  SELECT 
				e.wAgentCodeIn 
				,e.wCompNo
				,max(c.wCName)
				,e.wCageCodeIn
				,MAX(mc.wCName)
				,p.wYear+ p.wMonth as wYearMth
				,e.wCurrCode       
				,sum(e.wInAmt- isnull(s.wSettleAmt, 0)) 
				,wExpirePeriod
				,@pItemType
				,@pDrinkGrp			
				,@pExpireType
		  FROM eBFTran e with (nolock)
		  inner join 
				mSettlePeriod p with (nolock) on p.wPeriodCodeIn =e.wPeriodCodeIn 
		  inner join 
				mCompany c with (nolock) on c.wCompNo=e.wCompNo
		  INNER JOIN
				dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = e.wCageCodeIn
		  left join 
				cteSettle s on s.RowID=e.RowID
		  where 
				wAgentCodeIn =@pAgentCodeIn
				and p.wYear+p.wMonth <=@sYearMth
				and wItemGrp=@pItemType 
				--and wOutAmt=0 and e.wStatus='O'
				and isnull(wExpirePeriod,'') <>''
				and e.wInAmt <>0 
				and e.wOutAmt = 0
				and (e.wCurrCode =@pCurrCode or @pCurrCode='')
				and (
					  (wExpirePeriod= @sYearMth and @pExpireType ='C') or 
					  (wExpirePeriod> @sYearMth and @pExpireType ='N')
					)
				and c.wDrinkGrp =@pDrinkGrp
		  group by 
				wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth , e.wCurrCode, e.wExpirePeriod 
		  having 
				sum(e.wInAmt- isnull(s.wSettleAmt, 0))<>0
		  
	end
	 -- 欠前消費
	else if (@pItemType ='BFEXP')
	begin
		;with cteSettle as (
			Select 
				e.RowID,
				sum(r.wAmount) as wSettleAmt
			from 
				dbo.eBFTranSettle r with (nolock)
			inner join 
				dbo.eBFTran e with (nolock) on e.RowID =r.wBFRID
			inner join 
				dbo.eBFTran s with (nolock) on s.RowID =r.wSettleRID
			inner join
				dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn =s.wPeriodCodeIn
			where
				m.wYear+m.wMonth <=@sYearMth
				and e.wAgentCodeIn=@pAgentCodeIn 
				and e.wItemGrp =@pItemType
			group by
				e.RowID
		)
		insert into #sRtnLst (wAgentCodeIn, wCompNo, wCompCName, wCageCodeIn, wCageCName, wYearMth, wCurrCode , wBal, wItemType, wDrinkGrp, wExpireType)
			SELECT e.wAgentCodeIn 
				  ,e.wCompNo
				  ,max(c.wCName)
				  ,e.wCageCodeIn
				  ,MAX(mc.wCName)
				  ,p.wYear+ p.wMonth
				  ,e.wCurrCode       
				  --,sum(wInAmt-wTotSetAmt)
				  ,sum(e.wInAmt- isnull(s.wSettleAmt, 0)) 
				  ,@pItemType
				  ,@pDrinkGrp			
				  ,@pExpireType		
			FROM 
				eBFTran e with (nolock)
			inner join 
				mSettlePeriod p with (nolock) on p.wPeriodCodeIn =e.wPeriodCodeIn 
			inner join 
				mCompany c on c.wCompNo=e.wCompNo
			INNER JOIN
				dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = e.wCageCodeIn
			left join 
				cteSettle s on s.RowID=e.RowID
			where 
				wAgentCodeIn =@pAgentCodeIn
				and p.wYear+p.wMonth <=@sYearMth
				and wItemGrp= @pItemType
				--and wOutAmt=0 and e.wStatus='O'	
				and e.wInAmt <>0 
				and e.wOutAmt = 0
				and c.wDrinkGrp =@pDrinkGrp 
				and (e.wCurrCode =@pCurrCode or @pCurrCode='')
			group by 
				wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth ,e.wCurrCode, e.wExpirePeriod 
			having 
				sum(e.wInAmt- isnull(s.wSettleAmt, 0))<>0

	end
	-- Return
	Select 
		wAgentCodeIn, 'TT_COMPANY' as wCompNo_TT,wCompNo, wCompCName, 'TT_CAGE' as wCageCodeIn_TT, wCageCodeIn, wCageCName
		, wYearMth,'TT_CURRENCY' as wCurrCode_TT, wCurrCode, wBal		
		,wExpirePeriod, wItemType, wDrinkGrp, wExpireType	
	 from 
		#sRtnLst 

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END