SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompWinLossCompLst]
    (
      @pCode VARCHAR(30) = '',
      @pCName NVARCHAR(50) = '',
      @pPageSize INT = 999,
      @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        WITH    tResult
                  AS ( SELECT   mlu.RowID,
                                mlu.wType,
                                mlu.wCode,
                                mlu.wSeqNo,
                                mlu.wTitle,
                                mlu.wDescr,
                                mlu.wActive,
                                mlu.wUpdBy,
                                mlu.wUpdDt,
                                mlu.wUserLineGrp,
                                mlu.wParentCode,
                                mlu.wCanEdit,
                                mlu.wCanSelect,
                                p.wCName AS wUpdCName
                       FROM     dbo.mLookUp AS mlu
                                LEFT OUTER JOIN dbo.mUsr AS p ON p.RowID = mlu.wUpdBy
                       WHERE    mlu.wType = 'ACCT_WL_COMP'
                                AND ( ISNULL(@pCode, '') = ''
                                      OR @pCode = mlu.wCode
                                    )
                                AND ( ISNULL(@pCName, '') = ''
                                      OR @pCName = mlu.wTitle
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
            ORDER BY tResult.wCode
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;


GO
