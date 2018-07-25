SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spaOperateSettleProcess_Fix]
	/*
		客人上/下數=((轉碼*佣金率1.8/100)+上下數) * 成數
		公司上/下數=((轉碼*佣金率2.4/100)+上下數) * 成數
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec util.spaOperateSettleProcess_Fix 10, 850, null, 'N', @sRtnCode output , @sErrMessage output
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pOperateRID bigint,
	@pSettleDate datetime,
	@pIsProcess varchar(1),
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
		wAgentCodeIn varchar(14),		
		wCommRate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		wCapitalCurrCode varchar(3), 
		wCapitalCommission numeric(18,4) default 0,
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
		wMainComp bit,
		wType varchar(10)		--- CUST 客, COMP 公司, COMP_ALL 公司大數
    );
	----------------------------------------------------------------------------------------	
	--IF (Select count(*) From eOperateTranSettle Where wOperateTranRID = @pOperateRID) > 0 BEGIN
	--	set @pRtnCode = 0
	--	set @pErrMessage = 'OK'
	--	RETURN;
	--END
	----------------------------------------------------------------------------------------
	Declare @sTranDate datetime, @sMutiplyPercentage numeric(18,4), @sAgentCodeIn_Operate varchar(18)
	Declare @sCompCommRate numeric(18,4), @sCustCommRate numeric(18,4), @sGameSiteTax numeric(18,4)
	Declare @sCapitalCurrCode varchar(3), @sCustCurrCode varchar(3) --, @sCapitalFxRate numeric(18,4), @sCustFxRate numeric(18,4)
	Declare @sDefaultMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift nvarchar(1)
	Declare @sProc nvarchar(50) = 'eOperateSettleProcess_Fix'
	SET @sCurrentDt = GETDATE();
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, '')
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	-----------------------------------------------------------------------------------------------------------
    BEGIN TRY				
		--- Get TranDate
		Select @sTranDate = (Select wDate From eOperateTran Where RowID =  @pOperateRID)
		--- Get Default Company commission Rate
			-- Select @sCompCommRate = isnull(wValue, 2.4) from mSysTable Where wItemCode='OPERATE_COMPCOMMRATE'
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
					wCapitalFxRate, wCustFxRate, wCapitalFxRateDiv, wCustFxRateDiv
				From eOperateTranDtl
				Where wOperateTranRID = @pOperateRID
				Group by wOperateTranRID, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv
		)
		,TmpOperateComp as (
			Select @pOperateRID as wOperateTranRID, 'CUST' as wType, @sAgentCodeIn_Operate as wAgentCodeIn, null as wOperateCompRID, @sCustCommRate as wCommRate, 
					@sMutiplyPercentage as wRatio, 1 as wSign, 0 as wMain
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
				   @sCapitalCurrCode as wCapitalCurrCode, t.wCapitalFxRate, t.wCapitalFxRateDiv,
				   Round((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Comm,
				   Round(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign as wCapitalCurr_RealWinLoss,
				   @sCustCurrCode as wCustCurrCode, t.wCustFxRate, t.wCustFxRateDiv
			From TmpOperateComp oc
				Left Join TmpOperate t on t.wOperateTranRID = oc.wOperateTranRID 
		)	
		,TmpOperateWinLoss as (
			Select wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
					wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv,
					Round(wCapitalCurr_Comm * 
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)
								,0) as wCustCurr_Comm,
					Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv))
								,0) as wCustCurr_RealWinLoss,
					Round(wCapitalCurr_Comm *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)
								,0) as wHKD_Comm,
					Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv))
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
					 wRealWinLossDiffHKD = (Select sum(wRealWinLossHKD_Fin * (CASE WHEN wType='COMP' THEN -1 ELSE 1 END)) 
											  From #sSettleTran Where wType In ('COMP','COMP_ALL')),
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
		Declare @sUpdBy bigint,	@sSettleDateTime datetime2, @sDate datetime2, @sShift nvarchar(10)
		Select @sSettleDateTime = wSettleDateTime, @sDate = wDate, @sShift = wShift, @sUpdBy = wUpdBy
			From eOperateTranSettle Where wOperateTranRID = @pOperateRID And wType = 'COMP_ALL'
		IF (@pSettleDate is not null) BEGIN
			SET @sDate = @pSettleDate;
			SET @sShift = '3';
		END		
		--- Insert Transaction		
		IF (@pIsProcess = 'N') BEGIN
			Select RowID, wOperateTranRID, wCompNo, wCurDateTime, wDate, wShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wShare, wCommRate, 
					wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustRealWinLoss, wCommissionHKD, 
					wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD, wSettleDateTime, wType, wUpdBy, wUpdDt
				From eOperateTranSettle Where wOperateTranRID= @pOperateRID
			union all
			Select 0, wOperateTranRID, @pCompNo, @sSettleDateTime, @sDate, @sShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, 0, wCommRate, 
						wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD_Fin, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD,
						@sSettleDateTime, wType, @sUpdBy, @sCurrentDt
				From #sSettleTran
		END
		ELSE BEGIN
			BEGIN TRANSACTION	
			Delete From eOperateTranSettle Where wOperateTranRID = @pOperateRID
			--- Add Settle Record to Table eOperateTranSettle
			Insert into eOperateTranSettle 
					(wOperateTranRID, wCompNo, wCurDateTime, wDate, wShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wShare, wCommRate, 
						wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD,
						wSettleDateTime, wType, wUpdBy, wUpdDt)
				Select wOperateTranRID, @pCompNo, @sSettleDateTime, @sDate, @sShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, 0, wCommRate, 
						wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD_Fin, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD,
						@sSettleDateTime, wType, @sUpdBy, @sCurrentDt
				From #sSettleTran
			----- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (11, 2)
			--Update eOperateTranDtl Set wStatusOperate = '11', wStatusPlace = '2'
			--	Where wOperateTranRID = @pOperateRID And wStatusOperate = '10'
			----- Update wEndDate of eOperateTran
			Update eOperateTran Set wEndDate = @sDate Where RowID = @pOperateRID
			/*
			--- 更新營運單 (if loss)
			Declare @sAdjustAmt numeric(16, 4)
			SET @sAdjustAmt = (CASE WHEN @sCustRealWinLossHKD < 0 THEN @sCustRealWinLossHKD ELSE 0 END)
			Declare @sOperateTranSPIOURefNo varchar(15) = ''
			SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM eOperateTran WHERE RowID = @pOperateRID    
			-----
			UPDATE
				eSpecialIOUTran
			SET
				wAmount = @sAdjustAmt,
				wRemark = wRemark + '[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + '結算修改金額:' + CAST(@sCustRealWinLossHKD AS VARCHAR(50)) + ']' + CHAR(13),
				wStatus = (CASE WHEN @sAdjustAmt = 0 THEN 'C' ELSE 'O' END)
			WHERE
				wRefNo = @sOperateTranSPIOURefNo
			AND
				RIGHT(wTranType, 1) = 'O'
			*/
			--- Write Log
			DECLARE
				@sNow			DATETIME2 = GETDATE(),
				@sContentNew	NVARCHAR(MAX)
			SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ','  + 
								'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								'sShift:' + fns.ToString(@sSettleShift)  + ','  + 
								'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
								'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
								'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
								'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
								'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) 
        	EXEC spa.writeTableLog 10, N'1000000001', '', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			COMMIT
			----
			Select * from eOperateTranSettle Where wOperateTranRID= @pOperateRID
		END	
		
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
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<OperateRID:' + fns.ToString(@pOperateRID) + '>'
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output, @pErrMessage output
		
		RETURN -1
	END CATCH

	IF OBJECT_ID('tempdb..#sSettleTran') IS NOT NULL
		DROP TABLE #sSettleTran
END





GO
