SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [spq].[GetAccountingIncomeLst]
    (
      /*
		版面: 薪金調整表管理
		exec spq.GetAccountingIncomeLst '', 'INCOME', '201802', 'A', 1, 20
		exec spq.GetAccountingIncomeLst 'mac01', 'INCOME', '201802', 'A', 1, 20
		exec spq.GetAccountingIncomeLst 'mac01', 'CENTER_SUPPORT', '201802', 'A', 1, 20

	*/@pLocationGrp VARCHAR(30) ,
      @pGroup VARCHAR(30) ,
      @pYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20
	)
AS
    BEGIN
        SET NOCOUNT ON;
	
        WITH    cteCompAdj
                  AS ( SELECT   mc.wCompNo ,
                                ( CASE WHEN mc.wCompNo = 30 THEN 'manila'
                                       ELSE mc.wLocation
                                  END ) AS wLocation ,
                                ( CASE WHEN mc.wCompNo = 30 THEN 'philip02'
                                       ELSE mc.wLocationGrp
                                  END ) AS wLocationGrp ,
                                mc.wStatus
                       FROM     dbo.mCompany mc
                       WHERE    mc.wStatus = 'A'
                                AND ( mc.wLocationGrp = @pLocationGrp
                                      OR @pLocationGrp = ''
                                    )
                     ),
                cteCompany
                  AS ( SELECT   wLocation ,
                                wLocationGrp
                       FROM     cteCompAdj mc
                       GROUP BY mc.wLocation ,
                                mc.wLocationGrp
                     ),
                cteTran
                  AS ( SELECT   acIncome.wYearMth ,
                                mc.wLocationGrp ,
                                acIncome.wStatus ,
                                MAX(acIncome.wCrtBy) AS wCrtBy ,
                                MIN(acIncome.wCrtDt) AS wCrtDt ,
                                MAX(acIncome.wUpdby) AS wUpdby ,
                                MAX(acIncome.wUpdDt) AS wUpdDt
                       FROM     dbo.eAccountingIncome AS acIncome
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = acIncome.wCompNo
                                INNER JOIN dbo.mAccountingIncomeItem aii ON aii.RowID = acIncome.wAccountingIncomeItemRid
                       WHERE    aii.wGroup = @pGroup
                                AND ( acIncome.wYearMth = @pYearMth
                                      OR @pYearMth = ''
                                    )
                                AND ( acIncome.wStatus = @pStatus
                                      OR @pStatus IS NULL
                                    )
                                AND ( mc.wLocationGrp = @pLocationGrp
                                      OR @pLocationGrp = ''
                                    )
                       GROUP BY acIncome.wYearMth ,
                                mc.wLocationGrp ,
                                acIncome.wStatus
                     ),
                cteAccountingIncome
                  AS ( SELECT   acIncome.wYearMth ,
                                mc.wLocationGrp ,
                                acIncome.wStatus ,
                                MAX(acIncome.wCrtBy) AS wCrtBy ,
                                MIN(acIncome.wCrtDt) AS wCrtDt ,
                                MAX(acIncome.wUpdby) AS wUpdby ,
                                MAX(acIncome.wUpdDt) AS wUpdDt
                       FROM     dbo.eAccountingIncome AS acIncome
                                INNER JOIN dbo.mCompany mc ON mc.wCompNo = acIncome.wCompNo
                                INNER JOIN cteTran t ON t.wYearMth = acIncome.wYearMth
                                                        AND mc.wLocationGrp = t.wLocationGrp
                                                        AND acIncome.wStatus = t.wStatus
                                                        AND t.wUpdDt = acIncome.wUpdDt
                       GROUP BY acIncome.wYearMth ,
                                mc.wLocationGrp ,
                                acIncome.wStatus
                     ),
                tCount
                  AS ( SELECT   COUNT(*) AS wRecordCount
                       FROM     cteAccountingIncome
                     )
            SELECT  acct.wYearMth ,
                    ISNULL(ml.wTitle, '') AS wLocationName ,
                    acct.wLocationGrp ,
                    acct.wStatus ,
                    acct.wCrtBy ,
                    crusr.wCName AS wCrtByCName ,
                    acct.wCrtDt ,
                    acct.wUpdby ,
                    usr.wCName AS wUpdByCName ,
                    acct.wUpdDt ,
                    tCount.wRecordCount
            FROM    cteAccountingIncome AS acct
                    INNER JOIN cteCompany mc ON mc.wLocationGrp = acct.wLocationGrp
                    LEFT JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode
                                                AND ml.wType = 'COUNTRY'
                                                AND ml.wActive = 'Y'
                    LEFT JOIN dbo.mUsr usr ON usr.RowID = acct.wUpdby
                    LEFT JOIN dbo.mUsr crusr ON crusr.RowID = acct.wCrtBy ,
                    tCount
            ORDER BY wYearMth DESC ,
                    acct.wLocationGrp
                    OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

    END;

GO
