SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccountingLineGrpRolling] ( /*
		會計: 各線轉碼報表 (OP#15916)
		EXEC spq.GetRptAccountingLineGrpRolling '201802'
	*/ @pYearMth AS VARCHAR(6),
	   @pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	 )
AS
    BEGIN
		
        SET NOCOUNT ON;

		-- For dbml
      /*
        DECLARE @rtn TABLE
            (
              wRptSection VARCHAR(30) ,
              wCompNo INT ,
              wLineGrp NVARCHAR(20) ,
              wCurrCode VARCHAR(3) ,
              wIsLocalCapital CHAR(1) ,
              wRolling NUMERIC(18, 4) NOT NULL,
			  wRemark NVARCHAR(200),
			  wRollType VARCHAR(3) 
            );       
		
        SELECT  *
        FROM    @rtn;
        RETURN;
		*/

        DECLARE @sExcludeCompNoLst VARCHAR(300) = '99,62,38,95,97,96';
        DECLARE @sExcludeCompLst TABLE ( wCompNo INT ); 
        DECLARE @sCommRate NUMERIC(14, 6) = 115;   --碼佣滙率
        DECLARE @sCommBonusRate NUMERIC(14, 6) = 5;   -- 碼佣優惠50元滙率差

        DECLARE @sCurrRate TABLE
            (
              wCurrCode VARCHAR(3) ,
              wToCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wFxRateDivide NUMERIC(12, 6)
            );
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
                FROM    dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') AS fgcla;

        INSERT  INTO @sExcludeCompLst
                ( wCompNo
                )
                SELECT  CAST(item AS INT)
                FROM    dbo.fnSplit(@sExcludeCompNoLst, ',');
		
		

        CREATE TABLE #sTmpList
            (
              wRptSection VARCHAR(30) ,
              wCompNo INT ,
              wLineGrp NVARCHAR(20) ,
              wCurrCode VARCHAR(3) ,
              wIsLocalCapital CHAR(1) ,
              wRolling NUMERIC(18, 4) NOT NULL ,
              wRemark NVARCHAR(200) ,
              wRollType VARCHAR(10)
            ); 

		-- 外線轉碼明細	
        WITH    cteRolling
                  AS ( SELECT   rtd.wAgentCodeIn ,
                                rtd.wCompNo ,
                                rtd.wCurrCode ,
                                wRolling = SUM(rtd.wRolling)
                       FROM     dbo.eRollTranDtl rtd
					             INNER JOIN eRollTran r ON rtd.wTranNo = r.wTranNo
                       WHERE    rtd.wYear = LEFT(@pYearMth, 4)
                                AND rtd.wMonth = RIGHT(@pYearMth, 2)
                                AND rtd.wCompNo NOT IN ( SELECT wCompNo
                                                         FROM   @sExcludeCompLst )
								AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(r.wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(r.wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
                       GROUP BY rtd.wAgentCodeIn ,
                                rtd.wCompNo ,
                                rtd.wCurrCode
                     ),
                cteRateToHKD
                  AS ( SELECT   wCurrCode ,
                                wFxRateDivide
                       FROM     dbo.eMthEndFxRate emefr
                       WHERE    emefr.wType = 'MTH_END_SETTLE'
                                AND emefr.wYearMth = @pYearMth
                                AND wToCurrCode = 'HKD'
                     )
            INSERT  INTO #sTmpList
                    ( wRptSection ,
                      wCompNo ,
                      wLineGrp ,
                      wCurrCode ,
                      wIsLocalCapital ,
                      wRolling ,
                      wRemark ,
                      wRollType
                    )
                    SELECT  'LINEGRP' ,
                            r.wCompNo ,
                            CASE WHEN a.wShareGrp='ZCD' THEN 'ZCD' ELSE  a. wLineGrp  END AS wLingGrp,   -- = ISNULL(a.wLineGrp, 'ZCD') ,
                            'HKD' AS wCurrCode ,
                            'N' ,
                            wRolling = SUM(r.wRolling / ISNULL(wFxRateDivide, 1)) / 10000 ,
                            '' ,
                            ''
                    FROM    cteRolling r
                            INNER JOIN mAgent a ( NOLOCK ) ON r.wAgentCodeIn = a.wAgentCodeIn
                                                             AND ( a.wLineGrp IN ( 'F', 'N', 'Q', 'R', 'S', 'V', 'U', 'P' )
                                                                   OR a.wShareGrp IN ( 'ZCD' )
                                                                 )
							LEFT JOIN cteRateToHKD ra ON r.wCurrCode = ra.wCurrCode                            
                            --LEFT JOIN ( SELECT  wAgentCodeIn
                            --            FROM    mAgentLevel al
                            --            WHERE   wLvlAgentCodeIn = '9500026671'
                            --            GROUP BY wAgentCodeIn
                            --          ) al ON al.wAgentCodeIn = r.wAgentCodeIn
                            INNER JOIN mCompany c ON r.wCompNo = c.wCompNo
                    --WHERE   ( a.wAgentCodeIn IS NOT NULL
                    --         -- OR al.wAgentCodeIn IS NOT NULL
                    --        )
                    GROUP BY r.wCompNo ,
                            c.wSortSeq ,
                            --a.wLineGrp
							CASE WHEN a.wShareGrp='ZCD' THEN 'ZCD' ELSE  a. wLineGrp  END
                    UNION ALL
                    SELECT  'ALL_ROLLING' ,
                            r.wCompNo ,
                            '' AS wLineGrp ,
                            'HKD' AS wCurrCode ,
                            'N' ,
                            wRolling = SUM(r.wRolling / ISNULL(wFxRateDivide, 1)) / 10000 ,
                            '' ,
                            ''
                    FROM    cteRolling r
                            LEFT JOIN cteRateToHKD ra ON r.wCurrCode = ra.wCurrCode
                    GROUP BY r.wCompNo;
		
        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'GRPSHAREHOLDER' ,
                        s.wCompNo ,
                        '' ,
                        'HKD' AS wCurrCode ,
                        'N' ,
                        SUM(s.wRolling * ( CASE WHEN s.wRptSection = 'ALL_ROLLING' THEN 1
                                                ELSE -1
                                           END )) ,
                        '' ,
                        ''
                FROM    #sTmpList s
                WHERE   ( s.wRptSection = 'LINEGRP'
                          OR s.wRptSection = 'ALL_ROLLING'
                        )
                GROUP BY s.wCompNo;
					
				
        WITH    cteLineGrp
                  AS ( SELECT   'F' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'N' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'Q' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'R' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'S' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'V' AS wLineGrp ,
                                N'' AS wRemark
                       UNION
                       SELECT   'U' AS wLineGrp ,
                                N'U 線於16年11月起取消櫃枱, 太陽城賬房幫U 客戶出糧' AS wRemark
                       UNION
                       SELECT   'P' AS wLineGrp ,
                                N'P 線於12年10月起取消櫃枱, 太陽城賬房幫P 客戶出糧' AS wRemark
                       UNION
                       SELECT   'ZCD' AS wLineGrp ,
                                N'ZCD 線於16年11月起佔殺數, 但沒有櫃枱, 太陽城賬房幫ZCD客戶出糧' AS wRemark
                     )
            INSERT  INTO #sTmpList
                    ( wRptSection ,
                      wCompNo ,
                      wLineGrp ,
                      wCurrCode ,
                      wIsLocalCapital ,
                      wRolling ,
                      wRemark ,
                      wRollType
                    )
                    SELECT  'LINEGRP_NAME' ,
                            0 AS wCompNo ,
                            lg.wLineGrp ,
                            '' ,
                            'N' ,
                            0 ,
                            lg.wRemark ,
                            ''
                    FROM    cteLineGrp lg; 
			
		
        WITH    cteLineGrp
                  AS ( SELECT   31 AS wCompNo ,
                                N'14年11月份開始' AS wRemark
                       UNION
                       SELECT   35 AS wCompNo ,
                                N'14年11月份開始' AS wRemark
                       UNION
                       SELECT   42 AS wCompNo ,
                                N'17年4月份開始' AS wRemark
                     )
            INSERT  INTO #sTmpList
                    ( wRptSection ,
                      wCompNo ,
                      wLineGrp ,
                      wCurrCode ,
                      wIsLocalCapital ,
                      wRolling ,
                      wRemark ,
                      wRollType
                    )
                    SELECT  'OFFLINE_COUNTER' ,
                            lg.wCompNo ,
                            mc.wCName AS wLineGrp ,
                            'HKD' ,
                            'N' ,
                            0 ,
                            lg.wRemark ,
                            ''
                    FROM    cteLineGrp lg
                            INNER JOIN dbo.mCompany mc ON mc.wCompNo = lg.wCompNo;

		-- Update Rolling Balance for LINEGRP_NAME, OFFLINE_COUNTER
		
        WITH    cteDtl
                  AS ( SELECT   h.wLineGrp ,
                                SUM(dtl.wRolling) AS wRolling
                       FROM     #sTmpList h
                                INNER JOIN #sTmpList dtl ON dtl.wLineGrp = h.wLineGrp
                                                            AND dtl.wRptSection = 'LINEGRP'
                                                            AND h.wRptSection = 'LINEGRP_NAME'
                       WHERE    ISNULL(h.wRemark, '') <> ''
                       GROUP BY h.wLineGrp
                     )
            UPDATE  h
            SET     h.wRolling = d.wRolling
            FROM    #sTmpList h
                    INNER JOIN cteDtl d ON d.wLineGrp = h.wLineGrp
            WHERE   h.wRptSection = 'LINEGRP_NAME';

	-- Offline Counter
        WITH    cteDtl
                  AS ( SELECT   h.wCompNo ,
                                SUM(dtl.wRolling) AS wRolling
                       FROM     #sTmpList h
                                INNER JOIN #sTmpList dtl ON dtl.wCompNo = h.wCompNo
                                                            AND dtl.wRptSection = 'ALL_ROLLING'
                                                            AND h.wRptSection = 'OFFLINE_COUNTER'
                       WHERE    ISNULL(h.wRemark, '') <> ''
                                AND h.wRptSection = 'OFFLINE_COUNTER'
                       GROUP BY h.wCompNo
                     )
            UPDATE  h
            SET     h.wRolling = d.wRolling
            FROM    #sTmpList h
                    INNER JOIN cteDtl d ON d.wCompNo = h.wCompNo
            WHERE   h.wRptSection = 'OFFLINE_COUNTER';								   

		-- 全線補人仔數
		-- 倘欠外線的佣金設定, 要乘番
        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'ROLLING_CNY' ,
                        rtd.wCompNo ,
                        '' AS wLineGrp ,
                        'CNY' AS wCurrCode ,
                        'N' ,
                        wRolling = SUM(rtd.wRolling) / 10000 ,
                        N'補人仔轉碼' ,
                        ''
                FROM    eRollTranDtl rtd
                        INNER JOIN eRollTran r ON rtd.wTranNo = r.wTranNo
                        INNER JOIN mCompany c ON rtd.wCompNo = c.wCompNo
                WHERE   r.wChipCode != rtd.wCurrCode
                        AND LEFT(r.wChipCode, 3) = 'HKD'
                        AND rtd.wCurrCode = 'CNY'
                        AND rtd.wYear = LEFT(@pYearMth, 4)
                        AND rtd.wMonth = RIGHT(@pYearMth, 2)
						AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(r.wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(r.wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
                GROUP BY rtd.wCompNo;

        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'COMM_CURR_DIFF' ,
                        t.wCompNo ,
                        t.wLineGrp ,
                        'HKD' AS wCurrCode ,
                        t.wIsLocalCapital ,
                        ( t.wRolling * @sCommRate - ( ( t.wRolling * @sCommRate ) / cu.wFxRateDivide ) ) ,
                        N'碼佣滙率差' ,
                        ''
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'ROLLING_CNY'
                UNION ALL
                SELECT  'COMM_BONUS_CURR_DIFF' ,
                        t.wCompNo ,
                        t.wLineGrp ,
                        'HKD' AS wCurrCode ,
                        t.wIsLocalCapital ,
                        ( ( t.wRolling * @sCommBonusRate ) / cu.wFxRateDivide ) * -1 ,
                        N'碼佣優惠50元滙率差' ,
                        ''
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'ROLLING_CNY';


		-- 海外點, 本地客轉碼
        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'OVERSEA' ,
                        rtd.wCompNo ,
                        c.wLocation AS wLineGrp ,
                        rtd.wCurrCode ,
						-- Y= 本地, N =海外
                        ISNULL(rtd.wIsLocalCapital, 'N') ,
                        wRolling = SUM(rtd.wRolling) / 10000 ,
                        '' ,
                        ( CASE WHEN c.wLocation = 'australia' THEN ''
                               WHEN ISNULL(r.wShowType, '') IN ( '', 'BX', 'E' ) THEN 'A'
                               ELSE 'B'
                          END )
                FROM    eRollTranDtl rtd
                        INNER JOIN eRollTran r ON rtd.wTranNo = r.wTranNo
                        INNER JOIN mCompany c ON rtd.wCompNo = c.wCompNo
                                                 AND wLocation NOT IN ( 'macau', 'philippines', 'manila' )
                        INNER JOIN mAgent a ON a.wAgentCodeIn = rtd.wAgentCodeIn
                WHERE   rtd.wYear = LEFT(@pYearMth, 4)
                        AND rtd.wMonth = RIGHT(@pYearMth, 2)
						AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(r.wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(r.wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
                GROUP BY rtd.wCompNo ,
                        c.wLocation ,
                        rtd.wCurrCode ,
                        ISNULL(rtd.wIsLocalCapital, 'N') ,
                        ( CASE WHEN c.wLocation = 'australia' THEN ''
                               WHEN ISNULL(r.wShowType, '') IN ( '', 'BX', 'E' ) THEN 'A'
                               ELSE 'B'
                          END );

        WITH    cteOversea
                  AS ( SELECT   'OVERSEA_TITLE_AUST' AS wRptSection ,
                                'australia' AS wLocation ,
                                0 AS wCompNo ,
                                'AUD' AS wCurrCode ,
                                'Y' AS wIsLocalCapital ,
                                N'澳洲本地客AUD' AS wRemark ,
                                1 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_AUST' AS wRptSection ,
                                'australia' AS wLocation ,
                                0 AS wCompNo ,
                                'AUD' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'澳洲外地客AUD' AS wRemark ,
                                2 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_AUST' AS wRptSection ,
                                'australia' AS wLocation ,
                                0 AS wCompNo ,
                                'CNY' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'澳洲外地客RMB' AS wRemark ,
                                3 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_AUST' AS wRptSection ,
                                'australia' AS wLocation ,
                                0 AS wCompNo ,
                                'HKD' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'澳洲外地客HKD' AS wRemark ,
                                4 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_WALKERHILL' AS wRptSection ,
                                'korea' AS wLocation ,
                                35 AS wCompNo ,
                                'KRW' AS wCurrCode ,
                                'Y' AS wIsLocalCapital ,
                                N'韓國華克客WON' AS wRemark ,
                                1 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_WALKERHILL' AS wRptSection ,
                                'korea' AS wLocation ,
                                35 AS wCompNo ,
                                'KRW' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'韓國非華克客WON' AS wRemark ,
                                2 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_WALKERHILL' AS wRptSection ,
                                'korea' AS wLocation ,
                                35 AS wCompNo ,
                                'CNY' AS wCurrCode ,
                                'Y' AS wIsLocalCapital ,
                                N'韓國華克客RMB' AS wRemark ,
                                3 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_WALKERHILL' AS wRptSection ,
                                'korea' AS wLocation ,
                                35 AS wCompNo ,
                                'CNY' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'韓國非華克客RMB' AS wRemark ,
                                4 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_INCHEON' AS wRptSection ,
                                'korea' AS wLocation ,
                                42 AS wCompNo ,
                                'KRW' AS wCurrCode ,
                                'Y' AS wIsLocalCapital ,
                                N'韓國仁川客WON' AS wRemark ,
                                1 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_INCHEON' AS wRptSection ,
                                'korea' AS wLocation ,
                                42 AS wCompNo ,
                                'KRW' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'韓國非仁川客WON' AS wRemark ,
                                2 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_INCHEON' AS wRptSection ,
                                'korea' AS wLocation ,
                                42 AS wCompNo ,
                                'CNY' AS wCurrCode ,
                                'Y' AS wIsLocalCapital ,
                                N'韓國仁川客RMB' AS wRemark ,
                                3 AS wSortSeq
                       UNION ALL
                       SELECT   'OVERSEA_TITLE_KOR_INCHEON' AS wRptSection ,
                                'korea' AS wLocation ,
                                42 AS wCompNo ,
                                'CNY' AS wCurrCode ,
                                'N' AS wIsLocalCapital ,
                                N'韓國非仁川客RMB' AS wRemark ,
                                4 AS wSortSeq
                     )
            INSERT  INTO #sTmpList
                    ( wRptSection ,
                      wCompNo ,
                      wLineGrp ,
                      wCurrCode ,
                      wIsLocalCapital ,
                      wRolling ,
                      wRemark ,
                      wRollType
                    )
                    SELECT  t.wRptSection ,
                            t.wCompNo ,
                            t.wSortSeq ,
                            t.wCurrCode ,
                            t.wIsLocalCapital ,
                            0 ,
                            t.wRemark ,
                            ''
                    FROM    cteOversea t;

        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'OVERSEA_AUST_TO_HKD' ,
                        0 ,
                        '' ,
                        'HKD' ,
                        'N' ,
                        ISNULL(SUM(ISNULL(t.wRolling, 0) * cu.wFxRate), 0) AS wRolling ,
                        N'總轉碼HKD' ,
                        ''
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                        INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo
                WHERE   wRptSection = 'OVERSEA'
                        AND mc.wLocation = 'australia'
                        AND mc.wStatus = 'A'
                UNION
                SELECT  'OVERSEA_KOR_INCHEON_TO_HKD' ,
                        42 ,
                        '' ,
                        'HKD' ,
                        'N' ,
                        ISNULL(SUM(ISNULL(t.wRolling, 0) * cu.wFxRate), 0) AS wRolling ,
                        N'總轉碼HKD' ,
                        'A'
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'OVERSEA'
                        AND t.wCompNo = 42
                        AND t.wRollType = 'A'
                UNION
                SELECT  'OVERSEA_KOR_INCHEON_TO_HKD' ,
                        42 ,
                        '' ,
                        'HKD' ,
                        'N' ,
                        ISNULL(SUM(ISNULL(t.wRolling, 0) * cu.wFxRate), 0) AS wRolling ,
                        N'總轉碼HKD' ,
                        'B'
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'OVERSEA'
                        AND t.wCompNo = 42
                        AND t.wRollType = 'B'
                UNION
                SELECT  'OVERSEA_KOR_WALKERHILL_TO_HKD' ,
                        35 ,
                        '' ,
                        'HKD' ,
                        'N' ,
                        ISNULL(SUM(ISNULL(t.wRolling, 0) * cu.wFxRate), 0) AS wRolling ,
                        N'總轉碼HKD' ,
                        'A'
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'OVERSEA'
                        AND t.wCompNo = 35
                        AND t.wRollType = 'A'
                UNION
                SELECT  'OVERSEA_KOR_WALKERHILL_TO_HKD' ,
                        35 ,
                        '' ,
                        'HKD' ,
                        'N' ,
                        ISNULL(SUM(ISNULL(t.wRolling, 0) * cu.wFxRate), 0) AS wRolling ,
                        N'總轉碼HKD' ,
                        'B'
                FROM    #sTmpList t
                        INNER JOIN @sCurrRate AS cu ON cu.wCurrCode = t.wCurrCode
                WHERE   wRptSection = 'OVERSEA'
                        AND t.wCompNo = 35
                        AND t.wRollType = 'B';
						
                
-- Currency Rate Table				
        INSERT  INTO #sTmpList
                ( wRptSection ,
                  wCompNo ,
                  wLineGrp ,
                  wCurrCode ,
                  wIsLocalCapital ,
                  wRolling ,
                  wRemark ,
                  wRollType
                )
                SELECT  'OVERSEA_AUST_FXRATE' ,
                        0 AS wComp ,
                        '' ,
                        cu.wCurrCode ,
                        'N' ,
                        cu.wFxRateDivide ,
                        cu.wCurrCode + ' ' + N'滙率' ,
                        ''
                FROM    @sCurrRate cu
                WHERE   cu.wCurrCode IN ( 'AUD', 'CNY' )
                        AND cu.wToCurrCode = 'HKD'
                UNION
                SELECT  'OVERSEA_KOR_WALKERHILL_FXRATE' ,
                        0 AS wComp ,
                        '' ,
                        cu.wCurrCode ,
                        'N' ,
                        cu.wFxRateDivide ,
                        cu.wCurrCode + ' ' + N'滙率' ,
                        ''
                FROM    @sCurrRate cu
                WHERE   cu.wCurrCode IN ( 'KRW', 'CNY' )
                        AND cu.wToCurrCode = 'HKD'
                UNION
                SELECT  'OVERSEA_KOR_INCHEON_FXRATE' ,
                        0 AS wComp ,
                        '' ,
                        cu.wCurrCode ,
                        'N' ,
                        cu.wFxRateDivide ,
                        cu.wCurrCode + ' ' + N'滙率' ,
                        ''
                FROM    @sCurrRate cu
                WHERE   cu.wCurrCode IN ( 'KRW', 'CNY' )
                        AND cu.wToCurrCode = 'HKD';

		--Update Currency Code Name
        UPDATE  t
        SET     t.wRemark = REPLACE(t.wRemark, 'CNY', 'RMB')
        FROM    #sTmpList t
        WHERE   wRptSection LIKE '%FXRATE';

        UPDATE  t
        SET     t.wRemark = REPLACE(t.wRemark, 'KRW', 'WON')
        FROM    #sTmpList t
        WHERE   wRptSection LIKE '%FXRATE';


		-- Return 
        SELECT  *
        FROM    #sTmpList
        ORDER BY wRptSection ,
                wLineGrp;

        IF OBJECT_ID('tempdb..#sTmpList') IS NOT NULL
            DROP TABLE #sTmpList;
        


    END;
GO
