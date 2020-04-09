SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAccountingMiscLstByGrp]
    (
      /*
		版面: 會計什項管理 (集團數)

		exec spq.GetAccountingMiscLstByGrp '201802', 'MISC', 'A', 1, 20

	*/@pYearMth VARCHAR(6) ,
      @pGroup VARCHAR(6) = 'MISC' ,
      @pStatus CHAR(1) = 'A' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20
	)
AS
    BEGIN
        SET NOCOUNT ON;
	
        WITH    cteAccountingMisc
                  AS ( SELECT   acMisc.wYearMth ,
                                acMisc.wStatus ,
                                MAX(acMisc.wCrtBy) AS wCrtBy ,
                                MAX(acMisc.wCrtDt) AS wCrtDt ,
                                MAX(acMisc.wUpdby) AS wUpdby ,
                                MAX(acMisc.wUpdDt) AS wUpdDt
                       FROM     dbo.eAccountingMisc AS acMisc
                                INNER JOIN dbo.mAccountingMiscItem ami ON ami.RowID = acMisc.wAccountingMiscItemRid
                       WHERE    ( acMisc.wYearMth = @pYearMth
                                  OR @pYearMth = ''
                                )
                                AND ( acMisc.wStatus = @pStatus
                                      OR @pStatus IS NULL
                                    )
                                AND ami.wLocationGrp = ''
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                       GROUP BY acMisc.wYearMth ,
                                acMisc.wStatus
                     ),
                tCount
                  AS ( SELECT   COUNT(*) AS wRecordCount
                       FROM     cteAccountingMisc
                     )
            SELECT  acct.wYearMth ,
                    acct.wStatus ,
                    acct.wCrtBy ,
                    crusr.wCName AS wCrtByCName ,
                    acct.wCrtDt ,
                    acct.wUpdby ,
                    usr.wCName AS wUpdByCName ,
                    acct.wUpdDt ,
                    tCount.wRecordCount
            FROM    cteAccountingMisc AS acct
                    LEFT JOIN dbo.mUsr usr ON usr.RowID = acct.wUpdby
                    LEFT JOIN dbo.mUsr crusr ON crusr.RowID = acct.wCrtBy ,
                    tCount
            ORDER BY wYearMth DESC
                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

    END;

GO
