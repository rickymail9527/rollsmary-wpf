SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustWinLossDtl]
    (
      @pTranRID BIGINT ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1
	)
AS
    BEGIN
        SET NOCOUNT ON;

        WITH cteAllCustWinLossDtl AS (
			SELECT RowID, wCustWinLossTranRID, wTableCodeIn, wSeatID, wCapital, wWinLoss, wRolling, wUpdBy, wUpdDt
			FROM dbo.eCustWinLossDtl AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCustWinLossTranRID, wTableCodeIn, wSeatID, wCapital, wWinLoss, wRolling, wUpdBy, wUpdDt 
			FROM arch.vwCustWinLossDtl AS vct WITH (nolock)
		),    cteData
                  AS ( SELECT   RowID ,
                                wCustWinLossTranRID ,
                                wTableCodeIn ,
                                wSeatID ,
                                wCapital ,
                                wWinLoss ,
                                wRolling ,
                                wUpdBy ,
                                wUpdDt
                       FROM     cteAllCustWinLossDtl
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
GO
