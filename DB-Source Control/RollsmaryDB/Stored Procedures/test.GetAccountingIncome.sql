SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [test].[GetAccountingIncome]
    (
      /*
		版面: 會計什項記錄

		exec test.GetAccountingIncome 'mac01', 'INCOME', '201711','A', 'Y'		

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
              wAmt DECIMAL(18, 6) NOT NULL ,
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
                                AND mc.wCompNo NOT IN ( 62 )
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
                       WHERE    adc.wLocationGrp = @pLocationGrp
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
                                @pLocationGrp AS wLocationGrp ,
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
                                AND mc.wLocationGrp = @pLocationGrp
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

        IF ( @pGroup = 'INCOME'
             AND NOT EXISTS ( SELECT TOP 1
                                        RowID
                              FROM      #RtnTable
                              WHERE     RowID > 0 )
           )
            BEGIN
                WITH    cteRolling
                          AS ( SELECT   wCompNo ,
                                        wCurrCode ,
                                        SUM(wRollingAPlay + wRollingBPlay) AS wRolling
                               FROM     dbo.mAgentBalRollingMonth
                               WHERE    wYearMth = @pYearMth
                               GROUP BY wCompNo ,
                                        wCurrCode
                             )
                    UPDATE  tr
                    SET     tr.wAmt = roll.wRolling
                    FROM    #RtnTable tr
                            INNER JOIN cteRolling roll ON roll.wCompNo = tr.wCompNo
                                                          AND roll.wCurrCode = tr.wCurrCode
                    WHERE   tr.wAccountingIncomeItemCd = 'ROLLING'
                            AND wAccountingIncomeItemType = 'WINLOSS';

			
            END;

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
            END; 

		-- Return 	
        SELECT  *
        FROM    #RtnTable;

        IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
            DROP TABLE #RtnTable;

    END;

GO
