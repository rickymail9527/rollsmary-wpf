SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [cel].[spqGetAgentExpense]
(
	/*
		exec cel.spqGetAgentExpense '10/20/2014', '201410'
	*/
	@pDate date,
	@pYearMth nvarchar(6)
)
AS
BEGIN
	SET NOCOUNT ON;	
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted
	Create table #sExcludeAgentLst
    (
    	wAgentCodeIn varchar(18),
		wAgentCode nvarchar(20)
    );
	Create table #sExlcudeLineGrpLst
	(
		wLineGrp nvarchar(10)
	);
	Create table #sAgentExpDrinkLst
	(
		wAgentCodeIn varchar(18),
		wAgentCode nvarchar(20),
		wAgentCode_Old nvarchar(20),
		wCName nvarchar(30),
		wTelSMS_Exp nvarchar(200),
		wSmsSingleRoom nvarchar(1),
		wCurrCode nvarchar(5),
		wDailyExp_Share numeric(18,6),
		wMonthlyExp_Share numeric(18,6),
		wDailyCardExp_Internal numeric(18,6),
		wMonthlyCardExp_Internal numeric(18,6),
		wDailyCardExp_External numeric(18,6),
		wMonthlyCardExp_External numeric(18,6),
		wDailyExp_NonShare numeric(18,6),
		wMonthlyExp_NonShare numeric(18,6),
	);
	----------------------------------------------------------------------------------------
	Insert into #sExcludeAgentLst
		Select wAgentCodeIn, wAgentCode From mAgent a
		Where 
			a.wAgentCode IN ('EA','XX2222','XX3333','XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2992','ZZ2994','ZZ1','ZZ9','XX3','XX1','XX6','XX8','XX7','AA131','AA24') 
			Or a.wAgentCode_Old IN ('EA','XX2222','XX3333','XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2992','ZZ2994','ZZ1','ZZ9','XX3','XX1','XX6','XX8','XX7','AA131','AA24') 
	---
	Insert into #sExlcudeLineGrpLst		
		Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth,'mac01') Where wLineGrp != ''
	----------------------------------------------------------------------------------------
	-- Get Agent expense With expense Tran
	Insert into #sAgentExpDrinkLst
		Select a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCode_Old, a.wCName, a.wTelSMS_Exp, wSMSSingleRoom, c.wCurrCode,
				SUM(CASE WHEN wDrinkGrp = 0 And wExpGroup!='UO' And wDate = @pDate 
						THEN isnull(wAmount,0) ELSE 0 END) as wDailyExp_Share,
				SUM(CASE WHEN wDrinkGrp = 0 And wExpGroup!='UO' AND (sp.wYear + sp.wMonth) = @pYearMth -- dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth 
						THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyExp_Share,
				SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='I' AND wDate = @pDate 
						THEN isnull(wAmount,0) ELSE 0 END) as wDailyCardExp_Internal,
				SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='I' AND (sp.wYear + sp.wMonth) = @pYearMth --dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth 
						THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyCardExp_Internal,
				SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='E' AND wDate = @pDate 
						THEN isnull(wAmount,0) ELSE 0 END) as wDailyCardExp_External,
				SUM(CASE WHEN wExpGroup='UO' And wDeductType!='X' And wExpType='E' AND (sp.wYear + sp.wMonth) = @pYearMth --dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth  
						THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyCardExp_External,
				SUM(CASE WHEN wDrinkGrp = 1 And wExpGroup!='UO' And wDate = @pDate 
						THEN isnull(wAmount,0) ELSE 0 END) as wDailyExp_NonShare,
				SUM(CASE WHEN wDrinkGrp = 1 And wExpGroup!='UO' AND (sp.wYear + sp.wMonth) = @pYearMth --dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth 
						THEN isnull(wAmount,0) ELSE 0 END) as wMonthlyExp_NonShare
			From eExpTran e
			Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
			Left Join mCompany c on c.wCompNo = e.wCompNo
			Left Join #sExlcudeLineGrpLst ex on ex.wLineGrp In (a.wLineGrp,a.wViewGrp)
			Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
			Where 
				e.wAgentCodeIn Not In (Select wAgentCodeIn From #sExcludeAgentLst)
				And ex.wLineGrp is null
				--And a.wLineGrp Not In (Select wLineGrp From #sExlcudeLineGrpLst)
				--And a.wViewGrp Not In (Select wLineGrp From #sExlcudeLineGrpLst)
				--And (wDate = @pDate or dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth)
				And (wDate = @pDate or (sp.wYear + sp.wMonth) = @pYearMth)
			Group by a.wAgentCodeIn, a.wAgentCode_Old, a.wAgentCode_Display, a.wCName, a.wTelSMS_Exp, a.wSMSSingleRoom, c.wCurrCode
	--- Clear Agent without any Expense
	Delete From #sAgentExpDrinkLst 
		Where wDailyExp_Share=0 And wMonthlyExp_Share=0 And
				wDailyCardExp_Internal=0 And wMonthlyCardExp_Internal=0 And
				wDailyCardExp_External=0 And wMonthlyCardExp_External=0 And
				wDailyExp_NonShare=0 And wMonthlyExp_NonShare=0
	---
	Select * from #sAgentExpDrinkLst 
	Order by wAgentCode


	IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL
		DROP TABLE #sExcludeAgentLst
	IF OBJECT_ID('tempdb..#sExlcudeLineGrpLst') IS NOT NULL
		DROP TABLE #sExlcudeLineGrpLst
	IF OBJECT_ID('tempdb..#sAgentExpDrinkLst') IS NOT NULL
		DROP TABLE #sAgentExpDrinkLst

END



GO
GRANT EXECUTE ON  [cel].[spqGetAgentExpense] TO [ITUserSU]
GO
