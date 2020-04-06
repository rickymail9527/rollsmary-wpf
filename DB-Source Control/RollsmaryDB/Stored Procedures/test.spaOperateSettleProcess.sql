SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spaOperateSettleProcess]
	/*
		客人上/下數=((轉碼*佣金率1.8/100)+上下數) * 成數
		公司上/下數=((轉碼*佣金率2.4/100)+上下數) * 成數
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		/*
			select * from eoperateTran Where rowid = 109
			select * from eOperateTranComp Where wOperateTranRID = 109
			select * from eOperateTranDtl Where wOperateTranRID = 109
			select * from eOperateTranSettle Where wOperateTranRID = 109		
		*/
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec test.spaOperateSettleProcess 10, 1761, null, 'Y', 'Y', 0, @sRtnCode output , @sErrMessage output
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pOperateRID bigint,
	@pSettleDate datetime,
	@pIsSettle varchar(1) = 'N',
	@pIsReGen varchar(1)='N',
	@pUpdBy bigint,	
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	Create table #sSettleTran
    (
		wRowId int identity(1,1) primary key,
		wOperateTranRID bigint,
		wOperateCompRID bigint,
		wOperateCompDtlRID bigint,
		wAgentCodeIn varchar(18),		
		wCommRate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		wCapitalCurrCode nvarchar(5), 
		wCapitalCommission numeric(18,4) default 0,
		wCapitalRealWinLoss numeric(18,4) default 0,
		wCustCurrCode nvarchar(5), 
		wCustCommission numeric(18,4) default 0,
		wCustRealWinLoss numeric(18,4) default 0,
		wCommissionHKD numeric(18,4) default 0,
		wRealWinLossHKD numeric(18,4) default 0,
		wRealWinLossHKD_Fin numeric(18,4) default 0,
		wRealWinLossDiffHKD numeric(18,4) default 0,
		wCommissionDiffHKD numeric(18,4) default 0,
		wExchangeDiffHKD numeric(18,4) default 0,
		wMainComp bit,
		wType nvarchar(10)		--- CUST 客, COMP 公司, COMP_ALL 公司大數
    );
	----------------------------------------------------------------------------------------
	IF @pIsSettle = 'N' BEGIN   -- 暫時無用
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN;
	END
	IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID) > 0 And @pIsReGen = 'N' BEGIN
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN;
	END
	----------------------------------------------------------------------------------------
	Declare @sTranDate datetime, @sMutiplyPercentage numeric(18,4), @sAgentCodeIn_Operate varchar(18), @sOpearateRefNo nvarchar(20)
	Declare @sCompCommRate numeric(18,4), @sCustCommRate numeric(18,4), @sGameSiteTax numeric(18,4)
	Declare @sCapitalCurrCode nvarchar(5), @sCustCurrCode nvarchar(5) --, @sCapitalFxRate numeric(18,4), @sCustFxRate numeric(18,4)
	Declare @sDefaltMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift nvarchar(1), @sUpdBy bigint,	@sSettleDateTime datetime2
	Declare @sProc nvarchar(50) = 'eOperateSettleProcess'
	SET @sCurrentDt = GETDATE();
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)
	-- Get Current Date And Shift
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift
	IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID) > 0 BEGIN
		Select @sSettleDateTime = wSettleDateTime, @sSettleDate = wDate, @sSettleShift = wShift, @sUpdBy = wUpdBy
			From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType = 'COMP_ALL'
	END
	-- if parameter have settle Date, use it
	IF (@pSettleDate is not null) BEGIN
		SET @sSettleDate = @pSettleDate;
		SET @sSettleShift = '3';
	END
	-----------------------------------------------------------------------------------------------------------
    BEGIN TRY				
		--- Get TranDate
		Select @sTranDate = wDate, @sOpearateRefNo = wRefNo From eOperateTran Where RowID =  @pOperateRID
		--- Get Default Company commission Rate
			--Select @sCompCommRate = isnull(wValue, 2.4) from mSysTable Where wItemCode='OPERATE_COMPCOMMRATE'
		Select @sCompCommRate = isnull(wCompCommRate, 2.4) from eOperateTran Where RowID = @pOperateRID
		--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate
		Select Top 1 @sAgentCodeIn_Operate = wIntroducer,
					@sCustCommRate = isnull(wCommRate, 0), @sGameSiteTax = isnull(wGameSiteTax,0),
					@sCapitalCurrCode = isnull(wCapitalCurrCode, 'HKD'),  --@sCapitalFxRate = isnull(wCapitalFxRate,1), 
					@sCustCurrCode = isnull(wCustCurrCode, 'HKD'), --@sCustFxRate = isnull(wCustFxRate, 1),
					@sMutiplyPercentage = isnull(wMutiplyPercentage, 0)
			From eOperateTranDtl Where wOperateTranRID = @pOperateRID
			Order by wSeqNo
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
			Select @pOperateRID as wOperateTranRID, 'CUST' as wType, @sAgentCodeIn_Operate as wAgentCodeIn, null as wOperateCompRID, @sCustCommRate as wCommRate, 
					@sMutiplyPercentage as wRatio, 1 as wSign, 0 as wMain
			Union All
			Select @pOperateRID, 'OVERSEA', '', null, @sCompCommRate, @sMutiplyPercentage, -1 as wSign, 0 as wMain
				Where (Select count(*) From TmpOperate Where wHaveCapitalToCompExchangeDiff = 'Y' Or wHaveCustToCompExchangeDiff = 'Y') > 0
			Union All
			Select @pOperateRID, 'COMP_ALL', '', null, @sCompCommRate, @sMutiplyPercentage, -1 as wSign, 0 as wMain
			Union All  
			Select @pOperateRID, 'COMP', '', wOperateCompRID, @sCompCommRate, wRatio, -1 as wSign, c.wMain 
				From eOperateTranComp tc
				Left Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Where  wOperateTranRID = @pOperateRID
		)
		,TmpOperateCapitalCurr as (
			Select oc.wOperateTranRID, oc.wType, oc.wAgentCodeIn, oc.wOperateCompRID, oc.wCommRate, oc.wRatio, oc.wSign, oc.wMain,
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
				   Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign as wCapitalCurr_RealWinLoss,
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
						 ELSE Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END) as wCustFxRateDivRatio
				   ---
			From TmpOperateComp oc
				Left Join TmpOperate t on t.wOperateTranRID = oc.wOperateTranRID 
		)
		,TmpOperateWinLoss as (
			Select wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
					wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv,
					Round(wCapitalCurr_Comm * 
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
								wCapitalFxRateDivRatio
								,0) as wCustCurr_Comm,
					Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) *
								wCapitalFxRateDivRatio
								,0) as wCustCurr_RealWinLoss,
					Round(wCapitalCurr_Comm *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) as wHKD_Comm,
					Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) as wHKD_RealWinLoss
			From TmpOperateCapitalCurr
		)
		,TmpOperateWinLoss_Sum as (
			Select wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
					wCapitalCurrCode, Round(Sum(wCapitalCurr_Comm),0) as wCapitalCurr_Comm, Round(Sum(wCapitalCurr_RealWinLoss),0) as wCapitalCurr_RealWinLoss,
					wCustCurrCode, Round(Sum(wCustCurr_Comm),0) as wCustCurr_Comm, Round(Sum(wCustCurr_RealWinLoss),0) as wCustCurr_RealWinLoss,
					Round(Sum(wHKD_Comm),0) as wHKD_Comm, Round(Sum(wHKD_RealWinLoss),0) as wHKD_RealWinLoss
			From TmpOperateWinLoss
			Group by wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, wCapitalCurrCode, wCustCurrCode			
		)
		Insert into #sSettleTran (wOperateTranRID, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, 
		   						  wCustCurrCode, wCustCommission, wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, wMainComp, wType)
			Select wOperateTranRID, wOperateCompRID, null, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss, 
		   			wCustCurrCode, wCustCurr_Comm, wCustCurr_RealWinLoss, wHKD_Comm, wHKD_RealWinLoss, wMain, wType
				From TmpOperateWinLoss_Sum
				Order by wOperateTranRID, wOperateCompRID
		--- Round WinLose to Hundred Base
		Update s Set wRealWinLossHKD_Fin = Round(wRealWinLossHKD/100,0,0) * 100 From #sSettleTran s
		--- Calculate the Commission Diff And RealWinLoss Diff
		Declare @sMainOperateCompRID bigint
		SELECT @sMainOperateCompRID = (Select wOperateCompRID From #sSettleTran Where wMainComp =1)
		IF (@sMainOperateCompRID is null) BEGIN
			SET @sMainOperateCompRID = (Select top 1 wOperateCompRID From eOperateTranComp Where wOperateTranRID = @pOperateRID)
		END
		---
		Update s Set wCommissionDiffHKD = (Select abs(sum(wRealWinLossHKD_Fin)) From #sSettleTran Where wType In ('CUST','COMP_ALL')),
					 wRealWinLossDiffHKD = (Select sum(wRealWinLossHKD_Fin * (CASE WHEN wType IN ('OVERSEA','COMP') THEN -1 ELSE 1 END)) 
											  From #sSettleTran Where wType In ('OVERSEA', 'COMP' ,'COMP_ALL')),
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
			--Delete From eOperateTranSettle Where wOperateTranRID = @pOperateRID	
			----- Add Settle Record to Table eOperateTranSettle
			--Insert into eOperateTranSettle 
			--		(wOperateTranRID, wCompNo, wCurDateTime, wDate, wShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wShare, wCommRate, 
			--		 wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
			--		 wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD,
			--		 wSettleDateTime, wType, wUpdBy, wUpdDt)
			--	Select wOperateTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift, (CASE WHEN wType='OVERSEA' THEN 99999 ELSE wOperateCompRID END), 
			--		 wOperateCompDtlRID, wAgentCodeIn, 0, wCommRate, 
			--		 wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
			--		 wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD_Fin, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD,
			--		 @sSettleDateTime, wType, @sUpdBy, @sCurrentDt
			--	From #sSettleTran
			----- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (11, 2)
			--Update eOperateTranDtl Set wStatusOperate = '11', wStatusPlace = '2'
			--	Where wOperateTranRID = @pOperateRID And wStatusOperate = '10'
			----- Update wEndDate of eOperateTran
			--Update eOperateTran Set wEndDate = Convert(Date, @sSettleDate)
			--	Where RowID = @pOperateRID
			----/*
			----- 更新營運單 (if loss)
			--Declare @sAdjustAmt numeric(16, 4)
			--SET @sAdjustAmt = (CASE WHEN @sCustRealWinLossHKD < 0 THEN @sCustRealWinLossHKD * -1 ELSE 0 END)
			--Declare @sSpecialIOURID bigint
			--SELECT @sSpecialIOURID = RowID FROM eSpecialIOUTran WHERE wOperateRefNo = @sOpearateRefNo
			----SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM eOperateTran WHERE RowID = @pOperateRID    
			-------
			--UPDATE
   --             eSpecialIOUTran
   --         SET
			--	wAmountForeign = @sAdjustAmt,
   --             wAmount = @sAdjustAmt,
   --             wRemark = (CASE WHEN wRemark != '' THEN wRemark + CHAR(13) ELSE wRemark END) + 
			--			  '[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + '結算修改金額:' + CAST(@sAdjustAmt AS VARCHAR(50)) + ']',
			--	wCheckOutDateTime = @sSettleDate,
			--	wStatus = (CASE WHEN @sAdjustAmt = 0 THEN 'C' ELSE 'O' END)
   --         WHERE
   --             --wRefNo = @sOperateTranSPIOURefNo
			--	RowID = @sSpecialIOURID
   --         AND
   --             RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO' And wType ='Y'
			--*/
			--- Write Log
			--DECLARE
   --             @sNow			DATETIME2 = GETDATE(),
   --             @sContentNew	NVARCHAR(MAX)
   --         SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ','  + 
			--				   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
			--				   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
			--				   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
			--				   'sShift:' + fns.ToString(@sSettleShift)  + ','  + 
			--				   'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
			--				   'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
			--				   'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
			--				   'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
			--				   'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) 
   --     	EXEC spa.writeTableLog 10, '1000000001', '', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
		COMMIT
		/************************************************/
		/* RESULT */
		Select * from #sSettleTran
		
		----------------------------------------------------
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN 0        
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran		
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();

		--- Write Error Log
		--declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		--set @vLogInfo = '<OperateRID:' + fns.ToString(@pOperateRID) + '>'  + 
		--				'<IsSettle:' + fns.ToString(@pIsSettle) +'>'
		--exec spa.WriteErrorLog @sDefaltMainCompNo, @sDefaltMainCompNo, @sProc, @vLogInfo, @pRtnCode output, @pErrMessage output
		
		RETURN -1
	END CATCH

	IF OBJECT_ID('tempdb..#sSettleTran') IS NOT NULL
		DROP TABLE #sSettleTran

END



GO
