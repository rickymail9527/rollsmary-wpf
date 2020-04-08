SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Lego,Marcus
-- Procedure Name: [spq].[GetRptAccountingLineGrpRollingByRatio]
------------------------------------------------------------------------------------------------------------------------
Create PROCEDURE [spq].[GetRptAccountingLineGrpRollingByRatio]
(
    @pYearMth VARCHAR(6)
)
/*
		
		exec spq.GetRptAccountingLineGrpRollingByRatio '201803'

	*/
AS
SET NOCOUNT ON;

BEGIN

--set test data

set @pYearMth='201506'

--set test data end * can remove after test


   -- spq.getLineGrpRollingByRation
    --DECLARE @pYearMth VARCHAR(6)= '201506';
    DECLARE @sAPlayRate NUMERIC(14, 6)= 100;
    DECLARE @sBPlayRate NUMERIC(14, 6)= 50;
    DECLARE @sYear VARCHAR(4) ,
        @sMonth VARCHAR(2);        
    SET @sYear = LEFT(@pYearMth, 4);
    SET @sMonth = SUBSTRING(@pYearMth, 5, 2);

	  
	
    WITH    cteCompanyList
              AS ( SELECT   wCompNo
                   FROM     dbo.mCompany
                   WHERE    wStatus = 'A'
                            AND wLocation IN ( 'manila', 'philippines' )
                 ),
            cteRollTran
              AS ( SELECT   rd.wCompNo ,
                            rt.wCurrCode ,
                            CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' ) THEN 'A'
                                 ELSE 'B'
                            END AS wRollType ,
                            rr.wRollRatio
                   FROM     eRollTranDtl rd WITH ( NOLOCK )
                            INNER JOIN dbo.eRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                            INNER JOIN dbo.eRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                            INNER JOIN cteCompanyList mc ON mc.wCompNo = rd.wCompNo
                   WHERE    mc.wCompNo IS NOT NULL
                            AND rd.wYear = @sYear
                            AND rd.wMonth = @sMonth
                            AND rr.wRollRatio <> 0
                   UNION ALL
                   SELECT   rd.wCompNo ,
                            rt.wCurrCode ,
                            CASE WHEN ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' ) THEN 'A'
                                 ELSE 'B'
                            END AS wRollType ,
                            rr.wRollRatio
                   FROM     arch.vwRollTranDtl rd WITH ( NOLOCK )
                            INNER JOIN arch.vwRollTranDtlRatio rr WITH ( NOLOCK ) ON rd.RowID = rr.wReferRID
                            INNER JOIN arch.vwRollTran rt WITH ( NOLOCK ) ON rt.wTranNo = rd.wTranNo
                            INNER JOIN cteCompanyList mc ON mc.wCompNo = rd.wCompNo
                   WHERE    mc.wCompNo IS NOT NULL
                            AND rd.wYear = @sYear
                            AND rd.wMonth = @sMonth
                            AND rr.wRollRatio <> 0
                 ),
            cteRollTranSummary
              AS ( SELECT   CASE WHEN t.wCompNo IN ( 36, 37 ) THEN 36
                                 WHEN t.wCompNo IN ( 33, 34, 39 ) THEN 33
                                 ELSE t.wCompNo
                            END AS wCompNo ,
                            CASE WHEN t.wCompNo IN ( 36, 37 ) THEN N'COD'
                                 WHEN t.wCompNo IN ( 33, 34, 39 ) THEN N'晨麗'
                                 ELSE mc.wCName
                            END AS wCompName ,
                            SUM(( CASE WHEN t.wRollType = 'A' THEN t.wRollRatio
                                       ELSE 0
                                  END ) * cu.wFxRate) AS wRollingAPlayCNY ,
                            SUM(( CASE WHEN t.wRollType = 'B' THEN t.wRollRatio
                                       ELSE 0
                                  END ) * cu.wFxRate) AS wRollingBPlayCNY
                   FROM     cteRollTran t
                            INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo
                            INNER JOIN dbo.fnGetCurrList('', 'CNY', @pYearMth, '', '') AS cu ON cu.wCurr = t.wCurrCode
                   GROUP BY CASE WHEN t.wCompNo IN ( 36, 37 ) THEN 36
                                 WHEN t.wCompNo IN ( 33, 34, 39 ) THEN 33
                                 ELSE t.wCompNo
                            END ,
                            CASE WHEN t.wCompNo IN ( 36, 37 ) THEN N'COD'
                                 WHEN t.wCompNo IN ( 33, 34, 39 ) THEN N'晨麗'
                                 ELSE mc.wCName
                            END
                 )
        SELECT  t.wCompNo ,
                t.wCompName ,
                ( t.wRollingAPlayCNY * @sAPlayRate / 100 ) AS wRollingAPlayCNYRatio ,
                ( t.wRollingBPlayCNY * @sBPlayRate / 100 ) AS wRollingBPlayCNYRatio ,
                ( t.wRollingAPlayCNY * @sAPlayRate / 100 ) + ( t.wRollingBPlayCNY * @sBPlayRate / 100 ) AS wRollingCNYRatio,
				mc.wSortSeq
				

        FROM    cteRollTranSummary t
		INNER JOIN dbo.mCompany mc
				ON t.wCompNo=mc.wCompNo;
            
              

		
	

END;
GO
