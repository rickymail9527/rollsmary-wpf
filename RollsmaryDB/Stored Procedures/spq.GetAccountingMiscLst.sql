SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAccountingMiscLst]
    (
      /*
		版面: 會計什項管理
		
		exec spq.GetAccountingMiscLst '', 'MISC', '201802', 'A', 1, 20
		exec spq.GetAccountingMiscLst 'mac01', 'MISC', '201801', 'A', 1, 20
		exec spq.GetAccountingMiscLst '', 'EXPENSE', '201803', 'A', 1, 20

	*/@pLocationGrp VARCHAR(30) ,
      @pGroup VARCHAR(30) = 'MISC' ,
      @pYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' ,
      @pPageNum AS INT = 1 ,
      @pPageSize AS INT = 20
	)
AS
    BEGIN
        SET NOCOUNT ON;
	
        WITH    cteCompanyAll
                  AS ( SELECT   wCompNo ,
                                CASE WHEN mc.wCompNo = 30 THEN 'manila'
                                     ELSE wLocation
                                END AS wLocation ,
                                CASE WHEN mc.wCompNo = 30 THEN 'philip02'
                                     ELSE wLocationGrp
                                END AS wLocationGrp
                       FROM     dbo.mCompany mc
                       WHERE    mc.wStatus = 'A'
                                AND ( mc.wLocationGrp = @pLocationGrp
                                      OR @pLocationGrp = ''
                                    )
                     ),
                cteCompany
                  AS ( SELECT   wLocation ,
                                wLocationGrp
                       FROM     cteCompanyAll mc
                       WHERE    ( mc.wLocationGrp = @pLocationGrp
                                  OR @pLocationGrp = ''
                                )
                       GROUP BY mc.wLocation ,
                                mc.wLocationGrp
                     ),
                cteAccountingMisc
                  AS ( SELECT   acMisc.wYearMth ,
                                ami.wLocationGrp ,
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
                                AND ( ami.wLocationGrp = @pLocationGrp
                                      OR @pLocationGrp = ''
                                    )
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                       GROUP BY acMisc.wYearMth ,
                                ami.wLocationGrp ,
                                acMisc.wStatus
                     ),
                tCount
                  AS ( SELECT   COUNT(*) AS wRecordCount
                       FROM     cteAccountingMisc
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
            FROM    cteAccountingMisc AS acct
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
