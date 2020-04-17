SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetCustWinLossRemark_Offline_Sync]
(
    @pCompNo INT,
    @pCustWinLossRID BIGINT,
    @pOfflineDtlRID BIGINT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --result set
    --DECLARE @sReturnRowID TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sReturnRowID; RETURN
    --end result

    DECLARE @sBeginTranCount INT = 0,
            @sDocHandle INT;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- Start Update Mapping with Online RID
        ;
        WITH cteData (wTableName, wOnlineRID, wMappingStr)
        AS (
           -- Map new eCustWinLossRemark
           SELECT 'eCustWinLossRemark' AS wTableName,
                  ecwlr.RowID AS wOnlineRID,
                  ecwlt.wGuid + '_' + ecwlr.wRemarkType + '_' + CAST(ecwlr.wSeqNo AS VARCHAR(50)) AS wMappingStr
           FROM RollsMary.dbo.eCustWinLossTran ecwlt
               INNER JOIN RollsMary.dbo.eCustWinLossRemark ecwlr
                   ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'
                 AND ecwlt.RowID = @pCustWinLossRID
           UNION ALL

           -- Map new eCustWinLossReading
           SELECT 'eCustWinLossReading' AS wTableName,
                  ecwlr.RowID AS wOnlineRID,
                  ecwlt.wGuid + '_' + CAST(ecwlr.wSeqNo AS VARCHAR(50)) AS wMappingStr
           FROM RollsMary.dbo.eCustWinLossTran ecwlt
               INNER JOIN RollsMary.dbo.eCustWinLossReading ecwlr
                   ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'
                 AND ecwlt.RowID = @pCustWinLossRID)
        UPDATE eotdm
        SET eotdm.wOnlineRID = cd.wOnlineRID
        FROM RollsMary.dbo.eOfflineTranDtlMapping eotdm
            INNER JOIN cteData cd
                ON cd.wTableName = eotdm.wTableName
                   AND cd.wMappingStr = eotdm.wMappingStr
        WHERE wHeadTranDtlRID = @pOfflineDtlRID

        -- End Update Mapping with Online RID
        ;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 70001;
        END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate != 0
                ROLLBACK;

            -- Write Log
            EXEC RollsMary.spa.WriteErrorLog @pCompNo,
                                   @pCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;

    END CATCH;
END;
GO
