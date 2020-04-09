SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentPointExp_V2]
(
	/*

DECLARE @pRtnCode INT,
        @pErrMessage NVARCHAR(2000);
EXEC test.GetAgentPointExp_V2 @pYearMth = '201911',                    -- varchar(6)
                             @pAgentCodeIn = '6100021849',                -- varchar(14)
                             @pLineGrp = N'',                   -- nvarchar(10)
                             @pRtnCode = @pRtnCode OUTPUT,      -- int
                             @pErrMessage = @pErrMessage OUTPUT -- nvarchar(2000)

	*/	

	
    @pYearMth VARCHAR(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
	
	/** 
		@pLocationGrp = ''			-- For 查數易 Agent Summary get comm drink, only return commListDtl table
		@pLocationGrp = LocationGrp	-- For 獨立場月結 (old)
		@pLocationGrp = 'ALL'		-- For 綜合月結 [所有場mix] (new)
		-----------------------------------------
		Current MonthEnd gei Location:
		mac01
		aust01
		philip02 [philip02 +philip01] (卡卡灣, exclude all PHP Rolling)
		kor01
		-----------------------------------------
		Card Expense Compare Rule:
			*** total 積分= 前累積分+Free Expense+當月積分+匯入澳門積分			
			if total 積分 < bf card expense, then (total drink * 0.8)
			if total 積分 >= bf card expense, then (card expense / 0.8)
		轉碼 Remark:
			-- AUD Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) HKD [macau 出海外糧]
			-- CNY Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) CNY [macau 出海外糧]
			-- Import Drink (馬尼拉,澳門) -> (HKDToLocal:Divide DailyRate)
		Other Remark:
			-- 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
			-- 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
			-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)		
			-- Macaua, Philip 佣金 扣其他場消費, 要 1:0.8
		-----------------------------------------
		deduct flow:
		step 01  -> 積分表	-Get All Points (贈送積分, Free Expense, 前累積分, 當月積分)
							-Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
					** 扣積分Priority: 贈送積分> 過期積分 (前累+本月) > Free Expense> 前累積分> 當月積分> Global 馬尼拉,澳門積分
					** 扣消費Priority: 負積分> 累欠費(前欠消費+本月消費) > 累欠卡消費(前欠卡消費+本月卡消費)
					** 贈送積分 & Global (馬尼拉,澳門)積分互扣1:1, 其他地方8拆使用
					** 贈送積分(澳門), 月息積分(澳門), 澳洲積分, 韓國積分(其實韓國係無積分)=> 無折現
		-------
		step 02  -> Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
					Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
				    Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
		-------
		step 03  -> negative Card Expense Deduct positive card Expense
		step 04  -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
		-------
		#1: 消費 = (負積分(1) + 前欠消費(包括前卡消費)(2) + 本月消費(3))
		#2: 積分 = (前累電投積分(1) + 月息積分(2) + 本月電投積分(3) + 前累積分(4) + 當月積分(5) + 前累永利通用積分(6))
		step 05  -> SET Expense DeductPriority (通用消費>永利消費)
		
		-------
		step 05A1 -> Create #sDeduct_ExpCompareList (Local)
				  -> 贈送積分 - 消費#1
					 (base on wDrinkDeductPriority) 	
		-------
		step 05B1 -> Create #sDeduct_ExpCompareList (Local)
				  -> (過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)	

		step 05B2 -> Create #sDeduct_ExpCompareList (Local)
				  -> (未過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)	
		-------
		step 05C1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費)
				  -> Step 05C1 Point 2 - 贈送積分扣(前欠卡消費)
				  -> Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費)
				  -> Step 05C1 Point 4 - 贈送積分扣(永利用大)
				  -> Step 05C1 Point 5 - 贈送積分扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)
		-------
		step 05D1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D1 Point 1 - 過期積分#2 扣(負積分 + 前欠消費)
				  -> Step 05D1 Point 2 - 過期積分#2 扣(前欠卡消費)
				  -> Step 05D1 Point 3 - 過期積分#2 扣(本月消費 + B分消費)
				  -> Step 05D1 Point 4 - 過期積分#2 扣(永利用大)
				  -> Step 05D1 Point 5 - 過期積分#2 扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)

		step 05D2 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D2 Point 1 - 未過期積分#2 扣(負積分 + 前欠消費) 
				  -> Step 05D2 Point 2 - 未過期積分#2 扣(前欠卡消費)
				  -> Step 05D2 Point 3 - 未過期積分#2 扣(本月消費 + B分消費) 
				  -> Step 05D2 Point 4 - 未過期積分#2 扣(永利用大) 
				  -> Step 05D2 Point 5 - 未過期積分#2 扣(本月卡消費) 
					 (base on wDrinkDeductPriority) (通用>永利)
		------- 	
		step 06  -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)	
		-------
	**/
)
AS
BEGIN

/*
	DECLARE @rst table(
		   wAgentCodeIn varchar(14),
           wAgentCode_Display Nvarchar(30),
           wCName Nvarchar(50),
           wType varchar(20),
           wLocationGrp varchar(10),
           wCurrCode varchar(3),
           wAmount_Share decimal(18,4),
		   wAmount_WynnShare decimal(18,4),
           wAmount_NonShare decimal(18,4)
	
	)
	select * from @rst
	return;
	--*/
	
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET XACT_ABORT ON;  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
-- added by clifford
--    	

	-- HotFix 2018-04-18 by Nick
        SET @pLineGrp = '';

        DECLARE @sCageDate DATE;
		--2018-11-05 OP#23371  [一熊API] yearmth不傳, 默認為當月 參考  [apiGet].[SUN_GetAgentSummary]
	    Declare  @sCutOffDate Datetime
	 -- User Assigned YYYYMM
       --If @pYearMth !=''
       If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
       begin
              Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
       end
       else
       begin
              -- Get Current Date of Shift
              Set @sCutOffDate = CONVERT(date, Getdate())
       end
       --2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
       SELECT @pYearMth = msp.wYear + msp.wMonth
       FROM dbo.mSettlePeriod msp WITH(NOLOCK)
       WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;


        DECLARE @sTryRunDeveloperTestMode VARCHAR(1) = 'Y';
	-- set to Y when testing the TryRun when develop (for code testing) 
        SET @sTryRunDeveloperTestMode = 'Y';

        IF @sTryRunDeveloperTestMode = 'Y'
            BEGIN 
                PRINT 'Start SP...';
                PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
            END;

	 /* 2018-11-05 OP#23371 修改, 所以comment以下這一段
        IF ( ISNULL(@pYearMth, '') = '' )
            BEGIN
                SELECT  @sCageDate = ecs.wDate
                FROM    dbo.eCompShift ecs
                WHERE   ecs.wCompNo = 95
                        AND ecs.wComplete = 0;

                SELECT  @pYearMth = msp.wYear + msp.wMonth
                FROM    dbo.mSettlePeriod msp WITH ( NOLOCK )
                WHERE   @sCageDate BETWEEN msp.wStartDateTime
                                   AND     msp.wEndDateTime
                        AND msp.wCompNo = 95;

                IF ( @pYearMth IS NULL )
                    BEGIN
                        SELECT  @pYearMth = MAX(msp.wYear + msp.wMonth)
                        FROM    dbo.mSettlePeriod msp
                        WHERE   msp.wCompNo = 95;
                    END;
            END;
	 */

        CREATE TABLE #sAgentSettleLevelList
            (
              wAgentCodeIn VARCHAR(14) 
		--UNIQUE Clustered (wAgentCodeIn)
            );

        CREATE TABLE #sRateList
            (
              wRowId INT IDENTITY(1, 1)
                         PRIMARY KEY ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wRollTypeCode VARCHAR(10) ,
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10) ,
              wCurrCode VARCHAR(3) ,
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wCommRate NUMERIC(18, 6) DEFAULT 0 ,
              wDrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wIsRewards VARCHAR(1) DEFAULT 'N' ,
              wType VARCHAR(1) DEFAULT '' ,  -- B-Bonus, '' -Normal
              UNIQUE CLUSTERED ( wAgentCodeIn, wLvlAgentCodeIn, wRowId )
            );
					
    
        CREATE TABLE #sIOUBonus
            (
              wRid BIGINT NOT NULL ,
              wRollTranNo VARCHAR(14) ,
              wHoldAgentCodeIn VARCHAR(14) ,
              wStatus VARCHAR(2) ,
              wPartialPercentage NUMERIC(16, 6) NULL
                                                DEFAULT 0 ,
              wBonusRate NUMERIC(18, 6) NULL
                                        DEFAULT 0 ,
              wDrinkGrp INT UNIQUE CLUSTERED ( wRollTranNo )
            );
    
        CREATE TABLE #sRollList_Bonus
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wRollTranNo VARCHAR(14) ,
              wYearMth VARCHAR(6) ,
              wAgentCodeIn VARCHAR(14) ,
              wCardCode NVARCHAR(5) ,
              wRollTypeCode VARCHAR(10) ,
              wTableType VARCHAR(10) ,
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10) ,
              wCurr VARCHAR(3) ,
              wCustType VARCHAR(1) ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wBonusType VARCHAR(10) , -- NORMAL, MONTHLY (月結M)
              wBonusStatus VARCHAR(1) , -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
              wRollStatus VARCHAR(1) , -- O - 未離場, C - 離場		
              wBonusRid BIGINT NULL ,
              wHoldAgentCodeIn VARCHAR(14) ,
              wPartialPercentage NUMERIC(16, 6) NULL
                                                DEFAULT 0 ,
              wBonusRate NUMERIC(18, 6) NULL
                                        DEFAULT 0 ,
              wBonusRate_ToHolder NUMERIC(18, 6) NULL
                                                 DEFAULT 0 ,
              wBonusRate_ToRollAgent NUMERIC(18, 6) NULL
                                                    DEFAULT 0 ,
              wDrinkGrp INT ,
              wShowType VARCHAR(3)
            );
        CREATE NONCLUSTERED INDEX IDX_RollList_Bonus ON #sRollList_Bonus (wRollTranNo, wRollTypeCode);

        CREATE TABLE #sRollList
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wRollTypeCode VARCHAR(10) ,
              wTableType VARCHAR(10) ,
              wPlayType VARCHAR(30) ,
              wChipCode VARCHAR(10) ,
              wCurr VARCHAR(3) ,
              wCustType VARCHAR(1) ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wDrinkGrp INT ,
              wIsLocalCapital CHAR(1) ,	-- for oversea
              wCommRate NUMERIC(18, 6) DEFAULT 0 ,	-- for BPlay
              wComm NUMERIC(18, 4) DEFAULT 0 ,	-- for BPlay
              wDrinkRate NUMERIC(18, 6) DEFAULT 0 ,	-- for BPlay
              wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,	-- for BPlay
              wShowType VARCHAR(3) ,
              wIsTelbRolling CHAR(1) ,
              wIsSCGunner CHAR(1) ,
              wPointSettleType VARCHAR(10)
            );
    
        CREATE TABLE #sMthEnd_BPlayList
            (
              RowID BIGINT NOT NULL ,
              wCompNo INT ,
              wAgentCodeIn VARCHAR(14) NOT NULL ,
              wRefNo VARCHAR(20) NULL ,
              wSessionID BIGINT ,
              wCommRate NUMERIC(18, 6) DEFAULT 0 ,
              wSettleCommission NUMERIC(18, 6) DEFAULT 0 ,
              wSettleCurrCode VARCHAR(3) ,
              wToAgentCodeIn VARCHAR(14) ,
              wCapitalType VARCHAR(15)
            );	
	    
        CREATE TABLE #sCommList
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL
                          PRIMARY KEY ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wRollTypeCode VARCHAR(10) ,
              wTableType VARCHAR(10) ,
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10) ,
              wCurr VARCHAR(3) ,
              wCustType VARCHAR(1) ,
              wCurrCodeLocal VARCHAR(3) DEFAULT '' ,
              wFxRateCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivideCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wRollingOrg NUMERIC(22, 4) DEFAULT 0 ,
              wCommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareOrg NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareOrg NUMERIC(18, 4) DEFAULT 0 ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wComm NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wCommExpSettle NUMERIC(18, 4) DEFAULT 0 ,
              wCommBFExpSettle NUMERIC(18, 4) DEFAULT 0 ,
              wCommPenaltySettle NUMERIC(18, 4) DEFAULT 0 ,
              wCommExternalExpSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare_NegativeRemain NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare_NegativeRemain NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare_NegativeRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare_NegativeRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkToCash NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkToCashSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkToCashRate NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareExpirePeriod VARCHAR(6) ,
              wDrinkNonShareExpirePeriod VARCHAR(6) ,
              wDrinkGrp INT ,
              wAllowToDeductCardExp VARCHAR(1) ,
              wSettleCurrCode VARCHAR(3) DEFAULT '' ,
              wFxRateCurrToHKD NUMERIC(12, 6) ,
              wFxRateDivideCurrToHKD NUMERIC(12, 6) ,
              wFxRateLocalToHKD_Exp NUMERIC(12, 6) ,
              wShowType VARCHAR(3) ,
              wCommDeductPriority SMALLINT NULL ,
              wDrinkDeductPriority SMALLINT NULL ,
              wLocationGrp VARCHAR(15) ,
              wFxRateType CHAR(1) ,
              wIsTelbRolling CHAR(1) ,
              wIsSCGunner CHAR(1) ,
              wPointSettleType VARCHAR(10) UNIQUE CLUSTERED ( wAgentCodeIn, wDrinkGrp, wRID, wLocationGrp )
            );
        CREATE NONCLUSTERED INDEX IDX_COMMLIST2 ON #sCommList (wRID);

        CREATE TABLE #sCommListDtl
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wDnAgentCodeIn VARCHAR(14) ,
              wRollTypeCode VARCHAR(10) ,
              wTableType VARCHAR(10) ,
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10) ,
              wCurr VARCHAR(3) ,
              wCustType VARCHAR(1) ,
              wCurrCodeLocal VARCHAR(3) DEFAULT '' ,
              wFxRateCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivideCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wCommRate NUMERIC(18, 6) DEFAULT 0 ,
              wDrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wRollingOrg NUMERIC(22, 4) DEFAULT 0 ,
              wCommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareOrg NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareOrg NUMERIC(18, 4) DEFAULT 0 ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wComm NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkGrp INT ,
              wIsBonus VARCHAR(1) DEFAULT '' ,	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
              wBonusType VARCHAR(10) DEFAULT '' ,	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
              wCondition VARCHAR(5) DEFAULT '' ,  -- KEEP
              wRollTranNo VARCHAR(14) ,
              wSettleCurrCode VARCHAR(3) DEFAULT '' ,
              wFxRateCurrToHKD NUMERIC(12, 6) ,
              wFxRateDivideCurrToHKD NUMERIC(12, 6) ,
              wFxRateLocalToHKD_Exp NUMERIC(12, 6) ,
              wCommDeductPriority SMALLINT NULL ,
              wIsLocalCapital CHAR(1) ,		-- for oversea
              wShowType VARCHAR(3) ,
              wIsTelbRolling CHAR(1) ,
              wIsSCGunner CHAR(1) ,
              wPointSettleType VARCHAR(10)
            );  

        CREATE TABLE #sExpSummaryList
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL ,
              wPriority SMALLINT ,
              wType VARCHAR(20) ,		-- BF_EXP, CUR_EXP, NEGPOINT_EXP, BPOINT_EXP
              wRecordRID BIGINT NULL ,
              wCompNo INT NULL ,
              wCageCodeIn VARCHAR(14) NULL ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(20) ,
              wCurrCode VARCHAR(3) ,
              wFxRateLocalToHKD_Exp_OrgTran NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateLocalToHKD_Exp NUMERIC(12, 6) DEFAULT 0 ,
              wExpirePeriod VARCHAR(6) ,
              wExpShare_Org NUMERIC(18, 4) DEFAULT 0 ,
              wExpNonShare_Org NUMERIC(18, 4) DEFAULT 0 ,
		-----
              wExpShare NUMERIC(18, 4) DEFAULT 0 ,
              wExpNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wExpShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wExpNonShareSettle NUMERIC(18, 4) DEFAULT 0 ,
		-----
              wExpShareRemain NUMERIC(18, 4) DEFAULT 0 ,
              wExpNonShareRemain NUMERIC(18, 4) DEFAULT 0 ,
              wExpShareRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
              wExpNonShareRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkGrp INT NULL ,
              wExpGroup VARCHAR(10) ,
              wSubCard VARCHAR(1) ,
              wFreeExp VARCHAR(1) DEFAULT 'N' ,
              wFxRateRMB NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateHKD NUMERIC(12, 6) DEFAULT 0 ,
              wSettleCurrCode VARCHAR(3) ,
              wSettleRID BIGINT ,
              wExpTypeDeductPriority SMALLINT NULL ,
              wLocationGrp VARCHAR(15) UNIQUE CLUSTERED ( wType, wAgentCodeIn, wRID )
            );
        CREATE NONCLUSTERED INDEX IDX_ExpSummaryList ON #sExpSummaryList (wLocationGrp, wCurrCode);

        CREATE TABLE #sPointSummaryList
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL ,
              wPriority SMALLINT ,
              wType VARCHAR(30) ,		-- BONUS_POINT, FREE_POINT, MTHINT_POINT, BF_TELB_POINT, BF_POINT, CURRENT_POINT, CUR_TELB_POINT, BF_WYNN_POINT, BF_WYNN_NONSHARE_PT, CUR_WYNN_NONSHARE_PT
              wRecordRID BIGINT NULL ,
              wCompNo INT NULL ,
              wCageCodeIn VARCHAR(14) NULL ,
              wAgentCodeIn VARCHAR(14) ,
              wCurrCode NVARCHAR(5) ,
              wYearMth VARCHAR(6) ,
              wFxRateLocalToHKD_Point_OrgTran NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateLocalToHKD_Point NUMERIC(12, 6) DEFAULT 0 ,
              wExpirePeriod VARCHAR(6) ,
              wDrinkMix_Org NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare_Org NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare_Org NUMERIC(18, 4) DEFAULT 0 ,
		-----
              wDrinkMix NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkMixSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareSettle NUMERIC(18, 4) DEFAULT 0 ,
		-----
              wDrinkShareToCash_Point NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareToCash NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkShareToCashSettle NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareToCash_Point NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkNonShareToCash NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkToCashRate NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkGrp INT NULL ,
              wIsDrinkToCash VARCHAR(1) DEFAULT 'N' ,
              wSettleRID BIGINT ,
              wAllowToDeductCardExp VARCHAR(1) ,
              wDrinkCurr VARCHAR(3) ,
              wPointTypeDeductPriority SMALLINT NULL ,
              wLocationGrp VARCHAR(15) ,
              UNIQUE CLUSTERED ( wType, wAgentCodeIn, wDrinkGrp, wRID )
            );    
        CREATE NONCLUSTERED INDEX IDX_POINTSUM2 ON #sPointSummaryList (wType, wRecordRID);

        CREATE TABLE #sBFDrinkList
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL ,
              wType VARCHAR(30) ,
              wBFDrinkRID BIGINT ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) DEFAULT 0 ,
              wYearMth VARCHAR(6) ,
              wExpirePeriod VARCHAR(6) ,
              wBFDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
              wBFDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
              wBFDrinkShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wBFDrinkNonShareSettle NUMERIC(18, 4) DEFAULT 0 ,
              wBFDRinkShareToCash NUMERIC(18, 4) DEFAULT 0 ,
              wBFDRinkShareToCashSettle NUMERIC(18, 4) DEFAULT 0 ,
              wBFDRinkNonShareToCash NUMERIC(18, 4) DEFAULT 0 ,
              wDrinkGrp INT ,
              wSettleRID BIGINT ,
              wAllowToDeductCardExp VARCHAR(1) ,
              wDrinkCurr VARCHAR(3) ,
              wBFDrinkShare_Org NUMERIC(18, 4) DEFAULT 0 ,
              wBFDrinkNonShare_Org NUMERIC(18, 4) DEFAULT 0 ,
              wImportCompNo INT ,
              wImportCageCodeIn VARCHAR(14) ,
              wLocationGrp VARCHAR(15) ,
              UNIQUE CLUSTERED ( wType, wAgentCodeIn, wDrinkGrp, wRID )
            );    
        CREATE NONCLUSTERED INDEX IDX_BFDrink2 ON #sBFDrinkList (wRID);
	
        CREATE TABLE #sSettleSet
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wDrinkPeriod INT ,
              wDrinkStatus VARCHAR(5) UNIQUE CLUSTERED ( wCompNo, wCageCodeIn, wAgentCodeIn )
            );
	
        CREATE TABLE #sLocCompList
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wCName NVARCHAR(30) ,
              wCurr VARCHAR(3) ,
              wDrinkGrp INT ,
              wSortSeq INT ,
              wStatus VARCHAR(2) ,
              wMain SMALLINT ,
              wNotForRolling SMALLINT ,
              wCompNoMain INT ,
              wCageCodeInMain VARCHAR(14) ,
              wSettleTranNo VARCHAR(15) ,
              wSettleCageCodeIn VARCHAR(14) ,
              wMainCompNo_Share INT ,
              wMainCageCodeIn_Share VARCHAR(14) ,
              wMainCompNo_NonShare INT ,
              wMainCageCodeIn_NonShare VARCHAR(14) ,
              wLastCompNo_Share INT ,
              wLastCageCodeIn_Share VARCHAR(14) ,
              wLastCompNo_NonShare INT ,
              wLastCageCodeIn_NonShare VARCHAR(14) ,
              wLocationGrp VARCHAR(15)
            ); 
        CREATE NONCLUSTERED INDEX IDX_LocCompList ON #sLocCompList (wCompNo, wCageCodeIn);

        CREATE TABLE #sDeduct_ExpCompareList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLocationGrp VARCHAR(15) ,
		----
              wCommHKD NUMERIC(18, 4) DEFAULT 0 ,
              wMixPointHKD NUMERIC(18, 4) DEFAULT 0 ,
              wSharePointHKD NUMERIC(18, 4) DEFAULT 0 ,
              wNonSharePointHKD NUMERIC(18, 4) DEFAULT 0 ,
              wTotalPointHKD NUMERIC(18, 4) DEFAULT 0 ,
              wShareExpHKD NUMERIC(18, 4) DEFAULT 0 ,
              wNonShareExpHKD NUMERIC(18, 4) DEFAULT 0 ,
              wTotalExpHKD NUMERIC(18, 4) DEFAULT 0 ,
              wCardExpHKD NUMERIC(18, 4) DEFAULT 0 ,
              wTotalCardExpHKD NUMERIC(18, 4) DEFAULT 0 ,
              wNegCommHKD NUMERIC(18, 4) DEFAULT 0 ,
              wPenaltyHKD NUMERIC(18, 4) DEFAULT 0 ,
		---- For Deduct Card Expense	
              wMixPointHKD_OS NUMERIC(18, 4) DEFAULT 0 ,
              wSharePointHKD_OS NUMERIC(18, 4) DEFAULT 0 ,
              wNonSharePointHKD_OS NUMERIC(18, 4) DEFAULT 0 ,
              wPointNotAllowToDeductCardExp NUMERIC(18, 4) DEFAULT 0 ,
		----
              wDeductPointRatio NUMERIC(18, 4) DEFAULT 0 ,
              wDeductCardExpRatio NUMERIC(18, 4) DEFAULT 0
            ); 

        CREATE TABLE #sCurrList
            (
              wTableType VARCHAR(10) ,
              wCurr VARCHAR(3) ,
              wCName NVARCHAR(20) ,
              wEName NVARCHAR(20) ,
              wFxRate NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0 ,
              wGlobalPointFxRate NUMERIC(12, 6) DEFAULT 0 ,
              wToCurr VARCHAR(3)
            );

	-- New Temp Table For #sCurrList
        CREATE TABLE #sSettleCurrList
            (
              wYearMth VARCHAR(6) ,
              wType VARCHAR(10) ,
              wCurrCode VARCHAR(3) ,
              wToCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0
            );

        CREATE TABLE #sSpecialSetting
            (
              wAgentCodeIn VARCHAR(14) ,
              wSetCode VARCHAR(15) ,
              wValue NUMERIC(18, 6) ,
              wDeductValue NUMERIC(18, 6)
            );

        CREATE TABLE #sAgentSettleAtMacauList
            (
              wLocationGrp VARCHAR(15) ,
              wAgentCodeIn VARCHAR(14) ,
              wSettleCurrCode VARCHAR(3)
            );

        CREATE TABLE #sExcludeRollingCurr
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wCurrCode VARCHAR(3)
            );
        CREATE NONCLUSTERED INDEX IDX_ExcludeRollingCurr ON #sExcludeRollingCurr (wCompNo, wCurrCode);
	
        CREATE TABLE #sCompCurrCode
            (
              wCompNo INT ,
              wCurrCode VARCHAR(3)
            );

        CREATE TABLE #sLoopPointComm
            (
              wRowID BIGINT ,
              wRID BIGINT ,
              wAgentCodeIn VARCHAR(14) ,
              wLocationGrp VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wDrinkGrp INT ,
              wPointShare NUMERIC(18, 4) ,
              wPointNonShare NUMERIC(18, 4) ,
              wPointMix NUMERIC(18, 4) ,
              wPointDeduct NUMERIC(18, 4) ,
              wCardExpDeduct NUMERIC(18, 4) ,
              wComm NUMERIC(18, 4) ,
              wPenaltyDeductLimitOn CHAR(1) ,
              wDeductPointRatio NUMERIC(18, 4) DEFAULT 0 ,
              wDeductCardExpRatio NUMERIC(18, 4) DEFAULT 0 ,
              wType VARCHAR(20) ,
              wIsMacauMthRate VARCHAR(1) ,
              wFxRateType CHAR(1) DEFAULT NULL UNIQUE CLUSTERED ( wRowID )
            );

        CREATE TABLE #sLoopExpDtl
            (
              wRowID BIGINT ,
              wRID BIGINT ,
              wAgentCodeIn VARCHAR(14) ,
              wCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wExpShare NUMERIC(18, 4) ,
              wExpNonShare NUMERIC(18, 4) ,
              wExpShareSettle NUMERIC(18, 4) ,
              wExpNonShareSettle NUMERIC(18, 4) ,
              wDrinkGrp INT ,
              wExpGroup VARCHAR(10) ,
              wLocationGrp VARCHAR(15) ,
              wExpTypeDeductPriority SMALLINT NULL ,
              wType VARCHAR(20) ,
              wRateType CHAR(1) UNIQUE CLUSTERED ( wRowID )
            );

        CREATE TABLE #sLocationGrpPriorityList
            (
              wRowId INT IDENTITY(1, 1)
                         PRIMARY KEY ,
              wComboSetNo VARCHAR(5) ,
              wComboType VARCHAR(10) ,	-- '', LC (Local Deduct Combo - For All Point and Comm), GC-XXX (Global Deduct Combo)  [refer ** Set LocationGrp Priority List **]
              wLocationGrp VARCHAR(15) ,
              wLocPointDeductPriority SMALLINT NULL ,
              wLocExpDeductPriority SMALLINT NULL ,
              wLocCommDeductPriority SMALLINT NULL ,
              wHaveBonusPoint CHAR(1) DEFAULT 'N' ,
              wHaveGlobalPoint CHAR(1) DEFAULT 'N' ,
              wHaveGlobalComm CHAR(1) DEFAULT 'N' ,
              wDeductLocationGrp VARCHAR(15) ,
              wDeLocPointDeductPriority SMALLINT NULL ,
              wDeLocBonusPointDeductRatio NUMERIC(18, 4) NULL ,		-- Deduct Location using Ratio
              wDeLocGlobalPointDeductRatio NUMERIC(18, 4) NULL ,
              wDeLocGlobalCommDeductRatio NUMERIC(18, 4) NULL ,
              wIsGlobalDeduct VARCHAR(1) ,
              wSrcSeqId INT UNIQUE CLUSTERED ( wComboType, wLocationGrp, wDeductLocationGrp )
            );

        CREATE TABLE #sSettleCurrPriorityList
            (
              wProcessName VARCHAR(50) ,
              wType VARCHAR(20) ,
              wLocationGrp_Source VARCHAR(15) ,
              wLocationGrp_Target VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wPriority INT
            );

		CREATE TABLE #sMthEndSettleAccountType
		(
			wAgentCodeIn VARCHAR(14),
			wPointType VARCHAR(30)
		)

        CREATE TABLE #rtnTable
            (
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wCName NVARCHAR(50) ,
              wType VARCHAR(20) ,
              wLocationGrp VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wAmount_Share DECIMAL(18, 4) ,
              wAmount_WynnShare DECIMAL(18, 4) ,
              wAmount_NonShare DECIMAL(18, 4)
            );

        CREATE NONCLUSTERED INDEX idx_agentCodeIn
        ON #rtnTable
        (
        wAgentCodeIn,
        wType,
        wLocationGrp,
        wCurrCode
        );
	--------------------------------------------------------------------------------------
        DECLARE @sLocationGrp VARCHAR(15) = '';
	--------------------------------------------------------------------------------------
		-- Calculate current month point type
		/*
		;WITH ctePlayerList AS (
			SELECT 
				maf.wAgentCodeIn
			FROM dbo.mAgentFollow AS maf
			INNER JOIN dbo.mAgentFollowDtl AS mafd
				ON mafd.wStatus = maf.wStatus
					AND mafd.wYearMth = maf.wYearMth
					AND mafd.wAgentFollowRid = maf.wOrgRID
			INNER JOIN dbo.mDepartment AS md
				ON md.RowID = maf.wDeptRid
			INNER JOIN dbo.mAgent AS mA
				ON maf.wAgentCodeIn = mA.wAgentCodeIn
			WHERE maf.wStatus = 'A'
				AND maf.wYearMth = ''
				AND mA.wAgentType = 'GAMBLERS'
				AND mA.wAgentCodeIn = @pAgentCodeIn
			GROUP BY 
				maf.wAgentCodeIn
			HAVING SUM(CASE WHEN md.wCode = 'DEVELOP' THEN 1 ELSE 0 END) >= SUM(1) 
		)
		INSERT INTO #sMthEndSettleAccountType
		(
			wAgentCodeIn,
			wPointType
		)
		SELECT ma.wAgentCodeIn,
			IIF(cpl.wAgentCodeIn IS NOT NULL, 'NORMAL', 'WYNN') 
		FROM dbo.mAgent ma
		LEFT JOIN ctePlayerList cpl
			ON cpl.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ma.wType = 'AGENT'
			AND ma.wAgentCodeIn = @pAgentCodeIn
		*/

		INSERT INTO #sMthEndSettleAccountType
		(
			wAgentCodeIn,
			wPointType
		)
		SELECT 
			aats.AgentCodeIn, 
			IIF(LEFT(aats.AccountType, 1) = 'G', 'NORMAL', 'WYNN') 
		FROM SUNERP.dbo.AgentAccTypeSnapshot aats
		WHERE aats.YearMth = @pYearMth
			AND aats.AgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------
	
        IF @sTryRunDeveloperTestMode = 'Y'
            BEGIN 
                PRINT 'Start';
                PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
            END;
	--------------------------------------------------------------------------------------
        IF @sTryRunDeveloperTestMode = 'Y'
            BEGIN 
                PRINT 'P-01a';
                PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
            END;

        DECLARE @sMthEndCount INT
    --- Check if month end exist
    ;
        WITH    cteAllSettleTran
                  AS ( SELECT   est.wYearMth ,
                                est.wSettleLineGrp ,
                                est.wAgentCodeIn
                       FROM     dbo.eSettleTran AS est
                       UNION ALL
                       SELECT   vst.wYearMth ,
                                vst.wSettleLineGrp ,
                                vst.wAgentCodeIn
                       FROM     arch.vwSettleTran AS vst
                     )
            SELECT  @sMthEndCount = COUNT(*)
            FROM    cteAllSettleTran s
            WHERE   s.wYearMth = @pYearMth
                    AND s.wSettleLineGrp = @pLineGrp
                    AND ( s.wAgentCodeIn = @pAgentCodeIn
                          OR @pAgentCodeIn = ''
                        );
	
	--------------------------------------------------------------------------------------
        INSERT  INTO #sSettleCurrList
                ( wYearMth ,
                  wType ,
                  wCurrCode ,
                  wToCurrCode ,
                  wFxRate ,
                  wFxRateDivide ,
                  wFxRateDaily ,
                  wFxRateDivideDaily
                )
                EXEC [spq].[GetMthEndCurrList] @pYearMth;
	
	

        INSERT  INTO #sCurrList
                ( wTableType ,
                  wCurr ,
                  wFxRate ,
                  wFxRateDivide ,
                  wFxRateDaily ,
                  wFxRateDivideDaily ,
                  wToCurr
                )
                SELECT  sscl.wType ,
                        sscl.wCurrCode ,
                        sscl.wFxRate ,
                        sscl.wFxRateDivide ,
                        sscl.wFxRateDaily ,
                        sscl.wFxRateDivideDaily ,
                        sscl.wToCurrCode
                FROM    #sSettleCurrList sscl
	
	--- Create FxRate which Same Currency of From/To		
	;
        WITH    cteCurr
                  AS ( SELECT   wCurr AS wCurr ,
                                wCurr AS wToCurr
                       FROM     #sCurrList
                       GROUP BY wCurr
                     )
            INSERT  INTO #sCurrList
                    ( wTableType ,
                      wCurr ,
                      wFxRate ,
                      wFxRateDivide ,
                      wFxRateDaily ,
                      wFxRateDivideDaily ,
                      wToCurr
                    )
                    SELECT  '' AS wTableType ,
                            c.wCurr ,
                            1 ,
                            1 ,
                            1 ,
                            1 ,
                            c.wToCurr
                    FROM    cteCurr c
                            LEFT JOIN #sCurrList cu ON cu.wCurr = c.wCurr
                                                       AND cu.wToCurr = c.wToCurr
                    WHERE   cu.wCurr IS NULL;

	--- if RMB Use wFxRateDivide, others use wFxRate
        UPDATE  #sCurrList
        SET     wFxRate = ISNULL(wFxRate, 1) ,
                wFxRateDivide = ISNULL(wFxRateDivide, 1);
	
	--------------------------------------------------------------------------------------	
        DECLARE @sCompNoMain INT ,
            @sCageCodeInMain VARCHAR(14) ,
            @sDefaultMainCompNo INT ,
            @sDefaultMainCageCodeIn VARCHAR(14);

	-- Get Company List
        INSERT  INTO #sLocCompList
                ( wCompNo ,
                  wCageCodeIn ,
                  wCName ,
                  wCurr ,
                  wDrinkGrp ,
                  wSortSeq ,
                  wStatus ,
                  wMain ,
                  wNotForRolling ,
                  wLocationGrp
                )
                SELECT  m.wCompNo ,
                        mc.wCageCodeIn ,
                        m.wCName ,
                        m.wCurrCode ,
                        m.wDrinkGrp ,
                        m.wSortSeq ,
                        m.wStatus ,
                        m.wMain ,
                        m.wNotForRolling ,
                        wLocationGrp
                FROM    mCompany m WITH ( NOLOCK )
                        INNER JOIN dbo.mCage mc ON mc.wCompNo = m.wCompNo
                WHERE   m.wNotForRolling = 0
                        AND m.wCompNo NOT IN ( 62, 38 ); --撲克王, 晨麗撲克王

	--- Set CompNoMain (use when create eSettleTran, eSettleTranDtl, eIOUBonusDtl, eBFTran - wCompNo)
	--- set wMainCompNo_NonShare, wLastCompNo_Share (use when create BFDrink Settle - wCompNo)
        UPDATE  lc
        SET     wCompNoMain = 33 ,
                wLocationGrp = 'philip02'
        FROM    #sLocCompList lc
        WHERE   wLocationGrp = 'philip01';
	--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
        UPDATE  lc
        SET     lc.wCompNoMain = mc.wCompNo ,
                lc.wCageCodeInMain = mc.wCageCodeIn ,
                lc.wMainCompNo_Share = mc.wCompNo ,
                lc.wMainCageCodeIn_Share = mc.wCageCodeIn
        FROM    #sLocCompList lc
                INNER JOIN ( SELECT wLocationGrp ,
                                    MIN(m.wCompNo) AS wCompNo ,
                                    MIN(mc.wCageCodeIn) AS wCageCodeIn
                             FROM   dbo.mCompany m
                                    INNER JOIN mCage mc ON mc.wCompNo = m.wCompNo
                             GROUP BY wLocationGrp
                           ) mc ON lc.wLocationGrp = mc.wLocationGrp;

        UPDATE  lc
        SET     wMainCompNo_NonShare = ( CASE WHEN wDrinkGrp = 1 THEN 60
                                              ELSE 0
                                         END ) ,
                lc.wMainCageCodeIn_NonShare = ( CASE WHEN wDrinkGrp = 1 THEN '6000000001'
                                                     ELSE ''
                                                END )
        FROM    #sLocCompList lc;	
	
	--- set wLastCompNo_Share, wLastCompNo_NonShare (use when update #sMthEndLst- wExpRemain,wExpRemainFinal_Normal,wExpRemainFinal_Normal)
        UPDATE  lc
        SET     wLastCompNo_Share = ISNULL(mc.wCompNo, 0) ,
                wLastCageCodeIn_Share = ISNULL(mc.wCageCodeIn, '')
        FROM    #sLocCompList lc
                LEFT JOIN ( SELECT  lca.wLocationGrp ,
                                    MIN(wCompNo) AS wCompNo ,
                                    MIN(lca.wCageCodeIn) AS wCageCodeIn
                            FROM    #sLocCompList lca
                                    INNER JOIN ( SELECT wLocationGrp ,
                                                        MAX(wSortSeq) AS wSortSeq
                                                 FROM   #sLocCompList
                                                 WHERE  wStatus = 'A'
                                                        AND wDrinkGrp = 0
                                                        AND wNotForRolling = 0
                                                 GROUP BY wLocationGrp
                                               ) AS lcb ON lca.wLocationGrp = lcb.wLocationGrp
                                                           AND lca.wSortSeq = lcb.wSortSeq
                            GROUP BY lca.wLocationGrp
                          ) AS mc ON lc.wLocationGrp = mc.wLocationGrp;

        UPDATE  lc
        SET     wLastCompNo_NonShare = ISNULL(mc.wCompNo, 0) ,
                lc.wLastCageCodeIn_NonShare = ISNULL(mc.wCageCodeIn, '')
        FROM    #sLocCompList lc
                LEFT JOIN ( SELECT  lca.wLocationGrp ,
                                    MIN(wCompNo) AS wCompNo ,
                                    MIN(lca.wCageCodeIn) AS wCageCodeIn
                            FROM    #sLocCompList lca
                                    INNER JOIN ( SELECT wLocationGrp ,
                                                        MAX(wSortSeq) AS wSortSeq
                                                 FROM   #sLocCompList
                                                 WHERE  wStatus = 'A'
                                                        AND wDrinkGrp = 1
                                                        AND wNotForRolling = 0
                                                 GROUP BY wLocationGrp
                                               ) AS lcb ON lca.wLocationGrp = lcb.wLocationGrp
                                                           AND lca.wSortSeq = lcb.wSortSeq
                            GROUP BY lca.wLocationGrp
                          ) AS mc ON lc.wLocationGrp = mc.wLocationGrp;
	
	--- set wSettleTranNo, wSettleCageCodeIn (use when create eSettleTran, eSettleTranDtl , eBFTran - wSettleTranNo, wCageCodeIn)
        UPDATE  #sLocCompList
        SET     wSettleTranNo = CAST(wCompNoMain AS VARCHAR(2)) + '_' + @pYearMth + '_M' + @pLineGrp; 
        UPDATE  #sLocCompList
        SET     wSettleCageCodeIn = CAST(wCompNoMain AS VARCHAR(2)) + '00000001';
	
	--Select wLocationGrp, wCompNo, wCompNoMain, wMainCompNo_Share, wMainCompNo_NonShare, wLastCompNo_Share, wLastCompNo_NonShare, wSettleTranNo, wSettleCageCodeIn, wCName from #sLocCompList lc Order by lc.wLocationGrp, lc.wCompNo
	--SELECT wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare;goto spreturn;

		--- Get Other Setting
        SET @sCompNoMain = @sDefaultMainCompNo;
        SET @sCageCodeInMain = @sDefaultMainCageCodeIn;
	
	-- Select @sCompNoMain, @sSettleDate, @sCageCodeIn; goto spreturn
		
	---------------------------------------------------------------------------------	
    /*
	    DECLARE @sAgentCodeIn VARCHAR(14) = '';
        DECLARE @sAgentCode_Display NVARCHAR(30)= N'';
        DECLARE @sCName NVARCHAR(30) = N'';

        SELECT  @sAgentCodeIn = ma.wAgentCodeIn ,
                @sAgentCode_Display = ma.wAgentCode_Display ,
                @sCName = ma.wCName
        FROM    dbo.mAgent ma
        WHERE   ma.wAgentCodeIn = @pAgentCodeIn;

	*/
	---------------------------------------------------------------------------------	
        IF ( @sMthEndCount <> 0 )
        BEGIN
            PRINT '@sMthEndCount <> 0';
			IF (SELECT mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'WYNNPOINT_SPECIAL_EFFECTYEARMTH') <= @pYearMth
			BEGIN
				;WITH    cteAllSettleTranDtlSum
                          AS ( SELECT   estds.RowID ,
                                        estds.wProcessType ,
                                        estds.wCurrCode ,
                                        estds.wDrinkGrp ,
                                        estds.wPoint ,
                                        estds.wExpense ,
                                        estds.wGuid ,
                                        estds.wAgentCodeIn ,
                                        estds.wSettleTranNo ,
                                        estds.wTranType
                               FROM     dbo.eSettleTranDtlSum AS estds WITH ( NOLOCK )
                               UNION ALL
                               SELECT   vstds.RowID ,
                                        vstds.wProcessType ,
                                        vstds.wCurrCode ,
                                        vstds.wDrinkGrp ,
                                        vstds.wPoint ,
                                        vstds.wExpense ,
                                        vstds.wGuid ,
                                        vstds.wAgentCodeIn ,
                                        vstds.wSettleTranNo ,
                                        vstds.wTranType
                               FROM     arch.vwSettleTranDtlSum AS vstds WITH ( NOLOCK )
                             )
                    INSERT  INTO #rtnTable
                            ( wAgentCodeIn ,
                              wType ,
                              wLocationGrp ,
                              wCurrCode ,
                              wAmount_Share ,
							  wAmount_WynnShare,
                              wAmount_NonShare
                            )
                            SELECT  esttr.wAgentCodeIn ,
                                    CASE WHEN (estds.wProcessType IN ('BF_WYNN_NONSHARE_PT', 'BF_WYNN_POINT')) THEN 'BF_POINT'
										 WHEN (estds.wProcessType IN ('CUR_WYNN_NONSHARE_PT')) THEN 'CURRENT_POINT' 
										 ELSE estds.wProcessType 
									END  AS wType ,
                                    esttr.wLocationGrp ,
                                    estds.wCurrCode ,
                                    SUM(( CASE WHEN estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                    AND estds.wDrinkGrp = '0' THEN estds.wPoint
                                               ELSE 0
                                          END ) + ( CASE WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '0'
                                                              AND estds.wPoint = 0 THEN estds.wExpense
                                                         WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '0'
                                                              AND estds.wPoint < 0 THEN estds.wPoint * -1
                                                         ELSE 0
                                                    END )) AS wAmount_Share ,
									SUM(( CASE WHEN estds.wProcessType = 'BF_WYNN_POINT' THEN estds.wPoint
                                               ELSE 0
                                          END )),
                                    SUM(( CASE WHEN estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                    AND estds.wDrinkGrp = '1' THEN estds.wPoint
                                               ELSE 0
                                          END ) + ( CASE WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '1'
                                                              AND estds.wPoint = 0 THEN estds.wExpense
                                                         WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '1'
                                                              AND estds.wPoint < 0 THEN estds.wPoint * -1
                                                         ELSE 0
                                                    END )) AS wAmount_NonShare
                            FROM    dbo.eSettleTran esttr WITH ( NOLOCK )
                                    INNER JOIN cteAllSettleTranDtlSum estds WITH ( NOLOCK ) ON esttr.wGuid = estds.wGuid
                                                                                               AND estds.wAgentCodeIn = esttr.wAgentCodeIn
                                                                                               AND estds.wSettleTranNo = esttr.wSettleTranNo
                            WHERE   esttr.wYearMth = @pYearMth
                                    AND ( esttr.wAgentCodeIn = @pAgentCodeIn
                                          OR @pAgentCodeIn = ''
                                        )
                                    AND esttr.wSettleLineGrp = @pLineGrp
                                    AND estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT', 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                    AND estds.wTranType = 'H_PointExpDtl'
                            GROUP BY CASE WHEN (estds.wProcessType IN ('BF_WYNN_NONSHARE_PT', 'BF_WYNN_POINT')) THEN 'BF_POINT'
										 WHEN (estds.wProcessType IN ('CUR_WYNN_NONSHARE_PT')) THEN 'CURRENT_POINT' 
										 ELSE estds.wProcessType 
									END  ,
                                    esttr.wLocationGrp ,
                                    estds.wCurrCode ,
                                    esttr.wAgentCodeIn;
			END
			ELSE
			BEGIN
				;WITH    cteAllSettleTranDtlSum
                          AS ( SELECT   estds.RowID ,
                                        estds.wProcessType ,
                                        estds.wCurrCode ,
                                        estds.wDrinkGrp ,
                                        estds.wPoint ,
                                        estds.wExpense ,
                                        estds.wGuid ,
                                        estds.wAgentCodeIn ,
                                        estds.wSettleTranNo ,
                                        estds.wTranType
                               FROM     dbo.eSettleTranDtlSum AS estds WITH ( NOLOCK )
                               UNION ALL
                               SELECT   vstds.RowID ,
                                        vstds.wProcessType ,
                                        vstds.wCurrCode ,
                                        vstds.wDrinkGrp ,
                                        vstds.wPoint ,
                                        vstds.wExpense ,
                                        vstds.wGuid ,
                                        vstds.wAgentCodeIn ,
                                        vstds.wSettleTranNo ,
                                        vstds.wTranType
                               FROM     arch.vwSettleTranDtlSum AS vstds WITH ( NOLOCK )
                             )
                    INSERT  INTO #rtnTable
                            ( wAgentCodeIn ,
                              wType ,
                              wLocationGrp ,
                              wCurrCode ,
                              wAmount_Share ,
							  wAmount_WynnShare,
                              wAmount_NonShare
                            )
                            SELECT  esttr.wAgentCodeIn ,
                                    estds.wProcessType AS wType ,
                                    esttr.wLocationGrp ,
                                    estds.wCurrCode ,
                                    SUM(( CASE WHEN estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT' )
                                                    AND estds.wDrinkGrp = '0' THEN estds.wPoint
                                               ELSE 0
                                          END ) + ( CASE WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '0'
                                                              AND estds.wPoint = 0 THEN estds.wExpense
                                                         WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '0'
                                                              AND estds.wPoint < 0 THEN estds.wPoint * -1
                                                         ELSE 0
                                                    END )) AS wAmount_Share ,
									0,
                                    SUM(( CASE WHEN estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT' )
                                                    AND estds.wDrinkGrp = '1' THEN estds.wPoint
                                               ELSE 0
                                          END ) + ( CASE WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '1'
                                                              AND estds.wPoint = 0 THEN estds.wExpense
                                                         WHEN estds.wProcessType IN ( 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                                              AND estds.wDrinkGrp = '1'
                                                              AND estds.wPoint < 0 THEN estds.wPoint * -1
                                                         ELSE 0
                                                    END )) AS wAmount_NonShare
                            FROM    dbo.eSettleTran esttr WITH ( NOLOCK )
                                    INNER JOIN cteAllSettleTranDtlSum estds WITH ( NOLOCK ) ON esttr.wGuid = estds.wGuid
                                                                                               AND estds.wAgentCodeIn = esttr.wAgentCodeIn
                                                                                               AND estds.wSettleTranNo = esttr.wSettleTranNo
                            WHERE   esttr.wYearMth = @pYearMth
                                    AND ( esttr.wAgentCodeIn = @pAgentCodeIn
                                          OR @pAgentCodeIn = ''
                                        )
                                    AND esttr.wSettleLineGrp = @pLineGrp
                                    AND estds.wProcessType IN ( 'BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP' )
                                    AND estds.wTranType = 'H_PointExpDtl'
                            GROUP BY estds.wProcessType ,
                                    esttr.wLocationGrp ,
                                    estds.wCurrCode ,
                                    esttr.wAgentCodeIn;
			END
		END
        ELSE
        BEGIN
		--------------------------------------------------------------------------------------		
                DECLARE @sYear VARCHAR(4) ,
                    @sMonth VARCHAR(2) ,
                    @sBase INT;    
                DECLARE @sDeductCardExpRatio NUMERIC(18, 4) ,
                    @sDefaultKeeperCodeIn VARCHAR(14) ,
                    @sCompGrpID NVARCHAR(50);
                DECLARE @sLocationCurrCode VARCHAR(3) ,
                    @sMissCurrFxRate NVARCHAR(10);
                DECLARE @sCompanyCodeIn VARCHAR(14);
                DECLARE @sDrinkNormalDeduct NUMERIC(18, 4);
	
                DECLARE @sLoopPointCommCount INT ,
                    @sLoopPointCommStart INT ,
                    @sLoopExpDtlCount INT ,
                    @sLoopExpDtlStart BIGINT ,
                    @sLoopSeqNoStart BIGINT;
                DECLARE @sLoopComboCount INT ,
                    @sLoopComboStart INT ,
                    @sLoopPointTypeCount INT ,
                    @sLoopComboType VARCHAR(10) ,
                    @sLoopIsGlobalDeduct VARCHAR(1);
                DECLARE @sLoopComboLocationGrp VARCHAR(15) ,
                    @sLoopComboDecLocationGrp VARCHAR(15) ,
                    @sLoopComboPointDeductRatio NUMERIC(18, 4) ,
                    @sLoopComboCommDeductRatio NUMERIC(18, 4);
                DECLARE @sLoopExpTypeStart INT;
                DECLARE @sShowConfirmedSetting VARCHAR(1) = 'N';

		-- Add queue process use
                DECLARE @vXML XML ,
                    @pErrCode INT = 0 ,
                    @pErrMsg NVARCHAR(200);
		----
                SET @sCompanyCodeIn = '1000000000';
                SET @sBase = 10000;
                SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
                SET @sDefaultMainCageCodeIn = dbo.fnGetMainCompCage(@sDefaultMainCompNo);
                SET @sCompGrpID = ( SELECT  wValue
                                    FROM    mSysTable
                                    WHERE   wItemCode = 'COMPANY_GROUP_ID'
                                  );
                SET @sYear = LEFT(@pYearMth, 4);
                SET @sMonth = SUBSTRING(@pYearMth, 5, 2);		
                SET @sDeductCardExpRatio = 0.8;
                SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 	

		--OP#3302, In AgentSummary show all setting include undetermined record
                --IF ( @pAgentCodeIn <> '' )
                --    BEGIN 
                --        SET @sShowConfirmedSetting = 'N';
                --    END;
		----
                SET @sLocationCurrCode = ISNULL(( SELECT TOP 1
                                                            wCurrCode
                                                  FROM      mCompany
                                                  WHERE     wCompNo = @sDefaultMainCompNo
                                                ), '');
                INSERT  INTO #sCompCurrCode
                        ( dbo.#sCompCurrCode.wCompNo ,
                          dbo.#sCompCurrCode.wCurrCode
		                )
                        SELECT  mc.wCompNo ,
                                mc.wCurrCode
                        FROM    dbo.mCompany mc
                        WHERE   mc.wStatus = 'A';

		/***** IF 卡卡灣, exclude all PHP Rolling *****/
                INSERT  INTO #sExcludeRollingCurr
                        ( wCompNo, wCageCodeIn, wCurrCode )
                        SELECT  30 ,
                                '3000000001' ,
                                'PHP';


		-- Comment at 2018-01-18
		/***** Set Comp List which Exclude DrinkToCash List *****/
		--Insert into #sCompExcludeDrinkToCash ( wCompNo, wCageCodeIn )
		--VALUES ( 31, '3100000001'),	-- 墨爾本
		--	   ( 35, '3500000001'), -- 韓國華克
		--	   ( 42, '4200000001') -- 韓國仁川

		/***** Set LocationGrp Priority List *****/
		--- LC (Local Deduct Combo - For All Point and Comm)
		--- GC-BP , GC-GP, GC-SHP, GC-COMM (Global Deduct Combo - Bonus Point, Global Point, Share Point, Commission)
                INSERT  INTO #sLocationGrpPriorityList
                        ( wComboSetNo ,
                          wComboType ,
                          wLocationGrp ,
                          wLocPointDeductPriority ,
                          wLocExpDeductPriority ,
                          wLocCommDeductPriority ,
                          wHaveBonusPoint ,
                          wHaveGlobalPoint ,
                          wHaveGlobalComm
                        )
                        SELECT  '' AS wComboSetNo ,
                                '' AS wComboType ,
                                wLocationGrp ,
                                99 AS wLocPointDeductPriority ,
                                99 AS wLocExpDeductPriority ,
                                99 AS wLocCommDeductPriority ,
                                'N' AS wHaveBonusPoint ,
                                'N' AS wHaveGlobalPoint ,
                                'Y' AS wHaveGlobalComm
                        FROM    dbo.mCompany WITH ( NOLOCK )
                        WHERE   wStatus = 'A'
                                AND wLocationGrp NOT IN ( 'philip01' )
                        GROUP BY wLocationGrp;
		---
                UPDATE  gp
                SET     wLocPointDeductPriority = ( CASE WHEN wLocationGrp = 'mac01' THEN 5
                                                         WHEN wLocationGrp = 'philip02' THEN 4
                                                         WHEN wLocationGrp = 'viet01' THEN 2
                                                         WHEN wLocationGrp = 'aust01' THEN 3
                                                         WHEN wLocationGrp = 'kor01' THEN 1
                                                         ELSE wLocPointDeductPriority
                                                    END ) ,
                        wLocExpDeductPriority = ( CASE WHEN wLocationGrp = 'mac01' THEN 5
                                                       WHEN wLocationGrp = 'philip02' THEN 4
                                                       WHEN wLocationGrp = 'viet01' THEN 2
                                                       WHEN wLocationGrp = 'aust01' THEN 3
                                                       WHEN wLocationGrp = 'kor01' THEN 1
                                                       ELSE wLocExpDeductPriority
                                                  END ) ,
                        wLocCommDeductPriority = ( CASE WHEN wLocationGrp = 'mac01' THEN 5
                                                        WHEN wLocationGrp = 'philip02' THEN 4
                                                        WHEN wLocationGrp = 'viet01' THEN 2
                                                        WHEN wLocationGrp = 'aust01' THEN 3
                                                        WHEN wLocationGrp = 'kor01' THEN 1
                                                        ELSE wLocCommDeductPriority
                                                   END )	
					  --,wHaveBonusPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveBonusPoint END)	
					  --,wHaveGlobalPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveGlobalPoint END)
					  -- OP#8696, 全球積分一對一互通及澳洲積分改可折現
                        ,
                        wHaveBonusPoint = 'Y' ,
                        wHaveGlobalPoint = 'Y'
                FROM    #sLocationGrpPriorityList gp;
	
		--- Set Local Deduct Combo List
                INSERT  INTO #sLocationGrpPriorityList
                        ( wComboSetNo ,
                          wComboType ,
                          wLocationGrp ,
                          wLocPointDeductPriority ,
                          wLocExpDeductPriority ,
                          wLocCommDeductPriority ,
                          wHaveBonusPoint ,
                          wHaveGlobalPoint ,
                          wHaveGlobalComm ,
                          wDeductLocationGrp ,
                          wDeLocPointDeductPriority ,
                          wDeLocBonusPointDeductRatio ,
                          wDeLocGlobalPointDeductRatio ,
                          wDeLocGlobalCommDeductRatio ,
                          wIsGlobalDeduct
                        )
                        SELECT  '00' AS wComboSetNo ,
                                'LC' AS wComboType ,
                                gp.wLocationGrp ,
                                gp.wLocPointDeductPriority ,
                                gp.wLocExpDeductPriority ,
                                gp.wLocCommDeductPriority ,
                                gp.wHaveBonusPoint ,
                                gp.wHaveGlobalPoint ,
                                gp.wHaveGlobalComm ,
                                gp.wLocationGrp AS wDeductLocationGrp ,
                                gp.wLocPointDeductPriority ,
                                1 AS wDeLocBonusPointDeductRatio ,
                                1 AS wDeLocGlobalPointDeductRatio ,
                                1 AS wDeLocGlobalCommDeductRatio ,
                                'N' AS wIsGlobalDeduct
                        FROM    #sLocationGrpPriorityList gp
                        WHERE   gp.wComboType = ''
                        ORDER BY gp.wLocPointDeductPriority;

		--- Set Global Deduct Combo List
                DECLARE @sDeductTypeCountStart INT= 1;
                WHILE @sDeductTypeCountStart <= 4
                    BEGIN	
                        INSERT  INTO #sLocationGrpPriorityList
                                ( wComboSetNo ,
                                  wComboType ,
                                  wLocationGrp ,
                                  wLocPointDeductPriority ,
                                  wLocExpDeductPriority ,
                                  wLocCommDeductPriority ,
                                  wHaveBonusPoint ,
                                  wHaveGlobalPoint ,
                                  wHaveGlobalComm ,
                                  wDeductLocationGrp ,
                                  wDeLocPointDeductPriority ,
                                  wDeLocBonusPointDeductRatio ,
                                  wDeLocGlobalPointDeductRatio ,
                                  wDeLocGlobalCommDeductRatio ,
                                  wIsGlobalDeduct
                                )
                                SELECT  LEFT('0' + CONVERT(VARCHAR(2), @sDeductTypeCountStart), 2) AS wComboSetNo ,
                                        'GC-' + ( CASE WHEN @sDeductTypeCountStart = 1 THEN 'BP'
                                                       WHEN @sDeductTypeCountStart = 2 THEN 'GP'
                                                       WHEN @sDeductTypeCountStart = 3 THEN 'SHP'
                                                       ELSE 'COMM'
                                                  END ) AS wComboType ,
                                        gp1.wLocationGrp ,
                                        gp1.wLocPointDeductPriority ,
                                        gp1.wLocExpDeductPriority ,
                                        gp1.wLocCommDeductPriority ,
                                        gp1.wHaveBonusPoint ,
                                        gp1.wHaveGlobalPoint ,
                                        gp1.wHaveGlobalComm ,
                                        gp2.wLocationGrp AS wDeductLocationGrp ,
                                        gp2.wLocPointDeductPriority AS wDeLocPointDeductPriority ,
					-- OP#8696, 全球積分一對一互通
					--(CASE WHEN gp2.wHaveBonusPoint='Y' THEN 1 ELSE 0.8 END)	as wDeLocBonusPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalPoint='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalComm='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalCommDeductRatio,
                                        1 AS wDeLocBonusPointDeductRatio ,
                                        1 AS wDeLocGlobalPointDeductRatio ,
                                        1 AS wDeLocGlobalCommDeductRatio ,
                                        'Y' AS wIsGlobalDeduct
                                FROM    #sLocationGrpPriorityList gp1
                                        CROSS JOIN #sLocationGrpPriorityList gp2
                                WHERE   gp1.wComboType = ''
                                        AND gp2.wComboType = ''
                                        AND gp1.wLocationGrp != gp2.wLocationGrp
                                        AND ( ( @sDeductTypeCountStart = 1
                                                AND gp1.wHaveBonusPoint = 'Y'
                                              )
                                              OR ( @sDeductTypeCountStart IN ( 2, 3 )
                                                   AND gp1.wHaveGlobalPoint = 'Y'
                                                 )
                                              OR ( @sDeductTypeCountStart = 4
                                                   AND gp1.wHaveGlobalComm = 'Y'
                                                 )
                                            )
                                ORDER BY gp1.wLocPointDeductPriority ,
                                        gp2.wLocPointDeductPriority;
			---
                        SET @sDeductTypeCountStart = @sDeductTypeCountStart + 1;
                    END;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-01b';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

	--Select 'A', * from #sLocationGrpPriorityList Order by wComboSetNo, wLocPointDeductPriority, wDeLocPointDeductPriority;goto spreturn;
		--------------------------------------------------------------------------------------
		----
                DECLARE @sMissGlobalPointFxRateCurrStr VARCHAR(100);
                SET @sMissGlobalPointFxRateCurrStr = ISNULL(( SELECT    SUBSTRING(( SELECT  ',' + wCurr AS 'data()'
                                                                                    FROM    #sCurrList
                                                                                    WHERE   wToCurr IN ( SELECT wCurrCode
                                                                                                         FROM   #sCompCurrCode ) --@sLocationCurrCode 
                                                                                            AND wCurr != wToCurr
                                                                                            AND ( ( ISNULL(wFxRateDaily, 1) = 1
                                                                                                    AND ISNULL(wFxRateDivideDaily, 1) = 1
                                                                                                  )
                                                                                                  OR ( wFxRateDaily = 0
                                                                                                       OR wFxRateDivideDaily = 0
                                                                                                     )
                                                                                                )
                                                                                  FOR
                                                                                    XML PATH('')
                                                                                  ), 2, 100)
                                                            ), '');
	--SELECT @sMissGlobalPointFxRateCurrStr;goto spreturn;

                IF ( LEN(@sMissGlobalPointFxRateCurrStr) ) > 0
                    BEGIN
			--SELECT @sMissGlobalPointFxRateCurrStr return;
                        SET @pRtnCode = 1;
                        SET @pErrMessage = N'Missing (當日) Exchange Rate of Currency: From ' + @sMissGlobalPointFxRateCurrStr + ' To ' + @sLocationCurrCode;
			--RAISERROR (@pErrMessage, 11, 1)
			--GOTO SPReturn;

                        RETURN;
                    END;
		--- Set Global Point Rate
                UPDATE  #sCurrList
                SET     wGlobalPointFxRate = ( CASE WHEN wFxRateDaily = 1 THEN 1 / wFxRateDivideDaily
                                                    ELSE wFxRateDaily
                                               END );

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-01c';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

	--Select * from #sCurrList;goto spreturn;
		--------------------------------------------------------------------------------------	
		-- Get Currency priority List
                INSERT  INTO #sSettleCurrPriorityList
                        ( wProcessName ,
                          wType ,
                          wLocationGrp_Source ,
                          wLocationGrp_Target ,
                          wCurrCode ,
                          wPriority
				        )
                        SELECT  mscps.wProcessName ,
                                mscps.wType ,
                                mscps.wLocationGrp_Source ,
                                mscps.wLocationGrp_Target ,
                                mscps.wCurrCode ,
                                mscps.wPriority
                        FROM    dbo.mSettleCurrPrioritySet mscps
                        WHERE   mscps.wProcessName = 'MTH_END_SETTLE';
		
		--------------------------------------------------------------------------------------	
                INSERT  INTO #sSpecialSetting
                        SELECT  s.wAgentCodeIn ,
                                s.wSetCode ,
                                MAX(s.wValue) ,
                                0 AS wDeductValue
                        FROM    eSettleItemSetOther s
		--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
                        WHERE   wYearMth = @pYearMth
                        GROUP BY wAgentCodeIn ,
                                wSetCode;

		--------------------------------------------------------------------------------------
		-- calculate B數 股東佣差
		--EXEC spa.SetBPlaySettle_MthComm @pYearMth, '', @pErrCode, @pErrMsg	

		--------------------------------------------------------------------------------------
		-- BF Expense (only have DrinkGrp=0), 當哂BFExp 無 Card Exp
                INSERT  INTO #sExpSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Exp_OrgTran ,
                          wFxRateLocalToHKD_Exp ,
                          wExpShare_Org ,
                          wExpNonShare_Org ,
                          wExpShare ,
                          wExpNonShare ,
                          wExpShareSettle ,
                          wExpNonShareSettle ,
                          wExpGroup ,
                          wSettleRID ,
                          wDrinkGrp ,
                          wExpTypeDeductPriority ,
                          wLocationGrp
                        )
                        SELECT  2 ,
                                'BF_EXP' ,
                                e.RowID ,
                                e.wCompNo ,
                                e.wCageCodeIn ,
                                e.wAgentCodeIn ,
                                e.wCurrCode ,
                                e.wFxRate AS wFxRateLocalToHKD_Exp_OrgTran ,
                                ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) AS wFxRateLocalToHKD_Exp ,
                                ( e.wInAmt - ISNULL(e.wTotSetAmt, 0) ) AS wExpShare_Org ,
                                0 AS wExpNonShare_Org ,
                                ( e.wInAmt - ISNULL(e.wTotSetAmt, 0) ) AS wExpShare ,
                                0 AS wExpNonShare ,
                                0 AS wExpShareSettle ,
                                0 AS wExpNonShareSettle ,
                                ISNULL(e.wExpGroup, '') AS wExpGroup ,
                                0 AS wSettleRID ,
                                0 AS wDrinkGrp ,
                                NULL AS wExpTypeDeductPriority ,
                                lc.wLocationGrp
                        FROM    eBFTran e WITH ( NOLOCK )
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
                                                               AND lc.wCageCodeIn = e.wCageCodeIn
                                INNER JOIN mSettlePeriod m WITH ( NOLOCK ) ON m.wPeriodCodeIn = e.wPeriodCodeIn
                                INNER JOIN #sCurrList cl ON e.wCurrCode = cl.wCurr
                                                            AND wToCurr = 'HKD'
                        WHERE   ( m.wYear < @sYear
                                  OR ( m.wYear = @sYear
                                       AND m.wMonth <= @sMonth
                                     )
                                )
                                AND e.wActionType = ''
                                AND e.wItemGrp = 'BFEXP'
                                AND e.wStatus = 'O'
                                AND ( @pAgentCodeIn = ''
                                      OR e.wAgentCodeIn = @pAgentCodeIn
                                    );


	-- select getdate(), 3
	 --SELECT * from #sExpSummaryList Where wType='BF_EXP'; GOTO SPRETURN;
	/********************/

		-- Expense List
		-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota
                INSERT  INTO #sExpSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wAgentCode ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Exp ,
                          wExpShare_Org ,
                          wExpNonShare_Org ,
                          wExpShare ,
                          wExpNonShare ,
                          wExpShareSettle ,
                          wExpNonShareSettle ,
                          wExpShareRemain ,
                          wExpNonShareRemain ,
                          wExpShareRemain_Final ,
                          wExpNonShareRemain_Final ,
                          wDrinkGrp ,
                          wExpGroup ,
                          wSubCard ,
                          wFreeExp ,
                          wFxRateRMB ,
                          wFxRateHKD ,
                          wSettleCurrCode ,
                          wExpTypeDeductPriority ,
                          wLocationGrp
                        )
                        SELECT  3 ,
                                'CUR_EXP' ,
                                MAX(e.RowID) ,
                                e.wCompNo ,
                                e.wCageCodeIn ,
                                e.wAgentCodeIn ,
                                a.wAgentCode ,
                                lc.wCurr ,
                                ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) AS wFxRateLocalToHKD_Exp ,
                                ROUND(SUM(( CASE WHEN lc.wDrinkGrp = 0 THEN ISNULL(e.wAmount, 0)
                                                 ELSE 0
                                            END )), 2) AS wExpShare_Org ,
                                ROUND(SUM(( CASE WHEN lc.wDrinkGrp = 1 THEN ISNULL(e.wAmount, 0)
                                                 ELSE 0
                                            END )), 2) AS wExpNonShare_Org ,
                                ROUND(SUM(( CASE WHEN lc.wDrinkGrp = 0 THEN ISNULL(e.wAmount, 0)
                                                 ELSE 0
                                            END )), 2) AS wExpShare ,
                                ROUND(SUM(( CASE WHEN lc.wDrinkGrp = 1 THEN ISNULL(e.wAmount, 0)
                                                 ELSE 0
                                            END )), 2) AS wExpNonShare ,
                                0 AS wExpShareSettle ,
                                0 AS wExpNonShareSettle ,
                                0 AS wExpShareRemain ,
                                0 AS wExpNonShareRemain ,
                                0 AS wExpShareRemain_Final ,
                                0 AS wExpNonShareRemain_Final ,
                                lc.wDrinkGrp ,
                                ( CASE WHEN e.wExpGroup = 'UO'
                                            AND e.wExpType IN ( 'E' ) THEN 'UO'
                                       ELSE ''
                                  END ) AS wExpGroup ,
                                'N' AS wSubCard ,
                                'N' AS wFreeExp ,
                                e.wFxRateRMB ,
                                e.wFxRateHKD ,
                                NULL AS wSettleCurrCode ,
                                NULL AS wExpTypeDeductPriority ,
                                lc.wLocationGrp
                        FROM    dbo.mSettlePeriod s WITH ( NOLOCK )
                                INNER JOIN dbo.eExpTran e WITH ( NOLOCK ) ON e.wCompNo = s.wCompNo
                                                                             AND e.wPeriodCodeIn = s.wPeriodCodeIn
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
                                                               AND lc.wCageCodeIn = e.wCageCodeIn
                                INNER JOIN dbo.mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = e.wAgentCodeIn
                                INNER JOIN #sCurrList cl ON e.wCurCode = cl.wCurr
                                                            AND wToCurr = 'HKD'
                        WHERE   s.wYear = @sYear
                                AND s.wMonth = @sMonth
                                AND ISNULL(e.wDeductType, '') != 'X'
                                AND ( @pAgentCodeIn = ''
                                      OR e.wAgentCodeIn = @pAgentCodeIn
                                    )
                        GROUP BY e.wCompNo ,
                                e.wCageCodeIn ,
                                e.wAgentCodeIn ,
                                a.wAgentCode ,
                                lc.wCurr ,
                                lc.wDrinkGrp ,
                                e.wFxRateRMB ,
                                e.wFxRateHKD ,
                                cl.wFxRateDaily ,
                                cl.wFxRateDivideDaily ,
                                ( CASE WHEN e.wExpGroup = 'UO'
                                            AND e.wExpType IN ( 'E' ) THEN 'UO'
                                       ELSE ''
                                  END ) ,
                                lc.wLocationGrp;
		--Having sum(isnull(e.wAmount,0))<>0

		--- Find Free Expense
                UPDATE  #sExpSummaryList
                SET     wFreeExp = 'Y'
                WHERE   wType = 'CUR_EXP'
                        AND wExpGroup != 'UO'
                        AND ( wExpShare < 0
                              OR wExpNonShare < 0
                            );
		--- Find SubCard and Change to MainCard AgentCodeIn
		--Update #sExpSummaryList set wSubCard='Y' 
		--	Where wType='CUR_EXP' And right(wAgentCode,1) between 'a' and 'z'
                UPDATE  sesl
                SET     sesl.wSubCard = 'Y'
                FROM    #sExpSummaryList sesl
                        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sesl.wAgentCodeIn
                WHERE   sesl.wType = 'CUR_EXP'
                        AND RIGHT(ma.wAgentCode, 1) BETWEEN 'a' AND 'z'
                        AND ma.wType = 'AGNET';

                UPDATE  #sExpSummaryList
                SET     wAgentCode = LEFT(wAgentCode, LEN(wAgentCode) - 1)
                WHERE   wType = 'CUR_EXP'
                        AND wSubCard = 'Y';
                UPDATE  #sExpSummaryList
                SET     wAgentCode = LEFT(wAgentCode, LEN(wAgentCode) - 1)
                WHERE   wType = 'CUR_EXP'
                        AND wSubCard = 'Y'
                        AND RIGHT(wAgentCode, 1) BETWEEN 'a' AND 'z';
                UPDATE  e
                SET     wAgentCodeIn = m.wAgentCodeIn
                FROM    #sExpSummaryList e
                        INNER JOIN mAgent m ON m.wAgentCode = e.wAgentCode
                                               AND m.wType = 'AGENT'
                WHERE   e.wType = 'CUR_EXP'
                        AND wSubCard = 'Y';



	--select getdate(), 4
	--Select 'A', * from #sExpSummaryList Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
	--Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='Y' Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
	--Select * from #sExpSummaryList Where wType='CUR_EXP' Order by wAgentCodeIn, wDrinkGrp; return;
	/********************/

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02a';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		---------------------------------------------------------------------------------
		-- BF Drink or 月息積分
                INSERT  INTO #sBFDrinkList
                        ( wType ,
                          wBFDrinkRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRate ,
                          wYearMth ,
                          wExpirePeriod ,
                          wBFDrinkShare ,
                          wBFDrinkNonShare ,
                          wBFDrinkShareSettle ,
                          wBFDrinkNonShareSettle ,
                          wBFDRinkShareToCash ,
                          wBFDRinkShareToCashSettle ,
                          wBFDRinkNonShareToCash ,
                          wDrinkGrp ,
                          wSettleRID ,
                          wAllowToDeductCardExp ,
                          wDrinkCurr ,
                          wBFDrinkShare_Org ,
                          wBFDrinkNonShare_Org ,
                          wLocationGrp
                        )
                        SELECT  (CASE WHEN ISNULL(e.wPointType,'') = 'TELEBET_POINT' THEN 'BF_TELB_POINT' 
									  WHEN ISNULL(e.wPointType,'') = 'MTHINT_POINT' THEN 'MTHINT_POINT' 
									  WHEN ISNULL(e.wPointType,'') = 'WYNN_POINT' THEN 'BF_WYNN_POINT' 
									  WHEN ISNULL(e.wPointType,'') = 'WYNN_NONSHARE_POINT' THEN 'BF_WYNN_NONSHARE_PT' 
									  ELSE 'BF_POINT' END) as wType, 
                                e.RowID ,
								IIF(lc.wDrinkGrp = 0, lc.wMainCompNo_Share, lc.wMainCompNo_NonShare) AS wCompNo ,
                                IIF(lc.wDrinkGrp = 0, lc.wMainCageCodeIn_Share, lc.wMainCageCodeIn_NonShare) AS wCageCodeIn ,
                                e.wAgentCodeIn ,
                                e.wCurrCode ,
                                e.wFxRate ,
                                ( m.wYear + m.wMonth ) ,
                                e.wExpirePeriod ,
								IIF(ISNULL(e.wPointType,'') <> 'WYNN_NONSHARE_POINT', isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0), 0) AS wBFDrinkShare,
								IIF(ISNULL(e.wPointType,'') = 'WYNN_NONSHARE_POINT', isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0), 0) AS wBFDrinkNonShare,
                                0 AS wBFDrinkShareSettle ,
                                0 AS wBFDrinkShareSettle ,
                                0 AS wBFDRinkShareToCash ,
                                0 AS wBFDRinkShareToCashSettle ,
                                0 AS wBFDRinkNonShareToCash ,
                                IIF(ISNULL(e.wPointType,'') = 'WYNN_NONSHARE_POINT', 1, 0) AS wDrinkGrp ,
                                0 AS wSettleRID ,
                                '' AS wAllowToDeductCardExp ,
                                lc.wCurr AS wDrinkCurr ,
								IIF(ISNULL(e.wPointType,'') <> 'WYNN_NONSHARE_POINT', isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0), 0) AS wBFDrinkShare_Org,
								IIF(ISNULL(e.wPointType,'') = 'WYNN_NONSHARE_POINT', isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0), 0) AS wBFDrinkNonShare_Org,
                                lc.wLocationGrp
                        FROM    eBFTran e WITH ( NOLOCK )
                                INNER JOIN mSettlePeriod m WITH ( NOLOCK ) ON m.wPeriodCodeIn = e.wPeriodCodeIn
                                INNER JOIN mSettlePeriod m2 WITH ( NOLOCK ) ON m2.wPeriodCodeIn = e.wPeriodCodeIn_Process
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
                                                               AND lc.wCageCodeIn = e.wCageCodeIn
			--inner Join mAgent a  WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn	
			--LEFT Join dbo.eMonthlyInterest mi ON mi.wPointID = e.RowID
                        WHERE   ( m.wYear < @sYear
                                  OR ( m.wYear = @sYear
                                       AND m.wMonth <= @sMonth
                                     )
                                )
                                AND ( m2.wYear < @sYear
                                      OR ( m2.wYear = @sYear
                                           AND m2.wMonth <= @sMonth
                                         )
                                    )
                                AND e.wActionType = ''
                                AND e.wItemGrp = 'DRINK'
                                AND e.wStatus = 'O'
                                AND e.wExpirePeriod >= @sYear + @sMonth
                                AND ( @pAgentCodeIn = ''
                                      OR e.wAgentCodeIn = @pAgentCodeIn
                                    );
	


	--select getdate(), 5
	--Select * from #sBFDrinkList; return;
	/********************/	

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02b';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		---------------------------------------------------------------------------------	
		-- Get Commission Rate of Rolling

                INSERT  INTO #sRateList
                        ( wCompNo ,
                          wCageCodeIn ,
                          wRollTypeCode ,
                          wPlayType ,
                          wChipCode ,
                          wCurrCode ,
                          wAgentCodeIn ,
                          wLvlAgentCodeIn ,
                          wCommRate ,
                          wDrinkRate ,
                          wIsRewards
                        )
                        EXEC [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @pAgentCodeIn, '', @sLocationGrp, 'N', @sShowConfirmedSetting;
		
		
	--select getdate(), 7
	--SELECT * from #sRateList Order by wAgentCodeIn, wCompNo;goto spReturn;
	/********************/

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02c';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		---------------------------------------------------------------------------------		
		/*  
			eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
			Condition:  
			1. RollTran - CardCode ='Z' 
			2. Rolling >= 2500萬 (already filter at eIOUBonus)
			3. Rolling have not finished (離場) at month end (wStatus is 'O')
		
			已離場:
				 Normal - 即還 (自己)
				 => normal (A - ignore, P - ignore, H - ignore, C - ignore, I - Gain 現金佣)
				月M - 即還, 15日 (自己, 上線)
				 => 月M (A - ignore, P - 扣起獎金, H - ignore, C - Gain 獎金, I - Gain 現金佣)

			未離場 (扣起上線佣目的是怕會轉C,但差額先出比上線不能取回, 但現在 31號-5號 必需離場, 所以需要轉C都應該轉左, 
					月結M Entry 係月結後, Rolling橫越2個月都唔比轉)

			   Normal
			   => normal (RollStatus is O- 扣起上線佣[not handle])

			   月M
			   => 月M (P - 扣起獎金, RollStatus is O- 扣起上線佣[not handle])
		*/		

                IF ( @sCompGrpID = 'SUNCITY'
                     AND @pLineGrp = ''
                   )
                    BEGIN
			-- Bonus Rolling And 未離場 Rolling
                        DECLARE @sHaveBonusIOU VARCHAR(1);
                        SET @sHaveBonusIOU = 'N';
                        IF ( @pLineGrp = '' )
                            BEGIN -- for SunCity only
                                SELECT  @sHaveBonusIOU = wValue
                                FROM    mSysTable
                                WHERE   wItemCode = 'IS_SHOW_IOU_MARKER_M';
                                IF @sHaveBonusIOU IS NULL
                                    BEGIN
                                        SET @sHaveBonusIOU = 'N';
                                    END;
                            END;	
			--
                        IF @sHaveBonusIOU = 'Y'
                            BEGIN
				-- Get IOU Bonus Tran (A數 Only)
                                INSERT  INTO #sIOUBonus
                                        ( wRid ,
                                          wRollTranNo ,
                                          wHoldAgentCodeIn ,
                                          wStatus ,
                                          wPartialPercentage ,
                                          wBonusRate ,
                                          wDrinkGrp
                                        )
                                        SELECT  b.RowID ,
                                                b.wRollTranNo ,
                                                b.wHoldAgentCodeIn ,
                                                b.wStatus ,
                                                b.wPartialPercentage ,
                                                b.wDiffAmt ,
                                                lc.wDrinkGrp
                                        FROM    eIOUBonus b
                                                INNER JOIN eRollTran rt ON rt.wTranNo = b.wRollTranNo
                                                INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
                                                                               AND lc.wCageCodeIn = rt.wCageCodeIn
                                                LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                                                     AND er.wCageCodeIn = lc.wCageCodeIn
                                                                                     AND er.wCurrCode = rt.wCurrCode
                                        WHERE   ( ( b.wStatus IN ( 'C', 'I' )
                                                    AND b.wCompleteYear = @sYear
                                                    AND b.wCompleteMonth = @sMonth
                                                  )
                                                  OR b.wStatus = 'P'
                                                )
								-- 不包括海外團 轉碼數
								-- Jay & Mark 海外團唔會有Rolling 數
								--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
                                                AND ISNULL(rt.wShowType, '') IN ( '', 'E' )
								--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                                                AND er.wCompNo IS NULL;
					
				--------------------------------------------------------------------------------------------------------------
				-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
				-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
                                INSERT  INTO #sRollList_Bonus
                                        ( wCompNo ,
                                          wCageCodeIn ,
                                          wRollTranNo ,
                                          wYearMth ,
                                          wAgentCodeIn ,
                                          wCardCode ,
                                          wRollTypeCode ,
                                          wTableType ,
                                          wPlayType ,
                                          wChipCode ,
                                          wCurr ,
                                          wCustType ,
                                          wRolling ,
                                          wBonusType ,
                                          wBonusStatus ,
                                          wRollStatus ,
                                          wBonusRid ,
                                          wHoldAgentCodeIn ,
                                          wPartialPercentage ,
                                          wBonusRate ,
                                          wBonusRate_ToHolder ,
                                          wBonusRate_ToRollAgent ,
                                          wDrinkGrp ,
                                          wShowType
                                        )
                                        SELECT  rt.wCompNo ,
                                                rt.wCageCodeIn ,
                                                rt.wTranNo ,
                                                MAX(rd.wYear + rd.wMonth) ,
                                                rt.wAgentCodeIn ,
                                                rt.wCardCode ,
                                                rr.wRollTypeCode ,
                                                ISNULL(rt.wTableType, '') ,
                                                ISNULL(rt.wPlayType, '') ,
                                                rt.wChipCode ,
                                                rt.wCurrCode AS wCurr ,
                                                ISNULL(rt.wCustType, 'N') ,
                                                SUM(rr.wRollRatio * rd.wFxRateChip) AS wRolling ,
                                                ( CASE WHEN rt.wCardCode LIKE N'%Z%' THEN 'MONTHLY'
                                                       ELSE 'NORMAL'
                                                  END ) AS wBonusType ,
                                                ib.wStatus AS wBonusStatus ,
                                                rt.wStatus AS wRollStatus ,
                                                MAX(ib.wRid) AS wBonusRid ,
                                                MAX(ib.wHoldAgentCodeIn) ,
                                                MAX(ib.wPartialPercentage) ,
                                                ( MAX(ib.wBonusRate) / @sBase ) AS wBonusRate ,
                                                0 AS wBonusRate_ToHolder ,
                                                0 AS wBonusRate_ToRollAgent ,
                                                ib.wDrinkGrp ,
                                                '' AS wShowType
                                        FROM    #sIOUBonus ib
                                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = ib.wRollTranNo
                                                INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.wTranNo = rt.wTranNo
                                                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
						--inner Join mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
                                                LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                                                     AND er.wCageCodeIn = rt.wCageCodeIn
                                                                                     AND er.wCurrCode = rt.wCurrCode
                                        WHERE   rd.wYear + rd.wMonth = @pYearMth
						-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
						-- 不包括海外團 轉碼數
						-- Jay & Mark 海外團唔會有Rolling 數
						-- And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
						--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                                                AND er.wCompNo IS NULL
                                        GROUP BY rt.wCompNo ,
                                                rt.wCageCodeIn ,
                                                rt.wTranNo ,
                                                rt.wAgentCodeIn ,
                                                rt.wCardCode ,
                                                rr.wRollTypeCode ,
                                                ISNULL(rt.wTableType, '') ,
                                                ISNULL(rt.wPlayType, '') ,
                                                rt.wChipCode ,
                                                rt.wCurrCode ,
                                                ISNULL(rt.wCustType, 'N') ,
                                                ib.wStatus ,
                                                rt.wStatus ,
                                                ib.wDrinkGrp
                                        HAVING  SUM(rr.wRollRatio) > 0;			

				-- if 日結M, set Percentage to 100 because the rollType already change to Cash base on percentage when input 月M管理, and no need to change again		
				-- BonusRate set to zero becuase no bonus for 日結
                                UPDATE  #sRollList_Bonus
                                SET     wPartialPercentage = 100 ,
                                        wBonusRate = 0
                                WHERE   wBonusType = 'NORMAL'
                                        AND wRollTypeCode = 'C';

				-- if 月結M, set Percentage to 100 and Bonus Rate to 0.02% (default setting) if IOU Bonus is 'P' 
                                UPDATE  #sRollList_Bonus
                                SET     wHoldAgentCodeIn = NULL ,
                                        wPartialPercentage = 100 ,
                                        wBonusRate = ( CASE WHEN wBonusRid IS NULL THEN 200 / @sBase
                                                            ELSE wBonusRate
                                                       END )
                                WHERE   wBonusType = 'MONTHLY'
                                        AND wBonusStatus = 'P'; -- And wRollStatus='O'
				-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)

                                UPDATE  #sRollList_Bonus
                                SET     wBonusRate_ToHolder = ROUND(wBonusRate * ( wPartialPercentage / 100 ), 6) ,
                                        wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * ( wPartialPercentage / 100 ), 6)
                                WHERE   wBonusRate > 0;
	--select * from  #sRollList_Bonus;return

				--------------------------------------------------------------------------------------------------------------
				-- Get Commission Rate of Bonus Rolling
					--Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)		
					--	exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, @pLocationGrp, 'B';	
					--Update #sRateList Set wType ='B'
			
				--------------------------------------------------------------------------------------------------------------
				-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
				-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
				-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
				--------------------------------------------------------------------------------------------------------------
				-- For 獨立場月結 (old) or For 綜合月結 [所有場mix] (new)
                                INSERT  INTO #sCommListDtl
                                        SELECT  r.wCompNo ,
                                                r.wCageCodeIn ,
                                                ra.wLvlAgentCodeIn AS wAgentCodeIn ,
                                                r.wAgentCodeIn AS wDnAgentCodeIn ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode AS wCurrCodeLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRate
                                                             END ), 0)) AS wFxRateCurrToLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRateDivide
                                                             END ), 0)) AS wFxRateDivideCurrToLocal ,
                                                MAX(ISNULL(ra.wCommRate, 0)) AS wCommRate ,
                                                MAX(ISNULL(ra.wDrinkRate, 0)) AS wDrinkRate ,
                                                SUM(r.wRolling) AS wRollingOrg ,
                                                ( SUM(r.wRolling) * ( ISNULL(MAX(ra.wCommRate), 0) - ( CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate, 0))
                                                                                                            ELSE 0
                                                                                                       END ) ) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                          ELSE 1
                                                                                                                     END ) ---- 韓國華克-雙重身份 (佣金 除 2)
									 AS wCommOrg ,
                                                SUM(( CASE WHEN (r.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN ( ISNULL(ra.wDrinkRate, 0) ) * r.wRolling
                                                           ELSE 0
                                                      END )) AS wDrinkShareOrg ,
                                                SUM(( CASE WHEN (r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN') THEN ( ISNULL(ra.wDrinkRate, 0) ) * r.wRolling
                                                           ELSE 0
                                                      END )) AS wDrinkNonShareOrg ,
                                                ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 0) AS wRolling ,
                                                ROUND(( ( SUM(r.wRolling) * ( ISNULL(MAX(ra.wCommRate), 0) - ( CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate, 0))
                                                                                                                    ELSE 0
                                                                                                               END ) ) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                                                                                                    ELSE 1
                                                                                                                                                                                               END )---- 韓國華克-雙重身份 (佣金 除 2)
									, 4) AS wComm ,
                                                ROUND(( SUM(( CASE WHEN (r.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN r.wRolling
                                                                   ELSE 0
                                                              END )) * ISNULL(MAX(ra.wDrinkRate), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 4) AS wDrinkShare ,
                                                ROUND(( SUM(( CASE WHEN (r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN') THEN r.wRolling
                                                                   ELSE 0
                                                              END )) * ISNULL(MAX(ra.wDrinkRate), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 4) AS wDrinkNonShare ,
                                                IIF((r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN'), 1, 0) AS wDrinkGrp ,
                                                'Y' AS wIsBonus ,
                                                ( CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE'
                                                       ELSE 'UPLINE'
                                                  END ) AS wType ,
                                                '' AS wCondition ,
                                                r.wRollTranNo ,
                                                NULL AS wSettleCurrCode ,
                                                NULL AS wFxRateCurrToHKD ,
                                                NULL AS wFxRateDivideCurrToHKD ,
                                                NULL AS wFxRateLocalToHKD_Exp ,
                                                1 AS wCommDeductPriority ,
                                                'N' AS wIsLocalCapital ,
                                                '' AS wShowType ,
                                                'N' AS wIsTelbRolling ,
                                                'N' AS wIsSCGunner ,
                                                '' AS wPointSettleType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
                                        FROM    #sRollList_Bonus r
                                                INNER JOIN #sRateList ra ON ra.wCompNo = r.wCompNo
                                                                            AND ra.wCageCodeIn = r.wCageCodeIn
                                                                            AND ra.wRollTypeCode = r.wRollTypeCode
                                                                            AND ra.wAgentCodeIn = r.wAgentCodeIn --And ra.wType='B'						
                                                                            AND ( ra.wPlayType = ''
                                                                                  OR ra.wPlayType = r.wPlayType
                                                                                )
                                                                            AND ( ra.wChipCode = ''
                                                                                  OR ra.wChipCode = r.wChipCode
                                                                                )
                                                                            AND ( ra.wCurrCode = ''
                                                                                  OR ra.wCurrCode = r.wCurr
                                                                                )
                                                INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
                                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                                                LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                                           AND cu.wCurr = r.wCurr
                                                                           AND cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
												LEFT JOIN #sMthEndSettleAccountType smesat ON smesat.wAgentCodeIn = ra.wLvlAgentCodeIn									
                                        GROUP BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                ra.wLvlAgentCodeIn ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wRollStatus ,
                                                r.wRollTranNo,
												smesat.wPointType
                                        ORDER BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                ra.wLvlAgentCodeIn ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wRollStatus ,
                                                r.wRollTranNo,
												smesat.wPointType;
				--END
				
				-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
                                INSERT  INTO #sCommListDtl
                                        SELECT  r.wCompNo ,
                                                r.wCageCodeIn ,
                                                ( CASE WHEN r.wHoldAgentCodeIn IS NULL THEN @sDefaultKeeperCodeIn
                                                       ELSE r.wHoldAgentCodeIn
                                                  END ) AS wAgentCodeIn ,
                                                r.wAgentCodeIn AS wDnAgentCodeIn ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode AS wCurrCodeLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRate
                                                             END ), 0)) AS wFxRateCurrToLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRateDivide
                                                             END ), 0)) AS wFxRateDivideCurrToLocal ,
                                                MAX(ISNULL(r.wBonusRate_ToHolder, 0)) AS wCommRate ,
                                                0 AS wDrinkRate ,
                                                SUM(r.wRolling) AS wRollingOrg ,
                                                ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToHolder), 0) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                     ELSE 1
                                                                                                                END ) ---- 韓國華克-雙重身份 (佣金 除 2)
						 AS wCommOrg ,
                                                0 AS wDrinkShareOrg ,
                                                0 AS wDrinkNonShareOrg ,
                                                ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 0) AS wRolling ,
                                                ROUND(( ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToHolder), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                                                                                               ELSE 1
                                                                                                                                                                                          END )---- 韓國華克-雙重身份 (佣金 除 2)
						, 4) AS wComm ,
                                                0 AS wDrinkShare ,
                                                0 AS wDrinkNonShare ,
                                                r.wDrinkGrp ,
                                                'Y' AS wIsBonus ,
                                                'BONUS' AS wType ,
                                                ( CASE WHEN r.wBonusStatus = 'P' THEN 'KEEP'
                                                       ELSE ''
                                                  END ) AS wCondition ,
                                                r.wRollTranNo ,
                                                NULL AS wSettleCurrCode ,
                                                NULL AS wFxRateCurrToHKD ,
                                                NULL AS wFxRateDivideCurrToHKD ,
                                                NULL AS wFxRateLocalToHKD_Exp ,
                                                1 AS wCommDeductPriority ,
                                                'N' AS wIsLocalCapital ,
                                                '' AS wShowType ,
                                                'N' AS wIsTelbRolling ,
                                                'N' AS wIsSCGunner ,
                                                '' AS wPointSettleType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
                                        FROM    #sRollList_Bonus r
                                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                                                LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                                           AND cu.wCurr = r.wCurr
                                                                           AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
                                        WHERE   r.wBonusRate_ToHolder > 0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
                                                AND ( @pAgentCodeIn = ''
                                                      OR ( @pAgentCodeIn != ''
                                                           AND ( CASE WHEN r.wHoldAgentCodeIn IS NULL THEN @sDefaultKeeperCodeIn
                                                                      ELSE r.wHoldAgentCodeIn
                                                                 END ) = @pAgentCodeIn
                                                         )
                                                    )
                                        GROUP BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                r.wRollTranNo ,
                                                ( CASE WHEN r.wHoldAgentCodeIn IS NULL THEN @sDefaultKeeperCodeIn
                                                       ELSE r.wHoldAgentCodeIn
                                                  END ) ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wBonusStatus
                                        ORDER BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                r.wRollTranNo ,
                                                ( CASE WHEN r.wHoldAgentCodeIn IS NULL THEN @sDefaultKeeperCodeIn
                                                       ELSE r.wHoldAgentCodeIn
                                                  END ) ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wBonusStatus;

		

				-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
                                INSERT  INTO #sCommListDtl
                                        SELECT  r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn AS wAgentCodeIn ,
                                                r.wAgentCodeIn AS wDnAgentCodeIn ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode AS wCurrCodeLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRate
                                                             END ), 0)) AS wFxRateCurrToLocal ,
                                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                                  ELSE cu.wFxRateDivide
                                                             END ), 0)) AS wFxRateDivideCurrToLocal ,
                                                MAX(ISNULL(r.wBonusRate_ToRollAgent, 0)) AS wCommRate ,
                                                0 AS wDrinkRate ,
                                                SUM(r.wRolling) AS wRollingOrg ,
                                                ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToRollAgent), 0) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                        ELSE 1
                                                                                                                   END ) ---- 韓國華克-雙重身份 (佣金 除 2)
						 AS wCommOrg ,
                                                0 AS wDrinkShareOrg ,
                                                0 AS wDrinkNonShareOrg ,
                                                ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 0) AS wRolling ,
                                                ROUND(( ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToRollAgent), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                                                                                                  ELSE 1
                                                                                                                                                                                             END )---- 韓國華克-雙重身份 (佣金 除 2)
						, 4) AS wComm ,
                                                0 AS wDrinkShare ,
                                                0 AS wDrinkNonShare ,
                                                r.wDrinkGrp ,
                                                'Y' AS wIsBonus ,
                                                'BONUS' AS wType ,
                                                ( CASE WHEN r.wBonusStatus = 'P' THEN 'KEEP'
                                                       ELSE ''
                                                  END ) AS wCondition ,
                                                r.wRollTranNo ,
                                                NULL AS wSettleCurrCode ,
                                                NULL AS wFxRateCurrToHKD ,
                                                NULL AS wFxRateDivideCurrToHKD ,
                                                NULL AS wFxRateLocalToHKD_Exp ,
                                                1 AS wCommDeductPriority ,
                                                'N' AS wIsLocalCapital ,
                                                '' AS wShowType ,
                                                'N' AS wIsTelbRolling ,
                                                'N' AS wIsSCGunner ,
                                                '' AS wPointSettleType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
                                        FROM    #sRollList_Bonus r
                                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                                                LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                                           AND cu.wCurr = r.wCurr
                                                                           AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
                                        WHERE   r.wBonusRate_ToRollAgent > 0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
                                                AND ( @pAgentCodeIn = ''
                                                      OR ( @pAgentCodeIn != ''
                                                           AND r.wAgentCodeIn = @pAgentCodeIn
                                                         )
                                                    )
                                        GROUP BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                r.wRollTranNo ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wBonusStatus
                                        ORDER BY r.wCompNo ,
                                                r.wCageCodeIn ,
                                                r.wAgentCodeIn ,
                                                r.wRollTranNo ,
                                                r.wRollTypeCode ,
                                                r.wTableType ,
                                                r.wPlayType ,
                                                r.wChipCode ,
                                                r.wCurr ,
                                                r.wCustType ,
                                                ccc.wCurrCode ,
                                                r.wDrinkGrp ,
                                                r.wBonusStatus;	

				-- Check if any Currcode fxrate Missing
                                SET @sMissCurrFxRate = ISNULL(( SELECT  wCurr
                                                                FROM    #sCommListDtl
                                                                WHERE   wFxRateCurrToLocal = 0
                                                                        OR wFxRateDivideCurrToLocal = 0
                                                              ), '');
                                IF @sMissCurrFxRate != ''
                                    BEGIN
                                        SET @pRtnCode = 1;
                                        SET @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate + ' TO ' + @sLocationCurrCode;
					--RAISERROR (@pErrMessage, 11, 1)
					--GOTO SPReturn;
                                    END

				--- Get PayBack Bonus which is 扣起at Previous Month (A數 Only)
				;
                                WITH    TmpBonusKeepDtl
                                          AS ( SELECT   wRollTranNo ,
                                                        wYearMth_Create AS wYearMth ,
                                                        wCommGain_Cash ,
                                                        wCommGain_IOU ,
                                                        wCommGain_Share ,
                                                        wCommGain_CIOU ,
                                                        wCommGain_MIOU ,
                                                        wAgentCodeIn_Gain ,
                                                        wFxRateCurrToLocal ,
                                                        wFxRateDivideCurrToLocal
                                               FROM     eIOUBonusDtl
                                               WHERE    wStatus = 'KEEP'
                                             ),
                                        TmpBonusRtn
                                          AS ( SELECT   rt.wCompNo ,
                                                        rd.wCageCodeIn ,
                                                        bd.wRollTranNo ,
                                                        rt.wCurrCode ,
                                                        bd.wYearMth ,
                                                        rr.wRollTypeCode ,
                                                        ISNULL(rt.wTableType, '') AS wTableType ,
                                                        rt.wPlayType ,
                                                        rt.wChipCode ,
                                                        rt.wCustType ,
                                                        SUM(rr.wRollRatio * rd.wFxRateChip) AS wRollingOrg ,
                                                        ROUND(SUM(wRollRatio) * ISNULL(MAX(bd.wFxRateCurrToLocal), 1) / ISNULL(MAX(bd.wFxRateDivideCurrToLocal), 1), 0) AS wRolling ,
                                                        SUM(( CASE WHEN wRollTypeCode = 'C' THEN wCommGain_Cash
                                                                   WHEN wRollTypeCode = 'I' THEN wCommGain_IOU
                                                                   WHEN wRollTypeCode = 'S' THEN wCommGain_Share
                                                                   WHEN wRollTypeCode = 'CI' THEN wCommGain_CIOU
                                                                   WHEN wRollTypeCode = 'MI' THEN wCommGain_MIOU
                                                                   ELSE 0
                                                              END )) AS wTotCommGain ,
                                                        bd.wAgentCodeIn_Gain ,
                                                        rt.wAgentCodeIn AS wAgentCodeIn_Roll ,
                                                        b.wPartialPercentage ,
                                                        bd.wFxRateCurrToLocal ,
                                                        bd.wFxRateDivideCurrToLocal
                                               FROM     TmpBonusKeepDtl bd
                                                        INNER JOIN eIOUBonus b ON b.wRollTranNo = bd.wRollTranNo
                                                        INNER JOIN eRollTranDtl rd ON rd.wTranNo = bd.wRollTranNo
                                                                                      AND rd.wYear + rd.wMonth = bd.wYearMth
                                                        INNER JOIN eRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
                                                        INNER JOIN eRollTran rt ON rt.wTranNo = rd.wTranNo
                                                        LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                                                             AND er.wCageCodeIn = rd.wCageCodeIn
                                                                                             AND er.wCurrCode = rt.wCurrCode
                                               WHERE    b.wCompleteYear + b.wCompleteMonth = @pYearMth
								-- 不包括海外團 轉碼數
								-- Jay & Mark 海外團唔會有Rolling 數
								--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)  
                                                        AND ISNULL(rt.wShowType, '') IN ( '', 'E' )
								--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                                                        AND er.wCompNo IS NULL
                                               GROUP BY rt.wCompNo ,
                                                        rd.wCageCodeIn ,
                                                        bd.wRollTranNo ,
                                                        rt.wCurrCode ,
                                                        bd.wYearMth ,
                                                        rr.wRollTypeCode ,
                                                        ISNULL(rt.wTableType, '') ,
                                                        rt.wPlayType ,
                                                        rt.wChipCode ,
                                                        rt.wCustType ,
                                                        b.wPartialPercentage ,
                                                        bd.wAgentCodeIn_Gain ,
                                                        rt.wAgentCodeIn ,
                                                        bd.wFxRateCurrToLocal ,
                                                        bd.wFxRateDivideCurrToLocal
                                             ),
                                        TmpBonusRtnFinal
                                          AS ( SELECT   wCompNo ,
                                                        wCageCodeIn ,
                                                        wRollTranNo ,
                                                        wCurrCode ,
                                                        wYearMth ,
                                                        wRollTypeCode ,
                                                        wTableType ,
                                                        wPlayType ,
                                                        wChipCode ,
                                                        wCustType ,
                                                        wRollingOrg ,
                                                        wRolling ,
                                                        wTotCommGain ,
                                                        wAgentCodeIn_Gain AS wAgentcodeIn ,
                                                        wPartialPercentage ,
                                                        ISNULL(ROUND(wTotCommGain * ( wPartialPercentage / 100 ), 0), 0) AS wAgent_GainComm ,
                                                        wFxRateCurrToLocal ,
                                                        wFxRateDivideCurrToLocal
                                               FROM     TmpBonusRtn
                                               UNION ALL
                                               SELECT   wCompNo ,
                                                        wCageCodeIn ,
                                                        wRollTranNo ,
                                                        wCurrCode ,
                                                        wYearMth ,
                                                        wRollTypeCode ,
                                                        wTableType ,
                                                        wPlayType ,
                                                        wChipCode ,
                                                        wCustType ,
                                                        wRollingOrg ,
                                                        wRolling ,
                                                        wTotCommGain ,
                                                        wAgentCodeIn_Roll ,
                                                        100 - wPartialPercentage ,
                                                        ISNULL(wTotCommGain - ROUND(wTotCommGain * ( wPartialPercentage / 100 ), 0), 0) AS wAgentRoll_Comm ,
                                                        wFxRateCurrToLocal ,
                                                        wFxRateDivideCurrToLocal
                                               FROM     TmpBonusRtn
                                               WHERE    wPartialPercentage != 100
                                             )
                                    INSERT  INTO #sCommListDtl
                                            SELECT  r.wCompNo ,
                                                    r.wCageCodeIn ,
                                                    r.wAgentcodeIn AS wAgentCodeIn ,
                                                    r.wAgentcodeIn AS wDnAgentCodeIn ,
                                                    r.wRollTypeCode ,
                                                    r.wTableType ,
                                                    r.wPlayType ,
                                                    r.wChipCode ,
                                                    r.wCurrCode ,
                                                    r.wCustType ,
                                                    ccc.wCurrCode ,
                                                    MAX(wFxRateCurrToLocal) ,
                                                    MAX(wFxRateDivideCurrToLocal) ,
                                                    0 AS wCommRate ,
                                                    0 AS wDrinkRate ,
                                                    SUM(r.wRollingOrg) AS wRollingOrg ,
                                                    SUM(ISNULL(r.wTotCommGain, 0)) AS wCommOrg ,
                                                    0 AS wDrinkShareOrg ,
                                                    0 AS wDrinkNonShareOrg ,
                                                    SUM(r.wRolling) AS wRolling ,
                                                    SUM(ISNULL(r.wAgent_GainComm, 0)) AS wComm ,
                                                    0 AS wDrinkShare ,
                                                    0 AS wDrinkNonShare ,
                                                    lc.wDrinkGrp ,
                                                    'Y' AS wIsBonus ,
                                                    'BONUS' AS wType ,
                                                    '' AS wCondition ,
                                                    r.wRollTranNo ,
                                                    NULL AS wSettleCurrCode ,
                                                    NULL AS wFxRateCurrToHKD ,
                                                    NULL AS wFxRateDivideCurrToHKD ,
                                                    NULL AS wFxRateLocalToHKD_Exp ,
                                                    1 AS wCommDeductPriority ,
                                                    'N' AS wIsLocalCapital ,
                                                    '' AS wShowType ,
                                                    'N' AS wIsTelbRolling ,
                                                    'N' AS wIsSCGunner ,
                                                    '' AS wPointSettleType
                                            FROM    TmpBonusRtnFinal r
                                                    INNER JOIN #sLocCompList lc ON lc.wCompNo = r.wCompNo
                                                                                   AND lc.wCageCodeIn = r.wCageCodeIn
                                                    LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = lc.wCompNo
                                            GROUP BY r.wCompNo ,
                                                    r.wCageCodeIn ,
                                                    r.wAgentcodeIn ,
                                                    r.wRollTranNo ,
                                                    r.wRollTypeCode ,
                                                    r.wTableType ,
                                                    r.wPlayType ,
                                                    r.wChipCode ,
                                                    r.wCurrCode ,
                                                    r.wCustType ,
                                                    ccc.wCurrCode ,
                                                    lc.wDrinkGrp
                                            ORDER BY r.wCompNo ,
                                                    r.wCageCodeIn ,
                                                    r.wAgentcodeIn ,
                                                    r.wRollTranNo ,
                                                    r.wRollTypeCode ,
                                                    r.wTableType ,
                                                    r.wPlayType ,
                                                    r.wChipCode ,
                                                    r.wCurrCode ,
                                                    r.wCustType ,
                                                    ccc.wCurrCode ,
                                                    lc.wDrinkGrp;	


	--select * from #sCommListDtl;return;
				---
                                DELETE  FROM #sCommListDtl
                                WHERE   wComm = 0
                                        AND wDrinkShare = 0
                                        AND wDrinkNonShare = 0;
		--Select * from #sIOUBonus
		--Select * from #sRollList_Bonus
		--Select * from #sCommListDtl c Order by c.wCompNo, c.wAgentCodeIn, c.wDnAgentCodeIn, c.wRollTypeCode, c.wCurr, c.wDrinkGrp;return; 
		/*
			Select c.wCompNo, c.wAgentCodeIn, wDnAgentCodeIn, wCurr, sum(c.wRolling) as wRolling, max(c.wCommRate) as wCommRate, max(c.wDrinkRate) as wDrinkRate,
				   sum(c.wCommOrg) as wCommOrg, sum(c.wDrinkShareOrg) as wDrinkShareOrg, sum(c.wDrinkNonShareOrg) as wDrinkNonShareOrg, sum(c.wComm) as wComm,
				   sum(c.wDrinkShare) as wDrinkShare, sum(c.wDrinkNonShare) as wDrinkNonShare, wDrinkGrp, wIsBonus, wBonusType, wCondition, '' as wRollTranNo	
					From #sCommListDtl c
					Where wBonusType != 'BONUS'
					Group by c.wCompNo, c.wAgentCodeIn, c.wDnAgentCodeIn, c.wRollTypeCode, c.wCurr, c.wDrinkGrp, wIsBonus, wBonusType, wCondition
					return;	
		*/	
                            END;		
                    END;
	--select 'A', * from #sCommListDtl;goto spreturn;
	--select getdate(), 8

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02d';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
	
		----------------------------------------------------------------------------------------------
		-- Find eSettleItemSetLevel			
                INSERT  INTO #sAgentSettleLevelList
                        SELECT DISTINCT
                                v.wAgentCodeIn
                        FROM    dbo.eSettleItemSetLevel v WITH ( NOLOCK )
                        WHERE   ( @pAgentCodeIn = ''
                                  OR v.wLvlAgentCodeIn = @pAgentCodeIn
                                )
                                AND v.wEffectYearMth <= @pYearMth
                                AND ( v.wExpireYearMth = ''
                                      OR v.wExpireYearMth >= @pYearMth
                                    );

	
		-- Rolling (A數)
                INSERT  INTO #sRollList
                        ( wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wRollTypeCode ,
                          wTableType ,
                          wPlayType ,
                          wChipCode ,
                          wCurr ,
                          wCustType ,
                          wRolling ,
                          wDrinkGrp ,
                          wIsLocalCapital ,
                          wCommRate ,
                          wComm ,
                          wDrinkRate ,
                          wDrinkShare ,
                          wShowType ,
                          wIsTelbRolling ,
                          wIsSCGunner ,
                          wPointSettleType
                        )
                        SELECT  rd.wCompNo ,
                                rd.wCageCodeIn ,
                                rt.wAgentCodeIn ,
                                rr.wRollTypeCode ,
                                ISNULL(rt.wTableType, '') ,
                                ISNULL(rt.wPlayType, '') ,
                                rt.wChipCode ,
                                rt.wCurrCode AS wCurr ,
                                ISNULL(rt.wCustType, 'N') AS wCustType ,
                                SUM(ISNULL(rr.wRollRatio, 0) * ISNULL(rd.wFxRateChip, 1)) AS wRoll ,
                                lc.wDrinkGrp ,
                                ISNULL(rd.wIsLocalCapital, 'N') ,
                                NULL AS wCommRate ,
                                NULL AS wComm ,
                                NULL AS wDrinkRate ,
                                NULL AS wDrinkShare ,
                                ISNULL(rt.wShowType, '') ,
                                ( CASE WHEN ( ISNULL(rt.wTelbSessionID, 0) <> 0 ) THEN 'Y'
                                       ELSE 'N'
                                  END ) AS wIsTelbRolling ,
                                ISNULL(rt.wIsSCGunner, 'N') AS wIsSCGunner ,
                                rt.wPointSettleType
                        FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                                INNER JOIN #sAgentSettleLevelList glv ON glv.wAgentCodeIn = rd.wAgentCodeIn
                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wCompNo = rd.wCompNo
                                                                               AND rt.wTranNo = rd.wTranNo
                                                                               AND ( rt.wShowType = ''
                                                                                     OR rt.wShowType IS NULL
                                                                                     OR rt.wShowType = 'E'
                                                                                   )
                                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID	
				--INNER JOIN dbo.mAgent m WITH (NOLOCK) on m.wAgentCodeIn = rt.wAgentCodeIn								
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = rd.wCompNo
                                                               AND lc.wCageCodeIn = rd.wCageCodeIn
                                LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                                     AND er.wCurrCode = rt.wCurrCode
                                LEFT JOIN #sRollList_Bonus erb ON erb.wRollTranNo = rd.wTranNo
                                                                  AND erb.wRollTypeCode = rr.wRollTypeCode
                        WHERE   rd.wYear = @sYear
                                AND rd.wMonth = @sMonth
					--And (@pAgentCodeIn = '' Or rt.wAgentCodeIn In 
					--	(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
					--	And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
					--And rr.wRollRatio > 0 -- adjust 會負, so can't use
                                AND erb.wRollTranNo IS NULL
					-- 不包括海外團 轉碼數
					-- Jay & Mark 海外團唔會有Rolling 數
					--And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
				--	And ISNULL(rt.wShowType,'') IN ('', 'E')
					--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                                AND er.wCompNo IS NULL
                        GROUP BY rd.wCompNo ,
                                rd.wCageCodeIn ,
                                rt.wAgentCodeIn ,
                                rr.wRollTypeCode ,
                                ISNULL(rt.wTableType, '') ,
                                ISNULL(rt.wPlayType, '') ,
                                rt.wChipCode ,
                                rt.wCurrCode ,
                                ISNULL(rt.wCustType, 'N') ,
                                lc.wDrinkGrp ,
                                ISNULL(rd.wIsLocalCapital, 'N') ,
                                ISNULL(rt.wShowType, '') ,
                                ( CASE WHEN ( ISNULL(rt.wTelbSessionID, 0) <> 0 ) THEN 'Y'
                                       ELSE 'N'
                                  END ) ,
                                ISNULL(rt.wIsSCGunner, 'N') ,
                                rt.wPointSettleType
                        HAVING  SUM(ISNULL(rr.wRollRatio, 0)) <> 0;

		--SELECT * FROM #sRollList;
	


	--Select 'A', * from #sRollList;goto spreturn	
		-----
		-- Rolling (B/BX數)
		--/*	
                SELECT  ettd.wBPlayRefNo
                INTO    #sTelebetBList
                FROM    dbo.eTelebetTran ett WITH ( NOLOCK )
                        INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                WHERE   ettd.wBPlayRefNo <> ''
                        AND ettd.wType = 'FUND_IN'
                        AND ( ett.wAgentCodeIn = @pAgentCodeIn
                              OR @pAgentCodeIn = ''
                            )
                GROUP BY ettd.wBPlayRefNo;

			--;With cteTelebetB AS (
			--	SELECT ettd.wBPlayRefNo  
			--	FROM dbo.eTelebetTran ett WITH (NOLOCK)
			--	INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)
			--		ON ettd.wTelebetTranRid = ett.RowID
			--	WHERE ettd.wBPlayRefNo <> ''
			--		AND ettd.wType = 'FUND_IN'
			--		AND (
			--				ett.wAgentCodeIn = @pAgentCodeIn
			--				OR @pAgentCodeIn = ''
			--				)
			--	GROUP BY ettd.wBPlayRefNo
			--),
                WITH    cteBPlayComm
                          AS ( SELECT   bpd.wCompNo ,
                                        rd.wCageCodeIn ,
                                        bps.wBPlayAgentCodeIn AS wAgentCodeIn ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               WHEN ISNULL(bpd.wCapitalType, '') IN ( 'M' ) THEN 'MI'
                                               ELSE bpd.wCapitalType
                                          END ) AS wRollTypeCode ,
                                        ISNULL(rt.wTableType, '') AS wTableType ,
                                        ISNULL(rt.wCustType, 'N') AS wCustType ,
                                        ISNULL(rt.wPlayType, '') AS wPlayType ,
                                        rt.wChipCode ,
                                        ( CASE WHEN rd.wFxRateChip <> 1 THEN rd.wCurrCode
                                               ELSE bps.wSettleCurrCode
                                          END ) AS wCurr ,
                                        rd.wFxRateChip ,
                                        ( bps.wCommRate / 100 ) AS wCommRate ,
                                        SUM(ISNULL(bps.wSettleCommission, 0)) AS wComm ,
                                        ( bps.wDrinkRate / 100 ) AS wDrinkRate ,
                                        SUM(ISNULL(bps.wSettleDrink, 0)) AS wSettleDrink ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') AS wIsLocalCapital ,
                                        ISNULL(rt.wShowType, '') AS wShowType ,
                                        bpd.wBPlayTranRID
                               FROM     dbo.eBPlayTranSettle bps WITH ( NOLOCK )
                                        INNER JOIN dbo.eRollTranDtlBPlay rbp WITH ( NOLOCK ) ON rbp.wReferRID = bps.wRollTranDtlRID
                                                                                                AND rbp.wBPlayTranRefNo = bps.wRefNo
                                        INNER JOIN dbo.eBPlayTranDtl bpd WITH ( NOLOCK ) ON bpd.RowID = rbp.wBPlayTranDtlRID
                                        INNER JOIN #sLocCompList lc ON lc.wCompNo = bpd.wCompNo
                                                                       AND lc.wCageCodeIn = bpd.wCageCodeIn
                                        INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.RowID = bps.wRollTranDtlRID
                                        INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo						
						--Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
						--LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode		-- 應該無PHP
                                        LEFT JOIN #sTelebetBList ctb ON bps.wRefNo = ctb.wBPlayRefNo
                               WHERE    bps.wRollTranYearMth = @sYear + @sMonth 
							--And isnull(bps.wSettleInstantTranNo,'') =''
                                        AND ( bps.wSettleInstantTranNo IS NULL
                                              OR bps.wSettleInstantTranNo = ''
                                            )
                                        AND bps.wType = 'MTHCOMM'
							--And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
                                        AND ( ( ( rt.wShowType = 'B'
                                                  OR rt.wShowType = 'BG'
                                                )
                                                AND bps.wSettleCommission <> 0
                                              )
                                              OR rt.wShowType = 'BX'
                                            )
                                        AND rt.wAgentCodeIn = bps.wBPlayAgentCodeIn
                                        AND ( @pAgentCodeIn = ''
                                              OR bps.wBPlayAgentCodeIn = @pAgentCodeIn
                                            )
                                        AND ctb.wBPlayRefNo IS NULL	-- 不要好E投B月結出數						
                               GROUP BY bpd.wCompNo ,
                                        rd.wCageCodeIn ,
                                        bps.wBPlayAgentCodeIn ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               WHEN ISNULL(bpd.wCapitalType, '') IN ( 'M' ) THEN 'MI'
                                               ELSE bpd.wCapitalType
                                          END ) ,
                                        ISNULL(rt.wTableType, '') ,
                                        ISNULL(rt.wCustType, 'N') ,
                                        rt.wChipCode ,
                                        ISNULL(rt.wPlayType, '') ,
                                        ( CASE WHEN rd.wFxRateChip <> 1 THEN rd.wCurrCode
                                               ELSE bps.wSettleCurrCode
                                          END ) ,
                                        rd.wFxRateChip ,
                                        bps.wCommRate ,
                                        bps.wDrinkRate ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') ,
                                        ISNULL(rt.wShowType, '') ,
                                        bpd.wBPlayTranRID
                             )
                    INSERT  INTO #sRollList
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wRollTypeCode ,
                              wTableType ,
                              wPlayType ,
                              wChipCode ,
                              wCurr ,
                              wCustType ,
                              wRolling ,
                              wDrinkGrp ,
                              wIsLocalCapital ,
                              wCommRate ,
                              wComm ,
                              wDrinkRate ,
                              wDrinkShare ,
                              wShowType ,
                              wIsTelbRolling ,
                              wIsSCGunner ,
                              wPointSettleType
					        )
                            SELECT  bpc.wCompNo ,
                                    bpc.wCageCodeIn ,
                                    bpc.wAgentCodeIn ,
                                    bpc.wRollTypeCode ,
                                    bpc.wTableType ,
                                    wPlayType ,
                                    wChipCode ,
                                    bpc.wCurr ,
                                    bpc.wCustType ,
                                    ( bp.wRolling * bpc.wFxRateChip ) AS wRolling ,
                                    bpc.wDrinkGrp ,
                                    bpc.wIsLocalCapital ,
                                    bpc.wCommRate ,
                                    ( bpc.wComm * bpc.wFxRateChip ) ,
                                    bpc.wDrinkRate ,
                                    bpc.wSettleDrink AS wDrinkShare ,
                                    bpc.wShowType ,
                                    'N' AS wIsTelbRolling ,
                                    'N' AS wIsSCGunner ,
                                    '' AS wPointSettleType
                            FROM    cteBPlayComm bpc
                                    INNER JOIN dbo.eBPlayTran bp WITH ( NOLOCK ) ON bp.RowID = bpc.wBPlayTranRID;
					
	--select 'A', wCurr, sum(wComm) from #sRollList where wShowType In ('BX','B') group by wCurr
	--;goto spreturn;
				
		-- Delete #sRollList Where wRolling =0;	
	/********************/	
	--Select * from #sCommListDtl;
	--Select * from #sRollList; goto SPReturn;
	--select getdate(), 9;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02e';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);			
                    END;

		-- Commission List Dtl of Normal Rolling
		-- For 獨立場月結 (old) And For 綜合月結 [所有場mix] (new)
	
                INSERT  INTO #sCommListDtl
                        SELECT  r.wCompNo ,
                                r.wCageCodeIn ,
                                ra.wLvlAgentCodeIn ,
                                r.wAgentCodeIn ,
                                r.wRollTypeCode ,
                                r.wTableType ,
                                r.wPlayType ,
                                r.wChipCode ,
                                r.wCurr ,
                                r.wCustType ,
                                ccc.wCurrCode AS wCurrCodeLocal ,
                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                  ELSE ( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                   OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDaily
                                                              ELSE cu.wFxRate
                                                         END )
                                             END ), 0)) AS wFxRateCurrToLocal ,
                                MAX(ISNULL(( CASE WHEN r.wCurr = ccc.wCurrCode THEN 1
                                                  ELSE ( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                   OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                              ELSE cu.wFxRateDivide
                                                         END )
                                             END ), 0)) AS wFxRateDivideCurrToLocal ,
                                ( ISNULL(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN ra.wCommRate
                                                ELSE r.wCommRate
                                           END ), 0) ) ,
                                ( ISNULL(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN ra.wDrinkRate
                                                ELSE r.wDrinkRate
                                           END ), 0) ) ,
                                SUM(r.wRolling) AS wRollingOrg ,
                                ( CASE WHEN r.wShowType IN ( '', 'E' ) THEN SUM(r.wRolling) * ISNULL(( ra.wCommRate ), 0)
                                       ELSE SUM(( CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm
                                                       ELSE 0
                                                  END ))
                                  END ) / ( CASE WHEN r.wCustType = 'Y'
                                                      AND r.wShowType != 'BX' THEN 2
                                                 ELSE 1
                                            END ) ---- 韓國華克-雙重身份 (佣金 除 2)
					AS wCommOrg ,
                                SUM(( CASE WHEN (r.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL')
                                                AND r.wShowType IN ( '', 'E' ) 
						--A 數
                                                THEN ISNULL(( CASE WHEN ( r.wIsTelbRolling = 'Y'
                                                                          AND r.wIsSCGunner = 'Y'
                                                                          AND r.wPointSettleType = 'NONE'
                                                                        ) THEN 0
                                                                   ELSE ra.wDrinkRate
                                                              END ), 0) * r.wRolling  
						--B 數
                                           ELSE ( CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0)
                                                       ELSE 0
                                                  END )
                                      END )) AS wDrinkShareOrg ,
                                SUM(( CASE WHEN (r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN')
                                                AND r.wShowType IN ( '', 'E' ) THEN ISNULL(( CASE WHEN ( r.wIsTelbRolling = 'Y'
                                                                                                         AND r.wIsSCGunner = 'Y'
                                                                                                         AND r.wPointSettleType = 'NONE'
                                                                                                       ) THEN 0
                                                                                                  ELSE ra.wDrinkRate
                                                                                             END ), 0) * r.wRolling
                                           ELSE 0
                                      END )) AS wDrinkNonShareOrg ,
                                ROUND(SUM(r.wRolling) * ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                               OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                          ELSE cu.wFxRate
                                                                     END )), 1) / ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                                                         OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                                    ELSE cu.wFxRateDivide
                                                                                               END )), 1), 0) AS wRolling ,
                                ROUND(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN SUM(r.wRolling) * ISNULL(( ra.wCommRate ), 0)
                                             ELSE SUM(( CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm
                                                             ELSE 0
                                                        END ))
                                        END ) * ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                       OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                  ELSE cu.wFxRate
                                                             END )), 1) / ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                                                 OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                            ELSE cu.wFxRateDivide
                                                                                       END )), 1) / ( CASE WHEN r.wCustType = 'Y'
                                                                                                                AND r.wShowType != 'BX' THEN 2
                                                                                                           ELSE 1
                                                                                                      END )---- 韓國華克-雙重身份 (佣金 除 2)
					, 4) AS wComm ,
                                ROUND(( CASE WHEN r.wShowType IN ( '', 'E' ) 
						--A 數
                                                  THEN ( SUM(( CASE WHEN (r.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN r.wRolling
                                                                    ELSE 0
                                                               END )) * ISNULL(MAX(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN ISNULL(( CASE WHEN ( r.wIsTelbRolling = 'Y'
                                                                                                                                                    AND r.wIsSCGunner = 'Y'
                                                                                                                                                    AND r.wPointSettleType = 'NONE'
                                                                                                                                                  ) THEN 0
                                                                                                                                             ELSE ra.wDrinkRate
                                                                                                                                        END ), 0)
                                                                                          ELSE 0
                                                                                     END )), 0) )  
						--B 數
                                             ELSE SUM(( CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0)
                                                             ELSE 0
                                                        END ))
                                        END ) * ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                       OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                  ELSE cu.wFxRate
                                                             END )), 1) / ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                                                 OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                            ELSE cu.wFxRateDivide
                                                                                       END )), 1), 4) AS wDrinkShare ,
                                ROUND(( SUM(( CASE WHEN (r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN') THEN r.wRolling
                                                   ELSE 0
                                              END )) * ISNULL(MAX(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN ISNULL(( CASE WHEN ( r.wIsTelbRolling = 'Y'
                                                                                                                                   AND r.wIsSCGunner = 'Y'
                                                                                                                                   AND r.wPointSettleType = 'NONE'
                                                                                                                                 ) THEN 0
                                                                                                                            ELSE ra.wDrinkRate
                                                                                                                       END ), 0)
                                                                         ELSE 0
                                                                    END )), 0) ) * ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                                                          OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                                                     ELSE cu.wFxRate
                                                                                                END )), 1) / ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y'
                                                                                                                                    OR r.wCurr != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                                                               ELSE cu.wFxRateDivide
                                                                                                                          END )), 1), 4) AS wDrinkNonShare ,
                                iif((r.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN'), 1, 0) AS wDrinkGrp ,
                                'N' AS wIsBonus ,
                                '' AS wType ,
                                '' AS wCondition ,
                                '' AS wRollTranNo ,
                                NULL AS wSettleCurrCode ,
                                NULL AS wFxRateCurrToHKD ,
                                NULL AS wFxRateDivideCurrToHKD ,
                                NULL AS wFxRateLocalToHKD_Exp ,
                                1 AS wCommDeductPriority ,
                                r.wIsLocalCapital ,
                                r.wShowType ,
                                r.wIsTelbRolling ,
                                r.wIsSCGunner ,
                                r.wPointSettleType
                        FROM    #sRollList r
                                INNER JOIN #sRateList ra ON r.wCompNo = ra.wCompNo
                                                            AND ra.wCageCodeIn = r.wCageCodeIn
                                                            AND r.wRollTypeCode = ra.wRollTypeCode
                                                            AND r.wAgentCodeIn = ra.wAgentCodeIn
                                                            AND ISNULL(ra.wType, '') = ''
                                                            AND ( ra.wPlayType = ''
                                                                  OR ra.wPlayType = r.wPlayType
                                                                )
                                                            AND ( ra.wChipCode = ''
                                                                  OR ra.wChipCode = r.wChipCode
                                                                )
                                                            AND ( ra.wCurrCode = ''
                                                                  OR ra.wCurrCode = r.wCurr
                                                                )
                                INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                                LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                           AND cu.wCurr = r.wCurr
                                                           AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
								LEFT JOIN #sMthEndSettleAccountType smesat ON smesat.wAgentCodeIn = ra.wLvlAgentCodeIn 	
                        GROUP BY r.wCompNo ,
                                r.wCageCodeIn ,
                                ra.wLvlAgentCodeIn ,
                                r.wAgentCodeIn ,
                                r.wRollTypeCode ,
                                r.wTableType ,
                                r.wPlayType ,
                                r.wChipCode ,
                                r.wCurr ,
                                r.wCustType ,
                                ccc.wCurrCode ,
                                r.wDrinkGrp ,
                                r.wIsLocalCapital ,
                                r.wShowType ,
                                r.wCommRate ,
                                r.wDrinkRate ,
                                ra.wDrinkRate ,
                                ra.wCommRate ,
                                r.wIsTelbRolling ,
                                r.wIsSCGunner ,
                                wPointSettleType,
								smesat.wPointType
                        ORDER BY r.wCompNo ,
                                r.wCageCodeIn ,
                                ra.wLvlAgentCodeIn ,
                                r.wAgentCodeIn ,
                                r.wRollTypeCode ,
                                r.wTableType ,
                                r.wPlayType ,
                                r.wChipCode ,
                                r.wCurr ,
                                r.wCustType ,
                                ccc.wCurrCode ,
                                r.wDrinkGrp ,
                                r.wIsLocalCapital ,
                                r.wShowType ,
                                r.wCommRate ,
                                r.wDrinkRate ,
                                ra.wDrinkRate ,
                                ra.wCommRate ,
                                r.wIsTelbRolling ,
                                r.wIsSCGunner ,
                                wPointSettleType,
								smesat.wPointType;
		--END
	--SELECT * FROM #sCommListDtl
	--SELECT 'A', * FROM #sCommListDtl;goto spreturn;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02g';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END

		
		------------------------------------------------------
		-- B數偷食回佣
		;
                WITH    cteBCommReturn
                          AS ( SELECT   ebpt.wCompNo ,
                                        rd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpt.wAgentCodeIn ,
                                        ebpts.wSettleCurrCode ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               ELSE bpd.wCapitalType
                                          END ) AS wRollTypeCode ,
                                        ISNULL(rt.wTableType, '') AS wTableType ,
                                        ISNULL(rt.wCustType, 'N') AS wCustType ,
                                        rt.wChipCode ,
                                        ISNULL(rt.wPlayType, '') AS wPlayType ,
                                        ( ebpts.wCommRate / 100 ) AS wCommRate ,
                                        ebpts.wDrinkRate ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') AS wIsLocalCapital ,
                                        ISNULL(rt.wShowType, '') AS wShowType ,
                                        SUM(ebpts.wSettleCommission) AS wSettleCommission
                               FROM     dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                                        INNER JOIN dbo.eRollTranDtlBPlay rbp WITH ( NOLOCK ) ON rbp.wReferRID = ebpts.wRollTranDtlRID
                                                                                                AND rbp.wBPlayTranRefNo = ebpts.wRefNo
                                        INNER JOIN dbo.eBPlayTranDtl bpd WITH ( NOLOCK ) ON bpd.RowID = rbp.wBPlayTranDtlRID
                                        INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = ebpts.wRefNo
                                        INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.RowID = ebpts.wRollTranDtlRID
                                        INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                        INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
                                                                       AND lc.wCageCodeIn = ebpt.wCageCodeIn
		--	LEFT JOIN mAgent m
		--		ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
                               WHERE    ebpts.wType = 'MTHCOMMRTN'
                                        AND ebpts.wRollTranYearMth = @pYearMth
                                        AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                                        AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                               GROUP BY ebpt.wCompNo ,
                                        rd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpt.wAgentCodeIn ,
                                        ebpts.wSettleCurrCode ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               ELSE bpd.wCapitalType
                                          END ) ,
                                        ISNULL(rt.wTableType, '') ,
                                        ISNULL(rt.wCustType, 'N') ,
                                        rt.wChipCode ,
                                        ISNULL(rt.wPlayType, '') ,
                                        ebpts.wCommRate ,
                                        ebpts.wDrinkRate ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') ,
                                        ISNULL(rt.wShowType, '')
                             )
                    INSERT  INTO #sCommListDtl
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wDnAgentCodeIn ,
                              wRollTypeCode ,
                              wTableType ,
                              wPlayType ,
                              wChipCode ,
                              wCurr ,
                              wCustType ,
                              wCurrCodeLocal ,
                              wFxRateCurrToLocal ,
                              wFxRateDivideCurrToLocal ,
                              wCommRate ,
                              wDrinkRate ,
                              wRollingOrg ,
                              wCommOrg ,
                              wDrinkShareOrg ,
                              wDrinkNonShareOrg ,
                              wRolling ,
                              wComm ,
                              wDrinkShare ,
                              wDrinkNonShare ,
                              wDrinkGrp ,
                              wIsBonus ,
                              wBonusType ,
                              wCondition ,
                              wRollTranNo ,
                              wSettleCurrCode ,
                              wFxRateCurrToHKD ,
                              wFxRateDivideCurrToHKD ,
                              wFxRateLocalToHKD_Exp ,
                              wCommDeductPriority ,
                              wIsLocalCapital ,
                              wShowType ,
                              wIsTelbRolling ,
                              wIsSCGunner ,
                              wPointSettleType
		                    )
                            SELECT  cbcr.wCompNo ,
                                    cbcr.wCageCodeIn ,
                                    cbcr.wBPlayAgentCodeIn ,
                                    cbcr.wAgentCodeIn ,
                                    cbcr.wRollTypeCode ,
                                    cbcr.wTableType ,
                                    cbcr.wPlayType ,
                                    cbcr.wChipCode ,
                                    cbcr.wSettleCurrCode ,
                                    cbcr.wCustType ,
                                    ccc.wCurrCode ,
                                    CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                              OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                         ELSE cu.wFxRate
                                    END ,
                                    CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                              OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                         ELSE cu.wFxRateDivide
                                    END ,
                                    cbcr.wCommRate ,
                                    cbcr.wDrinkRate ,
                                    0 ,
                                    cbcr.wSettleCommission ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    ( cbcr.wSettleCommission * ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                                                           OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                      ELSE cu.wFxRate
                                                                 END ) / ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                                                                     OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                ELSE cu.wFxRateDivide
                                                                           END ) ) ,
                                    0 ,
                                    0 ,
                                    cbcr.wDrinkGrp ,
                                    'N' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1 ,
                                    cbcr.wIsLocalCapital ,
                                    cbcr.wShowType ,
                                    'N' ,
                                    'N' ,
                                    ''
                            FROM    cteBCommReturn cbcr
                                    LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cbcr.wCompNo
                                    LEFT JOIN #sCurrList cu ON cu.wTableType = cbcr.wTableType
                                                               AND cu.wCurr = cbcr.wSettleCurrCode
                                                               AND cu.wToCurr = ccc.wCurrCode


	--SELECT * FROM #sCommListDtl
	--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	
		------------------------------------------------------
		-- B數 股東佣差
		;
                WITH    cteBCommReturn
                          AS ( SELECT   ebpt.wCompNo ,
                                        rd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpt.wAgentCodeIn ,
                                        ebpts.wSettleCurrCode ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               ELSE bpd.wCapitalType
                                          END ) AS wRollTypeCode ,
                                        ISNULL(rt.wTableType, '') AS wTableType ,
                                        ISNULL(rt.wCustType, 'N') AS wCustType ,
                                        rt.wChipCode ,
                                        ISNULL(rt.wPlayType, '') AS wPlayType ,
                                        ( ebpts.wCommRate / 100 ) AS wCommRate ,
                                        ebpts.wDrinkRate ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') AS wIsLocalCapital ,
                                        ISNULL(rt.wShowType, '') AS wShowType ,
                                        SUM(ebpts.wSettleCommission) AS wSettleCommission
                               FROM     dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                                        INNER JOIN dbo.eRollTranDtlBPlay rbp WITH ( NOLOCK ) ON rbp.wReferRID = ebpts.wRollTranDtlRID
                                                                                                AND rbp.wBPlayTranRefNo = ebpts.wRefNo
                                        INNER JOIN dbo.eBPlayTranDtl bpd WITH ( NOLOCK ) ON bpd.RowID = rbp.wBPlayTranDtlRID
                                        INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = ebpts.wRefNo
                                        INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.RowID = ebpts.wRollTranDtlRID
                                        INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                        INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
                                                                       AND lc.wCageCodeIn = ebpt.wCageCodeIn
			--LEFT JOIN mAgent m
			--	ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
                               WHERE    ebpts.wType = 'MTHCOMM'
                                        AND ebpts.wRollTranYearMth = @pYearMth
                                        AND ebpt.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
                                        AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                                        AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                               GROUP BY ebpt.wCompNo ,
                                        rd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpt.wAgentCodeIn ,
                                        ebpts.wSettleCurrCode ,
                                        ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                               ELSE bpd.wCapitalType
                                          END ) ,
                                        ISNULL(rt.wTableType, '') ,
                                        ISNULL(rt.wCustType, 'N') ,
                                        rt.wChipCode ,
                                        ISNULL(rt.wPlayType, '') ,
                                        ebpts.wCommRate ,
                                        ebpts.wDrinkRate ,
                                        lc.wDrinkGrp ,
                                        ISNULL(rd.wIsLocalCapital, 'N') ,
                                        ISNULL(rt.wShowType, '')
                             )
                    INSERT  INTO #sCommListDtl
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wDnAgentCodeIn ,
                              wRollTypeCode ,
                              wTableType ,
                              wPlayType ,
                              wChipCode ,
                              wCurr ,
                              wCustType ,
                              wCurrCodeLocal ,
                              wFxRateCurrToLocal ,
                              wFxRateDivideCurrToLocal ,
                              wCommRate ,
                              wDrinkRate ,
                              wRollingOrg ,
                              wCommOrg ,
                              wDrinkShareOrg ,
                              wDrinkNonShareOrg ,
                              wRolling ,
                              wComm ,
                              wDrinkShare ,
                              wDrinkNonShare ,
                              wDrinkGrp ,
                              wIsBonus ,
                              wBonusType ,
                              wCondition ,
                              wRollTranNo ,
                              wSettleCurrCode ,
                              wFxRateCurrToHKD ,
                              wFxRateDivideCurrToHKD ,
                              wFxRateLocalToHKD_Exp ,
                              wCommDeductPriority ,
                              wIsLocalCapital ,
                              wShowType ,
                              wIsTelbRolling ,
                              wIsSCGunner ,
                              wPointSettleType
		                    )
                            SELECT  cbcr.wCompNo ,
                                    cbcr.wCageCodeIn ,
                                    cbcr.wBPlayAgentCodeIn ,
                                    cbcr.wAgentCodeIn ,
                                    cbcr.wRollTypeCode ,
                                    cbcr.wTableType ,
                                    cbcr.wPlayType ,
                                    cbcr.wChipCode ,
                                    cbcr.wSettleCurrCode ,
                                    cbcr.wCustType ,
                                    ccc.wCurrCode ,
                                    CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                              OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                         ELSE cu.wFxRate
                                    END ,
                                    CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                              OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                         ELSE cu.wFxRateDivide
                                    END ,
                                    cbcr.wCommRate ,
                                    cbcr.wDrinkRate ,
                                    0 ,
                                    cbcr.wSettleCommission ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    ( cbcr.wSettleCommission * ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                                                           OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                      ELSE cu.wFxRate
                                                                 END ) / ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                                                                                     OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                ELSE cu.wFxRateDivide
                                                                           END ) ) ,
                                    0 ,
                                    0 ,
                                    cbcr.wDrinkGrp ,
                                    'N' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1 ,
                                    cbcr.wIsLocalCapital ,
                                    cbcr.wShowType ,
                                    'N' ,
                                    'N' ,
                                    ''
                            FROM    cteBCommReturn cbcr
                                    LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cbcr.wCompNo
                                    LEFT JOIN #sCurrList cu ON cu.wTableType = cbcr.wTableType
                                                               AND cu.wCurr = cbcr.wSettleCurrCode
                                                               AND cu.wToCurr = ccc.wCurrCode;
	--SELECT * FROM #sCommListDtl
	--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-03';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
		
		---------------------------------------------
		-- 好E投 已即出B單 (回即出卡戶口)
		---------------------------------------------
                SELECT DISTINCT
                        bps.RowID ,
                        bps.wCompNo ,
                        ebptd.wAgentCodeIn ,
                        bps.wRefNo ,
                        ett.wSessionID ,
                        ( bps.wCommRate / 100 ) AS wCommRate ,
                        bps.wSettleCommission ,
                        bps.wSettleInstantTranNo
                INTO    #sBPlayList
                FROM    dbo.eBPlayTranSettle bps WITH ( NOLOCK )
                        INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = bps.wRefNo
                        INNER JOIN dbo.eBPlayTranDtl ebptd WITH ( NOLOCK ) ON ebptd.wBPlayTranRID = ebpt.RowID
                                                                              AND ebptd.wSeqNo = 1
                        INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wBPlayRefNo = bps.wRefNo
                        INNER JOIN dbo.eTelebetTran ett WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                WHERE   bps.wRollTranYearMth = @pYearMth
                        AND ISNULL(bps.wSettleInstantTranNo, '') <> ''
                        AND bps.wType = 'MTHCOMM_EB'
                        AND ISNULL(ebptd.wCapitalType, '') IN ( 'C', 'CM' )
                        AND bps.wSettleCommission > 0;
                    WITH    cteIntNo
                              AS ( SELECT DISTINCT
                                            sbpl.wSettleInstantTranNo ,
                                            sbpl.wCompNo
                                   FROM     #sBPlayList sbpl
                                 )
                    SELECT  ert.wTelbSessionID ,
                            ertd.wAgentCodeIn ,
                            ertd.wCompNo ,
                            ertd.wCageCodeIn ,
                            ert.wChipCode ,
                            ert.wCurrCode ,
                            ertdr.wRollTypeCode ,
                            ertdr.wRollRatio AS wRolling ,
                            ertd.wSettleInstantTranNo
                    INTO    #sMthEnd_RollLst
                    FROM    cteIntNo cb
                            INNER JOIN dbo.eRollTranDtl ertd WITH ( NOLOCK ) ON cb.wSettleInstantTranNo = ertd.wSettleInstantTranNo
                                                                                AND ertd.wCompNo = cb.wCompNo
                            INNER JOIN dbo.eRollTran ert WITH ( NOLOCK ) ON ert.wTranNo = ertd.wTranNo
                            INNER JOIN dbo.eRollTranDtlRatio ertdr WITH ( NOLOCK ) ON ertdr.wReferRID = ertd.RowID
                    WHERE   ertd.wYear + ertd.wMonth = @pYearMth
                            AND ertdr.wRollRatio <> 0
                            AND ertd.wRemark LIKE N'%好E投%';
                    WITH    cteRolling
                              AS ( SELECT   srl.wTelbSessionID ,
                                            srl.wAgentCodeIn ,
                                            srl.wCompNo ,
                                            srl.wChipCode ,
                                            srl.wCurrCode ,
                                            srl.wRollTypeCode ,
                                            srl.wRolling ,
                                            srl.wSettleInstantTranNo ,
                                            sbpl.wCommRate ,
                                            sbpl.wSettleCommission
                                   FROM     #sMthEnd_RollLst srl
                                            INNER JOIN #sBPlayList sbpl ON sbpl.wCompNo = srl.wCompNo
                                                                           AND sbpl.wSettleInstantTranNo = srl.wSettleInstantTranNo
                                                                           AND sbpl.wSessionID = srl.wTelbSessionID
                                 ),
                            cteInstantRolling
                              AS ( SELECT   ert.wTelbSessionID ,
                                            ert.wAgentCodeIn ,
                                            ert.wCompNo ,
                                            ert.wCageCodeIn ,
                                            ert.wChipCode ,
                                            ert.wCurrCode ,
                                            ert.wRollTypeCode ,
                                            ert.wRolling ,
                                            ert.wSettleInstantTranNo ,
                                            cr.wCommRate ,
                                            cr.wSettleCommission
                                   FROM     #sMthEnd_RollLst ert
                                            INNER JOIN cteRolling cr ON cr.wSettleInstantTranNo = ert.wSettleInstantTranNo
                                                                        AND cr.wCompNo = ert.wCompNo
                                   WHERE    ert.wRolling * -1 = cr.wRolling
                                            AND ert.wTelbSessionID = 9999999999
                                 ),
                            cteInstantRollingBE
                              AS ( SELECT   ma.wAgentCode_Old ,
                                            cr.wAgentCodeIn ,
                                            cr.wCompNo ,
                                            cr.wCageCodeIn ,
                                            cr.wChipCode ,
                                            cr.wCurrCode ,
                                            cr.wRollTypeCode ,
                                            cr.wRolling AS wRolling ,
                                            cr.wCommRate ,
                                            cr.wSettleCommission
                                   FROM     cteInstantRolling cr
                                            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cr.wAgentCodeIn
                                 )
                    INSERT  INTO #sCommListDtl
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wDnAgentCodeIn ,
                              wRollTypeCode ,
                              wTableType ,
                              wPlayType ,
                              wChipCode ,
                              wCurr ,
                              wCustType ,
                              wCurrCodeLocal ,
                              wFxRateCurrToLocal ,
                              wFxRateDivideCurrToLocal ,
                              wCommRate ,
                              wDrinkRate ,
                              wRollingOrg ,
                              wCommOrg ,
                              wDrinkShareOrg ,
                              wDrinkNonShareOrg ,
                              wRolling ,
                              wComm ,
                              wDrinkShare ,
                              wDrinkNonShare ,
                              wDrinkGrp ,
                              wIsBonus ,
                              wBonusType ,
                              wCondition ,
                              wRollTranNo ,
                              wSettleCurrCode ,
                              wFxRateCurrToHKD ,
                              wFxRateDivideCurrToHKD ,
                              wFxRateLocalToHKD_Exp ,
                              wCommDeductPriority ,
                              wIsLocalCapital ,
                              wShowType ,
                              wIsTelbRolling ,
                              wIsSCGunner ,
                              wPointSettleType
		                    )
                            SELECT  cirbe.wCompNo ,
                                    cirbe.wCageCodeIn ,
                                    cirbe.wAgentCodeIn ,
                                    cirbe.wAgentCodeIn ,
                                    cirbe.wRollTypeCode ,
                                    '' ,
                                    'TEL' ,
                                    cirbe.wChipCode ,
                                    cirbe.wCurrCode ,
                                    '' ,
                                    '' ,
                                    CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                         ELSE cu.wFxRate
                                    END ,
                                    CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                         ELSE cu.wFxRateDivide
                                    END ,
                                    cirbe.wCommRate ,
                                    0 ,
                                    cirbe.wRolling ,
                                    cirbe.wSettleCommission ,
                                    0 ,
                                    0 ,
                                    ( cirbe.wRolling * ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                              ELSE cu.wFxRate
                                                         END ) / ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                        ELSE cu.wFxRateDivide
                                                                   END ) ) ,
                                    ( cirbe.wSettleCommission * ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                       ELSE cu.wFxRate
                                                                  END ) / ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                 ELSE cu.wFxRateDivide
                                                                            END ) ) ,
                                    0 ,
                                    0 ,
                                    slcl.wDrinkGrp ,
                                    'N' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1 ,
                                    '' ,
                                    'BE' ,
                                    'Y' ,
                                    'Y' ,
                                    ''
                            FROM    cteInstantRollingBE cirbe
                                    INNER JOIN #sLocCompList slcl ON cirbe.wCompNo = slcl.wCompNo
                                                                     AND slcl.wCageCodeIn = cirbe.wCageCodeIn
                                    LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cirbe.wCompNo
                                    LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                               AND cu.wCurr = cirbe.wCurrCode
                                                               AND cu.wToCurr = ccc.wCurrCode
                            WHERE   ( cirbe.wAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    );

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-03a';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		---------------------------------------------
		-- 好E投 B單
		---------------------------------------------
		--;WITH cteBPlayLst
		--AS (
                TRUNCATE TABLE #sMthEnd_BPlayList;
                INSERT  INTO #sMthEnd_BPlayList
                        ( RowID ,
                          wCompNo ,
                          wAgentCodeIn ,
                          wRefNo ,
                          wSessionID ,
                          wCommRate ,
                          wSettleCommission ,
                          wToAgentCodeIn
                        )
                        SELECT DISTINCT
                                bps.RowID ,
                                bps.wCompNo ,
                                ebptd.wAgentCodeIn ,
                                bps.wRefNo ,
                                ett.wSessionID ,
                                ( bps.wCommRate / 100 ) AS wCommRate ,
                                bps.wSettleCommission ,
                                esti.wToAgentCodeIn
                        FROM    dbo.eBPlayTranSettle bps WITH ( NOLOCK )
                                INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = bps.wRefNo
                                INNER JOIN dbo.eBPlayTranDtl ebptd WITH ( NOLOCK ) ON ebptd.wBPlayTranRID = ebpt.RowID
                                                                                      AND ebptd.wSeqNo = 1
                                INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wBPlayRefNo = bps.wRefNo
                                INNER JOIN dbo.eTelebetTran ett WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                                INNER JOIN dbo.eSettleTranInstant esti WITH ( NOLOCK ) ON bps.wSettleInstantTranNo = esti.wSettleTranNo
                        WHERE   bps.wRollTranYearMth = @pYearMth
                                AND ISNULL(bps.wSettleInstantTranNo, '') <> ''
                                AND bps.wType = 'MTHCOMM_EB'
                                AND ISNULL(ebptd.wCapitalType, '') IN ( 'C', 'CM' )
                                AND bps.wSettleCommission > 0;
		--),
		
                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-03aa';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;		

                SELECT  ettd.wTelebetTranRid ,
                        ettd.wBPlayRefNo
                INTO    #sTelebetB
                FROM    dbo.eTelebetTran ett WITH ( NOLOCK )
                        INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                                                                               AND ettd.wBPlayRefNo <> ''
                                                                               AND ettd.wType = 'FUND_IN'
                WHERE   ( ett.wAgentCodeIn = @pAgentCodeIn
                          OR @pAgentCodeIn = ''
                        )
                GROUP BY ettd.wTelebetTranRid ,
                        ettd.wBPlayRefNo;

	
                SELECT  ebpts.wCompNo ,
                        ebpts.wRefNo ,
                        ebpts.wBPlayAgentCodeIn ,
                        ebpts.wSettleCurrCode ,
                        ( ebpts.wCommRate / 100 ) AS wCommRate ,
                        ebpts.wDrinkRate ,
                        SUM(ebpts.wSettleCommission) AS wSettleCommission
                INTO    #sMthCommEB
                FROM    dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                WHERE   ebpts.wType = 'MTHCOMM_EB'
                        AND ebpts.wRollTranYearMth = @pYearMth
                        AND ebpts.wSettleCommission <> 0
                        AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                              OR @pAgentCodeIn = ''
                            )
                        AND ( ebpts.wSettleInstantTranNo IS NULL
                              OR ebpts.wSettleInstantTranNo = ''
                            )
                GROUP BY ebpts.wCompNo ,
                        ebpts.wRefNo ,
                        ebpts.wBPlayAgentCodeIn ,
                        ebpts.wSettleCurrCode ,
                        ebpts.wCommRate ,
                        ebpts.wDrinkRate;

		;
                WITH    cteInstantRolling
                          AS ( SELECT   cb.wRefNo ,
                                        cb.wCompNo ,
                                        SUM(ertd.wRolling) AS wRolling
                               FROM     dbo.eRollTranDtl ertd WITH ( NOLOCK )
                                        INNER JOIN dbo.eRollTran ert WITH ( NOLOCK ) ON ertd.wTranNo = ert.wTranNo
                                        INNER JOIN #sMthEnd_BPlayList cb ON cb.wSessionID = ert.wTelbSessionID
                                                                            AND ert.wCompNo = cb.wCompNo
                               WHERE    ertd.wYear + ertd.wMonth = @pYearMth
                                        AND ertd.wSettleInstantTranNo != ''
                               GROUP BY cb.wRefNo ,
                                        cb.wCompNo
                             ),
		--cteTelebetB
		--AS (
		--	SELECT ettd.wTelebetTranRid,
		--		ettd.wBPlayRefNo
		--	FROM dbo.eTelebetTran ett  WITH (NOLOCK)
		--	INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)            
		--		ON ettd.wTelebetTranRid = ett.RowID AND ettd.wBPlayRefNo <> ''	AND ettd.wType = 'FUND_IN'
		--	WHERE 
		--		 (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		--	GROUP BY ettd.wTelebetTranRid,
		--		ettd.wBPlayRefNo
		--	),
                        cteGuid
                          AS ( SELECT   ettd.wGuid ,
                                        ctb.wBPlayRefNo
                               FROM     dbo.eTelebetTran ett WITH ( NOLOCK )
                                        INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                                                                                               AND ( ettd.wType = 'ROLLING'
                                                                                                     OR ettd.wType = 'MTH_END_SETTLE'
                                                                                                   )
                                        INNER JOIN #sTelebetB ctb ON ctb.wTelebetTranRid = ettd.wTelebetTranRid
			--WHERE (ettd.wType ='ROLLING' OR ettd.wType = 'MTH_END_SETTLE')
                             ),
                        cteRolltranDtl
                          AS ( SELECT   cg.wBPlayRefNo ,
                                        ertd.wCompNo ,
                                        ertd.wCageCodeIn ,
                                        ertd.wCurrCode ,
                                        ert.wChipCode ,
                                        SUM(ertd.wRolling) AS wRolling
                               FROM     cteGuid cg
                                        INNER JOIN dbo.eRollTranDtl ertd WITH ( NOLOCK ) ON ertd.wGuid = cg.wGuid
                                        INNER JOIN dbo.eRollTran ert WITH ( NOLOCK ) ON ert.wTranNo = ertd.wTranNo
                               WHERE    ertd.wYear + ertd.wMonth = @pYearMth
                                        AND ertd.wAgentCodeIn <> '9500027293'
                                        AND ( ertd.wAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                               GROUP BY cg.wBPlayRefNo ,
                                        ertd.wCompNo ,
                                        ertd.wCageCodeIn ,
                                        ertd.wCurrCode ,
                                        ert.wChipCode
                             )
                    --,
			--cteRoll AS (
			--	SELECT 
			--	ertd.wBPlayRefNo,
			--	ertd.wTranNo,
			--	ertd.wCompNo,
			--	ertd.wCageCodeIn,
			--	ertd.wCurrCode,				
			--	ertd.wRolling,			
			--	ert.wChipCode
			--	FROM cteRollDtl ertd
			--	INNER JOIN dbo.eRollTran ert  WITH (NOLOCK) 	ON ert.wTranNo = ertd.wTranNo
			--),
		--cteRolltranDtl AS (
		--	SELECT 
		--		ertd.wBPlayRefNo,
		--		ertd.wCompNo,
		--		ertd.wCageCodeIn,
		--		ertd.wCurrCode,
		--		ertd.wChipCode,
		--		SUM(ertd.wRolling) AS wRolling
		--	from cteRoll ertd 
		--	--INNER JOIN  dbo.eRollTran ert  WITH (NOLOCK) ON ert.wTranNo=ertd.wTranNo
		--	GROUP BY  ertd.wBPlayRefNo,
		--		ertd.wCompNo,
		--		ertd.wCageCodeIn,
		--		ertd.wCurrCode,
		--		ertd.wChipCode
		--),
		--cteMthCommEB
		--AS (
		--	SELECT ebpts.wCompNo,
		--		ebpts.wRefNo,
		--		ebpts.wBPlayAgentCodeIn,
		--		ebpts.wSettleCurrCode,
		--		(ebpts.wCommRate/100) AS wCommRate,
		--		ebpts.wDrinkRate,
		--		SUM(ebpts.wSettleCommission) AS wSettleCommission
		--	FROM dbo.eBPlayTranSettle ebpts  WITH (NOLOCK)
		--	WHERE ebpts.wType = 'MTHCOMM_EB'
		--		AND ebpts.wRollTranYearMth = @pYearMth
		--		AND ebpts.wSettleCommission <> 0
		--		AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		--		AND (ebpts.wSettleInstantTranNo IS NULL OR  ebpts.wSettleInstantTranNo= '')				
		--	GROUP BY  ebpts.wCompNo,
		--		ebpts.wRefNo,
		--		ebpts.wBPlayAgentCodeIn,
		--		ebpts.wSettleCurrCode,
		--		ebpts.wCommRate,
		--		ebpts.wDrinkRate
		--	)		
		INSERT  INTO #sCommListDtl
                ( wCompNo ,
                  wCageCodeIn ,
                  wAgentCodeIn ,
                  wDnAgentCodeIn ,
                  wRollTypeCode ,
                  wTableType ,
                  wPlayType ,
                  wChipCode ,
                  wCurr ,
                  wCustType ,
                  wCurrCodeLocal ,
                  wFxRateCurrToLocal ,
                  wFxRateDivideCurrToLocal ,
                  wCommRate ,
                  wDrinkRate ,
                  wRollingOrg ,
                  wCommOrg ,
                  wDrinkShareOrg ,
                  wDrinkNonShareOrg ,
                  wRolling ,
                  wComm ,
                  wDrinkShare ,
                  wDrinkNonShare ,
                  wDrinkGrp ,
                  wIsBonus ,
                  wBonusType ,
                  wCondition ,
                  wRollTranNo ,
                  wSettleCurrCode ,
                  wFxRateCurrToHKD ,
                  wFxRateDivideCurrToHKD ,
                  wFxRateLocalToHKD_Exp ,
                  wCommDeductPriority ,
                  wIsLocalCapital ,
                  wShowType ,
                  wIsTelbRolling ,
                  wIsSCGunner ,
                  wPointSettleType
		        )
                SELECT  crtd.wCompNo ,
                        crtd.wCageCodeIn ,
                        cmceb.wBPlayAgentCodeIn ,
                        cmceb.wBPlayAgentCodeIn ,
                        ( CASE WHEN ISNULL(ebptd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                               ELSE ebptd.wCapitalType
                          END ) ,
                        '' ,
                        'TEL' ,
                        crtd.wChipCode ,
                        cmceb.wSettleCurrCode ,
                        '' ,
                        '' ,
                        CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                             ELSE cu.wFxRate
                        END ,
                        CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                             ELSE cu.wFxRateDivide
                        END ,
                        cmceb.wCommRate ,
                        cmceb.wDrinkRate ,
                        ( crtd.wRolling + ISNULL(cir.wRolling, 0) ) AS wRolling ,
                        cmceb.wSettleCommission ,
                        0 ,
                        0 ,
                        ( ( crtd.wRolling + ISNULL(cir.wRolling, 0) ) * ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                               ELSE cu.wFxRate
                                                                          END ) / ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                                         ELSE cu.wFxRateDivide
                                                                                    END ) ) ,
                        ( cmceb.wSettleCommission * ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                           ELSE cu.wFxRate
                                                      END ) / ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                     ELSE cu.wFxRateDivide
                                                                END ) ) ,
                        0 ,
                        0 ,
                        slcl.wDrinkGrp ,
                        'N' ,
                        '' ,
                        '' ,
                        '' ,
                        NULL ,
                        NULL ,
                        NULL ,
                        NULL ,
                        1 ,
                        '' ,
                        'BE' ,
                        'Y' ,
                        'Y' ,
                        ''
                FROM    #sMthCommEB cmceb
                        INNER JOIN cteRolltranDtl crtd ON crtd.wCompNo = cmceb.wCompNo
                                                          AND crtd.wBPlayRefNo = cmceb.wRefNo
                        INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = cmceb.wRefNo
                        INNER JOIN dbo.eBPlayTranDtl ebptd WITH ( NOLOCK ) ON ebptd.wBPlayTranRID = ebpt.RowID
                                                                              AND ebptd.wSeqNo = 1
                        INNER JOIN #sLocCompList slcl ON crtd.wCompNo = slcl.wCompNo
                                                         AND slcl.wCageCodeIn = crtd.wCageCodeIn
                        LEFT JOIN cteInstantRolling cir ON crtd.wBPlayRefNo = cir.wRefNo
                                                           AND cir.wCompNo = crtd.wCompNo
                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = crtd.wCompNo
                        LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                   AND cu.wCurr = cmceb.wSettleCurrCode
                                                   AND cu.wToCurr = ccc.wCurrCode;
		--WHERE (
		--		cmceb.wBPlayAgentCodeIn = @pAgentCodeIn
		--		OR @pAgentCodeIn = ''
		--		)

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-03b';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END
	
		---------------------------------------------
		-- 即出 好E投 有佔成數 (回即出卡戶口)
		---------------------------------------------
		;
                WITH    cteTeb
                          AS ( SELECT   e.wCompNo ,
                                        e.wCageCodeIn ,
                                        e.wSessionID ,
				--e.wYearMth,
                                        e.wAgentCodeIn ,
				--e.wSettleCurrCode,
                                        e.wCommRate ,
                                        e.wSettleCommission ,
                                        e.wSettleInstantTranNo
                               FROM     dbo.eTelebetTranSettle e WITH ( NOLOCK )
                               WHERE    e.wYearMth = @pYearMth
                                        AND ( e.wType = 'MTHCOMM_SETTLE'
                                              OR e.wType = 'MTHCOMM_CHECKOUT'
                                            )
                                        AND ( e.wSettleInstantTranNo <> ''
                                              AND e.wSettleInstantTranNo IS NOT NULL
                                            )
                                        AND e.wRollTypeCode IN ( 'C', 'MI' )
                                        AND e.wSettleCommission <> 0
                             ),
                        cteRolling
                          AS ( SELECT   ertd.wAgentCodeIn ,
                                        cb.wCompNo ,
                                        cb.wCageCodeIn ,
                                        ertdr.wRollTypeCode ,
                                        SUM(ertdr.wRollRatio) AS wRolling ,
                                        cb.wCommRate ,
                                        ertd.wSettleInstantTranNo ,
                                        ert.wChipCode ,
                                        ert.wCurrCode ,
                                        SUM(cb.wSettleCommission) AS wSettleCommission
                               FROM     cteTeb cb
                                        INNER JOIN dbo.eRollTran ert WITH ( NOLOCK ) ON cb.wSessionID = ert.wTelbSessionID
                                                                                        AND ert.wCompNo = cb.wCompNo
                                        INNER JOIN dbo.eRollTranDtl ertd WITH ( NOLOCK ) ON ertd.wTranNo = ert.wTranNo
                                                                                            AND ertd.wSettleInstantTranNo = cb.wSettleInstantTranNo
                                        INNER JOIN dbo.eRollTranDtlRatio ertdr WITH ( NOLOCK ) ON ertdr.wReferRID = ertd.RowID
                               WHERE    ertd.wYear + ertd.wMonth = @pYearMth
                                        AND ertd.wAgentCodeIn <> cb.wAgentCodeIn
                                        AND ertdr.wRollRatio <> 0
                                        AND ( ertd.wAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                                        AND ( ertd.wSettleInstantTranNo IS NOT NULL
                                              AND ertd.wSettleInstantTranNo <> ''
                                            )
                               GROUP BY ertd.wAgentCodeIn ,
                                        cb.wCompNo ,
                                        cb.wCageCodeIn ,
                                        ertdr.wRollTypeCode ,
                                        cb.wCommRate ,
                                        ertd.wSettleInstantTranNo ,
                                        ert.wChipCode ,
                                        ert.wCurrCode
                             )
                    INSERT  INTO #sCommListDtl
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wDnAgentCodeIn ,
                              wRollTypeCode ,
                              wTableType ,
                              wPlayType ,
                              wChipCode ,
                              wCurr ,
                              wCustType ,
                              wCurrCodeLocal ,
                              wFxRateCurrToLocal ,
                              wFxRateDivideCurrToLocal ,
                              wCommRate ,
                              wDrinkRate ,
                              wRollingOrg ,
                              wCommOrg ,
                              wDrinkShareOrg ,
                              wDrinkNonShareOrg ,
                              wRolling ,
                              wComm ,
                              wDrinkShare ,
                              wDrinkNonShare ,
                              wDrinkGrp ,
                              wIsBonus ,
                              wBonusType ,
                              wCondition ,
                              wRollTranNo ,
                              wSettleCurrCode ,
                              wFxRateCurrToHKD ,
                              wFxRateDivideCurrToHKD ,
                              wFxRateLocalToHKD_Exp ,
                              wCommDeductPriority ,
                              wIsLocalCapital ,
                              wShowType ,
                              wIsTelbRolling ,
                              wIsSCGunner ,
                              wPointSettleType
		                    )
                            SELECT  cr.wCompNo ,
                                    cr.wCageCodeIn ,
                                    cr.wAgentCodeIn ,
                                    cr.wAgentCodeIn ,
                                    cr.wRollTypeCode ,
                                    '' ,
                                    'TEL' ,
                                    cr.wChipCode ,
                                    cr.wCurrCode ,
                                    '' ,
                                    '' ,
                                    CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                         ELSE cu.wFxRate
                                    END ,
                                    CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                         ELSE cu.wFxRateDivide
                                    END ,
                                    cr.wCommRate ,
                                    0 ,
                                    cr.wRolling ,
                                    cr.wSettleCommission ,
                                    0 ,
                                    0 ,
                                    ( cr.wRolling * ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                           ELSE cu.wFxRate
                                                      END ) / ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                     ELSE cu.wFxRateDivide
                                                                END ) ) ,
                                    ( cr.wSettleCommission * ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                    ELSE cu.wFxRate
                                                               END ) / ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                              ELSE cu.wFxRateDivide
                                                                         END ) ) ,
                                    0 ,
                                    0 ,
                                    slcl.wDrinkGrp ,
                                    'N' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1 ,
                                    '' ,
                                    'BE' ,
                                    'Y' ,
                                    'Y' ,
                                    ''
                            FROM    cteRolling cr
                                    INNER JOIN #sLocCompList slcl ON cr.wCompNo = slcl.wCompNo
                                                                     AND slcl.wCageCodeIn = cr.wCageCodeIn
                                    LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cr.wCompNo
                                    LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                               AND cu.wCurr = cr.wCurrCode
                                                               AND cu.wToCurr = ccc.wCurrCode
                            WHERE   ( cr.wAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    );

		
		---------------------------------------------
		-- 好E投 有佔成數
		---------------------------------------------
                DECLARE @sChipCodeExchangeList TABLE
                    (
                      wCompNo INT ,
                      wChipCode VARCHAR(10) ,
                      wFinalChipCode VARCHAR(10)
                    );
                INSERT  INTO @sChipCodeExchangeList
                        ( wCompNo, wChipCode, wFinalChipCode )
                VALUES  ( 34, 'HKDCNYA', 'HKDCNYA' ),
                        ( 34, 'HKDCNYB', 'HKDCNYB' ),
                        ( 34, 'CNYA', 'HKDCNYA' ),
                        ( 34, 'CNYB', 'HKDCNYB' ),
                        ( 30, 'HKDCNYA', 'CNYA' ),
                        ( 30, 'HKDCNYB', 'CNYB' ),
                        ( 30, 'CNYA', 'CNYA' ),
                        ( 30, 'CNYB', 'CNYB' );

                INSERT  INTO #sCommListDtl
                        ( wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wDnAgentCodeIn ,
                          wRollTypeCode ,
                          wTableType ,
                          wPlayType ,
                          wChipCode ,
                          wCurr ,
                          wCustType ,
                          wCurrCodeLocal ,
                          wFxRateCurrToLocal ,
                          wFxRateDivideCurrToLocal ,
                          wCommRate ,
                          wDrinkRate ,
                          wRollingOrg ,
                          wCommOrg ,
                          wDrinkShareOrg ,
                          wDrinkNonShareOrg ,
                          wRolling ,
                          wComm ,
                          wDrinkShare ,
                          wDrinkNonShare ,
                          wDrinkGrp ,
                          wIsBonus ,
                          wBonusType ,
                          wCondition ,
                          wRollTranNo ,
                          wSettleCurrCode ,
                          wFxRateCurrToHKD ,
                          wFxRateDivideCurrToHKD ,
                          wFxRateLocalToHKD_Exp ,
                          wCommDeductPriority ,
                          wIsLocalCapital ,
                          wShowType ,
                          wIsTelbRolling ,
                          wIsSCGunner ,
                          wPointSettleType
		                )
                        SELECT  etts.wCompNo ,
                                etts.wCageCodeIn ,
                                ett.wAgentCodeIn ,
                                ett.wAgentCodeIn ,
                                etts.wRollTypeCode ,
                                '' ,
                                'TEL' ,
                                sccel.wFinalChipCode ,
                                etts.wSettleCurrCode ,
                                '' ,
                                '' ,
                                CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                     ELSE cu.wFxRate
                                END ,
                                CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                     ELSE cu.wFxRateDivide
                                END ,
                                etts.wCommRate ,
                                etts.wDrinkRate ,
                                etts.wRollingAmt ,
                                etts.wSettleCommission ,
                                0 ,
                                0 ,
                                ( etts.wRollingAmt * ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                            ELSE cu.wFxRate
                                                       END ) / ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                      ELSE cu.wFxRateDivide
                                                                 END ) ) ,
                                ( etts.wSettleCommission * ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                                                                  ELSE cu.wFxRate
                                                             END ) / ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                                                                            ELSE cu.wFxRateDivide
                                                                       END ) ) ,
                                0 ,
                                0 ,
                                slcl.wDrinkGrp ,
                                'N' ,
                                '' ,
                                '' ,
                                '' ,
                                NULL ,
                                NULL ,
                                NULL ,
                                NULL ,
                                1 ,
                                '' ,
                                'BE' ,
                                'Y' ,
                                'Y' ,
                                ''
                        FROM    dbo.eTelebetTranSettle etts
                                INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = etts.wSessionID
                                INNER JOIN dbo.mCompany slcl ON etts.wCompNo = slcl.wCompNo
                                LEFT JOIN @sChipCodeExchangeList sccel ON sccel.wChipCode = ett.wChipCode
                                                                          AND sccel.wCompNo = etts.wCompNo
                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = etts.wCompNo
                                LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                           AND cu.wCurr = etts.wSettleCurrCode
                                                           AND cu.wToCurr = ccc.wCurrCode
                        WHERE   etts.wSettleInstantTranNo = ''
                                AND etts.wYearMth = @pYearMth
                                AND ( ett.wAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                                AND etts.wSettleCommission <> 0;

		--SELECT * FROM #sCommListDtl GOTO SPReturn;

		---------------------------------------------------------------------------------
		-- Find Settle List which is settle at HKD
		---------------------------------------------------------------------------------
                DECLARE @sDeductRatio NUMERIC(18, 4) = 1;
		;
                WITH    cteAgentList
                          AS ( SELECT DISTINCT
                                        wAgentCodeIn ,
                                        wLocationGrp
                               FROM     #sCommListDtl scld
                                        INNER JOIN #sLocCompList lc ON scld.wCompNo = lc.wCompNo
                                                                       AND lc.wCageCodeIn = scld.wCageCodeIn
                               UNION ALL
                               SELECT DISTINCT
                                        wAgentCodeIn ,
                                        wLocationGrp
                               FROM     #sBFDrinkList
                               UNION ALL
                               SELECT DISTINCT
                                        wAgentCodeIn ,
                                        wLocationGrp
                               FROM     #sExpSummaryList
                               WHERE    wType IN ( 'CUR_EXP', 'BF_EXP', 'BPOINT_EXP' )
                             )
                    INSERT  INTO #sAgentSettleAtMacauList
                            SELECT  c.wLocationGrp ,
                                    c.wAgentCodeIn ,
                                    v.wSettleCurrCode
                            FROM    ( SELECT DISTINCT
                                                wAgentCodeIn ,
                                                wLocationGrp
                                      FROM      cteAgentList
                                    ) c
                                    INNER JOIN ( SELECT wLocationGrp ,
                                                        v.wAgentCodeIn ,
                                                        v.wSettleCurrCode
                                                 FROM   eSettleItemSet v
                                                        INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNo
                                                                                       AND lc.wLocationGrp IN ( 'aust01', 'kor01' )
                                                 WHERE  v.wEffectYearMth <= @pYearMth
                                                        AND ( v.wExpireYearMth = ''
                                                              OR v.wExpireYearMth >= @pYearMth
                                                            )
                                                        AND v.wType = 'I'
                                                        AND ISNULL(wSettleCurrCode, '') = 'HKD'
                                               ) v ON v.wAgentCodeIn = c.wAgentCodeIn
                                                      AND v.wLocationGrp = c.wLocationGrp
                            GROUP BY c.wAgentCodeIn ,
                                    v.wSettleCurrCode ,
                                    c.wLocationGrp
		--- Add Upper which have no transaction
		/*
		Insert into #sAgentSettleAtMacauList
			Select v.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
				From 
					(Select wLvlAgentCodeIn as wAgentCodeIn,wLocationGrp From mAgentLevel v
							inner Join #sAgentSettleAtMacauList sh on sh.wAgentCodeIn = v.wAgentCodeIn
						Where v.wAgentCodeIn != v.wLvlAgentCodeIn 
								--AND v.wLvlAgentCodeIn Not In (Select wAgentCodeIn From #sAgentSettleAtMacauList)
						Group by v.wLvlAgentCodeIn,wLocationGrp) c
					inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode,lc.wLocationGrp From eSettleItemSet v 
						INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNoMain AND lc.wLocationGrp !='mac01'
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
								And v.wType = 'I' And v.wRollTypeCode = 'C'
								And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
				Group by c.wAgentCodeIn, v.wSettleCurrCode,v.wLocationGrp	
		*/
		--------

		;
                WITH    cte
                          AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY wLocationGrp, wAgentCodeIn, wSettleCurrCode ORDER BY ( SELECT  0
                                                                                                                              ) ) RN
                               FROM     #sAgentSettleAtMacauList
                             )
                    DELETE  FROM cte
                    WHERE   RN > 1;

		-- Level 1 AgentCodeIn
                INSERT  INTO #sAgentSettleAtMacauList
                        SELECT  wLocationGrp ,
                                wAgentCodeIn ,
                                'HKD'
                        FROM    mAgent ma
                                CROSS JOIN ( SELECT wLocationGrp
                                             FROM   #sLocCompList
                                             WHERE  wLocationGrp != 'mac01'
                                             GROUP BY wLocationGrp
                                           ) ctea
                        WHERE   wAgentLevel = 1
                                AND wType = 'AGENT';
		--------
		-- CompanyCodeIn
                INSERT  INTO #sAgentSettleAtMacauList
                        SELECT  wLocationGrp ,
                                @sCompanyCodeIn ,
                                'HKD'
                        FROM    ( SELECT    wLocationGrp
                                  FROM      #sLocCompList
                                  WHERE     wLocationGrp != 'mac01'
                                  GROUP BY  wLocationGrp
                                ) ctea;
	
	--Select * from #sAgentSettleAtMacauList;
	--Select * from #sBFDrinkList ;goto spreturn;
	
	--select getdate(), 10
	--SELECT * FROM #sAgentSettleAtMacauList goto spreturn;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-02f';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		---------------------------------------------
		-- Update HKD Settle's FxRate
		---------------------------------------------
		-- Set wFxRateLocaltoHKD_Exp
                UPDATE  cd
                SET     wFxRateLocalToHKD_Exp = ISNULL(cuExp.wFxRateDaily, 1) / ISNULL(cuExp.wFxRateDivideDaily, 1)
                FROM    #sCommListDtl cd
                        LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal
                                                      AND cuExp.wToCurr = 'HKD';

		-- ** 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
                UPDATE  cd
                SET     wSettleCurrCode = 'HKD' ,
                        wFxRateCurrToHKD = ( CASE WHEN wIsLocalCapital = 'Y' THEN ISNULL(cu.wFxRateDaily, 1)
                                                  ELSE ISNULL(cu.wFxRate, 1)
                                             END ) ,
                        wFxRateDivideCurrToHKD = ( CASE WHEN wIsLocalCapital = 'Y' THEN ISNULL(cu.wFxRateDivideDaily, 1)
                                                        ELSE ISNULL(cu.wFxRateDivide, 1)
                                                   END ) ,
                        wFxRateLocalToHKD_Exp = ISNULL(cuExp.wFxRateDaily, 1) / ISNULL(cuExp.wFxRateDivideDaily, 1)
                FROM    #sCommListDtl cd
                        LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo
                                                      AND lc.wCageCodeIn = cd.wCageCodeIn
                        INNER JOIN #sAgentSettleAtMacauList s ON s.wAgentCodeIn = cd.wAgentCodeIn
                                                                 AND lc.wLocationGrp = s.wLocationGrp
                        LEFT JOIN #sCurrList cu ON cu.wTableType = cd.wTableType
                                                   AND cu.wCurr = cd.wCurr
                                                   AND cu.wToCurr = 'HKD'
                        LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal
                                                      AND cuExp.wToCurr = 'HKD';

		-- Update wFxRateCurrToHKD using currenct Location FxRate if upper settle Currency is HKD but downline settle currency is local currency (for oversea)
		-- ** 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
		-- Problem: if not Local Cash, but settle CurrCode is not hkd, (use suncity rate [RMB to PHP], if upper is hkd and downline is settle at php, then to settle curr use 當日 rate ??)
                UPDATE  cd
                SET     wCommDeductPriority = 3 ,
                        wFxRateCurrToHKD = ISNULL(cug.wGlobalPointFxRate, 1) ,
                        wFxRateDivideCurrToHKD = 1
                FROM    #sCommListDtl cd
                        LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo
                                                      AND lc.wCageCodeIn = cd.wCageCodeIn
                        LEFT JOIN #sAgentSettleAtMacauList s ON s.wAgentCodeIn = cd.wDnAgentCodeIn
                                                                AND lc.wLocationGrp = s.wLocationGrp
                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
                        LEFT JOIN #sCurrList cug ON cug.wCurr = ccc.wCurrCode
                                                    AND cug.wToCurr = cd.wSettleCurrCode
                WHERE   cd.wSettleCurrCode = 'HKD'
                        AND s.wAgentCodeIn IS NULL;

		------------------------------------------------------
		-- All Currency != LocationCurr need to deduct first (and not dailyrate commission)
		-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)
                UPDATE  cd
                SET     wCommDeductPriority = 2
                FROM    #sCommListDtl cd
                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
                WHERE   cd.wCurr = ccc.wCurrCode
                        AND wCommDeductPriority != 3;
		--SELECT @sMissCurrFxRate, '1'
		--SELECT * FROM #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0 return;
	
		-- Check if any Currcode fxrate Missing
		--For Testing THOMAS TOTOTOT
                UPDATE  #sCommListDtl
                SET     wFxRateCurrToLocal = 1 ,
                        wFxRateDivideCurrToLocal = 1
                WHERE   wFxRateCurrToLocal = 0
                        OR wFxRateDivideCurrToLocal = 0;
		---

                SET @sMissCurrFxRate = ISNULL(( SELECT TOP 1
                                                        wCurr
                                                FROM    #sCommListDtl
                                                WHERE   wFxRateCurrToLocal = 0
                                                        OR wFxRateDivideCurrToLocal = 0
                                              ), '');
		--SELECT @sMissCurrFxRate RETURN
		--SET @sMissCurrFxRate = ''
                IF @sMissCurrFxRate != ''
                    BEGIN
                        SET @pRtnCode = 1;
                        SET @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate + ' TO ' + @sLocationCurrCode;
			--RAISERROR (@pErrMessage, 11, 1)
			--GOTO SPReturn;
                    END;
	
                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'P-03c';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

	--select 1,* from #sCommListDtl order by wAgentCodeIn; goto spreturn;
	-- select c.wDnAgentCodeIn, m.wAgentCode, m.wCName  from @CommListDtl c Left Join mAgent m on m.wAgentCodeIn=c.wDnAgentCodeIn
	--		Where c.wAgentCodeIn is null Group by c.wDnAgentCodeIn, m.wAgentCode, m.wCName
	-- return;
	/********************/

	SELECT * FROM     #sCommListDtl r

		-- Commission List
                INSERT  INTO #sCommList
                        SELECT  r.wCompNo ,
                                MIN(r.wCageCodeIn) ,
                                r.wAgentCodeIn ,
                                r.wRollTypeCode ,
                                r.wTableType ,
                                r.wPlayType ,
                                r.wChipCode ,
                                r.wCurr ,
                                r.wCustType ,
                                r.wCurrCodeLocal ,
                                r.wFxRateCurrToLocal ,
                                r.wFxRateDivideCurrToLocal ,
                                SUM(( CASE WHEN r.wBonusType != 'BONUS' THEN r.wRollingOrg
                                           ELSE 0
                                      END )) AS wRollingOrg ,
                                SUM(r.wCommOrg) AS wCommOrg ,
                                SUM(r.wDrinkShareOrg) AS wDrinkShareOrg ,
                                SUM(r.wDrinkNonShareOrg) AS wDrinkNonShareOrg ,
                                SUM(( CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling
                                           ELSE 0
                                      END )) AS wRolling ,
                                ROUND(SUM(r.wComm), 4) AS wComm ,
                                ROUND(SUM(r.wDrinkShare), 4) AS wDrinkShare ,
                                ROUND(SUM(r.wDrinkNonShare), 4) AS wDrinkNonShare ,
                                0 AS wCommExpSettle ,
                                0 AS wCommBFExpSettle ,
                                0 AS wCommPenaltySettle ,
                                0 AS wCommExternalExpSettle ,
                                0 AS wDrinkShareSettle ,
                                0 AS wDrinkNonShareSettle ,
                                0 AS wDrinkShare_NegativeRemain ,
                                0 AS wDrinkNonShare_NegativeRemain ,
                                0 AS wDrinkShare_NegativeRemain_Final ,
                                0 AS wDrinkNonShare_NegativeRemain_Final ,
                                0 AS wDrinkToCash ,
                                0 AS wDrinkToCashSettle ,
                                0 AS wDrinkToCashRate ,
                                '' AS wDrinkShareExpirePeriod ,
                                '' AS wDrinkNonShareExpirePeriod ,
                                r.wDrinkGrp ,
                                '' AS wAllowToDeductCardExp ,
                                r.wSettleCurrCode ,
                                r.wFxRateCurrToHKD ,
                                r.wFxRateDivideCurrToHKD ,
                                r.wFxRateLocalToHKD_Exp ,
                                r.wShowType ,
                                r.wCommDeductPriority ,
                                NULL AS wDrinkDeductPriority ,
                                lc.wLocationGrp ,
                                'M' ,
                                r.wIsTelbRolling ,
                                r.wIsSCGunner ,
                                r.wPointSettleType
                        FROM    #sCommListDtl r
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = r.wCompNo
                                                               AND lc.wCageCodeIn = r.wCageCodeIn
			--INNER JOIN dbo.mCompany mc ON r.wCompNo  = mc.wCompNo
                        WHERE   r.wAgentCodeIn IS NOT NULL
                        GROUP BY --r.wCageCodeIn, r.wIsLocalCapital, 
                                r.wCompNo ,
                                r.wDrinkGrp ,
                                r.wAgentCodeIn ,
                                r.wRollTypeCode ,
                                r.wTableType ,
                                r.wPlayType ,
                                r.wChipCode ,
                                r.wCurr ,
                                r.wCustType ,
                                r.wCurrCodeLocal ,
                                r.wFxRateCurrToLocal ,
                                r.wFxRateDivideCurrToLocal ,
                                r.wSettleCurrCode ,
                                r.wFxRateCurrToHKD ,
                                r.wFxRateDivideCurrToHKD ,
                                r.wFxRateLocalToHKD_Exp ,
                                wShowType ,
                                wCommDeductPriority ,
                                lc.wLocationGrp ,
                                r.wIsTelbRolling ,
                                r.wIsSCGunner ,
                                r.wPointSettleType
                        ORDER BY r.wCompNo ,
                                r.wDrinkGrp ,
                                r.wAgentCodeIn ,
                                MAX(r.wRID); --, r.wCageCodeIn

		--------------------------------------------------------------------------------------
		-- 負積分 (From #sCommList)
                INSERT  INTO #sExpSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Exp ,
                          wExpShare_Org ,
                          wExpNonShare_Org ,
                          wExpShare ,
                          wExpNonShare ,
                          wExpShareSettle ,
                          wExpNonShareSettle ,
                          wExpGroup ,
                          wSettleRID ,
                          wDrinkGrp ,
                          wExpTypeDeductPriority ,
                          wLocationGrp
                        )
                        SELECT  1 ,
                                'NEGPOINT_EXP' ,
                                e.wRID ,
                                e.wCompNo ,
                                e.wCageCodeIn ,
                                e.wAgentCodeIn ,
                                e.wCurrCodeLocal ,
                                e.wFxRateLocalToHKD_Exp ,
                                ( e.wDrinkShareOrg ) * -1 AS wExpShare_Org ,
                                ( e.wDrinkNonShare - ISNULL(e.wDrinkNonShareSettle, 0) ) * -1 AS wExpNonShare_Org ,
                                ( e.wDrinkShare - ISNULL(e.wDrinkShareSettle, 0) ) * -1 AS wExpShare ,
                                ( e.wDrinkNonShare - ISNULL(e.wDrinkNonShareSettle, 0) ) * -1 AS wExpNonShare ,
                                0 AS wExpShareSettle ,
                                0 AS wExpNonShareSettle ,
                                '' AS wExpGroup ,
                                0 AS wSettleRID ,
                                e.wDrinkGrp AS wDrinkGrp ,
                                NULL AS wExpTypeDeductPriority ,
                                lc.wLocationGrp
                        FROM    #sCommList e
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
                                                               AND lc.wCageCodeIn = e.wCageCodeIn
                        WHERE   ( e.wDrinkShare + e.wDrinkNonShare - e.wDrinkShareSettle - e.wDrinkNonShareSettle ) < 0

		--------------------------------------------------------------------------------------
		-- B分消費 (From eBPlayTranSettle)
		;
                WITH    ctcBPointExpList
                          AS ( SELECT   ebpts.wCompNo ,
                                        ertd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpts.wSettleCurrCode ,
                                        SUM(ebpts.wSettleDrink) AS wSettleDrink
                               FROM     dbo.eBPlayTranSettle ebpts
                                        INNER JOIN dbo.eRollTranDtl ertd ON ertd.RowID = ebpts.wRollTranDtlRID
                               WHERE    ebpts.wType = 'POINTPAY'
                                        AND ebpts.wRollTranYearMth = @pYearMth
                                        AND ( @pAgentCodeIn = ''
                                              OR ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                            )
                                        AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                                        AND ebpts.wSettleDrink <> 0
                               GROUP BY ebpts.wCompNo ,
                                        ertd.wCageCodeIn ,
                                        ebpts.wBPlayAgentCodeIn ,
                                        ebpts.wSettleCurrCode
                             )
                    INSERT  INTO #sExpSummaryList
                            ( wPriority ,
                              wType ,
                              wRecordRID ,
                              wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wAgentCode ,
                              wCurrCode ,
                              wFxRateLocalToHKD_Exp ,
                              wExpShare_Org ,
                              wExpNonShare_Org ,
                              wExpShare ,
                              wExpNonShare ,
                              wExpShareSettle ,
                              wExpNonShareSettle ,
                              wExpShareRemain ,
                              wExpNonShareRemain ,
                              wExpShareRemain_Final ,
                              wExpNonShareRemain_Final ,
                              wDrinkGrp ,
                              wExpGroup ,
                              wSubCard ,
                              wFreeExp ,
                              wFxRateRMB ,
                              wFxRateHKD ,
                              wSettleCurrCode ,
                              wExpTypeDeductPriority ,
                              wLocationGrp
                            )
                            SELECT  4 ,
                                    'BPOINT_EXP' ,
                                    0 ,
                                    ebpts.wCompNo ,
                                    ebpts.wCageCodeIn ,
                                    ebpts.wBPlayAgentCodeIn ,
                                    a.wAgentCode ,
                                    ebpts.wSettleCurrCode ,
                                    ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) AS wFxRateLocalToHKD_Exp ,
                                    ROUND(( CASE WHEN lc.wDrinkGrp = 0 THEN ISNULL(ebpts.wSettleDrink, 0)
                                                 ELSE 0
                                            END ), 2) AS wExpShare_Org ,
                                    ROUND(( CASE WHEN lc.wDrinkGrp = 1 THEN ISNULL(ebpts.wSettleDrink, 0)
                                                 ELSE 0
                                            END ), 2) AS wExpNonShare_Org ,
                                    ROUND(( CASE WHEN lc.wDrinkGrp = 0 THEN ISNULL(ebpts.wSettleDrink, 0)
                                                 ELSE 0
                                            END ), 2) AS wExpShare ,
                                    ROUND(( CASE WHEN lc.wDrinkGrp = 1 THEN ISNULL(ebpts.wSettleDrink, 0)
                                                 ELSE 0
                                            END ), 2) AS wExpNonShare ,
                                    0 AS wExpShareSettle ,
                                    0 AS wExpNonShareSettle ,
                                    0 AS wExpShareRemain ,
                                    0 AS wExpNonShareRemain ,
                                    0 AS wExpShareRemain_Final ,
                                    0 AS wExpNonShareRemain_Final ,
                                    lc.wDrinkGrp ,
                                    '' AS wExpGroup ,
                                    'N' AS wSubCard ,
                                    'N' AS wFreeExp ,
                                    1 ,
                                    1 ,
                                    NULL AS wSettleCurrCode ,
                                    NULL AS wExpTypeDeductPriority ,
                                    lc.wLocationGrp
                            FROM    ctcBPointExpList ebpts
                                    INNER JOIN #sLocCompList lc ON lc.wCompNo = ebpts.wCompNo
                                                                   AND lc.wCageCodeIn = ebpts.wCageCodeIn
                                    INNER JOIN mAgent a ON a.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
                                    INNER JOIN #sCurrList cl ON ebpts.wSettleCurrCode = cl.wCurr
                                                                AND wToCurr = 'HKD';

	--SELECT * from #sCommListDtl;
	--select * from #sCommList where wDrinkShare <0 or wDrinkNonShare<0 order by wAgentCodeIn
	--SELECT * from #sCommList;goto spreturn;	
	/********************/
	--SELECT * FROM #sCommListDtl RETURN

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-01-Start';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;

		--------------------------------------------------------------------------------------
		/***************************************************
		step 01  -> 積分表	-Get All Points (贈送積分, Free Expense, 前累積分, 當月積分)
							-Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
					** 扣積分Priority: 贈送積分> 過期積分 (前累+本月) > Free Expense> 前累積分> 當月積分> Global 馬尼拉,澳門積分
					** 扣消費Priority: 負積分> 累欠費(前欠消費+本月消費) > 累欠卡消費(前欠卡消費+本月卡消費)
					** 贈送積分 & Global (馬尼拉,澳門)積分互扣1:1, 其他地方8拆使用
					** 贈送積分(澳門), 月息積分(澳門), 澳洲積分, 韓國積分(其實韓國係無積分)=> 無折現
		****************************************************/
		-- Get 贈送積分 (暫時只有澳門有)
                INSERT  INTO #sPointSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Point_OrgTran ,
                          wYearMth ,
                          wExpirePeriod ,
                          wDrinkMix_Org ,
                          wDrinkShare_Org ,
                          wDrinkNonShare_Org ,
                          wDrinkMix ,
                          wDrinkShare ,
                          wDrinkNonShare ,
                          wDrinkMixSettle ,
                          wDrinkShareSettle ,
                          wDrinkNonShareSettle ,
                          wDrinkShareToCash ,
                          wDrinkNonShareToCash ,
                          wDrinkToCashRate ,
                          wDrinkGrp ,
                          wIsDrinkToCash ,
                          wSettleRID ,
                          wAllowToDeductCardExp ,
                          wDrinkCurr ,
                          wLocationGrp
                        )
                        SELECT  1 AS wPriority ,
                                'BONUS_POINT' ,
                                bp.RowID AS wRecordRID ,
                                bp.wCompNo AS wCompNo ,
                                '' ,
                                bp.wAgentCodeIn ,
                                lc.wCurrCode AS wCurrCode ,
                                NULL AS wFxRateLocalToHKD_Point_OrgTran ,
                                bp.wYearMth ,
                                @sYear + @sMonth AS wExpirePeriod ,
                                bp.wPoints AS wDrinkMix_Org ,
                                0 AS wDrinkShare_Org ,
                                0 AS wDrinkNonShare_Org ,
                                bp.wPoints AS wDrinkMix ,
                                0 AS wDrinkShare ,
                                0 AS wDrinkNonShare ,
                                0 AS wDrinkMixSettle ,
                                0 AS wDrinkShareSettle ,
                                0 AS wDrinkNonShareSettle ,
                                0 AS wDrinkShareToCash ,
                                0 AS wDrinkNonShareToCash ,
                                0 AS wDrinkToCashRate ,
                                NULL AS wDrinkGrp ,
                                'N' AS wIsDrinkToCash ,
                                0 AS wSettleRID ,
                                '' AS wAllowToDeductCardExp ,
                                lc.wCurrCode AS wDrinkCurr ,
                                ( CASE WHEN wLocationGrp = 'philip01' THEN 'philip02'
                                       ELSE wLocationGrp
                                  END )
                        FROM    eBonusPoints bp
                                INNER JOIN ( SELECT *
                                             FROM   mCompany
                                             WHERE  ( CASE WHEN wLocationGrp = 'philip01' THEN 'philip02'
                                                           ELSE wLocationGrp
                                                      END ) IN ( SELECT wLocationGrp
                                                                 FROM   #sLocationGrpPriorityList
                                                                 WHERE  wHaveBonusPoint = 'Y' )
                                           ) lc ON lc.wCompNo = bp.wCompNo
                                INNER JOIN mAgent a ON a.wAgentCodeIn = bp.wAgentCodeIn
                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = bp.wCompNo
                                LEFT JOIN #sCurrList cu ON cu.wCurr = lc.wCurrCode
                                                           AND cu.wToCurr = 'HKD'
                        WHERE   bp.wYearMth >= @sYear + @sMonth
                                AND ( @pAgentCodeIn = ''
                                      OR bp.wAgentCodeIn = @pAgentCodeIn
                                    );
			
		-- Get Free Expense (Get from #sExpSummaryList)
                INSERT  INTO #sPointSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Point_OrgTran ,
                          wYearMth ,
                          wExpirePeriod ,
                          wDrinkMix_Org ,
                          wDrinkShare_Org ,
                          wDrinkNonShare_Org ,
                          wDrinkMix ,
                          wDrinkShare ,
                          wDrinkNonShare ,
                          wDrinkMixSettle ,
                          wDrinkShareSettle ,
                          wDrinkNonShareSettle ,
                          wDrinkShareToCash ,
                          wDrinkNonShareToCash ,
                          wDrinkToCashRate ,
                          wDrinkGrp ,
                          wIsDrinkToCash ,
                          wSettleRID ,
                          wAllowToDeductCardExp ,
                          wDrinkCurr ,
                          wLocationGrp
                        )
                        SELECT  2 AS wPriority ,
                                'FREE_POINT' ,
                                e.wRID AS wRecordRID ,
                                e.wCompNo AS wCompNo ,
                                e.wCageCodeIn AS wCageCodeIn ,
                                e.wAgentCodeIn ,
                                lc.wCurr AS wCurrCode ,
                                ISNULL(wFxRateHKD, 1) AS wFxRateLocalToHKD_Point_OrgTran ,
                                NULL AS wYearMth ,
                                NULL AS wExpirePeriod ,
                                0 AS wDrinkMix_Org ,
                                wExpShare_Org * -1 AS wDrinkShare_Org ,
                                wExpNonShare_Org * -1 AS wDrinkNonShare_Org ,
                                0 AS wDrinkMix ,
                                wExpShare * -1 AS wDrinkShare ,
                                wExpNonShare * -1 AS wDrinkNonShare ,
                                0 AS wDrinkMixSettle ,
                                0 AS wDrinkShareSettle ,
                                0 AS wDrinkNonShareSettle ,
                                0 AS wDrinkShareToCash ,
                                0 AS wDrinkNonShareToCash ,
                                0 AS wDrinkToCashRate ,
                                lc.wDrinkGrp AS wDrinkGrp ,
                                'N' AS wIsDrinkToCash ,
                                0 AS wSettleRID ,
                                '' AS wAllowToDeductCardExp ,
                                lc.wCurr AS wDrinkCurr ,
                                e.wLocationGrp
                        FROM    #sExpSummaryList e
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
                                                               AND lc.wCageCodeIn = e.wCageCodeIn
                                INNER JOIN mAgent a ON a.wAgentCodeIn = e.wAgentCodeIn
                                LEFT JOIN #sCurrList cu ON cu.wCurr = lc.wCurr
                                                           AND cu.wToCurr = 'HKD'
                        WHERE   e.wType = 'CUR_EXP'
                                AND e.wFreeExp = 'Y';

		-- 前累積分 or 月息積分 (Get From #sBFDrinkList, MTHINT_POINT or BF_TELB_POINT or BF_POINT)
                INSERT  INTO #sPointSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Point_OrgTran ,
                          wYearMth ,
                          wExpirePeriod ,
                          wDrinkMix_Org ,
                          wDrinkShare_Org ,
                          wDrinkNonShare_Org ,
                          wDrinkMix ,
                          wDrinkShare ,
                          wDrinkNonShare ,
                          wDrinkMixSettle ,
                          wDrinkShareSettle ,
                          wDrinkNonShareSettle ,
                          wDrinkShareToCash ,
                          wDrinkNonShareToCash ,
                          wDrinkToCashRate ,
                          wDrinkGrp ,
                          wIsDrinkToCash ,
                          wSettleRID ,
                          wAllowToDeductCardExp ,
                          wDrinkCurr ,
                          wLocationGrp
                        )
                        SELECT (CASE WHEN b.wType='BF_TELB_POINT' THEN 3 
									 WHEN b.wType='MTHINT_POINT' THEN 4 
									 WHEN b.wType='BF_WYNN_POINT' THEN 7 
									 WHEN b.wType='BF_WYNN_NONSHARE_PT' THEN 7
									 ELSE 6 
								END) AS wPriority ,
                                b.wType AS wType ,
                                b.wRID ,
                                b.wCompNo AS wCompNo ,
                                b.wCageCodeIn AS wCageCodeIn ,
                                b.wAgentCodeIn ,
                                b.wCurrCode ,
                                b.wFxRate AS wFxRateLocalToHKD_Point_OrgTran ,
                                b.wYearMth ,
                                b.wExpirePeriod ,
                                0 AS wDrinkMix_Org ,
                                b.wBFDrinkShare_Org AS wDrinkShare_Org ,
                                b.wBFDrinkNonShare_Org AS wDrinkNonShare_Org ,
                                0 AS wDrinkMix ,
                                b.wBFDrinkShare AS wDrinkShare ,
                                b.wBFDrinkNonShare AS wDrinkNonShare ,
                                0 AS wDrinkMixSettle ,
                                0 AS wDrinkShareSettle ,
                                0 AS wDrinkNonShareSettle ,
                                0 AS wDrinkShareToCash ,
                                0 AS wDrinkNonShareToCash ,
                                0 AS wDrinkToCashRate ,
                                b.wDrinkGrp ,
                                'Y' AS wIsDrinkToCash ,
                                0 AS wSettleRID ,
                                '' AS wAllowToDeductCardExp ,
                                b.wDrinkCurr AS wDrinkCurr ,
                                b.wLocationGrp
                        FROM    #sBFDrinkList b
                                LEFT JOIN #sCurrList cu ON cu.wCurr = b.wCurrCode
                                                           AND cu.wToCurr = 'HKD';

					SELECT * FROM #sCommList scl


						SELECT  ( CASE WHEN b.wIsTelbRolling = 'Y' THEN 5
                                       ELSE 8
                                  END ) AS wPriority ,
                                (CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') 
									  THEN (CASE WHEN b.wIsTelbRolling = 'Y' THEN 'CUR_TELB_POINT' ELSE 'CURRENT_POINT' END) 
									  ELSE 'CUR_WYNN_NONSHARE_PT'
								 END) ,
                                b.wRID ,
                                b.wCompNo ,
                                b.wCageCodeIn ,
                                b.wAgentCodeIn ,
                                b.wCurr ,
                                b.wFxRateCurrToHKD AS wFxRateLocalToHKD_Point_OrgTran ,
                                @pYearMth AS wYearMth ,
                                ( CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN wDrinkShareExpirePeriod
                                       ELSE wDrinkNonShareExpirePeriod
                                  END ) AS wExpirePeriod ,
                                0 AS wDrinkMix_Org ,
                                b.wDrinkShareOrg AS wDrinkShare_Org ,
                                b.wDrinkNonShareOrg AS wDrinkNonShare_Org ,
                                0 AS wDrinkMix ,
                                b.wDrinkShareOrg AS wDrinkShare ,
                                b.wDrinkNonShareOrg AS wDrinkNonShare ,
                                0 AS wDrinkMixSettle ,
                                b.wDrinkShareSettle ,
                                b.wDrinkNonShareSettle ,
                                ( CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN wDrinkToCash
                                       ELSE 0
                                  END ) AS wDrinkShareToCash ,
                                ( CASE WHEN (b.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN') THEN wDrinkToCash
                                       ELSE 0
                                  END ) AS wDrinkNonShareToCash ,
                                0 AS wDrinkToCashRate ,
                                b.wDrinkGrp ,
                                'Y' AS wIsDrinkToCash ,
                                NULL AS wSettleRID ,
                                b.wAllowToDeductCardExp ,
                                b.wCurrCodeLocal ,
                                wLocationGrp
                        FROM    #sCommList b
						LEFT JOIN #sMthEndSettleAccountType smesat
							ON smesat.wAgentCodeIn = b.wAgentCodeIn		
                        WHERE   ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle, 0, 1) > 0;			

		-- 當月積分 (CURRENT_POINT, CUR_TELB_POINT, CUR_WYNN_NONSHARE_PT)
                INSERT  INTO #sPointSummaryList
                        ( wPriority ,
                          wType ,
                          wRecordRID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wAgentCodeIn ,
                          wCurrCode ,
                          wFxRateLocalToHKD_Point_OrgTran ,
                          wYearMth ,
                          wExpirePeriod ,
                          wDrinkMix_Org ,
                          wDrinkShare_Org ,
                          wDrinkNonShare_Org ,
                          wDrinkMix ,
                          wDrinkShare ,
                          wDrinkNonShare ,
                          wDrinkMixSettle ,
                          wDrinkShareSettle ,
                          wDrinkNonShareSettle ,
                          wDrinkShareToCash ,
                          wDrinkNonShareToCash ,
                          wDrinkToCashRate ,
                          wDrinkGrp ,
                          wIsDrinkToCash ,
                          wSettleRID ,
                          wAllowToDeductCardExp ,
                          wDrinkCurr ,
                          wLocationGrp
                        )
                        SELECT  ( CASE WHEN b.wIsTelbRolling = 'Y' THEN 5
                                       ELSE 8
                                  END ) AS wPriority ,
                                (CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') 
									  THEN (CASE WHEN b.wIsTelbRolling = 'Y' THEN 'CUR_TELB_POINT' ELSE 'CURRENT_POINT' END) 
									  ELSE 'CUR_WYNN_NONSHARE_PT'
								 END) ,
                                b.wRID ,
                                b.wCompNo ,
                                b.wCageCodeIn ,
                                b.wAgentCodeIn ,
                                b.wCurr ,
                                b.wFxRateCurrToHKD AS wFxRateLocalToHKD_Point_OrgTran ,
                                @pYearMth AS wYearMth ,
                                ( CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN wDrinkShareExpirePeriod
                                       ELSE wDrinkNonShareExpirePeriod
                                  END ) AS wExpirePeriod ,
                                0 AS wDrinkMix_Org ,
                                b.wDrinkShareOrg AS wDrinkShare_Org ,
                                b.wDrinkNonShareOrg AS wDrinkNonShare_Org ,
                                0 AS wDrinkMix ,
                                b.wDrinkShareOrg AS wDrinkShare ,
                                b.wDrinkNonShareOrg AS wDrinkNonShare ,
                                0 AS wDrinkMixSettle ,
                                b.wDrinkShareSettle ,
                                b.wDrinkNonShareSettle ,
                                ( CASE WHEN (b.wDrinkGrp = 0 OR smesat.wPointType = 'NORMAL') THEN wDrinkToCash
                                       ELSE 0
                                  END ) AS wDrinkShareToCash ,
                                ( CASE WHEN (b.wDrinkGrp = 1 AND smesat.wPointType = 'WYNN') THEN wDrinkToCash
                                       ELSE 0
                                  END ) AS wDrinkNonShareToCash ,
                                0 AS wDrinkToCashRate ,
                                b.wDrinkGrp ,
                                'Y' AS wIsDrinkToCash ,
                                NULL AS wSettleRID ,
                                b.wAllowToDeductCardExp ,
                                b.wCurrCodeLocal ,
                                wLocationGrp
                        FROM    #sCommList b
						LEFT JOIN #sMthEndSettleAccountType smesat
							ON smesat.wAgentCodeIn = b.wAgentCodeIn		
                        WHERE   ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle, 0, 1) > 0;			

		-- Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
                UPDATE  p
                SET     wIsDrinkToCash = 'N'
                FROM    #sPointSummaryList p
				WHERE (p.wType IN ('MTHINT_POINT', 'BF_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT'))

		-- Set Local Curr to HKD Rate
                UPDATE  p
                SET     wFxRateLocalToHKD_Point = ISNULL(cu.wFxRateDaily, 1) / ISNULL(cu.wFxRateDivideDaily, 1) ,
                        wFxRateLocalToHKD_Point_OrgTran = ( CASE WHEN p.wType = 'BONUS_POINT' THEN ISNULL(cu.wFxRateDaily, 1) / ISNULL(cu.wFxRateDivideDaily, 1)
                                                                 ELSE wFxRateLocalToHKD_Point_OrgTran
                                                            END )
                FROM    #sPointSummaryList p
                        LEFT JOIN #sCurrList cu ON cu.wCurr = p.wCurrCode
                                                   AND cu.wToCurr = 'HKD';

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-01-END';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
	/*	
		Select * from #sExpSummaryList order by wagentcodein, wtype; 
		Select * from #sPointSummaryList order by wagentcodein, wtype; goto spreturn;
	*/
	/********************/	
	--select getdate(), 11;

		--------------------------------------------------------------------------------------
		/***************************************************
		step 02  -> Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
					Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
					Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
		****************************************************/
		---------------------------------------------------------------------------------
		-- Add Record which have (BF Drink, Current Exp, B Point Exp, Bonus Points) but no Rolling
                INSERT  INTO #sCommList
                        SELECT  b.wCompNo ,
                                b.wCageCodeIn ,
                                b.wAgentCodeIn ,
                                'C' AS wRollTypeCode ,
                                '' AS wTableType ,
                                '' AS wTableType ,
                                '' AS wChipCode ,
                                ccc.wCurrCode AS wCurrCode ,
                                '' AS wCustType ,
                                ccc.wCurrCode AS wCurrCodeLocal ,
                                1 AS wFxRateCurrToLocal ,
                                1 AS wFxRateDivideCurrToLocal ,
                                0 AS wRollingOrg ,
                                0 AS wCommOrg ,
                                0 AS wDrinkShareOrg ,
                                0 AS wDrinkNonShareOrg ,
                                0 AS wRolling ,
                                0 AS wComm ,
                                0 AS wDrinkShare ,
                                0 AS wDrinkNonShare ,
                                0 AS wCommExpSettle ,
                                0 AS wCommBFExpSettle ,
                                0 AS wCommPenaltySettle ,
                                0 AS wCommExternalExpSettle ,
                                0 AS wDrinkShareSettle ,
                                0 AS wDrinkNonShareSettle ,
                                0 AS wDrinkShare_NegativeRemain ,
                                0 AS wDrinkNonShare_NegativeRemain ,
                                0 AS wDrinkShare_NegativeRemain_Final ,
                                0 AS wDrinkNonShare_NegativeRemain_Final ,
                                0 AS wDrinkToCash ,
                                0 AS wDrinkToCashSettle ,
                                0 AS wDrinkToCashRate ,
                                '' AS wDrinkShareExpirePeriod ,
                                '' AS wDrinkNonShareExpirePeriod ,
                                0 AS wDrinkGrp ,
                                '' AS wAllowToDeductCardExp ,
                                ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN 'HKD'
                                       ELSE NULL
                                  END ) AS wSettleCurrCode ,
                                ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN cu.wFxRate
                                       ELSE NULL
                                  END ) AS wFxRateCurrToHKD ,
                                ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN cu.wFxRateDivide
                                       ELSE NULL
                                  END ) AS wFxRateDivideCurrToHKD ,
                                ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN ISNULL(cu.wFxRateDaily, 1) / ISNULL(cu.wFxRateDivideDaily, 1)
                                       ELSE NULL
                                  END ) AS wFxRateDivideCurrToHKD_Exp ,
                                '' AS wShowType ,
                                1 AS wCommDeductPriority ,
                                NULL AS wDrinkDeductPriority ,
                                b.wLocationGrp ,
                                'M' AS wFxRateType ,
                                'N' AS wIsTelbRolling ,
                                'N' AS wIsSCGunner ,
                                '' AS wPointSettleType
                        FROM    ( SELECT DISTINCT
                                            wLocationGrp ,
                                            wCompNo ,
                                            wCageCodeIn ,
                                            wAgentCodeIn
                                  FROM      #sBFDrinkList
                                  UNION
                                  SELECT DISTINCT
                                            wLocationGrp ,
                                            wCompNo ,
                                            wCageCodeIn ,
                                            wAgentCodeIn
                                  FROM      #sExpSummaryList
                                  WHERE     wType IN ( 'CUR_EXP', 'BPOINT_EXP' )
                                  UNION
                                  SELECT DISTINCT
                                            wLocationGrp ,
                                            wCompNo ,
                                            wCageCodeIn ,
                                            wAgentCodeIn
                                  FROM      #sPointSummaryList
                                  WHERE     wType = 'BONUS_POINT'
                                ) AS b
                                LEFT JOIN #sAgentSettleAtMacauList s ON s.wAgentCodeIn = b.wAgentCodeIn
                                                                        AND s.wLocationGrp = b.wLocationGrp
                                LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = b.wCompNo
                                LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                           AND cu.wCurr = ccc.wCurrCode
                                                           AND cu.wToCurr = 'HKD'
                                LEFT JOIN #sCommList r ON r.wAgentCodeIn = b.wAgentCodeIn
                                                          AND r.wLocationGrp = b.wLocationGrp
                        WHERE   r.wAgentCodeIn IS NULL
                        ORDER BY b.wCompNo ,
                                b.wAgentCodeIn;
	--Select * from #sCommList;return;
	--select getdate(), 12
		---------------------------------------------------------------------------------
		-- Add Record which have (BF_EXP) but no Rolling and Run from 查數易
                IF ( @pAgentCodeIn <> '' )
                    BEGIN
                        INSERT  INTO #sCommList
                                SELECT  b.wCompNo ,
                                        b.wCageCodeIn ,
                                        b.wAgentCodeIn ,
                                        'C' AS wRollTypeCode ,
                                        '' AS wTableType ,
                                        '' AS wTableType ,
                                        '' AS wChipCode ,
                                        ccc.wCurrCode AS wCurrCode ,
                                        '' AS wCustType ,
                                        ccc.wCurrCode AS wCurrCodeLocal ,
                                        1 AS wFxRateCurrToLocal ,
                                        1 AS wFxRateDivideCurrToLocal ,
                                        0 AS wRollingOrg ,
                                        0 AS wCommOrg ,
                                        0 AS wDrinkShareOrg ,
                                        0 AS wDrinkNonShareOrg ,
                                        0 AS wRolling ,
                                        0 AS wComm ,
                                        0 AS wDrinkShare ,
                                        0 AS wDrinkNonShare ,
                                        0 AS wCommExpSettle ,
                                        0 AS wCommBFExpSettle ,
                                        0 AS wCommPenaltySettle ,
                                        0 AS wCommExternalExpSettle ,
                                        0 AS wDrinkShareSettle ,
                                        0 AS wDrinkNonShareSettle ,
                                        0 AS wDrinkShare_NegativeRemain ,
                                        0 AS wDrinkNonShare_NegativeRemain ,
                                        0 AS wDrinkShare_NegativeRemain_Final ,
                                        0 AS wDrinkNonShare_NegativeRemain_Final ,
                                        0 AS wDrinkToCash ,
                                        0 AS wDrinkToCashSettle ,
                                        0 AS wDrinkToCashRate ,
                                        '' AS wDrinkShareExpirePeriod ,
                                        '' AS wDrinkNonShareExpirePeriod ,
                                        0 AS wDrinkGrp ,
                                        '' AS wAllowToDeductCardExp ,
                                        ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN 'HKD'
                                               ELSE NULL
                                          END ) AS wSettleCurrCode ,
                                        ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN cu.wFxRate
                                               ELSE NULL
                                          END ) AS wFxRateCurrToHKD ,
                                        ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN cu.wFxRateDivide
                                               ELSE NULL
                                          END ) AS wFxRateDivideCurrToHKD ,
                                        ( CASE WHEN s.wAgentCodeIn IS NOT NULL THEN ISNULL(cu.wFxRateDaily, 1) / ISNULL(cu.wFxRateDivideDaily, 1)
                                               ELSE NULL
                                          END ) AS wFxRateDivideCurrToHKD_Exp ,
                                        '' AS wShowType ,
                                        1 AS wCommDeductPriority ,
                                        NULL AS wDrinkDeductPriority ,
                                        b.wLocationGrp ,
                                        'M' AS wFxRateType ,
                                        'N' AS wIsTelbRolling ,
                                        'N' AS wIsSCGunner ,
                                        '' AS wPointSettleType
                                FROM    #sExpSummaryList b
                                        LEFT JOIN #sAgentSettleAtMacauList s ON s.wAgentCodeIn = b.wAgentCodeIn
                                                                                AND s.wLocationGrp = b.wLocationGrp
                                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = b.wCompNo
                                        LEFT JOIN #sCurrList cu ON cu.wTableType = ''
                                                                   AND cu.wCurr = ccc.wCurrCode
                                                                   AND cu.wToCurr = 'HKD'
                                        LEFT JOIN #sCommList r ON r.wAgentCodeIn = b.wAgentCodeIn
                                                                  AND r.wLocationGrp = b.wLocationGrp
                                WHERE   b.wType = 'BF_EXP'
                                        AND r.wAgentCodeIn IS NULL
                                ORDER BY b.wCompNo ,
                                        b.wCageCodeIn ,
                                        b.wAgentCodeIn;
                    END;
		---------------------------------------------------------------------------------
		/*
			1. Current Drink to Next Month (base on Drink Period Setting)
			2. if have free expense then change to drink
		*/
		--- Get Drink Period Setting
                INSERT  INTO #sSettleSet
                        SELECT  s.wCompNo ,
                                s.wCageCodeIn ,
                                s.wAgentCodeIn ,
                                MAX(s.wDrinkPeriod) ,
                                MAX(s.wDrinkStatus)
                        FROM    #sCommList c
                                INNER JOIN eSettleItemSet s ON s.wCompNo = c.wCompNo
                                                               AND s.wCageCodeIn = c.wCageCodeIn
                                                               AND s.wAgentCodeIn = c.wAgentCodeIn
                        WHERE   s.wRollTypeCode = 'C'
                                AND s.wType = 'I'
                                AND s.wDrinkStatus = 'C'
                                AND ( wEffectYearMth <= @pYearMth
                                      AND ( wExpireYearMth = ''
                                            OR wExpireYearMth >= @pYearMth
                                          )
                                    )
                        GROUP BY s.wCompNo ,
                                s.wCageCodeIn ,
                                s.wAgentCodeIn
                        UNION ALL
                        SELECT  s.wCompNo ,
                                s.wCageCodeIn ,								
                                '' ,
                                MAX(wDrinkPeriod) ,
                                'O'
                        FROM    eSettleItemSet s
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = s.wCompNo
                                                               AND lc.wCageCodeIn = s.wCageCodeIn
                        WHERE   s.wRollTypeCode = 'C'
                                AND s.wType = 'D'
                                AND ( wEffectYearMth <= @pYearMth
                                      AND ( wExpireYearMth = ''
                                            OR wExpireYearMth >= @pYearMth
                                          )
                                    )
                                AND wLineGrp = @pLineGrp
                        GROUP BY s.wCompNo ,
                                s.wCageCodeIn;

		---	Apply Individual Setting (for free Expense, Current Drink)
                UPDATE  p
                SET     wExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH, ( CASE WHEN s.wDrinkPeriod IN ( 0 ) THEN 0
                                                                                  ELSE s.wDrinkPeriod
                                                                             END ), CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
                FROM    #sPointSummaryList p
                        INNER JOIN #sSettleSet s ON s.wCompNo = p.wCompNo
                                                    AND s.wCageCodeIn = p.wCageCodeIn
                                                    AND p.wAgentCodeIn = s.wAgentCodeIn
                WHERE   s.wAgentCodeIn != ''
                        AND p.wType IN ( 'FREE_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'CUR_WYNN_NONSHARE_PT' );

		---	Apply Default Setting which have no individual Setting (for free Expense, Current Drink)
                UPDATE  p
                SET     wExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH, ( CASE WHEN s.wDrinkPeriod IN ( 0 ) THEN 0
                                                                                  ELSE s.wDrinkPeriod
                                                                             END ), CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
                FROM    #sPointSummaryList p
                        INNER JOIN #sSettleSet s ON s.wCompNo = p.wCompNo
                                                    AND s.wCageCodeIn = p.wCageCodeIn													
                WHERE   s.wAgentCodeIn = ''
                        AND ISNULL(p.wExpirePeriod, '') = ''
                        AND p.wType IN ( 'FREE_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'CUR_WYNN_NONSHARE_PT' );	

		---------------------------------------------------------------------------------	
		--- Update Allow to Use base on Settlement Other Setting 
		--  (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth, but current Expire can deduct) 
                UPDATE  p
                SET     wAllowToDeductCardExp = 'Y'
                FROM    #sPointSummaryList p;
                UPDATE  p
                SET     wAllowToDeductCardExp = ( CASE WHEN ISNULL(ss.wValue, 0) = 0
                                                            OR ( ISNULL(ss.wValue, 0) = 1
                                                                 AND p.wExpirePeriod = @pYearMth
                                                               ) THEN 'Y'
                                                       ELSE 'N'
                                                  END )
                FROM    #sPointSummaryList p
                        LEFT JOIN #sSpecialSetting ss ON ss.wAgentCodeIn = p.wAgentCodeIn
                                                         AND ss.wSetCode = 'DK_NoDeCardExp';

		--- Change philip01 LocationGrp to philip02
                UPDATE  #sExpSummaryList
                SET     wLocationGrp = 'philip02'
                WHERE   wLocationGrp = 'philip01';
                UPDATE  #sPointSummaryList
                SET     wLocationGrp = 'philip02'
                WHERE   wLocationGrp = 'philip01';
                UPDATE  #sBFDrinkList
                SET     wLocationGrp = 'philip02'
                WHERE   wLocationGrp = 'philip01';

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-02-END';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;	
	/*	
		Select * from #sSettleSet;
		select * from #sPointSummaryList where wAllowToDeductCardExp='N';
		Select * from #sPointSummaryList Where isnull(wExpirePeriod,'')=''; goto SPReturn;
	*/
	--select getdate(), 13;

		--------------------------------------------------------------------------------------	
		/***************************************************
		Step 03 -> negative Card Expense Clear positive card Expense 
				   (no need to round point)
		****************************************************/
		-- Process negative Card Expense Clear positive card Expense
                DECLARE @sGExpRid BIGINT ,
                    @sGExpCompNo INT ,
                    @sGExpAgentCodeIn VARCHAR(14) ,
                    @sGExpShare NUMERIC(18, 4) ,
                    @sGExpNonShare NUMERIC(18, 4);
                DECLARE @sExpRid BIGINT ,
                    @sExpCompNo INT ,
                    @sExpAgentCodeIn VARCHAR(14) ,
                    @sExpShare NUMERIC(18, 4) ,
                    @sExpShare_Org NUMERIC(18, 4) ,
                    @sExpFxRate NUMERIC(12, 6) ,
                    @sRateType CHAR(1);
                DECLARE @sExpNonShare NUMERIC(18, 4) ,
                    @sExpNonShare_Org NUMERIC(18, 4) ,
                    @sExpDrinkGrp INT ,
                    @sExpCurrCode VARCHAR(3) ,
                    @sExpGroup VARCHAR(10);
		--, @sExpFxRateToHKD NUMERIC(12,6)
                DECLARE @sExpLocationGrp VARCHAR(15) ,
                    @sExpTypeDeductPriority SMALLINT ,
                    @sExpType VARCHAR(20);
                DECLARE @sGExpShareRemain NUMERIC(18, 4) ,
                    @sGExpNonShareRemain NUMERIC(18, 4) ,
                    @sGExpDrinkGrp INT ,
                    @sGExpLocationGrp VARCHAR(15)
		---
	
		;
                WITH    cteExp
                          AS ( SELECT   wAgentCodeIn ,
                                        wDrinkGrp ,
                                        wLocationGrp
                               FROM     #sExpSummaryList esl
                               WHERE    wType = 'CUR_EXP'
                                        AND wFreeExp = 'N'
                                        AND wExpGroup = 'UO'
                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                               GROUP BY wAgentCodeIn ,
                                        wDrinkGrp ,
                                        wLocationGrp
                             )
                    INSERT  INTO #sLoopPointComm
                            ( wRowID ,
                              wRID ,
                              wAgentCodeIn ,
                              wLocationGrp ,
                              wDrinkGrp ,
                              wPointShare ,
                              wPointNonShare
                            )
                            SELECT  ROW_NUMBER() OVER ( ORDER BY wRID ) ,
                                    b.wRID ,
                                    b.wAgentCodeIn ,
                                    b.wLocationGrp ,
                                    b.wDrinkGrp ,
                                    ( b.wExpShare - b.wExpShareSettle ) ,
                                    ( b.wExpNonShare - b.wExpNonShareSettle )
                            FROM    #sExpSummaryList b
                                    INNER JOIN cteExp e ON e.wAgentCodeIn = b.wAgentCodeIn
                                                           AND e.wDrinkGrp = b.wDrinkGrp
                                                           AND b.wLocationGrp = e.wLocationGrp
                            WHERE   b.wType = 'CUR_EXP'
                                    AND b.wFreeExp = 'N'
                                    AND wExpGroup = 'UO'
                                    AND ( b.wExpShare + b.wExpNonShare - b.wExpShareSettle - b.wExpNonShareSettle ) < 0;
	
                SELECT  @sLoopPointCommCount = COUNT(*)
                FROM    #sLoopPointComm;
                SET @sLoopPointCommStart = 1;
                SET @sLoopExpDtlCount = 0;
                SET @sLoopExpDtlStart = 1;
                WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                    BEGIN
                        SELECT  @sGExpRid = wRID ,
                                @sGExpAgentCodeIn = wAgentCodeIn ,
                                @sGExpShare = wPointShare ,
                                @sGExpNonShare = wPointNonShare ,
                                @sGExpDrinkGrp = wDrinkGrp ,
                                @sGExpLocationGrp = wLocationGrp
                        FROM    #sLoopPointComm
                        WHERE   wRowID = @sLoopPointCommStart;

                        SET @sGExpShareRemain = @sGExpShare * -1;
                        SET @sGExpNonShareRemain = @sGExpNonShare * -1;
			-----
                        TRUNCATE TABLE #sLoopExpDtl;
                        INSERT  INTO #sLoopExpDtl
                                ( wRowID ,
                                  wRID ,
                                  wExpShare ,
                                  wExpNonShare ,
                                  wDrinkGrp
                                )
                                SELECT  ROW_NUMBER() OVER ( ORDER BY wRID ) ,
                                        wRID ,
                                        ( wExpShare - wExpShareSettle ) ,
                                        ( wExpNonShare - wExpNonShareSettle ) ,
                                        e.wDrinkGrp
                                FROM    #sExpSummaryList e
                                WHERE   e.wAgentCodeIn = @sGExpAgentCodeIn
                                        AND e.wDrinkGrp = @sGExpDrinkGrp
                                        AND e.wType = 'CUR_EXP'
                                        AND e.wFreeExp = 'N'
                                        AND e.wExpGroup = 'UO'
                                        AND wLocationGrp = @sGExpLocationGrp
                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0; 		
			-----
                        SET @sLoopExpDtlStart = 1;
                        SELECT  @sLoopExpDtlCount = COUNT(*)
                        FROM    #sLoopExpDtl;
                        WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                            BEGIN				
                                SELECT  @sExpRid = wRID ,
                                        @sExpShare = wExpShare ,
                                        @sExpNonShare = wExpNonShare ,
                                        @sExpDrinkGrp = wDrinkGrp
                                FROM    #sLoopExpDtl
                                WHERE   wRowID = @sLoopExpDtlStart;
                                IF ( @sGExpShareRemain + @sGExpNonShareRemain = 0 )
                                    BREAK;
                                IF ( @sGExpShareRemain > 0
                                     AND @sExpShare > 0
                                   )
                                    BEGIN
                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sGExpShareRemain >= @sExpShare ) THEN @sExpShare
                                                                         ELSE @sGExpShareRemain
                                                                    END );	
                                        UPDATE  #sExpSummaryList
                                        SET     wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sExpRid;					
                                        UPDATE  #sExpSummaryList
                                        SET     wExpShareSettle = wExpShareSettle + ( @sDrinkNormalDeduct * -1 )
                                        WHERE   wRID = @sGExpRid;
					--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
                                        SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
                                    END;
				---
                                IF ( @sGExpNonShareRemain > 0
                                     AND @sExpNonShare > 0
                                   )
                                    BEGIN
                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sGExpNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                         ELSE @sGExpNonShareRemain
                                                                    END );
                                        UPDATE  #sExpSummaryList
                                        SET     wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sExpRid;
                                        UPDATE  #sExpSummaryList
                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct * -1 )
                                        WHERE   wRID = @sGExpRid;
					--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
                                        SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
                                    END;
			
                                SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                            END;
                        SET @sLoopPointCommStart = @sLoopPointCommStart + 1;

                    END;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-03-END';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;	

	--Select * from #sExpSummaryList where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0) Order by wAgentCodeIn; goto SPReturn;
	/********************/
	--select getdate(), 14;

		--------------------------------------------------------------------------------------
		/***************************************************
		Step 04 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
				   (no need to round point)
		****************************************************/
		-- Process Free Expense (送Expense)	(Settle use negative value)
		-- use negative deduct ExpGroup='' (deduct 飛房)
		---
                TRUNCATE TABLE #sLoopExpDtl;
                TRUNCATE TABLE #sLoopPointComm;
                SET @sLoopPointCommCount = 0;
                SET @sLoopPointCommStart = 1;
                SET @sLoopExpDtlCount = 0;
                SET @sLoopExpDtlStart = 1
	
		-------	
			;
                WITH    cteExp
                          AS ( SELECT   wAgentCodeIn ,
                                        wDrinkGrp ,
                                        wLocationGrp
                               FROM     #sExpSummaryList
                               WHERE    wType = 'CUR_EXP'
                                        AND wFreeExp = 'N'
                                        AND wExpGroup != 'UO'
                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                               GROUP BY wAgentCodeIn ,
                                        wDrinkGrp ,
                                        wLocationGrp
                             )
                    INSERT  INTO #sLoopPointComm
                            ( wRowID ,
                              wRID ,
                              wAgentCodeIn ,
                              wLocationGrp ,
                              wDrinkGrp ,
                              wPointShare ,
                              wPointNonShare
                            )
                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wPriority, b.wExpirePeriod ) ,
                                    b.wRID ,
                                    b.wAgentCodeIn ,
                                    b.wLocationGrp ,
                                    b.wDrinkGrp ,
                                    ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                    ( b.wDrinkNonShare - b.wDrinkNonShareSettle )
                            FROM    #sPointSummaryList b
                                    INNER JOIN cteExp e ON e.wAgentCodeIn = b.wAgentCodeIn
                                                           AND e.wDrinkGrp = b.wDrinkGrp
                                                           AND b.wLocationGrp = e.wLocationGrp
                            WHERE   b.wType = 'FREE_POINT'
                                    AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                            ORDER BY b.wPriority ,
                                    b.wExpirePeriod;
	
                SELECT  @sLoopPointCommCount = COUNT(*)
                FROM    #sLoopPointComm;
                SET @sLoopPointCommStart = 1;
                WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                    BEGIN
                        SELECT  @sGExpRid = wRID ,
                                @sGExpAgentCodeIn = wAgentCodeIn ,
                                @sGExpShare = wPointShare ,
                                @sGExpNonShare = wPointNonShare ,
                                @sGExpDrinkGrp = wDrinkGrp ,
                                @sGExpLocationGrp = wLocationGrp
                        FROM    #sLoopPointComm
                        WHERE   wRowID = @sLoopPointCommStart;
                        SET @sGExpShareRemain = @sGExpShare;
                        SET @sGExpNonShareRemain = @sGExpNonShare;
			-----	
                        TRUNCATE TABLE #sLoopExpDtl;
                        INSERT  INTO #sLoopExpDtl
                                ( wRowID ,
                                  wRID ,
                                  wExpShare ,
                                  wExpNonShare ,
                                  wDrinkGrp
                                )
                                SELECT  ROW_NUMBER() OVER ( ORDER BY wRID ) ,
                                        wRID ,
                                        ( wExpShare - wExpShareSettle ) ,
                                        ( wExpNonShare - wExpNonShareSettle ) ,
                                        e.wDrinkGrp
                                FROM    #sExpSummaryList e
                                WHERE   wType = 'CUR_EXP'
                                        AND wFreeExp = 'N'
                                        AND wExpGroup != 'UO'
                                        AND wAgentCodeIn = @sGExpAgentCodeIn
                                        AND wDrinkGrp = @sGExpDrinkGrp
                                        AND wLocationGrp = @sGExpLocationGrp
                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0; 
			-----				
                        SET @sLoopExpDtlStart = 1;
                        SELECT  @sLoopExpDtlCount = COUNT(*)
                        FROM    #sLoopExpDtl;
                        WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                            BEGIN				
                                SELECT  @sExpRid = wRID ,
                                        @sExpShare = wExpShare ,
                                        @sExpNonShare = wExpNonShare ,
                                        @sExpDrinkGrp = wDrinkGrp
                                FROM    #sLoopExpDtl
                                WHERE   wRowID = @sLoopExpDtlStart;
                                IF ( @sGExpShareRemain + @sGExpNonShareRemain = 0 )
                                    BREAK;
                                IF ( @sGExpShareRemain > 0
                                     AND @sExpShare > 0
                                   )
                                    BEGIN
                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sGExpShareRemain >= @sExpShare ) THEN @sExpShare
                                                                         ELSE @sGExpShareRemain
                                                                    END );
                                        UPDATE  #sExpSummaryList
                                        SET     wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sExpRid;					
                                        UPDATE  #sPointSummaryList
                                        SET     wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sGExpRid;
					--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
                                        SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
                                    END;
				---
                                IF ( @sGExpNonShareRemain > 0
                                     AND @sExpNonShare > 0
                                   )
                                    BEGIN
                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sGExpNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                         ELSE @sGExpNonShareRemain
                                                                    END );
                                        UPDATE  #sExpSummaryList
                                        SET     wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sExpRid;
                                        UPDATE  #sPointSummaryList
                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct
                                        WHERE   wRID = @sGExpRid;
					--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
                                        SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
                                    END;		
                                SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                            END;
		
                        SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                    END;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-04-END';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;	
	
	/*
	Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0)  Order by wAgentCodeIn;
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkMixSettle <>0 ;-- goto SPReturn;
	********************/
	--select getdate(), 15;
                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-05-Start'; --34s
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
		--------------------------------------------------------------------------------------
		/***************************************************
		step 05  -> SET Expense DeductPriority (通用消費>永利消費)	 				
		****************************************************/
		-- Process Point Deduct
                DECLARE @sPointRid BIGINT ,
                    @sPointCompNo INT ,
                    @sPointAgentCodeIn VARCHAR(18) ,
                    @sPointMix NUMERIC(18, 4) ,
                    @sPointShare NUMERIC(18, 4) ,
                    @sPointNonShare NUMERIC(18, 4);	
                DECLARE @sPointMixRemain NUMERIC(18, 4) ,
                    @sPointShareRemain NUMERIC(18, 4) ,
                    @sPointNonShareRemain NUMERIC(18, 4) ,
                    @sPointDrinkGrp INT ,
                    @sPointLocationGrp VARCHAR(15);
                DECLARE @sPointCurrCode VARCHAR(3) ,
                    @sPointType VARCHAR(20);
		--@sPointFxRateToHKD NUMERIC(12,6), 
		--,@sPointRound INT
                DECLARE @sCardExp_PointRatio NUMERIC(18, 4) ,
                    @sCardExp_ExpRatio NUMERIC(18, 4) ,
                    @sExpFinalRate NUMERIC(12, 6) ,
                    @sPointFinalRatio NUMERIC(18, 12) ,
                    @sDeduct_ExpCompareCount INT;
	
		-----------------------------------------------------------------
		-- SET Point And Expense Type DeductPriority (通用消費>永利消費)
                UPDATE  b
                SET     wExpTypeDeductPriority = ( CASE WHEN b.wExpGroup != 'UO'
                                                             AND b.wExpShare <> 0 THEN 1
                                                        WHEN b.wExpGroup != 'UO'
                                                             AND b.wExpNonShare <> 0 THEN 2
                                                        WHEN b.wExpGroup = 'UO' THEN 3
                                                        ELSE 99
                                                   END )
                FROM    #sExpSummaryList b;

		-----
                UPDATE  p
                SET     wPointTypeDeductPriority = ( CASE WHEN p.wDrinkShare <> 0 THEN 1
                                                          WHEN p.wDrinkNonShare <> 0 THEN 2
                                                          ELSE 99
                                                     END )
                FROM    #sPointSummaryList p;
	
		-----
		--------------------------------------------------------------------------------------
		/***************************************************
		step 05A1 -> Create #sDeduct_ExpCompareList (Local)
				  -> 贈送積分 - 消費#1
					 (base on wDrinkDeductPriority) 		 				
		****************************************************/
                UPDATE  gp
                SET     wSrcSeqId = NULL
                FROM    #sLocationGrpPriorityList gp;

                UPDATE  gp
                SET     wSrcSeqId = gp2.wSrcSeqId
                FROM    #sLocationGrpPriorityList gp
                        INNER JOIN ( SELECT ( ROW_NUMBER() OVER ( ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority ) ) AS wSrcSeqId ,
                                            wRowId
                                     FROM   #sLocationGrpPriorityList gp
                                     WHERE  wComboType IN ( 'LC' )
                                   ) AS gp2 ON gp2.wRowId = gp.wRowId;

		--select * from #sLocationGrpPriorityList
		---
                SELECT  @sLoopComboCount = COUNT(*)
                FROM    #sLocationGrpPriorityList
                WHERE   wComboType IN ( 'LC' );

                SET @sLoopComboStart = 1;

                WHILE ( @sLoopComboStart <= @sLoopComboCount )
                    BEGIN
                        SELECT  @sLoopComboType = wComboType ,
                                @sLoopIsGlobalDeduct = wIsGlobalDeduct ,
                                @sLoopComboLocationGrp = wLocationGrp ,
                                @sLoopComboDecLocationGrp = wDeductLocationGrp ,
                                @sLoopComboPointDeductRatio = wDeLocBonusPointDeductRatio
                        FROM    #sLocationGrpPriorityList
                        WHERE   wSrcSeqId = @sLoopComboStart;
				
                        BEGIN /* Step 05A1 Point 1 - 贈送積分扣(負積分 + 前欠消費(包括前卡消費) + 本月消費) */
                            TRUNCATE TABLE #sDeduct_ExpCompareList;
                                WITH    ctePoint
                                          AS ( SELECT   b.wAgentCodeIn ,
                                                        b.wLocationGrp ,
                                                        SUM(( b.wDrinkMix - b.wDrinkMixSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
                                               FROM     #sPointSummaryList b
                                                        LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                   AND cl.wToCurr = 'HKD'
                                               WHERE    wType = 'BONUS_POINT'
                                                        AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                                        AND b.wLocationGrp = @sLoopComboLocationGrp
                                               GROUP BY b.wAgentCodeIn ,
                                                        b.wLocationGrp
                                             ),
                                        cteExp
                                          AS ( SELECT   e.wAgentCodeIn ,
                                                        e.wLocationGrp ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wNonShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wCardExp
                                               FROM     #sExpSummaryList e
                                                        INNER JOIN ( SELECT wAgentCodeIn
                                                                     FROM   ctePoint
                                                                     GROUP BY wAgentCodeIn
                                                                   ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                               WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                        AND e.wFreeExp = 'N'
                                                        AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                        AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                        AND e.wExpGroup <> 'UO'
                                               GROUP BY e.wAgentCodeIn ,
                                                        e.wLocationGrp
                                             )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wMixPointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wMixPointHKD_OS
					                    )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wMixPointHKD ,
                                                p.wMixPointHKD AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                ( CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD
                                                       ELSE 0
                                                  END ) AS wMixPointHKD_OS
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp

				/*
				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
				UPDATE p
				SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
					wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
				FROM #sDeduct_ExpCompareList p

				---
				UPDATE p
				SET wDeductPointRatio = @sDeductCardExpRatio,
					wDeductCardExpRatio = 1
				FROM #sDeduct_ExpCompareList p
				WHERE p.wDeductPointRatio = 1
					AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
				*/
				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
				-----------------------------------------------------------------		
                            SET @sLoopExpTypeStart = 1;

				-----------------------------------------------------------------
				-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費]	
                            WHILE ( @sLoopExpTypeStart <= 1
                                    AND @sDeduct_ExpCompareCount > 0
                                  )
                                BEGIN
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;

					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointMix ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkMix - b.wDrinkMixSettle ) ,
                                                    e.wDeductPointRatio AS wDeductPointRatio ,
                                                    e.wDeductCardExpRatio AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    'BONUS_POINT'
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                            WHERE   b.wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費]	
                                    TRUNCATE TABLE #sLoopExpDtl;

					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wExpTypeDeductPriority ,
                                              wType ,
                                              wExpGroup
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    wExpTypeDeductPriority ,
                                                    e.wType ,
                                                    e.wExpGroup
                                            FROM    #sExpSummaryList e
                                            WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wExpGroup <> 'UO'
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wExpTypeDeductPriority ,
                                                    e.wPriority ,
                                                    e.wRecordRID;

					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;

                                    SET @sLoopPointCommStart = 1;

                                    WHILE ( @sLoopPointCommStart <= @sLoopPointCommCount )
                                        BEGIN
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointMix = wPointMix ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;

                                            SET @sPointMixRemain = @sPointMix;
						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );

						--SET @sLoopExpDtlStart = 1				
                                            WHILE ( @sLoopExpDtlStart <= @sLoopExpDtlCount )
                                                BEGIN
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                            @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpTypeDeductPriority = wExpTypeDeductPriority ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;

							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    SET @sCardExp_PointRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio
                                                                                      ELSE 1
                                                                                 END );
                                                    SET @sCardExp_ExpRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio
                                                                                    ELSE 1
                                                                               END );

							------------------------------------
                                                    IF ( @sPointMixRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;

							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
								--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
                                                            SET @sExpFinalRate = 1;
                                                        END;

                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;

							------------------------------------
                                                    IF ( @sPointMixRemain > 0
                                                         AND @sExpShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointMixRemain = @sPointMixRemain;
                                                            SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare
                                                                                             ELSE @sPointMixRemain
                                                                                        END );

                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                            WHERE   wRID = @sPointRid;

                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

                                                            SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                            SET @sPointMixRemain = ROUND(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
                                                        END;
									---
                                                    ELSE
                                                        IF ( @sPointMixRemain > 0
                                                             AND @sExpNonShare > 0
                                                           )
                                                            BEGIN
                                                                SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio;
                                                                SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                                SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                 ELSE @sPointMixRemain
                                                                                            END );

                                                                UPDATE  #sExpSummaryList
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                         ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                    END )
                                                                WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                UPDATE  #sPointSummaryList
                                                                SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                WHERE   wRID = @sPointRid;

                                                                UPDATE  #sLoopExpDtl
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                WHERE   wRID = @sExpRid;

                                                                SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                                SET @sPointMixRemain = ROUND(@sPointMixRemain / @sPointFinalRatio, 10);
                                                            END;
							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;

						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;

					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
                                END;

			---
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
				--select * from #sRollCommissionDtlSum
                        END;
                        SET @sLoopComboStart = @sLoopComboStart + 1;
                    END;
			--------------------------------------------------------------------------------------
		/***************************************************
		step 05B1 -> Create #sDeduct_ExpCompareList (Local)
				  -> (過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)	

		step 05B2 -> Create #sDeduct_ExpCompareList (Local)
				  -> (未過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)				 				
		****************************************************/
		--------------------------------------------------------------------------------------
                SET @sLoopPointTypeCount = 1; -- 1 = "本月過期分" || 2 = "未過期積分"
                WHILE ( @sLoopPointTypeCount <= 2 )
                    BEGIN
                        UPDATE  gp
                        SET     wSrcSeqId = NULL
                        FROM    #sLocationGrpPriorityList gp;
	
                        UPDATE  gp
                        SET     wSrcSeqId = gp2.wSrcSeqId
                        FROM    #sLocationGrpPriorityList gp
                                INNER JOIN ( SELECT ( ROW_NUMBER() OVER ( ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority ) ) AS wSrcSeqId ,
                                                    wRowId
                                             FROM   #sLocationGrpPriorityList gp
                                             WHERE  wComboType IN ( 'LC' )
                                           ) AS gp2 ON gp2.wRowId = gp.wRowId;
	
			---
                        SELECT  @sLoopComboCount = COUNT(*)
                        FROM    #sLocationGrpPriorityList
                        WHERE   wComboType IN ( 'LC' );
	
                        SET @sLoopComboStart = 1;
	
                        WHILE @sLoopComboStart <= @sLoopComboCount
                            BEGIN
                                SELECT  @sLoopComboType = wComboType ,
                                        @sLoopIsGlobalDeduct = wIsGlobalDeduct ,
                                        @sLoopComboLocationGrp = wLocationGrp ,
                                        @sLoopComboDecLocationGrp = wDeductLocationGrp ,
                                        @sLoopComboPointDeductRatio = wDeLocGlobalPointDeductRatio
                                FROM    #sLocationGrpPriorityList
                                WHERE   wSrcSeqId = @sLoopComboStart;
	
                                BEGIN /* Point 1 - (過期積分(1), 未過期積分(2))扣(負積分 + 前欠消費(包括前卡消費) + 本月消費) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD , -- 1:1 or 8折 (for global point)
                                                            SUM(( b.wDrinkNonShare - b.wDrinkNonShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD ,
                                                            SUM(( CASE WHEN b.wAllowToDeductCardExp = 'N' THEN ( b.wDrinkShare - b.wDrinkShareSettle )
                                                                       ELSE 0
                                                                  END ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wExpGroup <> 'UO'
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
						                        )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        ( CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD
                                                               ELSE 0
                                                          END ) AS wSharePointHKD_OS ,
                                                        ( CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD
                                                               ELSE 0
                                                          END ) AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn;

					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
					-----------------------------------------------------------------		
                                    SET @sLoopExpTypeStart = 2;
	
					-----------------------------------------------------------------
					-- (過期積分(1), 未過期積分(2)) - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 永利]	
                                    WHILE @sLoopExpTypeStart = 2
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						--PRINT 'LOOP'
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
	
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType ,
                                                      wDrinkGrp
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType ,
                                                            b.wDrinkGrp
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) > 0
                                                            AND ( ( @sLoopExpTypeStart = 1
                                                                    AND e.wSharePointHKD > 0
                                                                    AND e.wShareExpHKD > 0
                                                                  )
                                                                  OR ( @sLoopExpTypeStart = 2
                                                                       AND e.wNonSharePointHKD > 0
                                                                       AND e.wNonShareExpHKD > 0
                                                                     )
                                                                  OR ( @sLoopExpTypeStart = 3
                                                                       AND b.wAllowToDeductCardExp = 'Y'
                                                                       AND e.wSharePointHKD > 0
                                                                       AND e.wTotalCardExpHKD > 0
                                                                     )
                                                                )
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);
	
						----- Expense ---------------------------------------
						-- [負積分>前欠消費>本月消費 And 永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;
	
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            wExpGroup
                                                    FROM    #sExpSummaryList e
                                                    WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = @sLoopExpTypeStart )
                                                            AND e.wExpGroup <> 'UO'
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wExpTypeDeductPriority ,
                                                            e.wPriority ,
                                                            e.wRecordRID;
	
						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;
	
						--select @sLoopExpTypeStart
						--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
						--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
	
                                            SET @sLoopPointCommStart = 1;
	
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType)) ,
                                                            @sPointDrinkGrp = wDrinkGrp
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
	
							--select @sLoopPointCommStart
							--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;
							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpNonShare - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
	
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                                    @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
	
								--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
	
								------------------------------------
                                                            IF ( ( @sPointShareRemain + @sPointNonShareRemain ) = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;
	
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;
	
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;
	
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
										--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
	
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                    WHERE   wRID = @sPointRid;
	
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
                                                                END;
										---
                                                            ELSE
                                                                IF ( @sPointNonShareRemain > 0
                                                                     AND @sExpNonShare > 0
                                                                   )
                                                                    BEGIN
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio;
                                                                        SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
                                                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                         ELSE @sPointNonShareRemain
                                                                                                    END );
	
                                                                        UPDATE  #sExpSummaryList
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                                 ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                            END )
                                                                        WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                        UPDATE  #sPointSummaryList
                                                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                        WHERE   wRID = @sPointRid;
	
                                                                        UPDATE  #sLoopExpDtl
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
                                                                        SET @sPointNonShareRemain = ROUND(@sPointNonShareRemain / @sPointFinalRatio, 10);
                                                                    END;
	
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;
	
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
	
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
					--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
                                END;
			
                                SET @sLoopComboStart = @sLoopComboStart + 1;
                            END;
                        SET @sLoopPointTypeCount = @sLoopPointTypeCount + 1;
                        IF @sTryRunDeveloperTestMode = 'Y'
                            BEGIN 
                                PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                            END;
                    END;
	
                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-05B1-END' + '05B2-END';
                    END;

		--------------------------------------------------------------------------------------
		/***************************************************
		step 05C1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費)
				  -> Step 05C1 Point 2 - 贈送積分扣(前欠卡消費)
				  -> Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費)
				  -> Step 05C1 Point 4 - 贈送積分扣(永利用大)
				  -> Step 05C1 Point 5 - 贈送積分扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)	 				
		****************************************************/
                UPDATE  gp
                SET     wSrcSeqId = NULL
                FROM    #sLocationGrpPriorityList gp;

                UPDATE  gp
                SET     wSrcSeqId = gp2.wSrcSeqId
                FROM    #sLocationGrpPriorityList gp
                        INNER JOIN ( SELECT ( ROW_NUMBER() OVER ( ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority ) ) AS wSrcSeqId ,
                                            wRowId
                                     FROM   #sLocationGrpPriorityList gp
                                     WHERE  wComboType IN ( 'LC', 'GC-BP' )
                                   ) AS gp2 ON gp2.wRowId = gp.wRowId;

		--select * from #sLocationGrpPriorityList
		---
                SELECT  @sLoopComboCount = COUNT(*)
                FROM    #sLocationGrpPriorityList
                WHERE   wComboType IN ( 'LC', 'GC-BP' );

                SET @sLoopComboStart = 1;

                WHILE ( @sLoopComboStart <= @sLoopComboCount )
                    BEGIN
                        SELECT  @sLoopComboType = wComboType ,
                                @sLoopIsGlobalDeduct = wIsGlobalDeduct ,
                                @sLoopComboLocationGrp = wLocationGrp ,
                                @sLoopComboDecLocationGrp = wDeductLocationGrp ,
                                @sLoopComboPointDeductRatio = wDeLocBonusPointDeductRatio
                        FROM    #sLocationGrpPriorityList
                        WHERE   wSrcSeqId = @sLoopComboStart;
				
                        BEGIN /* Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費) */
                            TRUNCATE TABLE #sDeduct_ExpCompareList;
                                WITH    ctePoint
                                          AS ( SELECT   b.wAgentCodeIn ,
                                                        b.wLocationGrp ,
                                                        SUM(( b.wDrinkMix - b.wDrinkMixSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
                                               FROM     #sPointSummaryList b
                                                        LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                   AND cl.wToCurr = 'HKD'
                                               WHERE    wType = 'BONUS_POINT'
                                                        AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                                        AND b.wLocationGrp = @sLoopComboLocationGrp
                                               GROUP BY b.wAgentCodeIn ,
                                                        b.wLocationGrp
                                             ),
                                        cteExp
                                          AS ( SELECT   e.wAgentCodeIn ,
                                                        e.wLocationGrp ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wNonShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wCardExp
                                               FROM     #sExpSummaryList e
                                                        INNER JOIN ( SELECT wAgentCodeIn
                                                                     FROM   ctePoint
                                                                     GROUP BY wAgentCodeIn
                                                                   ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                               WHERE    e.wType IN ( 'BF_EXP', 'NEGPOINT_EXP' )
                                                        AND e.wFreeExp = 'N'
                                                        AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                        AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                        AND e.wExpGroup <> 'UO'
                                               GROUP BY e.wAgentCodeIn ,
                                                        e.wLocationGrp
                                             )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wMixPointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wMixPointHKD_OS
					                    )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wMixPointHKD ,
                                                p.wMixPointHKD AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                ( CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD
                                                       ELSE 0
                                                  END ) AS wMixPointHKD_OS
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp

				/*
				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
				UPDATE p
				SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
					wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
				FROM #sDeduct_ExpCompareList p

				---
				UPDATE p
				SET wDeductPointRatio = @sDeductCardExpRatio,
					wDeductCardExpRatio = 1
				FROM #sDeduct_ExpCompareList p
				WHERE p.wDeductPointRatio = 1
					AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
				*/
				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
				-----------------------------------------------------------------		
                            SET @sLoopExpTypeStart = 1;

				-----------------------------------------------------------------
				-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
                            WHILE ( @sLoopExpTypeStart <= 1
                                    AND @sDeduct_ExpCompareCount > 0
                                  )
                                BEGIN
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;

					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointMix ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkMix - b.wDrinkMixSettle ) ,
                                                    e.wDeductPointRatio AS wDeductPointRatio ,
                                                    e.wDeductCardExpRatio AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    'BONUS_POINT'
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                            WHERE   b.wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                    TRUNCATE TABLE #sLoopExpDtl;

					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wExpTypeDeductPriority ,
                                              wType ,
                                              wExpGroup
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    wExpTypeDeductPriority ,
                                                    e.wType ,
                                                    e.wExpGroup
                                            FROM    #sExpSummaryList e
                                            WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'BF_EXP', 'NEGPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wExpGroup <> 'UO'
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wExpTypeDeductPriority ,
                                                    e.wPriority ,
                                                    e.wRecordRID;

					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;

                                    SET @sLoopPointCommStart = 1;

                                    WHILE ( @sLoopPointCommStart <= @sLoopPointCommCount )
                                        BEGIN
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointMix = wPointMix ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;

                                            SET @sPointMixRemain = @sPointMix;
						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );

						--SET @sLoopExpDtlStart = 1				
                                            WHILE ( @sLoopExpDtlStart <= @sLoopExpDtlCount )
                                                BEGIN
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                            @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpTypeDeductPriority = wExpTypeDeductPriority ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;

							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    SET @sCardExp_PointRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio
                                                                                      ELSE 1
                                                                                 END );
                                                    SET @sCardExp_ExpRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio
                                                                                    ELSE 1
                                                                               END );

							------------------------------------
                                                    IF ( @sPointMixRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;

							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
								--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
                                                            SET @sExpFinalRate = 1;
                                                        END;

                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;

							------------------------------------
                                                    IF ( @sPointMixRemain > 0
                                                         AND @sExpShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointMixRemain = @sPointMixRemain;
                                                            SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare
                                                                                             ELSE @sPointMixRemain
                                                                                        END );

                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                            WHERE   wRID = @sPointRid;

                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

                                                            SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                            SET @sPointMixRemain = ROUND(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
                                                        END;
									---
                                                    ELSE
                                                        IF ( @sPointMixRemain > 0
                                                             AND @sExpNonShare > 0
                                                           )
                                                            BEGIN
                                                                SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio;
                                                                SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                                SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                 ELSE @sPointMixRemain
                                                                                            END );

                                                                UPDATE  #sExpSummaryList
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                         ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                    END )
                                                                WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                UPDATE  #sPointSummaryList
                                                                SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                WHERE   wRID = @sPointRid;

                                                                UPDATE  #sLoopExpDtl
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                WHERE   wRID = @sExpRid;

                                                                SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                                SET @sPointMixRemain = ROUND(@sPointMixRemain / @sPointFinalRatio, 10);
                                                            END;

							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;

						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;

					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
                                END;

			---
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
				--select * from #sRollCommissionDtlSum
                        END;

                        BEGIN /* Step 05C1 Point 2 - 贈送積分扣(前欠卡消費) */ 
                            TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;
                            WITH    ctePoint
                                      AS ( SELECT   b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    SUM(( b.wDrinkMix - b.wDrinkMixSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
                                           FROM     #sPointSummaryList b
                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                               AND cl.wToCurr = 'HKD'
                                           WHERE    wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                                    AND b.wLocationGrp = @sLoopComboLocationGrp
                                           GROUP BY b.wAgentCodeIn ,
                                                    b.wLocationGrp
                                         ),
                                    cteExp
                                      AS ( SELECT   e.wAgentCodeIn ,
                                                    e.wLocationGrp ,
                                                    SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wShareExpHKD ,
                                                    SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wNonShareExpHKD ,
                                                    SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wCardExp
                                           FROM     #sExpSummaryList e
                                                    INNER JOIN ( SELECT wAgentCodeIn
                                                                 FROM   ctePoint
                                                                 GROUP BY wAgentCodeIn
                                                               ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                           WHERE    e.wType IN ( 'BF_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wExpGroup = 'UO'
                                           GROUP BY e.wAgentCodeIn ,
                                                    e.wLocationGrp
                                         )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wMixPointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wMixPointHKD_OS
					                    )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wMixPointHKD ,
                                                p.wMixPointHKD AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                ( CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD
                                                       ELSE 0
                                                  END ) AS wMixPointHKD_OS
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp

				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
                            UPDATE  p
                            SET     wDeductPointRatio = ( CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1
                                                               ELSE @sDeductCardExpRatio
                                                          END ) ,
                                    wDeductCardExpRatio = ( CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio
                                                                 ELSE 1
                                                            END )
                            FROM    #sDeduct_ExpCompareList p;

				---
                            UPDATE  p
                            SET     wDeductPointRatio = @sDeductCardExpRatio ,
                                    wDeductCardExpRatio = 1
                            FROM    #sDeduct_ExpCompareList p
                            WHERE   p.wDeductPointRatio = 1
                                    AND ( ( p.wMixPointHKD_OS * p.wDeductPointRatio ) - ( p.wTotalCardExpHKD * wDeductCardExpRatio ) ) < 0;

				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
				-----------------------------------------------------------------		
                            SET @sLoopExpTypeStart = 1;

				-----------------------------------------------------------------
				-- 贈送積分 - 卡消費 [卡消費 And 通用>永利]	
                            WHILE ( @sLoopExpTypeStart <= 1
                                    AND @sDeduct_ExpCompareCount > 0
                                  )
                                BEGIN
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;

					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointMix ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkMix - b.wDrinkMixSettle ) ,
                                                    e.wDeductPointRatio AS wDeductPointRatio ,
                                                    e.wDeductCardExpRatio AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    'BONUS_POINT'
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                            WHERE   b.wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [卡消費 And 通用>永利]	
                                    TRUNCATE TABLE #sLoopExpDtl;

					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wExpTypeDeductPriority ,
                                              wType ,
                                              wExpGroup
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    wExpTypeDeductPriority ,
                                                    e.wType ,
                                                    e.wExpGroup
                                            FROM    #sExpSummaryList e
                                            WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'BF_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wExpGroup = 'UO'
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wExpTypeDeductPriority ,
                                                    e.wPriority ,
                                                    e.wRecordRID;

					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;

                                    SET @sLoopPointCommStart = 1;

                                    WHILE ( @sLoopPointCommStart <= @sLoopPointCommCount )
                                        BEGIN
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointMix = wPointMix ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;

                                            SET @sPointMixRemain = @sPointMix;
						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );

						--SET @sLoopExpDtlStart = 1				
                                            WHILE ( @sLoopExpDtlStart <= @sLoopExpDtlCount )
                                                BEGIN
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                            @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpTypeDeductPriority = wExpTypeDeductPriority ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;

							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    SET @sCardExp_PointRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio
                                                                                      ELSE 1
                                                                                 END );
                                                    SET @sCardExp_ExpRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio
                                                                                    ELSE 1
                                                                               END );

							------------------------------------
                                                    IF ( @sPointMixRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;

							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
								--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
                                                            SET @sExpFinalRate = 1;
                                                        END;

                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;

							------------------------------------
                                                    IF ( @sPointMixRemain > 0
                                                         AND @sExpShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointMixRemain = @sPointMixRemain;
                                                            SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare
                                                                                             ELSE @sPointMixRemain
                                                                                        END );

                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                            WHERE   wRID = @sPointRid;

                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

                                                            SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                            SET @sPointMixRemain = ROUND(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
                                                        END;
									---
                                                    ELSE
                                                        IF ( @sPointMixRemain > 0
                                                             AND @sExpNonShare > 0
                                                           )
                                                            BEGIN
                                                                SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio;
                                                                SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                                SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                 ELSE @sPointMixRemain
                                                                                            END );

                                                                UPDATE  #sExpSummaryList
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                         ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                    END )
                                                                WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                UPDATE  #sPointSummaryList
                                                                SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                WHERE   wRID = @sPointRid;

                                                                UPDATE  #sLoopExpDtl
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                WHERE   wRID = @sExpRid;

                                                                SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                                SET @sPointMixRemain = ROUND(@sPointMixRemain / @sPointFinalRatio, 10);
                                                            END;
							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;

						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;

					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                END;
			
                        END;

                        BEGIN /* Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費) */
                            TRUNCATE TABLE #sDeduct_ExpCompareList;
                                WITH    ctePoint
                                          AS ( SELECT   b.wAgentCodeIn ,
                                                        b.wLocationGrp ,
                                                        SUM(( b.wDrinkMix - b.wDrinkMixSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
                                               FROM     #sPointSummaryList b
                                                        LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                   AND cl.wToCurr = 'HKD'
                                               WHERE    wType = 'BONUS_POINT'
                                                        AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                                        AND b.wLocationGrp = @sLoopComboLocationGrp
                                               GROUP BY b.wAgentCodeIn ,
                                                        b.wLocationGrp
                                             ),
                                        cteExp
                                          AS ( SELECT   e.wAgentCodeIn ,
                                                        e.wLocationGrp ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wNonShareExpHKD ,
                                                        SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                   ELSE 0
                                                              END )) AS wCardExp
                                               FROM     #sExpSummaryList e
                                                        INNER JOIN ( SELECT wAgentCodeIn
                                                                     FROM   ctePoint
                                                                     GROUP BY wAgentCodeIn
                                                                   ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                               WHERE    e.wType IN ( 'CUR_EXP', 'BPOINT_EXP' )
                                                        AND e.wFreeExp = 'N'
                                                        AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                        AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                        AND e.wExpGroup <> 'UO'
                                               GROUP BY e.wAgentCodeIn ,
                                                        e.wLocationGrp
                                             )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wMixPointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wMixPointHKD_OS
					                    )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wMixPointHKD ,
                                                p.wMixPointHKD AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                ( CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD
                                                       ELSE 0
                                                  END ) AS wMixPointHKD_OS
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp

				/*
				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
				UPDATE p
				SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
					wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
				FROM #sDeduct_ExpCompareList p

				---
				UPDATE p
				SET wDeductPointRatio = @sDeductCardExpRatio,
					wDeductCardExpRatio = 1
				FROM #sDeduct_ExpCompareList p
				WHERE p.wDeductPointRatio = 1
					AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
				*/
				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
				-----------------------------------------------------------------		
                            SET @sLoopExpTypeStart = 1;

				-----------------------------------------------------------------
				-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
                            WHILE ( @sLoopExpTypeStart <= 1
                                    AND @sDeduct_ExpCompareCount > 0
                                  )
                                BEGIN
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;

					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointMix ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkMix - b.wDrinkMixSettle ) ,
                                                    e.wDeductPointRatio AS wDeductPointRatio ,
                                                    e.wDeductCardExpRatio AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    'BONUS_POINT'
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                            WHERE   b.wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                    TRUNCATE TABLE #sLoopExpDtl;

					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wExpTypeDeductPriority ,
                                              wType ,
                                              wExpGroup
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    wExpTypeDeductPriority ,
                                                    e.wType ,
                                                    e.wExpGroup
                                            FROM    #sExpSummaryList e
                                            WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'CUR_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wExpGroup <> 'UO'
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wExpTypeDeductPriority ,
                                                    e.wPriority ,
                                                    e.wRecordRID;

					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;

                                    SET @sLoopPointCommStart = 1;

                                    WHILE ( @sLoopPointCommStart <= @sLoopPointCommCount )
                                        BEGIN
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointMix = wPointMix ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;

                                            SET @sPointMixRemain = @sPointMix;
						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );

						--SET @sLoopExpDtlStart = 1				
                                            WHILE ( @sLoopExpDtlStart <= @sLoopExpDtlCount )
                                                BEGIN
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                            @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpTypeDeductPriority = wExpTypeDeductPriority ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;

							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    SET @sCardExp_PointRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio
                                                                                      ELSE 1
                                                                                 END );
                                                    SET @sCardExp_ExpRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio
                                                                                    ELSE 1
                                                                               END );

							------------------------------------
                                                    IF ( @sPointMixRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;

							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
								--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
                                                            SET @sExpFinalRate = 1;
                                                        END;

                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;

							------------------------------------
                                                    IF ( @sPointMixRemain > 0
                                                         AND @sExpShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointMixRemain = @sPointMixRemain;
                                                            SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare
                                                                                             ELSE @sPointMixRemain
                                                                                        END );

                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                            WHERE   wRID = @sPointRid;

                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

                                                            SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                            SET @sPointMixRemain = ROUND(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
                                                        END;
									---
                                                    ELSE
                                                        IF ( @sPointMixRemain > 0
                                                             AND @sExpNonShare > 0
                                                           )
                                                            BEGIN
                                                                SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio;
                                                                SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                                SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                 ELSE @sPointMixRemain
                                                                                            END );

                                                                UPDATE  #sExpSummaryList
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                         ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                    END )
                                                                WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                UPDATE  #sPointSummaryList
                                                                SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                WHERE   wRID = @sPointRid;

                                                                UPDATE  #sLoopExpDtl
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                WHERE   wRID = @sExpRid;

                                                                SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                                SET @sPointMixRemain = ROUND(@sPointMixRemain / @sPointFinalRatio, 10);
                                                            END;

							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;

						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;

					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
                                END;

			---
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
				--select * from #sRollCommissionDtlSum
                        END;

                        BEGIN /* Step 05C1 Point 4 - 贈送積分扣(永利用大) */
                            TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;
                            WITH    ctePoint
                                      AS ( SELECT   b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD ,	-- 1:1 or 8折 (for global point)
                                                    0 AS wNonSharePointHKD ,
                                                    0 AS wPointNotAllowToDeductCardExp
                                           FROM     #sPointSummaryList b
                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                               AND cl.wToCurr = 'HKD'
                                           WHERE    wType IN ( 'BONUS_POINT' )
                                                    AND ( b.wDrinkShare - b.wDrinkShareSettle ) > 0
                                                    AND b.wLocationGrp = @sLoopComboLocationGrp
                                                    AND ( ( b.wExpirePeriod = @pYearMth
                                                            AND @sLoopPointTypeCount = 1
                                                          )
                                                          OR ( b.wExpirePeriod > @pYearMth
                                                               AND @sLoopPointTypeCount = 2
                                                             )
                                                        )
                                           GROUP BY b.wAgentCodeIn ,
                                                    b.wLocationGrp
                                         ),
                                    cteExp
                                      AS ( SELECT   e.wAgentCodeIn ,
                                                    e.wLocationGrp ,
                                                    0 AS wShareExpHKD ,
                                                    SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wNonShareExpHKD ,
                                                    0 AS wCardExp
                                           FROM     #sExpSummaryList e
                                                    INNER JOIN ( SELECT wAgentCodeIn
                                                                 FROM   ctePoint
                                                                 GROUP BY wAgentCodeIn
                                                               ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                           WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND e.wExpGroup != 'UO'
                                                    AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                           GROUP BY e.wAgentCodeIn ,
                                                    e.wLocationGrp
                                         )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wSharePointHKD ,
                                          wNonSharePointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wSharePointHKD_OS ,
                                          wNonSharePointHKD_OS ,
                                          wPointNotAllowToDeductCardExp
                                        )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wSharePointHKD ,
                                                p.wNonSharePointHKD ,
                                                ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                0 AS wSharePointHKD_OS ,
                                                0 AS wNonSharePointHKD_OS ,
                                                wPointNotAllowToDeductCardExp
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp
				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
		 --select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
		--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

				-----------------------------------------------------------------
                            SET @sLoopExpTypeStart = 1;
				-----------------------------------------------------------------
				-- 通用積分 - Expense (永利消費) (負積分 + 前欠消費 + 本月消費)
                            WHILE @sLoopExpTypeStart <= 1
                                AND @sDeduct_ExpCompareCount > 0
                                BEGIN
				
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;
					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointShare ,
                                              wPointNonShare ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
                                            )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                    0 AS wPointNonShare ,
                                                    1 AS wDeductPointRatio ,
                                                    1 AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    b.wType
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                                                                                AND ( ( b.wExpirePeriod = @pYearMth
                                                                                                        AND @sLoopPointTypeCount = 1
                                                                                                      )
                                                                                                      OR ( b.wExpirePeriod > @pYearMth
                                                                                                           AND @sLoopPointTypeCount = 2
                                                                                                         )
                                                                                                    )
                                            WHERE   b.wType IN ( 'BONUS_POINT' )
                                                    AND ( b.wDrinkShare - b.wDrinkShareSettle ) > 0
                                                    AND ( (@sLoopExpTypeStart = 1
                                                          AND e.wSharePointHKD > 0
                                                          AND e.wNonShareExpHKD > 0)
                                                        )	-- 用通用積分扣永利消費							
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                    TRUNCATE TABLE #sLoopExpDtl;			
					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wType ,
                                              wExpGroup
                                            )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    0 AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    e.wType ,
                                                    ''
                                            FROM    #sExpSummaryList e
                                            WHERE   --e.wAgentCodeIn = @sPointAgentCodeIn AND e.wLocationGrp  = @sLoopComboDecLocationGrp
                                                    e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND e.wExpGroup != 'UO'
                                                    AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                    AND ( e.wExpTypeDeductPriority = 2 )	-- hardcode get ExpNonShare
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wPriority ,
                                                    e.wRecordRID;
					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

		--select @sLoopExpTypeStart
		--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
		--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;
                                    SET @sLoopPointCommStart = 1;
                                    WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                        BEGIN
				
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointShare = wPointShare ,
                                                    @sPointNonShare = wPointNonShare ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;
                                            SET @sPointShareRemain = @sPointShare;
                                            SET @sPointNonShareRemain = @sPointNonShare;

						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );
						--SET @sLoopExpDtlStart = 1
                                            WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                BEGIN		
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    IF ( @sPointShareRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;						
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
                                                            SET @sExpFinalRate = 1;
                                                        END;						
                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio; 
							------------------------------------
                                                    IF ( @sPointShareRemain > 0
                                                         AND @sExpNonShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                            SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                             ELSE @sPointShareRemain
                                                                                        END );
                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                            WHERE   wRID = @sExpRid;	
										
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct / @sPointFinalRatio
                                                            WHERE   wRID = @sPointRid;
                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                            WHERE   wRID = @sExpRid;
                                                            SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                            SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);
                                                        END;
							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;			
						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;
					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                END;
			
                        END;
        
                        BEGIN /* Step 05C1 Point 5 - 贈送積分扣(本月卡消費) */ 
                            TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;
                            WITH    ctePoint
                                      AS ( SELECT   b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    SUM(( b.wDrinkMix - b.wDrinkMixSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
                                           FROM     #sPointSummaryList b
                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                               AND cl.wToCurr = 'HKD'
                                           WHERE    wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                                    AND b.wLocationGrp = @sLoopComboLocationGrp
                                           GROUP BY b.wAgentCodeIn ,
                                                    b.wLocationGrp
                                         ),
                                    cteExp
                                      AS ( SELECT   e.wAgentCodeIn ,
                                                    e.wLocationGrp ,
                                                    SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wShareExpHKD ,
                                                    SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wNonShareExpHKD ,
                                                    SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                               ELSE 0
                                                          END )) AS wCardExp
                                           FROM     #sExpSummaryList e
                                                    INNER JOIN ( SELECT wAgentCodeIn
                                                                 FROM   ctePoint
                                                                 GROUP BY wAgentCodeIn
                                                               ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                           WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wExpGroup = 'UO'
                                           GROUP BY e.wAgentCodeIn ,
                                                    e.wLocationGrp
                                         )
                                INSERT  INTO #sDeduct_ExpCompareList
                                        ( wAgentCodeIn ,
                                          wLocationGrp ,
                                          wMixPointHKD ,
                                          wTotalPointHKD ,
                                          wShareExpHKD ,
                                          wNonShareExpHKD ,
                                          wTotalExpHKD ,
                                          wCardExpHKD ,
                                          wTotalCardExpHKD ,
                                          wDeductCardExpRatio ,
                                          wMixPointHKD_OS
					                    )
                                        SELECT  p.wAgentCodeIn ,
                                                p.wLocationGrp ,
                                                p.wMixPointHKD ,
                                                p.wMixPointHKD AS wTotalPointHKD ,
                                                e.wShareExpHKD ,
                                                e.wNonShareExpHKD ,
                                                ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                wCardExp AS wCardExpHKD ,
                                                wCardExp AS wTotalCardExpHKD ,
                                                0 AS wDeductCardExpRatio ,
                                                ( CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD
                                                       ELSE 0
                                                  END ) AS wMixPointHKD_OS
                                        FROM    ctePoint p
                                                INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp

				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
                            UPDATE  p
                            SET     wDeductPointRatio = ( CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1
                                                               ELSE @sDeductCardExpRatio
                                                          END ) ,
                                    wDeductCardExpRatio = ( CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio
                                                                 ELSE 1
                                                            END )
                            FROM    #sDeduct_ExpCompareList p;

				---
                            UPDATE  p
                            SET     wDeductPointRatio = @sDeductCardExpRatio ,
                                    wDeductCardExpRatio = 1
                            FROM    #sDeduct_ExpCompareList p
                            WHERE   p.wDeductPointRatio = 1
                                    AND ( ( p.wMixPointHKD_OS * p.wDeductPointRatio ) - ( p.wTotalCardExpHKD * wDeductCardExpRatio ) ) < 0;

				---
                            SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                    FROM    #sDeduct_ExpCompareList
                                                                  ), 0);
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
				-----------------------------------------------------------------		
                            SET @sLoopExpTypeStart = 1;

				-----------------------------------------------------------------
				-- 贈送積分 - 卡消費 [卡消費 And 通用>永利]	
                            WHILE ( @sLoopExpTypeStart <= 1
                                    AND @sDeduct_ExpCompareCount > 0
                                  )
                                BEGIN
					----- Commission ---------------------------------------
                                    TRUNCATE TABLE #sLoopPointComm;

					-----
                                    INSERT  INTO #sLoopPointComm
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wLocationGrp ,
                                              wPointMix ,
                                              wDeductPointRatio ,
                                              wDeductCardExpRatio ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wType
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                    b.wRID ,
                                                    b.wAgentCodeIn ,
                                                    b.wLocationGrp ,
                                                    ( b.wDrinkMix - b.wDrinkMixSettle ) ,
                                                    e.wDeductPointRatio AS wDeductPointRatio ,
                                                    e.wDeductCardExpRatio AS wDeductCardExpRatio ,
                                                    b.wCurrCode ,
                                                    b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                    'BONUS_POINT'
                                            FROM    #sDeduct_ExpCompareList e
                                                    INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                       AND b.wLocationGrp = e.wLocationGrp
                                                    LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                AND sscpl.wType = 'POINT'
                                                                                                AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                AND sscpl.wCurrCode = b.wCurrCode
                                            WHERE   b.wType = 'BONUS_POINT'
                                                    AND ( b.wDrinkMix - b.wDrinkMixSettle ) > 0
                                            ORDER BY b.wAgentCodeIn ,
                                                    b.wExpirePeriod ,
                                                    b.wPriority ,
                                                    ISNULL(sscpl.wPriority, 9);

					----- Expense ---------------------------------------
					-- [卡消費 And 通用>永利]	
                                    TRUNCATE TABLE #sLoopExpDtl;

					-----
                                    INSERT  INTO #sLoopExpDtl
                                            ( wRowID ,
                                              wRID ,
                                              wAgentCodeIn ,
                                              wExpShare ,
                                              wExpNonShare ,
                                              wExpShareSettle ,
                                              wExpNonShareSettle ,
                                              wDrinkGrp ,
                                              wCurrCode ,
                                              wFxRate ,
                                              wLocationGrp ,
                                              wExpTypeDeductPriority ,
                                              wType ,
                                              wExpGroup
						                    )
                                            SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                    e.wRID ,
                                                    e.wAgentCodeIn ,
                                                    ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                    ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                    0 AS wExpShareSettle ,
                                                    0 AS wExpNonShareSettle ,
                                                    e.wDrinkGrp AS wDrinkGrp ,
                                                    e.wCurrCode ,
                                                    e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                    e.wLocationGrp ,
                                                    wExpTypeDeductPriority ,
                                                    e.wType ,
                                                    e.wExpGroup
                                            FROM    #sExpSummaryList e
                                            WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                        FROM    #sDeduct_ExpCompareList )
                                                    AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                    AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                    AND e.wFreeExp = 'N'
                                                    AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                    AND e.wExpGroup = 'UO'
                                            ORDER BY e.wAgentCodeIn ,
                                                    e.wExpTypeDeductPriority ,
                                                    e.wPriority ,
                                                    e.wRecordRID;

					-----
                                    SELECT  @sLoopExpDtlCount = COUNT(*)
                                    FROM    #sLoopExpDtl;

					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                    SELECT  @sLoopPointCommCount = COUNT(*)
                                    FROM    #sLoopPointComm;

                                    SET @sLoopPointCommStart = 1;

                                    WHILE ( @sLoopPointCommStart <= @sLoopPointCommCount )
                                        BEGIN
                                            SELECT  @sPointRid = wRID ,
                                                    @sPointAgentCodeIn = wAgentCodeIn ,
                                                    @sPointMix = wPointMix ,
                                                    @sPointLocationGrp = wLocationGrp ,
                                                    @sCardExp_PointRatio = wDeductPointRatio ,
                                                    @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                    @sPointCurrCode = wCurrCode ,
                                                    @sPointType = LTRIM(RTRIM(wType))
                                            FROM    #sLoopPointComm
                                            WHERE   wRowID = @sLoopPointCommStart;

                                            SET @sPointMixRemain = @sPointMix;
						-----------------------------------------------------
                                            SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                wRowID
                                                                      FROM      #sLoopExpDtl
                                                                      WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                      ORDER BY  wRowID
                                                                    );

						--SET @sLoopExpDtlStart = 1				
                                            WHILE ( @sLoopExpDtlStart <= @sLoopExpDtlCount )
                                                BEGIN
                                                    SELECT  @sExpRid = wRID ,
                                                            @sExpAgentCodeIn = wAgentCodeIn ,
                                                            @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                            @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                            @sExpDrinkGrp = wDrinkGrp ,
                                                            @sExpCurrCode = wCurrCode ,
                                                            @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                            @sExpLocationGrp = wLocationGrp ,
                                                            @sExpTypeDeductPriority = wExpTypeDeductPriority ,
                                                            @sExpType = LTRIM(RTRIM(wType)) ,
                                                            @sExpGroup = wExpGroup
                                                    FROM    #sLoopExpDtl b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = @sPointCurrCode
                                                    WHERE   wRowID = @sLoopExpDtlStart;

							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                    SET @sDrinkNormalDeduct = 0;
							------------------------------------
                                                    SET @sCardExp_PointRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio
                                                                                      ELSE 1
                                                                                 END );
                                                    SET @sCardExp_ExpRatio = ( CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio
                                                                                    ELSE 1
                                                                               END );

							------------------------------------
                                                    IF ( @sPointMixRemain = 0
                                                         OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                       )
                                                        BREAK;

							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                    IF ( @sPointCurrCode = @sExpCurrCode )
                                                        BEGIN
								--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
                                                            SET @sExpFinalRate = 1;
                                                        END;

                                                    SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;

							------------------------------------
                                                    IF ( @sPointMixRemain > 0
                                                         AND @sExpShare > 0
                                                       )
                                                        BEGIN
                                                            SET @sPointMixRemain = @sPointMixRemain;
                                                            SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                            SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare
                                                                                             ELSE @sPointMixRemain
                                                                                        END );

                                                            UPDATE  #sExpSummaryList
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
                                                            UPDATE  #sPointSummaryList
                                                            SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                            WHERE   wRID = @sPointRid;

                                                            UPDATE  #sLoopExpDtl
                                                            SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                               ELSE ( @sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio ) / @sExpFinalRate
                                                                                                          END )
                                                            WHERE   wRID = @sExpRid;

                                                            SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                            SET @sPointMixRemain = ROUND(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
                                                        END;
									---
                                                    ELSE
                                                        IF ( @sPointMixRemain > 0
                                                             AND @sExpNonShare > 0
                                                           )
                                                            BEGIN
                                                                SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio;
                                                                SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
                                                                SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                 ELSE @sPointMixRemain
                                                                                            END );

                                                                UPDATE  #sExpSummaryList
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointMixRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                         ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                    END )
                                                                WHERE   wRID = @sExpRid;

								--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                UPDATE  #sPointSummaryList
                                                                SET     wDrinkMixSettle = wDrinkMixSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                WHERE   wRID = @sPointRid;

                                                                UPDATE  #sLoopExpDtl
                                                                SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                WHERE   wRID = @sExpRid;

                                                                SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
                                                                SET @sPointMixRemain = ROUND(@sPointMixRemain / @sPointFinalRatio, 10);
                                                            END;

							---
                                                    SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                END;

						---
                                            SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                        END;

					---
                                    SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                END;
			
                        END;

                        SET @sLoopComboStart = @sLoopComboStart + 1;
                    END;
	
                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-05C1-END';
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
		--------------------------------------------------------------------------------------
		/***************************************************
		step 05D1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D1 Point 1 - 過期積分#2 扣(負積分 + 前欠消費)
				  -> Step 05D1 Point 2 - 過期積分#2 扣(前欠卡消費)
				  -> Step 05D1 Point 3 - 過期積分#2 扣(本月消費 + B分消費)
				  -> Step 05D1 Point 4 - 過期積分#2 扣(永利用大)
				  -> Step 05D1 Point 5 - 過期積分#2 扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)

		step 05D2 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D2 Point 1 - 未過期積分#2 扣(負積分 + 前欠消費) 
				  -> Step 05D2 Point 2 - 未過期積分#2 扣(前欠卡消費)
				  -> Step 05D2 Point 3 - 未過期積分#2 扣(本月消費 + B分消費) 
				  -> Step 05D2 Point 4 - 未過期積分#2 扣(永利用大) 
				  -> Step 05D2 Point 5 - 未過期積分#2 扣(本月卡消費) 
					 (base on wDrinkDeductPriority) (通用>永利)		 				
		****************************************************/
		--------------------------------------------------------------------------------------
                SET @sLoopPointTypeCount = 1; -- 1 = "本月過期分" || 2 = "未過期積分"
                WHILE ( @sLoopPointTypeCount <= 2 )
                    BEGIN
                        UPDATE  gp
                        SET     wSrcSeqId = NULL
                        FROM    #sLocationGrpPriorityList gp;
	
                        UPDATE  gp
                        SET     wSrcSeqId = gp2.wSrcSeqId
                        FROM    #sLocationGrpPriorityList gp
                                INNER JOIN ( SELECT ( ROW_NUMBER() OVER ( ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority ) ) AS wSrcSeqId ,
                                                    wRowId
                                             FROM   #sLocationGrpPriorityList gp
                                             WHERE  wComboType IN ( 'LC', 'GC-GP' )
                                           ) AS gp2 ON gp2.wRowId = gp.wRowId;
	
			---
                        SELECT  @sLoopComboCount = COUNT(*)
                        FROM    #sLocationGrpPriorityList
                        WHERE   wComboType IN ( 'LC', 'GC-GP' );
	
                        SET @sLoopComboStart = 1;
	
                        WHILE @sLoopComboStart <= @sLoopComboCount
                            BEGIN
                                SELECT  @sLoopComboType = wComboType ,
                                        @sLoopIsGlobalDeduct = wIsGlobalDeduct ,
                                        @sLoopComboLocationGrp = wLocationGrp ,
                                        @sLoopComboDecLocationGrp = wDeductLocationGrp ,
                                        @sLoopComboPointDeductRatio = wDeLocGlobalPointDeductRatio
                                FROM    #sLocationGrpPriorityList
                                WHERE   wSrcSeqId = @sLoopComboStart;
	
                                BEGIN /* Point 1 - (過期積分(1), 未過期積分(2))扣(負積分 + 前欠消費) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD , -- 1:1 or 8折 (for global point)
                                                            SUM(( b.wDrinkNonShare - b.wDrinkNonShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD ,
                                                            SUM(( CASE WHEN b.wAllowToDeductCardExp = 'N' THEN ( b.wDrinkShare - b.wDrinkShareSettle )
                                                                       ELSE 0
                                                                  END ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'BF_EXP', 'NEGPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wExpGroup <> 'UO'
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
						                        )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        ( CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD
                                                               ELSE 0
                                                          END ) AS wSharePointHKD_OS ,
                                                        ( CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD
                                                               ELSE 0
                                                          END ) AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn;

					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
					-----------------------------------------------------------------		
                                    SET @sLoopExpTypeStart = 1;
	
					-----------------------------------------------------------------
					-- 過期積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
                                    WHILE @sLoopExpTypeStart <= 3
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						--PRINT 'LOOP'
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
	
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType ,
                                                      wDrinkGrp
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType ,
                                                            b.wDrinkGrp
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND ( ( @sLoopExpTypeStart = 1
                                                                    AND e.wSharePointHKD > 0
                                                                    AND e.wShareExpHKD > 0
                                                                  )
                                                                  OR ( @sLoopExpTypeStart = 2
                                                                       AND e.wNonSharePointHKD > 0
                                                                       AND e.wNonShareExpHKD > 0
                                                                     )
                                                                  OR ( @sLoopExpTypeStart = 3
                                                                       AND b.wAllowToDeductCardExp = 'Y'
                                                                       AND e.wSharePointHKD > 0
                                                                       AND e.wTotalCardExpHKD > 0
                                                                     )
                                                                )
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);
	
						----- Expense ---------------------------------------
						-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;
	
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            wExpGroup
                                                    FROM    #sExpSummaryList e
                                                    WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'BF_EXP', 'NEGPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = @sLoopExpTypeStart )
                                                            AND e.wExpGroup <> 'UO'
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wExpTypeDeductPriority ,
                                                            e.wPriority ,
                                                            e.wRecordRID;
	
						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;
	
						--select @sLoopExpTypeStart
						--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
						--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
	
                                            SET @sLoopPointCommStart = 1;
	
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType)) ,
                                                            @sPointDrinkGrp = wDrinkGrp
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
	
							--select @sLoopPointCommStart
							--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;
							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
	
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                                    @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
	
								--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
	
								------------------------------------
                                                            IF ( ( @sPointShareRemain + @sPointNonShareRemain ) = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;
	
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;
	
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;
	
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
										--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
	
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                    WHERE   wRID = @sPointRid;
	
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
                                                                END;
										---
                                                            ELSE
                                                                IF ( @sPointNonShareRemain > 0
                                                                     AND @sExpNonShare > 0
                                                                   )
                                                                    BEGIN
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio;
                                                                        SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
                                                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                         ELSE @sPointNonShareRemain
                                                                                                    END );
	
                                                                        UPDATE  #sExpSummaryList
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                                 ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                            END )
                                                                        WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                        UPDATE  #sPointSummaryList
                                                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                        WHERE   wRID = @sPointRid;
	
                                                                        UPDATE  #sLoopExpDtl
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
                                                                        SET @sPointNonShareRemain = ROUND(@sPointNonShareRemain / @sPointFinalRatio, 10);
                                                                    END;
	
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;
	
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
	
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
					--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
                                END;

                                BEGIN /* Point 2 - (過期積分(1), 未過期積分(2))扣(前欠卡消費) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD , -- 1:1 or 8折 (for global point)
                                                            SUM(( b.wDrinkNonShare - b.wDrinkNonShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD ,
                                                            SUM(( CASE WHEN b.wAllowToDeductCardExp = 'N' THEN ( b.wDrinkShare - b.wDrinkShareSettle )
                                                                       ELSE 0
                                                                  END ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'BF_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wExpGroup = 'UO'
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
						                        )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        ( CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD
                                                               ELSE 0
                                                          END ) AS wSharePointHKD_OS ,
                                                        ( CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD
                                                               ELSE 0
                                                          END ) AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp
	
					-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
                                    UPDATE  p
                                    SET     wDeductPointRatio = ( CASE WHEN ( p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp ) >= p.wTotalCardExpHKD THEN 1
                                                                       ELSE @sDeductCardExpRatio
                                                                  END ) ,
                                            wDeductCardExpRatio = ( CASE WHEN ( p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp ) >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio
                                                                         ELSE 1
                                                                    END )
                                    FROM    #sDeduct_ExpCompareList p;
	
					---
                                    UPDATE  p
                                    SET     wDeductPointRatio = @sDeductCardExpRatio ,
                                            wDeductCardExpRatio = 1
                                    FROM    #sDeduct_ExpCompareList p
                                    WHERE   p.wDeductPointRatio = 1
                                            AND ( ( p.wMixPointHKD_OS * p.wDeductPointRatio ) - ( p.wTotalCardExpHKD * wDeductCardExpRatio ) ) < 0;
	
					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
					--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
					--select * from #sDeduct_ExpCompareList;
					--PRINT 'LOOP BEFORE'
					-----------------------------------------------------------------		
                                    SET @sLoopExpTypeStart = 1;
	
					-----------------------------------------------------------------
					-- 積分 - 卡消費 [卡消費 And 通用>永利]	
                                    WHILE @sLoopExpTypeStart <= 3
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						--PRINT 'LOOP'
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
	
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType ,
                                                      wDrinkGrp
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType ,
                                                            b.wDrinkGrp
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND ( ( @sLoopExpTypeStart = 1
                                                                    AND e.wSharePointHKD > 0
                                                                    AND e.wShareExpHKD > 0
                                                                  )
                                                                  OR ( @sLoopExpTypeStart = 2
                                                                       AND e.wNonSharePointHKD > 0
                                                                       AND e.wNonShareExpHKD > 0
                                                                     )
                                                                  OR ( @sLoopExpTypeStart = 3
                                                                       AND b.wAllowToDeductCardExp = 'Y'
                                                                       AND e.wSharePointHKD > 0
                                                                       AND e.wTotalCardExpHKD > 0
                                                                     )
                                                                )
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);
	
						----- Expense ---------------------------------------
						-- [卡消費 And 通用>永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;
	
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            wExpGroup
                                                    FROM    #sExpSummaryList e
                                                    WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'BF_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = @sLoopExpTypeStart )
                                                            AND e.wExpGroup = 'UO'
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wExpTypeDeductPriority ,
                                                            e.wPriority ,
                                                            e.wRecordRID;
	
						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;
	
						--select @sLoopExpTypeStart
						--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
						--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
	
                                            SET @sLoopPointCommStart = 1;
	
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType)) ,
                                                            @sPointDrinkGrp = wDrinkGrp
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
	
							--select @sLoopPointCommStart
							--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;
							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
	
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
	
								--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
	
								------------------------------------
                                                            IF ( ( @sPointShareRemain + @sPointNonShareRemain ) = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;
	
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;
	
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;
	
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
										--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
	
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpShareSettle = wExpShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                    WHERE   wRID = @sPointRid;
	
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpShareSettle = wExpShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;
	
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
                                                                END;
										---
                                                            ELSE
                                                                IF ( @sPointNonShareRemain > 0
                                                                     AND @sExpNonShare > 0
                                                                   )
                                                                    BEGIN
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio;
                                                                        SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
                                                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                         ELSE @sPointNonShareRemain
                                                                                                    END );
	
                                                                        UPDATE  #sExpSummaryList
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                        UPDATE  #sPointSummaryList
                                                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                        WHERE   wRID = @sPointRid;
	
                                                                        UPDATE  #sLoopExpDtl
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
                                                                        SET @sPointNonShareRemain = ROUND(@sPointNonShareRemain / @sPointFinalRatio, 10);
                                                                    END;
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;
	
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
	
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;

                                END;

                                BEGIN /* Point 3 - (過期積分(1), 未過期積分(2))扣(本月消費 + B分消費) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD , -- 1:1 or 8折 (for global point)
                                                            SUM(( b.wDrinkNonShare - b.wDrinkNonShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD ,
                                                            SUM(( CASE WHEN b.wAllowToDeductCardExp = 'N' THEN ( b.wDrinkShare - b.wDrinkShareSettle )
                                                                       ELSE 0
                                                                  END ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'CUR_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wExpGroup <> 'UO'
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
						                        )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        ( CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD
                                                               ELSE 0
                                                          END ) AS wSharePointHKD_OS ,
                                                        ( CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD
                                                               ELSE 0
                                                          END ) AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn;

					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
					-----------------------------------------------------------------		
                                    SET @sLoopExpTypeStart = 1;
	
					-----------------------------------------------------------------
					-- 過期積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
                                    WHILE @sLoopExpTypeStart <= 3
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						--PRINT 'LOOP'
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
	
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType ,
                                                      wDrinkGrp
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType ,
                                                            b.wDrinkGrp
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND ( ( @sLoopExpTypeStart = 1
                                                                    AND e.wSharePointHKD > 0
                                                                    AND e.wShareExpHKD > 0
                                                                  )
                                                                  OR ( @sLoopExpTypeStart = 2
                                                                       AND e.wNonSharePointHKD > 0
                                                                       AND e.wNonShareExpHKD > 0
                                                                     )
                                                                  OR ( @sLoopExpTypeStart = 3
                                                                       AND b.wAllowToDeductCardExp = 'Y'
                                                                       AND e.wSharePointHKD > 0
                                                                       AND e.wTotalCardExpHKD > 0
                                                                     )
                                                                )
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);
	
						----- Expense ---------------------------------------
						-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;
	
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            wExpGroup
                                                    FROM    #sExpSummaryList e
                                                    WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'CUR_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = @sLoopExpTypeStart )
                                                            AND e.wExpGroup <> 'UO'
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wExpTypeDeductPriority ,
                                                            e.wPriority ,
                                                            e.wRecordRID;
	
						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;
	
						--select @sLoopExpTypeStart
						--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
						--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
	
                                            SET @sLoopPointCommStart = 1;
	
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType)) ,
                                                            @sPointDrinkGrp = wDrinkGrp
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
	
							--select @sLoopPointCommStart
							--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;
							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
	
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpShare_Org = ( wExpShare - wExpShareSettle ) ,
                                                                    @sExpNonShare_Org = ( wExpNonShare - wExpNonShareSettle ) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
	
								--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
	
								------------------------------------
                                                            IF ( ( @sPointShareRemain + @sPointNonShareRemain ) = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;
	
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;
	
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;
	
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
										--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
	
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                    WHERE   wRID = @sPointRid;
	
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpShareSettle = wExpShareSettle + ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare_Org
                                                                                                                       ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                  END )
                                                                    WHERE   wRID = @sExpRid;
	
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
                                                                END;
										---
                                                            ELSE
                                                                IF ( @sPointNonShareRemain > 0
                                                                     AND @sExpNonShare > 0
                                                                   )
                                                                    BEGIN
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio;
                                                                        SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
                                                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                         ELSE @sPointNonShareRemain
                                                                                                    END );
	
                                                                        UPDATE  #sExpSummaryList
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare_Org
                                                                                                                                 ELSE ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                                                                            END )
                                                                        WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                        UPDATE  #sPointSummaryList
                                                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                        WHERE   wRID = @sPointRid;
	
                                                                        UPDATE  #sLoopExpDtl
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
                                                                        SET @sPointNonShareRemain = ROUND(@sPointNonShareRemain / @sPointFinalRatio, 10);
                                                                    END;
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;
	
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
	
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
					--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
                                END;
			
                                BEGIN /* Point 4 - (過期積分(1), 未過期積分(2))扣(永利用大) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD ,	-- 1:1 or 8折 (for global point)
                                                            0 AS wNonSharePointHKD ,
                                                            0 AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare - b.wDrinkShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            0 AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            0 AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND e.wExpGroup != 'UO'
                                                            AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
                                                )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        0 AS wSharePointHKD_OS ,
                                                        0 AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp
					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
			 --select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

					-----------------------------------------------------------------
                                    SET @sLoopExpTypeStart = 1;
					-----------------------------------------------------------------
					-- 通用積分 - Expense (永利消費) (負積分 + 前欠消費 + 本月消費)
                                    WHILE @sLoopExpTypeStart <= 1
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType
                                                    )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            0 AS wPointNonShare ,
                                                            1 AS wDeductPointRatio ,
                                                            1 AS wDeductCardExpRatio ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare - b.wDrinkShareSettle ) > 0
                                                            AND ( (@sLoopExpTypeStart = 1
                                                                  AND e.wSharePointHKD > 0
                                                                  AND e.wNonShareExpHKD > 0)
                                                                )	-- 用通用積分扣永利消費	
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);

						----- Expense ---------------------------------------
						-- [負積分>前欠消費>本月消費 And 通用>永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;			
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
                                                    )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            0 AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            ''
                                                    FROM    #sExpSummaryList e
                                                    WHERE   --e.wAgentCodeIn = @sPointAgentCodeIn AND e.wLocationGrp  = @sLoopComboDecLocationGrp
                                                            e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND e.wExpGroup != 'UO'
                                                            AND ( e.wExpNonShare - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = 2 )	-- hardcode get ExpNonShare
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wPriority ,
                                                            e.wRecordRID;

						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;

			--select @sLoopExpTypeStart
			--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
			--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
                                            SET @sLoopPointCommStart = 1;
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
				
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType))
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;

							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN		
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
								------------------------------------
                                                            IF ( @sPointShareRemain = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;						
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;						
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio; 
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpNonShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;	
										
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct / @sPointFinalRatio
                                                                    WHERE   wRID = @sPointRid;
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);
                                                                END;
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;			
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;

                                END;

                                BEGIN /* Point 5 - (過期積分(1), 未過期積分(2))扣(本月卡消費) */
                                    TRUNCATE TABLE #sDeduct_ExpCompareList
					-- Create #sDeduct_ExpCompareList
					;
                                    WITH    ctePoint
                                              AS ( SELECT   b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            SUM(( b.wDrinkShare - b.wDrinkShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD , -- 1:1 or 8折 (for global point)
                                                            SUM(( b.wDrinkNonShare - b.wDrinkNonShareSettle ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD ,
                                                            SUM(( CASE WHEN b.wAllowToDeductCardExp = 'N' THEN ( b.wDrinkShare - b.wDrinkShareSettle )
                                                                       ELSE 0
                                                                  END ) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
                                                   FROM     #sPointSummaryList b
                                                            LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                       AND cl.wToCurr = 'HKD'
                                                   WHERE    wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND b.wLocationGrp = @sLoopComboLocationGrp
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                   GROUP BY b.wAgentCodeIn ,
                                                            b.wLocationGrp
                                                 ),
                                            cteExp
                                              AS ( SELECT   e.wAgentCodeIn ,
                                                            e.wLocationGrp ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup != 'UO' THEN ( e.wExpNonShare - e.wExpNonShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wNonShareExpHKD ,
                                                            SUM(( CASE WHEN e.wExpGroup = 'UO' THEN ( e.wExpShare - e.wExpShareSettle ) * e.wFxRateLocalToHKD_Exp
                                                                       ELSE 0
                                                                  END )) AS wCardExp
                                                   FROM     #sExpSummaryList e
                                                            INNER JOIN ( SELECT wAgentCodeIn
                                                                         FROM   ctePoint
                                                                         GROUP BY wAgentCodeIn
                                                                       ) p ON p.wAgentCodeIn = e.wAgentCodeIn
                                                   WHERE    e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wExpGroup = 'UO'
                                                   GROUP BY e.wAgentCodeIn ,
                                                            e.wLocationGrp
                                                 )
                                        INSERT  INTO #sDeduct_ExpCompareList
                                                ( wAgentCodeIn ,
                                                  wLocationGrp ,
                                                  wSharePointHKD ,
                                                  wNonSharePointHKD ,
                                                  wTotalPointHKD ,
                                                  wShareExpHKD ,
                                                  wNonShareExpHKD ,
                                                  wTotalExpHKD ,
                                                  wCardExpHKD ,
                                                  wTotalCardExpHKD ,
                                                  wDeductCardExpRatio ,
                                                  wSharePointHKD_OS ,
                                                  wNonSharePointHKD_OS ,
                                                  wPointNotAllowToDeductCardExp
						                        )
                                                SELECT  p.wAgentCodeIn ,
                                                        p.wLocationGrp ,
                                                        p.wSharePointHKD ,
                                                        p.wNonSharePointHKD ,
                                                        ( p.wSharePointHKD + p.wNonSharePointHKD ) AS wTotalPointHKD ,
                                                        e.wShareExpHKD ,
                                                        e.wNonShareExpHKD ,
                                                        ( e.wShareExpHKD + e.wNonShareExpHKD ) AS wTotalExpHKD ,
                                                        wCardExp AS wCardExpHKD ,
                                                        wCardExp AS wTotalCardExpHKD ,
                                                        0 AS wDeductCardExpRatio ,
                                                        ( CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD
                                                               ELSE 0
                                                          END ) AS wSharePointHKD_OS ,
                                                        ( CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD
                                                               ELSE 0
                                                          END ) AS wNonSharePointHKD_OS ,
                                                        wPointNotAllowToDeductCardExp
                                                FROM    ctePoint p
                                                        INNER JOIN cteExp e ON e.wAgentCodeIn = p.wAgentCodeIn; --and e.wLocationGrp = p.wLocationGrp
	
					-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
                                    UPDATE  p
                                    SET     wDeductPointRatio = ( CASE WHEN ( p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp ) >= p.wTotalCardExpHKD THEN 1
                                                                       ELSE @sDeductCardExpRatio
                                                                  END ) ,
                                            wDeductCardExpRatio = ( CASE WHEN ( p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp ) >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio
                                                                         ELSE 1
                                                                    END )
                                    FROM    #sDeduct_ExpCompareList p;
	
					---
                                    UPDATE  p
                                    SET     wDeductPointRatio = @sDeductCardExpRatio ,
                                            wDeductCardExpRatio = 1
                                    FROM    #sDeduct_ExpCompareList p
                                    WHERE   p.wDeductPointRatio = 1
                                            AND ( ( p.wMixPointHKD_OS * p.wDeductPointRatio ) - ( p.wTotalCardExpHKD * wDeductCardExpRatio ) ) < 0;
	
					---
                                    SET @sDeduct_ExpCompareCount = ISNULL(( SELECT  COUNT(*)
                                                                            FROM    #sDeduct_ExpCompareList
                                                                          ), 0);
					---
					--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
					--select * from #sDeduct_ExpCompareList;
					--PRINT 'LOOP BEFORE'
					-----------------------------------------------------------------		
                                    SET @sLoopExpTypeStart = 1;
	
					-----------------------------------------------------------------
					-- 積分 - 卡消費 [卡消費 And 通用>永利]	
                                    WHILE @sLoopExpTypeStart <= 3
                                        AND @sDeduct_ExpCompareCount > 0
                                        BEGIN
						--PRINT 'LOOP'
						----- Commission ---------------------------------------
                                            TRUNCATE TABLE #sLoopPointComm;
	
						-----
                                            INSERT  INTO #sLoopPointComm
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wLocationGrp ,
                                                      wPointShare ,
                                                      wPointNonShare ,
                                                      wDeductPointRatio ,
                                                      wDeductCardExpRatio ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wType ,
                                                      wDrinkGrp
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9) ) ,
                                                            b.wRID ,
                                                            b.wAgentCodeIn ,
                                                            b.wLocationGrp ,
                                                            ( b.wDrinkShare - b.wDrinkShareSettle ) ,
                                                            ( b.wDrinkNonShare - b.wDrinkNonShareSettle ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            ( CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio
                                                                   ELSE 1
                                                              END ) ,
                                                            b.wCurrCode ,
                                                            b.wFxRateLocalToHKD_Point AS wFxRate ,
                                                            b.wType ,
                                                            b.wDrinkGrp
                                                    FROM    #sDeduct_ExpCompareList e
                                                            INNER JOIN #sPointSummaryList b ON b.wAgentCodeIn = e.wAgentCodeIn
                                                                                               AND b.wLocationGrp = e.wLocationGrp
                                                            LEFT JOIN #sSettleCurrPriorityList sscpl ON b.wLocationGrp = sscpl.wLocationGrp_Source
                                                                                                        AND sscpl.wType = 'POINT'
                                                                                                        AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
                                                                                                        AND sscpl.wCurrCode = b.wCurrCode
                                                    WHERE   b.wType IN ( 'FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT', 'CUR_WYNN_NONSHARE_PT' )
                                                            AND ( b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle ) > 0
                                                            AND ( ( @sLoopExpTypeStart = 1
                                                                    AND e.wSharePointHKD > 0
                                                                    AND e.wShareExpHKD > 0
                                                                  )
                                                                  OR ( @sLoopExpTypeStart = 2
                                                                       AND e.wNonSharePointHKD > 0
                                                                       AND e.wNonShareExpHKD > 0
                                                                     )
                                                                  OR ( @sLoopExpTypeStart = 3
                                                                       AND b.wAllowToDeductCardExp = 'Y'
                                                                       AND e.wSharePointHKD > 0
                                                                       AND e.wTotalCardExpHKD > 0
                                                                     )
                                                                )
                                                            AND ( ( b.wExpirePeriod = @pYearMth
                                                                    AND @sLoopPointTypeCount = 1
                                                                  )
                                                                  OR ( b.wExpirePeriod > @pYearMth
                                                                       AND @sLoopPointTypeCount = 2
                                                                     )
                                                                )
                                                    ORDER BY b.wAgentCodeIn ,
                                                            b.wExpirePeriod ,
                                                            b.wPriority ,
                                                            ISNULL(sscpl.wPriority, 9);
	
						----- Expense ---------------------------------------
						-- [卡消費 And 通用>永利]	
                                            TRUNCATE TABLE #sLoopExpDtl;
	
						-----
                                            INSERT  INTO #sLoopExpDtl
                                                    ( wRowID ,
                                                      wRID ,
                                                      wAgentCodeIn ,
                                                      wExpShare ,
                                                      wExpNonShare ,
                                                      wExpShareSettle ,
                                                      wExpNonShareSettle ,
                                                      wDrinkGrp ,
                                                      wCurrCode ,
                                                      wFxRate ,
                                                      wLocationGrp ,
                                                      wType ,
                                                      wExpGroup
							                        )
                                                    SELECT  ROW_NUMBER() OVER ( ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID ) ,
                                                            e.wRID ,
                                                            e.wAgentCodeIn ,
                                                            ( e.wExpShare - e.wExpShareSettle ) AS wExpShare ,
                                                            ( e.wExpNonShare - e.wExpNonShareSettle ) AS wExpNonShare ,
                                                            0 AS wExpShareSettle ,
                                                            0 AS wExpNonShareSettle ,
                                                            e.wDrinkGrp AS wDrinkGrp ,
                                                            e.wCurrCode ,
                                                            e.wFxRateLocalToHKD_Exp AS wFxRate ,
                                                            e.wLocationGrp ,
                                                            e.wType ,
                                                            wExpGroup
                                                    FROM    #sExpSummaryList e
                                                    WHERE   e.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                                                FROM    #sDeduct_ExpCompareList )
                                                            AND e.wLocationGrp = @sLoopComboDecLocationGrp
                                                            AND e.wType IN ( 'BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP' )
                                                            AND e.wFreeExp = 'N'
                                                            AND ( e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle ) > 0
                                                            AND ( e.wExpTypeDeductPriority = @sLoopExpTypeStart )
                                                            AND e.wExpGroup = 'UO'
                                                    ORDER BY e.wAgentCodeIn ,
                                                            e.wExpTypeDeductPriority ,
                                                            e.wPriority ,
                                                            e.wRecordRID;
	


						-----
                                            SELECT  @sLoopExpDtlCount = COUNT(*)
                                            FROM    #sLoopExpDtl;
	
						--select @sLoopExpTypeStart
						--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
						--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
                                            SELECT  @sLoopPointCommCount = COUNT(*)
                                            FROM    #sLoopPointComm;
	
                                            SET @sLoopPointCommStart = 1;
	
                                            WHILE @sLoopPointCommStart <= @sLoopPointCommCount
                                                BEGIN
                                                    SELECT  @sPointRid = wRID ,
                                                            @sPointAgentCodeIn = wAgentCodeIn ,
                                                            @sPointShare = wPointShare ,
                                                            @sPointNonShare = wPointNonShare ,
                                                            @sPointLocationGrp = wLocationGrp ,
                                                            @sCardExp_PointRatio = wDeductPointRatio ,
                                                            @sCardExp_ExpRatio = wDeductCardExpRatio ,
                                                            @sPointCurrCode = wCurrCode ,
                                                            @sPointType = LTRIM(RTRIM(wType)) ,
                                                            @sPointDrinkGrp = wDrinkGrp
                                                    FROM    #sLoopPointComm
                                                    WHERE   wRowID = @sLoopPointCommStart;
	
							--select @sLoopPointCommStart
							--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
                                                    SET @sPointShareRemain = @sPointShare;
                                                    SET @sPointNonShareRemain = @sPointNonShare;
							-----------------------------------------------------
                                                    SET @sLoopExpDtlStart = ( SELECT TOP 1
                                                                                        wRowID
                                                                              FROM      #sLoopExpDtl
                                                                              WHERE     wAgentCodeIn = @sPointAgentCodeIn
                                                                                        AND ( wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle ) > 0
                                                                              ORDER BY  wRowID
                                                                            );
	
							--SET @sLoopExpDtlStart = 1
                                                    WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
                                                        BEGIN
                                                            SELECT  @sExpRid = wRID ,
                                                                    @sExpAgentCodeIn = wAgentCodeIn ,
                                                                    @sExpShare = ( wExpShare - wExpShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpNonShare = ( wExpNonShare - wExpNonShareSettle ) * ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpDrinkGrp = wDrinkGrp ,
                                                                    @sExpCurrCode = wCurrCode ,
                                                                    @sExpFinalRate = ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1) ,
                                                                    @sExpLocationGrp = wLocationGrp ,
                                                                    @sExpType = LTRIM(RTRIM(wType)) ,
                                                                    @sExpGroup = wExpGroup
                                                            FROM    #sLoopExpDtl b
                                                                    LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr
                                                                                               AND cl.wToCurr = @sPointCurrCode
                                                            WHERE   wRowID = @sLoopExpDtlStart;
	
								--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
								--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
                                                            SET @sDrinkNormalDeduct = 0;
	
								------------------------------------
                                                            IF ( ( @sPointShareRemain + @sPointNonShareRemain ) = 0
                                                                 OR @sPointAgentCodeIn != @sExpAgentCodeIn
                                                               )
                                                                BREAK;
	
								-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
                                                            IF ( @sPointCurrCode = @sExpCurrCode )
                                                                BEGIN
                                                                    SET @sExpFinalRate = 1;
                                                                END;
	
                                                            SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio;
	
								------------------------------------
                                                            IF ( @sPointShareRemain > 0
                                                                 AND @sExpShare > 0
                                                               )
                                                                BEGIN
                                                                    SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio;
                                                                    SET @sExpShare = @sExpShare * @sCardExp_ExpRatio; -- 乘大1.25 or 1:1
										--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
                                                                    SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointShareRemain >= @sExpShare ) THEN @sExpShare
                                                                                                     ELSE @sPointShareRemain
                                                                                                END );
	
                                                                    UPDATE  #sExpSummaryList
                                                                    SET     wExpShareSettle = wExpShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                    UPDATE  #sPointSummaryList
                                                                    SET     wDrinkShareSettle = wDrinkShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                    WHERE   wRID = @sPointRid;
	
                                                                    UPDATE  #sLoopExpDtl
                                                                    SET     wExpShareSettle = wExpShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                    WHERE   wRID = @sExpRid;
	
                                                                    SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
                                                                    SET @sPointShareRemain = ROUND(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
                                                                END;
										---
                                                            ELSE
                                                                IF ( @sPointNonShareRemain > 0
                                                                     AND @sExpNonShare > 0
                                                                   )
                                                                    BEGIN
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio;
                                                                        SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio;
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
                                                                        SET @sDrinkNormalDeduct = ( CASE WHEN ( @sPointNonShareRemain >= @sExpNonShare ) THEN @sExpNonShare
                                                                                                         ELSE @sPointNonShareRemain
                                                                                                    END );
	
                                                                        UPDATE  #sExpSummaryList
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
									--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
                                                                        UPDATE  #sPointSummaryList
                                                                        SET     wDrinkNonShareSettle = wDrinkNonShareSettle + ( @sDrinkNormalDeduct / @sPointFinalRatio )
                                                                        WHERE   wRID = @sPointRid;
	
                                                                        UPDATE  #sLoopExpDtl
                                                                        SET     wExpNonShareSettle = wExpNonShareSettle + ( @sDrinkNormalDeduct / @sExpFinalRate )
                                                                        WHERE   wRID = @sExpRid;
	
                                                                        SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
                                                                        SET @sPointNonShareRemain = ROUND(@sPointNonShareRemain / @sPointFinalRatio, 10);
                                                                    END;
								---
                                                            SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
                                                        END;
	
							---
                                                    SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
                                                END;
	
						---
                                            SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
                                        END;

                                END;
			
                                SET @sLoopComboStart = @sLoopComboStart + 1;
                            END;
                        SET @sLoopPointTypeCount = @sLoopPointTypeCount + 1;

                        IF @sTryRunDeveloperTestMode = 'Y'
                            BEGIN 
                                PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                            END;
                    END;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT 'S-05D1-END' + '05D2-END';
                    END;

		---------------------------------------------------------------------------------	
                DECLARE @sCommRid BIGINT ,
                    @sCommCompNo INT ,
                    @sCommAgentCodeIn VARCHAR(18) ,
                    @sComm NUMERIC(18, 4);
                DECLARE @sCommRemain NUMERIC(18, 4) ,
                    @sCommDeductPenaltyLimitOn VARCHAR(1) ,
                    @sPenaltyDeductLimitRemain NUMERIC(18, 6) ,
                    @sCommLocationGrp VARCHAR(15);
                DECLARE @sCommCurrCode VARCHAR(3) ,
                    @sCommFxRateToHKD NUMERIC(12, 6) ,
                    @sCommFinalRatio NUMERIC(18, 12);
                DECLARE @sPenaltyDeduct NUMERIC(18, 6) ,
                    @sCommRateDiff NUMERIC(12, 6) ,
                    @sCommIsMacauMthRate VARCHAR(1) ,
                    @sCommFxRateType CHAR(1);
	
		/***************************************************
		step 06 -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)	
		****************************************************/
		-- Expense Remain (未扣佣金前)
                UPDATE  #sExpSummaryList
                SET     wExpShareRemain = wExpShare - wExpShareSettle ,
                        wExpNonShareRemain = wExpNonShare - wExpNonShareSettle
                WHERE   wType IN ( 'BF_EXP', 'CUR_EXP', 'BPOINT_EXP' )
                        AND wFreeExp = 'N';

		-- Negative Drink Remain (未扣佣金前)
                UPDATE  #sCommList
                SET     wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle ,
                        wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
                WHERE   ( wDrinkShare + wDrinkNonShare - wDrinkShareSettle - wDrinkNonShareSettle ) < 0;

                IF @sTryRunDeveloperTestMode = 'Y'
                    BEGIN 
                        PRINT CONVERT(VARCHAR(30), GETDATE(), 121);
                    END;
		
		---------------------------------------------------------------------------------	
		-- Org Point & Exp type balance
                INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
                        SELECT  spsl.wAgentCodeIn,
								CASE WHEN (spsl.wType IN ('BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT')) THEN 'BF_POINT'
									 WHEN (spsl.wType = 'CUR_WYNN_NONSHARE_PT') THEN 'CURRENT_POINT'
									 ELSE spsl.wType
								END ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(IIF(spsl.wType <> 'BF_WYNN_POINT',spsl.wDrinkShare_Org,0)) ,
                                SUM(IIF(spsl.wType = 'BF_WYNN_POINT',spsl.wDrinkShare_Org,0)) ,
                                SUM(spsl.wDrinkNonShare_Org)
                        FROM    #sPointSummaryList spsl
                        GROUP BY spsl.wAgentCodeIn, 
								CASE WHEN (spsl.wType IN ('BF_WYNN_POINT', 'BF_WYNN_NONSHARE_PT')) THEN 'BF_POINT'
									 WHEN (spsl.wType = 'CUR_WYNN_NONSHARE_PT') THEN 'CURRENT_POINT'
									 ELSE spsl.wType
								END ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode;
	
                INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
                          wAmount_WynnShare ,
                          wAmount_NonShare
		                )
                        SELECT  sesl.wAgentCodeIn,
								CASE WHEN ( sesl.wExpGroup = 'UO'
                                            AND sesl.wType IN ( 'CUR_EXP', 'BF_EXP' )
                                          ) THEN sesl.wType + '_CARD'
                                     ELSE sesl.wType
                                END ,
                                sesl.wLocationGrp ,
                                sesl.wCurrCode ,
                                SUM(sesl.wExpShare_Org) ,
								0,
                                SUM(sesl.wExpNonShare_Org)
                        FROM    #sExpSummaryList sesl
                        GROUP BY sesl.wAgentCodeIn,
								CASE WHEN ( sesl.wExpGroup = 'UO'
                                             AND sesl.wType IN ( 'CUR_EXP', 'BF_EXP' )
                                           ) THEN sesl.wType + '_CARD'
                                      ELSE sesl.wType
                                 END ,
                                sesl.wLocationGrp ,
                                sesl.wCurrCode;

		---------------------------------------------------------------------------------	
		-- Point & Exp Remain balance
		-- Current month
				WITH ctePointSummary AS (
					SELECT  spsl.wAgentCodeIn,
								
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare ,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod = @pYearMth
                                AND spsl.wType NOT IN ( 'MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT' )
                                
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode
				)
                INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn,
								--'CUR_SHARE_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wExpirePeriod = @pYearMth
        --                        AND spsl.wType NOT IN ( 'MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT' )
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
		                SELECT  spsl.wAgentCodeIn,
								'CUR_SHARE_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM   ctePointSummary spsl
                        WHERE   
                                 ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

               WITH ctePointSummary AS (
					SELECT		spsl.wAgentCodeIn ,
						        spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare_Org) AS wDrinkShare,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod = @pYearMth
                                AND spsl.wType IN ( 'CUR_TELB_POINT', 'BF_TELB_POINT' )
                                --AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                --      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                --    )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode

			   )			   
			    INSERT  INTO #rtnTable
                        ( wAgentCodeIn ,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
                        SELECT  spsl.wAgentCodeIn ,
								'CUR_TELB_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE   --spsl.wExpirePeriod = @pYearMth
                               -- AND spsl.wType IN ( 'CUR_TELB_POINT', 'BF_TELB_POINT' )
                                 ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

          
		     WITH ctePointSummary AS (
				   SELECT  spsl.wAgentCodeIn ,								
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare ,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod = @pYearMth
                                AND spsl.wType = 'MTHINT_POINT'
						GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode                                
			 )
				INSERT  INTO #rtnTable
                        ( wAgentCodeIn ,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'CUR_MONTH_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wExpirePeriod = @pYearMth
        --                        AND spsl.wType = 'MTHINT_POINT'
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
	    --                              )
						SELECT  spsl.wAgentCodeIn ,
								'CUR_MONTH_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE    (( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) >0
									  )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

		-- Not current month
				
			WITH ctePointSummary AS (
						SELECT  spsl.wAgentCodeIn ,								
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
                                SUM(spsl.wDrinkShareSettle)  AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS  wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod > @pYearMth
                                AND spsl.wType NOT IN ( 'MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT' )                                
                        GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode
			)
                INSERT  INTO #rtnTable
                        ( wAgentCodeIn ,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'ACT_SHARE_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wExpirePeriod > @pYearMth
        --                        AND spsl.wType NOT IN ( 'MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT' )
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
						SELECT  spsl.wAgentCodeIn ,
								'ACT_SHARE_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE   ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

                
		WITH ctePointSummary AS (
						SELECT  spsl.wAgentCodeIn ,
						 	    spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare ,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								sum(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod > @pYearMth
                                AND spsl.wType IN ( 'CUR_TELB_POINT', 'BF_TELB_POINT' )                                
                        GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode
		)
				INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'ACT_TELB_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wExpirePeriod > @pYearMth
        --                        AND spsl.wType IN ( 'CUR_TELB_POINT', 'BF_TELB_POINT' )
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
						SELECT  spsl.wAgentCodeIn ,
								'ACT_TELB_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE   ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

                
				WITH ctePointSummary AS (
				 SELECT  spsl.wAgentCodeIn ,
							    spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare,
                                SUM(spsl.wDrinkNonShare ) AS wDrinkNonShare ,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wExpirePeriod > @pYearMth
                                AND spsl.wType = 'MTHINT_POINT'                            
						    GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode
				)				
				INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'ACT_MONTH_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wExpirePeriod > @pYearMth
        --                        AND spsl.wType = 'MTHINT_POINT'
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
						SELECT  spsl.wAgentCodeIn ,
								'ACT_MONTH_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE   ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn ,
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

		-- Total Share point remain
                
				WITH ctePointSummary AS (
						SELECT  spsl.wAgentCodeIn ,
							    spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare ,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wDrinkGrp = 0                                
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode
				)
				INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'SHARE_POINT_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wDrinkGrp = 0
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
						SELECT  spsl.wAgentCodeIn ,
								'SHARE_POINT_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM   ctePointSummary spsl
                        WHERE  ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode;

				
						
		-- Total Non-Share point remain
                WITH ctePointSummary AS (
					SELECT  spsl.wAgentCodeIn ,								
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare) AS wDrinkShare,
                                SUM(spsl.wDrinkNonShare) AS wDrinkNonShare,
								SUM(spsl.wDrinkShareSettle) AS wDrinkShareSettle,
								SUM(spsl.wDrinkNonShareSettle) AS wDrinkNonShareSettle
                        FROM    #sPointSummaryList spsl
                        WHERE   spsl.wDrinkGrp = 1                                
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode
				)
				INSERT  INTO #rtnTable
                        ( wAgentCodeIn,
						  wType ,
                          wLocationGrp ,
                          wCurrCode ,
                          wAmount_Share ,
						  wAmount_WynnShare,
                          wAmount_NonShare
		                )
        --                SELECT  spsl.wAgentCodeIn ,
								--'NON_SHARE_REMAIN' ,
        --                        spsl.wLocationGrp ,
        --                        spsl.wCurrCode ,
        --                        SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
        --                        SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
        --                FROM    #sPointSummaryList spsl
        --                WHERE   spsl.wDrinkGrp = 1
        --                        AND ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
        --                              OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
        --                            )
						SELECT  spsl.wAgentCodeIn ,
								'NON_SHARE_REMAIN' ,
                                spsl.wLocationGrp ,
                                spsl.wCurrCode ,
                                SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle) ,
								0,
                                SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
                        FROM    ctePointSummary spsl
                        WHERE   ( ( spsl.wDrinkShare - spsl.wDrinkShareSettle ) > 0
                                      OR ( spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle ) > 0
                                    )
                        GROUP BY spsl.wAgentCodeIn , 
								spsl.wLocationGrp ,
                                spsl.wCurrCode;
	    ---------------------------------------------------------------------------------
		--Exp Remain balance
                DECLARE @sCount INT=0;				
				

                 WITH   ctePointSummary
                          AS ( SELECT   sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) AS wExpShareRemain ,
                                        SUM(sesl.wExpNonShareRemain) AS wExpNonShareRemain
                               FROM     #sExpSummaryList sesl
                               WHERE    sesl.wDrinkGrp = 0
                               GROUP BY sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode
                             ),
                        cteCount
                          AS ( SELECT DISTINCT
                                        sesl.wAgentCodeIn
                               FROM     #sExpSummaryList sesl
                               WHERE    sesl.wDrinkGrp = 0
                                        AND ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                              OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                            )
                             )
                    SELECT  @sCount = ISNULL(COUNT(1), 0)
                    FROM    cteCount;
			
			

				IF (@sCount) > 0
                    BEGIN
                        WITH    ctePointSummary
                                  AS ( SELECT   sesl.wAgentCodeIn ,
                                                sesl.wLocationGrp ,
                                                sesl.wCurrCode ,
                                                SUM(sesl.wExpShareRemain) AS wExpShareRemain ,
                                                SUM(sesl.wExpNonShareRemain) AS wExpNonShareRemain
                                       FROM     #sExpSummaryList sesl
                                       WHERE    sesl.wDrinkGrp = 0
                                       GROUP BY sesl.wAgentCodeIn ,
                                                sesl.wLocationGrp ,
                                                sesl.wCurrCode
                                     ),
                                cteAgent
                                  AS ( SELECT DISTINCT
                                                sesl.wAgentCodeIn
                                       FROM     #sExpSummaryList sesl
                                       WHERE    sesl.wDrinkGrp = 0
                                                AND ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                                      OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                                    )
                                     )
                            DELETE  s
                            FROM    #rtnTable s
                                    INNER JOIN cteAgent a ON a.wAgentCodeIn = s.wAgentCodeIn
                            WHERE   wType = 'SHARE_POINT_REMAIN';


                        WITH ctePointSummary AS (
						 SELECT  sesl.wAgentCodeIn ,										
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) AS wExpShareRemain,
                                        SUM(sesl.wExpNonShareRemain) AS wExpNonShareRemain
                                FROM    #sExpSummaryList sesl
                                WHERE   sesl.wDrinkGrp = 0                                      
                                GROUP BY sesl.wAgentCodeIn , 
										sesl.wLocationGrp ,
                                        sesl.wCurrCode
						)
						INSERT  INTO #rtnTable
                                ( wAgentCodeIn ,
								  wType ,
                                  wLocationGrp ,
                                  wCurrCode ,
                                  wAmount_Share ,
								  wAmount_WynnShare,
                                  wAmount_NonShare
				                )
          --                      SELECT  sesl.wAgentCodeIn ,
										--'SHARE_POINT_REMAIN' ,
          --                              sesl.wLocationGrp ,
          --                              sesl.wCurrCode ,
          --                              SUM(sesl.wExpShareRemain) * -1 ,
          --                              SUM(sesl.wExpNonShareRemain) * -1
          --                      FROM    #sExpSummaryList sesl
          --                      WHERE   sesl.wDrinkGrp = 0
          --                              AND ( ROUND(sesl.wExpShareRemain, 0) <> 0
          --                                    OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
          --                                  )
								SELECT  sesl.wAgentCodeIn ,
										'SHARE_POINT_REMAIN' ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) * -1 ,
										0,
                                        SUM(sesl.wExpNonShareRemain) * -1
                                FROM   ctePointSummary sesl
                                WHERE   ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                              OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                            )
                                GROUP BY sesl.wAgentCodeIn , 
										sesl.wLocationGrp ,
                                        sesl.wCurrCode;

                    END;

				SET @sCount=0;

                 WITH   ctePointSummary
                          AS ( SELECT   sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) AS wExpShareRemain ,
                                        SUM(sesl.wExpNonShareRemain) AS wExpNonShareRemain
                               FROM     #sExpSummaryList sesl
                               WHERE    sesl.wDrinkGrp = 1
                               GROUP BY sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode
                             ),
                        cteCount
                          AS ( SELECT	DISTINCT
                                        wAgentCodeIn
                               FROM     ctePointSummary sesl
                               WHERE    ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                          OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                        )
                             )
                    SELECT  @sCount = ISNULL(COUNT(1), 0)
                    FROM    cteCount;

                IF ( @sCount ) > 0
                    BEGIN
						  WITH   ctePointSummary
                          AS ( SELECT   sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) AS wExpShareRemain ,
                                        SUM(sesl.wExpNonShareRemain) AS wExpNonShareRemain
                               FROM     #sExpSummaryList sesl
                               WHERE    sesl.wDrinkGrp = 1
                               GROUP BY sesl.wAgentCodeIn ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode
                             ),
                        cteAgent 
                          AS ( SELECT	DISTINCT
                                        wAgentCodeIn
                               FROM     ctePointSummary sesl
                               WHERE    ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                          OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                        )
                             )
				        DELETE  s
                        FROM    #rtnTable s
						INNER JOIN cteAgent a ON a.wAgentCodeIn = s.wAgentCodeIn
                        WHERE   wType = 'NON_SHARE_REMAIN';

                        INSERT  INTO #rtnTable
                                ( wAgentCodeIn ,
								  wType ,
                                  wLocationGrp ,
                                  wCurrCode ,
                                  wAmount_Share ,
								  wAmount_WynnShare,
                                  wAmount_NonShare
				                )
                                SELECT  sesl.wAgentCodeIn ,
										'NON_SHARE_REMAIN' ,
                                        sesl.wLocationGrp ,
                                        sesl.wCurrCode ,
                                        SUM(sesl.wExpShareRemain) * -1 ,
										0,
                                        SUM(sesl.wExpNonShareRemain) * -1
                                FROM    #sExpSummaryList sesl
                                WHERE   sesl.wDrinkGrp = 1
                                        AND ( ROUND(sesl.wExpShareRemain, 0) <> 0
                                              OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
                                            )
                                GROUP BY sesl.wAgentCodeIn ,
										sesl.wLocationGrp ,
                                        sesl.wCurrCode;
                    END;
            END;
	----
        SET @pRtnCode = 0;
        SET @pErrMessage = 'OK';
	
		
	---------------------------------------------------------------------------------	
	--Return result
        SELECT  rt.wAgentCodeIn,
                a.wAgentCode_Display,
                a.wCName ,
                rt.wType ,
                rt.wLocationGrp ,
                rt.wCurrCode ,
                ISNULL(rt.wAmount_Share, 0) AS wAmount_Share ,
                ISNULL(rt.wAmount_WynnShare, 0) AS wAmount_WynnShare ,
                ISNULL(rt.wAmount_NonShare, 0) AS wAmount_NonShare
        FROM    #rtnTable rt
		INNER JOIN dbo.mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = rt.wAgentCodeIn
        ORDER BY rt.wAgentCodeIn ,
				 rt.wType ,
                rt.wLocationGrp ,
                rt.wCurrCode;
	/*
	;WITH cteAllTypeCombo AS (
		SELECT slcl.wLocationGrp, scl.wCurr, spt.wType
		FROM #sLocCompList slcl, #sCurrList scl, @sProcessType spt
		GROUP BY slcl.wLocationGrp, scl.wCurr, spt.wType
	)
	SELECT @sAgentCodeIn AS wAgentCodeIn ,
           @sAgentCode_Display AS wAgentCode_Display ,
           @sCName AS wCName ,
           catc.wType ,
           catc.wLocationGrp ,
           catc.wCurr AS wCurrCode ,
           ISNULL(wAmount_Share, 0) AS wAmount_Share,
           ISNULL(wAmount_NonShare, 0) AS wAmount_NonShare
	FROM cteAllTypeCombo catc
	LEFT JOIN #rtnTable rt
		ON rt.wLocationGrp = catc.wLocationGrp
		AND rt.wType = catc.wType
		AND catc.wCurr = rt.wCurrCode
	ORDER BY catc.wType, catc.wLocationGrp, wCurrCode
	*/
	--------------------------------------------------------------------------------------

        IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
            DROP TABLE #sRateList;
        IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
            DROP TABLE #sIOUBonus;
        IF OBJECT_ID('tempdb..#sRollList_bonus') IS NOT NULL
            DROP TABLE #sRollList_Bonus;
        IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
            DROP TABLE #sRollList;
        IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
            DROP TABLE #sCommList;
        IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
            DROP TABLE #sCommListDtl;
        IF OBJECT_ID('tempdb..#sExpSummaryList') IS NOT NULL
            DROP TABLE #sExpSummaryList;
        IF OBJECT_ID('tempdb..#sPointSummaryList') IS NOT NULL
            DROP TABLE #sPointSummaryList;
        IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
            DROP TABLE #sBFDrinkList;
        IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
            DROP TABLE #sSettleSet;-- BF Drink or 月息積分
        IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
            DROP TABLE #sLocCompList;
        IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
            DROP TABLE #sCurrList;
        IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
            DROP TABLE #sSpecialSetting;
        IF OBJECT_ID('tempdb..#sAgentSettleAtMacauList') IS NOT NULL
            DROP TABLE #sAgentSettleAtMacauList;
        IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
            DROP TABLE #sCompCurrCode;
        IF OBJECT_ID('tempdb..#sLocationGrpPriorityList') IS NOT NULL
            DROP TABLE #sLocationGrpPriorityList;
        IF OBJECT_ID('tempdb..#sSettleCurrPriorityList') IS NOT NULL
            DROP TABLE #sSettleCurrPriorityList;
        IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
            DROP TABLE #sSettleCurrList;
        IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
            DROP TABLE #sAgentSettleLevelList;
        IF OBJECT_ID('tempdb..#sDeduct_ExpCompareList') IS NOT NULL
            DROP TABLE #sDeduct_ExpCompareList;
        IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
            DROP TABLE #sExcludeRollingCurr;		
        IF OBJECT_ID('tempdb..#sLoopPointComm') IS NOT NULL
            DROP TABLE #sLoopPointComm;		
        IF OBJECT_ID('tempdb..#sLoopExpDtl') IS NOT NULL
            DROP TABLE #sLoopExpDtl;		
        IF OBJECT_ID('tempdb..#sMthEnd_BPlayList') IS NOT NULL
            DROP TABLE #sMthEnd_BPlayList;		
        IF OBJECT_ID('tempdb..#rtnTable') IS NOT NULL
            DROP TABLE	#rtnTable;	
        IF OBJECT_ID('tempdb..#sBPlayList') IS NOT NULL
            DROP TABLE	#sBPlayList;
        IF OBJECT_ID('tempdb..#sMthEnd_RollLst') IS NOT NULL
            DROP TABLE	#sMthEnd_RollLst;
        IF OBJECT_ID('tempdb..#sTelebetB') IS NOT NULL
            DROP TABLE	#sTelebetB;
        IF OBJECT_ID('tempdb..#sTelebetBList') IS NOT NULL
            DROP TABLE	#sTelebetBList;
        IF OBJECT_ID('tempdb..#sMthCommEB') IS NOT NULL
            DROP TABLE	#sMthCommEB;

END
SET ANSI_NULLS ON


GO
