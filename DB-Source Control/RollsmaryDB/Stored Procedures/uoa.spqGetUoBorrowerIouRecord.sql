SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoBorrowerIouRecord]
(   --account_A4
	-- exec uoa.spqGetUoBorrowerIouRecord '1000010180','A43130', '10'
	@pAgentCodeIn varchar(14),
	@pRefNo varchar(15),
	@pCompNo as int,
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)

	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    ;WITH ctePenalty AS (
    	SELECT 
        	wIOURid, 
            SUM(
			case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
				wCurPenaltyHKD - wTotSettleAmtHKD
			else
				wCurPenalty - wTotSettleAmt
			end) AS wPenaltyAmt 
        FROM 
        	eIOUPenalty p
        WHERE
        	p.wRefNo = @pRefNo
        AND
        	p.wStatus = 'O'
        AND
        	p.wDisable_Current = 0
        AND
        	p.wDisable_Permanent = 0
		AND
			(p.wCurrCode = @pCurrCode or @pCurrCode = '')
        GROUP BY 
        	wIOURid
    )
	SELECT 
    	e.RowID, e.wCompNo, wCompName = m.wCName, e.wAgentCodein, 
        wAgentName = a.wCName, a.wAgentCode, e.wCurDateTime, e.wTranType,
        wIOUType = left(e.wIOUType,2), e.wRefNo, wBorrower = isnull(mc.wCustCName,''),
        case when (@pCurrCode = '' or @pCurrCode = 'HKD') then e.wAmountHKD else e.wAmount end AS wAmount, 
		case when (@pCurrCode = '' or @pCurrCode = 'HKD') then e.wTotSetAmtHKD else e.wTotSetAmt end AS wTotSetAmt, 
		wOutStandingAmount = (case when (@pCurrCode = '' or @pCurrCode = 'HKD') then e.wAmountHKD - e.wTotSetAmtHKD else e.wAmount - e.wTotSetAmt end), 
		e.wCurrCode, e.wFxRate,
        wDaysPassed = DATEDIFF(DAY, e.wOrgDate, GETDATE()) + 1, wPenaltyAmt = ISNULL(p.wPenaltyAmt, 0),
        e.wOrgDate, e.wCreditDay, e.wRemark, e.wUpDBy, wUpDByCName = u.wCName   
	from 
		eIOUTran e
	inner join
		mCompany m on e.wCompNo = m.wCompNo
	inner join   
		mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
    LEFT JOIN
    	ctePenalty p ON e.RowID = p.wIOURid
	left join  
		mUsr  u on u.RowID = e.wUpdBy
 	LEFT JOIN 
		mCustomer mc on e.wCustomerRid=mc.RowID	 
	where 
		e.wAgentCodeIn = @pAgentCodeIn 
    and 
    	e.wCompNo = @pCompNo and e.wRefNo = @pRefNo 
    and
    	e.wStatus = 'O' 
	and 
    	right(e.wTranType,1) = 'O' 
	and
		(e.wCurrCode = @pCurrCode or @pCurrCode = '')

/*
	 create Table #BorrowerIouTable
	  --declare @BorrowerIouTable Table
	 (
     	RowID	BIGINT,
	    wCompNo int,
		wCompName nvarchar(20),
		wAgentName nvarchar(100),
		wAgentCode nvarchar(100),
		wAgentCodeIn varchar(14),
		wOrgDate datetime,
		wTranType varchar(5),
		wIOUType nvarchar(10),
	    wRefNo  nvarchar(150),
		wBorrower nvarchar(100),
		wAmount NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),
		wOutStandingAmount NUMERIC(18,4),
		wCreditDay int,
		wDaysPassed int,
		wRemark nvarchar(500),
        wPenaltyAmt			NUMERIC(18,4) DEFAULT 0,
		wUpDBy  bigint,
		wUpDByCName nvarchar(100)
	  )

	  create Table #OutStandingIouTable
	  --declare  @OutStandingIouTable  Table
	  (
	      wRefNo  nvarchar(150),
	      wAgentCodeIn varchar(14),
		  wOutStandingAmount NUMERIC(18,4)
	  )

	
	
	   insert into #BorrowerIouTable(RowID, wCompNo,wCompName,wAgentCodein,wAgentName,wAgentCode,wOrgDate,wTranType,wIOUType,wRefNo,wBorrower,wAmount,wTotSetAmt,wCreditDay,wRemark,wUpDBy,wUpDByCName)
	   select e.rowid,
       e.wCompNo,m.wCName,e.wAgentCodein,a.wCName,a.wAgentCode,e.wCurDateTime,e.wTranType,left(e.wIOUType,2),e.wRefNo,isnull(mc.wCustCName,'') as wBorrower,e.wAmount,e.wTotSetAmt,e.wCreditDay,e.wRemark,e.wUpDBy,u.wCName   
	     from 
			     eIOUTran e
   left join
                 mCompany m
		   on  
		         e.wCompNo = m.wCompNo
   inner join   mAgent a
		   on 
		         a.wAgentCodeIn = e.wAgentCodeIn
	left join  
	             mUsr  u 
		   on 
		         u.RowID = e.wUpdBy
 	LEFT JOIN 
		mCustomer mc on e.wCustomerRid=mc.RowID	 
		 where 
			     e.wAgentCodeIn = @pAgentCodeIn and e.wCompNo = @pCompNo and e.wRefNo = @pRefNo and e.wStatus = 'O' 
				 and right(e.wTranType,1) = 'O' 
	 
	   
	  --select * from @BorrowerIouTable


	  insert into #OutStandingIouTable (wRefNo,wAgentCodeIn,wOutStandingAmount)
		select wRefNo,wAgentCodeIn,sum(isnull(wAmount,0) - isnull(wTotSetAmt,0)) as amount from #BorrowerIouTable group by wRefNo,wAgentCodeIn
	

		
	   --select * from @OutStandingIouTable
	  

	   update a 
	      set a.wOutStandingAmount = o.wOutStandingAmount, a.wDaysPassed = datediff(day,a.wOrgDate,getdate()) +1
		 from #BorrowerIouTable a 
   inner join 
              #OutStandingIouTable o
		   on 
		      a.wAgentCodein = o.wAgentCodein and a.wRefNo = o.wRefNo
              
	-- UPDATE PENALTY Amount
	UPDATE
    	a
    SET
    	wPenaltyAmt = iouP.wPenaltyAmt
    FROM
    	#BorrowerIouTable a
	INNER JOIN
		(SELECT wIOURid, SUM(wCurPenalty - wTotSettleAmt) AS wPenaltyAmt FROM eIOUPenalty GROUP BY wIOURid) AS iouP ON a.rowid = iouP.wIOURid
	--------------------------------------------------------------------

	select * 
	  from #BorrowerIouTable


    --   insert into #tempIOUTable(wRefNo,wAgentCodein,wType,wOutStandingAmount)
	   --select wRefNo,wAgentCodeIn,right(wTranType,1),isnull((case when (right(wTranType,1) = 'O') then sum(wAmount) else sum(wAmount) * -1 end),0 ) as amount from eIOUTran
	   --where wCompNo = 10
	   --group by  wRefNo,wAgentCodeIn,wTranType 
	   --order by wRefNo
*/	   
	
END



GO
