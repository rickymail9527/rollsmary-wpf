SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetBPlaySettle]
	/*
		海外VERSION---

		客人上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率1.8/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)
		客人現金差額= 現金 * ExchangeRate Diff
		公司上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率2.4/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)		
		消費= 消費 * ExchangeRate
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		2020-04-24 OP#35022,加wYearMth字段，按週期設定

		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		--exec spa.SetBPlaySettle 10, 'BTA00088', null, 'Y', 'N', 'Y', 0, @sRtnCode output , @sErrMessage output	-- Is Delete
		exec spa.SetBPlaySettle 10, 'BTA00708', null, 'Y', 'Y', 'N', 0, @sRtnCode output , @sErrMessage output		-- Is Re-Gen
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pRefNo varchar(20),
	@pSettleDate datetime,
	@pIsSettle varchar(1) = 'N',
	@pIsReGen varchar(1)='N',
	@pIsDelete varchar(1)='N',
	@pUpdBy bigint	,
	@pIsByPassComm CHAR(1) = 'N',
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
		wSeqNo int,
		wType nvarchar(10),		--- CUST 客, CUST_CASH, CUST_EXP, CUST_TIPS, COMP_ALL 公司大數, COMP 公司/代理
		wBPlayTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wBPlayAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wFxRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		---
		wCapitalCurrCode varchar(3), 
		wCapitalCommission numeric(18,4) default 0,
		wCapitalDrink numeric(18,4) default 0,
		wCapitalExpense numeric(18,4) default 0,
		wCapitalCashOut numeric(18,4) default 0,
		wCapitalDiscountRebate numeric(18,4) default 0,
		wCapitalAirTicketRebate numeric(18,4) default 0,
		wCapitalRealWinLoss numeric(18,4) default 0,
		wCapitalTips numeric(18,4) default 0,
		---
		wCustCurrCode varchar(3), 
		wCustCommission numeric(18,4) default 0,
		wCustDrink numeric(18,4) default 0,
		wCustDiscountRebate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCustRealWinLoss numeric(18,4) default 0,
		---
		wSettleCurrCode varchar(3), 		
		wSettleCommission numeric(18,4) default 0,
		wSettleDrink numeric(18,4) default 0,
		wSettleExpense numeric(18,4) default 0,
		wSettleCashOut numeric(18,4) default 0,
		wSettleDiscountRebate numeric(18,4) default 0,
		wSettleAirTicketRebate numeric(18,4) default 0,
		wSettleRealWinLoss numeric(18,4) default 0,
		wSettleRealWinLoss_Fin numeric(18,4) default 0,
		wSettleRealWinLossDiff numeric(18,4) default 0,
		wSettleCommissionDiff numeric(18,4) default 0,
		wSettleDrinkDiff numeric(18,4) default 0,
		wSettleExchangeDiff numeric(18,4) default 0
		---
		--wCommissionHKD numeric(18,4) default 0,
		--wDrinkHKD numeric(18,4) default 0,
		--wRealWinLossHKD numeric(18,4) default 0,
		--wRealWinLossDiffHKD numeric(18,4) default 0,
		--wCommissionDiffHKD numeric(18,4) default 0,
		--wDrinkDiffHKD numeric(18,4) default 0,
		--wExchangeDiffHKD numeric(18,4) default 0		
    );	
	Create table #sBPlayTranDtl
    (
		wBPlayTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCustExtID nvarchar(50),
		wGameSiteTax numeric(18,4) default 0,
		wCustCommRate numeric(18,4) default 0,
		wCustDrinkRate numeric(18,4) default 0,
		wCustDiscountRebateRate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCompCommRate numeric(18,4) default 0,
		wCompDrinkRate numeric(18,4) default 0,
		wCompDiscountRebateRate numeric(18,4) default 0,		
		wCapitalCurrCode varchar(3),
		wCapitalFxRate numeric(18,4) default 0,
		wCustCurrCode varchar(3),
		wCustFxRate numeric(18,4) default 0,
		wStatusPlace nvarchar(5),
		wStatusBPlay nvarchar(5), 
		wRatio numeric(18,4) default 0,
		wCapitalType nvarchar(30),
		wGameSite int,
		wCurDateTime datetime2(7),
		wCustType nvarchar(2),
		wForeignCommRate numeric(18,4),
		wForeignType char(1),
		wAgentPaySettle char(1),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10), 
		wRewardCommRate NUMERIC(18,4)
	);
	Create table #sSpecialIOUUpdate
    (
		wBPlayTranRID bigint,
		wRefNo varchar(15),
		wSettleCurrCode varchar(3), 	
		wCustRealWinLoss numeric(18,4) default 0,
		wIOUAdjustAmt numeric(18,4) default 0,
		wHoldAjustAmt numeric(18,4) default 0,
		wMarkerDays numeric(18,4) default 0
	)
	Create table #sBPlayCapitalCurrTran
    (
		wSeqNo int,
		wBPlayTranRID bigint,
		wRefNo varchar(15),
		wTranDate datetime2(7),
		wType nvarchar(10),
		wAgentCodeIn varchar(14),
		wBPlayAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wGameSiteTax numeric(18,4) default 0, 
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		wCommRatio numeric(18,4) default 0,
		wSign int,
		wRolling numeric(18,4) default 0,
		wWinLoss numeric(18,4) default 0,
		wCapitalCurrCode varchar(3), 	
		wCapitalFxRate numeric(12,6) default 0,
		wCapitalFxRateDiv numeric(12,6) default 0,
		wCapitalFxRateDivRatio numeric(12,6) default 0,
		wCapitalCurr_Comm numeric(18,4) default 0,
		wCapitalCurr_Drink numeric(18,4) default 0,
		wCapitalCurr_Exp numeric(18,4) default 0,
		wCapitalCurr_CashOut numeric(18,4) default 0,
		wCapitalCurr_WinLossDiscountRebate numeric(18,4) default 0,
		wCapitalCurr_WinLossAfterDiscount numeric(18,4) default 0,
		wCapitalCurr_RealWinLoss numeric(18,4) default 0,
		wCapitalCurr_AirTicketRebate numeric(18,4) default 0,
		wCapitalCurr_Tips numeric(18,4) default 0,
		wCustCurrCode varchar(3),
		wCustFxRate numeric(12,6) default 0,
		wCustFxRateDiv numeric(12,6) default 0,
		wCustFxRateDivRatio numeric(12,6) default 0,
		wSettleCurrCode varchar(3),
		wFxRate numeric(12,6) default 0
	)

	CREATE TABLE #TmpChipI_Lst
	(
		wRefNo VARCHAR(15), 
		wAmount NUMERIC(18,4)
	);

	CREATE TABLE #tmpCommRateReWards (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wRollTypeCode VARCHAR(10),
		wPlayType VARCHAR(5),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wCommRate NUMERIC(18, 6),
		wDrinkRate NUMERIC(18, 6),
		wIsRewards VARCHAR(1),
		wIsDefault VARCHAR(1)
	); -- 禮遇金, Alfred 20180718
	----------------------------------------------------------------------------------------
	IF @pIsSettle = 'N' BEGIN   -- 暫時無用		
		set @pRtnCode = 0
		set @pErrMessage = 'OK'		
		RETURN;		
	END
  
	--SELECT 0 RETURN

	----------------------------------------------------------------------------------------
	Declare @sBPlayTranRID bigint 
	Declare @sDefaultMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift varchar(1), @sUpdBy bigint,	@sSettleDateTime datetime2
	Declare @sProc nvarchar(50) = 'SetBPlaySettle'
	DECLARE @sIsEasyBetRefNo CHAR(1) = 'N'
	DECLARE @sSettlePeriod varchar(6);
	DECLARE @sSCMCount INT = 0, @sSCMStart INT = 1, @sSCMRefNo VARCHAR(20) , @sSCMComp INT 

	--Special for hold capital tran	
	DECLARE @sPeriodCodeIn varchar(14), @sShiftDate DATETIME2, @sShift NVARCHAR(2), @sVoidRid NVARCHAR(20), @sSettleRealWinLoss NUMERIC(18,4)

	SET @sCurrentDt = DATEADD(HOUR,8,GETUTCDATE());
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	

	-- Get Current Date And Shift
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	
	
	SELECT @sBPlayTranRID = RowID From eBPlayTran where wRefNo = @pRefNo

	IF 
	(
	(SELECT COUNT(1) FROM dbo.eTelebetTranDtl ettd WHERE ettd.wBPlayRefNo = @pRefNo) > 0
	OR
	(SELECT COUNT(1) FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WHERE ttpti.RefNo = @pRefNo) > 0
	)
	BEGIN
		SET @sIsEasyBetRefNo = 'Y'
	END 

	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift

	-- if parameter have settle Date, use it
	IF (@pSettleDate is not null) BEGIN
		SET @sSettleDate = @pSettleDate;
		SET @sSettleShift = '3';
	END
	-----------------------------------------------------------------------------------------------------------
	DECLARE @sNow DATETIME2 = GETDATE(),
		@sContentNew NVARCHAR(MAX),
		@sBPlayRefNo VARCHAR(20),
		@sSettleYearMth VARCHAR(6),
		@sBPlayDate DATE        


    BEGIN TRY	
		
		--- Delete Settlement
		IF (@pIsDelete = 'Y' OR @pIsReGen = 'Y') BEGIN
			BEGIN TRANSACTION
  
				--Checking --------------------------------------------------------------------------------------------------------
  				
				SELECT @sSettleYearMth = wRollTranYearMth FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @pRefNo AND ISNULL(wRollTranYearMth,'') != '' AND wType != 'MTHCOMM_EB'
					
				-- In case null value
				IF (ISNULL(@sSettleYearMth,'') = '')
				BEGIN
					SELECT @sSettleYearMth = FORMAT(wDate,'yyyyMM') FROM dbo.eBPlayTran WHERE wRefNo = @sBPlayRefNo
				END                 

				IF ((SELECT COUNT(*) FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @pRefNo AND ISNULL(wSettleInstantTranNo,'') != '') > 0)
				BEGIN
					SET @pRtnCode = '667'
					SET @pErrMessage = N'記錄已被即出,不能刪除'
					RAISERROR (@pErrMessage, 16, 1);          
				END    

				IF ((SELECT COUNT(*) FROM dbo.eSettleTran st WHERE wYearMth = @sSettleYearMth AND wSettleLineGrp = '') > 0)
				BEGIN
					SET @pRtnCode = '668'
					SET @pErrMessage = N'已生成月結數據,不能刪除'
					RAISERROR (@pErrMessage, 16, 1);          
				END  

				----------------------------------------------------------------------------------------------------------

				Delete From eBPlayTranSettle Where wRefNo = @pRefNo AND wType != 'MTHCOMM_EB'

				--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (10, 2)
				Update eBPlayTranDtl Set wStatusBPlay = '10', wStatusPlace = '2'
				WHERE wStatusBPlay = '11' and wBPlayTranRID = @sBPlayTranRID
				
				--- Update wEndDate of eOperateTran
				Update eBPlayTran Set wEndDate = null, wStatus = '3'
				WHERE wRefNo = @pRefNo
					 
				
				UPDATE
					ep
				SET
					wStatus = CASE 
								WHEN wStatusBPlay = '1' OR (wStatusBPlay ='6' AND wStatusPlace='2') OR wStatusBPlay = '9' THEN '1' 
								WHEN wStatusBPlay BETWEEN 2 AND 5 OR (wStatusBPlay ='6' AND wStatusPlace='1') THEN '2'
								WHEN wStatusBPlay = '10' THEN '3'
								WHEN wStatusBPlay = '11' THEN '4' 
								ELSE '1' END
				FROM
					eBPlayTran ep
					LEFT JOIN eBPlayTranDtl epd on ep.RowID = epd.wBPlayTranRID
				WHERE ep.wRefNo = @pRefNo

				--DEL SCM SETTLE

				SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), * 
				INTO #sSCMBPlay_DEL
				FROM dbo.eSCMv3_BPlayTran 					
				WHERE wRefBPlayNo = @pRefNo									
										
				SELECT @sSCMCount = COUNT(*) FROM #sSCMBPlay_DEL

				WHILE (@sSCMStart <= @sSCMCount)		
				BEGIN

					SELECT @sSCMRefNo = wRefNo, @sSCMComp = wCompNo FROM #sSCMBPlay_DEL WHERE wRowNum = @sSCMStart

					EXEC spa.SetSCMv3_BPlaySettle @pCompNo = @sSCMComp,                         -- int
												@pRefNo = @sSCMRefNo,                         -- varchar(20)
												@pSettleDate = @pSettleDate, -- datetime
												@pIsSettle = @pIsSettle,                      -- varchar(1)
												@pIsReGen = @pIsReGen,                       -- varchar(1)
												@pIsDelete = @pIsDelete,                      -- varchar(1)
												@pUpdBy = @pUpdBy,                          -- bigint
												@pIsByPassComm = @pIsByPassComm,                  -- char(1)
												@pRtnCode = @pRtnCode OUTPUT,         -- int
												@pErrMessage = @pErrMessage OUTPUT    -- nvarchar(2000)
					IF	(@pRtnCode > 0 )
					BEGIN
						RAISERROR (@pErrMessage, 11, 1)
					END  
						
					SET @sSCMStart = @sSCMStart + 1  
				END


				-----
				SET @sContentNew = 'pRefNo:' + fns.ToString(@pRefNo) + ',' + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)
        		EXEC spa.writeTableLog 10, N'1000000001', N'', @sBPlayTranRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
									
			COMMIT
		END
  
		-------------Check Data---------------
		IF ((SELECT COUNT(1) FROM eBPlayTranSettle WITH (NOLOCK) Where wRefNo = @pRefNo AND wType != 'MTHCOMM_EB') > 0)
		BEGIN
	      	set @pRtnCode = 1
			set @pErrMessage = 'Already Settle'
			raiserror (@pErrMessage, 11, 1)
		END      

		IF EXISTS(SELECT 1 FROM dbo.eChipTran ect (NOLOCK) INNER JOIN dbo.eChipTranMapping ectm ON ectm.wChipTranRid = ect.RowID WHERE ectm.wRefNo = @pRefNo AND ect.wStatus = 'O' AND ect.wTranType = 'CS')
		BEGIN
		SET @pRtnCode = '200'
		SET @pErrMessage = N' 有存單未取 不能結算'
		RAISERROR (@pErrMessage, 16, 1);     
		END


		IF (@pIsDelete = 'N')
		BEGIN

			Update btd SET wUpdDt = @sNow, wUpdBy = @pUpdBy FROM eBPlayTran bt INNER JOIN eBPlayTranDtl btd ON bt.RowID = btd.wBPlayTranRID AND bt.wLastSeqNo = btd.wSeqNo WHERE bt.wRefNo = @pRefNo

			--OP#1324 全球B數偷食之A數月結佣金 2016-08-31
			-------------------------------------------------------------------------------------------------------
			DECLARE @sAgentCodeIn VARCHAR(14)
			,@sIsSecretPlay CHAR(1)
			,@sPlayType VARCHAR(10) = ''
			,@sLocationGrp VARCHAR(15) = ''
			,@sChipCode_A VARCHAR(10) = ''
			,@sCurrCode VARCHAR(3) = ''
			,@sSettleCompNo INT = @pCompNo
			,@sSettleCageCodeIn VARCHAR(14) = ''

			--轉場佣金問題

			SELECT @sAgentCodeIn = bt.wAgentCodeIn
			, @sIsSecretPlay = ISNULL(wIsSecretPlay,'N')
			, @sPlayType = btd.wPlayType
			, @sCurrCode = btd.wCustCurrCode			
			, @sSettleCompNo = bt.wCompNo
			, @sSettleYearMth = FORMAT(@sSettleDate,'yyyyMM') 
			, @sBPlayDate = CAST(bt.wCurDateTime AS DATE) 
			FROM eBPlayTran bt INNER JOIN eBPlayTranDtl btd ON bt.RowID = btd.wBPlayTranRID AND bt.wLastSeqNo = btd.wSeqNo WHERE bt.wRefNo = @pRefNo

			SELECT @sSettleCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sSettleCompNo AND mc.wCageCode = '001'
			SELECT @sPlayType = CASE WHEN mc.wLocationGrp IN ('mac01','kor01','aust01') THEN '' ELSE @sPlayType END , @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @sSettleCompNo  
			--轉場佣金問題
			SELECT @sChipCode_A = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @sPlayType AND mrc.wCurrCode = @sCurrCode AND mrc.wShowType = '' AND (mrc.wCompNoAvailable = '' OR mrc.wCompNoAvailable LIKE '%' + CONVERT(varchar(10),@sSettleCompNo) + '%')

			--************************************************************************
			--***************************偷食用回A 佣**********************************
			--*************B數偷食佣金率logic修改 如發現人手修改以人手修改為準************
			--************************************************************************
			IF (@sIsSecretPlay = 'Y' AND @pIsByPassComm = 'N') AND NOT EXISTS(SELECT 1 FROM dbo.eBPlayTranCommRateHistory ebptcrh WHERE ebptcrh.wRefNo = @pRefNo)
			BEGIN

				CREATE TABLE #tmpCommRate (
					wCompNo INT,
					wCageCodeIn VARCHAR(14),
					wRollTypeCode VARCHAR(10),
					wPlayType VARCHAR(5),
					wChipCode VARCHAR(10),
					wCurrCode VARCHAR(3),
					wAgentCodeIn VARCHAR(14),
					wLvlAgentCodeIn VARCHAR(14),
					wCommRate NUMERIC(18, 6),
					wDrinkRate NUMERIC(18, 6),
					wIsRewards VARCHAR(1),
					wIsDefault VARCHAR(1)
				)

				CREATE TABLE #tmpCommRateReal (
					wCompNo INT,
					wCageCodeIn VARCHAR(14),
					wRollTypeCode VARCHAR(10),
					wPlayType VARCHAR(5),
					wChipCode VARCHAR(10),
					wCurrCode VARCHAR(3),
					wAgentCodeIn VARCHAR(14),
					wLvlAgentCodeIn VARCHAR(14),
					wCommRate NUMERIC(18, 6),
					wDrinkRate NUMERIC(18, 6),
					wIsRewards VARCHAR(1),
					wIsDefault VARCHAR(1)
				)
				
				SELECT @sSettlePeriod = wYear + wMonth FROM dbo.mSettlePeriod msp WHERE @sSettleDate BETWEEN msp.wStartDate AND msp.wEndDate AND msp.wCompNo = @sSettleCompNo AND msp.wCageCodeIn = @sSettleCageCodeIn
				
				INSERT INTO #tmpCommRate
				EXEC spq.GetCommRate_BPlay @sSettleCompNo, @sSettleCageCodeIn, @sSettlePeriod, @sAgentCodeIn, @sAgentCodeIn, '', 'Y';

				-- Get Confirmed Rate
				;WITH cteRollingTypeCode AS (
					SELECT TOP 1 ertdr.wRollTypeCode
					FROM dbo.eRollTranDtlRatio ertdr
					INNER JOIN eRollTranDtlBPlay ertdbp
						ON ertdbp.wReferRID = ertdr.wReferRID
					WHERE ertdbp.wBPlayTranRefNo = @pRefNo
						AND (ertdr.wRollInput > 0 OR ertdr.wRollRatio > 0)
					GROUP BY ertdr.wRollTypeCode
				), cteCommRate AS (
					SELECT TOP 1 tcr.* FROM #tmpCommRate tcr
					INNER JOIN cteRollingTypeCode rtc
					ON tcr.wRollTypeCode = rtc.wRollTypeCode
					WHERE (tcr.wCurrCode = @sCurrCode OR tcr.wCurrCode = '')
					AND tcr.wCompNo = @sSettleCompNo		
					AND tcr.wPlayType = @sPlayType			
					AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')
					AND tcr.wIsRewards <> 'Y'
					AND (tcr.wCommRate > 0
					OR tcr.wDrinkRate > 0)
					ORDER BY tcr.wCommRate + wDrinkRate
				)

				INSERT INTO #tmpCommRateReal
				SELECT * FROM cteCommRate
				
				--偷食...食津變佣金
				UPDATE bt SET bt.wCompCommRate = tcr.wCommRate * 100 
				, bt.wCompDrinkRate = tcr.wDrinkRate * 100
				FROM eBPlayTran bt 
				INNER JOIN eBPlayTranDtl btd 
				ON bt.RowID = btd.wBPlayTranRID 
				INNER JOIN #tmpCommRateReal tcr
				ON (tcr.wCurrCode = @sCurrCode OR tcr.wCurrCode = '')
				--AND tcr.wRollTypeCode = CASE WHEN btd.wCapitalType = 'I' THEN 'I' ELSE 'C' END 
				AND tcr.wCompNo = @sSettleCompNo		
				AND tcr.wPlayType = @sPlayType			
				AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')	
				WHERE bt.wRefNo = @pRefNo

				UPDATE btd SET btd.wCommRate = tcr.wCommRate * 100 
				, btd.wDrinkRate = tcr.wDrinkRate * 100
				FROM eBPlayTran bt 
				INNER JOIN eBPlayTranDtl btd 
				ON bt.RowID = btd.wBPlayTranRID 
				INNER JOIN #tmpCommRateReal tcr
				ON (tcr.wCurrCode = @sCurrCode OR tcr.wCurrCode = '')
				--AND tcr.wRollTypeCode = CASE WHEN btd.wCapitalType = 'I' THEN 'I' ELSE 'C' END 
				AND tcr.wCompNo = @sSettleCompNo		
				AND tcr.wPlayType = @sPlayType			
				AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')	
				WHERE bt.wRefNo = @pRefNo


			END

			-------------------------------------------------------------------------------------------------------

			----------------------------------------------Start----------------------------------------------------

			--- Get Default Company commission Rate
				--Select @sCompCommRate = isnull(wValue, 2.4) from mSysTable Where wItemCode='BPlay_COMPCOMMRATE'			
			--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate
			Insert into #sBPlayTranDtl (wBPlayTranRID, wRefNo, wTranDate, wAgentCodeIn, wCustomerRID, wCustExtID, wGameSiteTax, 
									   wCustCommRate, wCustDrinkRate, wCustDiscountRebateRate, wCustAirTicketRebate,
									   wCompCommRate, wCompDrinkRate, wCompDiscountRebateRate,
									   wCapitalCurrCode, wCapitalFxRate, wCustCurrCode, wCustFxRate, 
									   wStatusPlace, wStatusBPlay, 
									   wRatio, 
									   wCapitalType, wGameSite, wCurDateTime,wCustType,wForeignCommRate,wForeignType,wAgentPaySettle,
									   wPlayType,wChipCode,wRewardCommRate)
			Select fd.wBPlayTranRID, f.wRefNo, fd.wDate, fd.wAgentCodeIn, f.wCustomerRID, f.wCustExtID, isnull(fd.wGameSiteTax,0) as wGameSiteTax,
				   isnull(fd.wCommRate, 0) as wCustCommRate, isnull(fd.wDrinkRate, 0) as wCustDrinkRate, isnull(fd.wDiscountRebateRate, 0) as wCustDiscountRebateRate, isnull(fd.wAirTicketRebate, 0) as wCustAirTicketRebate, 
				   isnull(f.wCompCommRate, 0) as wCompCommRate, isnull(f.wCompDrinkRate, 0) as wCompDrinkRate, isnull(f.wCompDiscountRebateRate, 0) as wCompDiscountRebateRate, 
				   isnull(fd.wCapitalCurrCode, 'HKD') as wCapitalCurrCode,  isnull(fd.wCapitalFxRate,1) as wCapitalFxRate, 
				   isnull(fd.wCustCurrCode, 'HKD') as wCustCurrCode, isnull(fd.wCustFxRate, 1) as wCustFxRate,
				   fd.wStatusPlace, fd.wStatusBPlay,
				   (Select isnull(sum(fa.wRatio + fa.wShareRatio),0) From eBPlayTranAgent fa Where fa.wBPlayTranRID = fd.wBPlayTranRID) as wRatio, 
				   wCapitalType, fd.wGameSite, f.wCurDateTime,fd.wCustType, isnull(f.wForeignCommRate,0),isnull(f.wForeignType,'N'),isnull(fd.wAgentPaySettle,'N'),
				   fd.wPlayType,fd.wChipCode, f.wRewardCommRate
				From eBPlayTranDtl fd 
				inner Join
				eBPlayTran f on f.RowID = fd.wBPlayTranRID
				Where  fd.wStatusBPlay In ('10','11') And fd.wStatusPlace = '2' And fd.wSeqNo = 1 and f.wRefNo = @pRefNo
				-- need to check status in 10 & 11, Because Bplay will update statusbplay to 11 before settle.......... 

--select t.wRefNo, td.* from #sBPlayTranDtl td inner join eBPlayTran t on t.RowID = td.wBPlayTranRID;return;
							
			--- Checking
			IF (Select count(*) From #sBPlayTranDtl Where wCapitalCurrCode is null Or wCustCurrCode is null) > 0 BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Currency Info Not Find'
				raiserror (@pErrMessage, 11, 1)
			END

			-- OP#6089 股東偷食佣金特別設定
			-- OP#19022 B數不全佔的佣金交收問題 2018-06-11
			-- 只要股東有佔就要計佣金...股東佣金為..股東+代理
			DECLARE @sCommRtnRate NUMERIC(12,6) = 0
			DECLARE @sIsParticipantRtn CHAR(1) = 'N'
			DECLARE @sLvlAgentCodeIn VARCHAR(14) = ''
			
			SELECT @sLvlAgentCodeIn = ISNULL(ebpta.wAgentCodeIn,'') 
					FROM #sBPlayTranDtl dtl
					INNER JOIN dbo.eBPlayTranAgent ebpta
						ON dtl.wBPlayTranRID = ebpta.wBPlayTranRID
				WHERE ebpta.wAgentCodeIn <> dtl.wAgentCodeIn
				AND ebpta.wParticipantName = ''
				AND ebpta.wRatio + ebpta.wShareRatio > 0
			
			SET @sIsParticipantRtn = CASE WHEN ISNULL(@sLvlAgentCodeIn,'') != '' THEN 'Y' ELSE 'N' END 

			IF (@sIsParticipantRtn = 'Y')
			BEGIN
				;WITH cteBPlayDtlAgent
				AS (
					SELECT SUM(ebpta.wRatio + ebpta.wShareRatio) AS wRatio
					FROM #sBPlayTranDtl dtl
					INNER JOIN dbo.eBPlayTranAgent ebpta
						ON dtl.wBPlayTranRID = ebpta.wBPlayTranRID
					WHERE ebpta.wParticipantName = ''
					)
				SELECT TOP 1 @sCommRtnRate = ISNULL(bs.wCommRate, 0) - ISNULL(bs.wForeignCommRate,0)
				FROM #sBPlayTranDtl dtl
				INNER JOIN dbo.mBPlayCapitalTypeMap bm
				ON dtl.wCapitalType = bm.wCapitalType
				INNER JOIN mBPlaySet bs
					ON dtl.wGameSite = bs.wCompNo
						AND dtl.wTranDate BETWEEN bs.wEffectDate AND ISNULL(bs.wExpireDate, @sNow)
						AND (
							dtl.wPlayType = bs.wPlayType
							OR ISNULL(bs.wPlayType,'ALL') = 'ALL'
							)
						AND bm.wCapitalType_Comm = bs.wCapitalType
						AND dtl.wCustType = bs.wCustType
						AND (dtl.wCapitalCurrCode = bs.wCurrCode
								OR ISNULL(bs.wCurrCode,'') = '')
						AND	dtl.wChipCode = bs.wChipCode
						AND bs.wYearMth = @sSettleYearMth   --2020-04-24 OP#35022,加wYearMth字段，按週期設定
				INNER JOIN cteBPlayDtlAgent ebpta
					ON  bs.wAgentRatio = ebpta.wRatio
			END

			--如果偷食要CHECK AGENT 同股東中間有冇人有佣金
			DECLARE @sSubComm TABLE  ( [wCompNo] int, [wCageCodeIn] varchar(14), [wAgentCodeIn] varchar(14), [wLvlAgentCodeIn] varchar(14), [wCommRate] decimal(18,6), [wDrinkRate] decimal(18,6), [wLevel] int )

			IF @sIsSecretPlay = 'Y' AND ISNULL(@sLvlAgentCodeIn,'') != ''
			BEGIN
				DECLARE @sRollTypeCode VARCHAR(5)
				;WITH cteRollTypeCode AS (
					SELECT TOP 1 ertdr.wRollTypeCode
					FROM dbo.eRollTranDtlRatio ertdr
					INNER JOIN eRollTranDtlBPlay ertdbp
						ON ertdbp.wReferRID = ertdr.wReferRID
					WHERE ertdbp.wBPlayTranRefNo = @pRefNo
						AND (ertdr.wRollInput > 0 OR ertdr.wRollRatio > 0)
					GROUP BY ertdr.wRollTypeCode
				)

				SELECT @sRollTypeCode = wRollTypeCode FROM cteRollTypeCode

				INSERT INTO @sSubComm
				EXEC spq.GetCommRateWithUpLvlAgent 
				   @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
				   @pLvlAgentCodeIn = @sLvlAgentCodeIn, -- varchar(14)
				   @pCompNo = @sSettleCompNo, -- int
				   @pCageCodeIn = @sSettleCageCodeIn, -- varchar(14)
				   @pYearMth = @sSettleYearMth, -- varchar(6)
				   @pRollTypeCode = @sRollTypeCode, -- varchar(10)
				   @pChipCode = @sChipCode_A, -- varchar(10)
				   @pCurrCode = @sCurrCode, -- varchar(3)
				   @pPlayType = @sPlayType, -- varchar(10)
				   @pGetCompDefault = 'Y' -- varchar(1)

				UPDATE @sSubComm SET wCommRate = wCommRate * 100, wDrinkRate = wDrinkRate * 100
			END

			--************************************************************************
			--************禮遇金, Alfred 20180718**************************************
			--************************************************************************
			IF (@sIsSecretPlay = 'Y' AND @sSettleCompNo In (51,55)) AND NOT EXISTS(SELECT 1 FROM dbo.eBPlayTranCommRateHistory ebptcrh WHERE ebptcrh.wRefNo = @pRefNo)
			BEGIN			

				SELECT @sSettlePeriod = wYear + wMonth FROM dbo.mSettlePeriod msp WHERE @sSettleDate BETWEEN msp.wStartDate AND msp.wEndDate AND msp.wCompNo = @sSettleCompNo AND msp.wCageCodeIn = @sSettleCageCodeIn;

				INSERT INTO #tmpCommRateReWards
				EXEC spq.GetCommRate_BPlay @sSettleCompNo, @sSettleCageCodeIn, @sSettlePeriod, @sAgentCodeIn, @sAgentCodeIn, '', 'Y', 'Y';

				DELETE FROM #tmpCommRateReWards WHERE wIsRewards != 'Y' OR wCurrCode != @sCurrCode OR wRollTypeCode != @sRollTypeCode OR wChipCode != @sChipCode_A OR wPlayType != @sPlayType;

				UPDATE #tmpCommRateReWards SET wCommrate = wCommRate * 100, wDrinkRate = wDrinkRate * 100;

				UPDATE bt SET bt.wRewardCommRate = wCommRate
				FROM eBPlayTran bt 
				INNER JOIN #tmpCommRateReWards tcr
				ON (tcr.wCurrCode = @sCurrCode OR tcr.wCurrCode = '')
				AND tcr.wCompNo = @sSettleCompNo		
				AND tcr.wPlayType = @sPlayType			
				AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')	
				WHERE bt.wRefNo = @pRefNo

				UPDATE bt SET bt.wRewardCommRate = wCommRate
				FROM #sBPlayTranDtl bt
				INNER JOIN #tmpCommRateReWards tcr
				ON (tcr.wCurrCode = @sCurrCode OR tcr.wCurrCode = '')
				AND tcr.wCompNo = @sSettleCompNo		
				AND tcr.wPlayType = @sPlayType			
				AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')	
				WHERE bt.wRefNo = @pRefNo
			END;

			-- Get Chip I to Cal WinLoss
			INSERT INTO #TmpChipI_Lst
					( wRefNo, wAmount )
			SELECT 
				ectm.wRefNo,
				SUM(ect.wCashChip)
			FROM dbo.eChipTran ect (NOLOCK)
			INNER JOIN dbo.eChipTranMapping ectm ON ectm.wChipTranRid = ect.RowID
			WHERE ectm.wRefNo = @pRefNo
			AND ect.wType = 'I'
			AND ect.wTranType = 'CS'
			AND ect.wStatus = 'O'
			GROUP BY ectm.wRefNo
						
			--- Calculate the Real WinLose
			;With TmpBPlay as (
				Select '' as wLinkType, t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, 
						sum(isnull(fd.wRolling,0)) as wRolling, sum(isnull(fd.wWinLoss,0)) + SUM(ISNULL(tcil.wAmount, 0)) as wWinLoss, 0 as wExpense,
						(Select isnull(sum(fe.wAmount),0) From eBPlayTranDtlInOut fe
								inner join eBPlayTranDtl fd1 on fd1.RowID=fe.wBPlayTranDtlRID 
							Where fe.wInOutType = 'CASH' And fd1.wBPlayTranRID = fd.wBPlayTranRID) as wCashOut,
						(Select isnull(sum(fe.wAmount),0) From eBPlayTranDtlInOut fe
								inner join eBPlayTranDtl fd1 on fd1.RowID=fe.wBPlayTranDtlRID 
							Where fe.wInOutType = 'TIPS' And fd1.wBPlayTranRID = fd.wBPlayTranRID) as wTips,
						t.wCustAirTicketRebate as wAirTicketRebate,
						fd.wCapitalCurrCode, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						-- CapitalToComp, CustToComp
						isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) as wCapitalToCompFxRate, 
						isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) as wCapitalToCompFxRateDiv,
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate) as wCustToCompFxRate, 
						isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv) as wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff or not  (比海外部食, eg. FxRate 對 Cust is 8, then 公司 is 7, 海外部 is 1)			
						(CASE WHEN fd.wCapitalFxRate <> isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) Or 
								   fd.wCapitalFxRateDiv <> isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) THEN 'Y' ELSE 'N' END) as wHaveCapitalToCompExchangeDiff,						
						-- if CapitalToComp have exchange diff, then CustToComp no need to check, because can't have two exchange different
						(CASE WHEN fd.wCapitalFxRate <> isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) Or 
								   fd.wCapitalFxRateDiv <> isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) THEN 'N' ELSE 
								   (CASE WHEN fd.wCustFxRate <> isnull(fd.wCustToCompFxRate, fd.wCustFxRate) Or
											 fd.wCustFxRateDiv <> isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							END) as wHaveCustToCompExchangeDiff,
						-- CapitalToBPlaySite, CustToBPlaySite
						fd.wCapitalFxRate as wCapitalToBPlaySiteFxRate, 
						fd.wCapitalFxRateDiv as wCapitalToBPlaySiteFxRateDiv,
						fd.wCustFxRate as wCustToBPlaySiteFxRate, 
						fd.wCustFxRateDiv as wCustToBPlaySiteFxRateDiv,
						-- check CustToBPlaySite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToBPlaySiteExchangeDiff, 'N' as wHaveCustToBPlaySiteExchangeDiff,
						max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eBPlayTranDtl fd
						 inner join #sBPlayTranDtl t on t.wBPlayTranRID = fd.wBPlayTranRID
						 LEFT JOIN #TmpChipI_Lst tcil ON tcil.wRefNo = t.wRefNo
					Group by  t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, t.wCustAirTicketRebate, 
						fd.wCapitalCurrCode, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate), isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv),
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate),	isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv)

				-----For Cash and Exp and Tips

				union all
				Select (fe.wInOutType) as wLinkType,  t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn,
						(CASE WHEN fe.wInOutType = 'EXP' THEN null ELSE t.wCustomerRID END) as wCustomerRID,
						(CASE WHEN fe.wInOutType = 'EXP' THEN '' ELSE t.wCustExtID END) as wCustExtID, 
						0 as wRolling, 0 as wWinLoss, 
						sum(isnull((CASE WHEN fe.wInOutType = 'EXP' THEN fe.wAmount ELSE 0 END),0)) * -1 as wExpense,
						sum(isnull((CASE WHEN fe.wInOutType = 'CASH' THEN fe.wAmount ELSE 0 END),0)) as wCashOut,
						sum(isnull((CASE WHEN fe.wInOutType in ('TIPS') THEN fe.wAmount ELSE 0 END),0)) as wTips,
						0 as wAirTicketRebate,
						fd.wCapitalCurrCode, 1 as wCapitalFxRate, 1 as wCapitalFxRateDiv, fd.wCustCurrCode, fe.wCustFxRate, fe.wCustFxRateDiv, fd.wSettleCurrCode,
						-- CapitalToComp, CustToComp
						1 as wCapitalToCompFxRate, 
						1 as wCapitalToCompFxRateDiv,
						fe.wCustFxRate as wCustToCompFxRate, 
						fe.wCustFxRateDiv as wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff or not (比海外部食, eg. FxRate 對 Cust is 8, then 公司 is 7, 海外部 is 1)			
						'N' as wHaveCapitalToCompExchangeDiff, 'N' as wHaveCustToCompExchangeDiff,						
						-- CapitalToBPlaySite, CustToBPlaySite
						1 as wCapitalToBPlaySiteFxRate, 
						1 as wCapitalToBPlaySiteFxRateDiv,
						isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) as wCustToBPlaySiteFxRate, 
						isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv) as wCustToBPlaySiteFxRateDiv,
						-- check CustToBPlaySite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToBPlaySiteExchangeDiff,
						(CASE WHEN fe.wCustFxRate <> isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) Or
								   fe.wCustFxRateDiv <> isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							as wHaveCustToBPlaySiteExchangeDiff,
						max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eBPlayTranDtlInOut fe
						inner join eBPlayTranDtl fd on fd.RowID=fe.wBPlayTranDtlRID 
						inner join #sBPlayTranDtl t on t.wBPlayTranRID = fd. wBPlayTranRID
					Where (fe.wInOutType in ('EXP', 'TIPS', 'CASH') Or 
								(fe.wInOutType not in ('EXP','TIPS','CASH') And fe.wCustFxRate <> isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) Or
								 fe.wCustFxRateDiv <> isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv)))
					Group by t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, fe.wInOutType, 
						fd.wCapitalCurrCode, fd.wCustCurrCode, fd.wSettleCurrCode,
						fe.wCustFxRate, fe.wCustFxRateDiv, isnull(fe.wCustToCompFxRate, fe.wCustFxRate), isnull(fe.wCustToCompFxRateDiv, fe.wCustFxRateDiv),
						isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate), isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv)
			)
			
 --Select * from TmpBPlay;return;	  

			,TmpBPlayAgent as (		
				Select 1 as wSeqNo, wBPlayTranRID, '' as wLinkType, 'CUST' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
						wCustCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCustDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate,
						wRatio,100 as wCommRatio, 1 as wSign
					From #sBPlayTranDtl
				Union All
				Select 2 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_CASH' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio,100 as wCommRatio, 1 as wSign
					From TmpBPlay Where wLinkType In ('CASH')
				Union ALL
				Select 2 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_TIPS' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio,100 as wCommRatio, 1 as wSign
					From TmpBPlay Where wLinkType = 'TIPS'
				--Union All
				--Select 4 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_EXP' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
				--		100, 1 as wSign
				--	From TmpBPlay Where wLinkType In ('EXP')
				Union All
				Select 5 as wSeqNo, wBPlayTranRID, '' as wLinkType, 'COMP_ALL' as wType, '' as wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
						wCompCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCompDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate, 
						wRatio as wRatio,100 as wCommRatio, -1 as wSign
					From #sBPlayTranDtl
				--Union All
				--Select 6 as wSeqNo, fd.wBPlayTranRID, (CASE WHEN wLinkType In ('EXP','CASH') THEN 'CUST_'+wLinkType ELSE '' END) as wLinkType, 
				--		'OVERSEA' as wType, '' as wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		fd.wCompCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
				--		fd.wRatio as wRatio, -1 as wSign
				--	From TmpBPlay t 
				--		inner join #sBPlayTranDtl fd on fd.wBPlayTranRID = t.wBPlayTranRID
				--	Where (t.wHaveCapitalToCompExchangeDiff = 'Y' Or t.wHaveCustToCompExchangeDiff = 'Y')


				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, fa.wAgentCodeIn as wBPlayAgentCodeIn, fa.wParticipantName as wParticipantName,
						--fd.wCompCommRate as wCommRate, 
						
						--Special for 月結 - AGENT 
						--偷食-月結
						CASE WHEN fd.wAgentCodeIn = fa.wAgentCodeIn AND fa.wRatio + fa.wShareRatio = 0 THEN 0 ELSE 
						--馬尼拉 佣金月結  + 越南 + 澳洲 + 柬埔寨
						CASE WHEN fd.wAgentCodeIn = fa.wAgentCodeIn and fd.wGameSite in ('30','33','34','36','37','39','41','51','31','43','52','53','54','55') THEN 0 ELSE 
						-- 馬尼拉公司 + 越南 + 澳洲 + 柬埔寨
						CASE WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 0 and fd.wGameSite in ('30','33','34','36','37','39','41','51','31','43','52','53','54','55') THEN fd.wCompCommRate ELSE 
						-- 偷食 公司要回返比上線
						CASE WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio > 0 and wCompDiffCompRatio = 0 then @sCommRtnRate ELSE
						--Special for 雙重身份 另加如果營運/公司佔 
						CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wRatio + fa.wShareRatio = 0 THEN 0 ELSE 
						CASE WHEN fd.wCustType = 'N' AND fd.wForeignType = 'Y'  THEN fd.wCompCommRate - fd.wForeignCommRate ELSE 
						fd.wCompCommRate 
						END END	END END END END
						--偷食時股東同AEGENT 中間有其他佣金
						+ CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN ISNULL((SELECT SUM(ssc.wCommRate + ssc.wDrinkRate) FROM @sSubComm ssc),0) ELSE 0 END 
						--偷食時 禮遇金
						+ CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN fd.wRewardCommRate ELSE 0 END 
						--偷食食津 - 要加比上線 
						--OP#1324 改為B分卡 2016-0202
						--+ CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN fd.wCompDrinkRate ELSE 0 END 
						as wCommRate, 

						--食津 只會係公司比
						--case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate else 0 end
						CASE WHEN @sIsSecretPlay = 'Y' AND fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN fd.wCompDrinkRate
						WHEN @sIsSecretPlay = 'N' AND (fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運')) THEN fd.wCompDrinkRate
						ELSE 0 END
						as wDrinkRate, 						
						
						fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
						fa.wRatio + fa.wShareRatio as wRatio,
						Case 
							-- Agent 一定收足 100%
							when fd.wAgentCodeIn = fa.wAgentCodeIn then 100 

							-- 馬尼拉公司 + 越南 + 澳洲 + 柬埔寨
							WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 0 and fd.wGameSite in ('30','33','34','36','37','39','41','51','31','43','52','53','54','55') then 100

							-- 偷食 公司要回返比上線
							WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio > 0 and wCompDiffCompRatio = 0 then 100

							-- 公司 
							when fa.wParticipantName in (N'公司',N'營運') then 
							(fa.wRatio 
							+ CASE WHEN wCompTtlRatio = 0 THEN 0 ELSE wCompDiffCompRatio END
							+ CASE WHEN wAgnetTtlRatio = 0 THEN fa.wShareRatio ELSE 0 END) / --加入股東佔成 + 如果冇股東食
							case when wTtlRatio = 0 then 1 else -- Agent 食哂 所以除1 如果唔係會除零 							
							wTtlRatio end * 100 -- 佔成除以公司加股東佔成數
							--股東
							else (fa.wRatio 
							+ CASE WHEN wAgnetTtlRatio = 0 THEN 0 ELSE wAgentDiffCompRatio END
							+ CASE WHEN wCompTtlRatio = 0 THEN fa.wShareRatio ELSE 0 END) / -- 加入公司佔成 + 如果冇公司食
							case when wTtlRatio = 0 then 1 else -- Agent 食哂 所以除1 如果唔係會除零
							wTtlRatio  end  * 100 End -- 佔成除以公司加股東佔成數
							as wCommRatio,
						-1 as wSign
					From #sBPlayTranDtl fd
					Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
					Left Join mAgent a on a.RowID = fa.wAgentCodeIn
					Left Join 		
					-----Cal ShareRatio
					(Select 
					fd.wBPlayTranRID,
					Sum(fa.wRatio + fa.wShareRatio) as wTtlRatio,
					Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wShareRatio else 0 End) as wAgentDiffCompRatio,
					Sum(Case when fa.wParticipantName = '' then fa.wShareRatio else 0 End) as wCompDiffCompRatio,
					Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wRatio + fa.wShareRatio else 0 End) as wCompTtlRatio,		--special 如果冇AGENT 食而公司又有免佣
					Sum(Case when fa.wParticipantName = '' then fa.wRatio + fa.wShareRatio else 0 End) as wAgnetTtlRatio,		--special 如果公司冇食而AGENT又有免佣
					Sum(Case when fa.wParticipantName in (N'營運') then fa.wRatio + fa.wShareRatio else 0 End) as wOperateTtlRatio		--營運佔成
					from #sBPlayTranDtl fd 
					Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID and fd.wAgentCodeIn != fa.wAgentCodeIn
					group by fd.wBPlayTranRID
					) as cr on cr.wBPlayTranRID = fd.wBPlayTranRID
					WHERE wParticipantName != N'公司' OR (wParticipantName = N'公司' AND wOperateTtlRatio = 0)

				-----Special for SunCity Member 
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, '' as wFBPlayAgentCodeIn, N'海外廳' as wParticipantName,
						fd.wForeignCommRate as wCommRate, 0 as wDrinkRate, 0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						-1 as wSign
					From #sBPlayTranDtl fd
					WHERE fd.wCustType = 'N' AND fd.wForeignType = 'Y'
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMM', '' as wAgentCodeIn, wAgentCodeIn as wFBPlayAgentCodeIn, N'海外廳' as wParticipantName,
						fd.wForeignCommRate as wCommRate, 0 as wDrinkRate, 0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
					From #sBPlayTranDtl fd
					WHERE fd.wCustType = 'N' AND fd.wForeignType = 'Y'
				--Special for 月結 - AGENT ---------------------------------------------------------------------
				--馬尼拉 佣金月結 / 偷食月結				
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMM', '' as wAgentCodeIn, fd.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						CASE WHEN fd.wCustType = 'N' AND fd.wForeignType = 'Y'  THEN fd.wCompCommRate - fd.wForeignCommRate ELSE fd.wCompCommRate END as wCommRate, 
						case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate 
						else 0 end 
						as wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				Left Join 		
				-----Cal ShareRatio
				(Select 
				fd.wBPlayTranRID,
				Sum(fa.wRatio + fa.wShareRatio) as wTtlRatio,
				Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wShareRatio else 0 End) as wAgentDiffCompRatio,
				Sum(Case when fa.wParticipantName = '' then fa.wShareRatio else 0 End) as wCompDiffCompRatio,
				Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wRatio + fa.wShareRatio else 0 End) as wCompTtlRatio,		--special 如果冇AGENT 食而公司又有免佣
				Sum(Case when fa.wParticipantName = '' then fa.wRatio + fa.wShareRatio else 0 End) as wAgnetTtlRatio		--special 如果公司冇食而AGENT又有免佣
				from #sBPlayTranDtl fd 
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID and fd.wAgentCodeIn != fa.wAgentCodeIn
				group by fd.wBPlayTranRID
				) as cr on cr.wBPlayTranRID = fd.wBPlayTranRID
				WHERE fd.wAgentCodeIn = fa.wAgentCodeIn and fa.wParticipantName = '' AND fd.wCompCommRate > 0 and 
				--馬尼拉 / 偷食 + 越南 + 澳洲 + 柬埔寨
				(fd.wGameSite in ('30','33','34','36','37','39','41','51','31','43','52','53','54','55') OR (fa.wRatio + fa.wShareRatio = 0))
				
				--Special for 月結 ----------------------------------------------------------------------
				-- OP#6089 股東偷食佣金特別設定
				-- OP#19022 B數不全佔的佣金交收問題 2018-06-11
				-- 只要股東有佔就要計佣金...股東佣金為..股東+代理		
				UNION All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMMRTN', '' as wAgentCodeIn, fa.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						@sCommRtnRate as wCommRate, 
						case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate 
						else 0 end 
						as wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				WHERE fd.wAgentCodeIn != fa.wAgentCodeIn and fa.wParticipantName = '' 
				AND @sIsParticipantRtn = 'Y' AND @sCommRtnRate > 0

				--Special for 月結 ----------------------------------------------------------------------
				--股東同AGENT 中間個層 偷食佣金
				UNION All
				Select 8 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'LVLMTHCOMM', '' as wAgentCodeIn, ssc.wLvlAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						ssc.wCommRate as wCommRate, 
						ssc.wDrinkRate AS wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				INNER JOIN @sSubComm ssc  ON fd.wAgentCodeIn = ssc.wAgentCodeIn
				WHERE ssc.wCommRate > 0 OR ssc.wDrinkRate > 0

				--Special for 月結 - PK MARK 要求B分拆RECORD ---------------------------------------------------------------------
				UNION All
				Select 9 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'POINTPAY', '' as wAgentCodeIn, fa.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						0 as wCommRate, 
						CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN fd.wCompDrinkRate ELSE 0 END  
						as wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				WHERE fd.wAgentCodeIn != fa.wAgentCodeIn and fa.wParticipantName = '' 
				AND @sIsSecretPlay = 'Y' 
				AND CASE WHEN fd.wAgentCodeIn != fa.wAgentCodeIn AND fa.wParticipantName NOT IN (N'公司',N'營運') THEN fd.wCompDrinkRate ELSE 0 END  > 0

				--Special for 禮遇金 ----------------------------------------------------------------------
				--禮遇金, Alfred 20180718
				UNION All
				Select 10 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'REWARDS', '' as wAgentCodeIn, fa.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						fd.wRewardCommRate as wCommRate, 
						0 AS wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				LEFT JOIN eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				WHERE fd.wAgentCodeIn = fa.wAgentCodeIn and fa.wParticipantName = '' and fd.wRewardCommRate > 0
				AND @sSettleCompNo IN (51,55)

			)

--Select * from TmpBPlayAgent;
--Select * from #sBPlayTranDtl;return;

			Insert into #sBPlayCapitalCurrTran
				(wSeqNo, wBPlayTranRID, wRefNo, wTranDate, wType, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wGameSiteTax, 
						 wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCommRatio, wSign, wRolling, wWinLoss, 
						 wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
						 wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut,wCapitalCurr_Tips, wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_WinLossAfterDiscount,
						 wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate, 
						 wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wSettleCurrCode, wFxRate)
				Select oc.wSeqNo, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN null ELSE oc.wBPlayTranRID END) as wBPlayTranRID, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN '' ELSE t.wRefNo END) as wRefNo,
					t.wTranDate, oc.wType, oc.wAgentCodeIn, oc.wBPlayAgentCodeIn, oc.wParticipantName, t.wGameSiteTax, 
					oc.wCommRate, oc.wDrinkRate, oc.wDiscountRebateRate, oc.wAirTicketRebate, oc.wRatio, oc.wCommRatio, oc.wSign,
					t.wRolling, 
					
					(CASE WHEN (oc.wParticipantName != N'海外廳') THEN 
								wWinLoss
								ELSE 0 END) as wWinLoss,

					---------------------------------------
					wCapitalCurrCode as wCapitalCurrCode,					
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 
								t.wCapitalFxRate 
						  WHEN oc.wType='OVERSEA' THEN 
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
								ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
						  WHEN oc.wType IN ('COMP','MTHCOMM','MTHCOMMRTN','LVLMTHCOMM','REWARDS') THEN
								t.wCapitalToCompFxRate 
						  END) as wCapitalFxRate,			
					---
					t.wCapitalFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
						  WHEN oc.wType IN ('COMP','MTHCOMM','MTHCOMMRTN','POINTPAY','LVLMTHCOMM','REWARDS') THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  END) as wCapitalFxRateDivRatio,		   
					
					---如果韓幣, 唔要10位數
					CASE WHEN t.wSettleCurrCode = 'KRW' THEN 
						FLOOR(ROUND((t.wRolling * (oc.wCommRate/100)) * (oc.wCommRatio/100),0) /  100) * 100
						ELSE ROUND((t.wRolling * (oc.wCommRate/100)) * (oc.wCommRatio/100),0) END as wCapitalCurr_Comm,


					Round((t.wRolling * (oc.wDrinkRate/100)) * (oc.wCommRatio/100),0) as wCapitalCurr_Drink,
					isnull(t.wExpense,0) as wCapitalCurr_Exp,

					-- All Company
					(CASE WHEN oc.wType In ('CUST','CUST_CASH','COMP_ALL','COMP','MTHCOMM','MTHCOMMRTN','POINTPAY','LVLMTHCOMM','REWARDS') AND (oc.wParticipantName != N'海外廳')  THEN 
								isnull(t.wCashOut,0)
								ELSE 0 END) as wCapitalCurr_CashOut,
					(CASE WHEN oc.wType In ('CUST','CUST_TIPS','COMP_ALL','COMP','MTHCOMM','MTHCOMMRTN','POINTPAY','LVLMTHCOMM','REWARDS') AND (oc.wParticipantName != N'海外廳')  THEN 
								isnull(t.wTips,0)
								ELSE 0 END) as wCapitalCurr_Tips,
					------------------------------------------------------------------------------

					Round(t.wWinLoss * (isnull(oc.wDiscountRebateRate,0)/100),0) as wCapitalCurr_WinLossDiscountRebate,

					(CASE WHEN (oc.wParticipantName != N'海外廳') THEN 
								Round(t.wWinLoss * (1- (isnull(oc.wDiscountRebateRate,0)/100)),0)
								ELSE 0 END) as wCapitalCurr_WinLossAfterDiscount,

					0 as wCapitalCurr_RealWinLoss,
					t.wAirTicketRebate as wCapitalCurr_AirTicketRebate,
					---------------------------------------
					wCustCurrCode as wCustCurrCode,
					---
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','COMP_EXP') THEN 
								t.wCustFxRate
						  WHEN oc.wType='OVERSEA' THEN 
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToCompFxRate) THEN t.wCustToCompFxRate
								ELSE (t.wCustFxRate - t.wCustToCompFxRate) END) 
						  WHEN oc.wType IN ('COMP','MTHCOMM','MTHCOMMRTN','POINTPAY','LVLMTHCOMM','REWARDS') THEN
								t.wCustToCompFxRate 
						  WHEN oc.wType in ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToBPlaySiteExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToBPlaySiteFxRate) THEN t.wCustToBPlaySiteFxRate
								ELSE (t.wCustFxRate - t.wCustToBPlaySiteFxRate) END) 
						  END) as wCustFxRate,
					---
					t.wCustFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
						  WHEN oc.wType IN ('COMP','MTHCOMM','MTHCOMMRTN','POINTPAY','LVLMTHCOMM','REWARDS') THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  WHEN oc.wType in ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToBPlaySiteExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv) THEN 1
								ELSE CASE WHEN t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv then 0 else 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToBPlaySiteFxRateDiv,5) END END) 
						  END) as wCustFxRateDivRatio,
					---
					t.wSettleCurrCode as wSettleCurrCode,
					
					--- Jacky EDIT Rate for ""display ONLY"" 20141010 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wCustFxRate ELSE t.wCustFxRateDiv END
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wFxRate - t.wCustFxRate ELSE 
							CASE WHEN t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv then 0 ELSE 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToBPlaySiteFxRateDiv,5) END
							 END 						
						  ELSE t.wFxRate END)
					 as wFxRate
					
					--t.wFxRate as wFxRate
				From TmpBPlayAgent oc
					Left Join TmpBPlay t on t.wBPlayTranRID = oc.wBPlayTranRID AND oc.wLinkType = t.wLinkType								

--Select * from #sBPlayCapitalCurrTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;return;
			-------------------------------------------------------------------------------------------------------------------------
			--- Update Drink to Expense Tran
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sBPlayCapitalCurrTran Where wType = 'CUST'),0)
					Where wType = 'CUST_EXP'
			---
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sBPlayCapitalCurrTran Where wType = 'COMP'),0)
					Where wType = 'COMP_EXP'
			--------------------------------------------------------
			--- Update WinLoss of All Tran except Exp Tran
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0) + isnull(wCapitalCurr_CashOut,0)) * (wRatio/100) 
													
													---如果韓幣, 唔要10位數
													--+ ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0)) 
													+ CASE WHEN wSettleCurrCode = 'KRW' THEN 
														FLOOR(ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0) /  100) * 100
														ELSE ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0) END)
												
													
													+ isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType Not In ('CUST_EXP', 'COMP_EXP', 'CUST','COMP_ALL')

			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) * (wRatio/100) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100))) 
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0) + isnull(wCapitalCurr_CashOut,0)) * (wRatio/100) )
													+ isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ( 'CUST','COMP_ALL')


			---Special For Update WinLoss of Agent
			Update  scomp	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													((scomp.wWinLoss * (1- (isnull(scomp.wDiscountRebateRate,0)/100)) + isnull(scomp.wCapitalCurr_Tips,0) + isnull(scomp.wCapitalCurr_CashOut,0)) * (scomp.wRatio/100) 

													---如果韓幣, 唔要10位數
													--- ROUND((isnull(scomp.wRolling,0) * (isnull(scomp.wCommRate,0)/100)) * (scomp.wCommRatio/100),0))  
													- CASE WHEN scomp.wSettleCurrCode = 'KRW' THEN 
														FLOOR(ROUND((isnull(scomp.wRolling,0) * (isnull(scomp.wCommRate,0)/100)) * (scomp.wCommRatio/100),0) /  100) * 100
														ELSE ROUND((isnull(scomp.wRolling,0) * (isnull(scomp.wCommRate,0)/100)) * (scomp.wCommRatio/100),0) END )		
													
													+ isnull(scomp.wCapitalCurr_Exp,0)) * scomp.wSign, 0)
					from #sBPlayCapitalCurrTran scomp
					Left Join  #sBPlayCapitalCurrTran scust on scomp.wBPlayAgentCodeIn = scust.wAgentCodeIn and scust.wType = 'CUST'
					Where scomp.wType In ('Comp') and scomp.wBPlayAgentCodeIn = scust.wAgentCodeIn


			------------------------------------------------------------------

			--- Update WinLoss of Expense Tran (Exp - Drink)
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) * (wRatio/100) 

													---如果韓幣, 唔要10位數
													--+ ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0))
													+ CASE WHEN wSettleCurrCode = 'KRW' THEN 
														FLOOR(ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0) /  100) * 100
														ELSE ROUND((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100),0) END)


													+ isnull(wCapitalCurr_Drink,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ('CUST_EXP', 'COMP_EXP')
			---
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = (CASE WHEN wCapitalCurr_RealWinLoss > 0 THEN 0 ELSE wCapitalCurr_RealWinLoss END)
					Where wType In ('CUST_EXP', 'COMP_EXP');

			------------------------------------------------------------------
			--B數(OP#21108,B數偷食結算$1差公式優化)
			WITH cteDetail AS (
				SELECT SUM(scomp.wCapitalCurr_Comm) AS wCapitalCurr_Comm_Comp, 0 AS wCapitalCurr_Comm_CUST
                FROM #sBPlayCapitalCurrTran scomp
				Left Join  #sBPlayCapitalCurrTran scust on scomp.wBPlayAgentCodeIn = scust.wAgentCodeIn and scust.wType = 'CUST'
				WHERE scomp.wType = 'Comp' AND scust.wBPlayAgentCodeIn IS NULL AND scomp.wParticipantName = ''
				UNION ALL
                SELECT 0 AS wCapitalCurr_Comm_Comp, SUM(scomp.wCapitalCurr_Comm) AS wCapitalCurr_Comm_CUST
                FROM #sBPlayCapitalCurrTran scomp
				WHERE scomp.wType = 'CUST'
			), cteData AS (
				SELECT SUM(wCapitalCurr_Comm_Comp) AS wCapitalCurr_Comm_Comp, SUM(wCapitalCurr_Comm_CUST) AS wCapitalCurr_Comm_CUST
				FROM cteDetail
			), cteBPlayCapitalCurrTran AS (
				SELECT wSeqNo,
                       wBPlayTranRID,
                       wRefNo,
                       wTranDate,
                       wType,
                       wAgentCodeIn,
                       wBPlayAgentCodeIn,
                       wParticipantName,
                       wGameSiteTax,
                       wCommRate,
                       wDrinkRate,
                       wDiscountRebateRate,
                       wAirTicketRebate,
                       wRatio,
                       wCommRatio,
                       wSign,
                       wRolling,
                       wWinLoss,
                       wCapitalCurrCode,
                       wCapitalFxRate,
                       wCapitalFxRateDiv,
                       wCapitalFxRateDivRatio,
                       wCapitalCurr_Comm,
                       wCapitalCurr_Drink,
                       wCapitalCurr_Exp,
                       wCapitalCurr_CashOut,
                       wCapitalCurr_WinLossDiscountRebate,
                       wCapitalCurr_WinLossAfterDiscount,
                       wCapitalCurr_RealWinLoss,
                       wCapitalCurr_AirTicketRebate,
                       wCapitalCurr_Tips,
                       wCustCurrCode,
                       wCustFxRate,
                       wCustFxRateDiv,
                       wCustFxRateDivRatio,
                       wSettleCurrCode,
                       wFxRate,
					   SUM(wCapitalCurr_Comm) OVER () AS wCapitalCurr_Comm_Summary,
					   SUM(wCapitalCurr_Comm) OVER (ORDER BY wSeqNo, wBPlayAgentCodeIn) AS wCapitalCurr_Comm_Accumulated
				FROM #sBPlayCapitalCurrTran
				WHERE wType = 'LVLMTHCOMM'
			)
			UPDATE bcct
			SET bcct.wCapitalCurr_Comm = CASE WHEN (cd.wCapitalCurr_Comm_Comp - cd.wCapitalCurr_Comm_CUST) > cte.wCapitalCurr_Comm_Accumulated THEN bcct.wCapitalCurr_Comm ELSE (cd.wCapitalCurr_Comm_Comp - cd.wCapitalCurr_Comm_CUST) - (cte.wCapitalCurr_Comm_Accumulated - cte.wCapitalCurr_Comm) END,
			bcct.wCapitalCurr_RealWinLoss = CASE WHEN (cd.wCapitalCurr_Comm_Comp - cd.wCapitalCurr_Comm_CUST) > cte.wCapitalCurr_Comm_Accumulated THEN bcct.wCapitalCurr_Comm ELSE (cd.wCapitalCurr_Comm_Comp - cd.wCapitalCurr_Comm_CUST) - (cte.wCapitalCurr_Comm_Accumulated - cte.wCapitalCurr_Comm) END
			FROM #sBPlayCapitalCurrTran bcct
			INNER JOIN cteBPlayCapitalCurrTran cte ON bcct.wBPlayAgentCodeIn = cte.wBPlayAgentCodeIn
			LEFT JOIN cteData cd ON 1 = 1
			WHERE cte.wCapitalCurr_Comm_Summary != (cd.wCapitalCurr_Comm_Comp - cd.wCapitalCurr_Comm_CUST);

			-------------------------------------------------------------------------------------------------------------------------
			-- Calculate WinLoss of CustCurr, SettleCurr
			;With TmpBPlayWinLoss as (
				Select wSeqNo, wBPlayTranRID, wRefNo, wType, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, 
						wRatio, wSign, 
						wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips,
						wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate,
						wCustCurrCode, wCustFxRate, wCustFxRateDiv,
						Round(wCapitalCurr_Comm * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_Comm,
						Round(wCapitalCurr_Drink * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_Drink,
						Round(wCapitalCurr_WinLossDiscountRebate * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_WinLossDiscountRebate,
						Round(wCapitalCurr_AirTicketRebate * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_AirTicketRebate,
						Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_RealWinLoss,
						---
						wSettleCurrCode,
						Round(wCapitalCurr_Comm *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Comm,
						Round(wCapitalCurr_Drink *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Drink,
						Round(wCapitalCurr_Exp *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Exp,

						CASE WHEN wType IN ('CUST_CASH','CUST_TIPS') THEN 
						Round(wCapitalCurr_CashOut *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									wCapitalFxRateDivRatio / wCustFxRateDivRatio
									,0)
									ELSE
						Round(wCapitalCurr_CashOut *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) END as wSettleCurr_CashOut,

						Round(wCapitalCurr_WinLossDiscountRebate *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_WinLossDiscountRebate,
						Round(wCapitalCurr_AirTicketRebate *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_AirTicketRebate,

						CASE WHEN wType IN ('CUST_CASH','CUST_TIPS') THEN 
						Round((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									wCapitalFxRateDivRatio / wCustFxRateDivRatio
									,0)
						ELSE
						Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) END as wSettleCurr_RealWinLoss,
						wFxRate
				From #sBPlayCapitalCurrTran 
			)

			Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss)
			Select wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips,
					wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_AirTicketRebate, wCapitalCurr_RealWinLoss,
					wCustCurrCode, wCustCurr_Comm, wCustCurr_Drink, wCustCurr_WinLossDiscountRebate, wCustCurr_AirTicketRebate, wCustCurr_RealWinLoss,
					wSettleCurrCode, wSettleCurr_Comm, wSettleCurr_Drink, wSettleCurr_Exp, wSettleCurr_CashOut, wSettleCurr_WinLossDiscountRebate, 
					wSettleCurr_AirTicketRebate, wSettleCurr_RealWinLoss
			from TmpBPlayWinLoss



			--- Round WinLose to Hundred Base
			Update s Set wSettleRealWinLoss_Fin = Round(wSettleRealWinLoss/100,0,0) * 100 From #sSettleTran s

			--- Add Customer Drink Tran to SettleTran if Drink >0 to balance the Expense
			Declare @sExpAmt numeric(18,4)
			SET @sExpAmt = isnull((Select sum(wSettleRealWinLoss_Fin) from #sSettleTran Where wType = 'CUST_EXP'), 0)
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate, 
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 3 as wSeqNo, 'CUST_DRINK' as wType, null as wBPlayTranRID, '' as wRefNo, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, 
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='CUST' And wSettleDrink <>0
					Group by wAgentCodeIn
			END

			--- Add Company Drink Tran to SettleTran if Drink >0 to balance the Expense
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 9 as wSeqNo, 'COMP_DRINK' as wType, null as wBPlayTranRID, '' as wRefNo, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, 
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='COMP' And wSettleDrink <>0
					Group by wAgentCodeIn
			END
--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;	
			--------------------------------------------------------------------------------------------------------------------------------
			--- Calculate the Commission Diff And RealWinLoss Diff
			Update s Set wSettleCommissionDiff = (Select abs(sum(wSettleRealWinLoss_Fin)) 
													From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleDrinkDiff = (Select abs(sum(t.wSettleDrink * (CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END))) 
												From #sSettleTran t Where wSettleDrink <>0  And t.wType In ('CUST','COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleRealWinLossDiff = (Select sum(t.wSettleRealWinLoss_Fin * (CASE WHEN t.wType IN ('OVERSEA','COMP') THEN -1 ELSE 1 END)) 
													From #sSettleTran t Where t.wType In ('OVERSEA', 'COMP' ,'COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleExchangeDiff = 0
			   From #sSettleTran s Where wType ='COMP' And wBPlayAgentCodeIn='' And wParticipantName= N'公司'

--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;	return;

			------------------------------------------------------------				


--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;return
			--------------------------------------------------------------------------------------------------------------------------------
			Declare @sRollTranDtlRID bigint, @sRollTranYearMth varchar(6)
			--- Find Last RollTranNo and Rolling YearMth
			;With cteRollTranMax as (
				Select rdb.wBPlayTranRefNo, max(rd.wYear+rd.wMonth+ Convert(varchar(30),rd.wRollDateTime,126)) as wMaxRollKey
					from eRollTranDtlBPlay rdb
					inner join eRollTranDtl rd ON rd.RowID = rdb.wReferRID
					Where rdb.wBPlayTranRefNo=@pRefNo
				Group by rdb.wBPlayTranRefNo
			)
			,cteRollTranBPlay as (
				Select rdb.wBPlayTranRefNo, rdb.wBPlayTranDtlRID, rd.RowID as wRollTranDtlRID, rd.wRollDateTime, (rd.wYear+ rd.wMonth) as wYearMth 
					from eRollTranDtlBPlay rdb
					inner join cteRollTranMax rmax on rmax.wBPlayTranRefNo = rdb.wBPlayTranRefNo
					inner join eRollTranDtl rd on rd.RowID = rdb.wReferRID And (rd.wYear+rd.wMonth+ Convert(varchar(30),rd.wRollDateTime,126)) =  rmax.wMaxRollKey
			)
			Select @sRollTranDtlRID = rb.wRollTranDtlRID--,
				   --@sRollTranYearMth = rb.wYearMth
			From cteRollTranBPlay rb

			IF (ISNULL(@sRollTranDtlRID,'') = '') AND (@sIsEasyBetRefNo = 'N') BEGIN
  				set @pRtnCode = '444'
				set @pErrMessage = N'B數沒有綁定轉碼,不能結算'		              
				raiserror (@pErrMessage, 11, 1)            
			END	      

			SELECT @sRollTranYearMth = MAX(rd.wYear + rd.wMonth)
			FROM eRollTranDtlBPlay rdb
			inner join eRollTranDtl rd ON rd.wTranNo = rdb.wTranNo
			Where rdb.wBPlayTranRefNo=@pRefNo
				
			--- Insert Transaction
			BEGIN TRANSACTION

				-------------Final Check duplicate Data---------------
				IF ((SELECT COUNT(1) FROM eBPlayTranSettle WITH (NOLOCK) Where wRefNo = @pRefNo AND wType != 'MTHCOMM_EB') > 0)
				BEGIN
	      			set @pRtnCode = 1
					set @pErrMessage = 'Already Settle'
					raiserror (@pErrMessage, 11, 1)
				END    

				--- Add Settle Record to Table eBPlayTranSettle				
				Insert into eBPlayTranSettle 
						(wRefNo, wBPlayTranRID, wCompNo, wCurDateTime, wDate, wShift, wTranDate, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, wCommissionHKD, 
                         wDrinkHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wDrinkDiffHKD, wExchangeDiffHKD, wSettleDateTime, wType, wRollTranDtlRID, wRollTranYearMth, wUpdBy, wUpdDt)
					Select @pRefNo, wBPlayTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift, wTranDate, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, 0 as wCommissionHKD, 
                         0 as wDrinkHKD, 0 as wRealWinLossHKD, 0 as wRealWinLossDiffHKD, 0 as wCommissionDiffHKD, 0 as wDrinkDiffHKD, 0 as wExchangeDiffHKD, 
						 @sSettleDateTime, wType, @sRollTranDtlRID, @sRollTranYearMth, @sUpdBy, @sCurrentDt
					From #sSettleTran
					Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn
								
				--- Update wEndDate of eOperateTran
				Update eBPlayTran Set wEndDate = Convert(Date, @sSettleDate), wStatus = '4'
					Where wRefNo = @pRefNo And (wStatus = '3' or wStatus = '4') 

				--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (11, 2)
				Update eBPlayTranDtl Set wStatusBPlay = '11', wStatusPlace = '2'
					Where wBPlayTranRID In (Select wBPlayTranRID From #sSettleTran Where wBPlayTranRID is not null) And wStatusBPlay = '10'					





				IF	(@sIsEasyBetRefNo = 'Y')
				BEGIN
					EXEC telb.SCMv3_ActionCloneBPlayInfo @pBPlayRefNo = @pRefNo,   -- varchar(30)
										 @pErrCode = @pRtnCode OUTPUT, -- int
										 @pErrMsg = @pErrMessage OUTPUT    -- nvarchar(200)

					IF	(@pRtnCode > 0 )
					BEGIN
						RAISERROR (@pErrMessage, 11, 1)
					END    

					-----------------------------------------------------------------------------------
					SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), * 
					INTO #sSCMBPlay
					FROM dbo.eSCMv3_BPlayTran 					
					WHERE wRefBPlayNo = @pRefNo									
										
					SELECT @sSCMCount = COUNT(*) FROM #sSCMBPlay

					WHILE (@sSCMStart <= @sSCMCount)		
					BEGIN

						SELECT @sSCMRefNo = wRefNo, @sSCMComp = wCompNo FROM #sSCMBPlay WHERE wRowNum = @sSCMStart

						EXEC spa.SetSCMv3_BPlaySettle @pCompNo = @sSCMComp,                         -- int
												  @pRefNo = @sSCMRefNo,                         -- varchar(20)
												  @pSettleDate = @pSettleDate, -- datetime
												  @pIsSettle = @pIsSettle,                      -- varchar(1)
												  @pIsReGen = @pIsReGen,                       -- varchar(1)
												  @pIsDelete = @pIsDelete,                      -- varchar(1)
												  @pUpdBy = @pUpdBy,                          -- bigint
												  @pIsByPassComm = @pIsByPassComm,                  -- char(1)
												  @pRtnCode = @pRtnCode OUTPUT,         -- int
												  @pErrMessage = @pErrMessage OUTPUT    -- nvarchar(2000)
						IF	(@pRtnCode > 0 )
						BEGIN
							RAISERROR (@pErrMessage, 11, 1)
						END  
						
						SET @sSCMStart = @sSCMStart + 1  
					END
				END

--select * from #sSpecialIOUUpdate; return;

							
				-----------------------------------------------------
				--*/
				--- Write Log
				SET @sContentNew = 'pRefNo:' + fns.ToString(@pRefNo) + ','  + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  +								    
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)  + ',' 
								   --'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
								   --'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
								   --'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
								   --'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
								   --'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) + ','  + 
								   --'sIOUAdjustAmt:' + fns.ToString(@sIOUAdjustAmt) + ','  + 
								   --'sHoldAjustAmt:' + fns.ToString(@sHoldAjustAmt) 
				EXEC spa.writeTableLog 10, N'1000000001', N'', @sBPlayTranRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow			
			COMMIT

			EXEC spa.SetQueProcsRecalRollDay
			 @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
			 @pFmDate = @sBPlayDate,			-- date
			 @pToDate = @sBPlayDate,			-- date
			 @pCompNo = @sSettleCompNo,			-- int
			 @pCageCodeIn = @sSettleCageCodeIn; -- varchar(14)
		END
		/************************************************/
		/* RESULT */
		-- Select * from #sSettleTran
		
		----------------------------------------------------
	

		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		
		if object_id('tempdb..#sSettleTran') is not null
		drop table #sSettleTran
		if object_id('tempdb..#sBPlayTranDtl') is not null
		drop table #sBPlayTranDtl
		if object_id('tempdb..#sSpecialIOUUpdate') is not null
		drop table #sSpecialIOUUpdate
		if object_id('tempdb..#sBPlayCapitalCurrTran') is not null
		drop table #sBPlayCapitalCurrTran
		if object_id('tempdb..#tmpCommRate') is not null
		drop table #tmpCommRate
		if object_id('tempdb..#tmpCommRateReal') is not null
		drop table #tmpCommRateReal
		IF OBJECT_ID('tempdb..#sSettleTran') IS NOT NULL
		DROP TABLE #sSettleTran
		if object_id('tempdb..#TmpChipI_Lst') is not null
		DROP TABLE #TmpChipI_Lst
		IF OBJECT_ID('tempdb..#tmpCommRateReWards') IS NOT NULL
		DROP TABLE #tmpCommRateReWards
		
		RETURN 0      		
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
			

		--set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<RefNo:' + fns.ToString(@pRefNo) + '>'  + 
						'<IsSettle:' + fns.ToString(@pIsSettle) +'>' +
						'<IsReGen:' + fns.ToString(@pIsReGen) +'>' +
						'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode --, @pErrMessage output

		RETURN -1
	END CATCH

	




END














GO
