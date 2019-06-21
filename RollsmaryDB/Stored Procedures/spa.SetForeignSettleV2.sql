SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetForeignSettleV2]
	/*
		海外v2

		客人上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率1.8/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)
		客人現金差額= 現金 * ExchangeRate Diff
		公司上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率2.4/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)		
		消費= 消費 * ExchangeRate
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		/*
			select * from eForeignTran where wForeignTourNo In ('FR000023')
			select * from eForeignTranAgent Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023'))
			select * from eForeignTrandtl Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023'))
			select * from eForeignTranDtlInOut Where wForeignTranDtlRID In 
				(select RowID from eForeignTrandtl Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023')))
			select * from eForeignTranSettle Where wForeignTourNo In ('FR000023')
		*/
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		--exec [spa].[SetForeignSettle] 10, 'FR000007#', null, 'Y', 'N', 'Y', 0, @sRtnCode output , @sErrMessage output	-- Is Delete
		exec [spa].[SetForeignSettle] 10, 'FR000007#', null, 'Y', 'N', 'N', 0, @sRtnCode output , @sErrMessage output		-- Is Re-Gen
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pForeignTourNo nvarchar(20),
	@pSettleDate datetime,
	@pIsPreview varchar(1) = 'Y',
	@pIsDelete varchar(1)='N',
	@pUpdBy bigint	,
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	CREATE table #sSettleTran
    (
		wRowId int identity(1,1) primary key,
		wSeqNo int,
		wType varchar(15),		--- CUST 客, CUST_CASH, CUST_DRINK, CUST_EXP, COMP_ALL 公司大數, COMP 公司/代理, COMP_DRINK, COMP_EXP	, OVERSEA	
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wForeignAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wCapitalType VARCHAR(15),
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wFxRate numeric(12,6) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		---
		wCapitalCurrCode varchar(3), 
		wCapitalCommission numeric(18,4) default 0,
		wCapitalDrink numeric(18,4) default 0,
		wCapitalExpense numeric(18,4) default 0,
		wCapitalCashOut numeric(18,4) default 0,
		wCapitalCashIn numeric(18,4) default 0,
		wCapitalRedEnv numeric(18,4) default 0,
		wCapitalPettyCash numeric(18,4) default 0,
		wCapitalExpRebate numeric(18,4) default 0,
		wCapitalDiscountRebate numeric(18,4) default 0,
		wCapitalAirTicketRebate numeric(18,4) default 0,
		wCapitalQuickRepayCommRebate numeric(18,4) default 0,
		wCapitalFCashRollQuickRepayRebate numeric(18,4) default 0,
		wCapitalRealWinLoss numeric(18,4) default 0,
		wCapitalTips numeric(18,4) default 0,
		---
		wCustCurrCode varchar(3), 
		wCustCommission numeric(18,4) default 0,
		wCustDrink numeric(18,4) default 0,
		wCustDiscountRebate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCustQuickRepayCommRebate numeric(18,4) default 0,
		wCustFCashRollQuickRepayRebate numeric(18,4) default 0,
		wCustRealWinLoss numeric(18,4) default 0,
		---
		wSettleCurrCode varchar(3), 		
		wSettleCommission numeric(18,4) default 0,
		wSettleDrink numeric(18,4) default 0,
		wSettleExpense numeric(18,4) default 0,
		wSettleCashOut numeric(18,4) default 0,
		wSettleCashIn numeric(18,4) default 0,
		wSettleRedEnv numeric(18,4) default 0,
		wSettlePettyCash numeric(18,4) default 0,
		wSettleExpRebate numeric(18,4) default 0,
		wSettleDiscountRebate numeric(18,4) default 0,
		wSettleAirTicketRebate numeric(18,4) default 0,
		wSettleQuickRepayCommRebate numeric(18,4) default 0,
		wSettleFCashRollQuickRepayRebate numeric(18,4) default 0,
		wSettleRealWinLoss numeric(18,4) default 0,
		wSettleRealWinLoss_Fin numeric(18,4) default 0,
		wSettleRealWinLossDiff numeric(18,4) default 0,
		wSettleCommissionDiff numeric(18,4) default 0,
		wSettleDrinkDiff numeric(18,4) default 0,
		wSettleExchangeDiff numeric(18,4) default 0,
		wDateFxRate numeric(12,6) default 0,
		wDateFxRateDiv numeric(12,6) default 0
    );
	Create table #sForeignTranDtl
    (
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCustExtID nvarchar(50),
		wGameSiteTax numeric(18,4) default 0,
		wCustCommRate numeric(18,4) default 0,
		wCustDrinkRate numeric(18,4) default 0,
		wCustDiscountRebateRate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCustQuickRepayCommRebateRate numeric(18,4) default 0,
		wCustFCashRollQuickRepayRebateRate numeric(18,4) default 0,
		wCompCommRate numeric(18,4) default 0,
		wCompDrinkRate numeric(18,4) default 0,
		wCompDiscountRebateRate numeric(18,4) default 0,		
		wCapitalCurrCode varchar(3),
		wCapitalFxRate numeric(12,6) default 0,
		wCapitalFxRateDiv numeric(12,6) default 0,
		wCapitalType VARCHAR(15),
		wCustCurrCode varchar(3),
		wCustFxRate numeric(12,6) default 0,
		wCustFxRateDiv numeric(12,6) default 0,
		wCustRolling numeric(18,4) default 0,
		wStatusPlace varchar(5),
		wStatusForeign varchar(5), 
		wRatio numeric(18,4) default 0,
		wDateFxRate numeric(12,6) default 0,
		wDateFxRateDiv numeric(12,6) default 0
	);
	Create table #sSpecialIOUUpdate
    (
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
		wSettleCurrCode varchar(3), 	
		wCustRealWinLoss numeric(18,4) default 0,
		wIOUAdjustAmt numeric(18,4) default 0,
		wHoldAjustAmt numeric(18,4) default 0,
		wMarkerDays numeric(18,4) default 0
	)
	Create table #sForeignCapitalCurrTran
    (
		wSeqNo int,
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
		wTranDate datetime2(7),
		wType varchar(15),
		wAgentCodeIn varchar(14),
		wForeignAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wGameSiteTax numeric(18,4) default 0, 
		wCapitalType VARCHAR(15),
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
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
		wCapitalCurr_CashIn numeric(18,4) default 0,
		wCapitalCurr_RedEnv numeric(18,4) default 0,
		wCapitalCurr_PettyCash numeric(18,4) default 0,
		wCapitalCurr_ExpRebate numeric(18,4) default 0,
		wCapitalCurr_QuickRepayCommRebateRate numeric(18,4) default 0,
		wCapitalCurr_FCashRollQuickRepayRebateRate numeric(18,4) default 0,
		wCustCurrCode varchar(3),
		wCustFxRate numeric(12,6) default 0,
		wCustFxRateDiv numeric(12,6) default 0,
		wCustFxRateDivRatio numeric(12,6) default 0,
		wSettleCurrCode varchar(3),
		wFxRate numeric(12,6) default 0,
		wDateFxRate numeric(12,6) default 0,
		wDateFxRateDiv numeric(12,6) default 0
	)
	----------------------------------------------------------------------------------------

	DECLARE @sReturnRowID TABLE (
	   RowID		 BIGINT,
	   wAgentCodeIn varchar(14)
	)
	--SELECT * FROM @sReturnRowID RETURN 

	IF (select count(*) from eForeignTranDtl fd inner join eForeignTran f on f.RowID = fd.wForeignTranRID where wStatusForeign not in ('9','10', '11') and f.wForeignTourNo = @pForeignTourNo) > 0 BEGIN		
		set @pRtnCode = 1
		set @pErrMessage = N'有海外單未離場.'		
		RETURN;		
	END	
	----------------------------------------------------------------------------------------
	Declare
		  @sForeignTourRID	  bigint,
		  @sDefaultMainCompNo int, 
		  @sCurrentDt		  datetime2,
		  @sSettleDate		  datetime, 
		  @sSettleShift	  varchar(1), 
		  @sUpdBy			  bigint,	
		  @sSettleDateTime	  datetime2,
		  @sProc			  nvarchar(50) = 'SetForeignSettle',
		  @sRowID			  BIGINT = 0,
		  @sXMLStr		  NVARCHAR(MAX)	-- For Update Record

	SET @sCurrentDt = GETDATE();
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
	-- Get Current Date And Shift
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	SELECT @sForeignTourRID = RowID From mForeignTour Where wForeignTourNo = @pForeignTourNo
	SET @pIsPreview = ISNULL(@pIsPreview, 'N');

	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift
	IF (Select count(*) From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo) > 0 BEGIN
		Select 
		    @sSettleDateTime = wSettleDateTime, 
		    @sSettleDate = wDate, 
		    @sSettleShift = wShift, 
		    @sUpdBy = wUpdBy
		From eForeignTranSettle 
		Where 
		    wForeignTourNo = @pForeignTourNo And wType = 'COMP_ALL'
	END
	-- if parameter have settle Date, use it
	IF (@pSettleDate is not null) BEGIN
		SET @sSettleDate = @pSettleDate;
		SET @sSettleShift = '3';
	END
	-----------------------------------------------------------------------------------------------------------
	DECLARE
		@sNow		DATETIME2 = GETDATE(),
		@sContentNew	NVARCHAR(MAX)
    BEGIN TRY	
		--- Delete Settlement
		IF (@pIsDelete = 'Y') BEGIN
			BEGIN TRANSACTION
				Delete From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo
				--- Update wStatusForeign, wStatusPlace of eForeignTranDtl to (10, 2)

				SET @sXMLStr = '';
				SET @sXMLStr = (SELECT
				    RowID = otd.RowID,
				    wForeignTranRID = otd.wForeignTranRID,
				    wSeqNo = otd.wSeqNo,
				    wCompNo = otd.wCompNo,
				    wCageCodeIn = otd.wCageCodeIn,
				    wCurDateTime = otd.wCurDateTime,
				    wDate = otd.wDate,
				    wShift = otd.wShift,
				    wGunterID = otd.wGunterID,
				    wPeriodCodeIn = otd.wPeriodCodeIn,
				    wGameSite = otd.wGameSite,
				    wGameSiteTax = otd.wGameSiteTax,
				    wAgentCodeIn = otd.wAgentCodeIn,
				    wRollTranNo = otd.wRollTranNo,
				    wCommType = otd.wCommType,
				    wCommRate = otd.wCommRate,
				    wDrinkRate = otd.wDrinkRate,
				    wDiscountRebateRate = otd.wDiscountRebateRate,
				    wTableName = otd.wTableName,
				    wPlayType = otd.wPlayType,
				    wRemark = otd.wRemark,
				    wStatusPlace = '2',
				    wStatusForeign = '10',
				    wStatusSMS = otd.wStatusSMS,
				    wCapitalType = otd.wCapitalType,
				    wCapital = otd.wCapital,
					wCapitalThisGame = otd.wCapitalThisGame,
				    wCapitalTemp = otd.wCapitalTemp,
				    wCapitalTempSMS = otd.wCapitalTempSMS,
				    wCapitalCurrCode = otd.wCapitalCurrCode,
				    wCapitalFxRate = otd.wCapitalFxRate,
				    wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
				    wCustAmount = otd.wCustAmount,
				    wCustCurrCode = otd.wCustCurrCode,
				    wCustFxRate = otd.wCustFxRate,
				    wCustFxRateDiv = otd.wCustFxRateDiv,
				    wSettleCurrCode = otd.wSettleCurrCode,
				    wAmount = otd.wAmount,
				    wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
				    wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
				    wCustToCompFxRate = otd.wCustToCompFxRate,
				    wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
				    wRolling = otd.wRolling,
				    wWinLoss = otd.wWinLoss,
				    wSendAgentSMS = otd.wSendAgentSMS,
				    wOpenBalance = otd.wOpenBalance,
				    wOpenBalanceRemark = otd.wOpenBalanceRemark,
				    wStartBy = otd.wStartBy,
				    wEndBy = otd.wEndBy,
				    wUpdBy = otd.wUpdBy,
				    wUpdDt = otd.wUpdDt,
				    wGunterLogin = otd.wGunterLogin,
				    wGunterPassword = otd.wGunterPassword,
				    wExternalAgentCodeName = otd.wExternalAgentCodeName,
				    wFollowStaff = otd.wFollowStaff,
					wFollowStaffTel = otd.wFollowStaffTel,
				    wCapitalTempRemark = otd.wCapitalTempRemark,
				    wMainDailySeqNo = otd.wMainDailySeqNo,
				    wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
				    wExpense = otd.wExpense,
				    wCashOut = otd.wCashOut,
				    wCreditDay = otd.wCreditDay,
				    wAirTicketRebate = otd.wAirTicketRebate,
				    wInDateTime = otd.wInDateTime,
				    wOutDateTime = otd.wOutDateTime,
				    wAuthBy = otd.wAuthBy,
				    wPoint = otd.wPoint,
					wCreditExpireDate = otd.wCreditExpireDate,
					wQuickRepayDay = otd.wQuickRepayDay,
					wQuickRepayExpireDate = otd.wQuickRepayExpireDate,
					wQuickRepayCommRebateRate = otd.wQuickRepayCommRebateRate,
					wForeignCashRollQuickRepayRebateRate = otd.wForeignCashRollQuickRepayRebateRate
				FROM 
				    eForeignTranDtl otd
				Where 
				    wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo) 
				    And wStatusForeign = '11'
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
				    --------------------EXEC Update ForeignTranDtl --------------------------
				    EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pCompNo, '','N',@sRowID output,@pRtnCode output,@pErrMessage output;
				    IF @pRtnCode > 0 BEGIN
				    RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
				    END
				END  

				--- Update wEndDate of eForeignTran
				SET @sXMLStr = '';
				SET @sXMLStr = (SELECT
				    RowID = ot.RowID,
				    wCompNo = ot.wCompNo,
				    wCageCodeIn = ot.wCageCodeIn,
				    wCurDateTime = ot.wCurDateTime,
				    wDate = ot.wDate,
				    wShift = ot.wShift,
				    wPeriodCodeIn = ot.wPeriodCodeIn,
				    wForeignTourNo = ot.wForeignTourNo,
				    wRefNo = ot.wRefNo,
				    wSPIOURefNo = ot.wSPIOURefNo,
				    wAgentCodeIn = ot.wAgentCodeIn,
				    wCustomerRID = ot.wCustomerRID,
				    wCustCName = ot.wCustCName,
				    wForeignType = ot.wForeignType,
				    wStatus = ot.wStatus,
				    wStatusSMS = ot.wStatusSMS,
				    wCurrCode = ot.wCurrCode,
				    wCapital = ot.wCapital,
				    wRolling = ot.wRolling,
				    wWinLoss = ot.wWinLoss,
				    wStartDate = ot.wStartDate,
				    wEndDate = null,
				    wLastSeqNo = ot.wLastSeqNo,
				    wUpdBy = ot.wUpdBy,
				    wUpdDt = ot.wUpdDt,
				    wGameSiteCode = ot.wGameSiteCode,
				    wCountryCode = ot.wCountryCode,
				    wCustExtID = ot.wCustExtId,
				    wCustExtName = ot.wCustExtName,
				    wCompCommRate = ot.wCompCommRate,
				    wCompDrinkRate = ot.wCompDrinkRate,
				    wCompDiscountRebateRate = ot.wCompDiscountRebateRate
				FROM
				    eForeignTran ot
				Where 
				    RowID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
				    --------------------EXEC Update ForeignTran --------------------------
				    EXEC spa.SetForeignTran @sXMLStr, 'U', @pCompNo, '','N',@sRowID output,@pRtnCode output,@pErrMessage output;
					
				    IF @pRtnCode > 0 BEGIN
				    RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
				    END
				END

				---
				;WITH cteForeignTranSeqNo AS (
					SELECT
    					wForeignTranRID,
						wLastSeqNo = COUNT(wSeqNo)
					FROM
    					eForeignTranDtl
	    			WHERE
    					wStatusForeign != '9' AND wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
					GROUP BY
    					wForeignTranRID
				),
				cteUpdateHeader AS (
					SELECT
						otd.wForeignTranRID, ls.wLastSeqNo,						
						wLastStatusForeign = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusForeign ELSE '' END),
						wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
					FROM
						eForeignTranDtl otd
					LEFT JOIN
            			cteForeignTranSeqNo ls ON otd.wForeignTranRID = ls.wForeignTranRID
					WHERE
						otd.wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
					AND
						otd.wStatusForeign NOT IN ('9')
					GROUP BY
						otd.wForeignTranRID, ls.wLastSeqNo
				)
				UPDATE
					ot
				SET
					wStatus = CASE 
								WHEN wLastStatusForeign = '1' OR (wLastStatusForeign ='6' AND wLastStatusPlace='2') OR wLastStatusForeign = '9' THEN '1' 
								WHEN wLastStatusForeign BETWEEN 2 AND 5 OR (wLastStatusForeign ='6' AND wLastStatusPlace='1') THEN '2'
								WHEN wLastStatusForeign = '10' THEN '3'
								WHEN wLastStatusForeign = '11' THEN '4' 
								ELSE '1' END
				FROM
					eForeignTran ot
				LEFT JOIN
					cteUpdateHeader otd ON ot.RowID = otd.wForeignTranRID
				-----
				SET @sContentNew = 'pForeignTourNo:' + fns.ToString(@pForeignTourNo) + ',' + 
								   'pIsPreview:' + fns.ToString(@pIsPreview)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)
        		EXEC spa.writeTableLog 10, N'1000000001', N'', @sForeignTourRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			COMMIT
		END

		---------------------------------------Start-----------------------------------------------------
		ELSE BEGIN
			--- Get Default Company commission Rate
			-- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate-------------------------------------------------------------
			;WITH cteForeignTranRoll AS (
				SELECT 
					eftd.wForeignTranRID,
					eftdr.wCapitalType,
					SUM(eftdr.wRolling) AS wRolling,
					MAX(eftdr.wCommRate) AS wCommRate
				FROM dbo.eForeignTranDtlRoll eftdr
				INNER JOIN dbo.eForeignTranDtl eftd
					ON eftd.RowID = eftdr.wForeignTranDtlRID
				GROUP BY 
					eftd.wForeignTranRID,
					eftdr.wCapitalType
			)
			INSERT into #sForeignTranDtl (
			    wForeignTourNo, 
			    wForeignTranRID, 
			    wRefNo, 
			    wTranDate, 
			    wAgentCodeIn, 
			    wCustomerRID, 
			    wCustExtID, 
			    wGameSiteTax, 	
			    wCustCommRate, 
			    wCustDrinkRate, 
			    wCustDiscountRebateRate, 
			    wCustAirTicketRebate,
				wCustQuickRepayCommRebateRate,
				wCustFCashRollQuickRepayRebateRate,
			    wCompCommRate, 
			    wCompDrinkRate, 
			    wCompDiscountRebateRate,
				wCapitalType,
			    wCapitalCurrCode, 
			    wCapitalFxRate, 
				wCapitalFxRateDiv,
			    wCustCurrCode, 
			    wCustFxRate, 
				wCustFxRateDiv, 
				wCustRolling,
			    wStatusPlace, 
			    wStatusForeign, 
			    wRatio,
				wDateFxRate,
				wDateFxRateDiv)
			Select 
				@pForeignTourNo, 
				fd.wForeignTranRID, 
				f.wRefNo, 
				fd.wDate, 
				fd.wAgentCodeIn, 
				f.wCustomerRID, 
				f.wCustExtID, 
				isnull(fd.wGameSiteTax,0) as wGameSiteTax,
				isnull(eftdr.wCommRate, 0) as wCustCommRate, 
				isnull(fd.wDrinkRate, 0) as wCustDrinkRate, 
				isnull(fd.wDiscountRebateRate, 0) as wCustDiscountRebateRate, 
				isnull(fd.wAirTicketRebate, 0) as wCustAirTicketRebate, 
				ISNULL(fd.wQuickRepayCommRebateRate, 0) AS wCustQuickRepayCommRebateRate,
				ISNULL(fd.wForeignCashRollQuickRepayRebateRate, 0) AS wCustFCashRollQuickRepayRebateRate,
				isnull(f.wCompCommRate, 0) as wCompCommRate, 
				isnull(f.wCompDrinkRate, 0) as wCompDrinkRate, 
				isnull(f.wCompDiscountRebateRate, 0) as wCompDiscountRebateRate, 
				ISNULL(eftdr.wCapitalType, '') AS wCapitalType,
				isnull(fd.wCapitalCurrCode, 'HKD') as wCapitalCurrCode,  
				isnull(fd.wCapitalFxRate, 1) as wCapitalFxRate, 
				isnull(fd.wCapitalFxRateDiv, 1) as wCapitalFxRate, 
				isnull(fd.wCustCurrCode, 'HKD') as wCustCurrCode, 
				isnull(fd.wCustFxRate, 1) as wCustFxRate,
				isnull(fd.wCustFxRateDiv, 1) as wCustFxRate,
				ISNULL(eftdr.wRolling, 0) AS wCustRolling,
				fd.wStatusPlace, 
				fd.wStatusForeign,
				(Select isnull(sum(fa.wRatio),0) From eForeignTranAgent fa Where fa.wForeignTranRID = fd.wForeignTranRID) as wRatio,
				ISNULL(fd.wDateFxRate, 1) AS wDateFxRate,
				ISNULL(fd.wDateFxRateDiv, 1) AS wDateFxRateDiv
			From eForeignTranDtl fd 
			inner Join eForeignTran f 
				on f.RowID = fd.wForeignTranRID
			INNER JOIN cteForeignTranRoll eftdr
				ON f.RowID = eftdr.wForeignTranRID
			Where 
				fd.wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo = @pForeignTourNo) 
				And fd.wStatusForeign In ('10','11') 
				And fd.wStatusPlace = '2' 
				And fd.wSeqNo = 1		 -- need to check status in 10 & 11, something wcf already update to 11
			Order by wSeqNo

--select t.wForeignTourNo, t.wRefNo, td.* from #sForeignTranDtl td inner join eForeignTran t on t.RowID = td.wForeignTranRID;--return;
							
			--- Checking
			IF (Select count(*) From #sForeignTranDtl Where wCapitalCurrCode is null Or wCustCurrCode is null) > 0 BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Currency Info Not Find'
				raiserror (@pErrMessage, 11, 1)
			END
			
			--- Calculate the Real WinLose
			;With TmpForeign as (
				Select '' as wLinkType, t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, 
						sum(isnull(t.wCustRolling,0)) as wRolling, sum(isnull(fd.wWinLoss,0)) as wWinLoss, 
						(Select isnull(sum(fe.wAmount),0) * -1 From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('EXP') And fd1.wForeignTranRID = fd.wForeignTranRID) as wExpense,
						(Select isnull(sum(fe.wAmount),0) * -1 From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('CASH') And fd1.wForeignTranRID = fd.wForeignTranRID) as wCashOut,
						(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('TIPS') And fd1.wForeignTranRID = fd.wForeignTranRID) as wTips,
						(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('CASHI') And fd1.wForeignTranRID = fd.wForeignTranRID) as wCashIn,
						(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('REDEN') And fd1.wForeignTranRID = fd.wForeignTranRID) as wRedEnv,
						(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('PCASH') And fd1.wForeignTranRID = fd.wForeignTranRID) as wPettyCash,
						(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('EXPRE') And fd1.wForeignTranRID = fd.wForeignTranRID) as wExpRebate,
						t.wCustAirTicketRebate as wAirTicketRebate,
						t.wCapitalType,
						fd.wCapitalCurrCode, t.wCapitalFxRate, t.wCapitalFxRateDiv, fd.wCustCurrCode, 
						fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						fd.wCapitalFxRate as wCapitalToCompFxRate, 
						fd.wCapitalFxRateDiv as wCapitalToCompFxRateDiv,
						fd.wCustFxRate as wCustToCompFxRate, 
						fd.wCustFxRateDiv as wCustToCompFxRateDiv,
						fd.wCapitalFxRate as wCapitalToForeignSiteFxRate, 
						fd.wCapitalFxRateDiv as wCapitalToForeignSiteFxRateDiv,
						fd.wCustFxRate as wCustToForeignSiteFxRate, 
						fd.wCustFxRateDiv as wCustToForeignSiteFxRateDiv,
						fd.wDateFxRate,
						fd.wDateFxRateDiv,
						t.wCustQuickRepayCommRebateRate,
						t.wCustFCashRollQuickRepayRebateRate,
						max(dbo.fnCalcFxRate(t.wCapitalFxRate, t.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eForeignTranDtl fd
					inner join #sForeignTranDtl t on t.wForeignTranRID = fd.wForeignTranRID
					Group by t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, t.wCustAirTicketRebate, 
						t.wCapitalType, fd.wCapitalCurrCode, t.wCapitalFxRate, t.wCapitalFxRateDiv, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						isnull(fd.wCapitalToCompFxRate, t.wCapitalFxRate), isnull(fd.wCapitalToCompFxRateDiv, t.wCapitalFxRateDiv),
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate),	isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv), fd.wDateFxRate,	fd.wDateFxRateDiv,
						t.wCustQuickRepayCommRebateRate, t.wCustFCashRollQuickRepayRebateRate
				union all
---------------------------------Plus EXP , TIPS , CASH (SPECIAL when have DIFF)-------------------------------
				Select (fe.wInOutType) as wLinkType,  t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn,
						(CASE WHEN fe.wInOutType = 'EXP' THEN null ELSE t.wCustomerRID END) as wCustomerRID,
						(CASE WHEN fe.wInOutType = 'EXP' THEN '' ELSE t.wCustExtID END) as wCustExtID, 
						0 as wRolling, 0 as wWinLoss, 
						sum(isnull((CASE WHEN fe.wInOutType = 'EXP' THEN fe.wAmount ELSE 0 END),0)) * -1 as wExpense,
						sum(isnull((CASE WHEN fe.wInOutType in ('CASH') THEN fe.wAmount ELSE 0 END),0)) as wCashOut,
						sum(isnull((CASE WHEN fe.wInOutType in ('TIPS') THEN fe.wAmount ELSE 0 END),0)) as wTips,
						sum(isnull((CASE WHEN fe.wInOutType in ('CASHI') THEN fe.wAmount ELSE 0 END),0)) as wCashIn,
						sum(isnull((CASE WHEN fe.wInOutType in ('REDEN') THEN fe.wAmount ELSE 0 END),0)) as wRedEnv,
						sum(isnull((CASE WHEN fe.wInOutType in ('PCASH') THEN fe.wAmount ELSE 0 END),0)) as wPettyCash,
						sum(isnull((CASE WHEN fe.wInOutType in ('EXPRE') THEN fe.wAmount ELSE 0 END),0)) as wExpRebate,
						0 as wAirTicketRebate,
						t.wCapitalType,
						fd.wCapitalCurrCode, 1 as wCapitalFxRate, 1 as wCapitalFxRateDiv, fd.wCustCurrCode, fe.wCustFxRate, fe.wCustFxRateDiv, fd.wSettleCurrCode,
						1 as wCapitalToCompFxRate, 
						1 as wCapitalToCompFxRateDiv,
						fe.wCustFxRate as wCustToCompFxRate, 
						fe.wCustFxRateDiv as wCustToCompFxRateDiv,
						1 as wCapitalToForeignSiteFxRate, 
						1 as wCapitalToForeignSiteFxRateDiv,
						isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate) as wCustToForeignSiteFxRate, 
						isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv) as wCustToForeignSiteFxRateDiv,
						fd.wDateFxRate,
						fd.wDateFxRateDiv,
						max(dbo.fnCalcFxRate(1, 1, fe.wCustToForeignSiteFxRate, fe.wCustToForeignSiteFxRateDiv)) as wFxRate,
						0 AS wCustQuickRepayCommRebateRate,
						0 AS wCustFCashRollQuickRepayRebateRate
					From eForeignTranDtlInOut fe
					inner join eForeignTranDtl fd on fd.RowID=fe.wForeignTranDtlRID 
					inner join #sForeignTranDtl t on t.wForeignTranRID = fd. wForeignTranRID

------------------------------------Check Diff when CASH-----------------------------
					Where (fe.wInOutType in ('EXP' ,'TIPS') Or 
							(fe.wInOutType not in ('EXP','TIPS' ) And fe.wCustFxRate <> isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate) Or
							 fe.wCustFxRateDiv <> isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv)))
					Group by t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, fe.wInOutType, 
						t.wCapitalType, fd.wCapitalCurrCode, fd.wCustCurrCode, fd.wSettleCurrCode,
						fe.wCustFxRate, fe.wCustFxRateDiv, isnull(fe.wCustToCompFxRate, fe.wCustFxRate), isnull(fe.wCustToCompFxRateDiv, fe.wCustFxRateDiv),
						isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate), isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv),fd.wDateFxRate, fd.wDateFxRateDiv
			)

 --Select * from TmpForeign;return;	  

			,TmpForeignAgent as (		
				
				Select 1 as wSeqNo, wForeignTourNo, wForeignTranRID, '' as wLinkType, 'CUST' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType, wCustRolling AS wRolling, wCustCommRate as wCommRate, wCustDrinkRate as wDrinkRate, wCustDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate,
						wRatio, 1 as wSign
					From #sForeignTranDtl
					GROUP BY wForeignTourNo, wForeignTranRID, wAgentCodeIn, wCapitalType, wCustRolling, wCustCommRate, wCustDrinkRate, wCustDiscountRebateRate, wCustAirTicketRebate, wRatio
				Union All
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_CASH' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, -1 as wSign
					From TmpForeign Where wLinkType = 'CASH'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_TIPS' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, -1 as wSign
					From TmpForeign Where wLinkType = 'TIPS'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_CASHIN' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'CASHI'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_REDENV' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'REDEN'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_PCASH' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'PCASH'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_EXPRE' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'EXPRE'
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType	
				Union ALL			
				Select 4 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_EXP' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100, 1 as wSign
					From TmpForeign Where wLinkType In ('EXP')
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wAgentCodeIn, wCapitalType
				Union All
				Select 5 as wSeqNo, wForeignTourNo, wForeignTranRID, '' as wLinkType, 'COMP_ALL' as wType, '' as wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType, SUM(wCustRolling) AS wRolling, wCustCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCompDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate, 
						wRatio as wRatio, -1 as wSign
					From #sForeignTranDtl
					GROUP BY wForeignTourNo, wForeignTranRID, wCustCommRate, wCompDrinkRate, wCompDiscountRebateRate, wCustAirTicketRebate, wRatio, wCapitalType		
				Union All
				Select 7 as wSeqNo, fd.wForeignTourNo, fd.wForeignTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, fa.wAgentCodeIn as wForeignAgentCodeIn, fa.wParticipantName as wParticipantName,
						fd.wCapitalType, SUM(fd.wCustRolling) AS wRolling, fd.wCustCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
						fa.wRatio as wRatio, -1 as wSign
					From #sForeignTranDtl fd
					Left Join eForeignTranAgent fa on fa.wForeignTranRID = fd.wForeignTranRID
					Left Join mAgent a on a.RowID = fa.wAgentCodeIn
					GROUP BY fd.wForeignTourNo, fd.wForeignTranRID, fa.wAgentCodeIn, fd.wCapitalType, fa.wParticipantName, fd.wCustCommRate, fd.wCompDrinkRate, fd.wCompDiscountRebateRate, fd.wCustAirTicketRebate, fa.wRatio
				Union All
				Select 10 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'COMP_EXP' as wType, '' as wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCapitalType AS wCapitalType, SUM(wRolling) AS wRolling, NULL as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100, -1 as wSign
					From TmpForeign Where wLinkType In ('EXP')
					GROUP BY wForeignTourNo, wForeignTranRID, wLinkType, wCapitalType
			)

--Select * from TmpForeignAgent; return;

			Insert into #sForeignCapitalCurrTran
				(wSeqNo, wForeignTourNo, wForeignTranRID, wRefNo, wTranDate, wType, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wGameSiteTax, 
						 wCapitalType, wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wSign, wRolling, wWinLoss, 
						 wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
						 wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips, wCapitalCurr_CashIn, wCapitalCurr_RedEnv, wCapitalCurr_PettyCash, wCapitalCurr_ExpRebate, 
						 wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_WinLossAfterDiscount,
						 wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate, 
						 wCapitalCurr_QuickRepayCommRebateRate, wCapitalCurr_FCashRollQuickRepayRebateRate,
						 wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wSettleCurrCode, wFxRate, wDateFxRate, wDateFxRateDiv)
			 Select oc.wSeqNo, oc.wForeignTourNo, 
				    (CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN null ELSE oc.wForeignTranRID END) as wForeignTranRID, 
				    (CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN '' ELSE t.wRefNo END) as wRefNo,
				    t.wTranDate, oc.wType, oc.wAgentCodeIn, oc.wForeignAgentCodeIn, oc.wParticipantName, t.wGameSiteTax, 
				    oc.wCapitalType, oc.wCommRate, oc.wDrinkRate, oc.wDiscountRebateRate, oc.wAirTicketRebate, oc.wRatio, oc.wSign,
				    oc.wRolling, wWinLoss, 
				    ---------------------------------------
				    wCapitalCurrCode as wCapitalCurrCode,
					t.wCapitalToCompFxRate AS wCapitalFxRate, 			
				    ---
				    t.wCapitalFxRateDiv,
					1 AS wCapitalFxRateDivRatio,		   
				    ---
				    Round((oc.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Comm,
				    Round((oc.wRolling * (oc.wDrinkRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Drink,
				    isnull(t.wExpense,0) as wCapitalCurr_Exp,

				    -- All Company
					(CASE WHEN oc.wType In ('CUST','CUST_CASH','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wCashOut,0)
								ELSE 0 END) as wCapitalCurr_CashOut,
					(CASE WHEN oc.wType In ('CUST','CUST_TIPS','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wTips,0)
								ELSE 0 END) as wCapitalCurr_Tips,
					(CASE WHEN oc.wType In ('CUST','CUST_CASHIN','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wCashIn,0)
								ELSE 0 END) AS wCapitalCurr_CashIn,
					(CASE WHEN oc.wType In ('CUST','CUST_REDENV','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wRedEnv,0)
								ELSE 0 END) AS wCapitalCurr_RedEnv,
					(CASE WHEN oc.wType In ('CUST','CUST_PCASH','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wPettyCash,0)
								ELSE 0 END) AS wCapitalCurr_PettyCash,
					(CASE WHEN oc.wType In ('CUST','CUST_EXPRE','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wExpRebate,0)
								ELSE 0 END) AS wCapitalCurr_ExpRebate,
					--------------------------------------------------------------

					Round(t.wWinLoss * (isnull(oc.wDiscountRebateRate,0)/100),0) as wCapitalCurr_WinLossDiscountRebate,
					Round(t.wWinLoss * (1- (isnull(oc.wDiscountRebateRate,0)/100)),0) as wCapitalCurr_WinLossAfterDiscount,
					0 as wCapitalCurr_RealWinLoss,
					t.wAirTicketRebate as wCapitalCurr_AirTicketRebate,
					CASE WHEN oc.wCapitalType IN ('CM', 'I') THEN oc.wRolling * (t.wCustQuickRepayCommRebateRate/100) ELSE 0 END,
					CASE WHEN oc.wCapitalType = 'C' THEN oc.wRolling * (t.wCustFCashRollQuickRepayRebateRate/100) ELSE 0 END,					
					---------------------------------------
					wCustCurrCode as wCustCurrCode,
					---
					(CASE WHEN oc.wType In ('CUST','COMP_ALL') THEN 
								t.wCustFxRate						   
						  WHEN oc.wType='COMP' THEN
								t.wCustToCompFxRate 
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE','CUST_EXP','COMP_EXP') THEN
								t.wDateFxRate
						  END) as wCustFxRate,
					---
					t.wCustFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL') THEN 1						  
						  WHEN oc.wType='COMP' THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE','CUST_EXP','COMP_EXP') THEN
								t.wDateFxRateDiv 
						  END) as wCustFxRateDivRatio,
					---
					t.wSettleCurrCode as wSettleCurrCode,

					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wCustFxRate ELSE t.wCustFxRateDiv END
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN	0 
						  ELSE t.wFxRate END)
					 as wFxRate,
					 t.wDateFxRate, 
					 t.wDateFxRateDiv
					-------------------------------------------------
				From TmpForeignAgent oc
				Left Join TmpForeign t on t.wForeignTranRID = oc.wForeignTranRID AND oc.wLinkType = t.wLinkType	AND t.wCapitalType = oc.wCapitalType

--Select * from #sForeignCapitalCurrTran Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn;return;
			-------------------------------------------------------------------------------------------------------------------------
			--- Update FxRate
			Update #sForeignCapitalCurrTran	
					Set wFxRate = wCustFxRate
					Where wType In ('CUST_CASH','CUST_TIPS')

			--- Update Drink to Expense Tran
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sForeignCapitalCurrTran Where wType = 'CUST'),0)
					Where wType = 'CUST_EXP'
			---
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sForeignCapitalCurrTran Where wType = 'COMP'),0)
					Where wType = 'COMP_EXP'
			--------------------------------------------------------
			--- Update WinLoss of All Tran except Exp Tran
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round(wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) * (wRatio/100) * wSign, 0)
					Where wType Not In ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE')

			--- Update WinLoss of COMP, CUST, COMP_ALL Tran for TIPS
			--Update #sForeignCapitalCurrTran	
			--		Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss + wCapitalCurr_Tips, 0)
			--		Where wType In ('COMP_ALL') OR  (wType In ('COMP') AND wForeignAgentCodeIn='' And wParticipantName = N'海外賭場')

			--Update #sForeignCapitalCurrTran	
			--		Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss - wCapitalCurr_Tips, 0)
			--		Where wType In ('CUST')
			------------------------------------------------------------------

			--- Update WinLoss of Expense Tran (Exp - Drink)
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) * (wRatio/100)) 
													+ isnull(wCapitalCurr_Drink,0) + isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ('CUST_EXP', 'COMP_EXP')
			---
			--Update #sForeignCapitalCurrTran	
			--		Set wCapitalCurr_RealWinLoss = (CASE WHEN wCapitalCurr_RealWinLoss > 0 THEN 0 ELSE wCapitalCurr_RealWinLoss END)
			--		Where wType In ('CUST_EXP', 'COMP_EXP')

--Select * from #sForeignCapitalCurrTran Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn;GOTO spEnd;

			-------------------------------------------------------------------------------------------------------------------------
			-- Calculate WinLoss of CustCurr, SettleCurr
			;With TmpForeignWinLoss as (
				Select wSeqNo, wForeignTourNo, wForeignTranRID, wRefNo, wType, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCapitalType, wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, 
					   wRatio, wSign, 
					   wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, 
					   (wCapitalCurr_Comm * wSign) AS wCapitalCurr_Comm, 
					   (wCapitalCurr_Drink * wSign) AS wCapitalCurr_Drink, 
					   wCapitalCurr_Exp, 
					   wCapitalCurr_CashOut, 
					   wCapitalCurr_Tips, 
					   wCapitalCurr_CashIn,
					   (wCapitalCurr_RedEnv * wSign) AS wCapitalCurr_RedEnv,
					   (wCapitalCurr_PettyCash * wSign) AS wCapitalCurr_PettyCash,
					   (wCapitalCurr_ExpRebate * wSign) AS wCapitalCurr_ExpRebate,
					   (wCapitalCurr_WinLossDiscountRebate * wSign) AS wCapitalCurr_WinLossDiscountRebate, 
					   wCapitalCurr_RealWinLoss, 
					   (wCapitalCurr_AirTicketRebate * wSign) AS wCapitalCurr_AirTicketRebate,
					   wCapitalCurr_QuickRepayCommRebateRate AS wCapitalQuickRepayCommRebate, 
					   wCapitalCurr_FCashRollQuickRepayRebateRate AS wCapitalFCashRollQuickRepayRebate,

					   wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCapitalFxRateDivRatio,

					   wCapitalCurr_Comm * dbo.fnZeroThanOneElseValue(wCapitalFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) * 
								wSign * (1 - (wGameSiteTax /100))
					   AS wCustCurr_Comm,

					   wCapitalCurr_Drink * wSign * dbo.fnZeroThanOneElseValue(wCapitalFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) * wCapitalFxRateDivRatio
					   AS wCustCurr_Drink,

					   wCapitalCurr_WinLossDiscountRebate * dbo.fnZeroThanOneElseValue(wCapitalFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) * wCapitalFxRateDivRatio
					   AS wCustCurr_WinLossDiscountRebate,

					   wCapitalCurr_AirTicketRebate * wSign * dbo.fnZeroThanOneElseValue(wCapitalFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) * wCapitalFxRateDivRatio
					   AS wCustCurr_AirTicketRebate,

					   wCapitalCurr_QuickRepayCommRebateRate AS wCustQuickRepayCommRebate, 
					   wCapitalCurr_FCashRollQuickRepayRebateRate AS wCustFCashRollQuickRepayRebate,

					   (wCapitalCurr_RealWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) * 
								wCapitalFxRateDivRatio * (1 - (wGameSiteTax /100))
					   AS wCustCurr_RealWinLoss,
					   ---
					   wSettleCurrCode,

					   wCapitalCurr_Comm * 
								CASE WHEN wCapitalType = 'C' THEN 
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								ELSE 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)
								END 
								* wSign * (1 - (wGameSiteTax /100))
					   AS wSettleCurr_Comm,
					   --
					   wCapitalCurr_Drink * wSign *
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END
					   AS wSettleCurr_Drink,
					   --
					   wCapitalCurr_Exp *
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END
					   AS wSettleCurr_Exp,				   
					   --
					   wCapitalCurr_CashOut * wSign *	 
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END 
					   AS wSettleCurr_CashOut,
					   --
					   wCapitalCurr_CashIn * wSign *  
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END 
					   AS wSettleCurr_CashIn,
					   --
					   wCapitalCurr_RedEnv * wSign * 
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END 
					   AS wSettleCurr_RedEnv,
					   --
					   wCapitalCurr_PettyCash * wSign *  
								CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
								ELSE
									dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
								END 
					   AS wSettleCurr_PettyCash,
					   --
					   wCapitalCurr_ExpRebate * wSign *  
							CASE WHEN wType IN ('CUST_CASH','CUST_TIPS','CUST_CASHIN','CUST_REDENV','CUST_PCASH','CUST_EXPRE') THEN 
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / wCapitalFxRateDivRatio / wCustFxRateDivRatio
							ELSE
								dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
							END 
					   AS wSettleCurr_ExpRebate,
					   --
					   wCapitalCurr_WinLossDiscountRebate * wSign *
							dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
							wCapitalFxRateDivRatio * wCustFxRateDivRatio
					   AS wSettleCurr_WinLossDiscountRebate,
					   --
					   wCapitalCurr_AirTicketRebate * wSign *
							dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
							wCapitalFxRateDivRatio * wCustFxRateDivRatio
					   AS wSettleCurr_AirTicketRebate,
					   --	
					   CASE WHEN wType IN ('CUST_CASH','CUST_TIPS') THEN 
							(wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								wCapitalFxRateDivRatio / wCustFxRateDivRatio
					   ELSE
							(wCapitalCurr_RealWinLoss *	
							dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
							wCapitalFxRateDivRatio * wCustFxRateDivRatio * (1 - (wGameSiteTax /100))
					   END as wSettleCurr_RealWinLoss,
					   --
					   wCapitalCurr_QuickRepayCommRebateRate * wSign *
							dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
							wCapitalFxRateDivRatio * wCustFxRateDivRatio
					   AS wSettleQuickRepayCommRebate,
					   --
					   wCapitalCurr_FCashRollQuickRepayRebateRate * wSign *
							dbo.fnZeroThanOneElseValue(wDateFxRate) / dbo.fnZeroThanOneElseValue(wDateFxRateDiv)
					   AS wSettleFCashRollQuickRepayRebate,

					   wFxRate,
					   wDateFxRate,
					   wDateFxRateDiv
				From #sForeignCapitalCurrTran
			)
			Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCapitalType, wCommRate, wDrinkRate, wFxRate, 
					wDateFxRate, wDateFxRateDiv, wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalCashIn, wCapitalRedEnv, wCapitalPettyCash, 
					wCapitalExpRebate, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalQuickRepayCommRebate, wCapitalFCashRollQuickRepayRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, 
					wCustQuickRepayCommRebate, wCustFCashRollQuickRepayRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleCashIn, wSettleRedEnv, wSettlePettyCash,
					wSettleExpRebate, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleQuickRepayCommRebate, wSettleFCashRollQuickRepayRebate, 
					wSettleRealWinLoss)
			SELECT
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCapitalType, wCommRate, wDrinkRate, wFxRate,
					wDateFxRate, wDateFxRateDiv, wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips, wCapitalCurr_CashIn, wCapitalCurr_RedEnv, wCapitalCurr_PettyCash,
					wCapitalCurr_ExpRebate, wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_AirTicketRebate, wCapitalQuickRepayCommRebate, wCapitalFCashRollQuickRepayRebate, wCapitalCurr_RealWinLoss,
					wCustCurrCode, wCustCurr_Comm, wCustCurr_Drink, wCustCurr_WinLossDiscountRebate, wCustCurr_AirTicketRebate, 
					wCustQuickRepayCommRebate, wCustFCashRollQuickRepayRebate, wCustCurr_RealWinLoss,
					wSettleCurrCode, wSettleCurr_Comm, wSettleCurr_Drink, wSettleCurr_Exp, wSettleCurr_CashOut, wSettleCurr_CashIn, wSettleCurr_RedEnv, wSettleCurr_PettyCash,
					wSettleCurr_ExpRebate, wSettleCurr_WinLossDiscountRebate, wSettleCurr_AirTicketRebate, wSettleQuickRepayCommRebate, wSettleFCashRollQuickRepayRebate, wSettleCurr_RealWinLoss
			from TmpForeignWinLoss


			--- Round WinLose to Hundred Base
			Update s Set wSettleRealWinLoss_Fin = Round(wSettleRealWinLoss/100,0,0) * 100 From #sSettleTran s

			--- Add Customer Drink Tran to SettleTran if Drink >0 to balance the Expense
			Declare @sExpAmt numeric(18,4)
			SET @sExpAmt = isnull((Select sum(wSettleRealWinLoss_Fin) from #sSettleTran Where wType = 'CUST_EXP'), 0)
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCapitalType, wCommRate, wDrinkRate, wFxRate, 
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 3 as wSeqNo, 'CUST_DRINK' as wType, wForeignTourNo, null as wForeignTranRID, '' as wRefNo, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,	
					'' AS wCapitalType, NULL as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, null as wCapitalCurr_Tips,
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut, 
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='CUST' And wSettleDrink <>0
					Group by wForeignTourNo, wAgentCodeIn
			END

			--- Add Company Drink Tran to SettleTran if Drink >0 to balance the Expense
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCapitalType, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 9 as wSeqNo, 'COMP_DRINK' as wType, wForeignTourNo, null as wForeignTranRID, '' as wRefNo, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,	
					'' AS wCapitalType, NULL as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, null as wCapitalCurr_Tips,
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='COMP' And wSettleDrink <>0
					Group by wForeignTourNo, wAgentCodeIn
			END

			--------------------------------------------------------------------------------------------------------------------------------
			--- Calculate the Commission Diff And RealWinLoss Diff
			Update s Set 
				--wSettleCommissionDiff = (Select abs(sum(wSettleRealWinLoss_Fin)) 
				--							From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
				wSettleCommissionDiff = (Select abs(sum(wSettleCommission * CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END)) 
											 From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),

				wSettleDrinkDiff = (Select abs(sum(t.wSettleDrink * (CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END))) 
									   From #sSettleTran t Where wSettleDrink <>0  And t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
				wSettleRealWinLossDiff = (Select sum(t.wSettleRealWinLoss_Fin * (CASE WHEN t.wType IN ('OVERSEA','COMP') THEN -1 ELSE 1 END)) 
											 From #sSettleTran t Where t.wType In ('OVERSEA', 'COMP' ,'COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
				wSettleExchangeDiff = 0
			From #sSettleTran s Where wType ='COMP' And wForeignAgentCodeIn='' And wParticipantName = N'公司'


--Select * from #sSettleTran Order by wForeignTranRID,wSeqNo,  wAgentCodeIn, wForeignAgentCodeIn;return
			--------------------------------------------------------------------------------------------------------------------------------						
			--- Insert Transaction
			BEGIN TRANSACTION					
				Delete From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo

				--- Add Settle Record to Table eForeignTranSettle				
				--Insert into eForeignTranSettle 
				SET @sXMLStr = '';
				SET @sXMLStr = (select
				    wCompNo = @pCompNo,
				    wCurDateTime = @sSettleDateTime,
				    wDate = @sSettleDate,
				    wShift = @sSettleShift,
				    wAgentCodeIn = st.wAgentCodeIn,
					wCapitalType = st.wCapitalType,
				    wCommRate = st.wCommRate,
				    wRatio = st.wRatio,
				    wCapitalCurrCode = st.wCapitalCurrCode,
				    wCapitalCommission = st.wCapitalCommission,
				    wCapitalDrink = st.wCapitalDrink,
				    wCapitalExpense = st.wCapitalExpense,
				    wCapitalCashOut = st.wCapitalCashOut,
					wCapitalCashIn = st.wCapitalCashIn,
					wCapitalRedEnv = st.wCapitalRedEnv,
					wCapitalPettyCash = st.wCapitalPettyCash,
					wCapitalExpRebate = st.wCapitalExpRebate,
				    wCapitalDiscountRebate = st.wCapitalDiscountRebate,
				    wCapitalRealWinLoss = st.wCapitalRealWinLoss,
				    wCustCurrCode = st.wCustCurrCode,
				    wCustCommission = st.wCustCommission,
				    wCustDrink = st.wCustDrink,
				    wCustDiscountRebate = st.wCustDiscountRebate,
				    wCustRealWinLoss = st.wCustRealWinLoss,
				    wSettleCurrCode = st.wSettleCurrCode,
				    wSettleCommission = st.wSettleCommission,
				    wSettleDrink = st.wSettleDrink,
				    wSettleDiscountRebate = st.wSettleDiscountRebate,
				    wSettleRealWinLoss = st.wSettleRealWinLoss_Fin,
				    wSettleRealWinLossDiff = st.wSettleRealWinLossDiff,
				    wSettleCommissionDiff = st.wSettleCommissionDiff,
				    wSettleDrinkDiff = st.wSettleDrinkDiff,
				    wSettleExchangeDiff = st.wSettleExchangeDiff,
				    wCommissionHKD = 0,
				    wDrinkHKD = 0,
				    wRealWinLossHKD = 0,
				    wRealWinLossDiffHKD = 0,
				    wCommissionDiffHKD = 0,
				    wDrinkDiffHKD = 0,
				    wExchangeDiffHKD = 0,
				    wSettleDateTime = @sSettleDateTime,
				    wType = st.wType,
				    wUpdBy = @sUpdBy,
				    wUpdDt = @sNow,
				    wForeignTourNo = st.wForeignTourNo,
				    wForeignTranRID = st.wForeignTranRID,
				    wTranDate = st.wTranDate,
				    wForeignAgentCodeIn = st.wForeignAgentCodeIn,
				    wParticipantName = st.wParticipantName,
				    wDrinkRate = st.wDrinkRate,
				    wFxRate = st.wFxRate,
				    wDiscountRebateRate = st.wDiscountRebateRate,
				    wAirTicketRebate = st.wAirTicketRebate,
				    wCapitalAirTicketRebate = st.wCapitalAirTicketRebate,
				    wCustAirTicketRebate = st.wCustAirTicketRebate,
				    wSettleExpense = st.wSettleExpense,
				    wSettleCashOut = st.wSettleCashOut,
					wSettleCashIn = st.wSettleCashIn,
					wSettleRedEnv = st.wSettleRedEnv,
					wSettlePettyCash = st.wSettlePettyCash,
					wSettleExpRebate = st.wSettleExpRebate,
				    wSettleAirTicketRebate = st.wSettleAirTicketRebate,
				    wRemark = '',
					wCapitalQuickRepayCommRebate = st.wCapitalQuickRepayCommRebate,
					wCustQuickRepayCommRebate = st.wCustQuickRepayCommRebate,
					wSettleQuickRepayCommRebate = st.wSettleQuickRepayCommRebate,
					wCapitalFCashRollQuickRepayRebate = st.wCapitalFCashRollQuickRepayRebate,
					wCustFCashRollQuickRepayRebate = st.wCustFCashRollQuickRepayRebate,
					wSettleFCashRollQuickRepayRebate = st.wSettleFCashRollQuickRepayRebate,
				    wCapitalTips = st.wCapitalTips,
					wDateFxRate = st.wDateFxRate,
					wDateFxRateDiv = st.wDateFxRateDiv
				From #sSettleTran st
				Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet'))


				IF ISNULL(@sXMLStr,'') != ''
				BEGIN
				    --------------------EXEC Update eForeignTranSettle --------------------------
				    EXEC spa.SetForeignTranSettle @sXMLStr, 'I', @pCompNo, '', 'N', @pRtnCode output,@pErrMessage output;
					
				    IF @pRtnCode > 0 BEGIN
					   RAISERROR ('UPDATE ForeignTranSettle ERROR', 16, 1);
				    END
				END  

				IF (@pIsPreview = 'N') BEGIN 
				--- Update wEndDate of eForeignTran
					SET @sXMLStr = '';
					SET @sXMLStr = (SELECT
						RowID = f.RowID,
						wCompNo = f.wCompNo,
						wCageCodeIn = f.wCageCodeIn,
						wCurDateTime = f.wCurDateTime,
						wDate = f.wDate,
						wShift = f.wShift,
						wPeriodCodeIn = f.wPeriodCodeIn,
						wAgentCodeIn = f.wAgentCodeIn,
						wStatus = '4',
						wStatusSMS = 'O',
						wCapital = f.wCapital,
						wRolling = f.wRolling,
						wWinLoss = f.wWinLoss,
						wUpdBy = f.wUpdBy,
						wUpdDt = @sNow,
						wRefNo = f.wRefNo,
						wSPIOURefNo = f.wSPIOURefNo,
						wStartDate = f.wDate,
						wEndDate = Convert(Date, @sSettleDate),
						wLastSeqNo = f.wLastSeqNo,
						wForeignType = f.wForeignType,
						wForeignTourNo = f.wForeignTourNo,
						wCurrCode = f.wCurrCode,
						wGameSiteCode = f.wGameSiteCode,
						wCustomerRID = f.wCustomerRID,
						wCustCName = f.wCustCName,
						wCustExtID = f.wCustExtID,
						wCustExtName = f.wCustExtName,
						wCompCommRate = f.wCompCommRate,
						wCompDrinkRate = f.wCompDrinkRate,
						wCompDiscountRebateRate = f.wCompDiscountRebateRate
					FROM
						eForeignTran f 
					WHERE
						wForeignTourNo = @pForeignTourNo And (wStatus = '3' or wStatus = '4')
					FOR XML RAW('Record'), ROOT('DataSet'))

					--------------------EXEC Update ForeignTran --------------------------
					IF ISNULL(@sXMLStr,'') != ''
					BEGIN
						EXEC spa.SetForeignTran @sXMLStr, 'U', @pCompNo, '', 'N', @sRowID output, @pRtnCode output, @pErrMessage output;
						IF @pRtnCode > 0 BEGIN
						   RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
						END
					END

					--- Update wStatusForeign, wStatusPlace of eForeignTranDtl to (11, 2)
					SET @sXMLStr = '';
					SET @sXMLStr = (SELECT
						RowID = otd.RowID,
						wForeignTranRID = otd.wForeignTranRID,
						wSeqNo = otd.wSeqNo,
						wCompNo = otd.wCompNo,
						wCageCodeIn = otd.wCageCodeIn,
						wCurDateTime = otd.wCurDateTime,
						wDate = otd.wDate,
						wShift = otd.wShift,
						wGunterID = otd.wGunterID,
						wPeriodCodeIn = otd.wPeriodCodeIn,
						wGameSite = otd.wGameSite,
						wGameSiteTax = otd.wGameSiteTax,
						wAgentCodeIn = otd.wAgentCodeIn,
						wRollTranNo = otd.wRollTranNo,
						wCommType = otd.wCommType,
						wCommRate = otd.wCommRate,
						wDrinkRate = otd.wDrinkRate,
						wDiscountRebateRate = otd.wDiscountRebateRate,
						wTableName = otd.wTableName,
						wPlayType = otd.wPlayType,
						wRemark = otd.wRemark,
						wStatusPlace = '2',
						wStatusForeign = '11',
						wStatusSMS = otd.wStatusSMS,
						wCapitalType = otd.wCapitalType,
						wCapital = otd.wCapital,
						wCapitalThisGame = otd.wCapitalThisGame,
						wCapitalTemp = otd.wCapitalTemp,
						wCapitalTempSMS = otd.wCapitalTempSMS,
						wCapitalCurrCode = otd.wCapitalCurrCode,
						wCapitalFxRate = otd.wCapitalFxRate,
						wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
						wCustAmount = otd.wCustAmount,
						wCustCurrCode = otd.wCustCurrCode,
						wCustFxRate = otd.wCustFxRate,
						wCustFxRateDiv = otd.wCustFxRateDiv,
						wSettleCurrCode = otd.wSettleCurrCode,
						wAmount = otd.wAmount,
						wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
						wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
						wCustToCompFxRate = otd.wCustToCompFxRate,
						wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
						wRolling = otd.wRolling,
						wWinLoss = otd.wWinLoss,
						wSendAgentSMS = otd.wSendAgentSMS,
						wOpenBalance = otd.wOpenBalance,
						wOpenBalanceRemark = otd.wOpenBalanceRemark,
						wStartBy = otd.wStartBy,
						wEndBy = otd.wEndBy,
						wUpdBy = otd.wUpdBy,
						wUpdDt = otd.wUpdDt,
						wGunterLogin = otd.wGunterLogin,
						wGunterPassword = otd.wGunterPassword,
						wExternalAgentCodeName = otd.wExternalAgentCodeName,
						wFollowStaff = otd.wFollowStaff,
						wFollowStaffTel = otd.wFollowStaffTel,
						wCapitalTempRemark = otd.wCapitalTempRemark,
						wMainDailySeqNo = otd.wMainDailySeqNo,
						wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
						wExpense = otd.wExpense,
						wCashOut = otd.wCashOut,
						wCreditDay = otd.wCreditDay,
						wAirTicketRebate = otd.wAirTicketRebate,
						wInDateTime = otd.wInDateTime,
						wOutDateTime = otd.wOutDateTime,
						wAuthBy = otd.wAuthBy,
						wPoint = otd.wPoint
					FROM 
						eForeignTranDtl otd
					WHERE
						wForeignTranRID In (Select wForeignTranRID From #sSettleTran Where wForeignTranRID is not null) 
						And wStatusForeign = '10'
					FOR XML RAW('Record'), ROOT('DataSet'))
			
					IF ISNULL(@sXMLStr,'') != ''
					BEGIN
						--------------------EXEC Update ForeignTranDtl --------------------------
						EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pCompNo, '','N',@sRowID output,@pRtnCode output,@pErrMessage output;
					
						IF @pRtnCode > 0 BEGIN
						   RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
						END
					END

					--/*
					--- 營運單 [use credit & 現金〕
					--- 營運單暫存 [負數, if customer need return but not know which 單,need to add 暫存 and account will settle at morning〕
					--- 凍結單 [hold 存卡]
					Insert into #sSpecialIOUUpdate 
							(wForeignTourNo, wForeignTranRID, wRefNo, wSettleCurrCode, wCustRealWinLoss, wIOUAdjustAmt, wHoldAjustAmt, wMarkerDays)
					Select s.wForeignTourNo, s.wForeignTranRID, s.wRefNo, s.wSettleCurrCode,
						   wCustRealWinLoss = s.wSettleRealWinLoss_Fin,
						   wIOUAdjustAmt = s.wSettleRealWinLoss_Fin * -1,	-- if wIOUAdjustAmt less than zero, mean 客人未取 otherwise 客人借貸
						   wHoldAjustAmt = (CASE WHEN s.wSettleRealWinLoss_Fin > 0 THEN 0 ELSE s.wSettleRealWinLoss_Fin * -1 END), -- if wHoldAjustAmt =0, mean 客人win otherwise 客人lose
						   wMarkerDays = isnull(fd.wCreditDay,0)
					From #sSettleTran s 
					Left join (Select fd.wForeignTranRID, max(wCreditDay) as wCreditDay from eForeignTranDtl fd 
							 Where wForeignTranRID In (Select wForeignTranRID From #sSettleTran Where wForeignTranRID is not null)
							 Group by fd.wForeignTranRID) fd 
						on fd.wForeignTranRID = s.wForeignTranRID
					Where s.wType = 'CUST'
				END 
				--select * from #sSpecialIOUUpdate; return;
							
				-----------------------------------------------------
				--*/
				--- Write Log
				SET @sContentNew = 'pForeignTourNo:' + fns.ToString(@pForeignTourNo) + ','  + 
								   'pIsPreview:' + fns.ToString(@pIsPreview)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  +								    
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)
				EXEC spa.writeTableLog 10, N'1000000001', N'', @sForeignTourRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow			
			COMMIT
		END
		/************************************************/
		/* RESULT */
		Select 
		  distinct 
		  fd.RowID,
		  fd.wAgentCodeIn
		from #sSettleTran s
		inner join eForeignTran ft
		  on ft.RowID = s.wForeignTranRID
		inner join eForeignTranDtl fd
		  on ft.RowID = fd.wForeignTranRID
		  and ft.wLastSeqNo = fd.wSeqNo

		
		----------------------------------------------------
	
		set @pRtnCode = 0
		set @pErrMessage = 'OK'

		if object_id('tempdb..#sSettleTran') is not null
		drop table #sSettleTran
		if object_id('tempdb..#sForeignTranDtl') is not null
		drop table #sForeignTranDtl
		if object_id('tempdb..#sSpecialIOUUpdate') is not null
		drop table #sSpecialIOUUpdate
		if object_id('tempdb..#sForeignCapitalCurrTran') is not null
		drop table #sForeignCapitalCurrTran

		RETURN 0        		
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
			
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<ForeignTourNo:' + fns.ToString(@pForeignTourNo) + '>'  + 
						'<IsPreview:' + fns.ToString(@pIsPreview) +'>' +						
						'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output--, @pErrMessage output
	
		RETURN -1
	END CATCH
END




GO
