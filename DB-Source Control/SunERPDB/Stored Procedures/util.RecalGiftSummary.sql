SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[RecalGiftSummary] (
    @pUpdate BIT = 1,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
    BEGIN	  
        DECLARE @sSetJSON NVARCHAR(MAX);
        CREATE TABLE #sTmpProblemRecords (
            GiftSummaryRID BIGINT,
            OnHoldQty INT,
            UsedQty INT,
            CancelledQty INT,
            DeletedQty INT
        )

        INSERT INTO #sTmpProblemRecords 
        EXEC [spq].[GetGiftSummaryDataIntegrity] 

        -- SELECT * FROM #sTmpProblemRecords

        SELECT * 
        INTO #sTmpGiftSummaryTran
        FROM (
            SELECT tmp.GiftSummaryRID, Qty = SUM(his.Qty), IsUnlimited = 0  
            FROM #sTmpProblemRecords tmp
            LEFT JOIN dbo.GiftSummaryTran his ON tmp.GiftSummaryRID = his.GiftSummaryRID AND (his.RecStatus IS NULL OR his.RecStatus = 'A')
            WHERE his.IsUnlimited = 0
            GROUP BY tmp.GiftSummaryRID

            UNION ALL

            SELECT tmp.GiftSummaryRID, Qty = 0, IsUnlimited = 1
            FROM #sTmpProblemRecords tmp
            LEFT JOIN dbo.GiftSummaryTran his ON tmp.GiftSummaryRID = his.GiftSummaryRID AND (his.RecStatus IS NULL OR his.RecStatus = 'A')
            WHERE his.IsUnlimited = 1
            GROUP BY tmp.GiftSummaryRID
        ) rs

        SELECT RowID = tmp.GiftSummaryRID, summaryTran.Qty, summaryTran.IsUnlimited, tmp.OnHoldQty, tmp.UsedQty, tmp.CancelledQty, tmp.DeletedQty, AcquiredSource = 'SYSTEM' ,RecordState = 'U', Remark = 'REBUILD'
        INTO #sTmpRebuildResult
        FROM #sTmpProblemRecords tmp
        LEFT JOIN #sTmpGiftSummaryTran summaryTran ON summaryTran.GiftSummaryRID = tmp.GiftSummaryRID

        IF EXISTS (SELECT TOP 1 * FROM #sTmpRebuildResult WHERE RowID IS NULL OR Qty IS NULL OR IsUnlimited IS NULL OR OnHoldQty IS NULL OR UsedQty IS NULL OR CancelledQty IS NULL OR DeletedQty IS NULL)
            BEGIN
                SET @pErrCode = 1000
                SET @pErrMsg = N'NULL Value Found!!'

                SELECT TOP 1 *, Msg = 'Unexpected Error, NULL Value Found!!' FROM #sTmpRebuildResult WHERE RowID IS NULL OR Qty IS NULL OR IsUnlimited IS NULL OR OnHoldQty IS NULL OR UsedQty IS NULL OR CancelledQty IS NULL OR DeletedQty IS NULL
                RETURN;
            END
        ELSE
        BEGIN
            IF @pUpdate = 1
            BEGIN
                SET @sSetJSON = (
                    SELECT *
                    FROM #sTmpRebuildResult
                    FOR JSON PATH
                )
                PRINT ('UPDATE GiftSummary')
                IF @sSetJSON IS NOT NULL
                BEGIN
                    EXECUTE [spa].[SetGiftSummary] NULL, @sSetJSON, NULL, 'N', @pErrCode OUTPUT,@pErrMsg OUTPUT
                    IF @pErrCode > 0
                    BEGIN 
                        ;THROW @pErrCode, @pErrMsg, 1;
                    END
                END
            END

            SELECT * FROM #sTmpRebuildResult
        END

        DROP TABLE IF EXISTS #sTmpProblemRecords
        DROP TABLE IF EXISTS #sTmpGiftSummaryTran
        DROP TABLE IF EXISTS #sTmpRebuildResult
    END;
GO
