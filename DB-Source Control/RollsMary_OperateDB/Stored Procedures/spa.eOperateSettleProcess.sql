SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[eOperateSettleProcess](
	/*
		客人上/下數=((轉碼*佣金率1.8/100)+上下數) * 成數
		公司上/下數=((轉碼*佣金率2.4/100)+上下數) * 成數
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		/*
			-- select * from eoperatetran where wrefno='yta014044'
			select * from eoperateTran Where rowid = 34067
			select * from eOperateTranComp Where wOperateTranRID = 34067
			select * from eOperateTranDtl Where wOperateTranRID = 34067
			select * from eOperateTranSettle Where wOperateTranRID = 34067
			Select * from eOperateCompCredit 
				Where wOperateCompRID In (Select wOperateCompRID From eOperateTranComp Where wOperateTranRID=34072) 
				Order by wOperateCompRID, wCurDateTime desc
		*/
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		-- exec spa.eOperateSettleProcess 10, 34067, null, 'Y', 'N', 'Y', 0, @sRtnCode output , @sErrMessage output	-- Is Delete
		exec spa.eOperateSettleProcess 10, 34067, null, 'Y', 'Y', 'N', 0, @sRtnCode output , @sErrMessage output		-- Is Re-Gen
		Select @sRtnCode, @sErrMessage

		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		
		exec test.eOperateSettleProcess 10, 34277, null, 'Y', 'N', 'N', 0, @sRtnCode output , @sErrMessage output		
		Select @sRtnCode, @sErrMessage

		版面: 營運管理結算PopupOperateSettleView
	*/
	@pCompNo int,
	@pOperateRID bigint,
	@pSettleDate datetime,
	@pIsSettle varchar(1) = 'N',
	@pIsReGen varchar(1) = 'N',
	@pIsDelete varchar(1) = 'N',
	@pUpdBy bigint,	
	@pDefaultMainCompNo int,
	@pCurSettleDate datetime,
	@pSettleShift char(1),
	@pCompNoMain int,
	@pPeriodCodeIn varchar(14),
	@pShiftDate date,
	@pShift char(1),
	@pIsBPlayCutOff varchar(1) = 'N',
	@pCustRealWinLossHKD numeric(18,4) output,
	@pRtnSettleDate datetime output,
	@pOpearateRefNo varchar(20) output,
	@pMarkerDays int output,
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	print('--Start--')
	Create table #sSettleTran
    (
		wRowId int identity(1,1) primary key,
		wOperateTranRID bigint,
		wOperateCompRID bigint,
		wOperateCompDtlRID bigint,
		wAgentCodeIn varchar(14),		
		wCommRate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		wCapitalCurrCode varchar(3), 
		wCapitalCommission numeric(18,4) default 0,
		wCapitalRealWinLoss_Org numeric(18,4) default 0,
		wCapitalRealWinLoss numeric(18,4) default 0,
		wCustCurrCode varchar(3), 
		wCustCommission numeric(18,4) default 0,
		wCustRealWinLoss numeric(18,4) default 0,
		wCommissionHKD numeric(18,4) default 0,
		wRealWinLossHKD numeric(18,4) default 0,
		wRealWinLossHKD_Fin numeric(18,4) default 0,
		wRealWinLossDiffHKD numeric(18,4) default 0,
		wCommissionDiffHKD numeric(18,4) default 0,
		wExchangeDiffHKD numeric(18,4) default 0,
		wProfitRatio numeric(18,4) default 0,
		wMainComp bit,
		wType varchar(20)		--- CUST 客, COMP 公司, COMP_ALL 公司大數
    );
	--營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
	--Create table #sCreditTmpList
 --   (
	--	wRowId int identity(1,1) primary key,
	--	wOldCreditRID bigint,
	--	wOperateCompRID bigint,
	--	wCreditBal NUMERIC(18,4) default 0,
	--	wCapitalHKD NUMERIC(18,4) default 0,
	--	wRatio NUMERIC(18,4) default 0,
	--	wTranCreditUse NUMERIC(18,4) default 0,
	--	wOldRealWinLossHKD NUMERIC(18,4) default 0,
	--	wNewRealWinLossHKD NUMERIC(18,4) default 0,
	--	wNewCredit NUMERIC(18,4) default 0,
	--	wNewCreditBal NUMERIC(18,4) default 0
 --   );
	DECLARE @sOperateCapitalCurrTable TABLE(
		wSeqNo INT,
		wOperateTranRID BIGINT,
		wOperateTranDtlRID BIGINT,
		wOperateTranSettleDtlRID BIGINT,
		wSectionNo INT,
		wType VARCHAR(20),
		wAgentCodeIn VARCHAR(14),
		wOperateCompRID BIGINT,
		wCommRate NUMERIC(18,4),
		wRatio NUMERIC(18,10),
		wSign INT,
		wMain INT,
		wCapitalCurrCode VARCHAR(3),
		wCapitalFxRate NUMERIC(12,6),
		wCapitalFxRateDiv NUMERIC(12,6), 
		wCapitalFxRateDivRatio NUMERIC(12,6),
		wCapitalCurr_Comm NUMERIC(18,4),
		wCapitalCurr_RealWinLoss_Org NUMERIC(18,4),
		wCapitalCurr_RealWinLoss NUMERIC(18,4),
		wRolling NUMERIC(18,4),
		wWinLoss NUMERIC(18,4),
		wCustCurrCode VARCHAR(3),
		wCustFxRate NUMERIC(12,6),
		wCustFxRateDiv NUMERIC(12,6),
		wCustFxRateDivRatio NUMERIC(12,6),
		wProfitRatio NUMERIC(18,4),
		wAllCompCapitalCurr_Comm NUMERIC(18,4),
		wAllCompCapitalCurr_RealWinLoss_Org NUMERIC(18,4),
		wAllCompCapitalCurr_RealWinLoss NUMERIC(18,4),
		wCapitalCurr_CommDiff NUMERIC(18,4),
		wCapitalCurr_RealWinLossDiff NUMERIC(18,4)
	)

	CREATE TABLE #sSettleTranDtl
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wOperateTranDtlRID BIGINT,
		wSectionNo INT,
		wOperateTranSettleDtlRID BIGINT,
		wOperateCompRID BIGINT,
		wCapitalCommission NUMERIC(18,4) DEFAULT 0,
		wCommissionHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossDiffHKD numeric(18,4) default 0,--- 2017-3-11 eOperateTranSettleDtl加上wRealWinLossDiffHKD，wCommissionDiffHKD，wExchangeDiffHKD For Report差額 
		wCommissionDiffHKD numeric(18,4) default 0, --佣金差額 (HKD)
		wExchangeDiffHKD numeric(18,4) default 0,
		wRolling NUMERIC(18,4) DEFAULT 0,
		wWinLoss NUMERIC(18,4) DEFAULT 0,
		wType VARCHAR(20)
    );

	--為了不影響dbml的返回
	CREATE TABLE #sReturnExecProc
	(
		RowID BIGINT
	)
	----------------------------------------------------------------------------------------
	print(@pIsSettle)
	IF @pIsSettle = 'N' BEGIN   -- 暫時無用
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN;
	END
	IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType NOT LIKE 'TEMP_%') > 0 And (@pIsReGen = 'N' And @pIsDelete = 'N') BEGIN
		print('return ')
		print(@pOperateRID)
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN;
	END
	--IF (Select count(*) from eOperateTranDtl od inner join eOperateTran o on o.RowID = od.wOperateTranRID where wStatusOperate not in ('9','10', '11') and o.wRefNo = @pOpearateRefNo) > 0 BEGIN		
	--	set @pRtnCode = 1
	--	set @pErrMessage = N'有營運單未離場.'		
	--	RETURN;		
	--END	
	----------------------------------------------------------------------------------------
	Declare @sTranDate datetime, @sMutiplyPercentage numeric(18,4), @sAgentCodeIn_Operate VARCHAR(14), @sOpearateRefNo varchar(20)
	Declare @sCompCommRate numeric(18,4), @sCustCommRate numeric(18,4), @sGameSiteTax numeric(18,4)
	Declare @sCapitalCurrCode varchar(3), @sCustCurrCode varchar(3) --, @sCapitalFxRate numeric(18,4), @sCustFxRate numeric(18,4)
	Declare @sDefaultMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift nvarchar(1), @sUpdBy bigint,	@sSettleDateTime datetime2
	DECLARE @sAllCompCapitalCurr_Comm numeric(18,4), @sAllCompCapitalCurr_RealWinLoss_Org numeric(18,4), @sAllCompCapitalCurr_RealWinLoss numeric(18,4)
	Declare @s2499ModeOn nvarchar(1), @s2499Ratio numeric(18,4)
	Declare @sProc nvarchar(50) = 'OperateSettleProcess'
	Declare @sDefaultCutOffBase int, @sBPlayCutOffBase int
	SET @sCurrentDt = GETDATE();
	--SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pCompNo, '')
	-- Get Current Date And Shift	
	--SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sDefaultMainCompNo = @pDefaultMainCompNo
	SET @sSettleDate = @pCurSettleDate
	SET @sSettleShift = @pSettleShift
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	SET @s2499ModeOn = 'N';
	SET @s2499Ratio = 0.99;
	set @sDefaultCutOffBase=100
	set @sBPlayCutOffBase=10

	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift
	IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType NOT LIKE 'TEMP_%') > 0 BEGIN
		Select @sSettleDateTime = wSettleDateTime, @sSettleDate = wDate, @sSettleShift = wShift, @sUpdBy = wUpdBy
			From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType = 'COMP_ALL'
	END
	-- if parameter have settle Date, use it
	IF (@pSettleDate is not null And @pIsDelete = 'N') BEGIN
		SET @sSettleDate = @pSettleDate;
		SET @sSettleShift = '3';
	END	
	-----------------------------------------------------------------------------------------------------------
	DECLARE
		@sNow			DATETIME2 = GETDATE(),
		@sContentNew	NVARCHAR(MAX),
		@sTotalRolling	numeric(18,4),
		@sCommType		varchar(5)
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCompNoMain int, @sPeriodCodeIn varchar(14), @sShiftDate datetime2, @sShift VARCHAR(2), @sCurRowID int
	--SET @sCompNoMain = dbo.fnGetMainCompNo(null, 'mac01');
	--SELECT @sPeriodCodeIn = isnull(sp.wPeriodCodeIn, ''), @sShiftDate=cs.wDate, @sShift = cs.wShift  From mSettlePeriod sp
	--	inner Join eCompShift cs on cs.wCompNo=sp.wCompNo
	--	Where cs.wCompno= @sCompNoMain and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate
    SET @sShiftDate = @pShiftDate
	SET @sShift = @pShift
	SET @sCompNoMain = @pCompNoMain
	SET @sPeriodCodeIn = @pPeriodCodeIn
	--- Get TranDate
	Select @sTranDate = wDate, @sOpearateRefNo = wRefNo From eOperateTran Where RowID =  @pOperateRID	
	print('-1--')

    BEGIN TRY	
		--------------------------------------------------------------------
		--營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
		--- Find Current Credit	
		--;With cteCompLastCredit as (
		--	Select c.RowID, c.wOperateCompRID, c.wCreditBal from eOperateCompCredit c
		--		Where c.wStatus='O' And c.wOperateCompRID In (Select wOperateCompRID from eOperateTranComp Where wOperateTranRID=@pOperateRID)
		--)
		--Insert into #sCreditTmpList
		--		(wOldCreditRID, wOperateCompRID, wCreditBal, wCapitalHKD, wRatio, wTranCreditUse, wOldRealWinLossHKD, wNewRealWinLossHKD)
		--	Select cc.RowID, opc.wOperateCompRID, isnull(cc.wCreditBal,0) as wCreditBal, isnull(op.wCapitalHKD,0), isnull(opc.wRatio,0), 
		--			(CASE WHEN (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID)=0 Or @pIsDelete = 'Y'
		--				  THEN isnull((op.wCapitalHKD * oc.wCreditHoldMultiple * (opc.wRatio/100)),0) ELSE 0 END) as wTranCreditUse,  -- 三倍封頂
		--			isnull(ops.wRealWinLossHKD,0) as wOldRealWinLossHKD, 0 as wNewRealWinLossHKD
		--	From eOperateTran op
		--	Left Join eOperateTranComp opc on opc.wOperateTranRID=op.RowID
		--	Left Join eOperateTranSettle ops on ops.wOperateTranRID=op.RowID And ops.wType='COMP' And ops.wOperateCompRID = opc.wOperateCompRID
		--	LEFT JOIN mOperateComp oc ON oc.RowID = opc.wOperateCompRID
		--	Left Join cteCompLastCredit cc on cc.wOperateCompRID=opc.wOperateCompRID
		--	Where op.RowID=@pOperateRID

		--*************************************************************************************
		--- Delete Settlement
		print('--2---')
		IF (@pIsDelete = 'Y') BEGIN
			IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType NOT LIKE 'TEMP_%') > 0 BEGIN
				BEGIN TRANSACTION				
					------------------------
					--營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
					--- Update the Credit Table
					--Update c Set wNewCredit=((c.wOldRealWinLossHKD * -1)-c.wTranCreditUse+c.wNewRealWinLossHKD),
					--			 wNewCreditBal=(c.wCreditBal-c.wOldRealWinLossHKD-c.wTranCreditUse+c.wNewRealWinLossHKD)
					--	From #sCreditTmpList c 

					------
					------spaGetRowID 改成 GetRowID 后 需要循環來插入數據
					--DECLARE curCredit CURSOR FOR 
					--SELECT wRowId FROM #sCreditTmpList WHERE wNewCredit<>0
					--OPEN curCredit 
					--FETCH NEXT FROM curCredit INTO @sCurRowID
					--WHILE @@FETCH_STATUS = 0 BEGIN
					--	EXEC spa.GetRowID @sCompNoMain, 'eOperateCompCredit', @pReturnRID = @sRID output ;
					--	Insert into eOperateCompCredit
					--	(RowID, wOperateCompRID, wPeriodCodeIn, wDate, wCurDateTime, wCredit, wCreditBal, wStatus, wCurrCode, wFxRate, wCreditHKD, wCreditBalHKD, 
					--	 wUpdBy, wUpdDt, wRemark)
					--	Select @sRID, 
					--		c.wOperateCompRID, @sPeriodCodeIn, @sShiftDate, @sCurrentDt as wCurDateTime, 
					--		wNewCredit as wCredit, wNewCreditBal as wCreditBal, 'O' as wStatus, 'HKD' as wCurrCode, 1 as wFxRate, 
					--		wNewCredit as wCreditHKD, wNewCreditBal as wCreditBalHKD, @sUpdBy, @sCurrentDt, N'單號:'+ @sOpearateRefNo + N'- 刪除結算'
					--	From #sCreditTmpList c
					--	Where c.wRowId = @sCurRowID
					--	FETCH NEXT FROM curCredit INTO @sCurRowID
					--END 
					--CLOSE curCredit
					--DEALLOCATE curCredit
					
					------
					--Update eOperateCompCredit Set wStatus='C' Where RowID In (Select wOldCreditRID From #sCreditTmpList Where wNewCredit<>0)

					------------------------
					--- 刪除海外部的結算
					DELETE FROM eOperateTranSettleDtl WHERE wOperateTranRID = @pOperateRID AND wOperateCompRID = 99999
					--- Delete eOperateTranSettle Transcation
					Delete From eOperateTranSettle Where wOperateTranRID = @pOperateRID
					--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (10, 2)
					Update eOperateTranDtl Set wStatusOperate = '10', wStatusPlace = '2'
						Where wOperateTranRID = @pOperateRID And wStatusOperate = '11'
					--- Update wEndDate of eOperateTran
					Update eOperateTran Set wEndDate = null, wStatus='3'
						Where RowID = @pOperateRID
					-----
					SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ',' + 
									   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
									   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
									   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
									   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
									   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
									   'sShift:' + fns.ToString(@sSettleShift)
				COMMIT
				EXEC spa.writeTableLog 10, N'1000000001', N'', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
				--這裡只是為了dbml可以Get到
				SELECT DISTINCT od.RowID,od.wAgentCodeIn,od.wLastSectionNo
				FROM eOperateTran ot
				INNER JOIN eOperateTranDtl od on ot.RowID = od.wOperateTranRID and ot.wLastSeqNo = od.wSeqNo
				WHERE ot.RowID = @pOperateRID
				--刪除結算之後，需要重新變回臨時結算
				EXEC spa.eOperateTempSettleProcess @pCompNo, @pOperateRID, @sUpdBy, @pDefaultMainCompNo, @pCurSettleDate, @pSettleShift, @pRtnCode OUTPUT, @pErrMessage OUTPUT
				--ROLLBACK
			END
		END
		ELSE BEGIN			
			--- Get Total Rolling
			;WITH cteRolling AS (
				SELECT wOperateTranDtlRID,wSectionNo,wRolling
				FROM eOperateTranSettleDtl
				WHERE wOperateTranRID = @pOperateRID
				GROUP BY wOperateTranRID,wOperateTranDtlRID,wSectionNo,wRolling
			)

			SELECT @sTotalRolling = SUM(wRolling) FROM cteRolling

			--- Get Default Company commission Rate (if Rolling < 10萬, then Comp Commission is zero)
			Select @sCompCommRate = (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE isnull(wCompCommRate, 2.2) END) from eOperateTran Where RowID = @pOperateRID
			--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate (if Rolling < 10萬, then Cust Commission is zero)
			Select Top 1 @sAgentCodeIn_Operate = wIntroducer,
						@sCustCommRate = (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE isnull(wCommRate, 0) END), 
						@sGameSiteTax = isnull(wGameSiteTax,0),
						@sCapitalCurrCode = isnull(wCapitalCurrCode, 'HKD'),  --@sCapitalFxRate = isnull(wCapitalFxRate,1), 
						@sCustCurrCode = isnull(wCustCurrCode, 'HKD'), --@sCustFxRate = isnull(wCustFxRate, 1),
						--@sMutiplyPercentage = isnull(wMutiplyPercentage, 0),
						@sCommType = wCommType			-- 即出 2.4佣金, 扣1% profit for suncity if customer loss
				From eOperateTranDtl Where wOperateTranRID = @pOperateRID
				Order by wSeqNo

			--因為不同場有不同局了,所以拖數用回eOperateTranSettleDtl
			SELECT TOP 1 @sMutiplyPercentage = ISNULL(wMutiplyPercentage,0) 
			FROM eOperateTranSettleDtl 
			WHERE wOperateTranRID = @pOperateRID
			ORDER BY wSectionNo

			--- Checking
			IF (@sTranDate is null) BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Tran Date Not Find'
				raiserror (@pErrMessage, 11, 1)
			END
			IF (@sCapitalCurrCode is null Or @sCustCurrCode is null) BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Currency Info Not Find'
				raiserror (@pErrMessage, 11, 1)
			END
			IF (@sMutiplyPercentage = 0) BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Mulitiple Percentage must be greater than zero'
				raiserror (@pErrMessage, 11, 1)
			END

			/* 改為  OP#4531 每場有可以轉變佔成比例 Update on 2016-10-21
			--未改前的 Start
			--- Calculate the Real WinLose
			;With TmpOperate as (
				Select wOperateTranRID, sum(isnull(wRolling,0)) as wRolling, sum(isnull(wWinLoss,0)) as wWinLoss, 
						wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv,
						isnull(wCapitalToCompFxRate, wCapitalFxRate) as wCapitalToCompFxRate, 
						isnull(wCapitalToCompFxRateDiv, wCapitalFxRateDiv) as wCapitalToCompFxRateDiv,
						isnull(wCustToCompFxRate, wCustFxRate) as wCustToCompFxRate, 
						isnull(wCustToCompFxRateDiv, wCustFxRateDiv) as wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff or not
						(CASE WHEN wCapitalFxRate <> isnull(wCapitalToCompFxRate, wCapitalFxRate) Or 
								   wCapitalFxRateDiv <> isnull(wCapitalToCompFxRateDiv, wCapitalFxRateDiv) THEN 'Y' ELSE 'N' END) as wHaveCapitalToCompExchangeDiff,
						-- if CapitalToComp have exchange diff, then CustToComp no need to check, because can't have two exchange different
						(CASE WHEN wCapitalFxRate <> isnull(wCapitalToCompFxRate, wCapitalFxRate) Or 
								   wCapitalFxRateDiv <> isnull(wCapitalToCompFxRateDiv, wCapitalFxRateDiv) THEN 'N' ELSE 
								   (CASE WHEN wCustFxRate <> isnull(wCustToCompFxRate, wCustFxRate) Or
											 wCustFxRateDiv <> isnull(wCustToCompFxRateDiv, wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							END) as wHaveCustToCompExchangeDiff
					From eOperateTranDtl
					Where wOperateTranRID = @pOperateRID
					Group by wOperateTranRID, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv,
						isnull(wCapitalToCompFxRate, wCapitalFxRate), isnull(wCapitalToCompFxRateDiv, wCapitalFxRateDiv),
						isnull(wCustToCompFxRate, wCustFxRate),	isnull(wCustToCompFxRateDiv, wCustFxRateDiv)
			)		
			,TmpOperateComp as (
				Select 1 as wSeqNo, @pOperateRID as wOperateTranRID, 'CUST' as wType, @sAgentCodeIn_Operate as wAgentCodeIn, null as wOperateCompRID, @sCustCommRate as wCommRate, 
						@sMutiplyPercentage as wRatio, 1 as wSign, 0 as wMain				
				Union All
				Select 2 as wSeqNo, @pOperateRID, 'COMP_ALL', '', null, @sCompCommRate, @sMutiplyPercentage, -1 as wSign, 0 as wMain
				Union All  
				Select 3 as wSeqNo, @pOperateRID, 'COMP', '', wOperateCompRID, (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE tc.wCommRate END), wRatio, -1 as wSign, c.wMain 
					From eOperateTranComp tc
					Left Join mOperateComp c on c.RowID = tc.wOperateCompRID
					Where  wOperateTranRID = @pOperateRID
				Union All
				Select 4 as wSeqNo, @pOperateRID, 'OVERSEA', '', null, 2.4, @sMutiplyPercentage, -1 as wSign, 0 as wMain
					Where (Select count(*) From TmpOperate Where wHaveCapitalToCompExchangeDiff = 'Y' Or wHaveCustToCompExchangeDiff = 'Y') > 0
			)
			,TmpOperateCapitalCurr as (
				Select wSeqNo, oc.wOperateTranRID, oc.wType, oc.wAgentCodeIn, oc.wOperateCompRID, oc.wCommRate, oc.wRatio, oc.wSign, oc.wMain,
					   @sCapitalCurrCode as wCapitalCurrCode, 
					   ---
					   (CASE WHEN wType In ('CUST','COMP_ALL') THEN t.wCapitalFxRate 
							 WHEN wType='OVERSEA' THEN 
								 (CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
								  ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
							 ELSE t.wCapitalToCompFxRate END) as wCapitalFxRate,			
					   ---
					   t.wCapitalFxRateDiv,
					   (CASE WHEN wType In ('CUST','COMP_ALL') THEN 1
							 WHEN wType='OVERSEA' THEN
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
								 ELSE 1 - Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
							 ELSE Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END) as wCapitalFxRateDivRatio,							 			   
					   ---
					   Round((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Comm,
					   (Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) as wCapitalCurr_RealWinLoss_Org,
					   -- 即出, 2.4佣金, And customer loss, then 扣1% profit for suncity
					   (Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100) *
								(CASE WHEN @s2499ModeOn = 'Y' And wType = 'COMP' And @sCommType = 1 And --oc.wCommRate <>0 And 
									(Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
								 @s2499Ratio ELSE 1 END)
							,0) * oc.wSign) as wCapitalCurr_RealWinLoss,
					   t.wRolling, wWinLoss,
					   @sCustCurrCode as wCustCurrCode, 
					   ---
					   (CASE WHEN wType In ('CUST','COMP_ALL') THEN t.wCustFxRate 
							 WHEN wType='OVERSEA' THEN 
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToCompFxRate) THEN t.wCustToCompFxRate
								 ELSE (t.wCustFxRate - t.wCustToCompFxRate) END)
							 ELSE t.wCustToCompFxRate END) as wCustFxRate, 
					   ---
					   t.wCustFxRateDiv,
					   (CASE WHEN wType In ('CUST','COMP_ALL') THEN 1
							 WHEN wType='OVERSEA' THEN
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
								 ELSE 1 - Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
							 ELSE Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END) as wCustFxRateDivRatio,
					   ---
					   -- 即出, 2.4佣金, And customer loss, then 扣1% profit for suncity
					   (CASE WHEN @s2499ModeOn = 'Y' And wType = 'COMP' And @sCommType = 1 And --oc.wCommRate <>0 And 
							(Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
							 @s2499Ratio ELSE 1 END) as wProfitRatio
				From TmpOperateComp oc
					Left Join TmpOperate t on t.wOperateTranRID = oc.wOperateTranRID 
			)
			INSERT INTO @sOperateCapitalCurrTable(
					wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, 
					wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
					wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
					wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
					wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio
			)
			Select wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, 
					wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
					wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
					wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
					wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio
			From TmpOperateCapitalCurr

			--SELECT @sAllCompCapitalCurr_Comm = SUM(wCapitalCurr_Comm), 
			--	   @sAllCompCapitalCurr_RealWinLoss_Org= SUM(wCapitalCurr_RealWinLoss_Org), 
			--	   @sAllCompCapitalCurr_RealWinLoss= SUM(wCapitalCurr_RealWinLoss)
			--	   FROM @sOperateCapitalCurrTable
			--WHERE wType = 'COMP'

			--UPDATE @sOperateCapitalCurrTable
			--SET wCapitalCurr_Comm = @sAllCompCapitalCurr_Comm,
			--	wCapitalCurr_RealWinLoss_Org = @sAllCompCapitalCurr_RealWinLoss_Org,
			--	wCapitalCurr_RealWinLoss = @sAllCompCapitalCurr_RealWinLoss_Org
			--where wType = 'COMP_ALL'

			--End 未改前的
			*/			
				
			--改為  OP#4531 每場有可以轉變佔成比例 Update on 2016-10-21
			--- Calculate the Real WinLose
			;With TmpOperateDtl AS (
				SELECT otsd.wOperateTranDtlRID AS wOperateTranDtlRID, otsd.wSectionNo, otsd.wOperateTranRID, ISNULL(otsd.wRolling,0) AS wRolling, ISNULL(otsd.wWinLoss,0) AS wWinLoss, 
						otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv,
						ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) AS wCapitalToCompFxRate, 
						ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) AS wCapitalToCompFxRateDiv,
						ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate) AS wCustToCompFxRate, 
						ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv) AS wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff OR not
						(CASE WHEN otd.wCapitalFxRate <> ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) OR 
									otd.wCapitalFxRateDiv <> ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) THEN 'Y' ELSE 'N' END) AS wHaveCapitalToCompExchangeDiff,
						-- IF CapitalToComp have exchange diff, THEN CustToComp no need to check, because can't have two exchange different
						(CASE WHEN otd.wCapitalFxRate <> ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) OR 
									otd.wCapitalFxRateDiv <> ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) THEN 'N' ELSE 
									(CASE WHEN otd.wCustFxRate <> ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate) OR
												otd.wCustFxRateDiv <> ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							END) AS wHaveCustToCompExchangeDiff
					FROM eOperateTranSettleDtl otsd
					INNER JOIN eOperateTranDtl otd ON otd.RowID = otsd.wOperateTranDtlRID 
					WHERE otsd.wOperateTranRID = @pOperateRID
					GROUP BY otsd.wOperateTranDtlRID, otsd.wSectionNo, otsd.wOperateTranRID, ISNULL(otsd.wRolling,0), ISNULL(otsd.wWinLoss,0), 
						otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv,
						ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate), ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv),
						ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate),	ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv)
			)		
			,TmpOperateComp AS (
				SELECT 1 AS wSeqNo, @pOperateRID AS wOperateTranRID, 0 AS wOperateTranDtlRID, 0 AS wSectionNo, 0 AS wOperateTranSettleDtlRID, 'CUST' AS wType, @sAgentCodeIn_Operate AS wAgentCodeIn, NULL AS wOperateCompRID, @sCustCommRate AS wCommRate, 
						@sMutiplyPercentage AS wRatio, 1 AS wSign, 0 AS wMain				
				UNION All
				SELECT 2 AS wSeqNo, @pOperateRID, 0, 0, 0, 'COMP_ALL', '', NULL, @sCompCommRate, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain
				UNION All  
				SELECT 3 AS wSeqNo, @pOperateRID, otsd.wOperateTranDtlRID, otsd.wSectionNo, otsd.RowID, 'COMP', '', tc.wOperateCompRID, (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE tc.wCommRate END), tc.wRatio, -1 AS wSign, c.wMain 
					FROM eOperateTranComp tc
					INNER JOIN mOperateComp c ON c.RowID = tc.wOperateCompRID
					INNER JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tc.wOperateTranDtlRID AND otsd.wSectionNo = tc.wSectionNo AND otsd.wOperateCompRID = tc.wOperateCompRID
					WHERE  tc.wOperateTranRID = @pOperateRID
				UNION All
				--SELECT 4 AS wSeqNo, @pOperateRID, 0, 0, 0, 'TEMP_OVERSEA', '', NULL, 2.4, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain
				--	WHERE (SELECT COUNT(*) FROM TmpOperateDtl WHERE wHaveCapitalToCompExchangeDiff = 'Y' OR wHaveCustToCompExchangeDiff = 'Y') > 0
				SELECT 4 AS wSeqNo, @pOperateRID, tc.wOperateTranDtlRID, tc.wSectionNo, 0 AS wOperateTranSettleDtlRID, 'OVERSEA', '', NULL, 2.2, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain 
					FROM eOperateTranComp tc
					INNER JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tc.wOperateTranDtlRID AND otsd.wSectionNo = tc.wSectionNo AND otsd.wOperateCompRID = tc.wOperateCompRID
					WHERE  tc.wOperateTranRID = @pOperateRID AND (SELECT COUNT(*) FROM TmpOperateDtl WHERE wHaveCapitalToCompExchangeDiff = 'Y' OR wHaveCustToCompExchangeDiff = 'Y') > 0
					GROUP BY tc.wOperateTranDtlRID,tc.wSectionNo
			)
			,TmpOperateCapitalCurr AS (
				SELECT wSeqNo, oc.wOperateTranRID, t.wOperateTranDtlRID, oc.wOperateTranSettleDtlRID, t.wSectionNo,oc.wType, oc.wAgentCodeIn, oc.wOperateCompRID, oc.wCommRate, oc.wRatio, oc.wSign, oc.wMain,
						@sCapitalCurrCode AS wCapitalCurrCode, 
						---
						(CASE WHEN wType In ('CUST','COMP_ALL') THEN t.wCapitalFxRate 
								WHEN wType='OVERSEA' THEN 
									(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' OR (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
									ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
								ELSE t.wCapitalToCompFxRate END) AS wCapitalFxRate,			
						---
						t.wCapitalFxRateDiv,
						(CASE WHEN wType In ('CUST','COMP_ALL') THEN 1
								WHEN wType='OVERSEA' THEN
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' OR (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
									ELSE 1 - ROUND(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
								ELSE ROUND(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END) AS wCapitalFxRateDivRatio,							 			   
						---
						ROUND((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) AS wCapitalCurr_Comm,
						(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) AS wCapitalCurr_RealWinLoss_Org,
						-- 即出, 2.4佣金, AND customer loss, THEN 扣1% profit for suncity
						(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100) *
								(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
									(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
									@s2499Ratio ELSE 1 END)
							,0) * oc.wSign) AS wCapitalCurr_RealWinLoss,
						t.wRolling, wWinLoss,
						@sCustCurrCode AS wCustCurrCode, 
						---
						(CASE WHEN wType In ('CUST','COMP_ALL') THEN t.wCustFxRate 
								WHEN wType='OVERSEA' THEN 
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' OR (t.wCustFxRate = t.wCustToCompFxRate) THEN t.wCustToCompFxRate
									ELSE (t.wCustFxRate - t.wCustToCompFxRate) END)
								ELSE t.wCustToCompFxRate END) AS wCustFxRate, 
						---
						t.wCustFxRateDiv,
						(CASE WHEN wType In ('CUST','COMP_ALL') THEN 1
								WHEN wType='OVERSEA' THEN
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' OR (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
									ELSE 1 - ROUND(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
								ELSE ROUND(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END) AS wCustFxRateDivRatio,
						---
						-- 即出, 2.4佣金, AND customer loss, THEN 扣1% profit for suncity
						(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
							(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
								@s2499Ratio ELSE 1 END) AS wProfitRatio,

						(CASE WHEN wType = 'COMP' THEN ROUND((t.wRolling * ((oc.wCommRate - @sCustCommRate)/100)) * (oc.wRatio/100),0) ELSE 0 END) AS wCapitalCurr_CommDiff, --用於計算佣金差額，用公司的佣金率減去代理佣金佣金率
						(CASE WHEN wType = 'COMP' THEN (ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100) *
								(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
									(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
									@s2499Ratio ELSE 1 END)
							,0) * oc.wSign) ELSE 0 END) AS wCapitalCurr_RealWinLossDiff --這裡先為final，後面轉為HKD之後再update為Diff
				FROM TmpOperateComp oc
					LEFT JOIN TmpOperateDtl t ON t.wOperateTranRID = oc.wOperateTranRID AND (t.wOperateTranDtlRID = oc.wOperateTranDtlRID OR oc.wOperateTranDtlRID = 0) AND (t.wSectionNo = oc.wSectionNo OR oc.wSectionNo =0)
			)
			INSERT INTO @sOperateCapitalCurrTable(
				wSeqNo, wOperateTranRID, wOperateTranDtlRID,wOperateTranSettleDtlRID, wSectionNo,wType, wAgentCodeIn, wOperateCompRID, 
				wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
				wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
				wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
				wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
				wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
			)
			SELECT wSeqNo, wOperateTranRID, wOperateTranDtlRID,wOperateTranSettleDtlRID, wSectionNo,wType, wAgentCodeIn, wOperateCompRID, 
					wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
					wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
					wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
					wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
			FROM TmpOperateCapitalCurr
			--參考舊版，做相應的改變
			--update begin
			;WITH cteAllCompCapitalCurr AS(
				SELECT occ.wOperateTranDtlRID, occ.wSectionNo, SUM(wCapitalCurr_Comm) AS wAllCompCapitalCurr_Comm, 
					 SUM(wCapitalCurr_RealWinLoss_Org) AS wAllCompCapitalCurr_RealWinLoss_Org, 
					 SUM(wCapitalCurr_RealWinLoss) AS wAllCompCapitalCurr_RealWinLoss
					FROM @sOperateCapitalCurrTable occ
				WHERE wType = 'COMP'
				GROUP BY occ.wOperateTranDtlRID,occ.wSectionNo
			)
			UPDATE occ
			SET  occ.wCapitalCurr_Comm = accc.wAllCompCapitalCurr_Comm,
				 occ.wCapitalCurr_RealWinLoss_Org = accc.wAllCompCapitalCurr_RealWinLoss_Org,
				 occ.wCapitalCurr_RealWinLoss = accc.wAllCompCapitalCurr_RealWinLoss,
				 occ.wAllCompCapitalCurr_Comm = accc.wAllCompCapitalCurr_Comm,
				 occ.wAllCompCapitalCurr_RealWinLoss_Org = accc.wAllCompCapitalCurr_RealWinLoss_Org,
				 occ.wAllCompCapitalCurr_RealWinLoss = accc.wAllCompCapitalCurr_RealWinLoss
			FROM @sOperateCapitalCurrTable occ INNER JOIN
				 cteAllCompCapitalCurr accc ON accc.wOperateTranDtlRID = occ.wOperateTranDtlRID AND accc.wSectionNo = occ.wSectionNo	
			WHERE occ.wType = 'COMP_ALL'
			--update end
			--End 改為  OP#4531 每場有可以轉變佔成比例 Update on 2016-10-21
--select * from @sOperateCapitalCurrTable;return;
			;WITH TmpOperateCapitalCurr_Profit AS (
				SELECT wSeqNo, wOperateTranRID, wType, wOperateCompRID, 
						wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
						wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
						wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wOperateTranDtlRID, wSectionNo, 
						wOperateTranSettleDtlRID, wRolling, wWinLoss, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
				FROM @sOperateCapitalCurrTable
				UNION All
				SELECT 5 AS wSeqNo, wOperateTranRID, 'COMP_OPERATE' AS wType,wOperateCompRID,
						wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
						0 AS wCapitalCurr_Comm, 0 AS wCapitalCurr_RealWinLoss_Org, 
						wCapitalCurr_RealWinLoss_Org - wAllCompCapitalCurr_RealWinLoss AS wCapitalCurr_RealWinLoss, 
						wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wOperateTranDtlRID, wSectionNo, 
						wOperateTranSettleDtlRID, wRolling, wWinLoss, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
				FROM @sOperateCapitalCurrTable
				WHERE wType = 'COMP_ALL' AND (SELECT COUNT(*) FROM @sOperateCapitalCurrTable WHERE wType='COMP' AND wProfitRatio=@s2499Ratio) > 0
			)
			,TmpOperateWinLoss AS (
				SELECT wType, wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, wOperateCompRID, wCapitalCurr_Comm,
						ROUND(wCapitalCurr_Comm *
									dbo.fnZeroThanOneElseValue(p.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(p.wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(p.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(p.wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) AS wHKD_Comm,
						ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(p.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(p.wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(p.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(p.wCustFxRateDiv)) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) AS wHKD_RealWinLoss, p.wRolling, p.wWinLoss,
						ROUND(wCapitalCurr_CommDiff *
									dbo.fnZeroThanOneElseValue(otd.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(otd.wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) *
									1 * 1
									,0) AS wHKD_CommDiff,
						ROUND(((wCapitalCurr_RealWinLossDiff - (wCapitalCurr_RealWinLossDiff * (@sGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(otd.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(otd.wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv)) *
									1 * 1
									,0) AS wHKD_RealWinLossDiff
				FROM TmpOperateCapitalCurr_Profit p
				INNER JOIN dbo.eOperateTranDtl otd ON otd.RowID = p.wOperateTranDtlRID
			)

			INSERT INTO #sSettleTranDtl(wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, wOperateCompRID, wCapitalCommission, wCommissionHKD, wRealWinLossHKD, wRolling, wWinLoss, wType, wCommissionDiffHKD, wRealWinLossDiffHKD)
			SELECT wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, (CASE WHEN wType='OVERSEA' THEN 99999 ELSE wOperateCompRID END) AS wOperateCompRID, wCapitalCurr_Comm,ISNULL(wHKD_Comm,0) AS wCommissionHKD, ISNULL(wHKD_RealWinLoss,0) AS wRealWinLossHKD, wRolling, wWinLoss, wType, wHKD_CommDiff, ISNULL(wHKD_RealWinLossDiff,0) - ISNULL(wHKD_RealWinLoss,0) AS wRealWinLossDiffHKD --海外應該不需要顯示公司（HKD） 
			FROM TmpOperateWinLoss
			WHERE wType IN ('COMP','OVERSEA')

			;WITH TmpOperateCapitalCurr_Profit AS (
				SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
						wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
						wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
						wRolling, wWinLoss, 
						wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio
				FROM @sOperateCapitalCurrTable
				UNION All
				SELECT 5 AS wSeqNo, wOperateTranRID, 'COMP_OPERATE' AS wType, wAgentCodeIn, wOperateCompRID, wCommRate, 0 AS wRatio, wSign, wMain, 
						wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
						0 AS wCapitalCurr_Comm, 0 AS wCapitalCurr_RealWinLoss_Org, 
						wCapitalCurr_RealWinLoss_Org - wAllCompCapitalCurr_RealWinLoss AS wCapitalCurr_RealWinLoss, 
						wRolling, wWinLoss, 
						wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, (1-@s2499Ratio) AS wProfitRatio
				FROM @sOperateCapitalCurrTable
				WHERE wType = 'COMP_ALL' AND (SELECT COUNT(*) FROM @sOperateCapitalCurrTable WHERE wType='COMP' AND wProfitRatio=@s2499Ratio) > 0
		    )
-- select * from TmpOperateCapitalCurr_Profit;return;
			,TmpOperateWinLoss AS (
				SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
						wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
						wCustCurrCode, wCustFxRate, wCustFxRateDiv,
						ROUND(wCapitalCurr_Comm * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) AS wCustCurr_Comm,
						ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) *
									wCapitalFxRateDivRatio
									,0) AS wCustCurr_RealWinLoss,
						ROUND(wCapitalCurr_Comm *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) AS wHKD_Comm,
						ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) AS wHKD_RealWinLoss,
						wProfitRatio
				FROM TmpOperateCapitalCurr_Profit
		    )
-- Select * from TmpOperateWinLoss;return;	
            --插入eOperateTranSettle表的wCommRate(佣金率) 和 wRatio（佔成），因為每場的佔成和佣金率可以不同，所以這個佣金率和佔成其實是沒有意義的現在		
			,TmpOperateWinLoss_Sum AS (
				SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, SUM(wCommRate)/COUNT(wCommRate) AS wCommRate, SUM(wRatio)/COUNT(wRatio) AS wRatio, wSign, wMain, 
						wCapitalCurrCode, ROUND(SUM(wCapitalCurr_Comm),0) AS wCapitalCurr_Comm, 
						ROUND(SUM(wCapitalCurr_RealWinLoss_Org),0) AS wCapitalCurr_RealWinLoss_Org,
						ROUND(SUM(wCapitalCurr_RealWinLoss),0) AS wCapitalCurr_RealWinLoss,
						wCustCurrCode, ROUND(SUM(wCustCurr_Comm),0) AS wCustCurr_Comm, ROUND(SUM(wCustCurr_RealWinLoss),0) AS wCustCurr_RealWinLoss,
						ROUND(SUM(wHKD_Comm),0) AS wHKD_Comm, ROUND(SUM(wHKD_RealWinLoss),0) AS wHKD_RealWinLoss, wProfitRatio
				FROM TmpOperateWinLoss
				GROUP BY wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wSign, wMain, wCapitalCurrCode, wCustCurrCode, wProfitRatio		
				--合并不同局的wRatio
				--GROUP BY wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, wCapitalCurrCode, wCustCurrCode, wProfitRatio		
			)
--Select * from TmpOperateWinLoss_Sum;return;			
			INSERT INTO #sSettleTran (wOperateTranRID, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCommission, 
									wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, 
									wProfitRatio, wMainComp, wType)
			SELECT wOperateTranRID, wOperateCompRID, NULL, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org,
					wCapitalCurr_RealWinLoss, wCustCurrCode, wCustCurr_Comm, wCustCurr_RealWinLoss, wHKD_Comm, wHKD_RealWinLoss, wProfitRatio, wMain, wType
				FROM TmpOperateWinLoss_Sum
				ORDER BY wSeqNo, wOperateTranRID, wOperateCompRID;
--Select * from #sSettleTran;return;		
			--- Round WinLose to Hundred Base (Default)
			--Update s Set wRealWinLossHKD_Fin = Round(wRealWinLossHKD/100,0,0) * 100 From #sSettleTran s
			if isnull(@pIsBPlayCutOff,'N')='N'
				Update s Set wRealWinLossHKD_Fin = Round(wRealWinLossHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase From #sSettleTran s
			else
				Update s Set wRealWinLossHKD_Fin = Round(wRealWinLossHKD/(case when wType='CUST' then @sBPlayCutOffBase else @sDefaultCutOffBase end),0,0) * 
													(case when wType='CUST' then @sBPlayCutOffBase else @sDefaultCutOffBase end) From #sSettleTran s

			--2017-03-13 加上用于報表的各種差額
			Update std Set wCommissionDiffHKD = Round(std.wCommissionDiffHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase,
						   wRealWinLossDiffHKD = Round(std.wRealWinLossDiffHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase
		    FROM #sSettleTranDtl std

			--- Calculate the Commission Diff And RealWinLoss Diff
			Declare @sMainOperateCompRID bigint
			SELECT @sMainOperateCompRID = (Select wOperateCompRID From #sSettleTran Where wMainComp =1)
			IF (@sMainOperateCompRID is null) BEGIN
				SET @sMainOperateCompRID = (Select top 1 wOperateCompRID From eOperateTranComp Where wOperateTranRID = @pOperateRID)
			END
			---
			Update s Set wCommissionDiffHKD = (Select abs(sum(wRealWinLossHKD_Fin)) From #sSettleTran Where wType In ('CUST','COMP_ALL')),
						 wRealWinLossDiffHKD = (Select sum(wRealWinLossHKD_Fin * (CASE WHEN wType IN ('OVERSEA','COMP','COMP_OPERATE') THEN -1 ELSE 1 END)) 
												  From #sSettleTran Where wType In ('OVERSEA', 'COMP', 'COMP_OPERATE', 'COMP_ALL')),
						 wExchangeDiffHKD = 0
				From #sSettleTran s Where wOperateCompRID = @sMainOperateCompRID

			----------------------------------------------------
			Declare @sCustRealWinLossHKD numeric(18,4), @sCompRealWinLossHKD numeric(18,4), @sCommissionDiffHKD numeric(18,4)
			Declare @sRealWinLossDiffHKD numeric(18,4), @sExchangeDiffHKD numeric(18,4)
			Select @sCommissionDiffHKD = wCommissionDiffHKD, @sRealWinLossDiffHKD = wRealWinLossDiffHKD, @sExchangeDiffHKD = wExchangeDiffHKD
				From #sSettleTran Where wMainComp = 1
			Select @sCustRealWinLossHKD = wRealWinLossHKD_Fin From #sSettleTran Where wType = 'CUST'
			Select @sCompRealWinLossHKD = wRealWinLossHKD_Fin From #sSettleTran Where wType = 'COMP_ALL'
			----------------------------------------------------
			--- Insert Transaction
			BEGIN TRANSACTION				
				------------------------
				--營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
				--- Update the Credit Table
				--Update c Set wNewRealWinLossHKD= wRealWinLossHKD_Fin 
				--	From #sCreditTmpList c
				--	inner join #sSettleTran s on s.wOperateCompRID=c.wOperateCompRID And s.wType='COMP'
				--Update c Set wNewCredit=((c.wOldRealWinLossHKD * -1)+c.wTranCreditUse+c.wNewRealWinLossHKD),
				--		     wNewCreditBal=(c.wCreditBal-c.wOldRealWinLossHKD+c.wTranCreditUse+c.wNewRealWinLossHKD)
				--	From #sCreditTmpList c 
				----
		        ----改成 spaGetRowID 改成 GetRowID之後需要循環來插入數據
				--DECLARE curCredit CURSOR FOR 
				--SELECT wRowId FROM #sCreditTmpList WHERE wNewCredit <> 0
				--OPEN curCredit 
				--FETCH NEXT FROM curCredit INTO @sCurRowID
				--WHILE @@FETCH_STATUS = 0 BEGIN
				--	EXEC spa.GetRowID @sCompNoMain, 'eOperateCompCredit', @pReturnRID = @sRID output ;
				--	Insert into eOperateCompCredit
				--		(RowID, wOperateCompRID, wPeriodCodeIn, wDate, wCurDateTime, wCredit, wCreditBal, wStatus, wCurrCode, wFxRate, wCreditHKD, wCreditBalHKD, 
				--			wUpdBy, wUpdDt, wRemark, wOperateTranRID)
				--	select @sRID, c.wOperateCompRID, @sPeriodCodeIn, @sShiftDate, @sCurrentDt as wCurDateTime, 
				--			wNewCredit as wCredit, wNewCreditBal as wCreditBal, 'O' as wStatus, 'HKD' as wCurrCode, 1 as wFxRate, 
				--			wNewCredit as wCreditHKD, wNewCreditBal as wCreditBalHKD, @sUpdBy, @sCurrentDt, 
				--			N'單號:'+ @sOpearateRefNo +'- '+ 
				--				(CASE WHEN (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID) >0 THEN N'重新結算' ELSE N'結算' END),
				--			@pOperateRID
				--	From #sCreditTmpList c
				--	Where c.wRowId = @sCurRowID
				--	FETCH NEXT FROM curCredit INTO @sCurRowID
				--END 
				--CLOSE curCredit
				--DEALLOCATE curCredit
				------
				--Update eOperateCompCredit Set wStatus='C' Where RowID In (Select wOldCreditRID From #sCreditTmpList Where wNewCredit<>0)
					
				------------------------
				--- Delete Old Settle Record
				Delete From eOperateTranSettle Where wOperateTranRID = @pOperateRID	
				--- Add Settle Record to Table eOperateTranSettle
				DECLARE @sSettleCurrCode AS VARCHAR(3)

				SELECT TOP 1 @sSettleCurrCode = ISNULL(wSettleCurrCode,'HKD')  FROM eOperateTranDtl WHERE wOperateTranRID = @pOperateRID ORDER BY wSeqNo DESC


				
				Insert into eOperateTranSettle
						(wOperateTranRID, wCompNo, wCurDateTime, wDate, wShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wShare, wCommRate, 
						 wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						 wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD, wProfitRatio,
						 wSettleDateTime, wType, wUpdBy, wUpdDt,wSettleCurrCode,wSettleCommission,wSettleCommissionDiff,wSettleExchangeDiff,
						 wSettleRealWinLoss,wSettleRealWinLossDiff)
					Select wOperateTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift,
						 (CASE 
							WHEN wType='OVERSEA' THEN 99999 
							WHEN wType='COMP_OPERATE' THEN 99998 
							ELSE wOperateCompRID END) as wOperateCompRID, 						 
						 wOperateCompDtlRID, wAgentCodeIn, 0 as wShare, wCommRate, 
						 wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						 wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD_Fin, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD, wProfitRatio,
						 @sSettleDateTime, wType, @sUpdBy, @sCurrentDt,@sSettleCurrCode, wCommissionHKD ,
						 wCommissionDiffHKD ,wExchangeDiffHKD ,wRealWinLossHKD , wRealWinLossDiffHKD 
					From #sSettleTran

				--- 刪除海外部的結算
				IF (SELECT COUNT(1) FROM eOperateTranSettleDtl WHERE wOperateTranRID = @pOperateRID AND wOperateCompRID = 99999) > 0
				BEGIN
					DELETE FROM eOperateTranSettleDtl WHERE wOperateTranRID = @pOperateRID AND wOperateCompRID = 99999
				END

				DECLARE @sXMLStr XML
				SELECT @sXMLStr = (
					SELECT 0 AS wOperateTranSettleRID, @pOperateRID AS wOperateTranRID, wOperateTranDtlRID AS wOperateTranDtlRID, 
					@sCurrentDt AS wCurDateTime, wSectionNo, 99999 AS wOperateCompRID, 2.2 AS wCommRate, 
					@sMutiplyPercentage AS wRatio, @sMutiplyPercentage AS wMutiplyPercentage, wRolling, wWinLoss, 
					0 AS wCapital, 0 AS wCapitalTemp, 0 AS wCapitalTempSMS, '' AS wCapitalTempSMSStr, wCapitalCommission AS wCapitalCommission,
					wCommissionHKD, wRealWinLossHKD, @sUpdBy AS wUpdBy, @sCurrentDt AS wUpdDt, @sCurrentDt AS wSettleDateTime, wCommissionDiffHKD, wRealWinLossDiffHKD
					FROM #sSettleTranDtl
					WHERE wType = 'OVERSEA'		
					FOR XML RAW('Record'),ROOT('DataSet'));

				--PRINT(@sXMLStr)
				--把執行的結果放到臨時表是為了不影響dbml的返回
				INSERT INTO #sReturnExecProc EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr,'I',@pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;

				UPDATE otsd
				SET  otsd.wOperateTranSettleRID = ots.RowID, otsd.wCapitalCommission = ISNULL(std.wCapitalCommission,0), 
					 otsd.wCommissionHKD = ISNULL(std.wCommissionHKD,0), otsd.wRealWinLossHKD = ISNULL(std.wRealWinLossHKD,0),
					 otsd.wSettleDateTime = @sCurrentDt, otsd.wCommissionDiffHKD = ISNULL(std.wCommissionDiffHKD,0),
					 otsd.wRealWinLossDiffHKD = ISNULL(std.wRealWinLossDiffHKD,0),otsd.wExchangeDiffHKD = ISNULL(std.wExchangeDiffHKD,0)
				FROM eOperateTranSettleDtl otsd
				LEFT JOIN #sSettleTranDtl std ON otsd.wOperateTranDtlRID = std.wOperateTranDtlRID AND otsd.wSectionNo = std.wSectionNo AND otsd.wOperateCompRID = std.wOperateCompRID
				LEFT JOIN eOperateTranSettle ots ON ots.wType IN ('COMP','OVERSEA') AND ots.wOperateTranRID = otsd.wOperateTranRID  AND ots.wOperateCompRID = otsd.wOperateCompRID
				WHERE otsd.wOperateTranRID = @pOperateRID


				--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (11, 2)
				Update eOperateTranDtl Set wStatusOperate = '11', wStatusPlace = '2', wCommRate = @sCustCommRate, wUpdDt = @sCurrentDt
					Where wOperateTranRID = @pOperateRID And wStatusOperate In ('10', '11')
				--- Update wEndDate of eOperateTran
				Update eOperateTran Set wEndDate = Convert(Date, @sSettleDate), wCompCommRate = @sCompCommRate,
												wIsBPlayCutOff=isnull(@pIsBPlayCutOff,'N'), wStatus = '4' --已結算的wStatus要為4
					Where RowID = @pOperateRID

				--/*
				--- 營運單 [use credit & 現金〕
				--- 營運單暫存 [負數, if customer need return but not know which 單,need to add 暫存 and account will settle at morning〕
				--- 凍結單 [hold 存卡]
				Declare @sIOUAdjustAmt numeric(16, 4)
				Declare @sHoldAjustAmt numeric(16, 4)
				--Declare @sMarkerDays int
				SET @sIOUAdjustAmt = @sCustRealWinLossHKD * -1  -- if @@sOperateIOUAdjustAmt less than zero, mean 客人未取 otherwise 客人借貸
				SET @sHoldAjustAmt = (CASE WHEN @sCustRealWinLossHKD > 0 THEN 0 ELSE @sCustRealWinLossHKD * -1 END) -- if @@sOperateHoldAjustAmt =0, mean 客人win otherwise 客人lose
				SET @pMarkerDays = isnull((Select top 1 wTitle From mLookup Where wType='COMMTYPEDAY' And wCode = 	
										(select wCommType from eOperateTranDtl Where wOperateTranRID = @pOperateRID And wSeqNo = 1)),0);
                --R#32670  選擇其他時(mLookup天期=0), 可手入天期和佣金率 ,SO 天期直接從eOperateTranDtl 讀取 
                IF(@pMarkerDays = 0)
				BEGIN
					SELECT @pMarkerDays = ISNULL(wCommDay,0) FROM  eOperateTranDtl Where wOperateTranRID = @pOperateRID And wSeqNo = 1
				END
                SET @pRtnSettleDate = @sSettleDate
				SET @pOpearateRefNo = @sOpearateRefNo
                SET @pCustRealWinLossHKD = @sCustRealWinLossHKD

				-----------------------------------------------------
				--- Update 營運單
				--Declare @sSpecialIOURID bigint
				--SELECT @sSpecialIOURID = RowID FROM eSpecialIOUTran WHERE wOperateRefNo = @sOpearateRefNo And RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO'
				--IF (@sSpecialIOURID != null Or @sSpecialIOURID != 0) BEGIN
				--	--SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM eOperateTran WHERE RowID = @pOperateRID    
				--	-----
				--	UPDATE
				--		eSpecialIOUTran
				--	SET
				--	--	wCurrCode = 'HKD',
				--		wAmountForeign = @sIOUAdjustAmt,
				--		wFxRate = 1,
				--	--	wSettleCurrCode = 'HKD',
				--		--wFxRateHKD = 1,
				--		wAmountHKD = Round(@sIOUAdjustAmt * wFxRateHKD, 0),
				--		wAmount = @sIOUAdjustAmt,
				--		wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
				--				  N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
				--				  (CASE WHEN @sCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@sCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				--		wCheckOutDateTime = @sSettleDate,
				--		wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE @sMarkerDays END),
				--		wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
				--		wStatus = (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
				--		wTranType = (CASE WHEN @sIOUAdjustAmt < 0 THEN 'CWO' ELSE (CASE WHEN wTranType In ('CWO') THEN 'IO' ELSE wTranType END) END)
				--	WHERE
				--		--wRefNo = @sOperateTranSPIOURefNo
				--		RowID = @sSpecialIOURID
				--	AND
				--		RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO' And wType ='Y' AND wStatus = 'O'
				--END
				-----------------------------------------------------
				--- 凍結存單
				--Declare @sCapitalRID bigint
				--SELECT @sCapitalRID = RowID FROM eCapitalTran Where wOperateRefNo =  @sOpearateRefNo And wTranType like '%S%'
				--IF (@sCapitalRID != null Or @sCapitalRID != 0) BEGIN

				--	---- Jacky Edit for Insert to Replace Update

				--	--INSERT INTO eCapitalTran
				--	--(wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo)
				--	--SELECT
				--	--wCompNo,wCageCodeIn
				--	--,@sShiftDate as wDate
				--	--,DATEADD(HOUR,8,GETUTCDATE()) as wCurDateTime
				--	--,@sShift as wShift
				--	--,DATEADD(HOUR,8,GETUTCDATE()) as wOrgDate
				--	--,'CR'
				--	--,wAgentCodeIn,wDepositor,wRefNo,wChipCode
				--	--,wAmount
				--	--,wAmount_ToNew,wDayIssueInterest,wType
				--	--,'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + ' 結算金額:' + 
				--	--			  (CASE WHEN @sCustRealWinLossHKD <0 THEN '客下' ELSE '客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@sCustRealWinLossHKD/10000)) AS VARCHAR(50)) + '萬]' as wRemark
				--	--,wStatus
				--	--,DATEADD(HOUR,8,GETUTCDATE()) as wLastSettleDate
				--	--,wTotSetAmt
				--	--,@sPeriodCodeIn as wPeriodCodeIn
				--	--,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo
				--	--FROM eCapitalTran WHERE wOperateRefNo =  @sOpearateRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O'


				--	--UPDATE eCapitalTran SET wStatus = 'C' WHERE wOperateRefNo =  @sOpearateRefNo  AND wStatus = 'O'

				--	UPDATE
				--		eCapitalTran
				--	SET
				--		wAmount = @sHoldAjustAmt,
				--		--wGrpTotAmt
				--		wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
				--				  N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
				--				  (CASE WHEN @sCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@sCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				--		wStatus = (CASE WHEN @sHoldAjustAmt = 0 THEN 'C' ELSE 'O' END)
				--	WHERE
				--		RowID = @sCapitalRID AND wStatus = 'O'
				--END
				-----------------------------------------------------
				--*/
			COMMIT
			--- Write Log
				SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ','  + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  +								    
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)  + ','  + 
								   'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
								   'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
								   'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
								   'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
								   'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) + ','  + 
								   'sIOUAdjustAmt:' + fns.ToString(@sIOUAdjustAmt) + ','  + 
								   'sHoldAjustAmt:' + fns.ToString(@sHoldAjustAmt) + ',' +
								   'pIsBPlayCutOff:' +fns.ToString(@pIsBPlayCutOff)
        		EXEC spa.writeTableLog 10, N'1000000001', N'', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			--ROLLBACK
		END
		/************************************************/
		/* RESULT */
		 --Select * from #sSettleTran

		SELECT DISTINCT od.RowID,od.wAgentCodeIn,od.wLastSectionNo
		FROM eOperateTran ot
		INNER JOIN eOperateTranDtl od on ot.RowID = od.wOperateTranRID and ot.wLastSeqNo = od.wSeqNo
		WHERE ot.RowID = @pOperateRID

		----------------------------------------------------
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN 0        
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran	
		print('--- error')	
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();

		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<OperateRID:' + fns.ToString(@pOperateRID) + '>'  + 
						'<IsSettle:' + fns.ToString(@pIsSettle) +'>' +
						'<IsReGen:' + fns.ToString(@pIsReGen) +'>' +
						'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output, @pErrMessage output
		
		RETURN -1
	END CATCH

	IF OBJECT_ID('tempdb..#sSettleTran') IS NOT NULL
		DROP TABLE #sSettleTran
	--IF OBJECT_ID('tempdb..#sCreditTmpList') IS NOT NULL
	--	DROP TABLE #sCreditTmpList
	IF OBJECT_ID('tempdb..#sReturnExecProc') IS NOT NULL
		DROP TABLE #sReturnExecProc
	IF OBJECT_ID('tempdb..#sSettleTranDtl') IS NOT NULL
		DROP TABLE #sSettleTranDtl
		
END

GO
