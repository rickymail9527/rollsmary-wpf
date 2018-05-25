/*
已派月息報表
	exec [spq].[GetRptMonthlyInterest] 0,'','','2015-06-01','2015-06-30',null,null,'macau',''
	exec [spq].[GetRptMonthlyInterest] 0,'','',null,null,'2014-01-09','2014-01-16','macau',''

	exec [spq].[GetRptMonthlyInterest] 0,'','','2014-01-09','2014-02-25',null,null,'macau',''
	exec [spq].[GetRptMonthlyInterest] 0,'1000010180','','2014-01-09','2014-02-25',null,null,'macau',''

	exec [spq].[GetRptMonthlyInterest] 21,'1000010546','V','2013-12-09','2014-02-25',null,null,'macau',''
	exec [spq].[GetRptMonthlyInterest] 0,'','V','2014-01-09','2014-02-25',null,null,'macau',''

	exec [spq].[GetRptMonthlyInterest] 0,'','ZA','2014-01-09','2014-02-25',null,null,'macau',''
*/
CREATE PROCEDURE [spq].[GetRptMonthlyInterest] 
(

@pCompNo		AS INT, 
@pCageCodeIn	AS varchar(14),
@pAgentCodeIn 	AS varchar(14), 
@pLineGrp 		AS nvarchar(10),
@pFIntDate		AS DATETIME, 
@pTIntDate		AS DATETIME,
@pFUpdtDate		AS DateTime,
@pTUpdtDate		AS DateTime, 
@pLocaton		AS VARCHAR(50),
@pLocationGrp 	AS varchar(15)
)
AS
BEGIN

declare @sFDate as varchar(6),		
		@sDefaultMainCompNo as INT,
		@sDefaultMainCageCodeIn as varchar(14)


	SET NOCOUNT ON	
	--
	IF @pCompNo=0 BEGIN
		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	END
	ELSE BEGIN
			SET @sDefaultMainCompNo=@pCompNo
	END

	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

	IF (@pFIntDate is null and @pTIntDate is null) BEGIN
			SELECT @sFDate=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn
			And Convert(DATE, @pFUpdtDate) between wStartDate And wEndDate 
		END
	ELSE BEGIN		
			SELECT @sFDate=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn
			 And Convert(DATE, @pFIntDate) between wStartDate And wEndDate 
		END
			
	SELECT 	
		--ma.wLineGrp,
		--mcgwolg.*,
		--mcgwlg.*,
		mc.wCName As wCompCName, 
		cg.wCName As wCageCName,
		ma.wAgentCode_Display,
		ma.wCName as wAgentCName,
		mcust.wCustCName,
		em.wRefNo,
		em.wDepositDateTime,
		em.wInterestDate, 
		em.wCapitalAmount as wCapitalAmount,
		em.wRate, 
		em.wInterestAmount as wInterestAmount,
		em.wChargePenalty as wChargePenalty,
		em.wConfrimInterestAmount as wConfrimInterestAmount,
		em.wConfrimPenalty as wConfrimPenalty,
		wTtlRolling = ISNULL(em.wTtlRolling,0),
		wTtlCapitalAmount = ISNULL(em.wTtlCapitalAmount,0),
		wPoint = ISNULL(em.wConfrimPoint,0),
		em.wYearMth,
		em.wRemark,
		em.wUpdDt,
		em.wStatus,
		--'T' as wStatus,
		mu.wCName as wUpdCName,
		mu.wUsrId,
		em.wCurrCode

	FROM eMonthlyInterest AS em
	left JOIN 
		mAgent AS ma ON em.wAgentCodeIn = ma.wAgentCodeIn 	
	left JOIN
		mCustomer AS mcust ON mcust.RowID = em.wCustomerRid	
	left join
		eCapitalTran as ect on ect.RowID = em.wCapitalTranRid
	left JOIN
		mCompany AS mc ON mc.wCompNo = ect.wCompNo
	left JOIn
		mCage as cg ON cg.wCageCodeIn = ect.wCageCodeIn
	inner join
		mCompanyLineGrp as mcgwlg on mcgwlg.wCompNo = ect.wCompNo		
			AND mcgwlg.wCageCodeIn = ect.wCageCodeIn
	inner join
		mCompanyLineGrp as mcgwolg on mcgwolg.wCompNo = ect.wCompNo and mcgwolg.wLineGrp=''	
		AND mcgwolg.wCageCodeIn = ect.wCageCodeIn
		
	LEFT join
		mUsr as mu on mu.Rowid = em.wUpdBy
	where 
		(@pCompNo = 0 or ect.wCompNo = @pCompNo)
	and
		(@pCageCodeIn = '' or ect.wCageCodeIn = @pCageCodeIn)
	and
		(@pAgentCodeIn='' or em.wAgentCodeIn = @pAgentCodeIn)	
	and 
		((@pFIntDate is null and @pTIntDate is null) OR (@pFIntDate <= em.wInterestDate and em.wInterestDate <= @pTIntDate))
	and 	
		((@pFUpdtDate is null and @pTUpdtDate is null) OR (@pFUpdtDate <= em.wUpdDt and em.wUpdDt <= @pTUpdtDate))
	and
		(em.wStatus = 'S' OR em.wStatus='T')		
	and 
		(mcgwlg.wEffectYearMth <= @sFDate and (mcgwlg.wExpireYearMth = '' OR mcgwlg.wExpireYearMth >= @sFDate))
	and 
		(mcgwolg.wEffectYearMth <= @sFDate and (mcgwolg.wExpireYearMth = '' OR mcgwolg.wExpireYearMth >= @sFDate))
	and 			
		(
			(@pLineGrp ='' 
					and 
						ISNULL(mcgwlg.wCounterExcludeLineGrp, '') not like '%'+ ISNULL(ma.wLineGrp, 'X') +'%'
					and 
						ISNULL(mcgwlg.wCounterExcludeLineGrp, '') not like '%'+ ISNULL(ma.wViewGrp, 'X') +'%' 						
					and 
						mcgwlg.wLineGrp='')
				or
					(@pLineGrp !=''
					and 
						(ISNULL(mcgwolg.wCounterExcludeLineGrp, '') like '%' + ISNULL(ma.wLineGrp, 'X') +'%'
							Or ISNULL(mcgwolg.wCounterExcludeLineGrp, '') like '%' + ISNULL(ma.wViewGrp, 'X') +'%')
					and 
						mcgwlg.wLineGrp=@pLineGrp)
						--Compare two joining and exlude each other line group	
		)
	and
		mc.wLocation =@pLocaton
	and 
		(@pLocationGrp ='' or mc.wLocationGrp = @pLocationGrp)
	order by em.wStatus,ma.wSort1,ma.wSort2,ma.wSort3,em.wInterestDate
				
END