SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIOUTranOALst]
	-- EXEC [spq].[GetIOUTranOALst] 10, '2018-03-14 18:12:37.2827190'
	-- EXEC [spq].[GetIOUTranOALst] 0, null

    @pCompNo INT ,
    @pLastOfflineDateTime DATETIME2
AS
    BEGIN
        SET @pCompNo = ISNULL(@pCompNo, 0);

        SELECT  iouOA.wCompNo ,
                iouOA.wCurDateTime ,
                iouOA.wIOURefNo ,
                iouOA.wOARefNo ,
                iou.wAgentCodeIn ,
                iou.wAgentStaff ,
                iou.wBorrower ,
                iou.wCurrCode ,
                iou.wAmount ,
                iou.wPenaltyRtnAmount ,
                iou.wTranType ,
                iou.wOrgDate ,
                u.wCName
        FROM    dbo.eIOUTranOA iouOA
                INNER JOIN dbo.eIOUTran iou ON iou.RowID = iouOA.wIOURID
                LEFT JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON iou.wUpdBy = u.RowID
        WHERE   ( @pCompNo = 0
                  OR iouOA.wCompNo = @pCompNo
                )
                AND 
				(
					ISNULL(@pLastOfflineDateTime,'') = '' OR iouOA.wCurDateTime > @pLastOfflineDateTime
				);
    END;
GO
