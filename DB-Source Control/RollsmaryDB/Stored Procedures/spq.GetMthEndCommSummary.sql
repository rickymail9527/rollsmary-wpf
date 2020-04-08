SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndCommSummary]
    (
      /*
		exec [spq].[GetMthEndCommSummary] 10, '201510', '4000029818', ''
		
	*/@pCompNo INT ,
      @pYearMth VARCHAR(6) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pLocationGrp VARCHAR(15)
    )
AS
    BEGIN

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET XACT_ABORT ON;  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

        DECLARE @sLocationGrp VARCHAR(15)= '';
        DECLARE @sShowConfirmedSetting VARCHAR(1)= 'N';
        DECLARE @pLineGrp NVARCHAR(10)= '';
        DECLARE @pRtnCode INT; 
        DECLARE @pErrMessage NVARCHAR(2000);
        DECLARE @sBase INT;
        DECLARE @sYear VARCHAR(4);
        DECLARE @sMonth VARCHAR(2);
        DECLARE @sDefaultKeeperCodeIn VARCHAR(14);
        DECLARE @sCompNoMain INT;
        DECLARE @sCompanyCodeIn VARCHAR(14);

        DECLARE @sYear_Tmp VARCHAR(4);
        DECLARE @sMonth_Tmp VARCHAR(2);
        IF ISNULL(@pYearMth, '') = ''
            BEGIN           
                SELECT  @sYear_Tmp = MAX(wYear) ,
                        @sMonth_Tmp = MAX(wMonth)
                FROM    mSettlePeriod sp WITH ( NOLOCK )
                WHERE   wCompNo = 90
                        AND GETDATE() BETWEEN sp.wStartDateTime
                                      AND     sp.wEndDateTime;
                SET @pYearMth = @sYear_Tmp + @sMonth_Tmp;
            END; 

        SET @sLocationGrp = @pLocationGrp;
        SET @sYear = LEFT(@pYearMth, 4);
        SET @sMonth = RIGHT(@pYearMth, 2);	
        SET @sBase = 10000;
        SET @sDefaultKeeperCodeIn = '1000000003';
        SET @sCompanyCodeIn = '1000000000';

	-- For dbml
		/*
        DECLARE @Tmp TABLE
            (
              wAgentCodeIn VARCHAR(14) ,
              wCurrCode VARCHAR(3) ,
              wRolling NUMERIC(18, 4) ,
              wRollingHKD NUMERIC(18, 4) ,
              Comm NUMERIC(18, 4) ,
              CommHKD NUMERIC(18, 4) ,
              wDrinkShare NUMERIC(18, 4) ,
              wDrinkShareHKD NUMERIC(18, 4) ,
              wDrinkNonShare NUMERIC(18, 4) ,
              wDrinkNonShareHKD NUMERIC(18, 4)
            );
        SELECT  *
        FROM    @Tmp;
        RETURN;
		*/
	

 -- 月結獎金暫存卡 
	
        --CREATE  TABLE #sAgentList
        --    (
        --      wRowID BIGINT ,
        --      wAgentCodeIn VARCHAR(14)
        --    );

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
              wIsRewards VARCHAR(1) ,
              wType VARCHAR(1) DEFAULT '' ,  -- B-Bonus, '' -Normal
              UNIQUE CLUSTERED ( wAgentCodeIn, wLvlAgentCodeIn, wRowId )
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
              --wCageCodeInMain VARCHAR(14) ,
              --wSettleTranNo VARCHAR(15) ,
              --wSettleCageCodeIn VARCHAR(14) ,
              --wMainCompNo_Share INT ,
              --wMainCageCodeIn_Share VARCHAR(14) ,
              --wMainCompNo_NonShare INT ,
              --wMainCageCodeIn_NonShare VARCHAR(14) ,
              --wLastCompNo_Share INT ,
              --wLastCageCodeIn_Share VARCHAR(14) ,
              --wLastCompNo_NonShare INT ,
              --wLastCageCodeIn_NonShare VARCHAR(14) ,
              wLocationGrp VARCHAR(15)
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
			  

        CREATE TABLE #sMthEndLst
            (
              wRowId INT IDENTITY(1, 1)
                         PRIMARY KEY ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) DEFAULT '' ,
              wDnAgentCodeIn VARCHAR(14) DEFAULT '' ,
              wTableType VARCHAR(10) ,
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10) ,
              wCurrCode VARCHAR(3) DEFAULT '' ,
              wCustType VARCHAR(1) ,
              wCurrCodeLocal VARCHAR(3) DEFAULT '' ,
              wFxRateCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wFxRateDivideCurrToLocal NUMERIC(12, 6) DEFAULT 0 ,
              wC_RollOrg NUMERIC(22, 4) DEFAULT 0 ,
              wC_Roll NUMERIC(22, 4) DEFAULT 0 ,
              wC_CommRate NUMERIC(18, 6) DEFAULT 0 ,
              wC_DrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wC_CommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wC_DrinkOrg NUMERIC(18, 4) DEFAULT 0 ,
              wC_Comm NUMERIC(18, 4) DEFAULT 0 ,
              wC_Drink NUMERIC(18, 4) DEFAULT 0 ,
              wS_RollOrg NUMERIC(22, 4) DEFAULT 0 ,
              wS_Roll NUMERIC(22, 4) DEFAULT 0 ,
              wS_CommRate NUMERIC(18, 6) DEFAULT 0 ,
           --   wS_DrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wS_CommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wS_DrinkOrg NUMERIC(18, 4) DEFAULT 0 ,
              wS_Comm NUMERIC(18, 4) DEFAULT 0 ,
              wS_Drink NUMERIC(18, 4) DEFAULT 0 ,
              wI_RollOrg NUMERIC(22, 4) DEFAULT 0 ,
              wI_Roll NUMERIC(22, 4) DEFAULT 0 ,
              wI_CommRate NUMERIC(18, 6) DEFAULT 0 ,
           --   wI_DrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wI_CommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wI_DrinkOrg NUMERIC(18, 4) DEFAULT 0 ,
              wI_Comm NUMERIC(18, 4) DEFAULT 0 ,
              wI_Drink NUMERIC(18, 4) DEFAULT 0 ,
              wCI_RollOrg NUMERIC(22, 4) DEFAULT 0 ,
              wCI_Roll NUMERIC(22, 4) DEFAULT 0 ,
              wCI_CommRate NUMERIC(18, 6) DEFAULT 0 ,
          --    wCI_DrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wCI_CommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wCI_DrinkOrg NUMERIC(18, 4) DEFAULT 0 ,
              wCI_Comm NUMERIC(18, 4) DEFAULT 0 ,
              wCI_Drink NUMERIC(18, 4) DEFAULT 0 ,
              wMI_RollOrg NUMERIC(22, 4) DEFAULT 0 ,
              wMI_Roll NUMERIC(22, 4) DEFAULT 0 ,
              wMI_CommRate NUMERIC(18, 6) DEFAULT 0 ,
          --    wMI_DrinkRate NUMERIC(18, 6) DEFAULT 0 ,
              wMI_CommOrg NUMERIC(18, 4) DEFAULT 0 ,
              wMI_DrinkOrg NUMERIC(18, 4) DEFAULT 0 ,
              wMI_Comm NUMERIC(18, 4) DEFAULT 0 ,
              wMI_Drink NUMERIC(18, 4) DEFAULT 0 ,
          --    wBFDrink NUMERIC(18, 4) DEFAULT 0 ,
          --    wBFDrinkDeduct NUMERIC(18, 4) DEFAULT 0 ,
          --    wBFExp NUMERIC(18, 4) DEFAULT 0 ,
          --    wBFExpDeduct NUMERIC(18, 4) DEFAULT 0 ,
           --   wPenaltyDeduct NUMERIC(18, 4) DEFAULT 0 ,
            --  wPenalty NUMERIC(18, 4) DEFAULT 0 ,
           --   wBFPenalty NUMERIC(18, 4) DEFAULT 0 ,
              wCurTotComm NUMERIC(18, 4) DEFAULT 0 ,
              wCurTotCommOrg NUMERIC(18, 4) DEFAULT 0 ,
            --  wCurTotDrink NUMERIC(18, 4) DEFAULT 0 ,
            --  wCurTotExp_Org NUMERIC(18, 4) DEFAULT 0 ,
           --   wCurTotExp NUMERIC(18, 4) DEFAULT 0 ,
           --   wCurTotExp_CardOrg NUMERIC(18, 4) DEFAULT 0 ,
           --   wCurTotExp_Card NUMERIC(18, 4) DEFAULT 0 ,
           --   wCurTotExpFxRate NUMERIC(12, 6) DEFAULT 0 ,
            --  wCurTotDrinkRemain_Share NUMERIC(18, 4) DEFAULT 0 ,
           --   wCurTotDrinkRemain_NonShare NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkRemain NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkToNextMonth NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkShareExpirePeriod VARCHAR(6) ,
            --  wDrinkNonShareExpirePeriod VARCHAR(6) ,
           --   wDrinkToCash_Point NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkToCash NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkToCashSettle NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkToCashRate NUMERIC(18, 4) DEFAULT 0 ,
             -- wBFExpRemain NUMERIC(18, 4) DEFAULT 0 , -- Total BF ExpRemain
             -- wBFExpRemainFinal_Normal NUMERIC(18, 4) DEFAULT 0 ,
            --  wBFExpRemainFinal_Card NUMERIC(18, 4) DEFAULT 0 ,
             -- wExpRemain NUMERIC(18, 4) DEFAULT 0 , -- Total Current ExpRemain
            --  wExpRemainFinal_Normal NUMERIC(18, 4) DEFAULT 0 ,
            --  wExpRemainFinal_Card NUMERIC(18, 4) DEFAULT 0 ,
            --  wCommission NUMERIC(18, 4) DEFAULT 0 ,
            --  wCommissionCutoff NUMERIC(18, 4) DEFAULT 0 ,
            --  wGlobalPoint_InHKD NUMERIC(18, 4) DEFAULT 0 ,
            --  wGlobalPointUse_InHKD NUMERIC(18, 4) DEFAULT 0 ,
            --  wGlobalPointUse_InForeignCurr NUMERIC(18, 4) DEFAULT 0 ,
            --  wGlobalPointFxRateToLocal NUMERIC(12, 6) DEFAULT 0 ,
           --   wSettleCurrCode VARCHAR(3) DEFAULT '' ,
           --   wFxRateCurrToHKD NUMERIC(12, 6) ,
            --  wFxRateDivideCurrToHKD NUMERIC(12, 6) ,
            --  wFxRateLocalToHKD_Exp NUMERIC(12, 6) ,
            --  wCommissionHKD NUMERIC(18, 4) DEFAULT 0 ,
            --  wCommissionCutoffHKD NUMERIC(18, 4) ,
              wBonusType VARCHAR(10) DEFAULT '' ,	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
           --   wCondition VARCHAR(5) DEFAULT '' ,  -- KEEP
            --  wRollTranNo VARCHAR(14) DEFAULT '' ,
              wShowType VARCHAR(3) ,
              wSettleLevel INT ,
              wDrinkGrp CHAR(1) ,
              wTranType VARCHAR(3) ,  --H: header, --D: Detail,
            --  wIsLocalCapital CHAR(1) ,
            --  wIsTelbRolling VARCHAR(1) ,
            --  wIsSCGunner VARCHAR(1) ,
            --  wPointSettleType VARCHAR(10) ,
              wIsRewards VARCHAR(1) DEFAULT 'N' ,
              --wCommSettleCurrCode VARCHAR(3) DEFAULT '' ,
              --wC_CommSettle NUMERIC(18, 4) DEFAULT 0 ,
              --wS_CommSettle NUMERIC(18, 4) DEFAULT 0 ,
              --wI_CommSettle NUMERIC(18, 4) DEFAULT 0 ,
              --wCI_CommSettle NUMERIC(18, 4) DEFAULT 0 ,
              --wMI_CommSettle NUMERIC(18, 4) DEFAULT 0 ,
              UNIQUE CLUSTERED ( wAgentCodeIn, wCompNo, wCageCodeIn, wRowId )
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

        CREATE TABLE #sLineGrpLst ( wLineGrp NVARCHAR(10) );

        CREATE TABLE #sAgentSettleLevelList
            (
              wAgentCodeIn VARCHAR(14)
            );


        CREATE TABLE #sCommList
            (
              wRID BIGINT IDENTITY(1, 1)
                          NOT NULL
                          PRIMARY KEY ,
              --wPriority SMALLINT ,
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
            --  wDrinkShareOrg NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkNonShareOrg NUMERIC(18, 4) DEFAULT 0 ,
              wRolling NUMERIC(22, 4) DEFAULT 0 ,
              wComm NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkShare NUMERIC(18, 4) DEFAULT 0 ,
           --   wDrinkNonShare NUMERIC(18, 4) DEFAULT 0 ,
          --    wCommExpSettle NUMERIC(18, 4) DEFAULT 0 ,
          --    wCommBFExpSettle NUMERIC(18, 4) DEFAULT 0 ,
           --   wCommPenaltySettle NUMERIC(18, 4) DEFAULT 0 ,
          --    wCommExternalExpSettle NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkShareSettle NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkNonShareSettle NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkShare_NegativeRemain NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkNonShare_NegativeRemain NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkShare_NegativeRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkNonShare_NegativeRemain_Final NUMERIC(18, 4) DEFAULT 0 ,
         --     wDrinkToCash NUMERIC(18, 4) DEFAULT 0 ,
        --      wDrinkToCashSettle NUMERIC(18, 4) DEFAULT 0 ,
        --      wDrinkToCashRate NUMERIC(18, 4) DEFAULT 0 ,
     --         wDrinkShareExpirePeriod VARCHAR(6) ,
      --        wDrinkNonShareExpirePeriod VARCHAR(6) ,
         --     wDrinkGrp INT ,
         --     wAllowToDeductCardExp VARCHAR(1) ,
       --       wSettleCurrCode VARCHAR(3) DEFAULT '' ,
       --       wFxRateCurrToHKD NUMERIC(12, 6) ,
       --       wFxRateDivideCurrToHKD NUMERIC(12, 6) ,
       --       wFxRateLocalToHKD_Exp NUMERIC(12, 6) ,
              wShowType VARCHAR(3) ,
          --    wCommDeductPriority SMALLINT NULL ,
          --    wDrinkDeductPriority SMALLINT NULL ,
              wLocationGrp VARCHAR(15) ,
           --   wFxRateType CHAR(1) ,
        --      wIsTelbRolling CHAR(1) ,
        --      wIsSCGunner CHAR(1) ,
        --      wPointSettleType VARCHAR(10) ,
         --     wIsRewards VARCHAR(1) DEFAULT 'N' --,
       --       wCommSettleCurrCode VARCHAR(3) ,
      --        wCommSettle NUMERIC(18, 4) DEFAULT 0 UNIQUE CLUSTERED ( wAgentCodeIn, wDrinkGrp, wRID, wLocationGrp )
            );
        CREATE NONCLUSTERED INDEX IDX_COMMLIST2 ON #sCommList (wRID);
       -- CREATE NONCLUSTERED INDEX IDX_COMMLIST3 ON #sCommList (wComm, wLocationGrp, wIsRewards);
        CREATE NONCLUSTERED INDEX IDX_COMMLIST4 ON #sCommList (wAgentCodeIn, wLocationGrp);
				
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
          --    wCommDeductPriority SMALLINT NULL ,
              wIsLocalCapital CHAR(1) ,		-- for oversea
              wShowType VARCHAR(3) ,
       --       wIsTelbRolling CHAR(1) ,
       --       wIsSCGunner CHAR(1) ,
              wPointSettleType VARCHAR(10) 
         --     wIsRewards VARCHAR(1) DEFAULT 'N' ,
        --      wCommSettleCurrCode VARCHAR(3) ,
       --       wCommSettle NUMERIC(18, 4) DEFAULT 0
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
              wPointSettleType VARCHAR(10) ,
              wCommSettleCurrCode VARCHAR(3)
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
    
        CREATE TABLE #sExcludeAgentLst
            (
              wAgentCodeIn VARCHAR(14)
            );
        CREATE TABLE #sCompCurrCode
            (
              wCompNo INT ,
              wCurrCode VARCHAR(3)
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

        DECLARE @sLogRtnCode INT;
        DECLARE @sLogErrMsg NVARCHAR(2000)= '';
        DECLARE @sLocationCurrCode VARCHAR(3);
        DECLARE @sDefaultMainCompNo INT;
        DECLARE @sCageCodeInMain VARCHAR(14);
        DECLARE @sDefaultMainCageCodeIn VARCHAR(14);

        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp);
        SET @sDefaultMainCageCodeIn = dbo.fnGetMainCompCage(@sDefaultMainCompNo);

	--- Get Other Setting
        IF ( ( SELECT   wLocationGrp
               FROM     mCompany
               WHERE    wCompNo = @pCompNo
             ) != @pLocationGrp )
            BEGIN
                SET @sCompNoMain = @sDefaultMainCompNo;
                SET @sCageCodeInMain = @sDefaultMainCageCodeIn;
            END; 
        ELSE
            BEGIN
                SET @sCompNoMain = ( CASE WHEN @pCompNo != 0 THEN @pCompNo
                                          ELSE @sDefaultMainCompNo
                                     END );
                SET @sCageCodeInMain = @sDefaultMainCageCodeIn;
            END;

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
	-----------------------------------------
		
        IF ( @pLocationGrp = '' )
            BEGIN
                SET @pRtnCode = 0;
                SET @pErrMessage = 'Success';

                DECLARE @sCurrCode VARCHAR(3) ,
                    @sCursor CURSOR;
                SET @sCursor = CURSOR FAST_FORWARD FOR SELECT wCurrCode FROM dbo.mCompany mc GROUP BY wCurrCode;
                OPEN @sCursor;

                FETCH NEXT FROM @sCursor INTO @sCurrCode;

                WHILE @@FETCH_STATUS = 0
                    BEGIN
                        INSERT  INTO #sCurrList
                                ( wTableType ,
                                  wCurr ,
                                  wFxRate ,
                                  wFxRateDivide ,
                                  wFxRateDaily ,
                                  wFxRateDivideDaily ,
                                  wToCurr
                                )
                                SELECT  '' ,
                                        fn.wCurr ,
                                        1 ,
                                        fn.wFxRateDivide ,
                                        1 ,
                                        fn.wFxRateDivide ,
                                        fn.wToCurr
                                FROM    dbo.fnGetCurrList('', @sCurrCode, @pYearMth, '', '') AS fn;

                        FETCH NEXT FROM @sCursor INTO @sCurrCode;
                    END;
            END;
		--ELSE 
		--BEGIN
		--	-- Old
		--	--INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		--	--EXEC dbo.spqGetSettlementCurrList @pLocationGrp, @pYearMth
		--	/*
		--	-- New (Nick, GetCurrLst)
		--	INSERT INTO #sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
		--	EXEC [spq].[GetMthEndCurrList] @pYearMth

		--	INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		--	SELECT 
		--		sscl.wType,
		--		sscl.wCurrCode,
		--		sscl.wFxRate,
		--		sscl.wFxRateDivide,
		--		sscl.wFxRateDaily,
		--		sscl.wFxRateDivideDaily,
		--		sscl.wToCurrCode 
		--	FROM #sSettleCurrList sscl
		--	*/
		--END



 	--------------------------------------------------------------------------------------
	-- Exclude Agent List
        INSERT  INTO #sExcludeAgentLst
                ( wAgentCodeIn
                )
                SELECT  ma.wAgentCodeIn
                FROM    dbo.mAgent ma
                WHERE   ma.wType = 'AGENT'
                        AND ma.wShareGrp = 'OJ';
	-------------------------------------------------------------
---------------------------------------------------------------------------------	
	-- Get Commission Rate of Rolling

        --INSERT  INTO #sAgentList
        --        ( wRowID ,
        --          wAgentCodeIn
        --        )
        --        SELECT  ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) AS RowID ,
        --                wAgentCodeIn
        --        FROM    mAgentLevel
        --        WHERE   wLvlAgentCodeIn = @pAgentCodeIn
        --                AND wEffectYearMth <= @pYearMth
        --                AND ( wExpireYearMth >= @pYearMth
        --                      OR wExpireYearMth = ''
        --                    );

        --DECLARE @sCount INT;
        --DECLARE @sRowID INT;
        --DECLARE @sAgentCodeIn VARCHAR(14);


        --SELECT  @sCount = ISNULL(COUNT(*), 0)
        --FROM    #sAgentList sal;
      /* 
        SET @sRowID = 1;
        WHILE @sRowID <= @sCount
            BEGIN
                SELECT  @sAgentCodeIn = sal.wAgentCodeIn
                FROM    #sAgentList sal
                WHERE   sal.wRowID = @sRowID;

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
                        EXEC [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @sAgentCodeIn, @sAgentCodeIn, @sLocationGrp, 'N', @sShowConfirmedSetting;
				SET @sRowID = @sRowID +1
            END;*/
			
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
                SELECT  @pYearMth ,
                        '' ,
                        'HKD' ,
                        'HKD' ,
                        1 ,
                        1 ,
                        1 ,
                        1
                WHERE   NOT EXISTS ( SELECT *
                                     FROM   #sSettleCurrList
                                     WHERE  wCurrCode = 'HKD'
                                            AND wToCurrCode = 'HKD' );
-----------------------------------------------------------------------------------------------------------------------------------------------
--SELECT * FROM #sRateList;

	--------------------------------------------------------------------------------------
	-- Get Line Group Info
        DECLARE @sInclude SMALLINT;
	---
        IF ( @pLineGrp = '' )
            BEGIN
                SET @sInclude = 0;
                INSERT  INTO #sLineGrpLst
                        SELECT  wLineGrp
                        FROM    dbo.fnSettleExcludeLineGrp('', @pYearMth, CASE WHEN @pLocationGrp = 'All' THEN ''
                                                                               ELSE @pLocationGrp
                                                                          END)
                        WHERE   wLineGrp != '';
            END;
        ELSE
            BEGIN
                SET @sInclude = 1;
                INSERT  INTO #sLineGrpLst
                        SELECT  @pLineGrp;
            END;

	--------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------	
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
                FROM    dbo.mCompany m WITH ( NOLOCK )
                        INNER JOIN dbo.mCage mc WITH ( NOLOCK ) ON mc.wCompNo = m.wCompNo
                WHERE   m.wNotForRolling = 0
                        AND ( @pLocationGrp = ''
                              OR @pLocationGrp = 'All'
                              OR ( @pLocationGrp NOT IN ( 'philip01', 'philip02' )
                                   AND m.wLocationGrp = @pLocationGrp
                                 )
                              OR ( @pLocationGrp IN ( 'philip01', 'philip02' )
                                   AND ( m.wLocationGrp = 'philip01'
                                         OR m.wLocationGrp = 'philip02'
                                       )
                                 )
                            )
                        AND m.wCompNo NOT IN ( 62, 38 );
 --撲克王, 晨麗撲克王
		
	--- Set CompNoMain (use when create eSettleTran, eSettleTranDtl, eIOUBonusDtl, eBFTran - wCompNo)
	--- set wMainCompNo_NonShare, wLastCompNo_Share (use when create BFDrink Settle - wCompNo)
        UPDATE  lc
        SET     wCompNoMain = 33 ,
                wLocationGrp = 'philip02'
        FROM    #sLocCompList lc
        WHERE   wLocationGrp = 'philip01';
	--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
        UPDATE  lc
        SET     lc.wCompNoMain = CASE WHEN ( @pLineGrp != '' ) THEN @pCompNo
                                      ELSE mc.wCompNo
                                 END --,
                --lc.wCageCodeInMain = mc.wCageCodeIn ,
                --lc.wMainCompNo_Share = CASE WHEN @pLineGrp != '' THEN @pCompNo
                --                            ELSE mc.wCompNo
                --                       END ,
                --lc.wMainCageCodeIn_Share = mc.wCageCodeIn
        FROM    #sLocCompList lc
                INNER JOIN ( SELECT wLocationGrp ,
                                    MIN(m.wCompNo) AS wCompNo ,
                                    MIN(mc.wCageCodeIn) AS wCageCodeIn
                             FROM   dbo.mCompany m WITH ( NOLOCK )
                                    INNER JOIN mCage mc WITH ( NOLOCK ) ON mc.wCompNo = m.wCompNo
                             GROUP BY wLocationGrp
                           ) mc ON lc.wLocationGrp = mc.wLocationGrp;		
	
        --UPDATE  lc
        --SET     wMainCompNo_NonShare = ( CASE WHEN wDrinkGrp = 1 THEN 60
        --                                      ELSE 0
        --                                 END ) ,
        --        lc.wMainCageCodeIn_NonShare = ( CASE WHEN wDrinkGrp = 1 THEN '6000000001'
        --                                             ELSE ''
        --                                        END )
        --FROM    #sLocCompList lc;	
	
	--- set wLastCompNo_Share, wLastCompNo_NonShare (use when update #sMthEndLst- wExpRemain,wExpRemainFinal_Normal,wExpRemainFinal_Normal)
        --UPDATE  lc
        --SET     wLastCompNo_Share = ISNULL(mc.wCompNo, 0) ,
        --        wLastCageCodeIn_Share = ISNULL(mc.wCageCodeIn, '')
        --FROM    #sLocCompList lc
        --        LEFT JOIN ( SELECT  lca.wLocationGrp ,
        --                            MIN(wCompNo) AS wCompNo ,
        --                            MIN(lca.wCageCodeIn) AS wCageCodeIn
        --                    FROM    #sLocCompList lca
        --                            INNER JOIN ( SELECT wLocationGrp ,
        --                                                MAX(wSortSeq) AS wSortSeq
        --                                         FROM   #sLocCompList
        --                                         WHERE  wStatus = 'A'
        --                                                AND wDrinkGrp = 0
        --                                                AND wNotForRolling = 0
        --                                         GROUP BY wLocationGrp
        --                                       ) AS lcb ON lca.wLocationGrp = lcb.wLocationGrp
        --                                                   AND lca.wSortSeq = lcb.wSortSeq
        --                    GROUP BY lca.wLocationGrp
        --                  ) AS mc ON lc.wLocationGrp = mc.wLocationGrp;

        --UPDATE  lc
        --SET     wLastCompNo_NonShare = ISNULL(mc.wCompNo, 0) ,
        --        lc.wLastCageCodeIn_NonShare = ISNULL(mc.wCageCodeIn, '')
        --FROM    #sLocCompList lc
        --        LEFT JOIN ( SELECT  lca.wLocationGrp ,
        --                            MIN(wCompNo) AS wCompNo ,
        --                            MIN(lca.wCageCodeIn) AS wCageCodeIn
        --                    FROM    #sLocCompList lca
        --                            INNER JOIN ( SELECT wLocationGrp ,
        --                                                MAX(wSortSeq) AS wSortSeq
        --                                         FROM   #sLocCompList
        --                                         WHERE  wStatus = 'A'
        --                                                AND wDrinkGrp = 1
        --                                                AND wNotForRolling = 0
        --                                         GROUP BY wLocationGrp
        --                                       ) AS lcb ON lca.wLocationGrp = lcb.wLocationGrp
        --                                                   AND lca.wSortSeq = lcb.wSortSeq
        --                    GROUP BY lca.wLocationGrp
        --                  ) AS mc ON lc.wLocationGrp = mc.wLocationGrp;
	
	--- set wSettleTranNo, wSettleCageCodeIn (use when create eSettleTran, eSettleTranDtl , eBFTran - wSettleTranNo, wCageCodeIn)
        --UPDATE  #sLocCompList
        --SET     wSettleTranNo = CAST(wCompNoMain AS VARCHAR(2)) + '_' + @pYearMth + '_M' + @pLineGrp; 
        --UPDATE  #sLocCompList
        --SET     wSettleCageCodeIn = CAST(wCompNoMain AS VARCHAR(2)) + '00000001';


        DECLARE @sCompGrpID NVARCHAR(50);
        SET @sCompGrpID = ( SELECT  wValue
                            FROM    dbo.mSysTable WITH ( NOLOCK )
                            WHERE   wItemCode = 'COMPANY_GROUP_ID'
                          );

        INSERT  INTO #sExcludeRollingCurr
                ( wCompNo, wCageCodeIn, wCurrCode )
                SELECT  30 ,
                        '3000000001' ,
                        'PHP';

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
                                FROM    dbo.eIOUBonus b WITH ( NOLOCK )
                                        INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = b.wRollTranNo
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
                                        INNER JOIN dbo.mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = rt.wAgentCodeIn
                                        LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN ( a.wLineGrp, a.wViewGrp )
                                        LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
                                        LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                                             AND er.wCageCodeIn = rt.wCageCodeIn
                                                                             AND er.wCurrCode = rt.wCurrCode
                                WHERE   rd.wYear + rd.wMonth = @pYearMth
				-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
                                        AND ( ( @sInclude = 0
                                                AND g.wLineGrp IS NULL
                                              )
                                              OR ( @sInclude = 1
                                                   AND g.wLineGrp IS NOT NULL
                                                 )
                                            )
				-- 不包括海外團 轉碼數
                -- Jay & Mark 海外團唔會有Rolling 數
				-- And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
				--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                                        AND er.wCompNo IS NULL
                                        AND eal.wAgentCodeIn IS NULL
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
                                --  wCommDeductPriority ,
                                  wIsLocalCapital ,
                                  wShowType ,
                                  wPointSettleType
						        )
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
                                        SUM(( CASE WHEN r.wDrinkGrp = 0 THEN ( ISNULL(ra.wDrinkRate, 0) ) * r.wRolling
                                                   ELSE 0
                                              END )) AS wDrinkShareOrg ,
                                        SUM(( CASE WHEN r.wDrinkGrp = 1 THEN ( ISNULL(ra.wDrinkRate, 0) ) * r.wRolling
                                                   ELSE 0
                                              END )) AS wDrinkNonShareOrg ,
                                        ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 0) AS wRolling ,
                                        ROUND(( ( SUM(r.wRolling) * ( ISNULL(MAX(ra.wCommRate), 0) - ( CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate, 0))
                                                                                                            ELSE 0
                                                                                                       END ) ) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
                                                                                                                                                                                            ELSE 1
                                                                                                                                                                                       END )---- 韓國華克-雙重身份 (佣金 除 2)
						, 4) AS wComm ,
                                        ROUND(( SUM(( CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling
                                                           ELSE 0
                                                      END )) * ISNULL(MAX(ra.wDrinkRate), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 4) AS wDrinkShare ,
                                        ROUND(( SUM(( CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling
                                                           ELSE 0
                                                      END )) * ISNULL(MAX(ra.wDrinkRate), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1), 4) AS wDrinkNonShare ,
                                        r.wDrinkGrp ,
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
                                       -- 1 AS wCommDeductPriority ,
                                        'N' AS wIsLocalCapital ,
                                        '' AS wShowType ,
      --                                  'N' AS wIsTelbRolling ,
      --                                  'N' AS wIsSCGunner ,
                                        '' AS wPointSettleType 
      --                                  ra.wIsRewards ,
      --                                  r.wCurr AS wCommSettleCurrCode ,
      --                                  ROUND(( ( SUM(r.wRolling) * ( ISNULL(MAX(ra.wCommRate), 0) - ( CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate, 0))
      --                                                                                                      ELSE 0
      --                                                                                                 END ) ) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
      --                                                                                                                                                                                      ELSE 1
      --                                                                                                                                                                                 END )---- 韓國華克-雙重身份 (佣金 除 2)
						--, 4) AS wCommSettle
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
                                       -- INNER JOIN dbo.mCompany mc  WITH (NOLOCK) ON ra.wCompNo = mc.wCompNo
                                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                                        LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                                   AND cu.wCurr = r.wCurr
                                                                   AND cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode						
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
                                        r.wRollTranNo ,
                                        ra.wIsRewards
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
                                        r.wRollTranNo ,
                                        ra.wIsRewards;
			--END
				
			-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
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
                                --  wCommDeductPriority ,
                                  wIsLocalCapital ,
                                  wShowType ,
                                  wPointSettleType
						        )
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
                                      --  1 AS wCommDeductPriority ,
                                        'N' AS wIsLocalCapital ,
                                        '' AS wShowType ,
    --                                    'N' AS wIsTelbRolling ,
    --                                    'N' AS wIsSCGunner ,
                                        '' AS wPointSettleType 
    --                                    'N' AS wIsRewards ,
    --                                    r.wCurr AS wCommSettleCurrCode ,
    --                                    ROUND(( ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToHolder), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
    --                                                                                                                                                                                   ELSE 1
    --                                                                                                                                                                              END )---- 韓國華克-雙重身份 (佣金 除 2)
				--, 4) AS wCommSettle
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
                                --  wCommDeductPriority ,
                                  wIsLocalCapital ,
                                  wShowType ,
                                  wPointSettleType
						        )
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
                                       -- 1 AS wCommDeductPriority ,
                                        'N' AS wIsLocalCapital ,
                                        '' AS wShowType ,
    --                                    'N' AS wIsTelbRolling ,
    --                                    'N' AS wIsSCGunner ,
                                        '' AS wPointSettleType 
    --                                    'N' AS wIsRewards ,
    --                                    r.wCurr AS wCommSettleCurrCode ,
    --                                    ROUND(( ( SUM(r.wRolling) * ISNULL(MAX(r.wBonusRate_ToRollAgent), 0) ) * ISNULL(MAX(cu.wFxRate), 1) / ISNULL(MAX(cu.wFxRateDivide), 1) ) / ( CASE WHEN r.wCustType = 'Y' THEN 2
    --                                                                                                                                                                                      ELSE 1
    --                                                                                                                                                                                 END )---- 韓國華克-雙重身份 (佣金 除 2)
				--, 4) AS wCommSettle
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
			
                        DECLARE @sMissCurrFxRate NVARCHAR(10);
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

                                GOTO SPReturn;
                            END;

			--- Get PayBack Bonus which is 扣起at Previous Month (A數 Only)			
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
                                                INNER JOIN dbo.eIOUBonus b WITH ( NOLOCK ) ON b.wRollTranNo = bd.wRollTranNo
                                                INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.wTranNo = bd.wRollTranNo
                                                                                                  AND rd.wYear + rd.wMonth = bd.wYearMth
                                                INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                                                INNER JOIN dbo.eRollTran rt ON rt.wTranNo = rd.wTranNo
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
                                      wRollingOrg ,
                                      wCommOrg ,
                                      wRolling ,
                                      wComm ,
                                      wIsBonus ,
                                      wBonusType ,
                                      wCondition ,
                                      wRollTranNo ,
                                      wSettleCurrCode ,
                                      wFxRateCurrToHKD ,
                                      wFxRateDivideCurrToHKD ,
                                      wFxRateLocalToHKD_Exp ,
                                    --  wCommDeductPriority ,
                                      wIsLocalCapital ,
                                      wShowType
                                    )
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
                                            --0 AS wDrinkRate ,
                                            SUM(r.wRollingOrg) AS wRollingOrg ,
                                            SUM(ISNULL(r.wTotCommGain, 0)) AS wCommOrg ,
                                            --0 AS wDrinkShareOrg ,
                                            --0 AS wDrinkNonShareOrg ,
                                            SUM(r.wRolling) AS wRolling ,
                                            SUM(ISNULL(r.wAgent_GainComm, 0)) AS wComm ,
                                            --0 AS wDrinkShare ,
                                            --0 AS wDrinkNonShare ,
                                            --lc.wDrinkGrp ,
                                            'Y' AS wIsBonus ,
                                            'BONUS' AS wType ,
                                            '' AS wCondition ,
                                            r.wRollTranNo ,
                                            NULL AS wSettleCurrCode ,
                                            NULL AS wFxRateCurrToHKD ,
                                            NULL AS wFxRateDivideCurrToHKD ,
                                            NULL AS wFxRateLocalToHKD_Exp ,
                                          --  1 AS wCommDeductPriority ,
                                            'N' AS wIsLocalCapital ,
                                            '' AS wShowType --,
                                            --'N' AS wIsTelbRolling ,
                                            --'N' AS wIsSCGunner ,
                                            --'' AS wPointSettleType ,
                                            --'N' AS wIsRewards ,
                                            --r.wCurrCode AS wCommSettleCurrCode ,
                                            --SUM(ISNULL(r.wAgent_GainComm, 0)) AS wCommSettle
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

                        DELETE  FROM #sCommListDtl
                        WHERE   wComm = 0;
                             --   AND wDrinkShare = 0
                              --  AND wDrinkNonShare = 0;
                    END;
            END;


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
                        INNER JOIN dbo.mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = rt.wAgentCodeIn
                        LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN ( a.wLineGrp, a.wViewGrp )
                        LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
                        LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo
                                                             AND er.wCageCodeIn = rt.wCageCodeIn
                                                             AND er.wCurrCode = rt.wCurrCode
                WHERE   rd.wYear + rd.wMonth = @pYearMth
				-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
                        AND ( ( @sInclude = 0
                                AND g.wLineGrp IS NULL
                              )
                              OR ( @sInclude = 1
                                   AND g.wLineGrp IS NOT NULL
                                 )
                            )
                        AND er.wCompNo IS NULL
                        AND eal.wAgentCodeIn IS NULL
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
                AND wBonusStatus = 'P';
 -- And wRollStatus='O'
			-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)

        UPDATE  #sRollList_Bonus
        SET     wBonusRate_ToHolder = ROUND(wBonusRate * ( wPartialPercentage / 100 ), 6) ,
                wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * ( wPartialPercentage / 100 ), 6)
        WHERE   wBonusRate > 0;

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

-- Rolling
        INSERT  INTO #sRollList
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
                        rt.wPointSettleType ,
                        rd.wSettleCurrCode AS wCommSettleCurrCode
                FROM    dbo.eRollTranDtl rd WITH ( NOLOCK )
                        INNER JOIN #sAgentSettleLevelList glv ON glv.wAgentCodeIn = rd.wAgentCodeIn
                        INNER JOIN #sLocCompList lc ON lc.wCompNo = rd.wCompNo
                                                       AND lc.wCageCodeIn = rd.wCageCodeIn
                        LEFT JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wCompNo = rd.wCompNo
                                                                      AND rt.wTranNo = rd.wTranNo
                        LEFT JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                        LEFT JOIN dbo.mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = rt.wAgentCodeIn
                        LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN ( m.wLineGrp, m.wViewGrp )
                        LEFT JOIN #sExcludeAgentLst eal ON m.wAgentCodeIn = eal.wAgentCodeIn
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
                        AND ( ( @sInclude = 0
                                AND g.wLineGrp IS NULL
                              )
                              OR ( @sInclude = 1
                                   AND g.wLineGrp IS NOT NULL
                                 )
                            )
                        AND erb.wRollTranNo IS NULL
			-- 不包括海外團 轉碼數
            -- Jay & Mark 海外團唔會有Rolling 數
			--And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
                        AND ISNULL(rt.wShowType, '') IN ( '', 'E' )
			--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
                        AND er.wCompNo IS NULL
                        AND eal.wAgentCodeIn IS NULL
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
                        rt.wPointSettleType ,
                        rd.wSettleCurrCode
                HAVING  SUM(ISNULL(rr.wRollRatio, 0)) <> 0;



	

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
                 -- wCommDeductPriority ,
                  wIsLocalCapital ,
                  wShowType ,
                  wPointSettleType
                )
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
                        SUM(( CASE WHEN r.wDrinkGrp = 0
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
                        SUM(( CASE WHEN r.wDrinkGrp = 1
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
                                          THEN ( SUM(( CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling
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
                        ROUND(( SUM(( CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling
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
                        r.wDrinkGrp ,
                        'N' AS wIsBonus ,
                        '' AS wType ,
                        '' AS wCondition ,
                        '' AS wRollTranNo ,
                        NULL AS wSettleCurrCode ,
                        NULL AS wFxRateCurrToHKD ,
                        NULL AS wFxRateDivideCurrToHKD ,
                        NULL AS wFxRateLocalToHKD_Exp ,
                   --     1 AS wCommDeductPriority ,
                        r.wIsLocalCapital ,
                        r.wShowType , -- ,
                        --r.wIsTelbRolling ,
                        --r.wIsSCGunner ,
                        r.wPointSettleType 
                        --ra.wIsRewards ,
                        --r.wCommSettleCurrCode AS wCommSettleCurrCode ,
                        --ROUND(( CASE WHEN r.wShowType IN ( '', 'E' ) THEN SUM(r.wRolling) * ISNULL(( ra.wCommRate ), 0)
                        --             ELSE SUM(( CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm
                        --                             ELSE 0
                        --                        END ))
                        --        END ) * ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y' THEN cu1.wFxRateDaily
                        --                                  ELSE cu1.wFxRate
                        --                             END )), 1) / ISNULL(MAX(( CASE WHEN r.wIsLocalCapital = 'Y' THEN cu1.wFxRateDivideDaily
                        --                                                            ELSE cu1.wFxRateDivide
                        --                                                       END )), 1) / ( CASE WHEN r.wCustType = 'Y'
                        --                                                                                AND r.wShowType != 'BX' THEN 2
                        --                                                                           ELSE 1
                        --                                                                      END )---- 韓國華克-雙重身份 (佣金 除 2)
						--, 4) AS wCommSettle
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
                       -- INNER JOIN dbo.mCompany mc  WITH (NOLOCK) ON ra.wCompNo = mc.wCompNo
                        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
                        LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType
                                                   AND cu.wCurr = r.wCurr
                                                   AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
                        LEFT JOIN #sCurrList cu1 ON cu1.wTableType = r.wTableType
                                                    AND cu1.wCurr = r.wCurr
                                                    AND cu1.wToCurr = r.wCommSettleCurrCode --@sLocationCurrCode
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
                        wPointSettleType ,
                        ra.wIsRewards ,
                        r.wCommSettleCurrCode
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
                        wPointSettleType ,
                        ra.wIsRewards ,
                        r.wCommSettleCurrCode
	
	
	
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
                                       WHEN ISNULL(bpd.wCapitalType, '') IN ( 'M' ) THEN 'MI'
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
                                SUM(ebpts.wSettleCommission) AS wSettleCommission ,
                                ebpt.wSourceCurrCode
                       FROM     dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                                INNER JOIN dbo.eRollTranDtlBPlay rbp WITH ( NOLOCK ) ON rbp.wReferRID = ebpts.wRollTranDtlRID
                                                                                        AND rbp.wBPlayTranRefNo = ebpts.wRefNo
                                INNER JOIN dbo.eBPlayTranDtl bpd WITH ( NOLOCK ) ON bpd.RowID = rbp.wBPlayTranDtlRID
                                INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = ebpts.wRefNo
                                INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.RowID = ebpts.wRollTranDtlRID
                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
                                                               AND lc.wCageCodeIn = ebpt.wCageCodeIn
                                LEFT JOIN dbo.mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
                                LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN ( m.wLineGrp, m.wViewGrp )
                                LEFT JOIN #sExcludeAgentLst eal ON m.wAgentCodeIn = eal.wAgentCodeIn
                       WHERE    ebpts.wType = 'MTHCOMMRTN'
                                AND ebpts.wRollTranYearMth = @pYearMth
                                AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                                AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                                AND ( ( @sInclude = 0
                                        AND g.wLineGrp IS NULL
                                      )
                                      OR ( @sInclude = 1
                                           AND g.wLineGrp IS NOT NULL
                                         )
                                    )
                                AND eal.wAgentCodeIn IS NULL
                       GROUP BY ebpt.wCompNo ,
                                rd.wCageCodeIn ,
                                ebpts.wBPlayAgentCodeIn ,
                                ebpt.wAgentCodeIn ,
                                ebpts.wSettleCurrCode ,
                                ( CASE WHEN ISNULL(bpd.wCapitalType, '') IN ( 'C', 'CM' ) THEN 'C'
                                       WHEN ISNULL(bpd.wCapitalType, '') IN ( 'M' ) THEN 'MI'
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
                                ISNULL(rt.wShowType, '') ,
                                ebpt.wSourceCurrCode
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
                    --  wCommDeductPriority ,
                      wIsLocalCapital ,
                      wShowType ,
                      --wIsTelbRolling ,
                      --wIsSCGunner ,
                      wPointSettleType --,
                     -- wIsRewards ,
                      --wCommSettleCurrCode ,
                      --wCommSettle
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
                         --   1 ,
                            cbcr.wIsLocalCapital ,
                            cbcr.wShowType ,
                            '' AS wPointSettleType
                            --'N' ,
                            --'N' ,
                            --'' --,
                           -- 'N' ,
                            --cbcr.wSourceCurrCode ,
                            --( cbcr.wSettleCommission * ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                            --                                       OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu1.wFxRateDaily
                            --                                  ELSE cu1.wFxRate
                            --                             END ) / ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                            --                                                 OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu1.wFxRateDivideDaily
                            --                                            ELSE cu1.wFxRateDivide
                            --                                       END ) )
                    FROM    cteBCommReturn cbcr
                            LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cbcr.wCompNo
                            LEFT JOIN #sCurrList cu ON cu.wTableType = cbcr.wTableType
                                                       AND cu.wCurr = cbcr.wSettleCurrCode
                                                       AND cu.wToCurr = ccc.wCurrCode
                            LEFT JOIN #sCurrList cu1 ON cu1.wTableType = cbcr.wTableType
                                                        AND cu1.wCurr = cbcr.wSettleCurrCode
                                                        AND cu1.wToCurr = cbcr.wSourceCurrCode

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
                                SUM(ebpts.wSettleCommission) AS wSettleCommission ,
                                ebpt.wSourceCurrCode
                       FROM     dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                                INNER JOIN dbo.eRollTranDtlBPlay rbp WITH ( NOLOCK ) ON rbp.wReferRID = ebpts.wRollTranDtlRID
                                                                                        AND rbp.wBPlayTranRefNo = ebpts.wRefNo
                                INNER JOIN dbo.eBPlayTranDtl bpd WITH ( NOLOCK ) ON bpd.RowID = rbp.wBPlayTranDtlRID
                                INNER JOIN dbo.eBPlayTran ebpt WITH ( NOLOCK ) ON ebpt.wRefNo = ebpts.wRefNo
                                INNER JOIN dbo.eRollTranDtl rd WITH ( NOLOCK ) ON rd.RowID = ebpts.wRollTranDtlRID
                                INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                INNER JOIN #sLocCompList lc ON lc.wCompNo = rt.wCompNo
                                                               AND lc.wCageCodeIn = ebpt.wCageCodeIn
                                LEFT JOIN dbo.mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
                                LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN ( m.wLineGrp, m.wViewGrp )
                                LEFT JOIN #sExcludeAgentLst eal ON m.wAgentCodeIn = eal.wAgentCodeIn
                       WHERE    ebpts.wType = 'MTHCOMM'
                                AND ebpts.wRollTranYearMth = @pYearMth
                                AND ebpt.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
                                AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                                AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                                AND ( ( @sInclude = 0
                                        AND g.wLineGrp IS NULL
                                      )
                                      OR ( @sInclude = 1
                                           AND g.wLineGrp IS NOT NULL
                                         )
                                    )
                                AND eal.wAgentCodeIn IS NULL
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
                                ISNULL(rt.wShowType, '') ,
                                ebpt.wSourceCurrCode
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
                    --  wCommDeductPriority ,
                      wIsLocalCapital ,
                      wShowType ,
                      --wIsTelbRolling ,
                      --wIsSCGunner ,
                      wPointSettleType 
                      --wIsRewards ,
                      --wCommSettleCurrCode ,
                      --wCommSettle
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
                          --  1 ,
                            cbcr.wIsLocalCapital ,
                            cbcr.wShowType ,
                            '' AS wPointSettleType
                            --'N' ,
                            --'N' ,
                            --'' ,
                            --'N' ,
                            --cbcr.wSourceCurrCode ,
                            --( cbcr.wSettleCommission * ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                            --                                       OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu1.wFxRateDaily
                            --                                  ELSE cu1.wFxRate
                            --                             END ) / ( CASE WHEN cbcr.wIsLocalCapital = 'Y'
                            --                                                 OR cbcr.wSettleCurrCode != ccc.wCurrCode THEN cu1.wFxRateDivideDaily
                            --                                            ELSE cu1.wFxRateDivide
                            --                                       END ) )
                    FROM    cteBCommReturn cbcr
                            LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cbcr.wCompNo
                            LEFT JOIN #sCurrList cu ON cu.wTableType = cbcr.wTableType
                                                       AND cu.wCurr = cbcr.wSettleCurrCode
                                                       AND cu.wToCurr = ccc.wCurrCode
                            LEFT JOIN #sCurrList cu1 ON cu1.wTableType = cbcr.wTableType
                                                        AND cu1.wCurr = cbcr.wSettleCurrCode
                                                        AND cu1.wToCurr = cbcr.wSourceCurrCode;


	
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
                  AS ( SELECT   --ma.wAgentCode_Old ,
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
                           --     INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cr.wAgentCodeIn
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
                    --  wCommDeductPriority ,
                      wIsLocalCapital ,
                      wShowType ,
                      --wIsTelbRolling ,
                      --wIsSCGunner ,
                      wPointSettleType
                      --wIsRewards ,
                      --wCommSettleCurrCode ,
                      --wCommSettle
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
                          --  1 ,
                            '' ,
                            'BE' ,
                            '' AS wPointSettleType
                            --'Y' ,
                            --'Y' ,
                            --'' ,
                            --'N' ,
                            --cirbe.wCurrCode ,
                            --( cirbe.wSettleCommission * ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                            --                                   ELSE cu.wFxRate
                            --                              END ) / ( CASE WHEN cirbe.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                            --                                             ELSE cu.wFxRateDivide
                            --                                        END ) )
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
                        AND bps.wSettleCommission > 0
	--),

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
                cteTelebetB
                  AS ( SELECT   ettd.wTelebetTranRid ,
                                ettd.wBPlayRefNo
                       FROM     dbo.eTelebetTran ett WITH ( NOLOCK )
                                INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                       WHERE    ettd.wBPlayRefNo <> ''
                                AND ettd.wType = 'FUND_IN'
                                AND ( ett.wAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                       GROUP BY ettd.wTelebetTranRid ,
                                ettd.wBPlayRefNo
                     ),
                cteGuid
                  AS ( SELECT   ettd.wGuid ,
                                ctb.wBPlayRefNo
                       FROM     dbo.eTelebetTran ett WITH ( NOLOCK )
                                INNER JOIN dbo.eTelebetTranDtl ettd WITH ( NOLOCK ) ON ettd.wTelebetTranRid = ett.RowID
                                INNER JOIN cteTelebetB ctb ON ctb.wTelebetTranRid = ettd.wTelebetTranRid
                       WHERE    ettd.wType IN ( 'ROLLING', 'MTH_END_SETTLE' )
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
                     ),
                cteMthCommEB
                  AS ( SELECT   ebpts.wCompNo ,
                                ebpts.wRefNo ,
                                ebpts.wBPlayAgentCodeIn ,
                                ebpts.wSettleCurrCode ,
                                ( ebpts.wCommRate / 100 ) AS wCommRate ,
                                ebpts.wDrinkRate ,
                                SUM(ebpts.wSettleCommission) AS wSettleCommission
                       FROM     dbo.eBPlayTranSettle ebpts WITH ( NOLOCK )
                       WHERE    ebpts.wType = 'MTHCOMM_EB'
                                AND ebpts.wRollTranYearMth = @pYearMth
                                AND ebpts.wSettleCommission <> 0
                                AND ( ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                                AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
                       GROUP BY ebpts.wCompNo ,
                                ebpts.wRefNo ,
                                ebpts.wBPlayAgentCodeIn ,
                                ebpts.wSettleCurrCode ,
                                ebpts.wCommRate ,
                                ebpts.wDrinkRate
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
                   --   wCommDeductPriority ,
                      wIsLocalCapital ,
                      wShowType ,
                      --wIsTelbRolling ,
                      --wIsSCGunner ,
                      wPointSettleType
                      --wIsRewards ,
                      --wCommSettleCurrCode ,
                      --wCommSettle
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
                          --  1 ,
                            '' ,
                            'BE' ,
                            '' AS wPointSettleType
                            --'Y' ,
                            --'Y' ,
                            --'' ,
                            --'N' ,
                            --cmceb.wSettleCurrCode ,
                            --( cmceb.wSettleCommission * ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                            --                                   ELSE cu.wFxRate
                            --                              END ) / ( CASE WHEN cmceb.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                            --                                             ELSE cu.wFxRateDivide
                            --                                        END ) )
                    FROM    cteMthCommEB cmceb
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
                                                       AND cu.wToCurr = ccc.wCurrCode
                    WHERE   ( cmceb.wBPlayAgentCodeIn = @pAgentCodeIn
                              OR @pAgentCodeIn = ''
                            )

	
	---------------------------------------------
	-- 即出 好E投 有佔成數 (回即出卡戶口)
	---------------------------------------------
	;
        WITH    cteTeb
                  AS ( SELECT   e.wCompNo ,
                                e.wCageCodeIn ,
                                e.wSessionID ,
                                e.wYearMth ,
                                e.wAgentCodeIn ,
                                e.wSettleCurrCode ,
                                e.wCommRate ,
                                e.wSettleCommission ,
                                e.wSettleInstantTranNo
                       FROM     eTelebetTranSettle e WITH ( NOLOCK )
                       WHERE    e.wYearMth = @pYearMth
                                AND e.wType IN ( 'MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT' )
                                AND ISNULL(e.wSettleInstantTranNo, '') <> ''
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
                  --    wCommDeductPriority ,
                      wIsLocalCapital ,
                      wShowType ,
                      --wIsTelbRolling ,
                      --wIsSCGunner ,
                      wPointSettleType 
                      --wIsRewards ,
                      --wCommSettleCurrCode ,
                      --wCommSettle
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
                          --  1 ,
                            '' ,
                            'BE' ,
                            '' AS wPointSettleType
                            --'Y' ,
                            --'Y' ,
                            --'' ,
                            --'N' ,
                            --cr.wCurrCode ,
                            --( cr.wSettleCommission * ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                            --                                ELSE cu.wFxRate
                            --                           END ) / ( CASE WHEN cr.wCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                            --                                          ELSE cu.wFxRateDivide
                            --                                     END ) )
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
                --  wCommDeductPriority ,
                  wIsLocalCapital ,
                  wShowType ,
                  --wIsTelbRolling ,
                  --wIsSCGunner ,
                  wPointSettleType 
                  --wIsRewards ,
                  --wCommSettleCurrCode ,
                  --wCommSettle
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
                      --  1 ,
                        '' ,
                        'BE' ,
                        '' AS wPointSettleType
                        --'Y' ,
                        --'Y' ,
                        --'' ,
                        --'N' ,
                        --etts.wSettleCurrCode ,
                        --( etts.wSettleCommission * ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDaily
                        --                                  ELSE cu.wFxRate
                        --                             END ) / ( CASE WHEN etts.wSettleCurrCode != ccc.wCurrCode THEN cu.wFxRateDivideDaily
                        --                                            ELSE cu.wFxRateDivide
                        --                                       END ) )
                FROM    dbo.eTelebetTranSettle etts WITH ( NOLOCK )
                        INNER JOIN dbo.eTelebetTran ett WITH ( NOLOCK ) ON ett.wSessionID = etts.wSessionID
                        INNER JOIN dbo.mCompany slcl WITH ( NOLOCK ) ON etts.wCompNo = slcl.wCompNo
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
	--	union all
	--	Select distinct wAgentCodeIn,wLocationGrp From #sBFDrinkList 
	--	union all
	--	Select distinct wAgentCodeIn,wLocationGrp From #sExpSummaryList Where wType IN ('CUR_EXP','BF_EXP','BPOINT_EXP')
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
                                         FROM   eSettleItemSet v WITH ( NOLOCK )
                                                INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNo
                                                                               AND lc.wLocationGrp IN ( 'kor01' )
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
                            c.wLocationGrp;
	--------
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
        SET     -- wCommDeductPriority = 3 ,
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
        --UPDATE  cd
        --SET     wCommDeductPriority = 2
        --FROM    #sCommListDtl cd
        --        LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
        --WHERE   cd.wCurr = ccc.wCurrCode
        --        AND wCommDeductPriority != 3;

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



-- Commission List
        INSERT  INTO #sCommList
                ( wCompNo ,
                  wCageCodeIn ,
                  wAgentCodeIn ,
                  wRollTypeCode ,
                  wTableType ,
                  wPlayType ,
                  wChipCode ,
                  wCurr ,
                  wCustType ,
                  wCurrCodeLocal ,
                  wFxRateCurrToLocal ,
                  wFxRateDivideCurrToLocal ,
                  wRollingOrg ,
                  wCommOrg ,
                  wRolling ,
                  wComm ,
		        --  wDrinkGrp ,
                  wShowType ,
                --  wCommDeductPriority ,
                --  wDrinkDeductPriority ,
                  wLocationGrp  --,
		       --   wFxRateType ,
		       --   wIsRewards
				
                )
                SELECT  r.wCompNo ,
                        r.wCageCodeIn ,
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
                       -- SUM(r.wDrinkShareOrg) AS wDrinkShareOrg ,
                        --SUM(r.wDrinkNonShareOrg) AS wDrinkNonShareOrg ,
                        SUM(( CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling
                                   ELSE 0
                              END )) AS wRolling ,
                        ROUND(SUM(r.wComm), 4) AS wComm ,
                       -- ROUND(SUM(r.wDrinkShare), 4) AS wDrinkShare ,
                      --  ROUND(SUM(r.wDrinkNonShare), 4) AS wDrinkNonShare ,
                      --  0 AS wCommExpSettle ,
                      --  0 AS wCommBFExpSettle ,
                      --  0 AS wCommPenaltySettle ,
                      --  0 AS wCommExternalExpSettle ,
                      --  0 AS wDrinkShareSettle ,
                      --  0 AS wDrinkNonShareSettle ,
                      --  0 AS wDrinkShare_NegativeRemain ,
                     --   0 AS wDrinkNonShare_NegativeRemain ,
                     --   0 AS wDrinkShare_NegativeRemain_Final ,
                     --   0 AS wDrinkNonShare_NegativeRemain_Final ,
                      --  0 AS wDrinkToCash ,
                      --  0 AS wDrinkToCashSettle ,
                      --  0 AS wDrinkToCashRate ,
                      --  '' AS wDrinkShareExpirePeriod ,
                      --  '' AS wDrinkNonShareExpirePeriod ,
                      --  r.wDrinkGrp ,
                     --   '' AS wAllowToDeductCardExp ,
                     --   r.wSettleCurrCode ,
                      --  r.wFxRateCurrToHKD ,
                      --  r.wFxRateDivideCurrToHKD ,
                      --  r.wFxRateLocalToHKD_Exp ,
                        r.wShowType ,
                       -- r.wCommDeductPriority ,
                       -- NULL AS wDrinkDeductPriority ,
                        lc.wLocationGrp --,
                     --   ( CASE WHEN r.wIsLocalCapital = 'Y' THEN 'D'
                      --         ELSE 'M'
                      --    END ) ,
                      --  r.wIsTelbRolling ,
                      --  r.wIsSCGunner ,
                      --  r.wPointSettleType ,
                      --  r.wIsRewards ,
                      --  r.wCommSettleCurrCode ,
                     --   ROUND(SUM(r.wCommSettle), 4) AS wComm
                FROM    #sCommListDtl r
                        INNER JOIN #sLocCompList lc ON lc.wCompNo = r.wCompNo
                                                       AND lc.wCageCodeIn = r.wCageCodeIn
                WHERE   r.wAgentCodeIn IS NOT NULL
                GROUP BY r.wCompNo ,
                        r.wCageCodeIn ,
                      --  r.wDrinkGrp ,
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
                       -- wCommDeductPriority ,
                        lc.wLocationGrp -- ,
                    --    r.wIsLocalCapital ,
                     --   r.wIsTelbRolling ,
                     --   r.wIsSCGunner ,
                     --   r.wPointSettleType ,
                     --   r.wIsRewards ,
                    --    r.wCommSettleCurrCode
                ORDER BY r.wCompNo ,
                        r.wCageCodeIn ,
                       -- r.wDrinkGrp ,
                        r.wAgentCodeIn ,
                        MAX(r.wRID);



--SELECT  *
--FROM    #sCommList;

/*
-- Add Header
	Insert into #sAllCompAgent (wCompNo, wCageCodeIn, wAgentCodeIn )
		Select distinct c.wCompNo, c.wCageCodeIn, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A'


Insert into #sMthEndLst (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType, wPlayType,wChipCode,
			wCurrCode, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_RollOrg, wMI_Roll , wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink ,
			wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty,
    		wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate, 
			wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth,
    		wDrinkToCash, wDrinkToCashSettle, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
			wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff,
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wShowType, wTranType, wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards,
			wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle
			)
		Select p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn, '' as wDnAgentCodeIn, '' as wTableType, '' AS  wPlayType,'' AS  wChipCode,
			ccc.wCurrCode as wCurrCode, '' as wCustType, ccc.wCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal,
			sum((CASE WHEN wRollTypeCode ='C' THEN wRollingOrg ELSE 0 END)) as wC_RollOrg,
			sum((CASE WHEN wRollTypeCode ='C' THEN wRolling ELSE 0 END)) as wC_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='C' THEN wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='C' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRollingOrg ELSE 0 END)) as wS_RollOrg,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRolling ELSE 0 END)) as wS_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='S' THEN wComm ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN wRollTypeCode ='S' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRollingOrg ELSE 0 END)) as wI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRolling ELSE 0 END)) as wI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='I' THEN wComm ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN wRollTypeCode ='I' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wRollingOrg ELSE 0 END)) as wCI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wRolling ELSE 0 END)) as wCI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wComm ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wRollingOrg ELSE 0 END)) as wMI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wRolling ELSE 0 END)) as wMI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wComm ELSE 0 END)) as wMI_Roll,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFDrinkDeduct, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 
			0 as Penalty, 0 as wBFPenalty, 	SUM(wComm) as wCurTotComm, SUM(wDrinkShare+wDrinkNonShare) as wCurTotDrink, 
			0 as wCurTotExp_Org, 0 as wCurTotExp, 0 as wCurTotExp_CardOrg, 0 as wCurTotExp_Card, null as wCurTotExpFxRate,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_Share,
			round(SUM((CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_NonShare,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ),0) as wDrinkRemain,
			SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ) as wDrinkToNextMonth, 
			Sum(c.wDrinkToCash) as wDrinkToCash, Sum(wDrinkToCashSettle) AS wDrinkToCashSettle, max(c.wDrinkToCashRate), 
			isnull(Max(wDrinkShareExpirePeriod),'') as wDrinkShareExpirePeriod, isnull(Max(wDrinkNonShareExpirePeriod),'') as wDrinkNonShareExpirePeriod, 
			0 as wBFExpRemain, 0 as wBFExpRemainFinal_Normal, 0 as wBFExpRemainFinal_Card, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,		
		
			round(SUM(wComm-wCommPenaltySettle-wCommExternalExpSettle),0) as wCommission, 
			0 as wCommissionCutoff,	
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN s.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRate,1) ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDivide,1) ELSE null END)) as wFxRateDivideCurrToHKD,
			max(c.wFxRateLocalToHKD_Exp) as wFxRateLocalToHKD_Exp,
			-- Revert the AUD currency to Rolling Currency then change to HKD
			(CASE WHEN max(isnull(s.wSettleCurrCode, ''))<>'' THEN 
					round(SUM((wComm-wCommPenaltySettle-wCommExternalExpSettle) 
								* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
								* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD)
							,0)
				ELSE null END) 
				as wCommissionHKD,	-- exclude wCommExpSettle, wCommExternalExpSettle
			--
			null as wCommissionCutoffHKD, '' as wBonusType, '' as wCondition, '' as wRollTranNo, '' as wShowType, 
			'H' as wTranType, ' ' AS wIsLocalCapital, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, c.wIsRewards,
			ccc.wCurrCode,
			sum((CASE WHEN wRollTypeCode ='C' THEN wCommSettle ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='S' THEN wCommSettle ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='I' THEN wCommSettle ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wCommSettle ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wCommSettle ELSE 0 END)) as wC_Comm
		From #sAllCompAgent	as p -- modified by Clifford
		LEFT JOIN #sLocCompList lc ON p.wCompNo = lc.wCompNo AND lc.wCageCodeIn = p.wCageCodeIn
		Left Join #sCommList c on c.wCompNo = p.wCompNo AND c.wCageCodeIn = lc.wCageCodeIn And c.wAgentCodeIn = p.wAgentCodeIn
		Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = p.wAgentCodeIn AND s.wLocationGrp  = lc.wLocationGrp
		LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = p.wCompNo
		Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'	-- LocationCurrCode to HKD Fxate (For Drink To Cash)
			-- wAgentCodeIn != '1000000000'
		Group by p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn, ccc.wCurrCode, c.wIsRewards

	*/

-- Month Details

-- Add Detail
        INSERT  INTO #sMthEndLst
                ( wCompNo ,
               --   wCageCodeIn ,
                  wAgentCodeIn ,
                  wDnAgentCodeIn ,
              --    wTableType ,
              --    wPlayType ,
              --    wChipCode ,
                  wCurrCode ,
              --    wCustType ,
               --   wCurrCodeLocal ,
              --    wFxRateCurrToLocal ,
                 -- wFxRateDivideCurrToLocal ,
                  wC_RollOrg ,
                  wC_Roll ,
                --  wC_CommRate ,
                 -- wC_DrinkRate ,
                  wC_Comm ,
                  wC_Drink ,
                  wC_CommOrg ,
                  wS_RollOrg ,
                  wS_Roll ,
               --   wS_CommRate ,
                 -- wS_DrinkRate ,
                  wS_Comm ,
                  wS_Drink ,
                  wS_CommOrg ,
                  wI_RollOrg ,
                  wI_Roll ,
                --  wI_CommRate ,
                  --wI_DrinkRate ,
                  wI_Comm ,
                  wI_Drink ,
                  wI_CommOrg ,
                  wCI_RollOrg ,
                  wCI_Roll ,
               --   wCI_CommRate ,
               --   wCI_DrinkRate ,
                  wCI_Comm ,
                  wCI_Drink ,
                  wCI_CommOrg ,
                  wMI_RollOrg ,
                  wMI_Roll ,
               --   wMI_CommRate ,
                 -- wMI_DrinkRate ,
                  wMI_Comm ,
                  wMI_Drink ,
                  wMI_CommOrg ,
               --   wBFDrink ,
                --  wBFExp ,
                --  wBFExpDeduct ,
                 -- wPenaltyDeduct ,
               --   wPenalty ,
               --   wBFPenalty ,
                  wCurTotComm ,
                  wCurTotCommOrg 
                  --wCurTotDrink ,
                  --wCurTotExp_Org ,
                  --wCurTotExp ,
                  --wCurTotDrinkRemain_Share ,
                  --wCurTotDrinkRemain_NonShare ,
                  --wDrinkRemain ,
                  --wDrinkToNextMonth ,
                  --wDrinkToCash ,
                  --wDrinkToCashSettle ,
                  --wDrinkToCashRate ,
                  --wDrinkShareExpirePeriod ,
                  --wDrinkNonShareExpirePeriod ,
                  --wBFExpRemain ,
                  --wBFExpRemainFinal_Normal ,
                  --wBFExpRemainFinal_Card ,
                  --wExpRemain ,
                  --wExpRemainFinal_Normal ,
                  --wExpRemainFinal_Card ,
                  --wCommission ,
                  --wCommissionCutoff ,
                  --wSettleCurrCode ,
                  --wFxRateCurrToHKD ,
                  --wFxRateDivideCurrToHKD ,
                  --wFxRateLocalToHKD_Exp ,
                --  wCommissionHKD ,
                 -- wCommissionCutoffHKD ,
                --  wBonusType ,
                --  wCondition ,
                --  wRollTranNo ,
              --    wShowType ,
                --  wTranType --,
                  --wIsLocalCapital ,
                  --wIsTelbRolling ,
                  --wIsSCGunner ,
                  --wPointSettleType ,
                  --wIsRewards ,
                  --wCommSettleCurrCode ,
                  --wC_CommSettle ,
                  --wS_CommSettle ,
                  --wI_CommSettle ,
                  --wCI_CommSettle ,
                  --wMI_CommSettle
		        )
                SELECT  cd.wCompNo ,
                      --  cd.wCageCodeIn ,
                        cd.wAgentCodeIn ,
                        cd.wDnAgentCodeIn ,
                     --   cd.wTableType ,
                     --   wPlayType ,
                     --   wChipCode ,
                        cd.wCurr ,
                      --  cd.wCustType ,
                      --  cd.wCurrCodeLocal ,
                     --   cd.wFxRateCurrToLocal ,
                      --  cd.wFxRateDivideCurrToLocal ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wRollingOrg
                                   ELSE 0
                              END )) AS wC_RollOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wRolling
                                   ELSE 0
                              END )) AS wC_Roll ,
                 --       MAX(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wCommRate
                  --                 ELSE 0
                  --            END )) AS wC_CommRate ,
                        --MAX(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wDrinkRate
                        --           ELSE 0
                        --      END )) AS wC_DrinkRate ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wComm
                                   ELSE 0
                              END )) AS wC_Comm ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wDrinkShare + wDrinkNonShare
                                   ELSE 0
                              END )) AS wC_Drink ,
                        ROUND(SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wCommOrg
                                         ELSE 0
                                    END )), 4) AS wC_CommOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wRollingOrg
                                   ELSE 0
                              END )) AS wS_RollOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wRolling
                                   ELSE 0
                              END )) AS wS_Roll ,
                      --  MAX(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wCommRate
                       --            ELSE 0
                      --        END )) AS wS_CommRate ,
                        --MAX(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wDrinkRate
                        --           ELSE 0
                        --      END )) AS wS_DrinkRate ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wComm
                                   ELSE 0
                              END )) AS wS_Comm ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wDrinkShare + wDrinkNonShare
                                   ELSE 0
                              END )) AS wS_Drink ,
                        ROUND(SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wCommOrg
                                         ELSE 0
                                    END )), 4) AS wS_CommOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wRollingOrg
                                   ELSE 0
                              END )) AS wI_RollOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wRolling
                                   ELSE 0
                              END )) AS wI_Roll ,
                   --     MAX(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wCommRate
                   --                ELSE 0
                    --          END )) AS wI_CommRate ,
                        --MAX(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wDrinkRate
                        --           ELSE 0
                        --      END )) AS wI_DrinkRate ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wComm
                                   ELSE 0
                              END )) AS wI_Comm ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wDrinkShare + wDrinkNonShare
                                   ELSE 0
                              END )) AS wI_Drink ,
                        ROUND(SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wCommOrg
                                         ELSE 0
                                    END )), 4) AS wI_CommOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wRollingOrg
                                   ELSE 0
                              END )) AS wCI_RollOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wRolling
                                   ELSE 0
                              END )) AS wCI_Roll ,
                  --      MAX(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wCommRate
                   --                ELSE 0
                    --          END )) AS wCI_CommRate ,
                        --MAX(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wDrinkRate
                        --           ELSE 0
                        --      END )) AS wCI_DrinkRate ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wComm
                                   ELSE 0
                              END )) AS wCI_Comm ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wDrinkShare + wDrinkNonShare
                                   ELSE 0
                              END )) AS wCI_Drink ,
                        ROUND(SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wCommOrg
                                         ELSE 0
                                    END )), 4) AS wCI_CommOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wRollingOrg
                                   ELSE 0
                              END )) AS wMI_RollOrg ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wRolling
                                   ELSE 0
                              END )) AS wMI_Roll ,
                 --       MAX(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wCommRate
                  --                 ELSE 0
                 --             END )) AS wMI_CommRate ,
                        --MAX(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wDrinkRate
                        --           ELSE 0
                        --      END )) AS wMI_DrinkRate ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wComm
                                   ELSE 0
                              END )) AS wMI_Comm ,
                        SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wDrinkShare + wDrinkNonShare
                                   ELSE 0
                              END )) AS wMI_Drink ,
                        ROUND(SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wCommOrg
                                         ELSE 0
                                    END )), 4) AS wMI_CommOrg ,
                       -- 0 AS wBFDrink ,
                     --   0 AS wBFExp ,
                      --  0 AS wBFExpDeduct ,
                     --   0 AS wPenaltyDeduct ,
                      --  0 AS Penalty ,
                      --  0 AS wBFPenalty ,
                        ROUND(SUM(cd.wComm), 4) AS wCurTotComm ,
                        ROUND(SUM(cd.wCommOrg), 4) AS wCurTotCommOrg 
                       -- ROUND(SUM(cd.wDrinkShare + cd.wDrinkNonShare), 2) AS wCurTotDrink ,
                        --0 AS wCurTotExp_Org ,
                        --0 AS wCurTotExp ,
                        --0 AS wCurTotDrinkRemain_Share ,
                        --0 AS wCurTotDrinkRemain_NonShare ,
                        --0 AS wDrinkRemain ,
                        --0 AS wDrinkToNextMonth ,
                        --0 AS wDrinkToCash ,
                        --0 AS wDrinkToCashSettle ,
                        --0 AS wDrinkToCashRate ,
                        --'' AS wDrinkShareExpirePeriod ,
                        --'' AS wDrinkNonShareExpirePeriod ,
                        --0 AS wBFExpRemain ,
                        --0 AS wBFExpRemainFinal_Normal ,
                        --0 AS wBFExpRemainFinal_Card ,
                        --0 AS wExpRemain ,
                        --0 AS wExpRemainFinal_Normal ,
                        --0 AS wExpRemainFinal_Card ,
                        --0 AS wCommission ,
                        --0 AS wCommissionCutoff ,
                        --MAX(( CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cd.wSettleCurrCode
                        --           ELSE NULL
                        --      END )) AS wSettleCurrCode ,
                        --MAX(( CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cu.wFxRate
                        --           ELSE NULL
                        --      END )) AS wFxRateCurrToHKD ,
                        --MAX(( CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cu.wFxRateDivide
                        --           ELSE NULL
                        --      END )) AS wFxRateDivideCurrToHKD ,
                       -- MAX(cd.wFxRateCurrToHKD) AS wFxRateCurrToHKD ,
                       -- NULL AS wCommissionHKD ,
                       -- NULL AS wCommissionCutoffHKD ,
                      --  ( CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType
                       --        ELSE ''
                      --    END ) AS wBonusType ,
                        --cd.wCondition ,
                        --( CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo
                        --       ELSE ''
                        --  END ) AS wRollTranNo ,
                     --   cd.wShowType ,
                   --     'D' --,
                        --cd.wIsLocalCapital ,
                        --cd.wIsTelbRolling ,
                        --cd.wIsSCGunner ,
                        --cd.wPointSettleType ,
                        --cd.wIsRewards ,
                        --cd.wCommSettleCurrCode ,
                        --SUM(( CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wCommSettle
                        --           ELSE 0
                        --      END )) AS wC_CommSettle ,
                        --SUM(( CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wCommSettle
                        --           ELSE 0
                        --      END )) AS wS_CommSettle ,
                        --SUM(( CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wCommSettle
                        --           ELSE 0
                        --      END )) AS wI_CommSettle ,
                        --SUM(( CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wCommSettle
                        --           ELSE 0
                        --      END )) AS wCI_CommSettle ,
                        --SUM(( CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wCommSettle
                        --           ELSE 0
                        --      END )) AS wMI_CommSettle
                FROM    #sCommListDtl cd
                        LEFT JOIN #sCurrList cu ON cu.wTableType = cd.wTableType
                                                   AND cu.wCurr = cd.wCurr
                                                   AND cu.wToCurr = 'HKD'
                GROUP BY cd.wCompNo ,
                       -- cd.wCageCodeIn ,
                        cd.wAgentCodeIn ,
                        cd.wDnAgentCodeIn ,
                      --  cd.wTableType ,
                     --   wPlayType ,
                      --  wChipCode ,
                        cd.wCurr;
                     --   cd.wCustType ,
                     --   cd.wCurrCodeLocal ,
                     --   cd.wFxRateCurrToLocal ,
                     --   cd.wFxRateDivideCurrToLocal ,
                        --( CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType
                        --       ELSE ''
                        --  END ) ,
                        --cd.wCondition ,
                        --( CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo
                        --       ELSE ''
                        --  END ) ,
                        --cu.wFxRate ,
                        --cu.wFxRateDivide ,
                        --cd.wShowType ,
                        --cd.wCommRate ,
                        ----cd.wDrinkRate ,
                        --cd.wIsLocalCapital;
                       -- cd.wIsTelbRolling ,
                       -- cd.wIsSCGunner ,
                       -- cd.wPointSettleType ,
                       -- cd.wIsRewards ,
                       -- cd.wCommSettleCurrCode;

		
		
		---------------------------------------------------------------------------------------------------------------
		-- return 
        WITH    cteMthEndComm
                  AS ( SELECT   me.wAgentCodeIn ,
                                me.wDnAgentCodeIn ,
                                da.wCName AS wDnAgentCName ,
                                da.wAgentCode AS wDnAgentCode ,
                                me.wCompNo ,
				--me.wCageCodeIn,
                                mc.wCName AS wCompCName ,
                                me.wCurrCode ,
                                me.wC_RollOrg AS wC_Roll ,
                                me.wC_CommOrg AS wC_Comm ,
                                me.wS_RollOrg AS wS_Roll ,
                                me.wS_CommOrg AS wS_Comm ,
                                me.wI_RollOrg AS wI_Roll ,
                                me.wI_CommOrg AS wI_Comm ,
                                me.wCI_RollOrg AS wCI_Roll ,
                                me.wCI_CommOrg AS wCI_Comm ,
                                me.wMI_RollOrg AS wMI_Roll ,
                                me.wMI_CommOrg AS wMI_Comm ,
                                me.wCurTotCommOrg AS wCurTotComm ,
                                me.wC_Drink ,
                                me.wS_Drink ,
                                me.wI_Drink ,
                                me.wCI_Drink ,
                                me.wMI_Drink ,
                                ( CASE WHEN mc.wDrinkGrp = 0 THEN ( wC_Drink + wS_Drink + wI_Drink + wCI_Drink + wMI_Drink )
                                       ELSE 0
                                  END ) AS wDrinkShare ,
                                ( CASE WHEN mc.wDrinkGrp = 1 THEN ( wC_Drink + wS_Drink + wI_Drink + wCI_Drink + wMI_Drink )
                                       ELSE 0
                                  END ) AS wDrinkNonShare
                       FROM     #sMthEndLst me
                                INNER JOIN dbo.mAgent da ON da.wAgentCodeIn = me.wDnAgentCodeIn
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = me.wCompNo
                     )
            SELECT  me.wAgentCodeIn ,
                    me.wCurrCode ,
                    SUM(wC_Roll + me.wS_Roll + me.wI_Roll + me.wCI_Roll + me.wMI_Roll) AS wRolling ,
                    CAST(SUM(wC_Roll / sscl.wFxRateDivide + me.wS_Roll / sscl.wFxRateDivide + me.wI_Roll / sscl.wFxRateDivide + me.wCI_Roll / sscl.wFxRateDivide + me.wMI_Roll / sscl.wFxRateDivide) AS NUMERIC(18, 4)) AS wRollingHKD ,
                    SUM(wCurTotComm) AS wComm ,
                    CAST(SUM(me.wCurTotComm / sscl.wFxRateDivide) AS NUMERIC(18, 4)) AS wCommHKD ,
                    SUM(wDrinkShare) AS wDrinkShare ,
                    SUM(wDrinkShare / sscl.wFxRateDivide) AS wDrinkShareHKD ,
                    SUM(me.wDrinkNonShare) AS wDrinkNonShare ,
                    CAST(SUM(me.wDrinkNonShare / sscl.wFxRateDivide) AS NUMERIC(18, 4)) AS wDrinkNonShareHKD
            FROM    cteMthEndComm me
                    INNER JOIN #sSettleCurrList sscl ON sscl.wCurrCode = me.wCurrCode
                                                        AND sscl.wToCurrCode = 'HKD'
            GROUP BY me.wAgentCodeIn ,
                    me.wCurrCode;
	

        SPReturn:
        IF ( @pRtnCode > 0 )
            BEGIN	
                EXEC spa.WriteErrorLog @sCompNoMain, @pCompNo, N'spq.GetMthEndComm', @pErrMessage, @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT;
            END; 			

        IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
            DROP TABLE #sCurrList;
        IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
            DROP TABLE #sCompCurrCode;
        IF OBJECT_ID('tempdb..#sRollList_Bonus') IS NOT NULL
            DROP TABLE #sRollList_Bonus;   
        IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
            DROP TABLE #sMthEndLst;
        IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
            DROP TABLE #sRateList;
        IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
            DROP TABLE #sRollList;
        IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
            DROP TABLE #sCommList;
        IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
            DROP TABLE #sCommListDtl;
        IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
            DROP TABLE #sLocCompList;
        IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
            DROP TABLE #sExcludeRollingCurr;
        IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
            DROP TABLE #sLineGrpLst;
        IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
            DROP TABLE #sIOUBonus;
        IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
            DROP TABLE #sAgentSettleLevelList;
        IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL
            DROP TABLE #sExcludeAgentLst;
        IF OBJECT_ID('tempdb..#sAgentSettleAtMacauList') IS NOT NULL
            DROP TABLE #sAgentSettleAtMacauList;
        IF OBJECT_ID('tempdb..#sMthEnd_BPlayList') IS NOT NULL
            DROP TABLE #sMthEnd_BPlayList;
        IF OBJECT_ID('tempdb..#sBPlayList') IS NOT NULL
            DROP TABLE #sBPlayList;
        IF OBJECT_ID('tempdb..#sMthEnd_RollLst') IS NOT NULL
            DROP TABLE #sMthEnd_RollLst;
        IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
            DROP TABLE #sSettleCurrList;
    END;
GO
