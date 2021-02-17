SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [util].[spzCheckAgentOutstanding]
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6) = '',
	@pCheckDnLv CHAR(1) = 'N'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sBase INT, 
	@sSettleStartDateTime DATETIME2, @sSettleEndDateTime DATETIME2, @sSettleYear VARCHAR(4), @sSettleMth VARCHAR(2), @sSettleYearMth VARCHAR(6)
	Set @sBase = 10000;

	Create table #sAgentRec
    (		
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),     
	    wAgentCodeIn varchar(14),
		wType nvarchar(15),
		wCurrCode varchar(3),
		wAmount numeric (18,6) default 0,
		wCanMove varchar(1)
    );

	Create table #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),        
		wAgentCName	nvarchar(30),
		wLvlAgentCodeIn varchar(14)
	);

	SELECT @sSettleStartDateTime = msp.wStartDateTime, @sSettleEndDateTime = msp.wEndDateTime,
	@sSettleYear = msp.wYear, @sSettleMth = msp.wMonth  , @sSettleYearMth = msp.wYear + msp.wMonth
	FROM dbo.eCompShift ecs
	INNER JOIN dbo.mSettlePeriod msp 
	ON msp.wCompNo = ecs.wCompNo
	AND ecs.wDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	SET @pYearMth = CASE WHEN ISNULL(@pYearMth,'') = '' THEN @sSettleYear + @sSettleMth ELSE @pYearMth END 

	IF (@pCheckDnLv = 'Y')
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			vs.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
			,a.wCName, vs.wLvlAgentCodeIn
		FROM
			dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N','',@pAgentCodeIn,0,'N') vs 
			inner join mAgent a on a.wAgentCodeIn = vs.wAgentCodeIn
	END
	ELSE 
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			a.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
			,a.wCName, a.wUpLvlAgentCodeIn
		FROM 
			mAgent a
		Where a.wAgentCodeIn = @pAgentCodeIn
	END
	--Select * from #sTmpLevelList; goto spReturn;
	------------------------------------------------	
	-- IOU
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, 'IOU' as wType, wCurrCode, isnull(sum(wAmount - wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from eIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wTranType In ('IO','SO','CIO') And i.wStatus='O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, wCurrCode

	-- 營運U
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'營運U' as wType, wCurrCode, isnull(sum(wAmount - wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from eSpecialIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='Y' And i.wTranType In ('IO','SO','CIO','TSO') And i.wStatus='O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, wCurrCode

	-- 海外U
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'海外U' as wType, wCurrCode, isnull(sum(wAmount - wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from eSpecialIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='F' And i.wTranType In ('IO','SO','CIO','TSO') And i.wStatus='O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, wCurrCode

	-- 存卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'存卡' as wType, i.wCurrCode, isnull(sum(wStoreCashChip),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wStoreCashChip<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 月息單
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'月息單' as wType, i.wCurrCode, isnull(sum(wMthInterestAmt),0)/@sBase, 'Y' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wMthInterestAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 股本
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'股本' as wType, i.wCurrCode, isnull(sum(wCapitalAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wCapitalAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 凍M卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'凍M卡' as wType, i.wCurrCode, isnull(sum(wFreezeAmt),0)/@sBase, 'Y' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wFreezeAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 食貨卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'食貨卡' as wType, i.wCurrCode, isnull(sum(wYellowAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wYellowAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 營運卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'營運卡' as wType, i.wCurrCode, isnull(sum(wOperateAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wOperateAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 凍結存款單
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'凍結存款單' as wType, i.wCurrCode, isnull(sum(wHoldChipAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wHoldChipAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 團M存款
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'團M存款' as wType, i.wCurrCode, isnull(sum(wGroupMarkerAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wHoldChipAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 海外股本
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'海外股本' as wType, i.wCurrCode, isnull(sum(wForeignCapitalAmt),0)/@sBase, 'N' as wCanMove
			from mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wForeignCapitalAmt<>0
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 存單
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'存單' as wType, i.wCurrCode, isnull(sum(wCashChip - wTotSetAmt_Cash),0)/@sBase, 'Y' as wCanMove
			from eChipTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='I' And i.wTranType='CS' And i.wStatus='O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 轉碼
	;WITH cteAllRollTran AS (
		  SELECT ert.wAgentCodeIn, ert.wTranNo, ert.wCurrCode FROM dbo.eRollTran AS ert
		  UNION ALL
		  SELECT vrt.wAgentCodeIn, vrt.wTranNo, vrt.wCurrCode FROM arch.vwRollTran AS vrt
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.wTranNo, ertd.wRolling, ertd.wYear, ertd.wMonth FROM dbo.eRollTranDtl AS ertd WHERE ertd.wYear + ertd.wMonth = @pYearMth
		  UNION ALL
		  SELECT vrtd.wTranNo, vrtd.wRolling, vrtd.wYear, vrtd.wMonth FROM arch.vwRollTranDtl AS vrtd WHERE vrtd.wYear + vrtd.wMonth = @pYearMth
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'轉碼' as wType, rt.wCurrCode, isnull(sum(rd.wRolling),0)/@sBase, 'Y' as wCanMove
			from cteAllRollTranDtl rd 
				inner join cteAllRollTran rt on rt.wTranNo=rd.wTranNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=rt.wAgentCodeIn
			WHERE rd.wYear + rd.wMonth = @pYearMth
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, rt.wCurrCode
		HAVING isnull(sum(rd.wRolling),0) <> 0 
	
	-- 消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'Y' as wCanMove
			from eExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wExpGroup != 'UO' 
			AND i.wCurDateTime BETWEEN @sSettleStartDateTime AND @sSettleEndDateTime
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode
		Having isnull(sum(i.wAmount),0)<>0

	-- 卡消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'卡消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'N' as wCanMove
			from eExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wExpGroup = 'UO' AND i.wCurDateTime BETWEEN @sSettleStartDateTime AND @sSettleEndDateTime
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode

	-- 欠前消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'欠前消費' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'N' as wCanMove
			From eBFTran i			
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where i.wActionType ='' And i.wItemGrp = 'BFEXP' And i.wStatus = 'O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 前食津
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'前食津' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'Y' as wCanMove
			From eBFTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where i.wActionType ='' And i.wItemGrp = N'DRINK' And i.wStatus = 'O' AND i.wExpirePeriod >= @sSettleYearMth
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 贈送積分
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'贈送積分' as wType, 'HKD', isnull(sum(i.wPoints - isnull(i.wSettlePoints,0)),0)/@sBase, 'N' as wCanMove
			From eBonusPoints i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn

	-- M息
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'M息' as wType, i.wCurrCode , isnull(sum(i.wInAmt - i.wTotSettleAmt),0)/@sBase, 'N' as wCanMove
			From eIOUPenalty i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			WHERE i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
				And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 月結單
	DECLARE @sFilterYearMth varchar(6) = FORMAT(DATEADD(MONTH,-6,GETDATE()),'yyyyMM')

	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'月結單' as wType, i.wCurrCode, isnull(sum(i.wCommissionCutOff),0)/@sBase, 'N' as wCanMove
			From eSettleTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			WHERE i.wStatus='O' And i.wCommissionCutoff >0 AND i.wYearMth > @sFilterYearMth
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	--/*
	------------------------------------------------	


	SELECT * FROM #sAgentRec

	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL 
	DROP TABLE #sAgentRec
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
	DROP TABLE #sTmpLevelList

END
GO
