SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	版面:已派月息報表
	2019-09-23 16:10:40 OP#33830 報表->已派月息報表 ADD新月息wMIType  ***h***

	exec [spq].[GetRptMonthlyInterest] 0,'','','2015-06-01','2015-06-30',null,null,'macau','','N'
	exec [spq].[GetRptMonthlyInterest] 0,'','',null,null,'2014-01-09','2014-01-16','macau','','N'

	exec [spq].[GetRptMonthlyInterest] 0,'','','2014-01-09','2014-02-25',null,null,'macau','','N'
	exec [spq].[GetRptMonthlyInterest] 0,'1000010180','','2014-01-09','2014-02-25',null,null,'macau','','N'

	exec [spq].[GetRptMonthlyInterest] 21,'1000010546','V','2013-12-09','2014-02-25',null,null,'macau','','N'
	exec [spq].[GetRptMonthlyInterest] 0,'','V','2014-01-09','2014-02-25',null,null,'macau','','N'

	exec [spq].[GetRptMonthlyInterest] 0,'','ZA','2014-01-09','2014-02-25',null,null,'macau','','N'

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
@pLocationGrp 	AS varchar(15),
@pIncludeInactiveAccount AS			VARCHAR(1)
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

	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

	IF (@pFIntDate is null and @pTIntDate is null) BEGIN
			SELECT @sFDate=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn
			And Convert(DATE, @pFUpdtDate) between wStartDate And wEndDate 
		END
	ELSE BEGIN		
			SELECT @sFDate=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn
			 And Convert(DATE, @pFIntDate) between wStartDate And wEndDate 
		END
	
 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFUpdtDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchMonthlyInterest VARCHAR(1);

		SET @sTable = 'eMonthlyInterest';
		SET @sDateTime = @pFUpdtDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchMonthlyInterest OUTPUT;	--varchar(1)

	;WITH cteAllCapitalTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn,ect.wMIType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn,'' AS wMIType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	),
	cteAllMonthlyInterest AS (
	   SELECT emi.wRefNo, emi.wDepositDateTime, emi.wInterestDate, emi.wCapitalAmount, emi.wRate, emi.wInterestAmount, emi.wChargePenalty, emi.wConfrimInterestAmount, 
	   emi.wConfrimPenalty, emi.wTtlRolling, emi.wTtlCapitalAmount, emi.wConfrimPoint, emi.wYearMth, emi.wRemark, emi.wUpdDt, emi.wStatus, emi.wCurrCode, emi.wAgentCodeIn,
	   emi.wCustomerRid, emi.wCapitalTranRid, emi.wUpdBy, emi.wChargeBFExpAmount, emi.wConfrimBFExpAmount, emi.wChargeBFExpCardAmount, emi.wConfrimBFExpCardAmount FROM dbo.eMonthlyInterest AS emi

	   UNION ALL

	   SELECT vmi.wRefNo, vmi.wDepositDateTime, vmi.wInterestDate, vmi.wCapitalAmount, vmi.wRate, vmi.wInterestAmount, vmi.wChargePenalty, vmi.wConfrimInterestAmount, 
	   vmi.wConfrimPenalty, vmi.wTtlRolling, vmi.wTtlCapitalAmount, vmi.wConfrimPoint, vmi.wYearMth, vmi.wRemark, vmi.wUpdDt, vmi.wStatus, vmi.wCurrCode, vmi.wAgentCodeIn,
	   vmi.wCustomerRid, vmi.wCapitalTranRid, vmi.wUpdBy, vmi.wChargeBFExpAmount, vmi.wConfrimBFExpAmount, vmi.wChargeBFExpCardAmount, vmi.wConfrimBFExpCardAmount FROM arch.vwMonthlyInterest AS vmi WHERE @sUseArchMonthlyInterest = 'Y'
	)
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
		ect.wMIType,  --ADD新月息wMIType
		em.wDepositDateTime,
		em.wInterestDate, 
		em.wCapitalAmount as wCapitalAmount,
		em.wRate, 
		em.wInterestAmount as wInterestAmount,
		em.wChargePenalty as wChargePenalty,
		em.wChargeBFExpAmount AS wChargeBFExpAmount,
		em.wChargeBFExpCardAmount AS wChargeBFExpCardAmount,
		em.wConfrimInterestAmount as wConfrimInterestAmount,
		em.wConfrimPenalty as wConfrimPenalty,
		em.wConfrimBFExpAmount AS wConfrimBFExpAmount,
		em.wConfrimBFExpCardAmount AS wConfrimBFExpCardAmount,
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

	FROM cteAllMonthlyInterest AS em
	left JOIN 
		dbo.mAgent AS ma ON em.wAgentCodeIn = ma.wAgentCodeIn 	
	left JOIN
		dbo.mCustomer AS mcust ON mcust.RowID = em.wCustomerRid	
	left join
		cteAllCapitalTran as ect on ect.RowID = em.wCapitalTranRid
	left JOIN
		dbo.mCompany AS mc ON mc.wCompNo = ect.wCompNo
	left JOIn
		dbo.mCage as cg ON cg.wCageCodeIn = ect.wCageCodeIn
	inner join
		dbo.mCompanyLineGrp as mcgwlg on mcgwlg.wCompNo = ect.wCompNo		
			AND mcgwlg.wCageCodeIn = ect.wCageCodeIn
	inner join
		dbo.mCompanyLineGrp as mcgwolg on mcgwolg.wCompNo = ect.wCompNo and mcgwolg.wLineGrp=''	
		AND mcgwolg.wCageCodeIn = ect.wCageCodeIn
		
	LEFT join
		dbo.mUsr as mu on mu.RowID = em.wUpdBy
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
		(@pLocaton = '' OR mc.wLocation =@pLocaton)
	and 
		(@pLocationGrp ='' or mc.wLocationGrp = @pLocationGrp)
	AND
		ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
	order by em.wStatus,ma.wSort1,ma.wSort2,ma.wSort3,em.wInterestDate
				
END





GO
