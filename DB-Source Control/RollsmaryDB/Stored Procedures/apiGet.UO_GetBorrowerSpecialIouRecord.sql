SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetBorrowerSpecialIouRecord]
(   
	/*    select * from eSpecialIOUTran
		營運_2, 03_oversea_2
		exec apiGet.UO_GetBorrowerSpecialIouRecord '1000011874','FS000011', 0, 'F', '',''
		exec apiGet.UO_GetBorrowerSpecialIouRecord '7000012858','YS000052', 0, 'Y', '',''
	*/
	-- 
	@pAgentCodeIn varchar(14),
	@pRefNo varchar(15),
	@pCompNo as int,
	@pType as varchar(10),
	@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	 --dtml	
	 declare @sRtnLst as TABLE
	 (
		RowID		bigint not null,	
		wCompNo		int,
		wCompName	nvarchar(30),	
		wAgentName	nvarchar(30),
		wAgentCode	nvarchar(30),
		wAgentCodeIn varchar(14),	
		wOrgDate	 datetime2(7),
		wTranType	  varchar(5),
		wIOUType	varchar(10),
		wSiteName	nvarchar(50),
		wBetLocation  nvarchar(50),	
		wRefNo	varchar(50),
		wBorrower	nvarchar(100),
		wAmount		NUMERIC(18,4),
		wTotSetAmt	 NUMERIC(18,4),
		wOutStandingAmount  NUMERIC(18,4),	 
		wCreditDay	int,
		wDaysPassed	int,
		wRemark	 nvarchar(500),
		wPenaltyAmt	NUMERIC(18,4) DEFAULT 0,
		wUpDBy	bigint,
		wUpDByCName	nvarchar(100)
	)
	select * from @sRtnLst 
	return
	*/
	print @pAgentCodeIn
	print @pCompNo
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	--create Table #BorrowerIouTable
	declare @BorrowerIouTable Table
	(
		RowID	BIGINT,
		wCompNo int,
		wCompName nvarchar(20),
		wAgentName nvarchar(100),
		wAgentCode nvarchar(100),
		wAgentCodeIn varchar(14),
		wOrgDate datetime,
		wTranType varchar(5),
		wIOUType varchar(10),
		wSiteName nvarchar(50),
		wBetLocation nvarchar(50),
		wRefNo  varchar(50),
		wBorrower nvarchar(100),
		wAmount NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),
		wOutStandingAmount NUMERIC(18,4),
		wCreditDay int,
		wDaysPassed int,
		wRemark nvarchar(500),
		wPenaltyAmt NUMERIC(18,4) DEFAULT 0,
		wUpDBy  bigint,
		wUpDByCName nvarchar(100)
	)

	--create Table #OutStandingIouTable
	declare  @OutStandingIouTable  Table
	(
		wRefNo  nvarchar(150),
		wAgentCodeIn varchar(14),
		wOutStandingAmount NUMERIC(18,4)
	)
	
	-----------------------------------------------------------------------------------------------------------------------------
	--- Get IOU Record
	Insert into @BorrowerIouTable(RowID, wCompNo, wCompName, wAgentCodein, wAgentName, wAgentCode, wOrgDate, wTranType, wIOUType, wSiteName,
								  wBetLocation, wRefNo, wBorrower, wAmount, wTotSetAmt, wCreditDay, wRemark, wUpDBy, wUpDByCName)
	select e.rowid, e.wCompNo, m.wCName, e.wAgentCodein, a.wCName, a.wAgentCode,ISNULL( e.wCheckOutDateTime,e.wCurDateTime), e.wTranType, left(e.wIOUType,2), lk.wTitle as wSiteName,
		   e.wBetLocation, e.wRefNo, isnull(mc.wCustCName,'') as wBorrower, 
		   case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then e.wAmountHKD else e.wAmount end, 
		   case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then e.wTotSetAmtHKD else e.wTotSetAmt end, 
		   e.wCreditDay, e.wRemark, e.wUpDBy, u.wCName   
	from
		eSpecialIOUTran e  with (nolock)
	Left Join	
		mCompany m  with (nolock) on e.wCompNo = m.wCompNo
	Left Join
		mlookup lk  with (nolock) ON lk.wType ='IOUSITE' And lk.wCode=wSite
	Inner Join 
		mAgent a  with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
	Left Join 
		mUsr  u  with (nolock) on u.RowID = e.wUpdBy
 	Left Join
		mCustomer mc  with (nolock) on e.wCustomerRid=mc.RowID	 
	Where 
	    e.wAgentCodeIn = @pAgentCodeIn and (@pCompNo = 0 OR e.wCompNo = @pCompNo) and e.wRefNo = @pRefNo and e.wStatus = 'O' 
		And right(e.wTranType,1) = 'O' And e.wType = @pType
        AND e.wCheckOutDateTime IS NOT NULL
		And (e.wCurrCode = @pCurrCode or @pCurrCode = '')
		And (m.wLocationGrp = @pLocationGrp or @pLocationGrp = '')

	-----------------------------------------------------------------------------------------------------------------------------
	--- Get IOU Outstanding Amount
	Insert into @OutStandingIouTable (wRefNo, wAgentCodeIn, wOutStandingAmount)
		Select wRefNo, wAgentCodeIn, sum(isnull(wAmount,0) - isnull(wTotSetAmt,0)) as amount 
			From @BorrowerIouTable 
			Group by wRefNo,wAgentCodeIn
	 
	-----------------------------------------------------------------------------------------------------------------------------
	--- Update outstanding amount
	Update a 
		Set a.wOutStandingAmount = o.wOutStandingAmount, a.wDaysPassed = datediff(day,a.wOrgDate,getdate()) +1
	From @BorrowerIouTable a 
	inner join @OutStandingIouTable o on a.wAgentCodein = o.wAgentCodein and a.wRefNo = o.wRefNo
              
	-- UPDATE PENALTY Amount
		--Update a set wPenaltyAmt = iouP.wPenaltyAmt
		-- From @BorrowerIouTable a
		--Inner Join
		--	(SELECT wIOURid, SUM(wCurPenalty - wTotSettleAmt) AS wPenaltyAmt FROM eIOUPenalty GROUP BY wIOURid) AS iouP ON a.rowid = iouP.wIOURid
	--------------------------------------------------------------------
	Select * from @BorrowerIouTable
END





GO
GRANT EXECUTE ON  [apiGet].[UO_GetBorrowerSpecialIouRecord] TO [ITUserSU]
GO
