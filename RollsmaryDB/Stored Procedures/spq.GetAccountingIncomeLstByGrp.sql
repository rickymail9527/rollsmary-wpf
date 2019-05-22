SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAccountingIncomeLstByGrp]
    (
      /*
		版面: 薪金調整表管理 (集團數)

		exec spq.GetAccountingIncomeLstByGrp '201802', 'INCOME', 'A', 1, 20

	*/@pYearMth VARCHAR(6) ,
      @pGroup VARCHAR(6) = 'INCOME' ,
      @pStatus CHAR(1) = 'A' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20
	)
AS
    BEGIN
        SET NOCOUNT ON;
	
        WITH    cteAccountingIncome
                  AS ( SELECT   acIncome.wYearMth ,
                                acIncome.wStatus ,
                                MAX(acIncome.wCrtBy) AS wCrtBy ,
                                MAX(acIncome.wCrtDt) AS wCrtDt ,
                                MAX(acIncome.wUpdby) AS wUpdby ,
                                MAX(acIncome.wUpdDt) AS wUpdDt
                       FROM     dbo.eAccountingIncome AS acIncome
                                INNER JOIN dbo.mAccountingIncomeItem ami ON ami.RowID = acIncome.wAccountingIncomeItemRid
                       WHERE    ( acIncome.wYearMth = @pYearMth
                                  OR @pYearMth = ''
                                )
                                AND ( acIncome.wStatus = @pStatus
                                      OR @pStatus IS NULL
                                    )
                                AND ami.wLocationGrp = ''
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                       GROUP BY acIncome.wYearMth ,
                                acIncome.wStatus
                     ),
                tCount
                  AS ( SELECT   COUNT(*) AS wRecordCount
                       FROM     cteAccountingIncome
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
            FROM    cteAccountingIncome AS acct
                    LEFT JOIN dbo.mUsr usr ON usr.RowID = acct.wUpdby
                    LEFT JOIN dbo.mUsr crusr ON crusr.RowID = acct.wCrtBy ,
                    tCount
            ORDER BY wYearMth DESC
                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

    END;

GO
