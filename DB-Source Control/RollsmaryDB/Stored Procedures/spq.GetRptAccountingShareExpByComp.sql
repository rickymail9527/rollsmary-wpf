SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptAccountingShareExpByComp]
    (
      /*
		版面: 會計>各項攤分表
        exec spq.GetRptAccountingShareExpByComp '201510', 'mac01'
		 exec spq.GetRptAccountingShareExpByComp '201804', 'philip02'
	*/@pYearMth AS VARCHAR(6) ,
      @pLocationGrp AS VARCHAR(30)
    )
AS
    BEGIN
		
        SET NOCOUNT ON;

		-- For dbml
      /*  
      DECLARE @rtn TABLE
        (
          wTranType VARCHAR(30) ,
          wGrp VARCHAR(30) ,
          wGrpName NVARCHAR(200) ,
          wGrpSeqNo INT DEFAULT ( 0 ) ,
          wCompNo INT DEFAULT ( 0 ) ,
          wCompName NVARCHAR(200) DEFAULT ( '' ) ,
          wSortSeq INT ,
          wCurrCode VARCHAR(3) ,
          wAmt NUMERIC(18, 6)
        );       
		
      SELECT    *
      FROM      @rtn;
      RETURN;
		*/


        CREATE TABLE #sTmpCurrList
            (
              wCurrCode VARCHAR(3) ,
              wSeqNo INT
            ); 	

        CREATE TABLE #sTmpGrpList
            (
              wGrp VARCHAR(30) ,
              wGrpName NVARCHAR(200) ,
              wTranType VARCHAR(30) ,
              wRefCompNo INT NOT NULL ,
              wCurrCode VARCHAR(3) ,
              wRefRid BIGINT NOT NULL ,
              wSeqNo INT
            ); 		

     
        CREATE TABLE #sTmpTranList
            (
              wTranType VARCHAR(30) ,
              wGrp VARCHAR(30) ,
              wGrpName NVARCHAR(200) ,
              wGrpSeqNo INT DEFAULT ( 0 ) ,
              wCompNo INT DEFAULT ( 0 ) ,
              wCompName NVARCHAR(200) DEFAULT ( '' ) ,
              wSortSeq INT ,
              wCurrCode VARCHAR(3) ,
              wAmt NUMERIC(18, 6)
            ); 	
		
        CREATE TABLE #sTmpDtlList
            (
              wGrp VARCHAR(30) ,
              wGrpName NVARCHAR(200) ,
              wTranType VARCHAR(30) ,
              wCompNo INT ,
              wGrpSeqNo INT ,
              wSeqNo INT ,
              wAmt NUMERIC(18, 6)
            ); 	

        CREATE TABLE #sTmpRollingList
            (
              wCompNo INT NOT NULL ,
              wCompName NVARCHAR(60) ,
              wSeqNo INT ,
              wRolling NUMERIC(18, 6) ,
              wRatio NUMERIC(18, 10) ,
              wRollingDisc NUMERIC(18, 6)
            ); 	


        IF @pLocationGrp = 'mac01'
            BEGIN
		    -- 業務, 海外, 中央及熱線uo 數				(什項 > UO >			"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )			
			-- 業務, 海外, 中央及熱線星悅數				(什項 > 星悅國際 >	"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 業務, 海外, 中央及熱線活力數				(什項 > 活力 >		"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 業務, 海外, 中央及熱線新澳遊數				(什項 > 新澳遊 >		"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 業務, 海外, 中央及熱線中國國際數			(什項 > 中國國際 >   "業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 業務, 海外, 業務, 海外, 中央及熱線好美數	(什項 > 好美 >		"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 業務, 海外, 中央及熱線東瀛遊數				(什項 > 東瀛遊 >		"業務發展/海外/中央" + "hotline" + 上月份差數 + 中央賬房 )
			-- 消費袋									(什項 > 客人數 + 員工數)
			-- 過期M										(圍數 > 已扣過期M(歸股東) +扣過期M(歸公司) ) 
			-- 集團, 中土及業務發展人工					(薪金 > 集團員工(由各館按比例攤分)+ 市場拓展部薪金 (上月數)   )
			-- 集團旅遊收益								(什項 > 旅遊集團收益  > 中央賬房 )
			-- 中央賬房代補佣數							(什項 > 補佣咭 & ZZ61400
			-- 中央賬房代收食額數							(什項 > 中央賬房 > 食額咭 )
			-- 中央賬房代收飛房數							(什項 > 中央賬房 > "尊澳會" +"現金回消費(消1咭)" +即出回消費(消2咭) +"收回前欠飛房(會1咭)" )
            
                DECLARE @sExpDiscount NUMERIC(18, 6)= 0;
		
                WITH    cteAccountingMiscItem
                          AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                        RowID AS wRefRid ,
                                        N'業務, 海外, 中央及熱線' + wItemCName + ( CASE WHEN wItemCd != 'UO' THEN N'數'
                                                                               ELSE ''
                                                                          END ) AS wGrpName ,
                                        wSeqNo
                               FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                               WHERE    wGroup = 'MISC'
                                        AND wType = 'MISC'
                                        AND wItemCd IN ( 'UO', 'STARMOONTRAVEL', 'ENERGYTRAVEL', 'NEWMACTRAVEL', 'CITSTRAVEL', 'HOUMEITRAVEL', 'EGLTRAVEL' )
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                             ),
                        cteAccountingMiscItemGrp
                          AS ( SELECT DISTINCT
                                        wGrp
                               FROM     cteAccountingMiscItem
                             ),
                        cteAccountingExtraComp
                          AS ( SELECT   wGrp ,
                                        wCompNo ,
                                        wCurrCode
                               FROM     dbo.mAccountingAdditionalComp WITH ( NOLOCK ) ,
                                        cteAccountingMiscItemGrp
                               WHERE    wType IN ( 'MISC_DEVDEPT_OVERSEA_CENTRE', 'MISC_HOTLINE', 'DIFFERENCE' )
                                        AND wGroup = 'MISC'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                             ),
                        cteAccountingAdditionalComp
                          AS ( SELECT   wGrp AS wRefGrp ,
                                        wCompNo ,
                                        wCurrCode
                               FROM     cteAccountingExtraComp
                             )
                    INSERT  INTO #sTmpGrpList
                            ( wGrp ,
                              wGrpName ,
                              wTranType ,
                              wRefCompNo ,
                              wCurrCode ,
                              wRefRid ,
                              wSeqNo
			                )
                            SELECT  ami.wGrp ,
                                    ami.wGrpName ,
                                    'HEADER' ,
                                    aac.wCompNo ,
                                    aac.wCurrCode ,
                                    ami.wRefRid ,
                                    ami.wSeqNo + 10
                            FROM    cteAccountingMiscItem ami
                                    INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp;

                INSERT  INTO #sTmpGrpList
                        ( wGrp ,
                          wGrpName ,
                          wTranType ,
                          wRefCompNo ,
                          wCurrCode ,
                          wRefRid ,
                          wSeqNo
					
                        )
                        SELECT  wType + '_GRP' ,
                                N'消費袋' ,
                                'HEADER' ,
                                0 ,
                                'HKD' ,
                                RowID ,
                                20 AS wSeqNo
                                --wSeqNo + 20
                        FROM    dbo.mAccountingMiscItem
                        WHERE   wItemCd IN ( 'CUSTOMERBAG', 'STAFFBAG' )
                                AND wType = 'EXPENSEBAG'
                                AND wGroup = 'MISC'
                                AND wStatus = 'A'
                        UNION
                        SELECT  'SETTLEDEXPIRYIOU_SHARE_GRP' ,
                                N'過期M' ,
                                'HEADER' ,
                                0 ,
                                'HKD' ,
                                RowID ,
                                30 AS wSeqNo
                                --wSeqNo + 30
                        FROM    dbo.mAccountingMiscItem
                        WHERE   wItemCd IN ( 'SETTLEDEXPIRYIOU_SHARE', 'SETTLEDEXPIRYIOU_GROUP' )
                                AND wType = 'SINGLE_COLUMN'
                                AND wGroup = 'MISC'
                                AND wStatus = 'A'
                                AND wLocationGrp = @pLocationGrp;
			
                WITH    cteAddCompList
                          AS (	
						   --集團員工(由各館按比例攤分)
                               SELECT TOP 1
                                        'SALARY_GRP' AS wGrp ,
                                        wCompNo ,
                                        wCurrCode ,
                                        wSortSeq AS wSeqNo
                               FROM     dbo.mAccountingAdditionalComp
                               WHERE    wType = 'OTHER_STAFF_SALARY'
                                        AND wGroup = 'STAFF_SALARY'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                               UNION            
						   -- 市場拓展部薪金
                               SELECT TOP 1
                                        'SALARY_GRP' AS wGrp ,
                                        wCompNo ,
                                        wCurrCode ,
                                        wSortSeq AS wSeqNo
                               FROM     dbo.mAccountingAdditionalComp
                               WHERE    wType = ''
                                        AND wGroup = 'STAFF_SALARY'
                                        AND wStatus = 'A'
                                        AND wCompNo = 1066
                                        AND wLocationGrp = @pLocationGrp
                             ),
                        cteMisItem
                          AS ( SELECT TOP 1
                                        'SALARY_GRP' AS wGrp ,
                                        RowID AS wRefRid
                               FROM     dbo.mAccountingMiscItem
                               WHERE    wItemCd = 'STAFFWAGE1'
                                        AND wType = 'STAFFWAGE'
                                        AND wGroup = 'STAFF_SALARY'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                             )
                    INSERT  INTO #sTmpGrpList
                            ( wGrp ,
                              wGrpName ,
                              wTranType ,
                              wRefCompNo ,
                              wCurrCode ,
                              wRefRid ,
                              wSeqNo
			                )
                            SELECT  emi.wGrp ,
                                    N'集團, 中土及業務發展人工' ,
                                    'HEADER' ,
                                    compLst.wCompNo ,
                                    compLst.wCurrCode ,
                                    emi.wRefRid ,
                                    40 AS wSeqNo
                                    --compLst.wSeqNo + 40
                            FROM    cteMisItem emi
                                    INNER JOIN cteAddCompList compLst ON compLst.wGrp = emi.wGrp;

			 
			    -- 中央賬房
                WITH    cteAccountingMiscItem
                          AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                        RowID AS wRefRid ,
                                        N'集團旅遊收益' AS wGrpName ,
                                        50 AS wSeqNo
										--wSeqNo + 50 AS wSeqNo
                               FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                               WHERE    wGroup = 'MISC'
                                        AND wType = 'MISC'
                                        AND wItemCd = 'TRAVELPROFIT'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                               UNION
                               SELECT   wItemCd + '_GRP' AS wGrp ,
                                        RowID AS wRefRid ,
                                        N'中央賬房代補佣數' AS wGrpName ,
                                        60 AS wSeqNo
                                        --wSeqNo + 60
                               FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                               WHERE    wGroup = 'MISC'
                                        AND wType = 'MISC'
                                        AND wItemCd = 'COMMADJ'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                               UNION
                               SELECT   wItemCd + '_GRP' AS wGrp ,
                                        RowID AS wRefRid ,
                                        N'中央賬房代收食額數' AS wGrpName ,
                                        70 AS wSeqNo
                                        --wSeqNo + 70
                               FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                               WHERE    wGroup = 'MISC'
                                        AND wType = 'MISC'
                                        AND wItemCd = 'EXPCARD'
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                               UNION
                               SELECT   'ROOMTICKET' + '_GRP' AS wGrp ,
                                        RowID AS wRefRid ,
                                        N'中央賬房代收飛房數' AS wGrpName ,
                                        80 AS wSeqNo
                                        --wSeqNo + 80
                               FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                               WHERE    wGroup = 'MISC'
                                        AND wType = 'MISC'
                                        AND wItemCd IN ( 'BTM', 'EXPCARD1', 'EXPCARD2', 'BFROOMEXP' )
                                        AND wStatus = 'A'
                                        AND wLocationGrp = @pLocationGrp
                             ),
                        cteAccountingMiscItemGrp
                          AS ( SELECT DISTINCT
                                        wGrp
                               FROM     cteAccountingMiscItem
                             ),
                        cteCompany
                          AS ( SELECT   wCompNo ,
                                        wCurrCode
                               FROM     dbo.mCompany mc
                               WHERE    mc.wLocationGrp = @pLocationGrp
                                        AND mc.wCompNo = 90
                             )
                    INSERT  INTO #sTmpGrpList
                            ( wGrp ,
                              wGrpName ,
                              wTranType ,
                              wRefCompNo ,
                              wCurrCode ,
                              wRefRid ,
                              wSeqNo
			                )
                            SELECT  ami.wGrp ,
                                    ami.wGrpName ,
                                    'HEADER' ,
                                    95 AS wCompNo ,
                                    'HKD' AS wCurrCode ,
                                    ami.wRefRid ,
                                    ami.wSeqNo
                            FROM    cteAccountingMiscItem ami;
               

                INSERT  INTO #sTmpTranList
                        ( wTranType ,
                          wGrp ,
                          wGrpName ,
                          wGrpSeqNo ,
                          wCompNo ,
                          wCompName ,
                          wSortSeq ,
                          wCurrCode ,
                          wAmt
			            )
                        SELECT  'MAIN' ,
                                grp.wGrp ,
                                grp.wGrpName ,
                                MAX(grp.wSeqNo) AS wSeqNo ,
                                0 ,
                                '' ,
                                0 ,
                                grp.wCurrCode ,
                                SUM(ISNULL(eam.wAmt, 0)) AS wAmt
                        FROM    #sTmpGrpList grp
                                LEFT JOIN dbo.eAccountingMisc eam ON eam.wCompNo = grp.wRefCompNo
                                                                     AND eam.wCurrCode = grp.wCurrCode
                                                                     AND eam.wAccountingMiscItemRid = grp.wRefRid
                                                                     AND eam.wYearMth = @pYearMth
                        GROUP BY grp.wGrp ,
                                grp.wGrpName ,
                                grp.wCurrCode
                        ORDER BY MAX(grp.wSeqNo);
/*
            INSERT  INTO #sTmpTranList
                    ( wGrp ,
                      wGrpName ,
                      wGrpSeqNo ,
                      wCurrCode ,
                      wAmt
		            )
                    SELECT  'CITSTRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線中國國際數' ,
                            15 ,
                            'HKD' ,
                            0.000000
                    UNION ALL
                    SELECT  'COMMADJ_GRP' ,
                            N'中央賬房代補佣數' ,
                            60 ,
                            'HKD' ,
                            2955948.000000
                    UNION ALL
                    SELECT  'EGLTRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線東瀛遊數' ,
                            17 ,
                            'HKD' ,
                            0.000000
                    UNION ALL
                    SELECT  'ENERGYTRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線活力數' ,
                            13 ,
                            'HKD' ,
                            -521550.000000
                    UNION ALL
                    SELECT  'EXPCARD_GRP' ,
                            N'中央賬房代收食額數' ,
                            70 ,
                            'HKD' ,
                            1198299.000000
                    UNION ALL
                    SELECT  'EXPENSEBAG_GRP' ,
                            N'消費袋' ,
                            20 ,
                            'HKD' ,
                            -20300241.000000
                    UNION ALL
                    SELECT  'HOUMEITRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線好美數' ,
                            16 ,
                            'HKD' ,
                            0.000000
                    UNION ALL
                    SELECT  'NEWMACTRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線新澳遊數' ,
                            14 ,
                            'HKD' ,
                            0.000000
                    UNION ALL
                    SELECT  'ROOMTICKET_GRP' ,
                            N'中央賬房代收飛房數' ,
                            80 ,
                            'HKD' ,
                            6388156.000000
                    UNION ALL
                    SELECT  'SALARY_GRP' ,
                            N'集團, 中土及業務發展人工' ,
                            40 ,
                            'HKD' ,
                            -14418893.000000
                    UNION ALL
                    SELECT  'SETTLEDEXPIRYIOU_SHARE_GRP' ,
                            N'過期M' ,
                            30 ,
                            'HKD' ,
                            -6939500.000000
                    UNION ALL
                    SELECT  'STARMOONTRAVEL_GRP' ,
                            N'業務, 海外, 中央及熱線星悅國際數' ,
                            12 ,
                            'HKD' ,
                            -120800.000000
                    UNION ALL
                    SELECT  'TRAVELPROFIT_GRP' ,
                            N'集團旅遊收益' ,
                            50 ,
                            'HKD' ,
                            -3908232.000000
                    UNION ALL
                    SELECT  'UO_GRP' ,
                            N'業務, 海外, 中央及熱線UO數' ,
                            11 ,
                            'HKD' ,
                            -15089715.000000; 

            UPDATE  t
            SET     t.wTranType = 'MAIN' ,
                    t.wSortSeq = 0
            FROM    #sTmpTranList t;  */


				
			-- 賬房包佣+消費折現沉殿數
                SELECT  @sExpDiscount = ISNULL(eam.wAmt, 0)
                FROM    dbo.mAccountingMiscItem ami
                        LEFT JOIN dbo.eAccountingMisc eam ON eam.wAccountingMiscItemRid = ami.RowID
                WHERE   wItemCd = 'CAGE_EXPDISCOUNT'
                        AND wGroup = 'EXPENSE'
                        AND ami.wStatus = 'A'
                        AND wLocationGrp = @pLocationGrp;
            
			--Test                 
         --   SET @sExpDiscount = -1315763157;
			
                INSERT  INTO #sTmpTranList
                        ( wTranType ,
                          wGrp ,
                          wGrpName ,
                          wGrpSeqNo ,
                          wCompNo ,
                          wCompName ,
                          wSortSeq ,
                          wCurrCode ,
                          wAmt
			            )
                        SELECT  'MAIN' ,
                                'EXPDISCOUNT_GRP' ,
                                N'賬房包佣+消費折現沉殿數' ,
                                100 ,
                                0 ,
                                '' ,
                                0 ,
                                'HKD' ,
                                @sExpDiscount;

			-- Rolling
                WITH    cteRolling
                          AS ( SELECT   mc.wCompNo ,
                                        CAST(SUM(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) AS NUMERIC(18, 6)) AS wRolling
                               FROM     dbo.eRollTranDtl rd WITH ( NOLOCK )
                                        INNER JOIN eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                                        INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
                               WHERE    mc.wLocationGrp = @pLocationGrp
                                        AND rr.wRollRatio <> 0
                                        AND rd.wYear + rd.wMonth = @pYearMth
                                        AND ( rt.wShowType = 'E'
                                              OR wShowType IS NULL
                                              OR rt.wShowType = ''
                                            )
                               GROUP BY mc.wCompNo
                             ),
                        cteRollingTotal
                          AS ( SELECT   0 AS wCompNo ,
                                        SUM(wRolling) AS wRolling
                               FROM     cteRolling
                             ),
                        cteRollingRatio
                          AS ( SELECT   r.wCompNo ,
                                        ROUND(r.wRolling / 10000, 4) AS wRolling ,
                                        CAST(( CASE WHEN tt.wRolling != 0 THEN r.wRolling / tt.wRolling
                                                    ELSE 0
                                               END ) AS NUMERIC(18, 10)) AS wRatio ,
                                        ( ( CASE WHEN tt.wRolling != 0 THEN ( r.wRolling / tt.wRolling ) * @sExpDiscount
                                                 ELSE 0
                                            END ) ) AS wRollingDisc
                               FROM     cteRolling r ,
                                        cteRollingTotal tt
                             )
                    INSERT  INTO #sTmpRollingList
                            ( wCompNo ,
                              wCompName ,
                              wSeqNo ,
                              wRolling ,
                              wRatio ,
                              wRollingDisc						  
                            )
                            SELECT  r.wCompNo ,
                                    mc.wCName AS wCompName ,
                                    mc.wSortSeq ,
                                    r.wRolling ,
                                    r.wRatio ,
                                    r.wRollingDisc
                            FROM    cteRollingRatio r
                                    INNER JOIN dbo.mCompany mc ON mc.wCompNo = r.wCompNo
                            ORDER BY mc.wSortSeq;
			
                INSERT  INTO #sTmpTranList
                        ( wTranType ,
                          wGrp ,
                          wGrpName ,
                          wGrpSeqNo ,
                          wCompNo ,
                          wCompName ,
                          wSortSeq ,
                          wCurrCode ,
                          wAmt
			            )
                        SELECT  'SUB-MAIN' ,
                                'ROLLING' AS wGrp ,
                                N'A轉碼數(萬)' AS wGrpName ,
                                100 AS wGrpSeqNo ,
                                r.wCompNo ,
                                r.wCompName ,
                                r.wSeqNo AS wSortSeq ,
                                'HKD' ,
                                r.wRolling
                        FROM    #sTmpRollingList r
                        UNION ALL
                        SELECT  'SUB-MAIN' ,
                                'ROLLING_RATIO' AS wGrp ,
                                N'A轉碼數(萬)' AS wGrpName ,
                                105 AS wGrpSeqNo ,
                                r.wCompNo ,
                                r.wCompName ,
                                r.wSeqNo AS wSortSeq ,
                                'HKD' ,
                                r.wRatio * 100000000		-- 為了計算準確D, 乘大它 
                        FROM    #sTmpRollingList r
                        UNION ALL
                        SELECT  'SUB-MAIN' ,
                                'ROLLING_DISC' AS wGrp ,
                                '' AS wGrpName ,
                                103 AS wGrpSeqNo ,
                                r.wCompNo ,
                                r.wCompName ,
                                r.wSeqNo AS wSortSeq ,
                                'HKD' ,
                                ( r.wRollingDisc ) AS wAmt
                        FROM    #sTmpRollingList r
                        UNION ALL
                        SELECT  'EXPBYCOMP' ,
                                tr.wGrp ,
                                '' ,
                                tr.wGrpSeqNo ,
                                r.wCompNo ,
                                r.wCompName ,
                                r.wSeqNo ,
                                'HKD' ,
                                ( r.wRatio ) * tr.wAmt
                        FROM    #sTmpRollingList r ,
                                #sTmpTranList tr
                        WHERE   tr.wTranType = 'MAIN'; 

            --SELECT  *
            --FROM    #sTmpTranList;
            END;
        ELSE
            IF @pLocationGrp = 'philip02'
                BEGIN
            -- 集團員工薪金				(會計各館薪金記錄 > 集團員工 >   總數)		 
			-- 消費袋					(會計什項管理 > 會計消費袋(公司數) + "馬消1咭 (附件5) 澳門卡4 (附件5)" + 收回前欠飛房 + 會計消費袋(員工數) +  即出回消費   )
			-- 集團承担太旅盈/虧數		(會計什項管理 > 集團承担 > 旅遊集團收益)
			-- 集團承担UO數				(會計什項管理 > 集團承担 > UO數)
			-- 集團承担補佣數				(會計什項管理 > 集團承担 > 補佣5 (馬)ZZ61400 附件6)
			-- 過期M						(會計什項管理 > 集團承担 > 已扣過期M(歸股東) + 扣過期M(歸公司)  )
			-- 包佣數					(會計什項管理 > 集團承担 > 過期M)


                    INSERT  INTO #sTmpCurrList
                            ( wCurrCode ,
                              wSeqNo
                            )
                            SELECT  'PHP' AS wCurrCode ,
                                    1 AS wSeqNo
                            UNION
                            SELECT  'HKD' AS wCurrCode ,
                                    2 AS wSeqNo
                            UNION
                            SELECT  'CNY' AS wCurrCode ,
                                    3 AS wSeqNo
                            UNION
                            SELECT  'TWD' AS wCurrCode ,
                                    4 AS wSeqNo;

                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'集團員工薪金' AS wGrpName ,
                                            wSeqNo ,
                                            'PHP' AS wCurrCode
                                   FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                                   WHERE    wGroup = 'STAFF_SALARY'
                                            AND wType = 'SALARY_PHP'
                                   -- AND wItemCd IN ( 'SALARY_PHP' )
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'STAFF' )
                                            AND wGroup = 'INCOME'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'SALARY' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 10
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp;
					--集團員工薪金
                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'集團員工薪金' AS wGrpName ,
                                            wSeqNo ,
                                            'HKD' AS wCurrCode
                                   FROM     dbo.mAccountingMiscItem WITH ( NOLOCK )
                                   WHERE    wGroup = 'STAFF_SALARY'
                                            AND wType = 'SALARY_HKD'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'COMP_LINDA' )
                                            AND wGroup = 'STAFF_SALARY'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'SALARY' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp;

			
		
					--消費袋
                    WITH    cteCurrList
                              AS ( SELECT   wCurrCode
                                   FROM     #sTmpCurrList
                                 ),
                            cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'消費袋' AS wGrpName ,
                                            wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem WITH ( NOLOCK ) ,
                                            cteCurrList
                                   WHERE    wItemCd IN ( 'EXPCARD_MANILA_MACAU', 'COMPBAG', 'STAFFBAG', 'BFROOMTICKEXP', 'EXPCARD2' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'PAID_BY_COMP' )
                                            AND wGroup = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'EXPENSEBAG' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 20
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp
                                                                                      AND aac.wCurrCode = ami.wCurrCode;
					--集團承担太旅盈/虧數 
                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'集團承担太旅盈/虧數' AS wGrpName ,
                                            m.wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem m WITH ( NOLOCK ) ,
                                            #sTmpCurrList cu
                                   WHERE    wItemCd IN ( 'TRAVELPROFIT' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'PAID_BY_COMP' )
                                            AND wGroup = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'TRAVEL' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 30
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp
                                                                                      AND aac.wCurrCode = ami.wCurrCode;
			
					--集團承担UO數
                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'集團承担UO數' AS wGrpName ,
                                            m.wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem m WITH ( NOLOCK ) ,
                                            #sTmpCurrList cu
                                   WHERE    wItemCd IN ( 'UO' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'PAID_BY_COMP' )
                                            AND wGroup = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'UO' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 40
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp
                                                                                      AND aac.wCurrCode = ami.wCurrCode;
					
					--集團承担補佣數 
                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'集團承担補佣數' AS wGrpName ,
                                            m.wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem m WITH ( NOLOCK ) ,
                                            #sTmpCurrList
                                   WHERE    wItemCd IN ( 'COMMADJ' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'PAID_BY_COMP' )
                                            AND wGroup = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'COMMADJ' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 50
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp
                                                                                      AND aac.wCurrCode = ami.wCurrCode;
			

					--過期M
                    WITH    cteCurrList
                              AS ( SELECT   'PHP' AS wCurrCode
                                 ),
                            cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'過期M' AS wGrpName ,
                                            wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem WITH ( NOLOCK ) ,
                                            cteCurrList
                                   WHERE    wItemCd IN ( 'SETTLEDEXPIRYIOU_SHARE', 'SETTLEDEXPIRYIOU_GROUP' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'SINGLE_COLUMN'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            0 AS wCompNo ,
                                            mii.wCurrCode
                                   FROM     cteAccountingMiscItemGrp mii
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'SETTLEDEXPIRYIOU' ,
                                        0 AS wCompNo ,
                                        'PHP' AS wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 60
                                FROM    cteAccountingMiscItem ami;
			

				--包佣數 
                    WITH    cteAccountingMiscItem
                              AS ( SELECT   wItemCd + '_GRP' AS wGrp ,
                                            RowID AS wRefRid ,
                                            N'包佣數' AS wGrpName ,
                                            m.wSeqNo ,
                                            wCurrCode
                                   FROM     dbo.mAccountingMiscItem m WITH ( NOLOCK ) ,
                                            #sTmpCurrList
                                   WHERE    wItemCd IN ( 'COMMISSION' )
                                            AND wGroup = 'MISC'
                                            AND wType = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingMiscItemGrp
                              AS ( SELECT DISTINCT
                                            wGrp ,
                                            wCurrCode
                                   FROM     cteAccountingMiscItem
                                 ),
                            cteAccountingExtraComp
                              AS ( SELECT   wGrp ,
                                            wCompNo ,
                                            maa.wCurrCode
                                   FROM     dbo.mAccountingAdditionalComp maa WITH ( NOLOCK )
                                            INNER JOIN cteAccountingMiscItemGrp mii ON mii.wCurrCode = maa.wCurrCode
                                   WHERE    wType IN ( 'PAID_BY_COMP' )
                                            AND wGroup = 'MISC'
                                            AND wStatus = 'A'
                                            AND wLocationGrp = @pLocationGrp
                                 ),
                            cteAccountingAdditionalComp
                              AS ( SELECT   wGrp AS wRefGrp ,
                                            wCompNo ,
                                            wCurrCode
                                   FROM     cteAccountingExtraComp
                                 )
                        INSERT  INTO #sTmpGrpList
                                ( wGrp ,
                                  wGrpName ,
                                  wTranType ,
                                  wRefCompNo ,
                                  wCurrCode ,
                                  wRefRid ,
                                  wSeqNo
			                    )
                                SELECT  ami.wGrp ,
                                        ami.wGrpName ,
                                        'COMMISSION' ,
                                        aac.wCompNo ,
                                        aac.wCurrCode ,
                                        ami.wRefRid ,
                                        ami.wSeqNo + 60
                                FROM    cteAccountingMiscItem ami
                                        INNER JOIN cteAccountingAdditionalComp aac ON aac.wRefGrp = ami.wGrp
                                                                                      AND aac.wCurrCode = ami.wCurrCode;



                    INSERT  INTO #sTmpTranList
                            ( wTranType ,
                              wGrp ,
                              wGrpName ,
                              wGrpSeqNo ,
                              wCompNo ,
                              wCompName ,
                              wSortSeq ,
                              wCurrCode ,
                              wAmt
			                )
                            SELECT  'MAIN_TITLE' ,
                                    grp.wTranType ,
                                    grp.wGrpName ,
                                    MAX(grp.wSeqNo) AS wSeqNo ,
                                    0 ,
                                    '' ,
                                    0 ,
                                    '' AS wCurrCode ,
                                    0 AS wAmt
                            FROM    #sTmpGrpList grp
                            GROUP BY grp.wTranType ,
                                    grp.wGrpName
                            UNION
                            SELECT  'MAIN' ,
                                    grp.wTranType ,
                                    grp.wGrpName ,
                                    MAX(grp.wSeqNo) AS wSeqNo ,
                                    0 ,
                                    '' ,
                                    0 ,
                                    grp.wCurrCode ,
                                    SUM(ISNULL(eam.wAmt, 0)) AS wAmt
                            FROM    #sTmpGrpList grp
                                    LEFT JOIN dbo.eAccountingMisc eam ON eam.wCompNo = grp.wRefCompNo
                                                                         AND eam.wCurrCode = grp.wCurrCode
                                                                         AND eam.wAccountingMiscItemRid = grp.wRefRid
                                                                         AND eam.wYearMth = @pYearMth
                            GROUP BY grp.wTranType ,
                                    grp.wGrpName ,
                                    grp.wCurrCode
                            ORDER BY MAX(grp.wSeqNo);

					
                    WITH    cteCurrList
                              AS ( SELECT   'HKD' AS wCurrCode ,
                                            1 AS wFxRateDivide
                                   UNION
                                   SELECT   REPLACE(mamm.wItemCd, '_TO_HKD', '') AS wCurrCode ,
                                            eam.wAmt AS wFxRateDivide
                                   FROM     dbo.mAccountingMiscItem mamm
                                            INNER JOIN dbo.eAccountingMisc eam ON eam.wAccountingMiscItemRid = mamm.RowID
                                   WHERE    mamm.wType = 'CURRENCY'
                                            AND mamm.wGroup = 'EXPENSE'
                                            AND eam.wYearMth = @pYearMth
                                 ),
                            cteRolling
                              AS ( SELECT   mc.wCompNo ,
                                            SUM(CASE WHEN rt.wShowType = 'E'
                                                          OR wShowType IS NULL
                                                          OR rt.wShowType = '' THEN rd.wRolling / cu.wFxRateDivide
                                                     ELSE 0
                                                END) AS wRolling_A ,
                                            SUM(CASE WHEN rt.wShowType != 'E'
                                                          AND wShowType IS NOT NULL
                                                          AND rt.wShowType != '' THEN rd.wRolling / cu.wFxRateDivide
                                                     ELSE 0
                                                END) AS wRolling_B
                                   FROM     dbo.eRollTranDtl rd WITH ( NOLOCK )
                                            INNER JOIN eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                                            INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = rd.wCompNo
                                            INNER JOIN cteCurrList cu ON cu.wCurrCode = rd.wCurrCode
                                   WHERE    mc.wLocationGrp IN ( 'philip01', 'philip02' )
                                            AND rd.wYear + rd.wMonth = @pYearMth
                                   GROUP BY mc.wCompNo
                                 ),
                            cteAllRolling
                              AS ( SELECT   r.wCompNo ,
                                            ( ROUND(SUM(r.wRolling_A / 10000), 0) + ROUND(SUM(r.wRolling_B / 10000), 0) / 2 ) AS wRolling
                                   FROM     cteRolling r
                                   GROUP BY r.wCompNo
                                 ),
                            cteRollingGrp
                              AS ( SELECT   CASE WHEN wCompNo = 34 THEN 33
                                                 ELSE wCompNo
                                            END AS wCompNo ,
                                            wRolling
                                   FROM     cteAllRolling
                                 ),
                            cteRollingHKD
                              AS ( SELECT   r.wCompNo ,
                                            SUM(wRolling) AS wRolling
                                   FROM     cteRollingGrp r
                                   GROUP BY r.wCompNo
                                 ),
                            cteTotalRolling
                              AS ( SELECT   SUM(wRolling) AS wTotalRolling
                                   FROM     cteRollingHKD
                                 )
                        INSERT  INTO #sTmpRollingList
                                ( wCompNo ,
                                  wCompName ,
                                  wRolling ,
                                  wRatio
                                )
                                SELECT  r.wCompNo ,
                                        '' ,
                                        wRolling ,
                                        CAST(( CAST(wRolling AS NUMERIC(18, 10)) / wTotalRolling ) AS NUMERIC(18, 10))
                                FROM    cteRollingHKD r ,
                                        cteTotalRolling t;

					
					-- Insert Empty Rolling by Company					
                    INSERT  INTO #sTmpRollingList
                            ( wCompNo ,
                              wCompName ,
                              wRolling ,
                              wRatio
                            )
                            SELECT  mc.wCompNo ,
                                    mc.wCName ,
                                    0 ,
                                    0
                            FROM    dbo.mCompany mc
                                    LEFT JOIN #sTmpRollingList t ON t.wCompNo = mc.wCompNo
                            WHERE   mc.wLocationGrp IN ( 'philip01', 'philip02' )
                                    AND mc.wStatus = 'A'
                                    AND mc.wCompNo NOT IN ( 34, 38, 41, 96, 97 )
                                    AND t.wCompNo IS NULL; 

                    INSERT  INTO #sTmpTranList
                            ( wTranType ,
                              wGrp ,
                              wGrpName ,
                              wGrpSeqNo ,
                              wCompNo ,
                              wCompName ,
                              wSortSeq ,
                              wCurrCode ,
                              wAmt
                            )
                            SELECT  'DTL_ROLLING' ,
                                    g.wGrp ,
                                    g.wGrpName ,
                                    g.wGrpSeqNo ,
                                    r.wCompNo ,
                                    '' ,
                                    0 ,
                                    g.wCurrCode ,
                                    r.wRatio * g.wAmt
                            FROM    #sTmpRollingList r ,
                                    #sTmpTranList g
                            WHERE   wTranType != 'MAIN_TITLE';
				
					


                    INSERT  INTO #sTmpTranList
                            ( wTranType ,
                              wGrp ,
                              wGrpName ,
                              wGrpSeqNo ,
                              wCompNo ,
                              wCompName ,
                              wSortSeq ,
                              wCurrCode ,
                              wAmt
                            )
                            SELECT  'DTL_ROLLING_TOTAL' ,
                                    'ROLLING_TOTAL' ,
                                    N'HKD轉碼數(萬)' + CHAR(13) + 'A100%+B50%' ,
                                    0 AS wGrpSeqNo ,
                                    0 AS wCompNo ,
                                    '' ,
                                    0 ,
                                    'HKD' ,
                                    ISNULL(SUM(r.wRolling), 0)
                            FROM    #sTmpRollingList r; 

                    UPDATE  t
                    SET     t.wCompName = CASE WHEN mc.wCompNo = 33 THEN N'晨麗'
                                               ELSE mc.wCName
                                          END ,
                            t.wSortSeq = mc.wSortSeq
                    FROM    #sTmpTranList t
                            INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo
                    WHERE   t.wTranType = 'DTL_ROLLING';

			
                    INSERT  INTO #sTmpTranList
                            ( wTranType ,
                              wGrp ,
                              wGrpName ,
                              wGrpSeqNo ,
                              wCompNo ,
                              wCompName ,
                              wSortSeq ,
                              wCurrCode ,
                              wAmt
                            )
                            SELECT  'DTL_CURRENCY' ,
                                    '' ,
                                    '' ,
                                    0 AS wGrpSeqNo ,
                                    0 AS wCompNo ,
                                    '' ,
                                    wSeqNo ,
                                    wCurrCode ,
                                    0
                            FROM    #sTmpCurrList; 

                    INSERT  INTO #sTmpTranList
                            ( wTranType ,
                              wGrp ,
                              wGrpName ,
                              wGrpSeqNo ,
                              wCompNo ,
                              wCompName ,
                              wSortSeq ,
                              wCurrCode ,
                              wAmt
                            )
                            SELECT  'DTL_ROLLING_BY_COMP' ,
                                    '' ,
                                    '' ,
                                    0 AS wGrpSeqNo ,
                                    wCompNo ,
                                    '' ,
                                    0 AS wSeqNo ,
                                    'HKD' ,
                                    wRolling
                            FROM    #sTmpRollingList
                            UNION
                            SELECT  'DTL_ROLL_RATIO_BY_COMP' ,
                                    '' ,
                                    '' ,
                                    0 AS wGrpSeqNo ,
                                    wCompNo ,
                                    '' ,
                                    0 AS wSeqNo ,
                                    'HKD' ,
                                    wRatio * 100000000		-- 為了計算準確D, 乘大它 
                            FROM    #sTmpRollingList;
                END;

		-- Return 
        SELECT  *
        FROM    #sTmpTranList
        ORDER BY wTranType ,
                wGrpSeqNo;


        IF OBJECT_ID('tempdb..#sTmpTranList') IS NOT NULL
            DROP TABLE #sTmpTranList;      
     -- IF OBJECT_ID('tempdb..#sTmpList') IS NOT NULL
      --  DROP TABLE #sTmpList;
        IF OBJECT_ID('tempdb..#sTmpDtlList') IS NOT NULL
            DROP TABLE #sTmpDtlList;
        IF OBJECT_ID('tempdb..#sTmpGrpList') IS NOT NULL
            DROP TABLE #sTmpGrpList;
        IF OBJECT_ID('tempdb..#sTmpRollingList') IS NOT NULL
            DROP TABLE #sTmpRollingList;
        IF OBJECT_ID('tempdb..#sTmpCurrList') IS NOT NULL
            DROP TABLE #sTmpCurrList;
    END;

	
GO
