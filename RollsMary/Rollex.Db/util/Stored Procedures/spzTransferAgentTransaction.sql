
CREATE PROCEDURE [util].[spzTransferAgentTransaction]
(
	/*
		版面/Function: Check agent current outstanding transaction

		-- 此sp只轉換: IOU, 營運U, 海外U, 月息單, 存單, 轉碼, 消費, 凍M卡, 前食津, M息
		-- 需用人手轉換: 存卡, 欠前消費, 卡消費, 贈送積分
		-- 不會轉換: 會員卡, 場面輸贏數, 月結單, 批額, 戶口資料 
		-- 無Check: BPlay, ForeignPlay, OperatePlay, IOUBonus
	*/
	/*	
		-- Preview	
		exec util.spzTransferAgentTransaction '', '', 'AA1', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡,前食津,M息', '201310', 'N', '', 0, ''
		exec util.spzTransferAgentTransaction 'AA1', 'AA1', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201410', 'N', '', 0, ''		
		exec util.spzTransferAgentTransaction 'AA10', 'AA10', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201310', 'N', '', 0, ''		
		-- Process
		exec util.spzTransferAgentTransaction 'AA10', 'AA5', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201310', 'Y', '', 0, ''
	*/	
	/*
		DECLARE @sAgentCodeIn NVARCHAR(50) = ''
		DECLARE curData CURSOR FOR 
			select wAgentCodeIn from magent where wAgentCode like N'%舊%' And wStatus='A'
			--Order by wAgentCodeIn
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
            exec util.spzTransferAgentTransaction '', '', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡,前食津,M息', '201508', 'N', @sAgentCodeIn, 0, ''	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	*/

	@pOldAgentCode	as nvarchar(20),
	@pNewAgentCode	as nvarchar(20),
	@pUpperAgentCode as nvarchar(20),
	@pUpdateType as nvarchar(100),		-- IOU,營運,海外,月息單,存單,轉碼,消費,凍M卡
	--@pTransferMarker as nvarchar(1) = 'N',		-- IOU
	--@pTransferYellowMarker as nvarchar(1) = 'N',		-- 營運
	--@pTransferForeignMarker as nvarchar(1) = 'N',		-- 海外
	--@pTransferMthInterest as nvarchar(1) = 'N',	-- 月息單
	--@pTransferStore_I as nvarchar(1) = 'N',		-- 存單
	--@pTransferRolling as nvarchar(1) = 'N',		-- 轉碼	(need YearMth)
	--@pTransferExpense as nvarchar(1) = 'N',		-- 消費	(need YearMth)
	--@pTransferCapitalF as nvarchar(1) = 'N',	-- 凍M卡	
	@pYearMth varchar(6),						-- 201304
	@pIsUpdate as varchar(1) = 'N',
	@pAgentCodeInCheck as nvarchar(20) ='',
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	------------------------------------------------
	Create table #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),        
		wAgentCName	nvarchar(30),
		wLvlAgentCodeIn varchar(14)
	);
	Create table #sAgentRec
    (		
		--wRowId int identity(1,1) primary key,
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),     
	    wAgentCodeIn varchar(14),
		wType nvarchar(15),
		wCurrCode varchar(3),
		wAmount numeric (18,6) default 0,
		wCanMove varchar(1)
		--wMarker numeric (18,6) default 0,
		--wYellowMarker numeric (18,6) default 0,
		--wForeignMarker numeric (18,6) default 0,
		--wMthInterest numeric (18,6) default 0,
		--wStore_I numeric (18,6) default 0,
		--wRolling numeric (18,6) default 0,
		--wExpense numeric (18,6) default 0,
		--wCapitalF numeric (18,6) default 0
    );
	Create table #sUpdateTypeList (
		wType nvarchar(15)
	);
	------------------------------------------------
	Declare @sIsNormalFlow varchar(1)
	Insert into #sUpdateTypeList
		SELECT item FROM dbo.fnSplit(@pUpdateType, ',')
	SET @sIsNormalFlow = (CASE WHEN @pAgentCodeInCheck = '' THEN 'Y' ELSE 'N' END);
	
	------------------------------------------------	
	IF (@sIsNormalFlow = 'Y') BEGIN
		IF (@pUpperAgentCode != '' And (@pOldAgentCode !='' or @pNewAgentCode !='')) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'if input pUpperAgentCode, pOldAgentCode And pNewAgentCode must be empty'
			raiserror (@pErrMessage, 11, 1)
		END
		IF (@pUpperAgentCode ='' And (@pOldAgentCode ='' or @pNewAgentCode ='')) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'pOldAgentCode And pNewAgentCode must be input'
			raiserror (@pErrMessage, 11, 1)
		END
		IF (@pUpperAgentCode != '' And @pIsUpdate='Y') BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'if input pUpperAgentCode, pIsUpdate must be N'
			raiserror (@pErrMessage, 11, 1)
		END
	END
	if (@pYearMth = '') BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'YearMth must be input'
		raiserror (@pErrMessage, 11, 1)
	END
	------------------------------------------------
	Declare @pUpperAgentCount int, @sOldAgentCount int, @sOldAgentRid bigint, @sNewAgentCount int, @sBase int
	Declare @pUpperAgentCodeIn varchar(14)
	Declare @sOldAgentCodeIn varchar(14), @sNewAgentCodeIn varchar(14)
	Declare @sOldAgentCName nvarchar(30), @sNewAgentCName nvarchar(30)
	Set @sBase = 10000;
	---
	IF (@sIsNormalFlow = 'Y') BEGIN
		IF (@pUpperAgentCode != '') BEGIN
			Select @pUpperAgentCount = count(*), @pUpperAgentCodeIn = max(wAgentCodeIn) 
				From mAgent 
				Where wType ='AGENT' And wStatus In ('A','I') And (wAgentCode = @pUpperAgentCode or wAgentCode_Src = @pUpperAgentCode or wAgentCode_Old = @pUpperAgentCode)
			---
			IF (@pUpperAgentCount = 0) BEGIN
				set @pRtnCode = 2
				set @pErrMessage = 'Old Upper AgentCode Not found'
				raiserror (@pErrMessage, 11, 1)
			END
			---
			INSERT INTO #sTmpLevelList
				SELECT 
					vs.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
					,a.wCName, vs.wLvlAgentCodeIn
				FROM
					dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N','',@pUpperAgentCodeIn,0,'N') vs 
					inner join mAgent a on a.wAgentCodeIn = vs.wAgentCodeIn
		END
		ELSE BEGIN
			Select @sOldAgentCount = count(*), @sOldAgentCodeIn = max(wAgentCodeIn), @sOldAgentCName = max(wCName)  
				From mAgent 
				Where wType ='AGENT' And wStatus In ('A','I')
					And (wAgentCode = @pOldAgentCode or wAgentCode_Src = @pOldAgentCode or wAgentCode_Old = @pOldAgentCode)
			Select @sNewAgentCount = count(*), @sNewAgentCodeIn = max(wAgentCodeIn), @sNewAgentCName = max(wCName) 
				From mAgent a
				Where wType ='AGENT' And wStatus In ('A','I')
					And (wAgentCode = @pNewAgentCode or wAgentCode_Src = @pNewAgentCode	or wAgentCode_Old = @pNewAgentCode)
			---
			IF (@sOldAgentCount = 0 or @sNewAgentCount = 0) BEGIN
				set @pRtnCode = 2
				set @pErrMessage = 'Old/New AgentCode Not found (' + @pOldAgentCode +','+@pNewAgentCode +')'
				raiserror (@pErrMessage, 11, 1)
			END
			IF (@sOldAgentCount > 1 or @sNewAgentCount > 1) BEGIN
				set @pRtnCode = 3
				set @pErrMessage = 'Old/New AgentCode More Than One (' + @pOldAgentCode +','+@pNewAgentCode +')'
				raiserror (@pErrMessage, 11, 1)
			END
			---
			INSERT INTO #sTmpLevelList
				SELECT 
					a.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
					,a.wCName, a.wUpLvlAgentCodeIn
				FROM 
					mAgent a
				Where a.wAgentCodeIn = @sOldAgentCodeIn
		END
	END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			SELECT 
				a.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END)
				, a.wCName, a.wUpLvlAgentCodeIn
			FROM 
				mAgent a
			Where a.wAgentCodeIn = @pAgentCodeInCheck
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
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'轉碼' as wType, rt.wCurrCode, isnull(sum(rd.wRolling),0)/@sBase, 'Y' as wCanMove
			from eRollTranDtl rd 
				inner join eRollTran rt on rt.wTranNo=rd.wTranNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=rt.wAgentCodeIn
			Where rd.wYear+rd.wMonth =@pYearMth
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, rt.wCurrCode

	-- 消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'Y' as wCanMove
			from eExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where dbo.fnGetPeriodCodeInYearMth(i.wPeriodCodeIn, 'N', 'N')=@pYearMth And i.wExpGroup != 'UO'									
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode
		Having isnull(sum(i.wAmount),0)<>0

	-- 卡消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'卡消費' as wType, i.wCurCode, isnull(sum(i.wAmount),0)/@sBase, 'N' as wCanMove
			from eExpTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			Where dbo.fnGetPeriodCodeInYearMth(i.wPeriodCodeIn, 'N', 'N')=@pYearMth And i.wExpGroup = 'UO'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurCode

	-- 欠前消費
	Insert into #sAgentRec	
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'欠前消費' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'N' as wCanMove
			From eBFTran i			
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where (m.wYear + m.wMonth) <= @pYearMth 
				And i.wActionType ='' And i.wItemGrp = 'BFEXP' And i.wStatus = 'O'
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 前食津
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'前食津' as wType, i.wCurrCode, isnull(sum(i.wInAmt - isnull(i.wTotSetAmt,0)),0)/@sBase, 'Y' as wCanMove
			From eBFTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			Where (m.wYear + m.wMonth) <= @pYearMth 
				And i.wActionType ='' And i.wItemGrp = N'DRINK' And i.wStatus = 'O'
				And i.wExpirePeriod >= @pYearMth
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 贈送積分
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'贈送積分' as wType, 'HKD', isnull(sum(i.wPoints - isnull(i.wSettlePoints,0)),0)/@sBase, 'N' as wCanMove
			From eBonusPoints i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			WHERE  i.wYearMth >= @pYearMth
		Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn

	-- M息
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'M息' as wType, i.wCurrCode , isnull(sum(i.wInAmt - i.wTotSettleAmt),0)/@sBase, 'N' as wCanMove
			From eIOUPenalty i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
				inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
			WHERE  (i.wYearMth) <= @pYearMth
				And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
				--And i.wMType = 'IOU'
				And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	-- 月結單
	Insert into #sAgentRec
		Select v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, N'月結單' as wType, i.wCurrCode, isnull(sum(i.wCommissionCutOff),0)/@sBase, 'N' as wCanMove
			From eSettleTran i
				inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn
			WHERE i.wStatus='O' And i.wCommissionCutoff >0
			Group by v.wAgentCode, v.wAgentCName, v.wAgentCodeIn, i.wCurrCode

	--/*
	------------------------------------------------	
	DECLARE @sBeginTranCount INT
	IF (@pIsUpdate ='Y' And @sIsNormalFlow = 'Y') BEGIN
		-- skip RecalAgentIOU
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipRecalAgentIOU' as varbinary(128))
		set Context_info @sContext_info	

		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount
		---------------------------------
		BEGIN TRY
			BEGIN TRAN	
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = 'IOU') >0 BEGIN
				Update u Set wAgentCodeIn = @sNewAgentCodeIn,
							 wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From eIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn 
						  And (u.wRefNo In (Select wRefNo from eIOUTran 
											Where wTranType In ('IO','SO','CIO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select wIOURid from eiOUPenalty i 
											 Where i.wMType = 'IOU' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
								)
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'營運U') >0 BEGIN			
				Update u Set wAgentCodeIn = @sNewAgentCodeIn,
							 wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From eSpecialIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn And wType='Y' 
						  And (u.wRefNo In (Select wRefNo from eSpecialIOUTran 
											Where wType='Y' And wTranType In ('IO','SO','CIO','TSO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select wIOURid from eiOUPenalty i 
											 Where i.wMType = 'Y' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
							   )
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'海外U') >0 BEGIN			
				Update u Set wAgentCodeIn = @sNewAgentCodeIn,
							 wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From eSpecialIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn And wType='F'
						  And (u.wRefNo In (Select wRefNo from eSpecialIOUTran 
											Where wType='F' And wTranType In ('IO','SO','CIO','TSO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select wIOURid from eiOUPenalty i 
											 Where i.wMType = 'F' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
							   )
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'月息單') >0 BEGIN
				Update c Set wAgentCodeIn = @sNewAgentCodeIn
					From eCapitalTran c
					Where c.wAgentCodeIn = @sOldAgentCodeIn And wType='M'
						  And c.wRefNo In (Select wRefNo from eCapitalTran 
											Where wType='M' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
				--- update Old Agent mAgentBal-wMthInterestAmt
				;With TmpBal as (
					Select wAgentCodeIn, wCompNo, isnull(sum(wAmount - wTotSetAmt),0) as wMthInterest 
					from eCapitalTran 
					Where wType ='M' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn
					Group by wAgentCodeIn, wCompNo
				)
				Update b Set wMthInterestAmt=isnull(t.wMthInterest,0)
					from mAgentBal b Left join TmpBal t on t.wAgentCodeIn = b.wAgentCodeIn And t.wCompNo = b.wCompNo
					Where b.wAgentCodeIn=@sOldAgentCodeIn
				--- update New Agent mAgentBal-wMthInterestAmt
				;With TmpBal as (
					Select wAgentCodeIn, wCompNo, isnull(sum(wAmount - wTotSetAmt),0) as wMthInterest 
					from eCapitalTran 
					Where wType ='M' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sNewAgentCodeIn
					Group by wAgentCodeIn, wCompNo
				)
				Update b Set wMthInterestAmt=isnull(t.wMthInterest,0)
					from mAgentBal b Left join TmpBal t on t.wAgentCodeIn = b.wAgentCodeIn And t.wCompNo = b.wCompNo
					Where b.wAgentCodeIn=@sNewAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'存單') >0 BEGIN
				Update c Set wAgentCodeIn = @sNewAgentCodeIn
					From eChipTran c
					Where c.wAgentCodeIn = @sOldAgentCodeIn And wType='I'
						  And c.wRefNo In (Select wRefNo from eChipTran 
											Where wType='I' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'轉碼') >0 BEGIN	
				Update r Set wAgentCodeIn = @sNewAgentCodeIn
					From eRollTran r
					Where r.wAgentCodeIn = @sOldAgentCodeIn
						  And r.wTranNo In (Select rt.wTranNo from eRollTranDtl rd inner join eRollTran rt on rt.wTranNo=rd.wTranNo 
											 Where rd.wYear+rd.wMonth =@pYearMth And rt.wAgentCodeIn=@sOldAgentCodeIn Group by rt.wTranNo)
				---
				Update rd Set wAgentCodeIn = @sNewAgentCodeIn
					From eRollTranDtl rd
					Where rd.wYear+rd.wMonth =@pYearMth And rd.wAgentCodeIn=@sOldAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'消費') >0 BEGIN	
				Update e Set wAgentCodeIn = @sNewAgentCodeIn
					From eExpTran e
					Where e.wAgentCodeIn = @sOldAgentCodeIn And dbo.fnGetPeriodCodeInYearMth(e.wPeriodCodeIn, 'N', 'N') = @pYearMth And e.wExpGroup != 'UO'
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'凍M卡') >0 BEGIN	
				-- Header
				Update e Set wAgentCodeIn = @sNewAgentCodeIn
					From eCapitalTran e
					Where e.wAgentCodeIn = @sOldAgentCodeIn And wType = 'F'
				-- Detail
				Update e Set wAgentCodeIn = @sNewAgentCodeIn
					From eCapitalTranFreezeDtl e
					Where e.wAgentCodeIn = @sOldAgentCodeIn
				Update e Set wIOUAgentCodeIn = @sNewAgentCodeIn
					From eCapitalTranFreezeDtl e
					Where e.wIOUAgentCodeIn = @sOldAgentCodeIn And 
						wIOUType = 'IOU' And wIOURid In (Select RowID From eIOUTran Where wAgentCodeIn = @sNewAgentCodeIn)
				UPDATE t Set wAgentCodeIn = @sNewAgentCodeIn
					FROM eIOUPenaltyAgentDtlTran t 
					WHERE t.wAgentCodeIn = @sOldAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'前食津') >0 BEGIN	
				Update i Set wAgentCodeIn = @sNewAgentCodeIn
					From eBFTran i
						inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
					Where (m.wYear + m.wMonth) <= @pYearMth 
						And i.wActionType ='' And i.wItemGrp = 'DRINK' And i.wStatus = 'O'
						And i.wExpirePeriod >= @pYearMth
						And i.wAgentCodeIn = @sOldAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'M息') >0 BEGIN	
				Update i Set wAgentCodeIn = @sNewAgentCodeIn
					From eIOUPenalty i
						inner join mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
					Where (i.wYearMth) <= @pYearMth 
						And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
						And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
						And i.wAgentCodeIn = @sOldAgentCodeIn
			END

			-- RecalAgentIOU
			EXEC util.RecalAgentIOU @sOldAgentCodeIn
			EXEC util.RecalAgentIOU @sNewAgentCodeIn
			-------------------------------------------
			-- Add Log when update
			DECLARE @sContentNew	NVARCHAR(1000),
					@sUpdDt			DATETIME2(7),
					@sLogRtnCode	NVARCHAR(1000),
					@sLogErrMsg		NVARCHAR(1000)
			SET @sContentNew = 'pOldAgentCode:' + fns.ToString(@pOldAgentCode) + ','  + 
									'pOldAgentCodeIn:' + fns.ToString(@sOldAgentCodeIn) + ','  + 
									'pNewAgentCode:' + fns.ToString(@pNewAgentCode)  + ',' +
									'pNewAgentCodeIn:' + fns.ToString(@sNewAgentCodeIn) + ','  + 
									'pUpperAgentCode:' + fns.ToString(@pUpperAgentCode) + ','  + 
									'pUpdateType:' + fns.ToString(@pUpdateType) + ','  + 
									--'pTransferMarker: ' + fns.ToString(@pTransferMarker) + ',' +
									--'pTransferStore_I:' + fns.ToString (@pTransferStore_I)  + ',' +								
									--'pTransferRolling:' + fns.ToString(@pTransferRolling) + ',' +
									--'pTransferExpense:' + fns.ToString(@pTransferExpense) + ','  +
									'pYearMth:' + fns.ToString(@pYearMth) + ',' + 
									'pIsUpdate:' + fns.ToString(@pIsUpdate)
			SET @sUpdDt = GETDATE()
			--
			EXEC spa.WriteTableLog 10, N'1000000001', @sOldAgentCodeIn, @sOldAgentRid, N'spzTransferAgentTransaction', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
										   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
			-------------------------------------------
			set @pRtnCode = 0
			set @pErrMessage = ''			
			COMMIT	
		END TRY
		BEGIN CATCH
			DECLARE @error int, @message nvarchar(4000), @xstate int;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
-- select 6, @error, @message    

			IF @xstate = -1 BEGIN
				IF @sBeginTranCount = 0
					ROLLBACK;
				ELSE
					RAISERROR (@message, 11, 1)
			END

			IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
				ROLLBACK
			END

			set @pRtnCode = 1
			set @pErrMessage = @message
			GOTO spReturn;
		END CATCH
	END
	--*/
	Select * from #sAgentRec Order by wAgentCode, wCanMove desc, wType;

spReturn:
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL 
		DROP TABLE #sAgentRec
	IF OBJECT_ID('tempdb..#sUpdateTypeList') IS NOT NULL 
		DROP TABLE #sUpdateTypeList
		

END