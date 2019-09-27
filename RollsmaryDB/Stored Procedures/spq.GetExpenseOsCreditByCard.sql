SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseOsCreditByCard]
(
	/*
		-------------------------------------------------------
		Card Expense formule (return outstanding credit) :		
		<<SunCity Card>>
			** 扣 priority (**增送積分 > 前食津 > 本月食津 > 現金 > 信用額)
			
			---------------------------------------------
			Step 1: (Share)		Remain食津 =前食津 + 本月食津 - 消費(內)
					(Non-Share)	Remain食津 =前食津 + 本月食津 - 消費(內)
			>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
			Step 1: 
			(Share)		Remain食津 =
			if 增送積分 > 消費(內)	
				前食津 + 本月食津 
			ELSE
				增送積分 + 前食津 + 本月食津 - 消費(內)

			(Non-Share)	Remain食津 =
			if 增送積分 - 消費(內) > 消費(內)(Non-Share)
				前食津 + 本月食津
			ELSE
				(增送積分 - 消費(內)) + 前食津 + 本月食津 - 消費(內)(Non-Share)
			---------------------------------------------			
			
			Step 2: (Share)	Real卡消費 = 卡消費 * (X)  
					(X) => check Remain (BF Drink + current)
							if Remain食津 < card expense, then (total drink * 0.8)
							if Remain食津 >= card expense, then (card expense / 0.8)
			if (@pExpense is Share Exp)
				Step 3: Remain Credit = 現金 + 信用額 - (Non-Share) Over消費(內) 
				Step 4:	Remain Credit = Remain Credit + (Share) Remain食津 - (Share) 消費(內) - Real卡消費 
			else
				Step 3: Remain Credit = 現金 + 信用額 - (Share) Over消費(內) - Real卡消費 
				Step 4:	Remain Credit = Remain Credit + (Non-Share) Remain食津 - (Non-Share) 消費(內)
			---
			if > 0, ok else retun no allow			
		---
		<<Elite Card>> (from Elite Db- vwEliteCustInfo)
			** 扣 priority (尊華分 > 本月消費額)
			** 尊華分 [wPointShare, wPointNonShare], 本月消費額 [wCreditGrantedShare, wCreditGrantedNonShare]
			Step 1: (Share)		Remain食津 =尊華分 + 本月消費額 - 消費(內)
					(Non-Share)	Remain食津 =尊華分 + 本月消費額 - 消費(內)
			Step 2: (Share)	Real卡消費 = 卡消費 * (X)  
					(X) => check (BF Drink + current) > card expense
							if Remain食津 < card expense, then (total drink * 0.8)
							if Remain食津 >= card expense, then (card expense / 0.8)
			if (@pExpense is Share Exp)
				Step 3:	Remain Credit = (Share) Remain食津 - (Share) Over消費(內) - Real卡消費 
			else
				Step 3:	Remain Credit = (Non-Share) Remain食津 - (Share) Over消費(內)
			---
			if > 0, ok else retun no allow
		-------------------------------------------------------
		Declare @sRemainCreditsRtn numeric(18,4)
		-- exec dbo.spqGetExpenseOsCreditByCard 10, '1680268803000288', 'SUN', '201302', 0, 'E', 1000, @sRemainCreditsRtn output		
		exec dbo.spqGetExpenseOsCreditByCard 10, '1680268803000288', 'SUN', '201302', 0, 'I', 10000, @sRemainCreditsRtn output		
		select @sRemainCreditsRtn
		------
		Declare @sRemainCreditsRtn numeric(18,4)
		exec dbo.spqGetExpenseOsCreditByCard 10, '1680288800000038', 'ELITE', '201302', 0, 'E', 1000, @sRemainCreditsRtn output
		select @sRemainCreditsRtn

		exec [spq].[GetExpenseOsCreditByCard] 10,'', '', 'ELITE', '201506',null, 'E', 1000, 0,'',''
	*/
	@pCompNo		AS int,
	@pCageCodeIn	As varchar(14),
	@pCardNo		AS nvarchar(64),
	@pType			AS varchar(10),			--- 'SUN'-Suncity Card, 'ELITE'-Elite Card
	@pYearMth		AS varchar(6),		
	@pExpDatetime	AS datetime = NULL,
	@pExpType		AS varchar(2) = 'I',		--- E/I (External/Internal)
	@pExpense		AS numeric(18,4),
	@pRemainCredit	AS numeric(18,4) OUTPUT,
	@pErrCode		AS INT = 0 OUTPUT,
	@pErrMsg		AS NVARCHAR(200) OUTPUT
)
AS
SET NOCOUNT ON 
BEGIN	
	CREATE TABLE #sAgentInfo (		
		wCardNo varchar(50),
		wAgentCodeIn varchar(14),
		wEliteCodeIn varchar(14),
		wBFDrink_Share numeric(18,4) default 0,
		wBFDrink_NonShare numeric(18,4) default 0,
		wDrink_Share numeric(18,4) default 0,
		wDrink_NonShare numeric(18,4) default 0,
		wCash numeric(18,4) default 0,
		wCredit numeric(18,4) default 0,
		wElitePoint_Share numeric(18,4) default 0,
		wElitePoint_NonShare numeric(18,4) default 0,
		wEliteDrink_Share numeric(18,4) default 0,
		wEliteDrink_NonShare numeric(18,4) default 0,
		wCurExpense_Share numeric(18,4) default 0,
		wCurExpense_NonShare numeric(18,4) default 0,
		wCurExpense_Share_Card numeric(18,4) default 0,
		wCurExpense_NonShare_Card numeric(18,4) default 0,
		wExpense_Share numeric(18,4) default 0,
		wExpense_NonShare numeric(18,4) default 0,
		wExpense_Share_Card numeric(18,4) default 0,
		wExpense_NonShare_Card numeric(18,4) default 0,
		wRemainDrink_Share numeric(18,4) default 0,
		wRemainDrink_NonShare numeric(18,4) default 0,
		wOverExp_Share numeric(18,4) default 0,
		wOverExp_NonShare numeric(18,4) default 0
	);
	CREATE TABLE #sEliteCardInfo (
		wCardNo nvarchar(64),
		wEliteCodeIn varchar(14),
		wCreditGrantedShare decimal(18,2) default 0,
		wCreditGrantedNonShare decimal(18,2) default 0,
		wPointShare decimal(38,2) default 0,
		wPointNonShare decimal(38,2) default 0
	);
	CREATE TABLE #CommList 
	(	
		wCompNo int,    	
		wCageCodeIn varchar(14),
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
	);

	DECLARE @sDbName AS NVARCHAR(100), @sql NVARCHAR(MAX);	
	DECLARE @pDrinkGrp	AS INT = 0;	--- 0 - Share, 1 = Non-Share

	SELECT @sDbName = db_name();
	IF @pCompNo = 0
		EXEC spq.GetMainCompNo
		--(
			@pLocationCompNo	= NULL,
			@pLocationGrp		= 'mac01',
			@rtn				= @pCompNo OUTPUT;
		--)

	SELECT TOP 1 @pDrinkGrp = ISNULL(wDrinkGrp, 0) FROM dbo.mCompany WHERE wCompNo = @pCompNo;	

	BEGIN TRY
		IF ISNULL(@pYearMth, '') = ''
			SELECT TOP 1 @pYearMth = wYear + wMonth FROM dbo.mSettlePeriod 
				WHERE wStartDateTime <= @pExpDatetime AND wEndDateTime >= @pExpDatetime 
					AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn;

		IF ISNULL(@pYearMth, '') = ''
			RAISERROR ('Invalid Settle Period', 16, 1);
		-----------------------------------------------------------------------

		Declare @sDrinkGrp int, @sAgentCodeIn varchar(14), @sBonusPoints NUMERIC (18,4) = 0
		SET @pRemainCredit = -1;	
		IF @pCardNo = '' BEGIN
			return;
		END
		IF @pDrinkGrp = 1 And @pExpType = 'E' BEGIN
			return;
		END
		--- Get Data From Elite DB if Elite Card
		IF @pType = 'SUN' BEGIN
			Set @sAgentCodeIn = (Select top 1 wAgentCodeIn From dbo.mAgentCard Where wStatus='A' And wCardNo=@pCardNo)
			IF isnull(@sAgentCodeIn,'') = '' BEGIN
				SET @pRemainCredit = -9999;return;
			END

		--Bonus Points
		SELECT @sBonusPoints = isnull(SUM(wPoints), 0)
		FROM dbo.vwBonusPoints WHERE wAgentCodeIn = @sAgentCodeIn and wYearMth = @pYearMth - 1 --and (@pLocationGrp = '' or @pLocationGrp = 'mac01')

		END
		ELSE IF @pType = 'ELITE' BEGIN
			/*
				Card Status
				UNACTIVE  ---未激活(新建卡后因為UO狀態為未激活，需要加多一個步驟，激活)
				ACTIVE    ---正常使用
				SUSPEND,  --- 掛失, pos 機將不能使用
				EXPIRED,  --- 已經過期
				FROZEN,  ---(输错密码5次将冻结的账户)
				CLOSED    --- 停用
			*/
			BEGIN TRY
				SET @sql = N'Select wCardNum, wEliteCodeIn, isnull(wCreditGrantedShare,0), isnull(wCreditGrantedNonShare,0), isnull(wPointShare,0), isnull(wPointNonShare,0) ' +
							' From EliteCard.dbo.vwEliteCustInfo Where wStatus=''ACTIVE'' And wCardStatus=''ACTIVE'' ' +
							' And wCardNum=N''' + @pCardNo +'''';
				INSERT #sEliteCardInfo EXEC sys.sp_executesql @sql;			
				--Select * from #sEliteCardInfo; return
			END TRY
			BEGIN CATCH
				-- catch
				SET @pRemainCredit = -9999;return;
				/*
				DECLARE @ErrorMessage NVARCHAR(4000); -- Message text.
				DECLARE @ErrorSeverity INT; -- Severity.
				DECLARE @ErrorState INT; -- State
				SELECT 
					@ErrorMessage = ERROR_MESSAGE(),
					@ErrorSeverity = ERROR_SEVERITY(),
					@ErrorState = ERROR_STATE();    
					RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
				*/
			END CATCH		
		END

		--- Process
		Insert into #sAgentInfo (wCardNo) Select @pCardNo
		Set @sDrinkGrp = (CASE WHEN @pExpType = 'E' THEN 0 ELSE @pDrinkGrp END)
		Update #sAgentInfo Set wCurExpense_Share = (CASE WHEN @sDrinkGrp = 0 And @pExpType = 'I' THEN @pExpense ELSE 0 END), 
							   wCurExpense_Share_Card = (CASE WHEN @sDrinkGrp = 0 And @pExpType = 'E' THEN @pExpense ELSE 0 END), 
							   wCurExpense_NonShare = (CASE WHEN @sDrinkGrp = 1 And @pExpType = 'I' THEN @pExpense ELSE 0 END),
							   wCurExpense_NonShare_Card = (CASE WHEN @sDrinkGrp = 1 And @pExpType = 'E' THEN @pExpense ELSE 0 END)
		---
		IF (@pType = 'SUN') BEGIN
			Update #sAgentInfo Set wAgentCodeIn= @sAgentCodeIn;
			--- 前食津, 消費, 本月食津, 佣金
			Insert into #CommList
				exec dbo.spqGetAgentCommDrink 0, @pYearMth, @sAgentCodeIn, '', 'Y', 'Y', 'Y', '', ''
	--select * from #CommList;return;
			---
			;With TmpCommLst as (
				Select co.wAgentCodeIn, 
						sum(isnull(co.wBFDrinkShare,0)) as wBFDrinkShare, sum(isnull(co.wBFDrinkNonShare,0)) as wBFDrinkNonShare,
						sum(isnull(co.wDrinkShare,0)) as wDrinkShare, sum(isnull(co.wDrinkNonShare,0)) as wDrinkNonShare,
						sum(isnull((CASE WHEN c.wDrinkGrp=0 THEN co.wExpense ELSE 0 END) ,0)) as wExpenseShare, 
						sum(isnull((CASE WHEN c.wDrinkGrp=1 THEN co.wExpense ELSE 0 END) ,0)) as wExpenseNonShare,
						sum(isnull((CASE WHEN c.wDrinkGrp=0 THEN co.wExpenseC ELSE 0 END) ,0)) as wExpenseCShare, 
						sum(isnull((CASE WHEN c.wDrinkGrp=1 THEN co.wExpenseC ELSE 0 END) ,0)) as wExpenseCNonShare
					From #CommList co
						inner join dbo.mCompany c on c.wCompNo = co.wCompNo
						inner join dbo.mCage cg on cg.wCageCodeIn = cg.wCageCodeIn
					Group by co.wAgentCodeIn
			)
			Update a Set a.wBFDrink_Share= isnull(b.wBFDrinkShare,0), a.wBFDrink_NonShare= isnull(b.wBFDrinkNonShare,0),
						 a.wDrink_Share = isnull(b.wDrinkShare,0), a.wDrink_NonShare= isnull(b.wDrinkNonShare,0),
						 a.wExpense_Share= isnull(b.wExpenseShare,0) + isnull(a.wCurExpense_Share,0), 
						 a.wExpense_Share_Card = isnull(b.wExpenseCShare,0) + isnull(a.wCurExpense_Share_Card,0),  
						 a.wExpense_NonShare= isnull(b.wExpenseNonShare,0) + isnull(a.wCurExpense_NonShare,0),  
						 a.wExpense_NonShare_Card = isnull(b.wExpenseCNonShare,0) + isnull(a.wCurExpense_NonShare_Card,0)  
				From #sAgentInfo a
				Left Join TmpCommLst b on b.wAgentCodeIn = a.wAgentCodeIn
			--- 現金 ??
			Update #sAgentInfo Set wCash=isnull((Select 0 From dbo.mAgentCard c Where c.wStatus='A' And c.wCardNo=@pCardNo),0)
			--- 信用額
			Update #sAgentInfo Set wCredit=isnull((Select c.wCreditAmt From dbo.mAgentCard c Where c.wStatus='A' And c.wCardNo=@pCardNo),0)
			--- Result	
			Update #sAgentInfo Set 
					wRemainDrink_Share = (
					CASE WHEN @sBonusPoints > wExpense_Share THEN
					wBFDrink_Share + wDrink_Share ELSE
					CASE WHEN wBFDrink_Share + wDrink_Share + @sBonusPoints - wExpense_Share <= 0 
					THEN 0 ELSE wBFDrink_Share + wDrink_Share + @sBonusPoints - wExpense_Share END END),

					wRemainDrink_NonShare = (
					CASE WHEN @sBonusPoints - wExpense_Share > wExpense_NonShare THEN
					wBFDrink_NonShare + wDrink_NonShare ELSE
					CASE WHEN (@sBonusPoints - wExpense_Share) + wBFDrink_NonShare + wDrink_NonShare - wExpense_NonShare <= 0 
					THEN 0 ELSE (@sBonusPoints - wExpense_Share) + wBFDrink_NonShare + wDrink_NonShare - wExpense_NonShare END END),

					wOverExp_Share = (CASE WHEN wBFDrink_Share + wDrink_Share + @sBonusPoints - wExpense_Share <= 0 
											THEN wBFDrink_Share + wDrink_Share + @sBonusPoints - wExpense_Share ELSE 0 END) * -1,

					wOverExp_NonShare = (CASE WHEN 
					CASE WHEN @sBonusPoints - wExpense_Share > 0 THEN @sBonusPoints - wExpense_Share ELSE 0 END 
					+ wBFDrink_NonShare + wDrink_NonShare - wExpense_NonShare <= 0 
					THEN (@sBonusPoints - wExpense_Share) + wBFDrink_NonShare + wDrink_NonShare - wExpense_NonShare ELSE 0 END) * -1
			---
			Update #sAgentInfo Set 
					wExpense_Share_Card = (CASE WHEN wExpense_Share_Card = 0 THEN 0 ELSE
												(CASE WHEN wRemainDrink_Share < wExpense_Share_Card THEN wExpense_Share_Card * 0.8 ELSE
													wExpense_Share_Card / 0.8 END)
											END),
					wExpense_NonShare_Card = 0
	--select * from #sAgentInfo;	
			---			
			IF (@sDrinkGrp = 0) BEGIN	-- Share
				-- if NonShare Drink Balance over, then use Cash And Credit
				Select @pRemainCredit = (CASE WHEN wCash + wCredit - wOverExp_NonShare <= 0 THEN 0 ELSE wCash + wCredit - wOverExp_NonShare END) From #sAgentInfo
				-- if NonShare Drink Balance over, that mean all Cash And Credit Used
				Select @pRemainCredit = @pRemainCredit + wRemainDrink_Share - wOverExp_Share - wExpense_Share_Card From #sAgentInfo
			END
			ELSE BEGIN
				-- if Share Drink Balace over, then use Cash And Credit
				Select @pRemainCredit = (CASE WHEN wCash + wCredit - wOverExp_Share - wExpense_Share_Card  <= 0 THEN 0 
											ELSE wCash + wCredit - wOverExp_Share - wExpense_Share_Card  END) From #sAgentInfo
				-- if Share Drink Balace over, that mean all Cash And Credit Used
				Select @pRemainCredit = @pRemainCredit + wRemainDrink_NonShare - wOverExp_NonShare From #sAgentInfo
			END
		END
		ELSE IF (@pType = 'ELITE') BEGIN
			--- 尊華分, 本月消費額
			Update a Set a.wEliteCodeIn= ec.wEliteCodeIn,
							a.wElitePoint_Share= isnull(ec.wPointShare,0), a.wElitePoint_NonShare= isnull(ec.wPointNonShare,0),
							a.wEliteDrink_Share= isnull(ec.wCreditGrantedShare,0), a.wEliteDrink_NonShare= isnull(ec.wCreditGrantedNonShare,0) 
				From #sAgentInfo a 
				Left Join #sEliteCardInfo ec on ec.wCardNo=a.wCardNo;
			--- 消費

			--DECLARE @sUseArch VARCHAR(1)
			--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
			DECLARE @sTable VARCHAR(50),
					@sDateTime VARCHAR(20),
					@sUseArcheExpTran VARCHAR(1);

			SET @sTable = 'eExpTran';
			SET @sDateTime = CONCAT(@pYearMth, '01') ;
			EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
								@pDateTime = @sDateTime,  -- varchar(20)
								@pUseArch =  @sUseArcheExpTran OUTPUT;
			;With cteAllExpTran AS (
				SELECT eet.wAmount, eet.wCompNo, eet.wCageCodeIn, eet.wEliteCodeIn, eet.wPeriodCodeIn FROM dbo.eExpTran AS eet
				UNION ALL
				SELECT vet.wAmount, vet.wCompNo, vet.wCageCodeIn, vet.wEliteCodeIn, vet.wPeriodCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
			),
			TmpExp as (
				Select a.wEliteCodeIn,
						sum((CASE WHEN c.wDrinkGrp=0 And @pExpType = 'I' THEN e.wAmount ELSE 0 END)) as wExpenseShare,
						sum((CASE WHEN c.wDrinkGrp=1 And @pExpType = 'I' THEN e.wAmount ELSE 0 END)) as wExpenseNonShare,
						sum((CASE WHEN c.wDrinkGrp=0 And @pExpType = 'E' THEN e.wAmount ELSE 0 END)) as wExpenseCShare,
						sum((CASE WHEN c.wDrinkGrp=1 And @pExpType = 'E' THEN e.wAmount ELSE 0 END)) as wExpenseCNonShare
					From cteAllExpTran e
					inner join dbo.mCompany c on c.wCompNo=e.wCompNo
					inner join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
					inner Join #sAgentInfo a on a.wEliteCodeIn = e.wEliteCodeIn				
					inner join dbo.mSettlePeriod s on s.wPeriodCodeIn=e.wPeriodCodeIn
					Where isnull(a.wEliteCodeIn,'') != '' And s.wYear+s.wMonth=@pYearMth
					Group by a.wEliteCodeIn
			)
			Update a Set 
					a.wExpense_Share= isnull(e.wExpenseShare,0) + isnull(a.wCurExpense_Share,0), 
					a.wExpense_Share_Card = isnull(e.wExpenseCShare,0) + isnull(a.wCurExpense_Share_Card,0),  
					a.wExpense_NonShare= isnull(e.wExpenseNonShare,0) + isnull(a.wCurExpense_NonShare,0),  
					a.wExpense_NonShare_Card = isnull(e.wExpenseCNonShare,0) + isnull(a.wCurExpense_NonShare_Card,0)  
				From #sAgentInfo a
				Left Join TmpExp e on e.wEliteCodeIn = a.wEliteCodeIn

			--- Result
			Update #sAgentInfo Set 
					wRemainDrink_Share = (CASE WHEN wElitePoint_Share + wEliteDrink_Share - wExpense_Share <= 0 
											THEN 0 ELSE wElitePoint_Share + wEliteDrink_Share - wExpense_Share END),
					wRemainDrink_NonShare = (CASE WHEN wElitePoint_NonShare + wEliteDrink_NonShare - wExpense_NonShare <= 0 
												THEN 0 ELSE wElitePoint_NonShare + wEliteDrink_NonShare - wExpense_NonShare END),
					wOverExp_Share = (CASE WHEN wElitePoint_Share + wEliteDrink_Share - wExpense_Share <= 0 
											THEN wElitePoint_Share + wEliteDrink_Share - wExpense_Share ELSE 0 END) * -1,
					wOverExp_NonShare = (CASE WHEN wElitePoint_NonShare + wEliteDrink_NonShare - wExpense_NonShare <= 0 
											THEN wElitePoint_NonShare + wEliteDrink_NonShare - wExpense_NonShare ELSE 0 END) * -1
			---
			Update #sAgentInfo Set 
					wExpense_Share_Card = (CASE WHEN wExpense_Share_Card = 0 THEN 0 ELSE
												(CASE WHEN wRemainDrink_Share < wExpense_Share_Card THEN wExpense_Share_Card * 0.8 ELSE
													wExpense_Share_Card / 0.8 END)
											END),
					wExpense_NonShare_Card = 0
	--select * from #sAgentInfo;	
			IF (@sDrinkGrp = 0) BEGIN	-- Share
				Select @pRemainCredit = wRemainDrink_Share - wOverExp_Share - wExpense_Share_Card From #sAgentInfo
			END
			ELSE BEGIN
				Select @pRemainCredit = wRemainDrink_NonShare - wOverExp_NonShare From #sAgentInfo
			END
		END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sAgentInfo') IS NOT NULL
		DROP TABLE #sAgentInfo
	IF OBJECT_ID('tempdb..#sEliteCardInfo') IS NOT NULL
		DROP TABLE #sEliteCardInfo
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList	
END
GO
