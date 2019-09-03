SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/* 
For HQ only 
*/
CREATE PROCEDURE [spq].[GetIOUTranOALst]
    -- EXEC [spq].[GetIOUTranOALst] 10, '2018-03-14 18:12:37.2827190'
    -- EXEC [spq].[GetIOUTranOALst] 0, null

    @pCompNo INT,
    @pLastOfflineDateTime DATETIME2
AS
BEGIN
    SET @pCompNo = ISNULL(@pCompNo, 0);

    SELECT iouOA.RowID AS RowID,
           iouOA.wCompNo,
           iouOA.wCurDateTime,
           iouOA.wIOURefNo,
           iouOA.wOARefNo,
           iou.RowID AS wIOUTranRowID,
           iou.wAgentCodeIn,
           iou.wAgentStaff,
           iou.wBorrower,
           iou.wOrgDate,
           iou.wTranType,
           iou.wIOUType,
           iou.wCurrCode,
           iou.wAmount,
           iou.wPenaltyRtnAmount,
           iou.wReturnType,
           iou.wRollSource,
           u.wCName,
           eoo.RowID AS wOfflineOARowID,
           eoo.wTranType AS wOfflineOATranType,
           eoo.wIOUType AS wOfflineOAIOUType,
           eoo.wCurrCode AS wOfflineOACurrCode,
           eoo.wAmount AS wOfflineOAAmount,
           eoo.wPenaltyRtnAmount AS wOfflineOAPenaltyRtnAmount,
           eoo.wReturnType AS wOfflineOAReturnType,
           eoo.wStatus AS wOfflineOAStatus,
           eoo.wRollSource AS wOfflineOARollSource,
           eoo.wBatchID AS wOfflineOABatchID
    FROM dbo.eIOUTranOA iouOA
        INNER JOIN dbo.eIOUTran iou
            ON iou.RowID = iouOA.wIOURID
        LEFT JOIN dbo.mUsr AS u WITH
        (NOLOCK)
            ON iou.wUpdBy = u.RowID
        LEFT JOIN dbo.eOfflineOA eoo
            ON (
                   eoo.wCompNo = iouOA.wCompNo
                   AND eoo.wRefNo = iouOA.wIOURefNo
                   AND eoo.wOARefNo = iouOA.wOARefNo
               )
    WHERE (
              @pCompNo = 0
              OR iouOA.wCompNo = @pCompNo
          )
          AND
          (
              ISNULL(@pLastOfflineDateTime, '') = ''
              OR iouOA.wCurDateTime > @pLastOfflineDateTime
          );
END;
GO
