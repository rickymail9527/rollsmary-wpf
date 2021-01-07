SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustBlackListList]
    (
      @pCName NVARCHAR(50) = '',
      @pEName NVARCHAR(50) = '',
      @pBeginBirthDate AS DATETIME,
      @pEndBirthDate AS DATETIME,
      @pIDType NVARCHAR(10) = '',
      @pIDNo NVARCHAR(30) = '',
	  @pwIsDICJBlackList NVARCHAR(1) = '',
	  @pwIsCompBlackList NVARCHAR(1) = '',
	  @pwIsGroupBlackList NVARCHAR(1) = '',
      @pPageSize INT = 999,
      @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        WITH    tResult
                  AS ( SELECT   mcbl.RowID,
                                mcbl.wCompNo,
                                mcbl.wCustCName,
                                mcbl.wCustEName,
                                mcbl.wSex,
                                mcbl.wBirthDate,
                                mcbl.wIDType,
                                mcbl.wIDNo,
								mcbl.wIsDICJBlackList,
								mcbl.wIsCompBlackList,
								mcbl.wIsGroupBlackList,
                                mcbl.wRemark,
                                mcbl.wStatus,
                                mcbl.wCurDateTime,
                                mcbl.wUpdBy,
                                mcbl.wUpdDt,
                                p.wCName AS wUpdCName
                       FROM     dbo.mCustBlackList AS mcbl
                                LEFT OUTER JOIN dbo.mUsr AS p ON p.RowID = mcbl.wUpdBy
                       WHERE    ( @pCName = ''
                                  OR @pCName = mcbl.wCustCName
                                )
                                AND ( @pEName = ''
                                      OR @pEName = mcbl.wCustEName
                                    )
                                AND ( @pIDType = ''
                                      OR @pIDType = mcbl.wIDType
                                    )
                                AND ( @pIDNo = ''
                                      OR @pIDNo = mcbl.wIDNo
                                    )
                                AND ( ( @pBeginBirthDate IS NULL
                                        OR mcbl.wBirthDate >= @pBeginBirthDate
                                      )
                                      AND ( @pEndBirthDate IS NULL
                                            OR mcbl.wBirthDate <= @pEndBirthDate
                                          )
                                    )
								 AND ( @pwIsDICJBlackList = ''
                                      OR @pwIsDICJBlackList = mcbl.wIsDICJBlackList
                                    )
								 AND ( @pwIsCompBlackList = ''
                                      OR @pwIsCompBlackList = mcbl.wIsCompBlackList
                                    )
								 AND ( @pwIsGroupBlackList = ''
                                      OR @pwIsGroupBlackList = mcbl.wIsGroupBlackList
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.*,
                    wRecordCount
            FROM    tResult,
                    tCount
            ORDER BY tResult.RowID
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;

GO
