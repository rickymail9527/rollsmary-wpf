SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetMthEndInfo_SHR]
(	
	/*
	   2019-09-05  fix 報錯bug
		exec [dbo].[spqGetMthEndInfo_SHR] 10,'201404', '1000010180','','H','Y','N','mac01','Y',1000000000	
		exec dbo.spqGetMthEndInfo_SHR 10, '201307', '', '', '', 'N', 'N', 'mac01', 'N', 1000000000
		exec dbo.spqGetMthEndInfo_SHR 10, '201404', '', '', 'H', 'Y', 'N', 'mac01', 'N', 1000000000
		exec dbo.spqGetMthEndInfo_SHR 10, '201404', '1000010016', '', 'H', 'Y', 'N', 'mac01', 'N', 1000000000
		exec dbo.spqGetMthEndInfo_SHR 10, '201404', '1000010016', '', 'H', 'Y', 'N', 'mac01', 'Y', 1000000000
	*/
	@pCompNo int,
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTranType varchar(1),		-- '', H, D
	@pIsSummary varchar(1),	-- Y/N (for pTranType='H')
	@pCreateRec varchar(1),    -- Y/N,
	@pLocationGrp varchar(15) = '',
	@pTryRunMode VARCHAR(1)= 'N', --'Y' is use eSettleTranDtl_TryRun
	@pUpdBy bigint
)
AS
BEGIN
	SET NOCOUNT ON
    --------------------------------------------------------------------------------------
	/*
	declare @Tmp table
	(
		wCompCName nvarchar(30),
		wAgentCodeIn varchar(14) default '',
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wDnAgentCodeIn varchar(14) default '',
		wDnAgentCode nvarchar(20),
		wDnAgentCode_Display nvarchar(30),
		wDnAgentCName nvarchar(30),
		wCompNo int,
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3) default '',   
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
		wC_RollOrg NUMERIC(22,4) default 0,
		wC_Roll NUMERIC(22,4) default 0,
		wC_Comm NUMERIC(18,4) default 0,
		wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,
		wS_Comm NUMERIC(18,4) default 0,
		wS_Drink NUMERIC(18,4) default 0,
		wI_RollOrg NUMERIC(22,4) default 0,
		wI_Roll NUMERIC(22,4) default 0,
		wI_Comm NUMERIC(18,4) default 0,
		wI_Drink NUMERIC(18,4) default 0,
		wCI_RollOrg NUMERIC(22,4) default 0,
		wCI_Roll NUMERIC(22,4) default 0,
		wCI_Comm NUMERIC(18,4) default 0,
		wCI_Drink NUMERIC(18,4) default 0,
		--wMI_RollOrg NUMERIC(22,4) default 0,
		--wMI_Roll NUMERIC(22,4) default 0,
		--wMI_Comm NUMERIC(18,4) default 0,
		--wMI_Drink NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,
		wBFExp NUMERIC(18,4) default 0,
		wBFExpDeduct NUMERIC(18,4) default 0,
		wPenaltyDeduct NUMERIC(18,4) default 0,
		wPenalty NUMERIC(18,4) default 0,
		wBFPenalty NUMERIC(18,4) default 0,
		wCurTotComm NUMERIC(18,4) default 0,
		wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_CardOrg NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wLocationGrp varchar(15),
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(18,4) default 0,
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),
		wTranType varchar(3), --H: header, --D: Detail
		wShowType VARCHAR(3),
		wCustType Char(1)
	)
	select * from @Tmp;return;
	--*/
    --------------------------------------------------------------------------------------

	Create table #sAgentUnShowList
    (	
        wAgentCodeIn varchar(14)
    );
 
	Create table #sLocCompList
    (	
        wCompNo int,        
        wCageCodeIn varchar(14),
        wCName nvarchar(30),
		wCurr varchar(3),
        wDrinkGrp int,
        wSortSeq int,
        wStatus varchar(2),		
		wMain smallint,
		wNotForRolling smallint	
    );

	Create table #sSpecialSetting
    (	
        wAgentCodeIn varchar(14),
		wSetCode varchar(15),
		wValue numeric(18,6)
    );

	Create table #sMthEndInfo_SHR
	(
		wCompCName nvarchar(30),
		wAgentCodeIn varchar(14) default '',
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wDnAgentCodeIn varchar(14) default '',
		wDnAgentCode nvarchar(20),
		wDnAgentCode_Display nvarchar(30),
		wDnAgentCName nvarchar(30),
		wCompNo int,
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3) default '',   
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
		wC_RollOrg NUMERIC(22,4) default 0,
		wC_Roll NUMERIC(22,4) default 0,
		wC_Comm NUMERIC(18,4) default 0,
		wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,
		wS_Comm NUMERIC(18,4) default 0,
		wS_Drink NUMERIC(18,4) default 0,
		wI_RollOrg NUMERIC(22,4) default 0,
		wI_Roll NUMERIC(22,4) default 0,
		wI_Comm NUMERIC(18,4) default 0,
		wI_Drink NUMERIC(18,4) default 0,
		wCI_RollOrg NUMERIC(22,4) default 0,
		wCI_Roll NUMERIC(22,4) default 0,
		wCI_Comm NUMERIC(18,4) default 0,
		wCI_Drink NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,
		wBFExp NUMERIC(18,4) default 0,
		wBFExpDeduct NUMERIC(18,4) default 0,
		wPenaltyDeduct NUMERIC(18,4) default 0,
		wPenalty NUMERIC(18,4) default 0,
		wBFPenalty NUMERIC(18,4) default 0,
		wCurTotComm NUMERIC(18,4) default 0,
		wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_CardOrg NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wLocationGrp varchar(15),
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(18,4) default 0,
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),
		wTranType varchar(3), --H: header, --D: Detail
		wShowType VARCHAR(3),
		wCustType Char(1)
	);  
	--------------------------------------------------------------------------------------	
	--SET @pCreateRec ='N'; -- for testing
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2)
    Declare @sCompGrpID nvarchar(50)
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);

	------- SHR_MODE ---------------------------------------------------------------------
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
   
	--ONLY run SHR on report
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	END 
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	END
	--select wAgentCodeIn From dbo.fnGetLevelListWithFilter(null, '201301', 'N', 'N', '', '1000010019', 'Y')
	--------------------------------------------------------------------------------------
	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling)
		Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling	
			From mCompany m 
			Left Join 
				(Select wCompNo, MAX(wCageCodeIn) as wCageCodeIn from mCage Group by wCompNo) as cg on m.wCompNo = cg.wCompNo
		Where wNotForRolling=0 And (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)

	--------------------------------------------------------------------------------------	
	-- for suncity only
	if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin 
		--- SunCity Unshow List
		Insert into #sAgentUnShowList
			select wAgentCodeIn from mAgent Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				)
				And wType='AGENT'		
		
		---- Other Special Setting
		-- CM_DePenLimit- 佣金扣罰息上限, DK_NoDeCardExp- 不用食津扣卡消費
		Insert into #sSpecialSetting
			Select wAgentCodeIn, wSetCode, max(wValue)
					From eSettleItemSetOther Where wYearMth = @pYearMth
					Group by wAgentCodeIn, wSetCode
	end
	--------------------------------------------------------------------------------------
	Declare @sMthEndCount int, @sSettleTranNo varchar(14), @sSettleDateTime datetime
	--- Check if month end exist
	Select @sMthEndCount=COUNT(*), @sSettleTranNo = max(wSettleTranNo), @sSettleDateTime = max(wCurDateTime)
			From eSettleTran s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = @pLocationGrp

	IF (@pCreateRec = 'Y')
	BEGIN
		IF @sMthEndCount > 0 RETURN
	END
	ELSE
	BEGIN	
		IF @sMthEndCount > 0 BEGIN
			Declare @sDrinkPeriod NUMERIC(18,4)
			Set @sDrinkPeriod =0;
			---
			IF (@pTranType = 'H' And @pIsSummary='Y')
			BEGIN
				IF (@pTryRunMode = 'N') BEGIN
					;WITH TmpSettleTranDtl AS (
						SELECT sd.wAgentCodeIn,
							ISNULL(SUM((CASE WHEN lc.wDrinkGrp=0 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
							ISNULL(SUM((CASE WHEN lc.wDrinkGrp=1 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare
						FROM dbo.eSettleTranDtl sd 
							Left Join #sLocCompList lc ON lc.wCompNo=sd.wSettleCompNo
						WHERE sd.wTranType ='H' AND sd.wYearMth=@pYearMth And sd.wLocationGrp = @pLocationGrp
						GROUP BY sd.wAgentCodeIn
					)
					INSERT INTO #sMthEndInfo_SHR
						Select '' as wCompCName, '' as wAgentCodeIn, '' as wAgentCode, '' as wAgentCode_Display, '' as wAgentCName, '' as wDnAgentCodeIn, 
							   '' as wDnAgentCode, '' as wDnAgentCode_Display, '' as wDnAgentCName, 0 as wCompNo, 
							  '' AS wPlayType,'' AS wChipCode,
							'' as wCurrCode, '' as wCurrCodeLocal, null as wFxRateCurrToLocal, null as wFxRateDivideCurrToLocal,
							sum(e.wC_Roll) AS wC_RollOrg, sum(e.wC_Roll) AS wC_Roll, sum(e.wC_Comm) AS wC_Comm, sum(e.wC_Drink) AS wC_Drink,
							sum(e.wS_Roll) AS wS_RollOrg, sum(e.wS_Roll) AS wS_Roll, sum(e.wS_Comm) AS wS_Comm, sum(e.wS_Drink) AS wS_Drink, 
							sum(e.wI_Roll) AS wI_RollOrg, sum(e.wI_Roll) AS wI_Roll, sum(e.wI_Comm) AS wI_Comm, sum(e.wI_Drink) AS wI_Drink,
							sum(e.wCI_Roll) AS wCI_RollOrg, sum(e.wCI_Roll) AS wCI_Roll, sum(e.wCI_Comm) AS wCI_Comm, sum(e.wCI_Drink) AS wCI_Drink, 
							--sum(e.wMI_Roll) AS wMI_RollOrg, sum(e.wMI_Roll) AS wMI_Roll, sum(e.wMI_Comm) AS wMI_Comm, sum(e.wMI_Drink) AS wMI_Drink, 
							sum(e.wBFDrink) AS wBFDrink, sum(e.wBFExp) AS wBFExp, sum(e.wBFExpDeduct) AS wBFExpDeduct, sum(e.wPenaltyDeduct) AS wPenaltyDeduct,
							sum(e.wPenalty) AS wPenalty, sum(e.wPenalty) as wBFPenalty ,
    						sum(e.wCurTotComm) AS wCurTotComm, sum(e.wCurTotDrink) AS wCurTotDrink, 
							sum(e.wCurTotExp_Org) AS wCurTotExp_Org, sum(e.wCurTotExp) AS wCurTotExp, 
							sum(e.wCurTotExp_CardOrg) AS wCurTotExp_CardOrg, sum(e.wCurTotExp_Card) AS wCurTotExp_Card, max(e.wCurTotExpFxRate) as wCurTotExpFxRate,
							sum(ISNULL(sd.wCurTotDrinkRemain_Share,0)) AS wCurTotDrinkRemain_Share, 
							sum(ISNULL(sd.wCurTotDrinkRemain_NonShare,0)) AS wCurTotDrinkRemain_NonShare,
							sum(e.wDrinkRemain) AS wDrinkRemain, sum(e.wDrinkToNextMonth) AS wDrinkToNextMonth, sum(e.wDrinkToCash) AS wDrinkToCash, 
							sum(e.wExpRemain) AS wExpRemain, sum(e.wCommission) AS wCommission, sum(e.wCommissionCutoff) AS wCommissionCutoff,
							null as wDrinkToCashRate, max(e.wLocationGrp) as wLocationGrp, 
							sum(isnull(e.wGlobalPoint_InHKD,0)) as wGlobalPoint_InHKD, sum(isnull(e.wGlobalPointUse_InHKD,0)) as wGlobalPointUse_InHKD, 
							sum(isnull(e.wGlobalPointUse_InForeignCurr,0)) as wGlobalPointUse_InForeignCurr,
							max(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
							null AS wCommissionHKD, sum(isnull(e.wCommissionCutoffHKD,0)) AS wCommissionCutoffHKD,
							'' as wTranType,'' as wShowType,'' as wCustType 
						from #sLocCompList c
						Left Join eSettleTran e on c.wCompNo = e.wCompNo
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						LEFT JOIN TmpSettleTranDtl sd ON sd.wAgentCodeIn=e.wAgentCodeIn				
						Where c.wStatus ='A' And e.wYearMth=@pYearMth And wSettleLineGrp = @pLineGrp
							And m.wAgentCodeIn Not In 
								(select wAgentCodeIn from #sAgentUnShowList)
							--And (@pAgentCodeIn ='' Or m.wAgentCodeIn = @pAgentCodeIn) 
							And (@pAgentCodeIn ='' or m.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
							And e.wStatus In ('C','O')				
							And (e.wC_Roll<>0 or e.wS_Roll<>0 or e.wI_Roll<>0 or e.wCI_Roll<>0 or e.wMI_Roll<>0 OR  
								 e.wBFDrink<>0 or
								 e.wCurTotComm<>0 or e.wCurTotDrink<>0 or e.wBFExpDeduct<>0 or e.wPenaltyDeduct<>0 or 
								 sd.wCurTotDrinkRemain_Share <>0 or sd.wCurTotDrinkRemain_NonShare <>0 or 
								 e.wCommissionCutoff<>0)
						--Order by m.wSort1, m.wSort2, m.wSort3

						UPDATE #sMthEndInfo_SHR 
							SET wCompCName=c.wCName, wCompNo=e.wCompNo,
								wAgentCodeIn=e.wAgentCodeIn, wAgentCode=m.wAgentCode, wAgentCode_Display=m.wAgentCode_Display, wAgentCName=m.wCName, 
								wDnAgentCodeIn='', wDnAgentCode='', wDnAgentCode_Display='', wDnAgentCName='',
								wCurrCode=e.wCurrCode, wTranType='H'
							from #sLocCompList c
							Left Join eSettleTranDtl e on c.wCompNo = e.wCompNo
							Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
							Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
							Left JOIN #sLocCompList cp ON cp.wCompNo=e.wSettleCompNo
							Where c.wStatus ='A' and (@pTranType = '' Or e.wTranType = @pTranType)
								And m.wAgentCodeIn = @pAgentCodeIn
								And wYearMth =@pYearMth
								And wSettleLineGrp = @pLineGrp
				END
				ELSE BEGIN
					;WITH TmpSettleTranDtl AS (
						SELECT sd.wAgentCodeIn,
							ISNULL(SUM((CASE WHEN lc.wDrinkGrp=0 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
							ISNULL(SUM((CASE WHEN lc.wDrinkGrp=1 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare
						FROM dbo.eSettleTranDtl_TryRun sd 
							Left Join #sLocCompList lc ON lc.wCompNo=sd.wSettleCompNo
						WHERE sd.wTranType ='H' AND sd.wYearMth=@pYearMth And sd.wLocationGrp = @pLocationGrp
						GROUP BY sd.wAgentCodeIn
					)
					INSERT INTO #sMthEndInfo_SHR
						Select '' as wCompCName, '' as wAgentCodeIn, '' as wAgentCode, '' as wAgentCode_Display, '' as wAgentCName, '' as wDnAgentCodeIn, 
							'' AS wPlayType,'' AS wChipCode,
							  '' as wDnAgentCode, '' as wDnAgentCode_Display, '' as wDnAgentCName, 0 as wCompNo, 
							'' as wCurrCode, '' as wCurrCodeLocal, null as wFxRateCurrToLocal, null as wFxRateDivideCurrToLocal,
							sum(e.wC_Roll) AS wC_RollOrg, sum(e.wC_Roll) AS wC_Roll, sum(e.wC_Comm) AS wC_Comm, sum(e.wC_Drink) AS wC_Drink,
							sum(e.wS_Roll) AS wS_RollOrg, sum(e.wS_Roll) AS wS_Roll, sum(e.wS_Comm) AS wS_Comm, sum(e.wS_Drink) AS wS_Drink, 
							sum(e.wI_Roll) AS wI_RollOrg, sum(e.wI_Roll) AS wI_Roll, sum(e.wI_Comm) AS wI_Comm, sum(e.wI_Drink) AS wI_Drink,
							sum(e.wCI_Roll) AS wCI_RollOrg, sum(e.wCI_Roll) AS wCI_Roll, sum(e.wCI_Comm) AS wCI_Comm, sum(e.wCI_Drink) AS wCI_Drink, 
							--sum(e.wMI_Roll) AS wMI_RollOrg, sum(e.wMI_Roll) AS wMI_Roll, sum(e.wMI_Comm) AS wMI_Comm, sum(e.wMI_Drink) AS wMI_Drink, 
							sum(e.wBFDrink) AS wBFDrink, sum(e.wBFExp) AS wBFExp, sum(e.wBFExpDeduct) AS wBFExpDeduct, sum(e.wPenaltyDeduct) AS wPenaltyDeduct,
							sum(e.wPenalty) AS wPenalty, sum(e.wPenalty) as wBFPenalty ,
    						sum(e.wCurTotComm) AS wCurTotComm, sum(e.wCurTotDrink) AS wCurTotDrink, 
							sum(e.wCurTotExp_Org) AS wCurTotExp_Org, sum(e.wCurTotExp) AS wCurTotExp, 
							sum(e.wCurTotExp_CardOrg) AS wCurTotExp_CardOrg, sum(e.wCurTotExp_Card) AS wCurTotExp_Card, max(e.wCurTotExpFxRate) as wCurTotExpFxRate,
							sum(ISNULL(sd.wCurTotDrinkRemain_Share,0)) AS wCurTotDrinkRemain_Share, 
							sum(ISNULL(sd.wCurTotDrinkRemain_NonShare,0)) AS wCurTotDrinkRemain_NonShare,
							sum(e.wDrinkRemain) AS wDrinkRemain, sum(e.wDrinkToNextMonth) AS wDrinkToNextMonth, sum(e.wDrinkToCash) AS wDrinkToCash, 
							sum(e.wExpRemain) AS wExpRemain, sum(e.wCommission) AS wCommission, sum(e.wCommissionCutoff) AS wCommissionCutoff,
							null as wDrinkToCashRate, max(e.wLocationGrp) as wLocationGrp, 
							sum(isnull(e.wGlobalPoint_InHKD,0)) as wGlobalPoint_InHKD, sum(isnull(e.wGlobalPointUse_InHKD,0)) as wGlobalPointUse_InHKD, 
							sum(isnull(e.wGlobalPointUse_InForeignCurr,0)) as wGlobalPointUse_InForeignCurr,
							max(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
							null AS wCommissionHKD, sum(isnull(e.wCommissionCutoffHKD,0)) AS wCommissionCutoffHKD,
							'' as wTranType,'' as wShowType,'' as wCustType 
						from #sLocCompList c
						Left Join eSettleTran_TryRun e on c.wCompNo = e.wCompNo
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						LEFT JOIN TmpSettleTranDtl sd ON sd.wAgentCodeIn=e.wAgentCodeIn				
						Where c.wStatus ='A' And e.wYearMth=@pYearMth And wSettleLineGrp = @pLineGrp
							And m.wAgentCodeIn Not In 
								(select wAgentCodeIn from #sAgentUnShowList)
							--And (@pAgentCodeIn ='' Or m.wAgentCodeIn = @pAgentCodeIn) 
							And (@pAgentCodeIn ='' or m.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
							And e.wStatus In ('C','O')				
							And (e.wC_Roll<>0 or e.wS_Roll<>0 or e.wI_Roll<>0 or e.wCI_Roll<>0 or e.wMI_Roll<>0 or  
								 e.wBFDrink<>0 or
								 e.wCurTotComm<>0 or e.wCurTotDrink<>0 or e.wBFExpDeduct<>0 or e.wPenaltyDeduct<>0 or 
								 sd.wCurTotDrinkRemain_Share <>0 or sd.wCurTotDrinkRemain_NonShare <>0 or 
								 e.wCommissionCutoff<>0)
						--Order by m.wSort1, m.wSort2, m.wSort3

						UPDATE #sMthEndInfo_SHR 
							SET wCompCName=c.wCName, wCompNo=e.wCompNo,
								wAgentCodeIn=e.wAgentCodeIn, wAgentCode=m.wAgentCode, wAgentCode_Display=m.wAgentCode_Display, wAgentCName=m.wCName, 
								wDnAgentCodeIn='', wDnAgentCode='', wDnAgentCode_Display='', wDnAgentCName='',
								wCurrCode=e.wCurrCode, wTranType='H'
							from #sLocCompList c
							Left Join eSettleTranDtl_TryRun e on c.wCompNo = e.wCompNo
							Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
							Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
							Left JOIN #sLocCompList cp ON cp.wCompNo=e.wSettleCompNo
							Where c.wStatus ='A' and (@pTranType = '' Or e.wTranType = @pTranType)
								And m.wAgentCodeIn = @pAgentCodeIn
								And wYearMth =@pYearMth
								And wSettleLineGrp = @pLineGrp
				END
			END
			-------------------------------------------------------------------
			DELETE from #sMthEndInfo_SHR WHERE wC_Roll is null;
			SELECT * from #sMthEndInfo_SHR;
		END		
	END

	IF OBJECT_ID('tempdb..#sAgentUnShowList') IS NOT NULL
		DROP TABLE #sAgentUnShowList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
		DROP TABLE #sSpecialSetting
	IF OBJECT_ID('tempdb..#sMthEndInfo_SHR') IS NOT NULL
		DROP TABLE #sMthEndInfo_SHR
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END





GO
