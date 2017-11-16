
CREATE PROCEDURE [spq].[GetContactTranLst]
  @pDeptCd VARCHAR(15),
  @pCategoryCd	VARCHAR(30),
  @pStatus CHAR(1),
  @pFromDateTime DATETIME2,
  @pToDateTime DATETIME2,
  @pLangCd VARCHAR(30),
  @pPageSize INT = 999,
  @pPageNum INT = 1
AS
  BEGIN
    SET NOCOUNT ON;	

    SET @pFromDateTime = ISNULL(@pFromDateTime, CAST('1900-01-01' AS DATETIME2));
    SET @pToDateTime = ISNULL(@pToDateTime, CAST('2099-12-31' AS DATETIME2));    	
				
    IF @@trancount = 0
      SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
    WITH  cteData
            AS ( SELECT ct.RowID,
						ct.wRefNo,
                        ct.wContactType,
                        ct.wContactTypeName,
                        ct.wDateFrom,
                        ct.wDateTo,
                        ct.wLocation,
						ct.wCategoryCd,
                        ct.wContactStatus,
                        ct.wUpdDt,
                        ct.wUpdBy,
                        CASE WHEN @pLangCd = 'en-GB' THEN u.wName
                             ELSE u.wCName
                        END AS wUpdByName
                 FROM   dbo.eContactTran ct
                 LEFT JOIN RollsMary.dbo.mUsr u
                 ON     u.RowID = ct.wUpdBy
                 WHERE  ( @pDeptCd = ''
                          OR ct.wDeptCd = @pDeptCd )
                        AND ( @pStatus = ' '
                              OR ct.wStatus = @pStatus )
						AND (@pCategoryCd = '' OR ct.wCategoryCd = @pCategoryCd)
                        AND ( ct.wDateTo >= @pFromDateTime )
                        AND ( ct.wDateFrom < DATEADD(DAY, 1, @pToDateTime) )),
          cteCount
            AS ( SELECT wRecordCount = COUNT(*)
                 FROM   cteData)
      SELECT  d.*,
              c.wRecordCount
      FROM    cteData d,
              cteCount c
      ORDER BY d.wUpdDt DESC
              OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION  ( RECOMPILE );

  END;