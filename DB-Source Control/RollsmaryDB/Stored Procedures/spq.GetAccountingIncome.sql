SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [spq].[GetAccountingIncome]
    (
      /*
		版面: 會計什項記錄
		exec spq.GetAccountingIncome '', 'INCOME', '201802','A', 'N'
		exec spq.GetAccountingIncome 'mac01', 'INCOME', '201510','A', 'N'
		exec spq.GetAccountingIncome 'mac01', 'INCOME', '201804','A', 'N'
		exec spq.GetAccountingIncome 'philip02','INCOME', '201802','A'
		exec spq.GetAccountingIncome 'mac01', 'CENTRE_SUPPORT', '201804','A'	, 'Y'
		exec spq.GetAccountingIncome 'philip02', 'CENTRE_SUPPORT', '201804','A'		
		exec spq.GetAccountingIncome 'mac01', 'INCOME_DIVIDEND', '201802','A'		
		exec spq.GetAccountingIncome 'kor01',  '201802','A'
		exec spq.GetAccountingIncome 'mac01',  '201801','A'

	*/@pLocationGrp VARCHAR(30) ,
      @pGroup VARCHAR(30) ,
      @pYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' ,
      @pIsReport CHAR(1) = 'N'      
	)
AS
    BEGIN
        SET NOCOUNT ON;      
        
	--DBML
	/*
        DECLARE @rtn TABLE
            (
              RowID BIGINT NOT  NULL ,
              wYearMth VARCHAR(6) ,
              wLocationGrp VARCHAR(15) ,
              wCompNo INT NOT NULL ,
              wCompName NVARCHAR(100) NOT NULL ,
              wSortSeq INT NOT NULL ,
              wAccountingIncomeItemRid BIGINT NOT NULL ,
              wAccountingIncomeItemCd VARCHAR(30) NOT NULL ,
              wAccountingIncomeItemType VARCHAR(30) NOT NULL ,
              wAccountingIncomeItemGroup VARCHAR(30) NOT NULL ,
              wCurrCode VARCHAR(3) NOT NULL ,
              wAmt  DECIMAL(18, 6) NOT NULL ,
              wStatus CHAR(1) ,
              wCrtBy BIGINT NOT NULL ,
              wCrtDt DATETIME2(7) ,
              wUpdby BIGINT NOT NULL ,
              wUpdDt DATETIME2(7) ,
              RecordState VARCHAR(1) NOT NULL
            );
        SELECT  *
        FROM    @rtn r;
        RETURN;
	*/	
		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;   
		
			
        WITH    cteCompanyLstByPhilip
                  AS ( SELECT   mc.wLocationGrp ,
                                mc.wCompNo ,
                                mc.wCName AS wCompName ,
                                mc.wSortSeq ,
                                mc.wCurrCode ,
                                '' AS wType
                       FROM     dbo.mCompany mc
                       WHERE    mc.wLocationGrp = 'philip02'
                                AND mc.wCompNo NOT IN ( 96, 97, 41, 38 )
                                AND mc.wStatus = 'A'
                       UNION
                       SELECT   'philip02' AS wLocationGrp ,
                                m.wCompNo ,
                                m.wCName AS wCompName ,
                                400 AS wSortSeq ,
                                m.wCurrCode ,
                                '' AS wType
                       FROM     dbo.mCompany m
                       WHERE    m.wLocationGrp = 'philip01'
                                AND m.wStatus = 'A'
                                AND m.wCompNo = 30
                     ),
                cteCompanyLst
                  AS ( SELECT   mc.wLocationGrp ,
                                mc.wCompNo ,
                                mc.wCName AS wCompName ,
                                mc.wSortSeq ,
                                mc.wCurrCode ,
                                '' AS wType
                       FROM     dbo.mCompany mc
                       WHERE    mc.wLocationGrp = @pLocationGrp
                                AND mc.wLocationGrp != 'philip02'
                                AND mc.wStatus = 'A'
                                AND ( @pGroup != 'CENTRE_SUPPORT'
                                      OR ( @pGroup = 'CENTRE_SUPPORT'
                                           AND mc.wCompNo NOT IN ( 62, 95, 60, 22, 26, 24, 19, 15 )
                                         )
                                    )
                       UNION
                       SELECT TOP 1
                                b.wLocationGrp ,
                                0 AS wCompNo ,
                                '' AS wCompName ,
                                0 AS wSortSeq ,
                                b.wCurrCode ,
                                '' AS wType
                       FROM     dbo.mCompany b
                       WHERE    b.wLocationGrp = @pLocationGrp
                                AND b.wStatus = 'A'
                       UNION
                       SELECT   ph.wLocationGrp ,
                                ph.wCompNo ,
                                ph.wCompName ,
                                ph.wSortSeq ,
                                ph.wCurrCode ,
                                ph.wType
                       FROM     cteCompanyLstByPhilip ph
                       WHERE    ph.wLocationGrp = @pLocationGrp
                       UNION
                       SELECT   adc.wLocationGrp ,
                                adc.wCompNo ,
                                adc.wCompCName AS wCompName ,
                                adc.wSortSeq ,
                                adc.wCurrCode ,
                                adc.wType
                       FROM     dbo.mAccountingAdditionalComp adc
                       WHERE    ( adc.wLocationGrp = @pLocationGrp
                                  OR adc.wLocationGrp = ''
                                )
                                AND adc.wGroup = 'INCOME'
                                AND adc.wStatus = 'A'
                                AND adc.wEffectYearMth <= @pYearMth
                                AND ( adc.wExpiryYearMth = ''
                                      OR adc.wExpiryYearMth >= @pYearMth
                                    )
                     ),
                cteAccountingIncome
                  AS ( SELECT   ISNULL(acIncome.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                CASE WHEN aii.wType = 'TIPS_WATER' THEN ''
                                     ELSE @pLocationGrp
                                END AS wLocationGrp ,
                                ( CASE WHEN @pLocationGrp = 'mac01'
                                            AND aii.wType = 'SALARY' THEN 0
                                       WHEN @pLocationGrp = 'philip02'
                                            AND aii.wType = 'SALARY' THEN 0
                                       ELSE mc.wCompNo
                                  END ) AS wCompNo ,
                                ( CASE WHEN @pLocationGrp = 'mac01'
                                            AND aii.wType = 'SALARY' THEN aii.wItemCName
                                       WHEN @pLocationGrp = 'philip02'
                                            AND aii.wType = 'SALARY' THEN aii.wItemCName
                                       ELSE mc.wCompName
                                  END ) AS wCompName ,
                                mc.wSortSeq ,
                                aii.RowID AS wAccountingIncomeItemRid ,
                                aii.wItemCd AS wAccountingIncomeItemCd ,
                                aii.wType AS wAccountingIncomeItemType ,
                                aii.wGroup AS wAccountingIncomeItemGroup ,
                                mc.wCurrCode ,
                                ISNULL(acIncome.wAmt, 0) AS wAmt ,
                                ISNULL(acIncome.wStatus, 'A') AS wStatus ,
                                ISNULL(acIncome.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acIncome.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acIncome.wUpdby, 0) AS wUpdby ,
                                ISNULL(acIncome.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                ( CASE WHEN ( aii.wType = 'WINLOSS'
                                              AND mc.wCompNo >= 1003
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'TIPS'
                                              AND mc.wType IN ( 'MEMBERDEPT', 'DRIVER', 'SUPPORT_FREQ', 'NOSUPPORT_FREQ', 'VIP', 'CRMDEPT', 'GROUP' )
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'CARD'
                                              AND mc.wType IN ( 'DRIVER', 'SUPPORT_FREQ', 'NOSUPPORT_FREQ', 'VIP', 'GROUP' )
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'TIPS_DISTRIBUTE'
                                              AND @pLocationGrp = 'mac01'
                                              AND mc.wType IN ( 'DRIVER', 'SUPPORT_FREQ', 'NOSUPPORT_FREQ' )
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'TIPS_DISTRIBUTE'
                                              AND @pLocationGrp = 'philip02'
                                              AND mc.wType IN ( 'VIP', 'GROUP' )
                                            ) THEN 'N'
                                       WHEN ( aii.wType IN ( 'EXPENSECARD' )
                                              AND ( mc.wCompNo < 1003
                                                    OR mc.wType = 'DRIVER'
                                                    OR mc.wType = 'SUPPORT_FREQ'
                                                    OR mc.wType = 'NOSUPPORT_FREQ'
                                                    OR mc.wType = 'CRMDEPT'
                                                    OR mc.wType = 'VIP'
                                                    OR mc.wType = 'GROUP'
                                                  )
                                            ) THEN 'N'
                                       WHEN ( aii.wType IN ( 'WYNN_POINT_COMM' )
                                              AND mc.wType != 'MEMBERDEPT'
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'WINLOSS_DIVIDENDS'
                                              AND @pLocationGrp = 'mac01'
                                              AND ( mc.wCompNo != 10
                                                    AND mc.wCompNo != 21
                                                    AND mc.wCompNo != 29
                                                    AND mc.wType != 'DRIVER'
                                                  )
                                            ) THEN 'N'
                                       WHEN ( aii.wType IN ( 'DIVIDENDS' )
                                              AND mc.wCompNo >= 1003
                                              AND mc.wType != 'GROUP'
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'TIPS_WATER'
                                              AND ( mc.wCompNo != 1006
                                                    AND mc.wCompNo != 1007
                                                    AND mc.wCompNo != 1008
                                                  )
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'TIPS_WATER_FREQ'
                                              AND mc.wCompNo >= 1003
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'SALARY'
                                              AND @pLocationGrp = 'mac01'
                                              AND mc.wCompNo != 0
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'SALARY'
                                              AND @pLocationGrp = 'philip02'
                                              AND mc.wCompNo != 0
                                            ) THEN 'N'
                                       WHEN ( aii.wType != 'SALARY'
                                              AND mc.wCompNo = 0
                                            ) THEN 'N'
                                       WHEN ( aii.wType = 'SINGLE_COLUMN'
                                              AND mc.wCompNo > 0
                                            ) THEN 'N'
                                       ELSE 'Y'
                                  END ) AS wIsShow
                       FROM     dbo.mAccountingIncomeItem aii
                                INNER JOIN cteCompanyLst mc ON mc.wLocationGrp = aii.wLocationGrp
                                LEFT JOIN dbo.eAccountingIncome AS acIncome ON acIncome.wAccountingIncomeItemRid = aii.RowID
                                                                               AND acIncome.wCompNo = mc.wCompNo
                                                                               AND acIncome.wCurrCode = mc.wCurrCode
                                                                               AND ( acIncome.wYearMth = @pYearMth )
                                                                               AND ( acIncome.wStatus = @pStatus
                                                                                     OR @pStatus = ''
                                                                                   )
                       WHERE    aii.wStatus = 'A'
                                AND ( aii.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                                AND aii.wEffectYearMth <= @pYearMth
                                AND ( aii.wExpiryYearMth = ''
                                      OR aii.wExpiryYearMth >= @pYearMth
                                    )
                                AND ( mc.wLocationGrp = @pLocationGrp
                                      OR mc.wLocationGrp = ''
                                    )
                       UNION ALL
                       SELECT   ISNULL(acIncome.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                '' AS wLocationGrp ,
                                ISNULL(acIncome.wCompNo, 0) AS wCompNo ,
                                CASE WHEN aii.wItemCd IN ( 'CAGE_CENTRE_OVERSEA_CARD', 'VIP_OVERSEA_TOUR' ) THEN aii.wItemCName
                                     ELSE ''
                                END AS wCompName ,
                                aii.wSeqNo AS wSortSeq ,
                                aii.RowID AS wAccountingIncomeItemRid ,
                                aii.wItemCd AS wAccountingIncomeItemCd ,
                                aii.wType AS wAccountingIncomeItemType ,
                                aii.wGroup AS wAccountingIncomeItemGroup ,
                                ISNULL(acIncome.wCurrCode, 'HKD') AS wCurrCode ,
								
								-- 公司儲備股(舊有馬尼拉儲備50股) default Value
                                CASE WHEN @pGroup = 'INCOME'
                                          AND aii.wItemCd = 'COMPANY_RESERVE_DIVIDENDS'
                                          AND acIncome.wAmt IS NULL THEN 50
                                     ELSE ISNULL(acIncome.wAmt, 0)
                                END AS wAmt ,
                                ISNULL(acIncome.wStatus, 'A') AS wStatus ,
                                ISNULL(acIncome.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acIncome.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acIncome.wUpdby, 0) AS wUpdby ,
                                ISNULL(acIncome.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                CASE WHEN @pGroup IN ( 'INCOME', 'CENTRE_SUPPORT' ) THEN 'Y'
                                     ELSE 'N'
                                END AS wIsShow
                       FROM     dbo.mAccountingIncomeItem aii
                                LEFT JOIN dbo.eAccountingIncome AS acIncome ON acIncome.wAccountingIncomeItemRid = aii.RowID
                                                                               AND acIncome.wCompNo = 0
                                                                               AND ( acIncome.wYearMth = @pYearMth )
                                                                               AND ( acIncome.wStatus = @pStatus
                                                                                     OR @pStatus = ''
                                                                                   )
                       WHERE    aii.wStatus = 'A'
                                AND aii.wType = 'SINGLE_COLUMN'
                                AND aii.wEffectYearMth <= @pYearMth
                                AND ( aii.wExpiryYearMth = ''
                                      OR aii.wExpiryYearMth >= @pYearMth
                                    )
                                AND aii.wLocationGrp = ''
                     )
            SELECT  RowID ,
                    wYearMth ,
                    wLocationGrp ,
                    wCompNo ,
                    wCompName ,
                    wSortSeq ,
                    wAccountingIncomeItemRid ,
                    wAccountingIncomeItemCd ,
                    wAccountingIncomeItemType ,
                    wAccountingIncomeItemGroup ,
                    wCurrCode ,
                    wAmt ,
                    wStatus ,
                    wCrtBy ,
                    wCrtDt ,
                    wUpdby ,
                    wUpdDt ,
                    RecordState
            INTO    #RtnTable
            FROM    cteAccountingIncome e
            WHERE   e.wIsShow = 'Y'
                  --  AND e.wAccountingIncomeItemType = 'WYNN_POINT_COMM'   -- TEST
            ORDER BY wSortSeq ,
                    wCurrCode;
                   -- wSeqNo;

		

        IF ( @pIsReport = 'Y' )
            BEGIN
                INSERT  INTO #RtnTable
                        ( RowID ,
                          wYearMth ,
                          wLocationGrp ,
                          wCompNo ,
                          wCompName ,
                          wSortSeq ,
                          wAccountingIncomeItemRid ,
                          wAccountingIncomeItemCd ,
                          wAccountingIncomeItemType ,
                          wAccountingIncomeItemGroup ,
                          wCurrCode ,
                          wAmt ,
                          wStatus ,
                          wCrtBy ,
                          wCrtDt ,
                          wUpdby ,
                          wUpdDt ,
                          RecordState
                        )
                        SELECT  RowID ,
                                @pYearMth AS wYearMth ,
                                wLocationGrp ,
                                0 AS wCompNo ,
                                '' AS wCompName ,
                                0 AS wSortSeq ,
                                RowID AS wAccountingIncomeItemRid ,
                                aii.wItemCd AS wAccountingIncomeItemCd ,
                                aii.wType AS wAccountingIncomeItemType ,
                                aii.wGroup AS wAccountingIncomeItemGroup ,
                                '' AS wCurrCode ,
                                0 AS wAmt ,
                                wStatus ,
                                wCrtBy ,
                                wCrtDt ,
                                wUpdBy ,
                                wUpdDt ,
                                'N' AS RecordState
                        FROM    dbo.mAccountingIncomeItem aii
                        WHERE   aii.wGroup = 'REPORT'
                                AND aii.wLocationGrp = @pLocationGrp
                                AND wStatus = 'A';
						
				--------------------------                              ------------------------
				-- 
                DECLARE @sGroupTipForEach NUMERIC(18, 6);
                DECLARE @sTip NUMERIC(18, 10);
                DECLARE @sTipDistribute NUMERIC(18, 10);
                DECLARE @sTipMemberStaff NUMERIC(18, 10);	
                DECLARE @sTipMemberStaffRatio NUMERIC(18, 10);	
                DECLARE @sTipStaffToComp NUMERIC(18, 6); 

                DECLARE @sTotalCard NUMERIC(18, 10);
                DECLARE @sTotalForCard NUMERIC(18, 10);
                DECLARE @sTotalForCardByStaff NUMERIC(18, 10);
                DECLARE @sCardByStaffAmt NUMERIC(18, 6);
                DECLARE @sCardByStaffRatio NUMERIC(18, 10);
                DECLARE @sCardForEach NUMERIC(18, 6);


				-- 各館實出茶資 = 茶資(場面) + 茶資(賬房+房部)
                SELECT  @sTip = SUM(eai.wAmt)
                FROM    dbo.mAccountingIncomeItem aii
                        LEFT JOIN dbo.eAccountingIncome eai ON eai.wAccountingIncomeItemRid = aii.RowID
                WHERE   aii.wItemCd IN ( 'SCENE', 'CAGE_ROOM' )
                        AND aii.wType = 'TIPS'
                        AND aii.wGroup = 'INCOME'
                        AND aii.wStatus = 'A'
                        AND eai.wYearMth = @pYearMth
                        AND eai.wStatus = 'A';
		
				
				--茶資總份數
                SELECT  @sTipDistribute = SUM(eai.wAmt)
                FROM    dbo.mAccountingIncomeItem aii
                        LEFT JOIN dbo.eAccountingIncome eai ON eai.wAccountingIncomeItemRid = aii.RowID
                WHERE   aii.wItemCd = 'TOTALAMT'
                        AND aii.wType = 'TIPS_DISTRIBUTE'
                        AND aii.wGroup = 'INCOME'
                        AND aii.wStatus = 'A'
                        AND eai.wYearMth = @pYearMth
                        AND eai.wStatus = 'A';


     			-- 茶資總份數.會藉部 + 茶資總份數.集團員工
                SELECT  @sTipMemberStaff = SUM(eai.wAmt)
                FROM    dbo.mAccountingIncomeItem aii
                        LEFT JOIN dbo.eAccountingIncome eai ON eai.wAccountingIncomeItemRid = aii.RowID
                        INNER JOIN dbo.mAccountingAdditionalComp maac ON maac.wCompNo = eai.wCompNo
                                                                         AND maac.wGroup = 'INCOME'
                                                                         AND maac.wType IN ( 'MEMBERDEPT', 'STAFF' )
                                                                         AND maac.wCurrCode = eai.wCurrCode
                WHERE   aii.wItemCd = 'TOTALAMT'
                        AND aii.wType = 'TIPS_DISTRIBUTE'
                        AND aii.wGroup = 'INCOME'
                        AND aii.wStatus = 'A'
                        AND eai.wYearMth = @pYearMth
                        AND eai.wStatus = 'A'
                        AND maac.wStatus = 'A';				
			

				--集團員工佔各館水錢之百分比 		         
                SET @sTipMemberStaffRatio = CASE WHEN @sTip <> 0 THEN ( CAST(ROUND(( @sTip / @sTipDistribute ) * @sTipMemberStaff, 0) AS NUMERIC(18, 10)) / @sTip )
                                                 ELSE 0
                                            END;
			

                SELECT  @sTipStaffToComp = SUM(eai.wAmt * CASE WHEN maa.wType = 'STAFF' THEN 1
                                                               ELSE @sTipMemberStaffRatio
                                                          END)
                FROM    dbo.mAccountingIncomeItem aii
                        LEFT JOIN dbo.eAccountingIncome eai ON eai.wAccountingIncomeItemRid = aii.RowID
                        LEFT JOIN dbo.mAccountingAdditionalComp maa ON maa.wCompNo = eai.wCompNo
                                                                       AND maa.wCurrCode = eai.wCurrCode
                                                                       AND maa.wGroup = 'INCOME'
                WHERE   aii.wItemCd IN ( 'SCENE', 'CAGE_ROOM' )
                        AND aii.wType = 'TIPS'
                        AND aii.wGroup = 'INCOME'
                        AND aii.wStatus = 'A'
                        AND eai.wYearMth = @pYearMth
                        AND eai.wStatus = 'A';

				--SELECT @sTipStaffToComp, @sTipMemberStaff

				-- 集團水錢每份
                SET @sGroupTipForEach = CASE WHEN @sTipMemberStaff <> 0 THEN @sTipStaffToComp / @sTipMemberStaff
                                             ELSE 0
                                        END;

         
                UPDATE  r
                SET     r.wAmt = ISNULL(@sGroupTipForEach, 0)
                FROM    #RtnTable r
                WHERE   wAccountingIncomeItemCd = 'GROUP_FOREACH_WATER';                           

				
				--/------  Get 集團刷咭每份 ------------------------------------------------\
				-- Total 刷卡獎金數 (T37)
                SELECT  @sTotalCard = SUM(ISNULL(wAmt, 0))
                FROM    dbo.mAccountingIncomeItem maii
                        LEFT JOIN dbo.eAccountingIncome aii ON aii.wAccountingIncomeItemRid = maii.RowID
                WHERE   maii.wItemCd = 'CARD'
                        AND maii.wGroup = 'INCOME'
                        AND maii.wType = 'CARD'
                        AND aii.wYearMth = @pYearMth
                        AND maii.wLocationGrp = @pLocationGrp;
		


				-- Excel SAMPLE cell T41
                SELECT  @sTotalForCard = SUM(ISNULL(wAmt, 0))
                FROM    dbo.mAccountingIncomeItem maii
                        LEFT JOIN dbo.eAccountingIncome aii ON aii.wAccountingIncomeItemRid = maii.RowID
                WHERE   maii.wItemCd = 'TOTAL_FOREACH_CARD'
                        AND maii.wGroup = 'INCOME'
                        AND maii.wType = 'CARD'
                        AND aii.wYearMth = @pYearMth
                        AND maii.wLocationGrp = @pLocationGrp;

					
				--Excel cell S41
                SELECT  @sTotalForCardByStaff = SUM(ISNULL(wAmt, 0))
                FROM    dbo.mAccountingIncomeItem maii
                        LEFT JOIN dbo.eAccountingIncome aii ON aii.wAccountingIncomeItemRid = maii.RowID
                        INNER JOIN dbo.mAccountingAdditionalComp maac ON maac.wCompNo = aii.wCompNo
                                                                         AND maac.wGroup = 'INCOME'
                                                                         AND maac.wType = 'STAFF'
                                                                         AND maac.wCurrCode = aii.wCurrCode
                WHERE   maii.wItemCd = 'TOTAL_FOREACH_CARD'
                        AND maii.wGroup = 'INCOME'
                        AND maii.wType = 'CARD'
                        AND maii.wLocationGrp = @pLocationGrp
                        AND aii.wYearMth = @pYearMth;

						
				-- 集團員工佔各館刷咭數之百分比 
                IF ( ISNULL(@sTotalCard, 0) != 0
                     AND ISNULL(@sTotalForCardByStaff, 0) != 0
                     AND ISNULL(@sTotalForCard, 0) != 0
                   )
                    BEGIN 
                        SET @sCardByStaffAmt = ROUND(( CAST(@sTotalCard / @sTotalForCard AS NUMERIC(18, 10)) * @sTotalForCardByStaff ), 0);
                
                        SET @sCardByStaffRatio = @sCardByStaffAmt / @sTotalCard;

                        SET @sCardForEach = ( @sTotalCard * @sCardByStaffRatio ) / @sTotalForCardByStaff;
                    END;
                ELSE
                    BEGIN
                        SET @sCardForEach = 0;
                    END; 				
				

                UPDATE  r
                SET     r.wAmt = @sCardForEach
                FROM    #RtnTable r
                WHERE   wAccountingIncomeItemCd = 'GROUP_FOREACH_CARD';   
				
				--\-------------------------------------------------------------------------------/


				-- 加 Philip01/ Philip02  支援次數(賬房) 
                IF @pGroup = 'CENTRE_SUPPORT'
                    BEGIN
                        WITH    cteCompanyLst
                                  AS ( SELECT   CASE WHEN mc.wLocationGrp = 'philip01' THEN 'philip02'
                                                     ELSE mc.wLocationGrp
                                                END AS wLocationGrp ,
                                                wCompNo ,
                                                mc.wCName AS wCompName ,
                                                mc.wSortSeq ,
                                                mc.wCurrCode
                                       FROM     dbo.mCompany mc
                                       WHERE    mc.wStatus = 'A'
                                                AND mc.wCompNo NOT IN ( 15, 19, 22, 24, 26, 38, 41, 60, 62, 95, 96, 97 )
                                                AND mc.wLocationGrp IN ( 'mac01', 'philip01', 'philip02' )
                                     )
                            INSERT  INTO #RtnTable
                                    ( RowID ,
                                      wYearMth ,
                                      wLocationGrp ,
                                      wCompNo ,
                                      wCompName ,
                                      wSortSeq ,
                                      wAccountingIncomeItemRid ,
                                      wAccountingIncomeItemCd ,
                                      wAccountingIncomeItemType ,
                                      wAccountingIncomeItemGroup ,
                                      wCurrCode ,
                                      wAmt ,
                                      wStatus ,
                                      wCrtBy ,
                                      wCrtDt ,
                                      wUpdby ,
                                      wUpdDt ,
                                      RecordState
                                    )
                                    SELECT  ISNULL(acIncome.RowID, 0) AS RowID ,
                                            @pYearMth AS wYearMth ,
                                            mc.wLocationGrp ,
                                            mc.wCompNo ,
                                            mc.wCompName ,
                                            mc.wSortSeq ,
                                            aii.RowID AS wAccountingIncomeItemRid ,
                                            aii.wItemCd AS wAccountingIncomeItemCd ,
                                            aii.wType AS wAccountingIncomeItemType ,
                                            'REPORT' AS wAccountingIncomeItemGroup ,
                                            mc.wCurrCode ,
                                            ISNULL(acIncome.wAmt, 0) AS wAmt ,
                                            'A' AS wStatus ,
                                            ISNULL(acIncome.wCrtBy, 0) AS wCrtBy ,
                                            ISNULL(acIncome.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                            ISNULL(acIncome.wUpdby, 0) AS wUpdby ,
                                            ISNULL(acIncome.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                            'N' AS RecordState
                                    FROM    dbo.mAccountingIncomeItem aii
                                            INNER JOIN cteCompanyLst mc ON mc.wLocationGrp = aii.wLocationGrp
                                            LEFT JOIN dbo.eAccountingIncome AS acIncome ON acIncome.wAccountingIncomeItemRid = aii.RowID
                                                                                           AND acIncome.wCompNo = mc.wCompNo
                                                                                           AND acIncome.wCurrCode = mc.wCurrCode
                                                                                           AND ( acIncome.wYearMth = @pYearMth )
                                                                                           AND ( acIncome.wStatus = @pStatus )
                                    WHERE   aii.wStatus = 'A'
                                            AND ( aii.wGroup = @pGroup )
                                            AND aii.wEffectYearMth <= @pYearMth
                                            AND ( aii.wExpiryYearMth = ''
                                                  OR aii.wExpiryYearMth >= @pYearMth
                                                )
                                            AND aii.wItemCd = 'WATER_FREQ'
                                            AND aii.wType = 'TIPS_WATER_FREQ'
                                            AND aii.wGroup = 'CENTRE_SUPPORT';


                        UPDATE  r
                        SET     r.wAccountingIncomeItemCd = 'NOSUPPORT_FREQ' ,
                                r.wAccountingIncomeItemType = 'CAGE' ,
                                r.wAccountingIncomeItemGroup = 'REPORT'
                        FROM    #RtnTable r
                        WHERE   wCompNo = 1008;
						
				
						-- Rearrange CompNo 
                        INSERT  INTO #RtnTable
                                ( RowID ,
                                  wYearMth ,
                                  wLocationGrp ,
                                  wCompNo ,
                                  wCompName ,
                                  wSortSeq ,
                                  wAccountingIncomeItemRid ,
                                  wAccountingIncomeItemCd ,
                                  wAccountingIncomeItemType ,
                                  wAccountingIncomeItemGroup ,
                                  wCurrCode ,
                                  wAmt ,
                                  wStatus ,
                                  wCrtBy ,
                                  wCrtDt ,
                                  wUpdby ,
                                  wUpdDt ,
                                  RecordState
                                )
                                SELECT  0 RowID ,
                                        MAX(wYearMth) ,
                                        MAX(wLocationGrp) ,
                                        CASE WHEN wCompNo = 18 THEN 61
                                             WHEN wCompNo = 34 THEN 33
                                             ELSE wCompNo
                                        END AS wCompNo ,
                                        MAX(wCompName) ,
                                        MAX(wSortSeq) AS wSortSeq ,
                                        MAX(wAccountingIncomeItemRid) ,
                                        'WATER_FREQ_MERGE' AS wAccountingIncomeItemCd ,
                                        MAX(wAccountingIncomeItemType) ,
                                        MAX(wAccountingIncomeItemGroup) ,
                                        MAX(wCurrCode) ,
                                        SUM(wAmt) AS wAmt ,
                                        MAX(wStatus) ,
                                        MAX(wCrtBy) ,
                                        MAX(wCrtDt) ,
                                        MAX(wUpdby) ,
                                        MAX(wUpdDt) ,
                                        MAX(RecordState)
                                FROM    #RtnTable
                                WHERE   wAccountingIncomeItemCd = 'WATER_FREQ'
                                        AND wAccountingIncomeItemType = 'TIPS_WATER_FREQ'
                                        AND wAccountingIncomeItemGroup = 'REPORT'
                                        AND wCompNo IN ( 18, 61, 33, 34 )
                                GROUP BY CASE WHEN wCompNo = 18 THEN 61
                                              WHEN wCompNo = 34 THEN 33
                                              ELSE wCompNo
                                         END;

					

						-- Update Merged Comp Name								
                        UPDATE  r
                        SET     r.wCompName = CASE WHEN wCompNo = 61 THEN N'永利'
                                                   WHEN wCompNo = 33 THEN N'馬尼拉(晨麗)'
                                                   ELSE wCompName
                                              END
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd = 'WATER_FREQ_MERGE';


                        UPDATE  r
                        SET     r.wCompName = N'凱旋門'
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd = 'WATER_FREQ'
                                AND wAccountingIncomeItemGroup = 'REPORT'
                                AND wCompNo = 25; 

                        UPDATE  r
                        SET     r.wCompName = N'馬尼拉(COD)'
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd = 'WATER_FREQ'
                                AND wAccountingIncomeItemGroup = 'REPORT'
                                AND wCompNo = 36; 

                        UPDATE  r
                        SET     r.wAccountingIncomeItemGroup = 'REPORT'
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd IN ( 'CAGE_CENTRE_OVERSEA_CARD', 'VIP_OVERSEA_TOUR' )
                                AND r.wAccountingIncomeItemGroup = 'CENTRE_SUPPORT';

						-- Remove All Not Related Records
                        DELETE  FROM #RtnTable
                        WHERE   ( wAccountingIncomeItemGroup != 'REPORT'
                                  OR ( wAccountingIncomeItemGroup = 'REPORT'
                                       AND wCompNo IN ( 18, 61, 33, 34 )
                                       AND wAccountingIncomeItemCd = 'WATER_FREQ'
                                       AND wAccountingIncomeItemType = 'TIPS_WATER_FREQ'
                                     )
                                );

                        UPDATE  r
                        SET     r.wAccountingIncomeItemCd = 'WATER_FREQ'
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd = 'WATER_FREQ_MERGE';

                        UPDATE  r
                        SET     r.wSortSeq = CASE WHEN wCompNo IN ( 30, 43 ) THEN r.wSortSeq + 100
                                                  WHEN wCompNo = 33 THEN r.wSortSeq + 25
                                                  ELSE r.wSortSeq
                                             END
                        FROM    #RtnTable r
                        WHERE   wAccountingIncomeItemCd = 'WATER_FREQ'
                                AND wLocationGrp = 'philip02';

                    END;
            END; 

		-- Return 	
        SELECT  *
        FROM    #RtnTable;

        IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
            DROP TABLE #RtnTable;

    END;

GO
