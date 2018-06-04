SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentShareholder] ( /* ----
	exec  [test].[GetAgentShareholder]  '2015-10-20'
  */ @pDate DATETIME )
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sDate AS DATE = CONVERT(DATE, @pDate);
        DECLARE @sStartDate AS DATETIME2(7);
        DECLARE @sEndDate AS DATETIME2(7);
        DECLARE @sDefaultMainCompNo INT;
        DECLARE @sDefaultMainCageCodeIn VARCHAR(14);  
        DECLARE @sLocationGrp NVARCHAR(15) = 'mac01';

        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);


        SELECT  @sDefaultMainCageCodeIn = wCageCodeIn
        FROM    mCage
        WHERE   wCompNo = @sDefaultMainCompNo
                AND wCageCode = '001';

	
        SELECT  @sStartDate = wStartDate ,
                @sEndDate = wEndDate
        FROM    dbo.mSettlePeriod
        WHERE   wCompNo = @sDefaultMainCompNo
                AND wCageCodeIn = @sDefaultMainCageCodeIn
                AND wStartDate <= @sDate
                AND wEndDate >= @sDate;

	
        WITH    cteAllCapitalTran
                  AS ( SELECT   wAgentCodeIn ,
                                wCompNo ,
                                wCageCodeIn ,
                                wCounter ,
                                wType ,
                                wCurrCode ,
                                wTranType ,
                                wAmount
                       FROM     dbo.eCapitalTran AS ect WITH ( NOLOCK )
                       WHERE    ( ect.wDate < @sStartDate
                                  OR ( ect.wDate >= @sStartDate
                                       AND ect.wDate <= @pDate
                                       AND ect.wType = 'S'
                                       AND ect.wTranType = 'CR'
                                     )
                                )
                       UNION ALL
                       SELECT   wAgentCodeIn ,
                                wCompNo ,
                                wCageCodeIn ,
                                wCounter ,
                                wType ,
                                wCurrCode ,
                                wTranType ,
                                wAmount
                       FROM     arch.vwCapitalTran AS vct WITH ( NOLOCK )
                       WHERE    ( vct.wDate < @sStartDate
                                  OR ( vct.wDate >= @sStartDate
                                       AND vct.wDate <= @pDate
                                       AND vct.wType = 'S'
                                       AND vct.wTranType = 'CR'
                                     )
                                )
                     ),
                cteCapital
                  AS ( SELECT   cap.wAgentCodeIn ,
                                cap.wCompNo ,
                                cap.wCurrCode ,
                                wCapitalAmt = SUM(CASE WHEN ( cap.wType = 'S' ) THEN CASE WHEN cap.wTranType = 'CS' THEN 1
                                                                                          ELSE -1
                                                                                     END * cap.wAmount
                                                       ELSE 0
                                                  END)
                       FROM     cteAllCapitalTran cap
                                LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cap.wAgentCodeIn
                                LEFT JOIN dbo.mCompanyLineGrp mclg ON ma.wLineGrp = mclg.wLineGrp
                                                                      AND cap.wCompNo = mclg.wCompNo
                                                                      AND cap.wCageCodeIn = mclg.wCageCodeIn
                                                                      AND mclg.wExpireYearMth = ''
                                                                      AND mclg.wHaveCounter = 1
                       GROUP BY cap.wAgentCodeIn ,
                                cap.wCompNo ,
                                cap.wCurrCode
                     )
            SELECT  wAgentCodeIn ,
                    wCapitalAmt = SUM(c.wCapitalAmt * ISNULL(cp.wFxRate, 0))
            INTO    #sCalAgentBal
            FROM    cteCapital c
                    LEFT JOIN ( SELECT  *
                                FROM    dbo.fnGetCurrList('', 'HKD', '', '', '')
                              ) cp ON c.wCurrCode = cp.wCurr
            GROUP BY c.wAgentCodeIn;


        SELECT  wAgentCodeIn ,
                wCapitalAmt
        FROM    #sCalAgentBal
        WHERE   wCapitalAmt >= 5000000;

        IF OBJECT_ID('tempdb..#sCalAgentBal') IS NOT NULL
            DROP TABLE #sCalAgentBal;
    END;


GO
