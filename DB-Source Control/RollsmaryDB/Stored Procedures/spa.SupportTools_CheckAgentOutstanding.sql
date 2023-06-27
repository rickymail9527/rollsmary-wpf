SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SupportTools_CheckAgentOutstanding]
/*
-- 2019-04-26  Support tools log 經手人

EXEC [spa].[SupportTools_CheckAgentOutstanding] '1000010180','201904','N',1000001432
DECLARE @pDnLine VARCHAR(1), @pRtn INT, @pErrMessage NVARCHAR(2000);
EXEC spa.SupportTools_CheckAgentOutstanding @pAgentCodeIn = '1000010180',                -- varchar(14)
                                            @pEffYearMth = '201904',                 -- varchar(6)
                                            @pCheckDnLv = '',                  -- char(1)
                                            @pPreview = 'N',                    -- char(1)
                                            @pUpdBy = 0,                       -- bigint
                                            @pDnLine = @pDnLine OUTPUT,        -- varchar(1)
                                            @pRtn = @pRtn OUTPUT,              -- int
                                            @pErrMessage = @pErrMessage OUTPUT -- nvarchar(2000)
select @pErrMessage 


*/
	--@pAgentCode	NVARCHAR(20),
	@pAgentCodeIn varchar(14),
	@pEffYearMth VARCHAR(6) = '',
	@pCheckDnLv CHAR(1) = '',
	@pPreview CHAR(1) = '', --Y/N,  Y不會更新, N更新,  只有N時才會真正Update db
	@pUpdBy BIGINT,
	@pDnLine VARCHAR(1) OUTPUT,
	@pRtn int output,
	@pErrMessage nvarchar(2000) OUTPUT
    /*
	--2020-07-28_17:57:00 Fix  系統支援工具Bug 假設A係B既下線，A己經停用左，而家要停用埋B，工具會提示有下線不能停用  & 餘額爲0的Data 不Show
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Create table #sAgentRec
    (		
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),     
	    wAgentCodeIn VARCHAR(14),
		wType NVARCHAR(15),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC (18,6) DEFAULT 0,
		wCanMove VARCHAR(1)
    );

	Create table #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Old	NVARCHAR(20),      
		wAgentCName	nvarchar(30),
		wLvlAgentCodeIn varchar(14)
	);
	---------------------------------------------------------------------------------------
	DECLARE @sBase INT, @sAgentCodeIn varchar(14), @sAgentCode_Old NVARCHAR(20),@sAgentCodeCVS NVARCHAR(20),
			@sSettleStartDateTime DATETIME2, @sSettleEndDateTime DATETIME2, @sSettleYear VARCHAR(4), @sSettleMth VARCHAR(2), @sSettleYearMth VARCHAR(6),
			@sRtn INT, @sErrMessage NVARCHAR(2000)

	Set @sBase = 10000;

	IF (@pAgentCodeIn != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode_Old=wAgentCode_Old 
		FROM mAgent WHERE wType='AGENT' AND wStatus In ('A', 'I') AND wAgentCodeIn=@pAgentCodeIn
	END
	--ELSE BEGIN
	--	IF (@pAgentCode != '') BEGIN	
	--		SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode_Old=wAgentCode_Old 
	--		FROM mAgent WHERE wType='AGENT' AND  (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode) And wStatus In ('A', 'I')	
	--	END
	--END

	---------------------------------------------------------------------------------------
	---- Checking
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	IF (@sAgentCodeIn = '' OR　(SELECT count(*) FROM mAgent WHERE wAgentCodeIn=@sAgentCodeIn And wType='AGENT' And wStatus IN ('A', 'I')) != 1) BEGIN		
		SET @pRtn = 1
		SET @pErrMessage = 'Agent Not Found by AgentCodeIn : ' + @sAgentCodeIn
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END

	IF ((SELECT COUNT(*) FROM mAgent WHERE wAgentCodeIn=@sAgentCodeIn And wType IN ('AGENT', 'AUTH') And wStatus IN ('A', 'I')) > 1) BEGIN
		SET @pRtn = 2
		SET @pErrMessage = 'More than 1 agent returned'
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END
	
	IF (LEN(@pEffYearMth) <> 6) BEGIN
		SET @pRtn = 1
		SET @pErrMessage = 'Invalid @pEffYearMth'
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END

	IF(@pUpdBy != '') BEGIN
		IF (SELECT COUNT(1) FROM dbo.mUsr mu WHERE mu.RowID = @pUpdBy) <> 1 BEGIN
			SET @pRtn = 2
			SET @pErrMessage = 'No related user found'
			RAISERROR (@pErrMessage, 11, 1); GOTO spExit;
		END
	END

	---------------------------------------------------------------------------------------
	
	
	SELECT @sSettleStartDateTime = msp.wStartDateTime, @sSettleEndDateTime = msp.wEndDateTime,
	@sSettleYear = msp.wYear, @sSettleMth = msp.wMonth  , @sSettleYearMth = msp.wYear + msp.wMonth
	FROM dbo.eCompShift ecs
	INNER JOIN dbo.mSettlePeriod msp 
	ON msp.wCompNo = ecs.wCompNo
	AND ecs.wDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	SET @pEffYearMth = CASE WHEN ISNULL(@pEffYearMth,'') = '' THEN @sSettleYear + @sSettleMth ELSE @pEffYearMth END

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pEffYearMth ,4)
	SELECT @sMonth = RIGHT(@pEffYearMth, 2)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pEffYearMth, '01'))

	---------------------------------------------------------------------------------------
	IF (@pCheckDnLv = 'Y')
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			vs.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
			--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
			a.wCName, vs.wLvlAgentCodeIn
		FROM
			dbo.fnGetLevelListWithFilter(null, @pEffYearMth, 'N', 'N','',@sAgentCodeIn,0,'N') vs 
			inner join dbo.mAgent a on a.wAgentCodeIn = vs.wAgentCodeIn
				AND a.wStatus IN('A', 'I')  --2020-07-28_16:02:00 Fix  系統支援工具Bug 假設A係B既下線，A己經停用左，而家要停用埋B，工具會提示有下線不能停用
	END
	ELSE 
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
			--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
			a.wCName, a.wUpLvlAgentCodeIn
		FROM 
			dbo.mAgent a
		Where a.wAgentCodeIn = @sAgentCodeIn
	END

	IF(SELECT COUNT(*) FROM #sTmpLevelList stll) > 1 BEGIN
		SET @pDnLine = 1
	END
	ELSE
	BEGIN
		SET @pDnLine = 0
	END
	--Select * from #sTmpLevelList
	------------------------------------------------	
	-- IOU
	;WITH cteAllIOUTran AS (
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus FROM dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus FROM arch.vwIOUTran AS vit
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, 'IOU' as wType, i.wCurrCode, isnull(sum(i.wAmount - i.wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from cteAllIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wTranType In ('IO','SO','CIO','PO') And i.wStatus='O' AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 營運U
	;WITH cteAllSpecialIOUTran AS (
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus, wType FROM dbo.eSpecialIOUTran AS esit
	   UNION ALL
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus, wType FROM arch.vwSpecialIOUTran AS vsit
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'營運U' as wType, i.wCurrCode, isnull(sum(i.wAmount - i.wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from cteAllSpecialIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='Y' And i.wTranType In ('IO','SO','CIO','TSO') And i.wStatus='O'AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 海外U
	;WITH cteAllSpecialIOUTran AS (
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus, wType FROM dbo.eSpecialIOUTran AS esit
	   UNION ALL
	   SELECT wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wStatus, wType FROM arch.vwSpecialIOUTran AS vsit
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'海外U' as wType, i.wCurrCode, isnull(sum(i.wAmount - i.wTotSetAmt),0)/@sBase, 'Y' as wCanMove
			from cteAllSpecialIOUTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='F' And i.wTranType In ('IO','SO','CIO','TSO') And i.wStatus='O' AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 存卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'存卡' as wType, i.wCurrCode, isnull(sum(i.wStoreCashChip),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wStoreCashChip<>0 AND i.wAgentCodeIn=@sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 月息單
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'月息單' as wType, i.wCurrCode, isnull(sum(i.wMthInterestAmt),0)/@sBase, 'Y' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wMthInterestAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 股本
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'股本' as wType, i.wCurrCode, isnull(sum(i.wCapitalAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wCapitalAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 凍M卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'凍M卡' as wType, i.wCurrCode, isnull(sum(i.wFreezeAmt),0)/@sBase, 'Y' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wFreezeAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 食貨卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'食貨卡' as wType, i.wCurrCode, isnull(sum(i.wYellowAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wYellowAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 營運卡
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'營運卡' as wType, i.wCurrCode, isnull(sum(i.wOperateAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wOperateAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 凍結存款單
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'凍結存款單' as wType, i.wCurrCode, isnull(sum(i.wHoldChipAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wHoldChipAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 團M存款
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'團M存款' as wType, i.wCurrCode, isnull(sum(i.wGroupMarkerAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wHoldChipAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 海外股本
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'海外股本' as wType, i.wCurrCode, isnull(sum(i.wForeignCapitalAmt),0)/@sBase, 'N' as wCanMove
			from dbo.mAgentBal i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wForeignCapitalAmt<>0 AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 存單
	;WITH cteAllChipTran AS (
	   SELECT wCurrCode, wCashChip, wTotSetAmt_Cash, wAgentCodeIn, wType, wTranType, wStatus FROM dbo.eChipTran AS ect
	   UNION ALL
	   SELECT wCurrCode, wCashChip, wTotSetAmt_Cash, wAgentCodeIn, wType, wTranType, wStatus FROM arch.vwChipTran AS vct
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'存單' as wType, i.wCurrCode, isnull(sum(i.wCashChip - i.wTotSetAmt_Cash),0)/@sBase, 'Y' as wCanMove
			from cteAllChipTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wType='I' And i.wTranType='CS' And i.wStatus='O' AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 轉碼
	;WITH cteAllRollTran AS (
		  SELECT ert.wAgentCodeIn, ert.wTranNo, ert.wCurrCode FROM dbo.eRollTran AS ert
		  UNION ALL
		  SELECT vrt.wAgentCodeIn, vrt.wTranNo, vrt.wCurrCode FROM arch.vwRollTran AS vrt WHERE @sUseArch = 'Y'
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.wTranNo, ertd.wRolling, ertd.wYear, ertd.wMonth FROM dbo.eRollTranDtl AS ertd WHERE ertd.wYear + ertd.wMonth = @pEffYearMth
		  UNION ALL
		  SELECT vrtd.wTranNo, vrtd.wRolling, vrtd.wYear, vrtd.wMonth FROM arch.vwRollTranDtl AS vrtd WHERE @sUseArch = 'Y' AND vrtd.wYear = @sYear AND vrtd.wMonth = @sMonth
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'轉碼' as wType, rt.wCurrCode, isnull(sum(rd.wRolling),0)/@sBase, 'Y' as wCanMove
			from cteAllRollTranDtl rd 
				inner join cteAllRollTran rt on rt.wTranNo=rd.wTranNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=rt.wAgentCodeIn
			WHERE rd.wYear + rd.wMonth = @pEffYearMth AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, rt.wCurrCode
		HAVING isnull(sum(rd.wRolling),0) <> 0 
	
	SELECT @sUseArch = dbo.fnGetUseArch(@sSettleStartDateTime)

	-- 消費
	;WITH cteAllExpTran AS (
	   SELECT wCurCode, wAmount, wAgentCodeIn, wExpGroup, wCurDateTime FROM dbo.eExpTran AS eet
	   UNION ALL
	   SELECT wCurCode, wAmount, wAgentCodeIn, wExpGroup, wCurDateTime FROM arch.vwExpTran WHERE @sUseArch = 'Y'
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'Y' as wCanMove
			from cteAllExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wExpGroup != 'UO' 
			AND i.wCurDateTime BETWEEN @sSettleStartDateTime AND @sSettleEndDateTime AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode
		Having isnull(sum(i.wAmount),0)<>0

	-- 卡消費
	;WITH cteAllExpTran AS (
	   SELECT wCurCode, wAmount, wAgentCodeIn, wExpGroup, wCurDateTime FROM dbo.eExpTran AS eet
	   UNION ALL
	   SELECT wCurCode, wAmount, wAgentCodeIn, wExpGroup, wCurDateTime FROM arch.vwExpTran WHERE @sUseArch = 'Y'
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'卡消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'N' as wCanMove
			from cteAllExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where i.wExpGroup = 'UO' AND i.wCurDateTime BETWEEN @sSettleStartDateTime AND @sSettleEndDateTime AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode

	-- 欠前消費
	;WITH cteAllBFTran AS (
	   SELECT wCurrCode, wInAmt, wTotSetAmt, wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wCurrCode, wInAmt, wTotSetAmt, wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
	)
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'欠前消費' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'N' as wCanMove
			From cteAllBFTran i			
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where i.wActionType ='' And i.wItemGrp = 'BFEXP' And i.wStatus = 'O' AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 前食津
	;WITH cteAllBFTran AS (
	   SELECT wCurrCode, wInAmt, wTotSetAmt, wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wCurrCode, wInAmt, wTotSetAmt, wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod FROM arch.vwBFTran AS vbt
	)
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'前食津' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'Y' as wCanMove
			From cteAllBFTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where i.wActionType ='' And i.wItemGrp = N'DRINK' And i.wStatus = 'O' AND i.wExpirePeriod >= @sSettleYearMth AND v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 贈送積分
	;WITH cteAllBonusPoints AS (
		  SELECT wPoints, wSettlePoints, wAgentCodeIn FROM dbo.eBonusPoints AS ebp
		--   UNION ALL
		--   SELECT wPoints, wSettlePoints, wAgentCodeIn FROM arch.vwBonusPoints AS vbp
	)
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'贈送積分' as wType, 'HKD', isnull(sum(i.wPoints - isnull(i.wSettlePoints,0)),0)/@sBase, 'N' as wCanMove
			From cteAllBonusPoints i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			WHERE v.wAgentCodeIn = @sAgentCodeIn
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn

	-- M息
	;WITH cteAllIOUPenalty AS (
		  SELECT wCurrCode, wInAmt, wTotSettleAmt, wAgentCodeIn, wPeriodCodeIn, wItemType, wActionType, wStatus,
		  wDisable_Permanent, wDisable_Current FROM dbo.eIOUPenalty AS eip
		--   UNION ALL
		--   SELECT wCurrCode, wInAmt, wTotSettleAmt, wAgentCodeIn, wPeriodCodeIn, wItemType, wActionType, wStatus,
		--   wDisable_Permanent, wDisable_Current FROM arch.vwIOUPenalty AS vip
	)
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'M息' as wType, i.wCurrCode , isnull(sum(i.wInAmt - i.wTotSettleAmt),0)/@sBase, 'Y' as wCanMove
			From cteAllIOUPenalty i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			WHERE i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
				And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
				AND v.wAgentCodeIn = @sAgentCodeIn
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 月結單
	DECLARE @sFilterYearMth varchar(6) = FORMAT(DATEADD(MONTH,-6,GETDATE()),'yyyyMM')

	SELECT @sFilterYearMth = dbo.fnGetUseArch(CONCAT(@pEffYearMth, '01'))

	;WITH cteAllSettleTran AS (
		  SELECT wCurrCode, wCommissionCutoff, wAgentCodeIn, wYearMth, wStatus FROM dbo.eSettleTran AS est
		  UNION ALL
		  SELECT wCurrCode, wCommissionCutoff, wAgentCodeIn, wYearMth, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	)
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'月結單' as wType, i.wCurrCode, isnull(sum(i.wCommissionCutoff),0)/@sBase, 'N' as wCanMove
			From cteAllSettleTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			WHERE i.wStatus='O' And i.wCommissionCutoff >0 AND i.wYearMth > @sFilterYearMth AND v.wAgentCodeIn = @sAgentCodeIn
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	--/*

	
	IF(@pPreview = 'Y')
	BEGIN
		--SELECT wAgentCode, wAgentCName, wAgentCodeIn, wType, wCurrCode, wCanMove FROM #sAgentRec
			

		SELECT * FROM #sAgentRec sar 
			WHERE sar.wAmount <> 0 --2020-07-28_17:57:00 Fix  系統支援工具Bug 假設A係B既下線，A己經停用左，而家要停用埋B，工具會提示有下線不能停用  & 餘額爲0的Data 不Show

		--SELECT * FROM #sAgentRec INNER JOIN #sTmpLevelList ON #sAgentRec.wAgentCodeIn = wLvlAgentCodeIn
		--SELECT * FROM #sTmpLevelList
	END
	ELSE IF(@pPreview = 'N')
	BEGIN
	
		BEGIN TRY
			--Terminate Agent And related Authorizer acc
			UPDATE ma
			SET 
				ma.wStatus = 'T'
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @sAgentCodeIn OR ma.wUpLvlAgentCodeIn = @sAgentCodeIn
			AND (ma.wStatus = 'A' OR ma.wStatus = 'I')
			AND (ma.wType = 'AGENT' OR ma.wType = 'AUTH')

			--Terminate related Telebet Acc
			UPDATE mc2
			SET 
				mc2.wStatus = 'T'
			FROM dbo.mCustomer mc2
			WHERE mc2.wAgentCodeIn = @sAgentCodeIn


			SELECT wAgentCodeIn, ma.wAgentCode, wAgentCode_Old, wStatus FROM dbo.mAgent ma
			WHERE wAgentCodeIn = @sAgentCodeIn

			-- Sync with 黃黑系統
			SELECT @sAgentCodeCVS = sar.wAgentCode FROM #sAgentRec sar
			EXEC [util].[ResendBTMAgentAccountType] @sAgentCodeCVS
			------------------------------------------------

			------------------------------------------------
			---2019-04-26 Support tools log 經手人
			DECLARE	@pErrCode	INT = 0 ,@pErrMsg	NVARCHAR(200) ;
			DECLARE @sDataXmlNew xml,@sDataXmlOrg xml;
			DECLARE @sCompNo int,@sCageCodeIn varchar(14),@sRowID bigint;
			SELECT @sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn,@sRowID = RowID FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn
			SELECT @sDataXmlNew = (SELECT @sAgentCodeIn AS wAgentCodeIn,@sAgentCode_Old AS wAgentCode,@sCompNo AS wCompNo,@sCageCodeIn AS wCageCodeIn,@sRowID AS RowID,@pEffYearMth AS wEffYearMth FOR XML RAW('Record'), ROOT('DataSet'));
			--SELECT @sDataXmlNew;
			EXEC [spa].[WriteSupportToolsLog] 'DISABLE_AGENT','mAgent',@pUpdBy,@sDataXmlNew,null,NULL,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT


 		END TRY
		BEGIN CATCH
			IF ISNULL(@pRtn, 0) = 0 BEGIN
				SET @pRtn = 3
			END
			SET @pErrMessage = ERROR_MESSAGE()
			
			SELECT @pRtn, @pErrMessage
		END CATCH
	END

spExit:
	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL 
	DROP TABLE #sAgentRec
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
	DROP TABLE #sTmpLevelList

END


GO
