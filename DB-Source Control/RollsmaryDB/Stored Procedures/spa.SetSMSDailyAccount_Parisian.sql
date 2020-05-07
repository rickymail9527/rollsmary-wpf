SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
                         
CREATE    PROCEDURE [spa].[SetSMSDailyAccount_Parisian]
    (
      @pDate DATE ,
      @pMainCompNo INT ,
      @pUpdby BIGINT ,
      @pSMSType VARCHAR(50) ,
      @pSMSGrp VARCHAR(50) ,
      @pUserType VARCHAR(10) ,
      @pNoOp CHAR(1) = 'N' ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS --
--DECLARE @pDate DATE = '2018-10-19' ,
--    @pMainCompNo INT ,
--    @pUpdby BIGINT ,
--    @pSMSType VARCHAR(50) ,
--    @pSMSGrp VARCHAR(50) ,
--    @pUserType VARCHAR(10) ,
--    @pNoOp CHAR(1) = 'N' ,
--    @pNonceToken VARCHAR(64) ,
--    @pErrCode INT = 0 ,
--    @pErrMsg NVARCHAR(200);


    SET NOCOUNT ON;
   
    DECLARE @sBeginTranCount INT = 0;   
    DECLARE @sUpdbyID VARCHAR(15)= '';
    DECLARE @sYearMth VARCHAR(6);
    DECLARE @sStartDate DATE;
    DECLARE @sEndDate DATE;
    DECLARE @sExcludeCompLst TABLE ( wCompNo INT );
    DECLARE @sEarlyMthEndCompLst TABLE ( wCompNo INT );
    DECLARE @sLastCompWinLoss NUMERIC(18, 4);
    
	
    DECLARE @sWinLoss NUMERIC(18, 4);	
    DECLARE @sWinLoss_Mth NUMERIC(18, 4);	
    DECLARE @sWinLoss_Suncity NUMERIC(18, 4);	
    DECLARE @sWinLoss_Parisian NUMERIC(18, 4);	
    DECLARE @sWinLoss_Suncity_Mth NUMERIC(18, 4);	
    DECLARE @sWinLoss_Parisian_Mth NUMERIC(18, 4);	
    DECLARE @sCompWinLoss NUMERIC(18, 4);
	
    DECLARE @sCompWinLoss_Mth NUMERIC(18, 4);
    DECLARE @sCompWinLoss_Parisian NUMERIC(18, 4);
    DECLARE @sCompWinLoss_Parisian_Mth NUMERIC(18, 4);

    DECLARE @sBuyChipAmt NUMERIC(18, 4);
    DECLARE @sBuyChipAmt_Mth NUMERIC(18, 4);
    DECLARE @sBuyChipAmt_SunCity NUMERIC(18, 4);
    DECLARE @sBuyChipAmt_Parisian NUMERIC(18, 4);
    DECLARE @sBuyChipAmt_SunCity_Mth NUMERIC(18, 4);
    DECLARE @sBuyChipAmt_Parisian_Mth NUMERIC(18, 4);

--DECLARE @sLastBuyChipAmt NUMERIC(18, 4);
--DECLARE @sTotARolling NUMERIC(18, 4);
--DECLARE @sCurCompWinLoss_Disc NUMERIC(18, 4);    
--DECLARE @sCurCustWinLossB_Disc NUMERIC(18, 4);
--DECLARE @sCurCompWinLossB_Ext_Disc NUMERIC(18, 4);


    --DECLARE @sLastMthDate DATE;	
    --DECLARE @sLastMthYearMth VARCHAR(6);
    --DECLARE @sLastMthStartDate DATE;
    --DECLARE @sLastMthEndDate DATE;
    --DECLARE @sLastMthTotBuyChip NUMERIC(18, 4);

    --DECLARE @sLastYearDate DATE;	
    --DECLARE @sLastYearOfYearMth VARCHAR(6);
    --DECLARE @sLastYearStartDate DATE;
    --DECLARE @sLastYearEndDate DATE;
    --DECLARE @sLastYearTotBuyChip NUMERIC(18, 4);
	
    DECLARE @sMessage NVARCHAR(MAX);
    --DECLARE @sBasicRatio NUMERIC(18, 4);
    --DECLARE @sActualRatio NUMERIC(18, 4);
    --DECLARE @sActualARatio NUMERIC(18, 4);


    SET @sYearMth = CONVERT(VARCHAR(6), @pDate, 112);
    SET @sStartDate = CONVERT(DATE, @sYearMth + '01', 112);
    SET @sEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sStartDate));
    
    --SET @sLastMthDate = DATEADD(MONTH, -1, @pDate);
    --SET @sLastMthYearMth = CONVERT(VARCHAR(6), @sLastMthDate, 112);
    --SET @sLastMthStartDate = CONVERT(DATE, @sLastMthYearMth + '01', 112);
    --SET @sLastMthEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastMthStartDate));

    --SET @sLastYearDate = DATEADD(YEAR, -1, @pDate);
    --SET @sLastYearOfYearMth = CONVERT(VARCHAR(6), @sLastYearDate, 112);
    --SET @sLastYearStartDate = CONVERT(DATE, @sLastYearOfYearMth + '01', 112);
    --SET @sLastYearEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastYearStartDate));
    
    DECLARE @sCurrRate TABLE
        (
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );

    CREATE TABLE #sSettlePeriod
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );
	
    --CREATE TABLE #sSettlePeriodRolling
    --    (
    --      wCompNo INT ,
    --      wLocationGrp VARCHAR(15) ,
    --      wStartDate DATE NOT NULL ,
    --      wEndDate DATE NOT NULL ,
    --      wYearMth VARCHAR(6) NOT NULL
    --    );
    --CREATE TABLE #sLastMthSettlePeriodBuyChip
    --    (
    --      wCompNo INT ,
    --      wLocationGrp VARCHAR(15) ,
    --      wStartDate DATE NOT NULL ,
    --      wEndDate DATE NOT NULL ,
    --      wYearMth VARCHAR(6) NOT NULL
    --    );

    --CREATE TABLE #sLastYearSettlePeriodBuyChip
    --    (
    --      wCompNo INT ,
    --      wLocationGrp VARCHAR(15) ,
    --      wStartDate DATE NOT NULL ,
    --      wEndDate DATE NOT NULL ,
    --      wYearMth VARCHAR(6) NOT NULL
    --    );

    CREATE TABLE #sCompanyLstWithRate
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(30) ,
          wCurrCode VARCHAR(3) ,
          wToCurrCode VARCHAR(3) ,
          wFxRate NUMERIC(12, 6) ,
          wFxRateDivide NUMERIC(12, 6)
        );


    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

    SELECT  @sUpdbyID = mu.wUsrId
    FROM    dbo.mUsr mu
    WHERE   mu.RowID = @pUpdby;
	
    INSERT  INTO @sExcludeCompLst
            ( wCompNo
            )
            SELECT  CAST(item AS INT)
            FROM    dbo.fnSplit('15, 19, 22, 24, 60, 62, 95, 38, 41, 96, 97', ',');	  
			

    INSERT  INTO #sSettlePeriod
            ( wCompNo ,
              wLocationGrp ,
              wStartDate ,
              wEndDate ,
              wYearMth
            )
            SELECT  mc.wCompNo ,
                    mc.wLocationGrp ,
                    @sStartDate ,
                    @sEndDate ,
                    @sYearMth AS wYearMth
            FROM    dbo.mCompany mc
            WHERE   mc.wStatus = 'A'
                   -- AND mc.wLocationGrp = 'mac01'
                    AND mc.wCompNo = 80	--	巴黎人
                    AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                            FROM    @sExcludeCompLst );
    
    --INSERT  INTO #sSettlePeriodRolling
    --        ( wCompNo ,
    --          wLocationGrp ,
    --          wStartDate ,
    --          wEndDate ,
    --          wYearMth
    --        )
    --        SELECT  wCompNo ,
    --                wLocationGrp ,
    --                wStartDate ,
    --                wEndDate ,
    --                wYearMth
    --        FROM    #sSettlePeriod;

    --INSERT  INTO #sLastMthSettlePeriodBuyChip
    --        ( wCompNo ,
    --          wLocationGrp ,
    --          wStartDate ,
    --          wEndDate ,
    --          wYearMth
    --        )
    --        SELECT  wCompNo ,
    --                wLocationGrp ,
    --                @sLastMthStartDate ,
    --                @sLastMthEndDate ,
    --                wYearMth
    --        FROM    #sSettlePeriod;            

    --INSERT  INTO #sLastYearSettlePeriodBuyChip
    --        ( wCompNo ,
    --          wLocationGrp ,
    --          wStartDate ,
    --          wEndDate ,
    --          wYearMth
    --        )
    --        SELECT  wCompNo ,
    --                wLocationGrp ,
    --                @sLastYearStartDate ,
    --                @sLastYearEndDate ,
    --                wYearMth
    --        FROM    #sSettlePeriod;   

   
    WITH    cteEarlyOneDaySettle
              AS ( SELECT  DISTINCT
                            wCompNo
                   FROM     dbo.mAccountingSettle
                   WHERE    wStatus = 'A'
                            AND wType = 'WINLOSS_SMS_EARLY_MTHEND'
                            AND wEffectYearMth <= FORMAT(@pDate, 'yyyyMM')
                            AND ( wExpiryYearMth = ''
                                  OR wExpiryYearMth >= FORMAT(@pDate, 'yyyyMM')
                                )
                 )
        -- 月前一天Month End
    INSERT  INTO @sEarlyMthEndCompLst
            ( wCompNo
            )
            SELECT  wCompNo
            FROM    cteEarlyOneDaySettle;

    UPDATE  s
    SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
            s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    FROM    #sSettlePeriod s
            INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;
			
 --SELECT * FROM #sSettlePeriod;
	
    --UPDATE  s
    --SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
    --        s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    --FROM    #sLastMthSettlePeriodBuyChip s
    --        INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;

    --UPDATE  s
    --SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
    --        s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    --FROM    #sLastYearSettlePeriodBuyChip s
    --        INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;

    --UPDATE  s
    --SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
    --        s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    --FROM    #sSettlePeriodRolling s; 
	   
    INSERT  INTO @sCurrRate
            ( wCurrCode ,
              wToCurrCode ,
              wFxRate ,
              wFxRateDivide
            )
            SELECT  fgcla.wCurr ,
                    fgcla.wToCurr ,
                    fgcla.wFxRate ,
                    fgcla.wFxRateDivide
            FROM    dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') AS fgcla;

    INSERT  INTO #sCompanyLstWithRate
            ( wCompNo ,
              wLocationGrp ,
              wCurrCode ,
              wToCurrCode ,
              wFxRate ,
              wFxRateDivide
            )
            SELECT  mc.wCompNo ,
                    mc.wLocationGrp ,
                    cu.wCurrCode ,
                    cu.wToCurrCode ,
                    cu.wFxRate ,
                    cu.wFxRateDivide
            FROM    dbo.mCompany mc WITH ( NOLOCK )
                    CROSS JOIN @sCurrRate cu
            WHERE   mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
                    AND mc.wStatus = 'A'
                    AND mc.wCompNo = 80		--	巴黎人
                    AND mc.wLocationGrp = 'mac01';

    UPDATE  c
    SET     c.wFxRate = 1 ,
            c.wFxRateDivide = 1
    FROM    #sCompanyLstWithRate c
    WHERE   c.wCurrCode = 'CNY'
            AND c.wToCurrCode = 'HKD';

    DECLARE @sBase INT = 10000;	

    SELECT  
			--太陽城上下數(日)
            @sWinLoss_Suncity = SUM(CASE WHEN cwlt.wDate = @pDate
                                              AND cwltd.wCompName = 'SUNCITY' THEN ISNULL(cwltd.wWinLossAmt, 0) / c.wFxRateDivide
                                         ELSE 0
                                    END) / @sBase ,
            
			--太陽城上下數(月)
            @sWinLoss_Suncity_Mth = SUM(CASE WHEN cwlt.wDate = @pDate
                                                  AND cwltd.wCompName = 'SUNCITY' THEN cwltd.wWinLossAmt / c.wFxRateDivide
                                             ELSE 0
                                        END) / @sBase ,

			--太陽城 (日轉)
            @sBuyChipAmt_SunCity = SUM(CASE WHEN cwlt.wDate = @pDate
                                                 AND cwltd.wCompName = 'SUNCITY' THEN cwltd.wBuyChipAmt / c.wFxRateDivide
                                            ELSE 0
                                       END) / @sBase ,
			
			--太陽城 (月轉)
            @sBuyChipAmt_SunCity_Mth = SUM(CASE WHEN cwltd.wCompName = 'SUNCITY' THEN cwltd.wBuyChipAmt / c.wFxRateDivide
                                                ELSE 0
                                           END) / @sBase ,            
			
			--巴黎人上下數(日)
            @sWinLoss_Parisian = SUM(CASE WHEN cwlt.wDate = @pDate
                                               AND cwltd.wCompName != 'SUNCITY' THEN cwltd.wWinLossAmt / c.wFxRateDivide
                                          ELSE 0
                                     END) / @sBase ,
            
			--巴黎人上下數(月)
            @sWinLoss_Parisian_Mth = SUM(CASE WHEN cwlt.wDate = @pDate
                                                   AND cwltd.wCompName != 'SUNCITY' THEN cwltd.wWinLossAmt / c.wFxRateDivide
                                              ELSE 0
                                         END) / @sBase ,

			--巴黎人 (日轉)
            @sBuyChipAmt_Parisian = SUM(CASE WHEN cwlt.wDate = @pDate
                                                  AND cwltd.wCompName != 'SUNCITY' THEN cwltd.wBuyChipAmt / c.wFxRateDivide
                                             ELSE 0
                                        END) / @sBase ,
			
			--巴黎人 (月轉)
            @sBuyChipAmt_Parisian_Mth = SUM(CASE WHEN cwltd.wCompName != 'SUNCITY' THEN cwltd.wBuyChipAmt / c.wFxRateDivide
                                                 ELSE 0
                                            END) / @sBase ,

			-- 公務數(日)
            @sCompWinLoss = SUM(CASE WHEN cwlt.wDate = @pDate THEN cwltd.wCasinoWinLossAmt / c.wFxRateDivide
                                     ELSE 0
                                END) / @sBase ,
            
			-- 公務數(月)
            @sCompWinLoss_Mth = SUM(cwltd.wCasinoWinLossAmt / c.wFxRateDivide) / @sBase ,
			
			-- 日轉
            @sBuyChipAmt = SUM(CASE WHEN cwlt.wDate = @pDate THEN cwltd.wBuyChipAmt / c.wFxRateDivide
                                    ELSE 0
                               END) / @sBase ,			
			
			-- 月轉
            @sBuyChipAmt_Mth = SUM(cwltd.wBuyChipAmt / c.wFxRateDivide) / @sBase
    FROM    dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
            INNER JOIN dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwlt.wCompNo
            INNER JOIN #sCompanyLstWithRate c ON c.wCompNo = cwlt.wCompNo
                                                 AND c.wCurrCode = cwltd.wCurrCode
                                                 AND c.wToCurrCode = 'HKD'
    WHERE   cwlt.wDate >= sp.wStartDate
            AND cwlt.wDate <= @pDate;
			

   /**************************************************************************************Begin of Message*****************************************************************************************/ 
       
    SET @sMessage = N'老闆: ' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'日巴黎人各團上下數如下:' + CHAR(13);
    SET @sMessage = @sMessage + N'(太陽城)日' + ( CASE WHEN @sWinLoss_Suncity = 0 THEN '0'
                                                   ELSE dbo.fnGetWinLossTemplate(ROUND(@sWinLoss_Suncity, 0, 1), DEFAULT)
                                              END ) + N'萬;月' + ( CASE WHEN @sWinLoss_Suncity_Mth = 0 THEN '0'
                                                                      ELSE dbo.fnGetWinLossTemplate(ROUND(@sWinLoss_Suncity_Mth, 0, 1), DEFAULT)
                                                                 END ) + N'萬;日轉' + ( CASE WHEN @sBuyChipAmt_SunCity = 0 THEN '0'
                                                                                          ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt_SunCity, 0, 1), DEFAULT)
                                                                                     END ) + N'萬;月轉' + ( CASE WHEN @sBuyChipAmt_SunCity_Mth = 0 THEN '0'
                                                                                                              ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt_SunCity_Mth, 0, 1), DEFAULT)
                                                                                                         END ) + N'萬;' + CHAR(13);
    SET @sMessage = @sMessage + N'(巴黎人)日' + ( CASE WHEN @sWinLoss_Parisian = 0 THEN '0'
                                                   ELSE dbo.fnGetWinLossTemplate(ROUND(@sWinLoss_Parisian, 0, 1), DEFAULT)
                                              END ) + N'萬;月' + ( CASE WHEN @sWinLoss_Parisian_Mth = 0 THEN '0'
                                                                      ELSE dbo.fnGetWinLossTemplate(ROUND(@sWinLoss_Parisian_Mth, 0, 1), DEFAULT)
                                                                 END ) + N'萬;日轉' + ( CASE WHEN @sBuyChipAmt_Parisian = 0 THEN '0'
                                                                                          ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt_Parisian, 0, 1), DEFAULT)
                                                                                     END ) + N'萬;月轉' + ( CASE WHEN @sBuyChipAmt_Parisian_Mth = 0 THEN '0'
                                                                                                              ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt_Parisian_Mth, 0, 1), DEFAULT)
                                                                                                         END ) + N'萬;' + CHAR(13);
    SET @sMessage = @sMessage + N'兩團公務數日' + ( CASE WHEN @sCompWinLoss = 0 THEN '0'
                                                   ELSE dbo.fnGetWinLossTemplate(ROUND(@sCompWinLoss, 0, 1), DEFAULT)
                                              END ) + N'萬;月' + ( CASE WHEN @sCompWinLoss_Mth = 0 THEN '0'
                                                                      ELSE dbo.fnGetWinLossTemplate(ROUND(@sCompWinLoss_Mth, 0, 1), DEFAULT)
                                                                 END ) + N'萬;日轉' + ( CASE WHEN @sBuyChipAmt = 0 THEN '0'
                                                                                          ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt, 0, 1), DEFAULT)
                                                                                     END ) + N'萬;月轉' + ( CASE WHEN @sBuyChipAmt_Mth = 0 THEN '0'
                                                                                                              ELSE dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt_Mth, 0, 1), DEFAULT)
                                                                                                         END ) + N'萬;' + CHAR(13);
  
    SET @sMessage = @sMessage + N'(以上數據均以港幣結算)…會計' + @sUpdbyID;    

    /**************************************************************************************End of Message*****************************************************************************************/

    BEGIN TRY
    --SELECT  @sMessage;
		
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
	   
        DECLARE @sInsertXml XML;

        SET @sInsertXml = ( SELECT  0 AS RowID ,
                                    'I' AS RecordState ,
                                    @pDate AS wDate ,
                                    @pSMSType AS wSMSType ,
                                    @pSMSGrp AS wSMSGrp ,
                                    @pUserType AS wUserType ,
                                    '' AS wAgentCodeIn ,
                                    @sMessage AS wMessage ,
                                    NULL AS wSendDateTime ,
                                    'A' AS wStatus ,
                                    @pUpdby AS wUpdBy ,
                                    GETDATE() AS wUpdDt
                          FOR
                            XML RAW('Record') ,
                                ROOT('DataSet')
                          );

        EXEC spa.SetSpecialSMS @pXML = @sInsertXml, @pMainCompNo = @pMainCompNo, @pNonceToken = NULL, @pErrCode = @pErrCode OUT, @pErrMsg = @pErrMsg OUT;

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);

        SELECT  @sErrorNum = ERROR_NUMBER() ,
                @sCatchErrorMessage = ERROR_MESSAGE() ,
                @xstate = XACT_STATE() ,
                @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            AND ( @xstate = 1
                  OR @xstate = -1
                )
            BEGIN
		  -- transaction created within this sp
                ROLLBACK;
            END;

	   -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;
    
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
        DROP TABLE #sSettlePeriod;   
 
    IF OBJECT_ID('tempdb..#sCompanyLstWithRate') IS NOT NULL
        DROP TABLE #sCompanyLstWithRate;
 
GO
