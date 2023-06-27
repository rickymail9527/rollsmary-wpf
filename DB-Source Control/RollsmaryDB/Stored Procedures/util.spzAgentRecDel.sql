SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzAgentRecDel]
(
	--EXEC [util].[spzAgentRecDel]   '', '1000010180', 'N', 0
	--2020-06-24, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 

	@pAgentCode nvarchar(20),				-- Agent Code		(eg. BB3330 to BW3330)
	@pAgentCodeIn varchar(14),				-- Agent Code		(eg. BB3330 to BW3330)
	@pProcess varchar(1),
	@pRtn int output
)
AS
BEGIN
	--SET NOCOUNT ON 
	--------------------------------------------------------------------------------------------	
	Declare @sAgentCodeIn varchar(14), @sAgentLevel nvarchar(2)
	IF @pAgentCodeIn = ''
	BEGIN
		Select @sAgentCodeIn = wAgentCodeIn From dbo.mAgent Where wAgentCode = @pAgentCode And wStatus='A';
	END
	ELSE
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn 
	END
	--------------------------------------------------------------------------------------------	
	if @pProcess = 'N' begin	
		select 'AGENT', COUNT(*) from dbo.mAgent Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		SELECT 'AGENTPHOTO', COUNT(*)  FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='magent' AND wStatus = 'A'  AND wType IN('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION') AND wFileData IS NOT NULL  AND wRefRid = @sAgentCodeIn having COUNT(*)>0
		--select 'AGENTPHOTO', COUNT(*) from dbo.mAgentPhoto Where wAgentCodeIn=@sAgentCodeIn having COUNT(*)>0
		UNION ALL
		select 'CUST', COUNT(*) from dbo.mCustomer Where wAgentCodeIn=@sAgentCodeIn having COUNT(*)>0
		UNION ALL
		SELECT 'CUSTPHOTO', COUNT(*)  FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='mCustomer' AND wStatus = 'A' AND wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') AND wFileData IS NOT NULL  AND wRefRid In (select RowID from dbo.mCustomer Where wAgentCodeIn=@sAgentCodeIn) having COUNT(*)>0
		--SELECT 'CUSTPHOTO', COUNT(*) from dbo.mCustomerPhoto Where wRefRid In (select RowID from dbo.mCustomer Where wAgentCodeIn=@sAgentCodeIn) having COUNT(*)>0
		UNION ALL
		Select 'ROLL', count(*) FROM (SELECT wAgentCodeIn FROM dbo.eRollTran WHERE wAgentCodeIn = @sAgentCodeIn UNION SELECT vrt.wAgentCodeIn from arch.vwRollTran AS vrt Where vrt.wAgentCodeIn = @sAgentCodeIn) r having COUNT(*)>0
		UNION ALL
		Select 'IOU', count(*) from (SELECT wAgentCodeIn FROM dbo.eIOUTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwIOUTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'CHIP', count(*) from (SELECT wAgentCodeIn FROM dbo.eChipTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwChipTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'EXP', count(*) from (SELECT wAgentCodeIn FROM dbo.eExpTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwExpTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'SUGGEST', count(*) from (SELECT wAgentCodeIn FROM dbo.eSuggestTran AS eit /*UNION ALL SELECT wAgentCodeIn FROM arch.vwSuggestTran AS vit*/) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'BFTRAN', count(*) from (SELECT wAgentCodeIn FROM dbo.eBFTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwBFTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'CREDIT', count(*) from (SELECT wAgentCodeIn FROM dbo.eCreditTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwCreditTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'PENALTY', count(*) from (SELECT wAgentCodeIn FROM dbo.eIOUPenalty AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwIOUPenalty AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'SETTLESET', count(*) from (SELECT wAgentCodeIn FROM dbo.eSettleItemSetV2 AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwSettleItemSetV2 AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'SETTLETRAN', count(*) from (SELECT wAgentCodeIn FROM dbo.eSettleTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwSettleTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'SETTLETRANDtl', count(*) from (SELECT wAgentCodeIn, wDnAgentCodeIn FROM dbo.eSettleTranDtl AS eit UNION ALL SELECT wAgentCodeIn, wDnAgentCodeIn FROM arch.vwSettleTranDtl AS vit) d Where wAgentCodeIn = @sAgentCodeIn or 
				wDnAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		Select 'eAgentAccountTypeTran', count(*) from (SELECT wAgentCodeIn FROM dbo.eAgentAccountTypeTran AS eit UNION ALL SELECT wAgentCodeIn FROM arch.vwAgentAccountTypeTran AS vit) d Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0		
	end	
	else if @pProcess = 'Y' begin
		Delete from dbo.mAgent Where wAgentCodeIn = @sAgentCodeIn
		--Delete from dbo.mAgentPhoto Where wAgentCodeIn=@sAgentCodeIn
		Delete FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='magent' AND  wRefRid = @sAgentCodeIn
		Delete FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='mCustomer' AND  wRefRid In (SELECT RowID FROM dbo.mCustomer WHERE wAgentCodeIn=@sAgentCodeIn)
		--Delete from dbo.mCustomerPhoto Where wRefRid In (select RowID from dbo.mCustomer Where wAgentCodeIn=@sAgentCodeIn)
		Delete from dbo.mCustomer Where wAgentCodeIn=@sAgentCodeIn
		Delete from rr from dbo.eRollTranDtlRatio rr 
			inner join
			(
				SELECT
				RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
				FROM dbo.eRollTranDtl AS ertd
				UNION ALL
				SELECT
				RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
				FROM arch.vwRollTranDtl AS vrtd
			) rd on rd.RowID=rr.wReferRID 
			inner join
			(
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wIsSkipNation
				FROM dbo.eRollTran AS ert
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wIsSkipNation
				FROM arch.vwRollTran AS vrt
			) rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		Delete from rr from arch.vwRollTranDtlRatio rr 
			inner join
			(
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
				FROM dbo.eRollTranDtl AS ertd
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
				FROM arch.vwRollTranDtl AS vrtd
			) rd on rd.RowID=rr.wReferRID 
			inner join
			(
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wIsSkipNation
				FROM dbo.eRollTran AS ert
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wIsSkipNation
				FROM arch.vwRollTran AS vrt
			) rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		Delete from rd from dbo.eRollTranDtl rd
			inner join dbo.eRollTran rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		Delete from rd from arch.vwRollTranDtl rd
			inner join dbo.eRollTran rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		DELETE FROM rd from dbo.eRollTran rd Where wAgentCodeIn = @sAgentCodeIn
		DELETE FROM rd from arch.vwRollTran rd Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eIOUTran Where wAgentCodeIn = @sAgentCodeIn
		DELETE FROM c from dbo.eChipTran c Where wAgentCodeIn = @sAgentCodeIn
		DELETE FROM c from arch.vwChipTran c Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eExpTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSuggestTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eBFTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eCreditTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eIOUPenalty Where wAgentCodeIn = @sAgentCodeIn
		DELETE FROM s from dbo.eSettleItemSetV2 s Where wAgentCodeIn = @sAgentCodeIn
		DELETE FROM s from arch.vwSettleItemSetV2 s Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSettleTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSettleTranDtl Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eAgentAccountTypeTran Where wAgentCodeIn = @sAgentCodeIn
	end
	--------------------------------------------------------------------------------------------	
END





GO
