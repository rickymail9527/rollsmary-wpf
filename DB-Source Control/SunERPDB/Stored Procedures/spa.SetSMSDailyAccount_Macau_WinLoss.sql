SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSMSDailyAccount_Macau_WinLoss]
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
AS --DECLARE @pDate DATE ='2018-05-08',
 --     @pMainCompNo INT ,
 --     @pUpdby BIGINT ,
 --     @pSMSType VARCHAR(50) ,
 --     @pSMSGrp VARCHAR(50) ,
 --     @pUserType VARCHAR(10) ,
 --     @pNoOp CHAR(1) = 'N' ,
 --     @pNonceToken VARCHAR(64) ,
 --     @pErrCode INT = 0  ,
 --     @pErrMsg NVARCHAR(200)


    SET NOCOUNT ON;
   
    DECLARE @sBeginTranCount INT = 0;   
    DECLARE @sUpdbyID VARCHAR(15)= '';
    DECLARE @sYearMth VARCHAR(6);
    DECLARE @sStartDate DATE;
    DECLARE @sEndDate DATE;
    DECLARE @sExcludeCompLst TABLE ( wCompNo INT );
    DECLARE @sEarlyMthEndCompLst TABLE ( wCompNo INT );
    DECLARE @sLastCompWinLoss NUMERIC(18, 4);
    DECLARE @sCurCompWinLoss NUMERIC(18, 4);
	
    
    DECLARE @sBuyChipAmt NUMERIC(18, 4);
    DECLARE @sLastBuyChipAmt NUMERIC(18, 4);
    DECLARE @sTotARolling NUMERIC(18, 4);
    DECLARE @sCurCompWinLoss_Disc NUMERIC(18, 4);    
    DECLARE @sCurCustWinLossB_Disc NUMERIC(18, 4);
    DECLARE @sCurCompWinLossB_Ext_Disc NUMERIC(18, 4);


    DECLARE @sLastMthDate DATE;	
    DECLARE @sLastMthYearMth VARCHAR(6);
    DECLARE @sLastMthStartDate DATE;
    DECLARE @sLastMthEndDate DATE;
    DECLARE @sLastMthTotBuyChip NUMERIC(18, 4);

    DECLARE @sLastYearDate DATE;	
    DECLARE @sLastYearOfYearMth VARCHAR(6);
    DECLARE @sLastYearStartDate DATE;
    DECLARE @sLastYearEndDate DATE;
    DECLARE @sLastYearTotBuyChip NUMERIC(18, 4);
	
    DECLARE @sMessage NVARCHAR(MAX);
    DECLARE @sBasicRatio NUMERIC(18, 4);
    DECLARE @sActualRatio NUMERIC(18, 4);
    DECLARE @sActualARatio NUMERIC(18, 4);


    SET @sYearMth = CONVERT(VARCHAR(6), @pDate, 112);
    SET @sStartDate = CONVERT(DATE, @sYearMth + '01', 112);
    SET @sEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sStartDate));
    
    SET @sLastMthDate = DATEADD(MONTH, -1, @pDate);
    SET @sLastMthYearMth = CONVERT(VARCHAR(6), @sLastMthDate, 112);
    SET @sLastMthStartDate = CONVERT(DATE, @sLastMthYearMth + '01', 112);
    SET @sLastMthEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastMthStartDate));

    SET @sLastYearDate = DATEADD(YEAR, -1, @pDate);
    SET @sLastYearOfYearMth = CONVERT(VARCHAR(6), @sLastYearDate, 112);
    SET @sLastYearStartDate = CONVERT(DATE, @sLastYearOfYearMth + '01', 112);
    SET @sLastYearEndDate = DATEADD(DAY, -1, DATEADD(MONTH, 1, @sLastYearStartDate));
    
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
	
    CREATE TABLE #sSettlePeriodRolling
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );
    CREATE TABLE #sLastMthSettlePeriodBuyChip
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );

    CREATE TABLE #sLastYearSettlePeriodBuyChip
        (
          wCompNo INT ,
          wLocationGrp VARCHAR(15) ,
          wStartDate DATE NOT NULL ,
          wEndDate DATE NOT NULL ,
          wYearMth VARCHAR(6) NOT NULL
        );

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
    FROM    RollsMary.dbo.mUsr mu
    WHERE   mu.RowID = @pUpdby;
	
    INSERT  INTO @sExcludeCompLst
            ( wCompNo
            )
            SELECT  CAST(item AS INT)
            FROM    RollsMary.dbo.fnSplit('15, 19, 22, 24, 60, 62, 95, 38, 41, 96, 97', ',');	  
			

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
            FROM    RollsMary.dbo.mCompany mc
            WHERE   mc.wStatus = 'A'
                    AND mc.wLocationGrp = 'mac01'
                    AND mc.wCompNo NOT IN ( SELECT  wCompNo
                                            FROM    @sExcludeCompLst );
    
    INSERT  INTO #sSettlePeriodRolling
            ( wCompNo ,
              wLocationGrp ,
              wStartDate ,
              wEndDate ,
              wYearMth
            )
            SELECT  wCompNo ,
                    wLocationGrp ,
                    wStartDate ,
                    wEndDate ,
                    wYearMth
            FROM    #sSettlePeriod;

    INSERT  INTO #sLastMthSettlePeriodBuyChip
            ( wCompNo ,
              wLocationGrp ,
              wStartDate ,
              wEndDate ,
              wYearMth
            )
            SELECT  wCompNo ,
                    wLocationGrp ,
                    @sLastMthStartDate ,
                    @sLastMthEndDate ,
                    wYearMth
            FROM    #sSettlePeriod;            

    INSERT  INTO #sLastYearSettlePeriodBuyChip
            ( wCompNo ,
              wLocationGrp ,
              wStartDate ,
              wEndDate ,
              wYearMth
            )
            SELECT  wCompNo ,
                    wLocationGrp ,
                    @sLastYearStartDate ,
                    @sLastYearEndDate ,
                    wYearMth
            FROM    #sSettlePeriod;   

   
    WITH    cteEarlyOneDaySettle
              AS ( SELECT  DISTINCT
                            wCompNo
                   FROM     RollsMary.dbo.mAccountingSettle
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
			
 
	
    UPDATE  s
    SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
            s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    FROM    #sLastMthSettlePeriodBuyChip s
            INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;

    UPDATE  s
    SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
            s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    FROM    #sLastYearSettlePeriodBuyChip s
            INNER JOIN @sEarlyMthEndCompLst e ON e.wCompNo = s.wCompNo;

    UPDATE  s
    SET     s.wStartDate = DATEADD(DAY, -1, s.wStartDate) ,
            s.wEndDate = DATEADD(DAY, -1, s.wEndDate)
    FROM    #sSettlePeriodRolling s; 
	   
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
            FROM   RollsMary.dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') AS fgcla;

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
            FROM    RollsMary.dbo.mCompany mc WITH ( NOLOCK )
                    CROSS JOIN @sCurrRate cu
            WHERE   mc.wCompNo NOT IN ( SELECT  wCompNo
                                        FROM    @sExcludeCompLst )
                    AND mc.wStatus = 'A'
                    AND mc.wLocationGrp = 'mac01';

    UPDATE  c
    SET     c.wFxRate = 1 ,
            c.wFxRateDivide = 1
    FROM    #sCompanyLstWithRate c
    WHERE   c.wCurrCode = 'CNY'
            AND c.wToCurrCode = 'HKD';

	
	-- 場面數 (B)
    WITH    cteWinLoss
              AS ( SELECT   cwl.wDate ,
                            cwl.wCompNo ,
                            cwl.wCurrCode ,
                            ( CASE WHEN ISNULL(rt.wShowType, '') NOT IN ( '', 'E' ) THEN cwl.wWinLoss
                                   ELSE 0
                              END ) AS wWinLossB ,
                            ISNULL(wlra.wRatio, 100) AS wRatio
                   FROM     RollsMary.dbo.eCustWinLossTran cwl WITH ( NOLOCK )
                            INNER JOIN #sSettlePeriod s ON s.wCompNo = cwl.wCompNo
                            INNER JOIN RollsMary.dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = cwl.wRollTranNo
                            LEFT JOIN RollsMary.dbo.eCompWinLossTranRatio wlra ON wlra.wCode = s.wCompNo
                                                                        AND wlra.wYearMth = s.wYearMth
                                                                        AND wlra.wStatus = 'A'
                                                                        AND wlra.wType = 'COMP'
                   WHERE    cwl.wDate >= s.wStartDate
                            AND cwl.wDate <= @pDate
                 )
        SELECT  @sCurCustWinLossB_Disc = CAST(SUM(cwl.wWinLossB * ( cwl.wRatio / 100 ) * ( CASE WHEN mc.wCurrCode = 'USD' THEN mc.wFxRate
                                                                                                ELSE 1 / mc.wFxRateDivide
                                                                                           END )) AS NUMERIC(18, 6)) / 10000 * -1
        FROM    cteWinLoss cwl
                INNER JOIN #sCompanyLstWithRate mc ON mc.wCompNo = cwl.wCompNo
                                                      AND mc.wCurrCode = cwl.wCurrCode;               
          

    SELECT  @sLastCompWinLoss = SUM(cwltd.wCasinoWinLossAmt) / 10000 ,
            @sLastBuyChipAmt = SUM(cwltd.wBuyChipAmt) / 10000
    FROM    RollsMary.dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
            INNER JOIN RollsMary.dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwlt.wCompNo
    WHERE   cwlt.wDate >= sp.wStartDate
            AND cwlt.wDate < @pDate;
       
    DECLARE @sTest DECIMAL(18, 6);
   
    WITH    cteWinLoss
              AS ( SELECT   sp.wYearMth ,
                            cwlt.wCompNo ,
                            cwltd.wCasinoWinLossAmt ,
                            cwltd.wCasinoWinLossAmt * ISNULL(wlra.wRatio, 100) / 100 AS wCasinoWinLossAmt_Disc ,
                            ( CASE WHEN cwltd.wChipType = 'B'
                                        AND cwltd.wCompName != 'SUNCITY' THEN cwltd.wWinLossAmt
                                   ELSE 0
                              END ) * ISNULL(wlra.wRatio, 100) / 100 AS wCasinoWinLossB_Disc
                   FROM     RollsMary.dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
                            INNER JOIN RollsMary.dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
                            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwlt.wCompNo
                            LEFT JOIN RollsMary.dbo.eCompWinLossTranRatio wlra ON wlra.wCode = sp.wCompNo
                                                                        AND wlra.wYearMth = sp.wYearMth
                                                                        AND wlra.wStatus = 'A'
                                                                        AND wlra.wType = 'COMP'
                   WHERE    cwlt.wDate >= sp.wStartDate
                            AND cwlt.wDate <= @pDate
                 )
        SELECT  @sCurCompWinLoss_Disc = SUM(wCasinoWinLossAmt_Disc) / 10000 ,
                @sCurCompWinLossB_Ext_Disc = SUM(wCasinoWinLossB_Disc) / 10000
        FROM    cteWinLoss;

		


    SELECT -- @sTest=  SUM(CASE WHEN cwltd.wChipType='A' THEN cwltd.wWinLossAmt ELSE 0 END ) / 10000,
            @sCurCompWinLoss = SUM(cwltd.wCasinoWinLossAmt) / 10000 ,
            @sBuyChipAmt = SUM(cwltd.wBuyChipAmt) / 10000
			--@sCurCompWinLossB_Ext = SUM(CASE WHEN cwltd.wChipType='B' AND cwltd.wCompName!='SUNCITY' THEN cwltd.wWinLossAmt ELSE 0 END)/10000
    FROM    RollsMary.dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
            INNER JOIN RollsMary.dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sSettlePeriod sp ON sp.wCompNo = cwlt.wCompNo
    WHERE   cwlt.wDate >= sp.wStartDate
            AND cwlt.wDate <= @pDate;

    SELECT  @sLastMthTotBuyChip = SUM(cwltd.wBuyChipAmt) / 10000
    FROM    RollsMary.dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
            INNER JOIN RollsMary.dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sLastMthSettlePeriodBuyChip sp ON sp.wCompNo = cwlt.wCompNo
    WHERE   cwlt.wDate >= sp.wStartDate
            AND cwlt.wDate <= @sLastMthDate;


    SELECT  @sLastYearTotBuyChip = SUM(cwltd.wBuyChipAmt) / 10000
    FROM    RollsMary.dbo.eCompWinLossTran cwlt WITH ( NOLOCK )
            INNER JOIN RollsMary.dbo.eCompWinLossTranDtl cwltd WITH ( NOLOCK ) ON cwltd.wCompWLTranRowID = cwlt.RowID
            INNER JOIN #sLastYearSettlePeriodBuyChip sp ON sp.wCompNo = cwlt.wCompNo
    WHERE   cwlt.wDate >= sp.wStartDate
            AND cwlt.wDate <= @sLastYearDate;

    --SELECT  ROUND(@sCurCompWinLoss, 0, 1) - ROUND(@sLastCompWinLoss, 0, 1);

    --SELECT  ROUND(@sCurCompWinLoss, 0, 1);
    --SELECT  '@sBuyChipAmt' ,    ROUND(@sBuyChipAmt, 0, 1);

	
    SELECT  @sTotARolling = SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip)
    FROM    RollsMary.dbo.eRollTranDtl rd WITH ( NOLOCK )
            INNER JOIN #sSettlePeriodRolling sp ON sp.wCompNo = rd.wCompNo
            INNER JOIN RollsMary.dbo.eRollTran ert WITH ( NOLOCK ) ON ert.wTranNo = rd.wTranNo
            INNER JOIN RollsMary.dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
    WHERE   rr.wRollRatio <> 0
            AND rd.wDate >= sp.wStartDate
            AND rd.wDate <= @pDate
            AND ISNULL(ert.wShowType, '') IN ( '', 'E' );
   
   
    SET @sTotARolling = ROUND(CAST(@sTotARolling / 10000 AS NUMERIC(18, 4)), 0, 1);


    --SELECT  @sTotARolling;
   
   -------------------------------------------------------------------------------------------------------------------------
   -- OP#21219 每月1號SPECIAL HANDLE: 
   --	貴賓廳總數日上下數	= replace by  全月上下數
   --			 日總買碼	= replace by  全月總買碼

   IF ( DAY(@pDate) = 1 )
    BEGIN
        SET @sLastCompWinLoss = 0;
        SET @sLastBuyChipAmt = 0;
    END;  
	------------------------------------------------------------------------------------------------------------------------



   /**************************************************************************************Begin of Message*****************************************************************************************/ 

    
    SET @sMessage = N'王生: ' + CAST(MONTH(@pDate) AS NVARCHAR(2)) + N'月' + CAST(DAY(@pDate) AS NVARCHAR(2)) + N'澳門區集團上下數如下:' + CHAR(13);
    SET @sMessage = @sMessage + N'澳門貴賓廳總數日' + ( RollsMary.dbo.fnGetWinLossTemplate(ROUND(@sCurCompWinLoss, 0, 1) - ROUND(@sLastCompWinLoss, 0, 1), DEFAULT) ) + N'全月' + ( RollsMary.dbo.fnGetWinLossTemplate(ROUND(@sCurCompWinLoss, 0, 1), DEFAULT) ) + N';' + CHAR(13);
    SET @sMessage = @sMessage + N'澳門貴賓廳日總買碼' + ( RollsMary.dbo.fnGetWinLossTemplate(ROUND(@sBuyChipAmt, 0, 1) - ROUND(@sLastBuyChipAmt, 0, 1), DEFAULT) ) + N';' + CHAR(13);

    SET @sMessage = @sMessage + N'澳門貴賓廳全月總買碼' + RollsMary.dbo.FormatNumber(@sBuyChipAmt, 0, 0) + N';';

    SET @sMessage = @sMessage + N'(對比上月同期增長' + CASE WHEN ( @sLastMthTotBuyChip ) = 0 THEN '0'
                                                    ELSE RollsMary.dbo.FormatNumber(( ( ( ( @sBuyChipAmt ) - ( @sLastMthTotBuyChip ) ) * 100 ) / ( @sLastMthTotBuyChip ) ), 0, 0)
                                               END + N'%;';              
				
    SET @sMessage = @sMessage + N'同年比增長' + CASE WHEN ( @sLastYearTotBuyChip = 0 ) THEN '0'
                                                ELSE RollsMary.dbo.FormatNumber(( ( ( ( @sBuyChipAmt ) - ( @sLastYearTotBuyChip ) ) * 100 ) / ( @sLastYearTotBuyChip ) ), 0, 0)
                                           END + N'%)' + CHAR(13);

    SET @sBasicRatio = CASE WHEN ( @sBuyChipAmt ) = 0 THEN 0
                            ELSE ( ( @sCurCompWinLoss ) / ( @sBuyChipAmt ) ) * 100
                       END; 
	
									 													   				
    SET @sMessage = @sMessage + N'澳門貴賓廳基本殺數比例為' + RollsMary.dbo.FormatNumber(@sBasicRatio, 2, 0) + N'%;' + CHAR(13);                
    SET @sMessage = @sMessage + N'澳門貴賓廳全月客人實際轉碼達' + RollsMary.dbo.FormatNumber(@sTotARolling, 0, 0) + N';' + CHAR(13);
              
    SET @sActualRatio = CASE WHEN @sTotARolling = 0 THEN 0
                             ELSE ( ROUND(@sCurCompWinLoss, 0, 1) / @sTotARolling ) * 100
                        END;                 
    SET @sMessage = @sMessage + N'澳門貴賓廳實際殺數比例為' + RollsMary.dbo.FormatNumber(@sActualRatio, 2, 0) + N'%;';
				                
    /*SET @sActualARatio = CASE WHEN @sTotARolling = 0 THEN 0
                              ELSE ( ( ( ( ROUND(@sCurCompWinLoss, 0, 1) ) - (@sCurCustWinLossB + @sCurCompWinLossB_Ext) ) * ( @sActualRatio / 100 ) ) / @sTotARolling ) * 100
                         END;                */
  
    SET @sActualARatio = CASE WHEN @sTotARolling = 0 THEN 0
                              ELSE ( ( ( ( ROUND(@sCurCompWinLoss_Disc, 0, 1) ) - ( @sCurCustWinLossB_Disc + @sCurCompWinLossB_Ext_Disc ) ) ) / @sTotARolling ) * 100
                         END;                

    SET @sMessage = @sMessage + N'(佔成後所得殺數比例為' + RollsMary.dbo.FormatNumber(@sActualARatio, 2, 0) + N'%)' + CHAR(13);

    SET @sMessage = @sMessage + N'(以上數據均以港幣結算)…會計' + @sUpdbyID;    

    /**************************************************************************************End of Message*****************************************************************************************/

    BEGIN TRY
		--SELECT @sMessage;
		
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

        EXEC RollsMary.spa.SetSpecialSMS @pXML = @sInsertXml, @pMainCompNo = @pMainCompNo, @pNonceToken = NULL, @pErrCode = @pErrCode OUT, @pErrMsg = @pErrMsg OUT;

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
        EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;

    --/***************To Del*******************/
    --SELECT @pErrMsg, @pErrCode;

    --PRINT @sMessage;
    --/***************To Del*******************/

  --  IF OBJECT_ID('tempdb..#sRatio') IS NOT NULL
  --      DROP TABLE #sRatio;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
        DROP TABLE #sSettlePeriod;   
    IF OBJECT_ID('tempdb..#sSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sSettlePeriodRolling; 
    IF OBJECT_ID('tempdb..#sSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sSettlePeriodRolling;
    IF OBJECT_ID('tempdb..#sSettlePeriodRolling') IS NOT NULL
        DROP TABLE #sSettlePeriodRolling;
    IF OBJECT_ID('tempdb..#sCompanyLstWithRate') IS NOT NULL
        DROP TABLE #sCompanyLstWithRate;
 
GO
