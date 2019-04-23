SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineOALst]
    @pRowID BIGINT ,
    @pOARefNo VARCHAR(30) ,
    @pRefNo VARCHAR(15) ,
    @pBatchID BIGINT,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;

	   SET @pRowID = ISNULL(@pRowID, 0);
        SET @pOARefNo = ISNULL(@pOARefNo, '');
        SET @pRefNo = ISNULL(@pRefNo, '');
	   SET @pBatchID = ISNULL(@pBatchID, 0);
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        	   

        WITH    cteData
                  AS ( SELECT   oa.RowID ,
                                oa.wOARefNo ,
                                oa.wCompNo ,
                                oa.wCageCodeIn ,
                                mc.wCName AS wCageCName ,
                                oa.wTranType ,
                                oa.wIOUType ,
                                oa.wDate ,
                                oa.wCurDateTime ,
                                oa.wShift ,
                                oa.wRefNo ,
                                oa.wCurrCode ,
                                oa.wAmount ,
                                oa.wPenaltyRtnAmount ,
                                oa.wReturnType ,
                                oa.wPeriodCodeIn ,
                                oa.wStatus ,
                                oa.wRollSource ,
                                oa.wUpdBy ,
                                oa.wUpdDt ,
						  oa.wBatchID ,
                                mu.wCName AS wUpdByCName
                       FROM     dbo.eOfflineOA oa
                                INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn = oa.wCageCodeIn
                                INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = oa.wUpdBy
                       WHERE    oa.wStatus = 'A'
						  AND ( @pRowID = 0
							   OR oa.RowID > @pRowID
							 )
                                AND ( @pOARefNo = ''
                                      OR oa.wOARefNo = @pOARefNo
                                    )
                                AND ( @pRefNo = ''
                                      OR oa.wRefNo = @pRefNo
                                    )
						  AND ( @pBatchID = 0
							   OR oa.wBatchID = @pBatchID
							 )
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.RowID DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
	   
    END;
GO
