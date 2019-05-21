CREATE PROCEDURE [spq].[GetRollEnq_Grp]
    (
	/*轉碼查詢*/
      -- 	exec spqGetRollEnq_Grp '1000010180', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201209', 0, 3, ''
	-- 	exec spqGetRollEnq_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201301', 0, 1, ''
	-- 	exec spqGetRollEnq_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '01/25/2013', '01/30/2013', '201301', 0, 1, ''
      @pAgentCodeIn AS VARCHAR(14) = '' ,
      @pCompNo AS VARCHAR(200) = NULL ,
      @pFromDate AS DATETIME = NULL ,
      @pToDate AS DATETIME = NULL ,
      @pYearMth AS VARCHAR(6) ,
      @pRollingAmt AS NUMERIC(22, 4) ,
      @pShowLevel AS VARCHAR(2) ,	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
      @pLineGrp AS NVARCHAR(10) ,
      @pRtnCur AS VARCHAR(3) = 'HKD' ,
      @pLocationGrp AS VARCHAR(15) = 'mac01' ,
      @pChipCode AS VARCHAR(10) = '' ,
      @pCurrCode AS VARCHAR(3) = '' ,
      @pPlayType AS VARCHAR(10) = '' ,
      @pCustType AS VARCHAR(1) = '' ,
      @pChipType AS VARCHAR(1) = ''
    )
AS
    BEGIN
        SET NOCOUNT ON;

	--dbml
  --      DECLARE @sRollList TABLE
  --          (
  --            wRowID INT IDENTITY(1, 1)
  --                       NOT NULL ,
  --            wAgentCodeIn VARCHAR(14) ,
  --            wAgentCode NVARCHAR(20) ,
  --            wAgentCName NVARCHAR(30) ,
  --            wDnAgentCodeIn VARCHAR(14) ,
  --            wDnAgentCode NVARCHAR(20) ,
  --            wDnAgentCName NVARCHAR(30) ,
  --            wLineGrp NVARCHAR(10) ,
  --            wYearMth VARCHAR(6) ,
  --            wDate DATETIME ,
  --            wChipCode VARCHAR(10) ,
  --            wCurCode VARCHAR(3) ,
  --            wPlayType VARCHAR(10) ,
  --            wCustType VARCHAR(1) ,
  --            wTotRollAmt NUMERIC(22, 4) DEFAULT 0 ,
  --            wCashRollS NUMERIC(22, 4) DEFAULT 0 ,
  --            wCashRollC NUMERIC(22, 4) DEFAULT 0 ,
  --            wIOURoll NUMERIC(22, 4) DEFAULT 0 ,
  --            wCIOURoll NUMERIC(22, 4) DEFAULT 0 ,
  --            wMIOURoll NUMERIC(22, 4) DEFAULT 0 ,
  --            wRecType VARCHAR(2),
		--	  wAgentCode_Display nvarchar(30)
  --          );
  --      SELECT  wAgentCodeIn ,
  --              wAgentCode ,
  --              wAgentCName ,
  --              wDnAgentCodeIn ,
  --              wDnAgentCode ,
  --              wDnAgentCName ,
  --              wLineGrp ,
  --              wYearMth ,
  --              wDate ,
  --              wChipCode ,
  --              wCurCode ,
  --              wPlayType ,
  --              wCustType ,
  --              wTotRollAmt ,
  --              wCashRollS ,
  --              wCashRollC ,
  --              wIOURoll ,
  --              wCIOURoll ,
  --              wMIOURoll ,
  --              wRecType,
		--		wAgentCode_Display
  --      FROM    @sRollList r;
		----Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		----Left Join mAgent m1 WITH (NOLOCK) on m1.wAgentCodeIn = r.wDnAgentCodeIn 
		----Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		----Order by m.wSort1, m.wSort2, m.wSort3,(CASE WHEN wRecType='H' THEN 0 ELSE 1 END),
		----		 m1.wSort1, m1.wSort2, m1.wSort3
  --      RETURN;

        CREATE TABLE #sCompList ( wCompNo INT );
        CREATE CLUSTERED INDEX idx_tmp_sCompList ON #sCompList (wCompNo); 
        CREATE TABLE #sRollList
            (
              wRowID INT IDENTITY(1, 1)
                         NOT NULL ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(20) ,
              wAgentCName NVARCHAR(30) ,
              wDnAgentCodeIn VARCHAR(14) ,
              wDnAgentCode NVARCHAR(20) ,
              wDnAgentCName NVARCHAR(30) ,
              wLineGrp NVARCHAR(10) ,
              wYearMth VARCHAR(6) ,
              wDate DATETIME ,
              wChipCode VARCHAR(10) ,
              wCurCode VARCHAR(3) ,
              wPlayType VARCHAR(10) ,
              wCustType VARCHAR(1) ,
              wTotRollAmt NUMERIC(22, 4) DEFAULT 0 ,
              wCashRollS NUMERIC(22, 4) DEFAULT 0 ,
              wCashRollC NUMERIC(22, 4) DEFAULT 0 ,
              wIOURoll NUMERIC(22, 4) DEFAULT 0 ,
              wCIOURoll NUMERIC(22, 4) DEFAULT 0 ,
              wMIOURoll NUMERIC(22, 4) DEFAULT 0 ,
              wRecType VARCHAR(2)
            );
        CREATE CLUSTERED INDEX idx_tmp_sRollList ON #sRollList (wAgentCodeIn,wYearMth,wDate,wCurCode); 

        CREATE TABLE #sTmpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wLevel INT
            ); 
        CREATE CLUSTERED INDEX idx_tmp_sTmpLevelList ON #sTmpLevelList (wAgentCodeIn,wLvlAgentCodeIn); 
    ---------------------------------------------------------------------
        DECLARE @sYear VARCHAR(4) ,
            @sMonth VARCHAR(2);
        DECLARE @sYearMth VARCHAR(6) ,
            @sDefaultMainCompNo INT,	
			@sDefaultMainCageCodeIn VARCHAR(14);	
        DECLARE @sLocationGrp VARCHAR(15)
        SET @sYear = LEFT(@pYearMth, 4);
        SET @sMonth = SUBSTRING(@pYearMth, 5, 2);
        SET @sLocationGrp = ( SELECT TOP 1
                                        wLocationGrp
                              FROM      mCompany
                              WHERE     wCompNo IN ( SELECT wCompNo
                                                     FROM   #sCompList )
                            );
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);

		SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
    ---------------------------------------------------------------------
        IF ( @pYearMth <> '' )
            BEGIN
                SET @sYearMth = @pYearMth;
            END;
        ELSE
            BEGIN
                SELECT  @sYearMth = wYear + wMonth
                FROM    mSettlePeriod
                WHERE   wCompNo = @sDefaultMainCompNo
						AND wCageCodeIn = @sDefaultMainCageCodeIn
                        AND @pToDate BETWEEN wStartDate AND wEndDate;
            END;
        IF ( @pFromDate IS NULL )
            BEGIN
                SET @pFromDate = CONVERT(DATE, '01/01/1900');
            END;
        IF ( @pToDate IS NULL )
            BEGIN
                SET @pToDate = CONVERT(DATE, '01/01/2099');
            END; 
	---
        INSERT  INTO #sCompList
                SELECT  item
                FROM    dbo.fnSplit(@pCompNo, ',');
        DELETE  FROM #sCompList
        WHERE   wCompNo IS NULL;
    	
	---SHR MODE
        INSERT  INTO #sTmpLevelList
                SELECT  wAgentCodeIn ,
                        wLvlAgentCodeIn ,
                        wLevel AS wLevel
                FROM    dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y',
                                                     '', @pAgentCodeIn,
                                                     @pShowLevel, 'Y');
	-----------------------------------------
    -- Create Detail Record
        IF @pYearMth <> ''
            BEGIN
		;
                WITH    cteRoll
                          AS ( SELECT   m1.wAgentCodeIn ,
                                        m1.wAgentCode ,
                                        m1.wCName ,
                                        m.wAgentCodeIn AS wDnAgentCodeIn ,
                                        m.wAgentCode AS wDnAgentCode ,
                                        m.wCName AS wDnCName ,
                                        m1.wLineGrp ,
                                        @pYearMth AS wYearMth ,
                                        NULL AS wDate ,
                                        ( CASE WHEN @pChipCode = '' THEN ''
                                               ELSE t.wChipCode
                                          END ) AS wChipCode ,
                                        ( CASE WHEN @pRtnCur = 'HKD'
                                               THEN 'HKD'
                                               ELSE t.wCurrCode
                                          END ) AS wCurrCode ,
                                        ( CASE WHEN @pPlayType = '' THEN ''
                                               ELSE ISNULL(t.wPlayType, '')
                                          END ) AS wPlayType ,
                                        ( CASE WHEN @pCustType = '' THEN ''
                                               ELSE ISNULL(t.wCustType, 'N')
                                          END ) AS wCustType ,
                                        SUM(( CASE WHEN @pRtnCur = 'HKD'
                                                   THEN rr.wRollRatio
                                                        * rd.wFxRate
                                                        * rd.wFxRateChip
                                                   ELSE rr.wRollRatio
                                              END )) AS wTotRollAmt ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'S' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCashRollS ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'C' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCashRollC ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'I' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wIOURoll ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'CI' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCIOURoll ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'MI' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wMIOURoll
                               FROM     #sCompList c
                                        INNER JOIN eRollTranDtl rd WITH ( NOLOCK ) ON rd.wCompNo = c.wCompNo
                                                              AND rd.wYear = @sYear
                                                              AND rd.wMonth = @sMonth
                                        INNER JOIN eRollTran t WITH ( NOLOCK ) ON t.wCompNo = rd.wCompNo
                                                              AND t.wTranNo = rd.wTranNo
                                        INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = t.wAgentCodeIn
                                        INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                                        LEFT JOIN mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = v.wAgentCodeIn
                                        LEFT JOIN mAgent m1 WITH ( NOLOCK ) ON m1.wAgentCodeIn = v.wLvlAgentCodeIn
                                        INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo		               
						--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
						--	AND cl.wToCurr = @pRtnCur
						--	AND cl.wYearMth = rd.wYear + rd.wMonth	
                               WHERE    rr.wRollRatio != 0
                                        AND ( rd.wDate >= @pFromDate )
                                        AND ( rd.wDate <= @pToDate )
                                        AND ( @pLineGrp = ''
                                              OR m.wLineGrp = @pLineGrp
                                              OR m.wViewGrp = @pLineGrp
                                            )
                                        AND ( @pChipCode = ''
                                              OR ISNULL(t.wChipCode, '') = @pChipCode
                                            )
                                        AND ( @pCurrCode = ''
                                              OR ISNULL(t.wCurrCode, '') = @pCurrCode
                                            )
                                        AND ( @pPlayType = ''
                                              OR CASE WHEN ISNULL(t.wPlayType,
                                                              '') = ''
                                                      THEN 'LIVE'
                                                      ELSE ISNULL(t.wPlayType,
                                                              '')
                                                 END = @pPlayType
                                            )
                                        AND ( @pCustType = ''
                                              OR ISNULL(t.wCustType, 'N') = @pCustType
                                            )
                                        AND ( @pChipType = ''
                                              OR ( @pChipType = 'A'
                                                   AND ISNULL(t.wShowType, '') IN (
                                                   '', 'BX' )
                                                 )
                                              OR ( @pChipType = 'B'
                                                   AND ISNULL(t.wShowType, '') IN (
                                                   'B','BG' )
                                                 )
                                            )
                               GROUP BY mc.wLocationGrp ,
                                        m1.wAgentCodeIn ,
                                        m1.wAgentCode ,
                                        m1.wCName ,
                                        m.wAgentCodeIn ,
                                        m.wAgentCode ,
                                        m.wCName ,
                                        m1.wLineGrp ,
                                        t.wChipCode ,
                                        t.wCurrCode ,
                                        t.wPlayType ,
                                        t.wCustType
                             )
                    INSERT  INTO #sRollList
                            SELECT  wAgentCodeIn ,
                                    wAgentCode ,
                                    wCName ,
                                    wDnAgentCodeIn ,
                                    wDnAgentCode ,
                                    wDnCName ,
                                    wLineGrp ,
                                    wYearMth ,
                                    NULL ,
                                    wChipCode ,
                                    wCurrCode ,
                                    wPlayType ,
                                    wCustType ,
                                    SUM(wTotRollAmt) AS wTotRollAmt ,
                                    SUM(wCashRollS) AS wCashRollS ,
                                    SUM(wCashRollC) AS wCashRollC ,
                                    SUM(wIOURoll) AS wIOURoll ,
                                    SUM(wCIOURoll) AS wCIOURoll ,
                                    SUM(wMIOURoll) AS wMIOURoll ,
                                    'D'
                            FROM    cteRoll t
                            GROUP BY wAgentCodeIn ,
                                    wAgentCode ,
                                    wCName ,
                                    wDnAgentCodeIn ,
                                    wDnAgentCode ,
                                    wDnCName ,
                                    wLineGrp ,
                                    wYearMth ,
                                    wChipCode ,
                                    wCurrCode ,
                                    wPlayType ,
                                    wCustType;
            END;
        ELSE
            BEGIN
		;
                WITH    cteRoll
                          AS ( SELECT   m1.wAgentCodeIn ,
                                        m1.wAgentCode ,
                                        m1.wCName ,
                                        m.wAgentCodeIn AS wDnAgentCodeIn ,
                                        m.wAgentCode AS wDnAgentCode ,
                                        m.wCName AS wDNCName ,
                                        m1.wLineGrp ,
                                        @pYearMth AS wYearMth ,
                                        NULL ,
                                        ( CASE WHEN @pChipCode = '' THEN ''
                                               ELSE t.wChipCode
                                          END ) AS wChipCode ,
                                        ( CASE WHEN @pRtnCur = 'HKD'
                                               THEN 'HKD'
                                               ELSE t.wCurrCode
                                          END ) AS wCurrCode ,
                                        ( CASE WHEN @pPlayType = '' THEN ''
                                               ELSE ISNULL(t.wPlayType, '')
                                          END ) AS wPlayType ,
                                        ( CASE WHEN @pCustType = '' THEN ''
                                               ELSE ISNULL(t.wCustType, 'N')
                                          END ) AS wCustType ,
                                        SUM(( CASE WHEN @pRtnCur = 'HKD'
                                                   THEN rr.wRollRatio
                                                        * rd.wFxRate
                                                        * rd.wFxRateChip
                                                   ELSE rr.wRollRatio
                                              END )) AS wTotRollAmt ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'S' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCashRollS ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'C' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCashRollC ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'I' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wIOURoll ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'CI' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wCIOURoll ,
                                        SUM(( CASE WHEN rr.wRollTypeCode IN (
                                                        'MI' )
                                                   THEN ( CASE
                                                              WHEN @pRtnCur = 'HKD'
                                                              THEN rr.wRollRatio
                                                              * rd.wFxRate
                                                              * rd.wFxRateChip
                                                              ELSE rr.wRollRatio
                                                          END )
                                                   ELSE 0
                                              END )) AS wMIOURoll
                               FROM     #sCompList c --inner join TmpRollTranDtl rd on rd.wCompNo=c.wCompNo
                                        INNER JOIN eRollTranDtl rd WITH ( NOLOCK ) ON rd.wCompNo = c.wCompNo
                                        INNER JOIN eRollTran t WITH ( NOLOCK ) ON t.wCompNo = c.wCompNo
                                                              AND t.wTranNo = rd.wTranNo
                                        INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = t.wAgentCodeIn
                                        INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rr.wReferRID = rd.RowID
                                        LEFT JOIN mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = t.wAgentCodeIn
                                        LEFT JOIN mAgent m1 WITH ( NOLOCK ) ON m1.wAgentCodeIn = v.wLvlAgentCodeIn
                                        INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
		               
						--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
						--	AND cl.wToCurr = @pRtnCur
						--	AND cl.wYearMth = rd.wYear + rd.wMonth		
                               WHERE    rr.wRollRatio != 0
                                        AND ( rd.wDate >= @pFromDate )
                                        AND ( rd.wDate <= @pToDate )
                                        AND ( @pLineGrp = ''
                                              OR m.wLineGrp = @pLineGrp
                                              OR m.wViewGrp = @pLineGrp
                                            )
                                        AND ( @pChipCode = ''
                                              OR ISNULL(t.wChipCode, '') = @pChipCode
                                            )
                                        AND ( @pCurrCode = ''
                                              OR ISNULL(t.wCurrCode, '') = @pCurrCode
                                            )
                                        AND ( @pPlayType = ''
                                              OR CASE WHEN ISNULL(t.wPlayType,
                                                              '') = ''
                                                      THEN 'LIVE'
                                                      ELSE ISNULL(t.wPlayType,
                                                              '')
                                                 END = @pPlayType
                                            )
                                        AND ( @pCustType = ''
                                              OR ISNULL(t.wCustType, 'N') = @pCustType
                                            )
                                        AND ( @pChipType = ''
                                              OR ( @pChipType = 'A'
                                                   AND ISNULL(t.wShowType, '') IN (
                                                   '', 'BX' )
                                                 )
                                              OR ( @pChipType = 'B'
                                                   AND ISNULL(t.wShowType, '') IN (
                                                   'B','BG' )
                                                 )
                                            )
                               GROUP BY mc.wLocationGrp ,
                                        m1.wAgentCodeIn ,
                                        m1.wAgentCode ,
                                        m1.wCName ,
                                        m.wAgentCodeIn ,
                                        m.wAgentCode ,
                                        m.wCName ,
                                        m1.wLineGrp ,
                                        t.wChipCode ,
                                        t.wCurrCode ,
                                        t.wPlayType ,
                                        t.wCustType
                             )
                    INSERT  INTO #sRollList
                            SELECT  wAgentCodeIn ,
                                    wAgentCode ,
                                    wCName ,
                                    wDnAgentCodeIn ,
                                    wDnAgentCode ,
                                    wDNCName ,
                                    wLineGrp ,
                                    wYearMth ,
                                    NULL ,
                                    wChipCode ,
                                    wCurrCode ,
                                    wPlayType ,
                                    wCustType ,
                                    SUM(wTotRollAmt) AS wTotRollAmt ,
                                    SUM(wCashRollS) AS wCashRollS ,
                                    SUM(wCashRollC) AS wCashRollC ,
                                    SUM(wIOURoll) AS wIOURoll ,
                                    SUM(wCIOURoll) AS wCIOURoll ,
                                    SUM(wMIOURoll) AS wMIOURoll ,
                                    'D'
                            FROM    cteRoll t
                            GROUP BY wAgentCodeIn ,
                                    wAgentCode ,
                                    wCName ,
                                    wDnAgentCodeIn ,
                                    wDnAgentCode ,
                                    wDNCName ,
                                    wLineGrp ,
                                    wYearMth ,
                                    wChipCode ,
                                    wCurrCode ,
                                    wPlayType ,
                                    wCustType;
            END;

	-- Create Header Record
        INSERT  INTO #sRollList
                SELECT  wAgentCodeIn ,
                        wAgentCode ,
                        wAgentCName ,
                        '' ,
                        '' ,
                        '' ,
                        wLineGrp ,
                        '' ,
                        NULL ,
                        wChipCode ,
                        wCurCode ,
                        wPlayType ,
                        wCustType ,
                        SUM(wTotRollAmt) ,
                        SUM(wCashRollS) ,
                        SUM(wCashRollC) ,
                        SUM(wIOURoll) ,
                        SUM(wCIOURoll) ,
                        SUM(wMIOURoll) ,
                        'H'
                FROM    #sRollList
                GROUP BY wAgentCodeIn ,
                        wAgentCode ,
                        wAgentCName ,
                        wLineGrp ,
                        wChipCode ,
                        wCurCode ,
                        wPlayType ,
                        wCustType;
	---------------------------------------------------------------------
        SELECT  r.*, m.wAgentCode_Display
        FROM    #sRollList r
                LEFT JOIN mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = r.wAgentCodeIn
                LEFT JOIN mAgent m1 WITH ( NOLOCK ) ON m1.wAgentCodeIn = r.wDnAgentCodeIn
        WHERE   wRecType = 'D'
                OR ( wRecType = 'H'
                     AND ( @pRollingAmt = 0
                           OR wTotRollAmt >= @pRollingAmt
                         )
                   )
        ORDER BY m.wSort1 ,
                m.wSort2 ,
                m.wSort3 ,
                ( CASE WHEN wRecType = 'H' THEN 0
                       ELSE 1
                  END ) ,
                m1.wSort1 ,
                m1.wSort2 ,
                m1.wSort3;
	
	
        IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
            DROP TABLE #sCurrListTemp;
        IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
            DROP TABLE #sCurrList;
        IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
            DROP TABLE #sCompList;
        IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
            DROP TABLE #sRollList;
        IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
            DROP TABLE #sTmpLevelList;
    END;