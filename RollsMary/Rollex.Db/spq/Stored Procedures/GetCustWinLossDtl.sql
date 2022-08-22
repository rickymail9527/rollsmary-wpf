
CREATE PROCEDURE [spq].[GetCustWinLossDtl]
    (
      @pTranRID BIGINT ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1
	)
AS
    BEGIN
        SET NOCOUNT ON;

        WITH    cteData
                  AS ( SELECT   RowID ,
                                wCustWinLossTranRID ,
                                wTableCodeIn ,
                                wSeatID ,
                                wCapital ,
                                wWinLoss ,
                                wRolling ,
                                wUpdBy ,
                                wUpdDt
                       FROM     dbo.eCustWinLossDtl
                       WHERE    wCustWinLossTranRID = @pTranRID
                     ),
                cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wCnt
                       FROM     cteData cd
                     )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY cd.wSeatID
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
    END