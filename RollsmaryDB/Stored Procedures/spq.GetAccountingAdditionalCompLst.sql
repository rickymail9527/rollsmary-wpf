SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAccountingAdditionalCompLst]
	/*
 		exec spq.GetAccountingAdditionalCompLst 'A', 'MISC', '', 1, 999
		exec spq.GetAccountingAdditionalCompLst 'A', 'STAFF_SALARY', '', 1, 999
	*/
    @pStatus CHAR(1) ,
    @pGroup VARCHAR(30) ,
    @pLangCd VARCHAR(10) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        WITH    cteData
                  AS ( SELECT   aac_t.RowID ,
                                aac_t.wCompNo ,
                                aac_t.wCurrCode ,
                                aac_t.wCompCName ,
                                aac_t.wLocationGrp ,
                                aac_t.wEffectYearMth ,
                                aac_t.wExpiryYearMth ,
                                aac_t.wType ,
                                aac_t.wGroup ,
                                aac_t.wStatus ,
                                aac_t.wCrtBy ,
                                aac_t.wCrtDt ,
                                aac_t.wUpdBy ,
                                aac_t.wUpdDt ,
                                'N' AS RecordState
                       FROM     dbo.mAccountingAdditionalComp aac_t
                       WHERE    ( @pStatus = ' '
                                  OR aac_t.wStatus = @pStatus
                                )
                                AND ( @pGroup = ''
                                      OR aac_t.wGroup = @pGroup
                                    )
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
