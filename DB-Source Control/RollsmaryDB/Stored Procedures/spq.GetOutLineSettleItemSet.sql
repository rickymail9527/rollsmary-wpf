SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOutLineSettleItemSet]
    (
      /**************************************************************************************************************
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'LIVE', 'I', '', '2100029568', 0, '', '' ,'' , '', null, null, -1, -1, 'N', ''
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 15, '15_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 31, '31_201405_00', 'C', 'I', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 30, '', '10_201410_00', 'C', 'LIVE', 'D', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	Caution: This process run  (Table mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet)
	pType (I- Individual, D- Defaul)
	pStatus (O-Oustanding, C-Confirmed)
	@pAgentSrcMode (0-All, 1-Individual, 2-Introducer Only)
	***************************************************************************************************************/
      @pCompNo INT ,
      @pCageCodeIn VARCHAR(14) ,
      @pYearMth VARCHAR(14) ,
      @pRollTypeCode VARCHAR(5) ,
      @pPlayTypeCode VARCHAR(10) = NULL ,
      @pChipCode VARCHAR(10) = NULL ,
      @pCurrCode VARCHAR(3) = NULL ,
      @pType VARCHAR(5) ,		 -- D -default, I -Individual 
      @pStatus VARCHAR(10) ,
      @pAgentCodeIn VARCHAR(14) = '' ,
      @pAgentSrcMode VARCHAR(2) = '' ,
      @pAgentCName NVARCHAR(30) = '' ,
      @pAgentEName NVARCHAR(40) = '' ,
      @pTel NVARCHAR(30) = '' ,
      @pLang VARCHAR(5) = '' ,
      @pOpenFrDate DATETIME = NULL ,
      @pOpenToDate DATETIME = NULL ,
      @pCommRate NUMERIC(18, 4) = -1 ,
      @pDrinkRate NUMERIC(18, 4) = -1 ,
      @pRollingOnly VARCHAR(1) ,
      @pLineGrp NVARCHAR(10)
    )
AS
    BEGIN

        SET NOCOUNT ON;	
        CREATE TABLE #sAgentLstTemp
            (
              wAgentCodeIn VARCHAR(14) PRIMARY KEY
            );
        CREATE TABLE #sAgentLstAllTemp
            (
              wAgentCodeIn VARCHAR(14) PRIMARY KEY
            );
        CREATE TABLE #sAgentLstSrcTemp
            (
              wAgentCodeIn VARCHAR(14) PRIMARY KEY
            );

--for edmx---------------------------------------------------
/*
	 DECLARE  @sSettleItemSetDtl table
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wPeriodCodeIn] [varchar](14) not null,
		[wChipCode] [varchar](10) NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		[wPlayTypeCode] [varchar](10)  NULL,
		[wType] [varchar](5)  NULL,
		[wAgentCodeIn] [varchar](14)  NULL,		
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wCompCommRate] NUMERIC(18,4) NULL,
		[wCommRate] NUMERIC(18,4) NULL,
		[wCommRate01] NUMERIC(18,4) NULL,
		[wCommRate02] NUMERIC(18,4) NULL,
		[wCommRate03] NUMERIC(18,4) NULL,
		[wCommRate04] NUMERIC(18,4) NULL,
		[wCommRate05] NUMERIC(18,4) NULL,
		[wCommRate06] NUMERIC(18,4) NULL,
		[wCommRate07] NUMERIC(18,4) NULL,
		[wCommRate08] NUMERIC(18,4) NULL,
		[wCommRate09] NUMERIC(18,4) NULL,
		[wCommRate10] NUMERIC(18,4) NULL,
		[wIntroCommRate01] NUMERIC(18,4) NULL,
		[wIntroCommRate02] NUMERIC(18,4) NULL,
		[wCompDrinkRate] NUMERIC(18,4) NULL,
		[wDrinkRate] NUMERIC(18,4) NULL,
		[wDrinkRate01] NUMERIC(18,4) NULL,
		[wDrinkRate02] NUMERIC(18,4) NULL,
		[wDrinkRate03] NUMERIC(18,4) NULL,
		[wDrinkRate04] NUMERIC(18,4) NULL,
		[wDrinkRate05] NUMERIC(18,4) NULL,
		[wDrinkRate06] NUMERIC(18,4) NULL,
		[wDrinkRate07] NUMERIC(18,4) NULL,
		[wDrinkRate08] NUMERIC(18,4) NULL,
		[wDrinkRate09] NUMERIC(18,4) NULL,
		[wDrinkRate10] NUMERIC(18,4) NULL,
		[wIntroDrinkRate01] NUMERIC(18,4) NULL,
		[wIntroDrinkRate02] NUMERIC(18,4) NULL,
		[wDrinkToCashRate] NUMERIC(18,4) NULL,
		[wDrinkToCashRate_Share] NUMERIC(18,4) NULL,
		[wStatus] [varchar](10)  NULL,	
		[wConfirm] [int] NULL,
		[wCommRateTot] NUMERIC(18,4) NULL,
		[wDrinkRateTot] NUMERIC(18,4) NULL,
		[wAgentCode] [nvarchar](20)  NULL,
		[wAgentCName] [nvarchar](50)  NULL,
		[wAgentCode00] [nvarchar](20)  NULL,
		[wAgentCode01] [nvarchar](20)  NULL,
		[wAgentCode02] [nvarchar](20)  NULL,
		[wAgentCode03] [nvarchar](20)  NULL,
		[wAgentCode04] [nvarchar](20)  NULL,
		[wAgentCode05] [nvarchar](20)  NULL,
		[wAgentCode06] [nvarchar](20)  NULL,
		[wAgentCode07] [nvarchar](20)  NULL,
		[wAgentCode08] [nvarchar](20)  NULL,
		[wAgentCode09] [nvarchar](20)  NULL,
		[wAgentCode10] [nvarchar](20)  NULL,
		[wIntroAgentCode01] [nvarchar](20)  NULL,
		[wIntroAgentCode02] [nvarchar](20)  NULL,
		[wAgentLevel01] [int] NULL,
		[wAgentLevel02] [int] NULL,
		[wAgentLevel03] [int] NULL,
		[wAgentLevel04] [int] NULL,
		[wAgentLevel05] [int] NULL,
		[wAgentLevel06] [int] NULL,
		[wAgentLevel07] [int] NULL,
		[wAgentLevel08] [int] NULL,
		[wAgentLevel09] [int] NULL,
		[wAgentLevel10] [int] NULL,
		[wLineGrp] [nvarchar](10)  NULL,
		[wAgentCode_Display] [nvarchar](40)  NULL,
		[wCurrCode] [varchar](3)  NULL,
		[wFxRate] NUMERIC(18,4) NULL,		--- this is FxRate to HKD
		[wSettleCurrCode] [varchar](3)  NULL,
		[wUpdCName] [nvarchar](30)  NULL,
		[wRemark] [nvarchar](100) NULL,
		[wItemSetCodeIn] [varchar](14) not null,
		[wSettleType] [varchar](10) NOT NULL,
		[wUpdBy] bigint not null,
		[wUpdDt] datetime2(7) not null,
		[wUpdBy_Drink] bigint not null,
		[wUpdDt_Drink] datetime2(7) not null,
		[wCnt] INT,
		[wRewardsCodeIn01] [VARCHAR](14) NULL,
		[wRewardsAgentCode01] [VARCHAR](20) NULL,
		[wRewardsCommRate01] NUMERIC(18,4) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,4) NULL
	);
	SELECT * FROM @sSettleItemSetDtl; return
	--*/

        CREATE TABLE #sSettleItemSetDtlTemp
            (
              [RowID] [BIGINT] NOT NULL ,
              [wCompNo] [INT] NOT NULL ,
              [wCageCodeIn] [VARCHAR](14) NOT NULL ,
              [wChipCode] [VARCHAR](10) NOT NULL ,
              [wRollTypeCode] [VARCHAR](10) NOT NULL ,
              [wPlayTypeCode] [VARCHAR](30) NULL ,
              [wType] [VARCHAR](5) NULL ,
              [wAgentCodeIn] [VARCHAR](14) NULL ,
              [wCompCodeIn] [VARCHAR](14) NULL ,
              [wAgentCodeIn01] [VARCHAR](14) NULL ,
              [wAgentCodeIn02] [VARCHAR](14) NULL ,
              [wAgentCodeIn03] [VARCHAR](14) NULL ,
              [wAgentCodeIn04] [VARCHAR](14) NULL ,
              [wAgentCodeIn05] [VARCHAR](14) NULL ,
              [wAgentCodeIn06] [VARCHAR](14) NULL ,
              [wAgentCodeIn07] [VARCHAR](14) NULL ,
              [wAgentCodeIn08] [VARCHAR](14) NULL ,
              [wAgentCodeIn09] [VARCHAR](14) NULL ,
              [wAgentCodeIn10] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn01] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn02] [VARCHAR](14) NULL ,
              [wAgentCode] [NVARCHAR](20) NULL ,
              [wAgentCode01] [NVARCHAR](20) NULL ,
              [wAgentCode02] [NVARCHAR](20) NULL ,
              [wAgentCode03] [NVARCHAR](20) NULL ,
              [wAgentCode04] [NVARCHAR](20) NULL ,
              [wAgentCode05] [NVARCHAR](20) NULL ,
              [wAgentCode06] [NVARCHAR](20) NULL ,
              [wAgentCode07] [NVARCHAR](20) NULL ,
              [wAgentCode08] [NVARCHAR](20) NULL ,
              [wAgentCode09] [NVARCHAR](20) NULL ,
              [wAgentCode10] [NVARCHAR](20) NULL ,
              [wIntroducerCode01] [NVARCHAR](20) NULL ,
              [wIntroducerCode02] [NVARCHAR](20) NULL ,
              [wAgentCode_Display] [NVARCHAR](40) NULL ,
              [wCurrCode] [VARCHAR](3) NULL ,
              [wFxRate] NUMERIC(18, 4) NULL ,
              [wSettleCurrCode] [VARCHAR](3) NULL ,
              [wRewardsCodeIn01] [VARCHAR](14) NULL ,
              [wRewardsCode01] [VARCHAR](20) NULL,
	        );
        CREATE TABLE #sSettleItemSetDtl
            (
              [RowID] [BIGINT] NOT NULL ,
              [wCompNo] [INT] NOT NULL ,
              [wCageCodeIn] [VARCHAR](14) NOT NULL ,
              [wPeriodCodeIn] [VARCHAR](14) NOT NULL ,
              [wChipCode] [VARCHAR](10) NOT NULL ,
              [wRollTypeCode] [VARCHAR](10) NOT NULL ,
              [wPlayTypeCode] [VARCHAR](10) NULL ,
              [wType] [VARCHAR](5) NULL ,
              [wAgentCodeIn] [VARCHAR](14) NULL ,
              [wCompCodeIn] [VARCHAR](14) NULL ,
              [wAgentCodeIn01] [VARCHAR](14) NULL ,
              [wAgentCodeIn02] [VARCHAR](14) NULL ,
              [wAgentCodeIn03] [VARCHAR](14) NULL ,
              [wAgentCodeIn04] [VARCHAR](14) NULL ,
              [wAgentCodeIn05] [VARCHAR](14) NULL ,
              [wAgentCodeIn06] [VARCHAR](14) NULL ,
              [wAgentCodeIn07] [VARCHAR](14) NULL ,
              [wAgentCodeIn08] [VARCHAR](14) NULL ,
              [wAgentCodeIn09] [VARCHAR](14) NULL ,
              [wAgentCodeIn10] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn01] [VARCHAR](14) NULL ,
              [wIntroducerCodeIn02] [VARCHAR](14) NULL ,
              [wCompCommRate] NUMERIC(18, 4) NULL ,
              [wCommRate] NUMERIC(18, 4) NULL ,
              [wCommRate01] NUMERIC(18, 4) NULL ,
              [wCommRate02] NUMERIC(18, 4) NULL ,
              [wCommRate03] NUMERIC(18, 4) NULL ,
              [wCommRate04] NUMERIC(18, 4) NULL ,
              [wCommRate05] NUMERIC(18, 4) NULL ,
              [wCommRate06] NUMERIC(18, 4) NULL ,
              [wCommRate07] NUMERIC(18, 4) NULL ,
              [wCommRate08] NUMERIC(18, 4) NULL ,
              [wCommRate09] NUMERIC(18, 4) NULL ,
              [wCommRate10] NUMERIC(18, 4) NULL ,
              [wIntroCommRate01] NUMERIC(18, 4) NULL ,
              [wIntroCommRate02] NUMERIC(18, 4) NULL ,
              [wCompDrinkRate] NUMERIC(18, 4) NULL ,
              [wDrinkRate] NUMERIC(18, 4) NULL ,
              [wDrinkRate01] NUMERIC(18, 4) NULL ,
              [wDrinkRate02] NUMERIC(18, 4) NULL ,
              [wDrinkRate03] NUMERIC(18, 4) NULL ,
              [wDrinkRate04] NUMERIC(18, 4) NULL ,
              [wDrinkRate05] NUMERIC(18, 4) NULL ,
              [wDrinkRate06] NUMERIC(18, 4) NULL ,
              [wDrinkRate07] NUMERIC(18, 4) NULL ,
              [wDrinkRate08] NUMERIC(18, 4) NULL ,
              [wDrinkRate09] NUMERIC(18, 4) NULL ,
              [wDrinkRate10] NUMERIC(18, 4) NULL ,
              [wIntroDrinkRate01] NUMERIC(18, 4) NULL ,
              [wIntroDrinkRate02] NUMERIC(18, 4) NULL ,
              [wDrinkToCashRate] NUMERIC(18, 4) NULL ,
              [wDrinkToCashRate_Share] NUMERIC(18, 4) NULL ,
              [wStatus] [VARCHAR](10) NULL ,
              [wConfirm] [INT] NULL ,
              [wCommRateTot] NUMERIC(18, 4) NULL ,
              [wDrinkRateTot] NUMERIC(18, 4) NULL ,
              [wAgentCode] [NVARCHAR](20) NULL ,
              [wAgentCName] [NVARCHAR](50) NULL ,
              [wAgentCode00] [NVARCHAR](20) NULL ,
              [wAgentCode01] [NVARCHAR](20) NULL ,
              [wAgentCode02] [NVARCHAR](20) NULL ,
              [wAgentCode03] [NVARCHAR](20) NULL ,
              [wAgentCode04] [NVARCHAR](20) NULL ,
              [wAgentCode05] [NVARCHAR](20) NULL ,
              [wAgentCode06] [NVARCHAR](20) NULL ,
              [wAgentCode07] [NVARCHAR](20) NULL ,
              [wAgentCode08] [NVARCHAR](20) NULL ,
              [wAgentCode09] [NVARCHAR](20) NULL ,
              [wAgentCode10] [NVARCHAR](20) NULL ,
              [wIntroAgentCode01] [NVARCHAR](20) NULL ,
              [wIntroAgentCode02] [NVARCHAR](20) NULL ,
              [wAgentLevel01] [INT] NULL ,
              [wAgentLevel02] [INT] NULL ,
              [wAgentLevel03] [INT] NULL ,
              [wAgentLevel04] [INT] NULL ,
              [wAgentLevel05] [INT] NULL ,
              [wAgentLevel06] [INT] NULL ,
              [wAgentLevel07] [INT] NULL ,
              [wAgentLevel08] [INT] NULL ,
              [wAgentLevel09] [INT] NULL ,
              [wAgentLevel10] [INT] NULL ,
              [wLineGrp] [NVARCHAR](10) NULL ,
              [wAgentCode_Display] [NVARCHAR](40) NULL ,
              [wCurrCode] [VARCHAR](3) NULL ,
              [wFxRate] NUMERIC(18, 4) NULL ,		--- this is FxRate to HKD
              [wSettleCurrCode] [VARCHAR](3) NULL ,
              [wUpdCName] [NVARCHAR](30) NULL ,
              [wRemark] [NVARCHAR](100) NULL ,
              [wItemSetCodeIn] [VARCHAR](14) NOT NULL ,
              [wSettleType] [VARCHAR](10) NOT NULL ,
              [wUpdBy] BIGINT NOT NULL ,
              [wUpdDt] DATETIME2(7) NOT NULL ,
              [wUpdBy_Drink] BIGINT NOT NULL ,
              [wUpdDt_Drink] DATETIME2(7) NOT NULL ,
              [wRewardsCodeIn01] [VARCHAR](14) NULL ,
              [wRewardsAgentCode01] [NVARCHAR](20) NULL ,
              [wRewardsCommRate01] NUMERIC(18, 4) NULL ,
              [wRewardsDrinkRate01] NUMERIC(18, 4) NULL
            );
        DECLARE @sLineGrpLst TABLE ( wLineGrp NVARCHAR(10) );
        CREATE TABLE #sBChipList
            (
              wPlayType VARCHAR(10) ,
              wChipCode VARCHAR(10)
            );

    --------------------------------------------------------------------------------------
        DECLARE @sSrcAgentCName NVARCHAR(50) ,
            @sSrcAgentEName NVARCHAR(50) ,
            @sYearMth VARCHAR(6);
        DECLARE @sOpenDateFrStr VARCHAR(8) ,
            @sOpenDateToStr VARCHAR(8) ,
            @sYear VARCHAR(4) ,
            @sMonth VARCHAR(2);
        DECLARE @sLocationGrp VARCHAR(15) ,
            @sIsOverseaLocation NVARCHAR(1);
	---
        SET @sSrcAgentCName = ( CASE WHEN @pAgentCName != ''
                                     THEN '%' + @pAgentCName + '%'
                                     ELSE ''
                                END );
        SET @sSrcAgentEName = ( CASE WHEN @pAgentEName != ''
                                     THEN '%' + @pAgentEName + '%'
                                     ELSE ''
                                END );
        SET @sOpenDateFrStr = CONVERT(NVARCHAR(8), @pOpenFrDate, 112);
        SET @sOpenDateToStr = CONVERT(NVARCHAR(8), @pOpenToDate, 112);
        SET @sYearMth = @pYearMth;
        SET @sYear = LEFT(@sYearMth, 4);
        SET @sMonth = SUBSTRING(@sYearMth, 5, 2);
        SET @pRollingOnly = ( CASE WHEN @pType = 'D' THEN 'N'
                                   ELSE @pRollingOnly
                              END );
        SET @sLocationGrp = ( SELECT    wLocationGrp
                              FROM      dbo.mCompany
                              WHERE     wCompNo = @pCompNo
                            );
        SET @sIsOverseaLocation = dbo.fnIsOverseaLocation(NULL, @sLocationGrp);
	--------------------------------------------------------------------------------------
        DECLARE @sInclude SMALLINT;
	---
        IF ( @pLineGrp = '' )
            BEGIN
                SET @sInclude = 0;
                INSERT  INTO @sLineGrpLst
                        SELECT  wLineGrp
                        FROM    dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
                        WHERE   wLineGrp != '';
            END;
        ELSE
            BEGIN
                SET @sInclude = 1;
                INSERT  INTO @sLineGrpLst
                        SELECT  @pLineGrp;
            END;	
--select * from @sLineGrpLst
	--------------------------------------------------------------------------------------
	-- Get Rolling Agent Only

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

        DECLARE @sTable VARCHAR(50) ,
            @sDateTime VARCHAR(20) ,
            @sUseArchExpTran VARCHAR(1) ,
            @sUseArchRollTran VARCHAR(1) ,
            @sUseArchSettleItemSet VARCHAR(1);

        SET @sTable = 'eExpTran';
        SET @sDateTime = CONCAT(@pYearMth, '01');
        EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
            @pDateTime = @sDateTime,	 -- varchar(20)
            @pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)

        SET @sTable = 'eRollTran';
        SET @sDateTime = @pYearMth + '01';
        EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
            @pDateTime = @sDateTime, -- varchar(20)
            @pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

        SET @sTable = 'eSettleItemSet';
        SET @sDateTime = @pYearMth + '01';
        EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
            @pDateTime = @sDateTime, -- varchar(20)
            @pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)


------------------------------------------------------------------------

        IF ( @pType = 'I'
             AND @pRollingOnly = 'Y'
           )
            BEGIN
		-- Get Rolling Agent
		;
                WITH    cteAllRollTran
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wTranNo ,
                                        wPlayType ,
                                        wShowType ,
                                        wChipCode ,
                                        wCurrCode
                               FROM     arch.vwRollTran WITH ( NOLOCK )
                               WHERE    @sUseArchRollTran = 'Y'
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wTranNo ,
                                        wPlayType ,
                                        wShowType ,
                                        wChipCode ,
                                        wCurrCode
                               FROM     dbo.eRollTran WITH ( NOLOCK )
                             ),
                        cteAllRollTranDtl
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wTranNo ,
                                        wCompNo ,
                                        wYear ,
                                        wMonth
                               FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                               WHERE    @sUseArchRollTran = 'Y'
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wTranNo ,
                                        wCompNo ,
                                        wYear ,
                                        wMonth
                               FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                             ),
                        cteAllRollTranDtlRatio
                          AS ( SELECT   wRollTypeCode ,
                                        wReferRID ,
                                        wRollRatio
                               FROM     dbo.eRollTranDtlRatio AS ertdr WITH ( NOLOCK )
                               UNION ALL
                               SELECT   wRollTypeCode ,
                                        wReferRID ,
                                        wRollRatio
                               FROM     arch.vwRollTranDtlRatio AS vrtdr WITH ( NOLOCK )
                               WHERE    @sUseArchRollTran = 'Y'
                             ),
                        cteAgentList
                          AS ( SELECT   ma.wAgentCodeIn
                               FROM     dbo.mAgent ma WITH ( NOLOCK )
                                        LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (
                                                              ma.wLineGrp,
                                                              ma.wViewGrp )
                               WHERE    ( ( @sInclude = 0
                                            AND g.wLineGrp IS NULL
                                          )
                                          OR ( @sInclude = 1
                                               AND g.wLineGrp IS NOT NULL
                                             )
                                        )
                             )
                    INSERT  INTO #sAgentLstTemp
                            SELECT
				DISTINCT            t.wAgentCodeIn
                            FROM    cteAllRollTran t WITH ( NOLOCK )
                                    INNER JOIN cteAllRollTranDtl rd WITH ( NOLOCK
                                                              INDEX ( PI_eRollTranDtl03 ) ) ON t.wTranNo = rd.wTranNo
                                    INNER JOIN cteAllRollTranDtlRatio rr ON rr.wReferRID = rd.RowID
                                    INNER JOIN cteAgentList ma WITH ( NOLOCK ) ON ma.wAgentCodeIn = rd.wAgentCodeIn
                                    INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
                            WHERE   rd.wYear = @sYear
                                    AND rd.wMonth = @sMonth
                                    AND rr.wRollRatio != 0
                                    AND mc.wLocationGrp = @sLocationGrp
                                    AND rr.wRollTypeCode = @pRollTypeCode
                                    AND ISNULL(t.wShowType, '') IN ( '', 'BX',
                                                              'E' )
                                    AND ( ISNULL(@pPlayTypeCode, '') = ''
                                          OR t.wPlayType = @pPlayTypeCode
                                        )
                                    AND ( ISNULL(@pChipCode, '') = ''
                                          OR t.wChipCode = @pChipCode
                                        )
                                    AND ( ISNULL(@pCurrCode, '') = ''
                                          OR t.wCurrCode = @pCurrCode
                                        );

		-- If Oversea, Get Expense Agent (have expense and no agent) 
                IF ( @sIsOverseaLocation = 'Y' )
                    BEGIN
			;
                        WITH    cteAllExpTran
                                  AS ( SELECT   eet.wAgentCodeIn ,
                                                eet.wCompNo ,
                                                eet.wCageCodeIn ,
                                                eet.wPeriodCodeIn ,
                                                eet.wDeductType
                                       FROM     dbo.eExpTran AS eet WITH ( NOLOCK )
                                       UNION ALL
                                       SELECT   vet.wAgentCodeIn ,
                                                vet.wCompNo ,
                                                vet.wCageCodeIn ,
                                                vet.wPeriodCodeIn ,
                                                vet.wDeductType
                                       FROM     arch.vwExpTran AS vet WITH ( NOLOCK )
                                       WHERE    @sUseArchExpTran = 'Y'
                                     )
                            INSERT  INTO #sAgentLstTemp
                                    SELECT 
					DISTINCT                e.wAgentCodeIn
                                    FROM    dbo.mSettlePeriod s WITH ( NOLOCK )
                                            INNER JOIN cteAllExpTran e ON e.wCompNo = s.wCompNo
                                                              AND e.wCageCodeIn = s.wCageCodeIn
                                                              AND e.wPeriodCodeIn = s.wPeriodCodeIn
                                            INNER JOIN dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = e.wCompNo
                                                              AND c.wLocationGrp = @sLocationGrp
                                            LEFT JOIN #sAgentLstTemp at ON at.wAgentCodeIn = e.wAgentCodeIn
                                            LEFT JOIN dbo.mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = e.wAgentCodeIn
                                            LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (
                                                              a.wLineGrp,
                                                              a.wViewGrp )
                                    WHERE   s.wYear = @sYear
                                            AND s.wMonth = @sMonth
                                            AND ISNULL(e.wDeductType, '') != 'X'
                                            AND ( ( @sInclude = 0
                                                    AND g.wLineGrp IS NULL
                                                  )
                                                  OR ( @sInclude = 1
                                                       AND g.wLineGrp IS NOT NULL
                                                     )
                                                )
                                            AND at.wAgentCodeIn IS NULL;
                    END;
		--
                SET @pAgentSrcMode = 1;			
            END;
--Select 1, * From #sAgentLstTemp

	-- Get B Chip List
        INSERT  INTO #sBChipList
                ( wPlayType ,
                  wChipCode
                )
                SELECT DISTINCT
                        mrc.wPlayType ,
                        mrc.wChipCode
                FROM    dbo.mRollCombo mrc
                WHERE   mrc.wShowType IN ( 'B', 'BE' )
                        AND mrc.wLocationGrp IN ( 'philip01', 'philip02',
                                                  'viet01', 'camb01' );


	-----------------------------------------------------------------------------------------------------------------------
	-- Process Search Agent
        IF ( @pAgentCodeIn != ''
             OR @pAgentCName != ''
             OR @pAgentEName != ''
             OR @pTel != ''
             OR @pLang != ''
             OR @pOpenFrDate IS NOT NULL
           )
            BEGIN
		-- Find Filter Agent
                INSERT  INTO #sAgentLstSrcTemp
                        SELECT  m.wAgentCodeIn
                        FROM    dbo.mAgent m WITH ( NOLOCK )
                                LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (
                                                            m.wLineGrp,
                                                            m.wViewGrp )
                        WHERE   m.wType IN ( 'agent', 'SYS' )
                                AND ( @pType = 'D'
                                      OR ( ( @sInclude = 0
                                             AND g.wLineGrp IS NULL
                                           )
                                           OR ( @sInclude = 1
                                                AND g.wLineGrp IS NOT NULL
                                              )
                                         )
                                    )
                                AND ( @pAgentCodeIn = ''
                                      OR ( @pAgentCodeIn != ''
                                           AND m.wAgentCodeIn = @pAgentCodeIn
                                         )
                                    )
                                AND ( @pAgentCName = ''
                                      OR ( @pAgentCName != ''
                                           AND m.wCName LIKE '%'
                                           + @pAgentCName + '%'
                                         )
                                    )
                                AND ( @pAgentEName = ''
                                      OR ( @pAgentEName != ''
                                           AND m.wEName LIKE '%'
                                           + @pAgentEName + '%'
                                         )
                                    )
                                AND ( @pTel = ''
                                      OR ( @pTel != ''
                                           AND m.wTel LIKE '%' + @pTel + '%'
                                         )
                                    )
                                AND ( @pLang = ''
                                      OR ( @pLang != ''
                                           AND ( m.wLang1 = @pLang
                                                 OR m.wLang2 = @pLang
                                               )
                                         )
                                    )
                                AND ( @pOpenFrDate IS NULL
                                      OR ( @pOpenFrDate IS NOT NULL
                                           AND CONVERT(NVARCHAR(8), m.wCreateDate, 112) BETWEEN @sOpenDateFrStr
                                                              AND
                                                              @sOpenDateToStr
                                         )
                                    )
                                AND ( m.wStatus = 'A' );
		--
                IF ( @pRollingOnly = 'Y' )
                    BEGIN
			-- Search Agent Result with Rolling
                        DELETE  t
                        FROM    #sAgentLstTemp t
                                LEFT JOIN #sAgentLstSrcTemp st ON t.wAgentCodeIn = st.wAgentCodeIn
                        WHERE   st.wAgentCodeIn IS NULL;
                        SET @pAgentSrcMode = 1;
                    END;		
                ELSE
                    BEGIN
			-- Search Agent Result
                        INSERT  INTO #sAgentLstTemp
                                SELECT  wAgentCodeIn
                                FROM    #sAgentLstSrcTemp;
                    END;
            END;
        ELSE
            BEGIN
                IF ( @pRollingOnly = 'N' )
                    BEGIN
                        SET @pAgentSrcMode = 99;
                        IF ( @pType = 'I' )
                            BEGIN
				-- Get All SettleItemSet
                                WITH    cteAllSettleItemSet
                                          AS ( SELECT   RowID ,
                                                        wCompNo ,
                                                        wCageCodeIn ,
                                                        wChipCode ,
                                                        wRollTypeCode ,
                                                        wPlayType ,
                                                        wType ,
                                                        wAgentCodeIn ,
                                                        wCompCodeIn ,
                                                        wAgentCodeIn01 ,
                                                        wAgentCodeIn02 ,
                                                        wAgentCodeIn03 ,
                                                        wAgentCodeIn04 ,
                                                        wAgentCodeIn05 ,
                                                        wAgentCodeIn06 ,
                                                        wAgentCodeIn07 ,
                                                        wAgentCodeIn08 ,
                                                        wAgentCodeIn09 ,
                                                        wAgentCodeIn10 ,
                                                        wIntroducerCodeIn01 ,
                                                        wIntroducerCodeIn02 ,
                                                        wCurrCode ,
                                                        wFxRate ,
                                                        wSettleCurrCode ,
                                                        wEffectYearMth ,
                                                        wExpireYearMth ,
                                                        wLineGrp ,
                                                        wRewardsCodeIn01
                                               FROM     dbo.eSettleItemSet AS esis
                                                        WITH ( NOLOCK )
                                               UNION ALL
                                               SELECT   RowID ,
                                                        wCompNo ,
                                                        wCageCodeIn ,
                                                        wChipCode ,
                                                        wRollTypeCode ,
                                                        wPlayType ,
                                                        wType ,
                                                        wAgentCodeIn ,
                                                        wCompCodeIn ,
                                                        wAgentCodeIn01 ,
                                                        wAgentCodeIn02 ,
                                                        wAgentCodeIn03 ,
                                                        wAgentCodeIn04 ,
                                                        wAgentCodeIn05 ,
                                                        wAgentCodeIn06 ,
                                                        wAgentCodeIn07 ,
                                                        wAgentCodeIn08 ,
                                                        wAgentCodeIn09 ,
                                                        wAgentCodeIn10 ,
                                                        wIntroducerCodeIn01 ,
                                                        wIntroducerCodeIn02 ,
                                                        wCurrCode ,
                                                        wFxRate ,
                                                        wSettleCurrCode ,
                                                        wEffectYearMth ,
                                                        wExpireYearMth ,
                                                        wLineGrp ,
                                                        wRewardsCodeIn01
                                               FROM     arch.vwSettleItemSet
                                                        AS vsis WITH ( NOLOCK )
                                               WHERE    @sUseArchSettleItemSet = 'Y'
                                             )
                                    INSERT  INTO #sSettleItemSetDtlTemp
                                            SELECT  s.RowID ,
                                                    s.wCompNo ,
                                                    s.wCageCodeIn ,
                                                    s.wChipCode ,
                                                    s.wRollTypeCode ,
                                                    s.wPlayType ,
                                                    s.wType ,
                                                    s.wAgentCodeIn ,
                                                    s.wCompCodeIn ,
                                                    s.wAgentCodeIn01 ,
                                                    s.wAgentCodeIn02 ,
                                                    s.wAgentCodeIn03 ,
                                                    s.wAgentCodeIn04 ,
                                                    s.wAgentCodeIn05 ,
                                                    s.wAgentCodeIn06 ,
                                                    s.wAgentCodeIn07 ,
                                                    s.wAgentCodeIn08 ,
                                                    s.wAgentCodeIn09 ,
                                                    s.wAgentCodeIn10 ,
                                                    s.wIntroducerCodeIn01 ,
                                                    s.wIntroducerCodeIn02 ,
                                                    '' AS wAgentCode ,
                                                    '' AS wAgentCode01 ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' AS wAgentCode10 ,
                                                    s.wCurrCode ,
                                                    s.wFxRate ,
                                                    s.wSettleCurrCode ,
                                                    s.wRewardsCodeIn01 ,
                                                    '' AS wRewardsCode01
                                            FROM    cteAllSettleItemSet s
                                                    LEFT JOIN dbo.mAgent m
                                                    WITH ( NOLOCK ) ON m.wAgentCodeIn = s.wAgentCodeIn
                                                    LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (
                                                              m.wLineGrp,
                                                              m.wViewGrp )
                                                    LEFT JOIN #sBChipList sbcl ON sbcl.wPlayType = ISNULL(s.wPlayType,
                                                              '')
                                                              AND sbcl.wChipCode = s.wChipCode
                                            WHERE   s.wCompNo = @pCompNo
                                                    AND s.wCageCodeIn = @pCageCodeIn
                                                    AND s.wEffectYearMth <= @sYearMth
                                                    AND ( s.wExpireYearMth = ''
                                                          OR s.wExpireYearMth >= @sYearMth
                                                        )
                                                    AND ( @pRollTypeCode = 'A'
                                                          OR s.wRollTypeCode = @pRollTypeCode
                                                        )
                                                    AND ( @pPlayTypeCode IS NULL
                                                          OR @pPlayTypeCode = ''
                                                          OR s.wPlayType = @pPlayTypeCode
                                                        )
                                                    AND ( @pChipCode IS NULL
                                                          OR @pChipCode = ''
                                                          OR s.wChipCode = @pChipCode
                                                        )
                                                    AND ( @pCurrCode IS NULL
                                                          OR @pCurrCode = ''
                                                          OR s.wCurrCode = @pCurrCode
                                                        )
                                                    AND ( @pType = ''
                                                          OR ( s.wType != 'D'
                                                              AND s.wType = @pType
                                                             )
                                                          OR ( s.wType = 'D'
                                                              AND s.wLineGrp = @pLineGrp
                                                             )
                                                        )
                                                    AND ( s.wType = 'D'
                                                          OR ( @sInclude = 0
                                                              AND g.wLineGrp IS NULL
                                                             )
                                                          OR ( @sInclude = 1
                                                              AND g.wLineGrp IS NOT NULL
                                                             )
                                                        )
                                                    AND ( m.wStatus = 'A' )
                                                    AND sbcl.wChipCode IS NULL;
                            END;
                        ELSE
                            BEGIN
				-- Get All SettleItemSet
                                WITH    cteAllSettleItemSet
                                          AS ( SELECT   RowID ,
                                                        wCompNo ,
                                                        wCageCodeIn ,
                                                        wChipCode ,
                                                        wRollTypeCode ,
                                                        wPlayType ,
                                                        wType ,
                                                        wAgentCodeIn ,
                                                        wCompCodeIn ,
                                                        wAgentCodeIn01 ,
                                                        wAgentCodeIn02 ,
                                                        wAgentCodeIn03 ,
                                                        wAgentCodeIn04 ,
                                                        wAgentCodeIn05 ,
                                                        wAgentCodeIn06 ,
                                                        wAgentCodeIn07 ,
                                                        wAgentCodeIn08 ,
                                                        wAgentCodeIn09 ,
                                                        wAgentCodeIn10 ,
                                                        wIntroducerCodeIn01 ,
                                                        wIntroducerCodeIn02 ,
                                                        wCurrCode ,
                                                        wFxRate ,
                                                        wSettleCurrCode ,
                                                        wEffectYearMth ,
                                                        wExpireYearMth ,
                                                        wLineGrp ,
                                                        wRewardsCodeIn01
                                               FROM     dbo.eSettleItemSet AS esis
                                                        WITH ( NOLOCK )
                                               UNION ALL
                                               SELECT   RowID ,
                                                        wCompNo ,
                                                        wCageCodeIn ,
                                                        wChipCode ,
                                                        wRollTypeCode ,
                                                        wPlayType ,
                                                        wType ,
                                                        wAgentCodeIn ,
                                                        wCompCodeIn ,
                                                        wAgentCodeIn01 ,
                                                        wAgentCodeIn02 ,
                                                        wAgentCodeIn03 ,
                                                        wAgentCodeIn04 ,
                                                        wAgentCodeIn05 ,
                                                        wAgentCodeIn06 ,
                                                        wAgentCodeIn07 ,
                                                        wAgentCodeIn08 ,
                                                        wAgentCodeIn09 ,
                                                        wAgentCodeIn10 ,
                                                        wIntroducerCodeIn01 ,
                                                        wIntroducerCodeIn02 ,
                                                        wCurrCode ,
                                                        wFxRate ,
                                                        wSettleCurrCode ,
                                                        wEffectYearMth ,
                                                        wExpireYearMth ,
                                                        wLineGrp ,
                                                        wRewardsCodeIn01
                                               FROM     arch.vwSettleItemSet
                                                        AS vsis WITH ( NOLOCK )
                                               WHERE    @sUseArchSettleItemSet = 'Y'
                                             )
                                    INSERT  INTO #sSettleItemSetDtlTemp
                                            SELECT  s.RowID ,
                                                    s.wCompNo ,
                                                    s.wCageCodeIn ,
                                                    s.wChipCode ,
                                                    s.wRollTypeCode ,
                                                    s.wPlayType ,
                                                    s.wType ,
                                                    s.wAgentCodeIn ,
                                                    s.wCompCodeIn ,
                                                    s.wAgentCodeIn01 ,
                                                    s.wAgentCodeIn02 ,
                                                    s.wAgentCodeIn03 ,
                                                    s.wAgentCodeIn04 ,
                                                    s.wAgentCodeIn05 ,
                                                    s.wAgentCodeIn06 ,
                                                    s.wAgentCodeIn07 ,
                                                    s.wAgentCodeIn08 ,
                                                    s.wAgentCodeIn09 ,
                                                    s.wAgentCodeIn10 ,
                                                    s.wIntroducerCodeIn01 ,
                                                    s.wIntroducerCodeIn02 ,
                                                    '' AS wAgentCode ,
                                                    '' AS wAgentCode01 ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' ,
                                                    '' AS wAgentCode10 ,
                                                    s.wCurrCode ,
                                                    s.wFxRate ,
                                                    s.wSettleCurrCode ,
                                                    s.wRewardsCodeIn01 ,
                                                    '' AS wRewardsCode01
                                            FROM    cteAllSettleItemSet s
                                                    LEFT JOIN #sBChipList sbcl ON sbcl.wPlayType = ISNULL(s.wPlayType,
                                                              '')
                                                              AND sbcl.wChipCode = s.wChipCode
                                            WHERE   s.wCompNo = @pCompNo
                                                    AND s.wCageCodeIn = @pCageCodeIn
                                                    AND s.wEffectYearMth <= @sYearMth
                                                    AND ( s.wExpireYearMth = ''
                                                          OR s.wExpireYearMth >= @sYearMth
                                                        )
                                                    AND ( @pRollTypeCode = 'A'
                                                          OR s.wRollTypeCode = @pRollTypeCode
                                                        )
                                                    AND ( @pPlayTypeCode IS NULL
                                                          OR @pPlayTypeCode = ''
                                                          OR s.wPlayType = @pPlayTypeCode
                                                        )
                                                    AND ( @pChipCode IS NULL
                                                          OR @pChipCode = ''
                                                          OR s.wChipCode = @pChipCode
                                                        )
                                                    AND ( @pCurrCode IS NULL
                                                          OR @pCurrCode = ''
                                                          OR s.wCurrCode = @pCurrCode
                                                        )
                                                    AND ( @pType = ''
                                                          OR ( s.wType != 'D'
                                                              AND s.wType = @pType
                                                             )
                                                          OR ( s.wType = 'D'
                                                              AND s.wLineGrp = @pLineGrp
                                                             )
                                                        )
                                                    AND sbcl.wChipCode IS NULL;
                            END;
                    END;
            END;	
--Select 2, @pAgentSrcMode, * From #sAgentLstTemp
	----------------------------------------------------------------------------------------------------------
        IF ( @pAgentSrcMode = 0 )
            BEGIN
		-- Find Below Line
                INSERT  INTO #sAgentLstAllTemp
                        SELECT DISTINCT
                                t.wAgentCodeIn
                        FROM    ( SELECT    sd.wAgentCodeIn
                                  FROM      #sAgentLstTemp t
                                            INNER JOIN dbo.eSettleItemSetLevel sd ON t.wAgentCodeIn = sd.wLvlAgentCodeIn
                                  WHERE     sd.wType = 'AGENT'
                                            AND sd.wEffectYearMth <= @sYearMth
                                            AND ( sd.wExpireYearMth = ''
                                                  OR sd.wExpireYearMth >= @sYearMth
                                                )
                                ) t;
            END;
        ELSE
            IF ( @pAgentSrcMode = 1 )
                BEGIN		
		 --Find Filter Agent Only
                    INSERT  INTO #sAgentLstAllTemp
                            SELECT DISTINCT
                                    wAgentCodeIn
                            FROM    #sAgentLstTemp;
                END;
            ELSE
                IF ( @pAgentSrcMode = 2 )
                    BEGIN
		-- Find Introducer1 Only
                        WITH    cteAllSettleItemSet
                                  AS ( SELECT   wAgentCodeIn ,
                                                wIntroducerCodeIn01 ,
                                                wCompNo ,
                                                wCageCodeIn ,
                                                wEffectYearMth ,
                                                wExpireYearMth ,
                                                wRollTypeCode ,
                                                wPlayType ,
                                                wChipCode ,
                                                wCurrCode
                                       FROM     dbo.eSettleItemSet AS esis
                                                WITH ( NOLOCK )
                                       UNION ALL
                                       SELECT   wAgentCodeIn ,
                                                wIntroducerCodeIn01 ,
                                                wCompNo ,
                                                wCageCodeIn ,
                                                wEffectYearMth ,
                                                wExpireYearMth ,
                                                wRollTypeCode ,
                                                wPlayType ,
                                                wChipCode ,
                                                wCurrCode
                                       FROM     arch.vwSettleItemSet AS vsis
                                                WITH ( NOLOCK )
                                       WHERE    @sUseArchSettleItemSet = 'Y'
                                     )
                            INSERT  INTO #sAgentLstAllTemp
                                    SELECT  s.wAgentCodeIn
                                    FROM    #sAgentLstTemp t
                                            INNER JOIN cteAllSettleItemSet s ON t.wAgentCodeIn = s.wIntroducerCodeIn01
                                    WHERE   s.wCompNo = @pCompNo
                                            AND s.wCageCodeIn = @pCageCodeIn
                                            AND s.wEffectYearMth <= @sYearMth
                                            AND ( s.wExpireYearMth = ''
                                                  OR s.wExpireYearMth >= @sYearMth
                                                )
                                            AND ( @pRollTypeCode = 'A'
                                                  OR s.wRollTypeCode = @pRollTypeCode
                                                )
                                            AND ( @pPlayTypeCode IS NULL
                                                  OR @pPlayTypeCode = ''
                                                  OR s.wPlayType = @pPlayTypeCode
                                                )
                                            AND ( @pChipCode IS NULL
                                                  OR @pChipCode = ''
                                                  OR s.wChipCode = @pChipCode
                                                )
                                            AND ( @pCurrCode IS NULL
                                                  OR @pCurrCode = ''
                                                  OR s.wCurrCode = @pCurrCode
                                                );	
                    END;
--Select @pAgentSrcMode
--Select 3, * from #sAgentLstAllTemp
	----------------------------------------------------------------------------------------------------------	
	---- Get SetteItemSet Setting & Agent Info
        IF ( @pAgentSrcMode != 99 )
            BEGIN
		---- eSettletItemSet
                WITH    cteAllSettleItemSet
                          AS ( SELECT   RowID ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wChipCode ,
                                        wRollTypeCode ,
                                        wPlayType ,
                                        wType ,
                                        wAgentCodeIn ,
                                        wCompCodeIn ,
                                        wAgentCodeIn01 ,
                                        wAgentCodeIn02 ,
                                        wAgentCodeIn03 ,
                                        wAgentCodeIn04 ,
                                        wAgentCodeIn05 ,
                                        wAgentCodeIn06 ,
                                        wAgentCodeIn07 ,
                                        wAgentCodeIn08 ,
                                        wAgentCodeIn09 ,
                                        wAgentCodeIn10 ,
                                        wIntroducerCodeIn01 ,
                                        wIntroducerCodeIn02 ,
                                        wCurrCode ,
                                        wFxRate ,
                                        wSettleCurrCode ,
                                        wEffectYearMth ,
                                        wExpireYearMth ,
                                        wLineGrp ,
                                        wRewardsCodeIn01
                               FROM     dbo.eSettleItemSet AS esis
                               UNION ALL
                               SELECT   RowID ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wChipCode ,
                                        wRollTypeCode ,
                                        wPlayType ,
                                        wType ,
                                        wAgentCodeIn ,
                                        wCompCodeIn ,
                                        wAgentCodeIn01 ,
                                        wAgentCodeIn02 ,
                                        wAgentCodeIn03 ,
                                        wAgentCodeIn04 ,
                                        wAgentCodeIn05 ,
                                        wAgentCodeIn06 ,
                                        wAgentCodeIn07 ,
                                        wAgentCodeIn08 ,
                                        wAgentCodeIn09 ,
                                        wAgentCodeIn10 ,
                                        wIntroducerCodeIn01 ,
                                        wIntroducerCodeIn02 ,
                                        wCurrCode ,
                                        wFxRate ,
                                        wSettleCurrCode ,
                                        wEffectYearMth ,
                                        wExpireYearMth ,
                                        wLineGrp ,
                                        wRewardsCodeIn01
                               FROM     arch.vwSettleItemSet AS vsis
                               WHERE    @sUseArchSettleItemSet = 'Y'
                             )
                    INSERT  INTO #sSettleItemSetDtlTemp
                            SELECT  s.RowID ,
                                    s.wCompNo ,
                                    s.wCageCodeIn ,
                                    s.wChipCode ,
                                    s.wRollTypeCode ,
                                    s.wPlayType ,
                                    s.wType ,
                                    s.wAgentCodeIn ,
                                    s.wCompCodeIn ,
                                    s.wAgentCodeIn01 ,
                                    s.wAgentCodeIn02 ,
                                    s.wAgentCodeIn03 ,
                                    s.wAgentCodeIn04 ,
                                    s.wAgentCodeIn05 ,
                                    s.wAgentCodeIn06 ,
                                    s.wAgentCodeIn07 ,
                                    s.wAgentCodeIn08 ,
                                    s.wAgentCodeIn09 ,
                                    s.wAgentCodeIn10 ,
                                    s.wIntroducerCodeIn01 ,
                                    s.wIntroducerCodeIn02 ,
                                    '' AS wAgentCode ,
                                    '' AS wAgentCode01 ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' ,
                                    '' AS wAgentCode10 ,
                                    s.wCurrCode ,
                                    s.wFxRate ,
                                    s.wSettleCurrCode ,
                                    s.wRewardsCodeIn01 ,
                                    '' AS wRewardsCode01
                            FROM    #sAgentLstAllTemp t
                                    INNER JOIN cteAllSettleItemSet s ON t.wAgentCodeIn = s.wAgentCodeIn
                                    LEFT JOIN #sBChipList sbcl ON sbcl.wPlayType = ISNULL(s.wPlayType,
                                                              '')
                                                              AND sbcl.wChipCode = s.wChipCode
                            WHERE   s.wCompNo = @pCompNo
                                    AND s.wCageCodeIn = @pCageCodeIn
                                    AND s.wEffectYearMth <= @sYearMth
                                    AND ( s.wExpireYearMth = ''
                                          OR s.wExpireYearMth >= @sYearMth
                                        )
                                    AND ( @pRollTypeCode = 'A'
                                          OR s.wRollTypeCode = @pRollTypeCode
                                        )
                                    AND ( @pPlayTypeCode IS NULL
                                          OR @pPlayTypeCode = ''
                                          OR s.wPlayType = @pPlayTypeCode
                                        )
                                    AND ( @pChipCode IS NULL
                                          OR @pChipCode = ''
                                          OR s.wChipCode = @pChipCode
                                        )
                                    AND ( @pCurrCode IS NULL
                                          OR @pCurrCode = ''
                                          OR s.wCurrCode = @pCurrCode
                                        )
                                    AND sbcl.wChipCode IS NULL
                                    AND ( ISNULL(@pLineGrp, '') = ''
                                          OR s.wLineGrp = @pLineGrp
                                        );

            END;
--Select 4, * from #sSettleItemSetDtlTemp	
	---- Get Agent Name
        UPDATE  s
        SET     s.wAgentCode = ( CASE WHEN m.wAgentCode_Old != ''
                                      THEN m.wAgentCode_Old
                                      ELSE m.wAgentCode
                                 END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn;
        UPDATE  s
        SET     s.wAgentCode01 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn01;
        UPDATE  s
        SET     s.wAgentCode02 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn02;
        UPDATE  s
        SET     s.wAgentCode03 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn03;
        UPDATE  s
        SET     s.wAgentCode04 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn04;
        UPDATE  s
        SET     s.wAgentCode05 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn05;
        UPDATE  s
        SET     s.wAgentCode06 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn06;
        UPDATE  s
        SET     s.wAgentCode07 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn07;
        UPDATE  s
        SET     s.wAgentCode08 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn08;
        UPDATE  s
        SET     s.wAgentCode09 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn09;
        UPDATE  s
        SET     s.wAgentCode10 = ( CASE WHEN m.wAgentCode_Old != ''
                                        THEN m.wAgentCode_Old
                                        ELSE m.wAgentCode
                                   END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn10;
        UPDATE  s
        SET     s.wIntroducerCode01 = ( CASE WHEN m.wAgentCode_Old != ''
                                             THEN m.wAgentCode_Old
                                             ELSE m.wAgentCode
                                        END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wIntroducerCodeIn01;
        UPDATE  s
        SET     s.wIntroducerCode02 = ( CASE WHEN m.wAgentCode_Old != ''
                                             THEN m.wAgentCode_Old
                                             ELSE m.wAgentCode
                                        END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wIntroducerCodeIn02;	
        UPDATE  s
        SET     s.wRewardsCode01 = ( CASE WHEN m.wAgentCode_Old != ''
                                          THEN m.wAgentCode_Old
                                          ELSE m.wAgentCode
                                     END )
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wRewardsCodeIn01;	
        UPDATE  s
        SET     s.wAgentCode_Display = m.wAgentCode_Display
        FROM    #sSettleItemSetDtlTemp s
                INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn
--Select * from #sSettleItemSetDtlTemp
	----------------------------------------------------------------------------------------------------------
	-- Get Record base on Period
	;
        WITH    cteAllSettleItemSet
                  AS ( SELECT   RowID ,
                                wItemSetCodeIn ,
                                wCompNo ,
                                wPeriodCodeIn ,
                                wPlayType ,
                                wChipCode ,
                                wCurrCode ,
                                wSettleType ,
                                wType ,
                                wAgentCodeIn ,
                                wCompCodeIn ,
                                wAgentCodeIn01 ,
                                wAgentCodeIn02 ,
                                wAgentCodeIn03 ,
                                wAgentCodeIn04 ,
                                wAgentCodeIn05 ,
                                wAgentCodeIn06 ,
                                wAgentCodeIn07 ,
                                wAgentCodeIn08 ,
                                wAgentCodeIn09 ,
                                wAgentCodeIn10 ,
                                wIntroducerCodeIn01 ,
                                wIntroducerCodeIn02 ,
                                wRollTypeCode ,
                                wCompCommRate ,
                                wCommRate01 ,
                                wCommRate02 ,
                                wCommRate03 ,
                                wCommRate04 ,
                                wCommRate05 ,
                                wCommRate06 ,
                                wCommRate07 ,
                                wCommRate08 ,
                                wCommRate09 ,
                                wCommRate10 ,
                                wIntroCommRate01 ,
                                wIntroCommRate02 ,
                                wCompDrinkRate ,
                                wDrinkRate01 ,
                                wDrinkRate02 ,
                                wDrinkRate03 ,
                                wDrinkRate04 ,
                                wDrinkRate05 ,
                                wDrinkRate06 ,
                                wDrinkRate07 ,
                                wDrinkRate08 ,
                                wDrinkRate09 ,
                                wDrinkRate10 ,
                                wIntroDrinkRate01 ,
                                wIntroDrinkRate02 ,
                                wDrinkToCashRate ,
                                wLineGrp ,
                                wStatus ,
                                wEffectYearMth ,
                                wExpireYearMth ,
                                wCageCodeIn ,
                                wAgentLevel01 ,
                                wAgentLevel02 ,
                                wAgentLevel03 ,
                                wAgentLevel04 ,
                                wAgentLevel05 ,
                                wAgentLevel06 ,
                                wAgentLevel07 ,
                                wAgentLevel08 ,
                                wAgentLevel09 ,
                                wAgentLevel10 ,
                                wDrinkToCashRate_Share ,
                                wFxRate ,
                                wSettleCurrCode ,
                                wRemark ,
                                wUpdBy ,
                                wUpdDt ,
                                wUpdBy_Drink ,
                                wUpdDt_Drink ,
                                wRewardsCodeIn01 ,
                                wRewardsCommRate01 ,
                                wRewardsDrinkRate01
                       FROM     dbo.eSettleItemSet AS esis
                       UNION ALL
                       SELECT   RowID ,
                                wItemSetCodeIn ,
                                wCompNo ,
                                wPeriodCodeIn ,
                                wPlayType ,
                                wChipCode ,
                                wCurrCode ,
                                wSettleType ,
                                wType ,
                                wAgentCodeIn ,
                                wCompCodeIn ,
                                wAgentCodeIn01 ,
                                wAgentCodeIn02 ,
                                wAgentCodeIn03 ,
                                wAgentCodeIn04 ,
                                wAgentCodeIn05 ,
                                wAgentCodeIn06 ,
                                wAgentCodeIn07 ,
                                wAgentCodeIn08 ,
                                wAgentCodeIn09 ,
                                wAgentCodeIn10 ,
                                wIntroducerCodeIn01 ,
                                wIntroducerCodeIn02 ,
                                wRollTypeCode ,
                                wCompCommRate ,
                                wCommRate01 ,
                                wCommRate02 ,
                                wCommRate03 ,
                                wCommRate04 ,
                                wCommRate05 ,
                                wCommRate06 ,
                                wCommRate07 ,
                                wCommRate08 ,
                                wCommRate09 ,
                                wCommRate10 ,
                                wIntroCommRate01 ,
                                wIntroCommRate02 ,
                                wCompDrinkRate ,
                                wDrinkRate01 ,
                                wDrinkRate02 ,
                                wDrinkRate03 ,
                                wDrinkRate04 ,
                                wDrinkRate05 ,
                                wDrinkRate06 ,
                                wDrinkRate07 ,
                                wDrinkRate08 ,
                                wDrinkRate09 ,
                                wDrinkRate10 ,
                                wIntroDrinkRate01 ,
                                wIntroDrinkRate02 ,
                                wDrinkToCashRate ,
                                wLineGrp ,
                                wStatus ,
                                wEffectYearMth ,
                                wExpireYearMth ,
                                wCageCodeIn ,
                                wAgentLevel01 ,
                                wAgentLevel02 ,
                                wAgentLevel03 ,
                                wAgentLevel04 ,
                                wAgentLevel05 ,
                                wAgentLevel06 ,
                                wAgentLevel07 ,
                                wAgentLevel08 ,
                                wAgentLevel09 ,
                                wAgentLevel10 ,
                                wDrinkToCashRate_Share ,
                                wFxRate ,
                                wSettleCurrCode ,
                                wRemark ,
                                wUpdBy ,
                                wUpdDt ,
                                wUpdBy_Drink ,
                                wUpdDt_Drink ,
                                wRewardsCodeIn01 ,
                                wRewardsCommRate01 ,
                                wRewardsDrinkRate01
                       FROM     arch.vwSettleItemSet AS vsis
                     )
            INSERT  INTO #sSettleItemSetDtl
                    SELECT  sis.RowID ,
                            sis.wCompNo ,
                            sis.wCageCodeIn ,
                            sis.wPeriodCodeIn ,
                            sis.wChipCode ,
                            sis.wRollTypeCode ,
                            sis.wPlayType ,
                            sis.wType ,
                            sis.wAgentCodeIn ,
                            sis.wCompCodeIn ,
                            sis.wAgentCodeIn01 ,
                            sis.wAgentCodeIn02 ,
                            sis.wAgentCodeIn03 ,
                            sis.wAgentCodeIn04 ,
                            sis.wAgentCodeIn05 ,
                            sis.wAgentCodeIn06 ,
                            sis.wAgentCodeIn07 ,
                            sis.wAgentCodeIn08 ,
                            sis.wAgentCodeIn09 ,
                            sis.wAgentCodeIn10 ,
                            sis.wIntroducerCodeIn01 ,
                            sis.wIntroducerCodeIn02 ,
                            sis.wCompCommRate ,
                            0 AS wCommRate ,
                            sis.wCommRate01 ,
                            sis.wCommRate02 ,
                            sis.wCommRate03 ,
                            sis.wCommRate04 ,
                            sis.wCommRate05 ,
                            sis.wCommRate06 ,
                            ISNULL(sis.wCommRate07, 0) ,
                            ISNULL(sis.wCommRate08, 0) ,
                            ISNULL(sis.wCommRate09, 0) ,
                            ISNULL(sis.wCommRate10, 0) ,
                            sis.wIntroCommRate01 ,
                            sis.wIntroCommRate02 ,
                            sis.wCompDrinkRate ,
                            0 AS wDrinkRate ,
                            sis.wDrinkRate01 ,
                            sis.wDrinkRate02 ,
                            sis.wDrinkRate03 ,
                            sis.wDrinkRate04 ,
                            sis.wDrinkRate05 ,
                            sis.wDrinkRate06 ,
                            ISNULL(sis.wDrinkRate07, 0) ,
                            ISNULL(sis.wDrinkRate08, 0) ,
                            ISNULL(sis.wDrinkRate09, 0) ,
                            ISNULL(sis.wDrinkRate10, 0) ,
                            sis.wIntroDrinkRate01 ,
                            sis.wIntroDrinkRate02 ,
                            sis.wDrinkToCashRate ,
                            sis.wDrinkToCashRate_Share ,
                            sis.wStatus ,
                            0 AS wConfirm ,
                            ( sis.wCompCommRate + sis.wCommRate01
                              + sis.wCommRate02 + sis.wCommRate03
                              + sis.wCommRate04 + sis.wCommRate05
                              + sis.wCommRate06 + ISNULL(sis.wCommRate07, 0)
                              + ISNULL(sis.wCommRate08, 0)
                              + ISNULL(sis.wCommRate09, 0)
                              + ISNULL(sis.wCommRate10, 0)
                              + sis.wIntroCommRate01 + sis.wIntroCommRate02
                              + sis.wRewardsCommRate01 ) AS wCommRateTot ,
                            ( sis.wCompDrinkRate + sis.wDrinkRate01
                              + sis.wDrinkRate02 + sis.wDrinkRate03
                              + sis.wDrinkRate04 + sis.wDrinkRate05
                              + sis.wDrinkRate06 + ISNULL(sis.wDrinkRate07, 0)
                              + ISNULL(sis.wDrinkRate08, 0)
                              + ISNULL(sis.wDrinkRate09, 0)
                              + ISNULL(sis.wDrinkRate10, 0)
                              + sis.wIntroDrinkRate01 + sis.wIntroDrinkRate02
                              + sis.wRewardsDrinkRate01 ) AS wDrinkRateTot ,
                            '' AS wAgentCName ,
                            '' AS wAgentEName ,
                            sd.wAgentCode AS wAgentCode00 ,
                            sd.wAgentCode01 AS wAgentCode01 ,
                            sd.wAgentCode02 AS wAgentCode02 ,
                            sd.wAgentCode03 AS wAgentCode03 ,
                            sd.wAgentCode04 AS wAgentCode04 ,
                            sd.wAgentCode05 AS wAgentCode05 ,
                            sd.wAgentCode06 AS wAgentCode06 ,
                            sd.wAgentCode07 AS wAgentCode07 ,
                            sd.wAgentCode08 AS wAgentCode08 ,
                            sd.wAgentCode09 AS wAgentCode09 ,
                            sd.wAgentCode10 AS wAgentCode10 ,
                            sd.wIntroducerCode01 AS wIntroAgentCode01 ,
                            sd.wIntroducerCode02 AS wIntroAgentCode02 ,
                            sis.wAgentLevel01 ,
                            sis.wAgentLevel02 ,
                            sis.wAgentLevel03 ,
                            sis.wAgentLevel04 ,
                            sis.wAgentLevel05 ,
                            sis.wAgentLevel06 ,
                            sis.wAgentLevel07 ,
                            sis.wAgentLevel08 ,
                            sis.wAgentLevel09 ,
                            sis.wAgentLevel10 ,
                            sis.wLineGrp ,
                            sd.wAgentCode_Display ,
                            sis.wCurrCode ,
                            sis.wFxRate ,
                            ISNULL(sis.wSettleCurrCode, '') ,
                            u.wCName AS wUpdCName ,
                            sis.wRemark ,
                            sis.wItemSetCodeIn ,
                            sis.wSettleType ,
                            sis.wUpdBy ,
                            sis.wUpdDt ,
                            sis.wUpdBy_Drink ,
                            sis.wUpdDt_Drink ,
                            sis.wRewardsCodeIn01 ,
                            sd.wRewardsCode01 AS wRewardsAgentCode01 ,
                            sis.wRewardsCommRate01 ,
                            sis.wRewardsDrinkRate01
                    FROM    #sSettleItemSetDtlTemp sd
                            LEFT JOIN cteAllSettleItemSet sis ON sis.RowID = sd.RowID
                            LEFT JOIN dbo.mUsr u WITH ( NOLOCK ) ON u.RowID = sis.wUpdBy
                    WHERE   sd.wAgentCodeIn IS NOT NULL
                            AND ( @pType = ''
                                  OR ( @pType != ''
                                       AND sis.wType = @pType
                                     )
                                )
                            AND ( @pStatus = ''
                                  OR ( @pStatus != ''
                                       AND sis.wStatus = @pStatus
                                     )
                                )
                            AND ( @pCommRate = -1
                                  OR ( @pCommRate != -1
                                       AND ( sis.wCompCommRate = @pCommRate
                                             OR sis.wCommRate01 = @pCommRate
                                             OR sis.wCommRate02 = @pCommRate
                                             OR sis.wCommRate03 = @pCommRate
                                             OR sis.wCommRate04 = @pCommRate
                                             OR sis.wCommRate05 = @pCommRate
                                             OR sis.wCommRate06 = @pCommRate
                                             OR sis.wCommRate07 = @pCommRate
                                             OR sis.wCommRate08 = @pCommRate
                                             OR sis.wCommRate09 = @pCommRate
                                             OR sis.wCommRate10 = @pCommRate
                                             OR sis.wIntroCommRate01 = @pCommRate
                                             OR sis.wIntroCommRate02 = @pCommRate
                                           )
                                     )
                                )
                            AND ( @pDrinkRate = -1
                                  OR ( @pDrinkRate != -1
                                       AND ( sis.wCompDrinkRate = @pDrinkRate
                                             OR sis.wDrinkRate01 = @pDrinkRate
                                             OR sis.wDrinkRate02 = @pDrinkRate
                                             OR sis.wDrinkRate03 = @pDrinkRate
                                             OR sis.wDrinkRate04 = @pDrinkRate
                                             OR sis.wDrinkRate05 = @pDrinkRate
                                             OR sis.wDrinkRate06 = @pDrinkRate
                                             OR sis.wDrinkRate07 = @pDrinkRate
                                             OR sis.wDrinkRate08 = @pDrinkRate
                                             OR sis.wDrinkRate09 = @pDrinkRate
                                             OR sis.wDrinkRate10 = @pDrinkRate
                                             OR sis.wIntroDrinkRate01 = @pDrinkRate
                                             OR sis.wIntroDrinkRate02 = @pDrinkRate
                                           )
                                     )
                                )
                            AND ( ISNULL(@pLineGrp, '') = ''
                                  OR sis.wLineGrp = @pLineGrp
                                );
	----------------------------------------------------------------------------------------------------------
        IF ( @pType = 'I' )
            BEGIN
		--- Display group of company (eg. Group A Company, Group B Company.....)
                UPDATE  #sSettleItemSetDtl
                SET     wAgentCode00 = wAgentCode01;
		--- Show Commission at first line and hidden Column wAgentCodeIn10
                UPDATE  #sSettleItemSetDtl
                SET     wAgentCode = wAgentCode10 ,
                        wCommRate = wCommRate10 ,
                        wDrinkRate = wDrinkRate10;
            END;
        ELSE
            IF ( @pType IN ( 'D', 'OD' ) )
                BEGIN
                    UPDATE  #sSettleItemSetDtl
                    SET     wAgentCode = wAgentCode10 ,
                            wCommRate = wCommRate10 ,
                            wDrinkRate = wDrinkRate10;
                END;
	----------------------------------------------------------------------------------------------------------
        WITH    cteData
                  AS ( SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wPeriodCodeIn ,
                                wChipCode ,
                                wRollTypeCode ,
                                wPlayTypeCode ,
                                wType ,
                                wAgentCodeIn ,
                                wCompCodeIn ,
                                wAgentCodeIn01 ,
                                wAgentCodeIn02 ,
                                wAgentCodeIn03 ,
                                wAgentCodeIn04 ,
                                wAgentCodeIn05 ,
                                wAgentCodeIn06 ,
                                wAgentCodeIn07 ,
                                wAgentCodeIn08 ,
                                wAgentCodeIn09 ,
                                wAgentCodeIn10 ,
                                wIntroducerCodeIn01 ,
                                wIntroducerCodeIn02 ,
                                wCompCommRate ,
                                wCommRate ,
                                wCommRate01 ,
                                wCommRate02 ,
                                wCommRate03 ,
                                wCommRate04 ,
                                wCommRate05 ,
                                wCommRate06 ,
                                wCommRate07 ,
                                wCommRate08 ,
                                wCommRate09 ,
                                wCommRate10 ,
                                wIntroCommRate01 ,
                                wIntroCommRate02 ,
                                wCompDrinkRate ,
                                wDrinkRate ,
                                wDrinkRate01 ,
                                wDrinkRate02 ,
                                wDrinkRate03 ,
                                wDrinkRate04 ,
                                wDrinkRate05 ,
                                wDrinkRate06 ,
                                wDrinkRate07 ,
                                wDrinkRate08 ,
                                wDrinkRate09 ,
                                wDrinkRate10 ,
                                wIntroDrinkRate01 ,
                                wIntroDrinkRate02 ,
                                wDrinkToCashRate ,
                                wDrinkToCashRate_Share ,
                                wStatus ,
                                wConfirm ,
                                wCommRateTot ,
                                wDrinkRateTot ,
                                wAgentCode ,
                                wAgentCode00 ,
                                wAgentCode01 ,
                                wAgentCode02 ,
                                wAgentCode03 ,
                                wAgentCode04 ,
                                wAgentCode05 ,
                                wAgentCode06 ,
                                wAgentCode07 ,
                                wAgentCode08 ,
                                wAgentCode09 ,
                                wAgentCode10 ,
                                wIntroAgentCode01 ,
                                wIntroAgentCode02 ,
                                wAgentLevel01 ,
                                wAgentLevel02 ,
                                wAgentLevel03 ,
                                wAgentLevel04 ,
                                wAgentLevel05 ,
                                wAgentLevel06 ,
                                wAgentLevel07 ,
                                wAgentLevel08 ,
                                wAgentLevel09 ,
                                wAgentLevel10 ,
                                wLineGrp ,
                                wAgentCode_Display ,
                                wCurrCode ,
                                wFxRate ,
                                wSettleCurrCode ,
                                wUpdCName ,
                                wRemark ,
                                wItemSetCodeIn ,
                                wSettleType ,
                                wUpdBy ,
                                wUpdDt ,
                                wUpdBy_Drink ,
                                wUpdDt_Drink ,
                                wRewardsCodeIn01 ,
                                wRewardsAgentCode01 ,
                                wRewardsCommRate01 ,
                                wRewardsDrinkRate01
                       FROM     #sSettleItemSetDtl
                     ),
                cteCnt
                  AS ( SELECT   COUNT(cteData.RowID) AS wCnt
                       FROM     cteData
                     )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY cd.RowID;

        IF OBJECT_ID('tempdb..#sAgentLstTemp') IS NOT NULL
            DROP TABLE #sAgentLstTemp;
        IF OBJECT_ID('tempdb..#sAgentLstAllTemp') IS NOT NULL
            DROP TABLE #sAgentLstAllTemp;
        IF OBJECT_ID('tempdb..#sAgentLstSrcTemp') IS NOT NULL
            DROP TABLE #sAgentLstSrcTemp;
        IF OBJECT_ID('tempdb..#sSettleItemSetDtlTemp') IS NOT NULL
            DROP TABLE #sSettleItemSetDtlTemp;
        IF OBJECT_ID('tempdb..#sSettleItemSetDtl') IS NOT NULL
            DROP TABLE #sSettleItemSetDtl;
        IF OBJECT_ID('tempdb..#sBChipList') IS NOT NULL
            DROP TABLE #sBChipList;

    END;

GO
