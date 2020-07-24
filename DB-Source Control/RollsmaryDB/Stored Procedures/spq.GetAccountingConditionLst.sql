SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [spq].[GetAccountingConditionLst]
    (
      /*
		版面: 會計-->分紅比例設定表 
		exec spq.GetAccountingConditionLst 'BONUS_ORIGINAL_PERCENT', '','', 'A', 1, 20	
		exec spq.GetAccountingConditionLst 'BONUS_ORIGINAL_PERCENT', '201803','', 'A', 1, 20	
		exec spq.GetAccountingConditionLst 'WINLOSSPERCENT_TO_BONUS', '','', 'A', 1, 20	
		
	*/@pQueryType VARCHAR(100) ,
      @pEffectYearMth VARCHAR(6) ,
      @pExpiryYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sQueryType VARCHAR(100);
        IF @pQueryType = 'BONUS_ORIGINAL_PERCENT'
            SET @sQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT';
        ELSE 
            SET @sQueryType = '';
               

        WITH    cteTran
                  AS ( SELECT   wEffectYearMth ,
                                wExpiryYearMth ,
                                MAX(wCrtDt) AS wCrtDt ,
                                MAX(wUpdDt) wUpdDt
                       FROM     dbo.mAccountingCondition
                       WHERE    ( wQueryType = @pQueryType
                                  OR wQueryType = @sQueryType
                                )
                                AND ( wEffectYearMth = @pEffectYearMth
                                      OR @pEffectYearMth = ''
                                    )
                                AND ( wExpiryYearMth = @pExpiryYearMth
                                      OR @pExpiryYearMth = ''
                                    )
                                AND ( wStatus = 'A'
                                      OR @pStatus = ' '
                                    )
                       GROUP BY wEffectYearMth ,
                                wExpiryYearMth
                     ),
                cteCrtBy
                  AS ( SELECT   crt.wEffectYearMth ,
                                crt.wExpiryYearMth ,
                                MAX(crt.wCrtBy) AS wCrtBy
                       FROM     dbo.mAccountingCondition crt
                                INNER  JOIN cteTran t ON t.wEffectYearMth = crt.wEffectYearMth
                                                         AND t.wExpiryYearMth = crt.wExpiryYearMth
                                                         AND t.wCrtDt = crt.wCrtDt
                       WHERE    ( wQueryType = @pQueryType
                                  OR wQueryType = @sQueryType
                                )
                                AND ( wStatus = 'A'
                                      OR @pStatus = ' '
                                    )
                       GROUP BY crt.wEffectYearMth ,
                                crt.wExpiryYearMth
                     ),
                cteUpdBy
                  AS ( SELECT   crt.wEffectYearMth ,
                                crt.wExpiryYearMth ,
                                MAX(crt.wUpdby) AS wUpdBy
                       FROM     dbo.mAccountingCondition crt
                                INNER  JOIN cteTran t ON t.wEffectYearMth = crt.wEffectYearMth
                                                         AND t.wExpiryYearMth = crt.wExpiryYearMth
                                                         AND t.wUpdDt = crt.wUpdDt
                       WHERE    ( wQueryType = @pQueryType
                                  OR wQueryType = @sQueryType
                                )
                                AND ( wStatus = 'A'
                                      OR @pStatus = ' '
                                    )
                       GROUP BY crt.wEffectYearMth ,
                                crt.wExpiryYearMth
                     ),
                cteAccountingCondition
                  AS ( SELECT   tr.wEffectYearMth ,
                                tr.wExpiryYearMth ,
                                crt.wCrtBy ,
                                tr.wCrtDt ,
                                upd.wUpdBy ,
                                tr.wUpdDt
                       FROM     cteTran tr
                                INNER JOIN cteCrtBy crt ON crt.wEffectYearMth = tr.wEffectYearMth
                                                           AND crt.wExpiryYearMth = tr.wExpiryYearMth
                                INNER JOIN cteUpdBy upd ON upd.wEffectYearMth = tr.wEffectYearMth
                                                           AND upd.wExpiryYearMth = tr.wExpiryYearMth
                     ),
                tCount
                  AS ( SELECT   COUNT(*) AS wRecordCount
                       FROM     cteAccountingCondition
                     )
            SELECT  tr.wEffectYearMth ,
                    tr.wExpiryYearMth ,
                    tr.wCrtBy ,
                    ISNULL(crusr.wCName, '') AS wCrtByCName ,
                    tr.wCrtDt ,
                    tr.wUpdBy ,
                    ISNULL(usr.wCName, '') AS wUpdByCName ,
                    tr.wUpdDt ,
                    tCount.wRecordCount
            FROM    cteAccountingCondition AS tr
                    LEFT JOIN dbo.mUsr usr ON usr.RowID = tr.wUpdBy
                    LEFT JOIN dbo.mUsr crusr ON crusr.RowID = tr.wCrtBy ,
                    tCount
            ORDER BY tr.wEffectYearMth DESC
                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

    END;

GO
