SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec [dbo].[spqGetRptMonthlyInterest] 0,'','','2014-01-09','2014-10-16',null,null,'macau',''
	exec [dbo].[spqGetRptMonthlyInterest] 0,'','',null,null,'2014-01-09','2014-01-16'

	exec [dbo].[spqGetRptMonthlyInterest] 0,'','','2014-01-09','2014-02-25'
	exec [dbo].[spqGetRptMonthlyInterest] 0,'1000010180','','2014-01-09','2014-02-25'

	exec [dbo].[spqGetRptMonthlyInterest] 21,'1000010546','V','2013-12-09','2014-02-25'
	exec [dbo].[spqGetRptMonthlyInterest] 0,'','V','2014-01-09','2014-02-25'

	exec [dbo].[spqGetRptMonthlyInterest] 0,'','ZA','2014-01-09','2014-02-25',null,null,'macau',''
*/
CREATE PROCEDURE [dbo].[spqGetRptMonthlyInterest] 
(

@pCompNo		AS INT, 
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
		@sDefaultMainCompNo as INT


	SET NOCOUNT ON	
	--
	IF @pCompNo=0 BEGIN
		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	END
	ELSE BEGIN
			SET @sDefaultMainCompNo=@pCompNo
	END

	IF (@pFIntDate is null and @pTIntDate is null) BEGIN
			SELECT @sFDate=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo And Convert(DATE, @pFUpdtDate) between wStartDate And wEndDate 
		END
	ELSE BEGIN		
			SELECT @sFDate=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo And Convert(DATE, @pFIntDate) between wStartDate And wEndDate 
		END
			
	SELECT 	
		--ma.wLineGrp,
		--mcgwolg.*,
		--mcgwlg.*,
		mc.wCName As wCompCName, 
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
	inner join
		mCompanyLineGrp as mcgwlg on mcgwlg.wCompNo = ect.wCompNo		
	inner join
		mCompanyLineGrp as mcgwolg on mcgwolg.wCompNo = ect.wCompNo and mcgwolg.wLineGrp=''	
		
	LEFT join
		mUsr as mu on mu.Rowid = em.wUpdBy
	where 
		(@pCompNo = 0 or ect.wCompNo = @pCompNo)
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




GO
