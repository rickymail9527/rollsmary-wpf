SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode] (
	-- exec spq.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode '1000010180','Y', 'HKD'
	-- exec spq.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode '1000010180','N', 'PHP'	
	@pAgentCodeIn VARCHAR(18),
	@pIsUpAgent varchar(1) = 'N',
	@pCurrCode varchar(3)=''
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	--	For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wCompName		NVARCHAR(60)
	--	,wCageCName		NVARCHAR(60)
	--	,wRefNo			VARCHAR(15)
	--	,wAgentCode		NVARCHAR(40)
	--	,wHoldYearMth   VARCHAR(6)
	--	,wAgentCName	NVARCHAR(60)
	--	,wCurDateTime	DATETIME2
	--	,wBorrower		NVARCHAR(60)
	--	,wCurrCode		VARCHAR(3)
	--	,wAmount		NUMERIC(18,4)
	--	,wOutstanding	NUMERIC(18,4)
	--	,wMType			VARCHAR(5)
	--	,wRollSource	VARCHAR(15)
	--	,wIOUType		VARCHAR(5)
	--	,wCreditDay		INT
	--	,wDaysPassed	INT
	--	,wRemark		NVARCHAR(3000)
	--	,wUpdBy			NVARCHAR(60)

	--)
	
	--SELECT * FROM @ResultData
	--RETURN
	

	CREATE TABLE #RtnData
	(
		wCompName		NVARCHAR(60)
		,wCageCName		NVARCHAR(60)
		,wRefNo			VARCHAR(15)
		,wAgentCode		NVARCHAR(40)
		,wHoldYearMth	VARCHAR(6)
		,wAgentCName	NVARCHAR(60)
		,wCurDateTime	DATETIME2
		,wBorrower		NVARCHAR(60)
		,wCurrCode		VARCHAR(3)
		,wAmount		NUMERIC(18,4)
		,wOutstanding	NUMERIC(18,4)
		,wMType			VARCHAR(5)
		,wRollSource	VARCHAR(15)
		,wIOUType		VARCHAR(5)
		,wCreditDay		INT
		,wDaysPassed	INT
		,wRemark		NVARCHAR(3000)
		,wUpdBy			NVARCHAR(60)
		,wRefRID		BIGINT default(0)		
	)
	
	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)		
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC)

	--Get Agent 
	if @pIsUpAgent='Y'
	begin
		INSERT INTO #tmpAgentLvl (wAgentCodeIn ,wUpLvlAgentCodeIn)
			SELECT 
				lv.wAgentCodeIn, ag.wUpLvlAgentCodeIn
			FROM 
				dbo.mAgentLevel lv
			INNER JOIN 
				dbo.mAgent ag ON lv.wAgentCodeIn = ag.wAgentCodeIn
			WHERE 
				lv.wLvlAgentCodeIn = @pAgentCodeIn 	
				AND lv.wExpireYearMth = ''
	end
	else
	begin
		INSERT INTO #tmpAgentLvl (wAgentCodeIn ,wUpLvlAgentCodeIn)
			SELECT 
				@pAgentCodeIn, @pAgentCodeIn
	end
	
	insert into #RtnData (wCompName, wCageCName, wRefNo,wAgentCode, wAgentCName, wCurDateTime, wBorrower, wCurrCode, wAmount, wOutstanding,
						wMType, wRollSource, wIOUType, wCreditDay, wDaysPassed, wRemark, wUpdBy, wRefRID)
	Select 
		c.wCName as wCompName
		,cg.wCName
		,agiou.wRefNo
		,ag.wAgentCode
		,ag.wCName as wAgentCName
		,agiou.wCurDateTime
		,'' as wBorrower
		,agiou.wCurrCode
		,wAmount
		,wOutstanding
		,wMType
		,wRollSource
		,(CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
			WHEN agiou.wMType = 'Y' THEN 'YIOU'
			ELSE agiou.wMType END )
				AS wIOUType
		,wCreditDay
		,DATEDIFF(DAY,ISNULL(wCheckOutDateTime,dbo.fnUTC8Now()),dbo.fnUTC8Now()) + 1 AS wDaysPassed
		,'' as wRemark
		,0 as wUpdBy
		,wRefRID
	from 
		dbo.mAgentIOU agiou with (nolock)
	inner join 
		#tmpAgentLvl lv on lv.wAgentCodeIn=agiou.wAgentCodeIn
	inner join 
		dbo.mAgent ag with (nolock) on ag.wAgentCodeIn =agiou.wAgentCodeIn	
	inner join
		dbo.mCompany c with (nolock) on c.wCompNo=agiou.wCompNo
	inner join
		dbo.mCage cg with (nolock) on cg.wCageCodeIn = agiou.wCageCodeIn
	where 
		agiou.wOutstanding <>0
		and (isnull(@pCurrCode,'')='' or agiou.wCurrCode=@pCurrCode)
		and (@pIsUpAgent='Y' or (@pIsUpAgent='N' and agiou.wMType !='CH') )

	-- Update related IOU Info
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid, eit.wHoldYearMth FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid, vit.wHoldYearMth FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	)
	update r set
		r.wBorrower=ISNULL(mc.wCustCName,''),
		r.wRemark=isnull(iou.wRemark,''),
		r.wHoldYearMth = iou.wHoldYearMth,
		r.wUpdBy =u.wCName
	from 
		#RtnData r
	inner join
		cteAllIOUTran iou on iou.RowID=r.wRefRID
	inner join 
		dbo.mUsr u on u.RowID=iou.wUpdBy
	left Join 
		mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
	where 
		r.wMType in ('IOU','CH')

	-- Update related Special IOU Info.
	;WITH cteAllSpecialIOUTran AS (
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM dbo.eSpecialIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM arch.vwSpecialIOUTran AS vit WITH ( NOLOCK )
	)
	update r set
		r.wBorrower=ISNULL(mc.wCustCName,''),
		r.wRemark=isnull(iou.wRemark,''),
		r.wUpdBy =u.wCName
	from 
		#RtnData r
	inner join
		cteAllSpecialIOUTran iou with (nolock) on iou.RowID=r.wRefRID
	left Join 
		mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
	inner join 
		dbo.mUsr u on u.RowID=iou.wUpdBy
	where 
		r.wMType in ('Y', 'F')



	--Return Data
	Select 
		wCompName
		,wCageCName
		,wRefNo		
		,wAgentCode
		,ISNULL(wHoldYearMth, '') AS wHoldYearMth
		,wAgentCName
		,wCurDateTime
		,wBorrower	
		,wCurrCode	
		,wAmount	
		,wOutstanding
		,wMType		
		,wRollSource	
		,wIOUType		
		,wCreditDay		
		,wDaysPassed	
		,wRemark		
		,wUpdBy			
	from 
		#RtnData
	
	IF object_id('tempdb..#RtnData') IS NOT NULL
		DROP TABLE #RtnData
	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl
	IF object_id('tempdb..#ResultData_UpLvl_Dtl') IS NOT NULL
		DROP TABLE #ResultData_UpLvl_Dtl

END
GO
