
CREATE PROCEDURE [spq].[GetCorpEventLst]
  @pEventName NVARCHAR(50),
  @pDateFrom DATETIME2,
  @pDateTo DATETIME2,
  @pEventType VARCHAR(30),
  @pStatus CHAR(1),
  @pLangCd VARCHAR(30),
  @pPageSize INT = 999,
  @pPageNum INT = 1
AS
  BEGIN
/* Test Call
EXEC spq.GetCorpEventLst '', '2017-01-02', '2017-01-02', '', 'A', 'en-GB', 20, 1
EXEC spq.GetCorpEventLst ' ', NULL, NULL, ' ', ' ', 'en-GB', 20, 1
*/
	
    SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pEventName = ISNULL(@pEventName, '');
    SET @pDateFrom = ISNULL(@pDateFrom, '0001-01-01');
    SET @pDateTo = ISNULL(@pDateTo, '9999-12-31'); 

    WITH  tResult
            AS ( SELECT
			-- PRINT [dbo].[fnGetAllFieldNameInTable]('eCorpEvent', 'ce', 'N', '', '', '')
                        ce.RowID,
                        ce.wName,
                        ce.wCategory,
                        ce.wSubCategory,
                        ce.wIsCharged,
                        ce.wStartDt,
                        ce.wEndDt,
                        ce.wGuestInvited,
                        ce.wGuestAttend,
						ce.wCfmGuestAttend,
						ce.wRemark,
                        ce.wStatus,
                        ce.wCrtDt,
                        ce.wUpdDt,
                        wCategoryName = lu.wTitle,
                        CASE WHEN @pLangCd = 'en-GB' THEN usr.wName
                             ELSE usr.wCName
                        END AS wUpdByCName,
                        CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName
                             ELSE crusr.wCName
                        END AS wCreatedByCName
                 FROM   dbo.eCorpEvent ce
                 LEFT JOIN [RollsMary].[dbo].[mUsr] usr
                 ON     usr.RowID = ce.wUpdBy
                 LEFT JOIN [RollsMary].[dbo].[mUsr] crusr
                 ON     crusr.RowID = ce.wCrtBy
                 LEFT JOIN dbo.mLookUp lu
                 ON     ce.wCategory = wCode
                        AND lu.wType = 'PROGRAMME_TYPE'
                        AND lu.wLangCd = @pLangCd
                 WHERE  ( @pEventName = ''
                          OR ce.wName LIKE @pEventName + '%' )
                        AND ((ce.wStartDt BETWEEN @pDateFrom AND @pDateTo)
                             AND (ce.wEndDt BETWEEN @pDateFrom AND @pDateTo))
                        AND ( @pEventType = ''
                              OR ce.wCategory = @pEventType )
                        AND ( @pStatus = ' '
                              OR ce.wStatus = @pStatus )),
          tCount
            AS ( SELECT wRecordCount = COUNT(*)
                 FROM   tResult)
      SELECT  tResult.*,
              wRecordCount
      FROM    tResult,
              tCount
      ORDER BY tResult.wUpdDt DESC
              OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
	OPTION (RECOMPILE);


  END;