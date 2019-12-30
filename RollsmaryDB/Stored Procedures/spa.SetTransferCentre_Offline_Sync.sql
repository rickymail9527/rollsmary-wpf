SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTransferCentre_Offline_Sync]
	(
		@pCompNo INT ,
		@pChipTranRID BIGINT ,
		@pOfflineDtlRID BIGINT ,
		@pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pErrCode INT = 0 OUTPUT ,
		@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--result set
	--DECLARE @sReturnRowID TABLE (
	--RowID  BIGINT
	--)     
	--SELECT * FROM @sReturnRowID; RETURN
	--end result 

	DECLARE @sBeginTranCount INT = 0,
			@sChipTranOfflineRID BIGINT;

	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
			@pErrMsg = '';

    BEGIN TRY
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

		-- Start Update Mapping with Online RID
		;
		-- Update eChipTran
		UPDATE eotdm
		SET wOnlineRID = ect.RowID, @sChipTranOfflineRID = wOfflineRID
		FROM dbo.eOfflineTranDtlMapping eotdm
		INNER JOIN dbo.eChipTran ect ON ect.RowID = @pChipTranRID AND eotdm.wMappingStr = ect.wGuid
		WHERE eotdm.wHeadTranDtlRID = @pOfflineDtlRID;

		-- Update eChipTranMapping
		WITH cteData AS (
			SELECT ectm.RowID AS wOnlineRID, CAST(@sChipTranOfflineRID AS VARCHAR(50)) + '_' + CAST(ectm.wRefRid AS VARCHAR(50)) AS wMappingStr
			FROM dbo.eChipTranMapping ectm
			WHERE ectm.wChipTranRid = @pChipTranRID
		)
		UPDATE eotdm
		SET eotdm.wOnlineRID = cd.wOnlineRID
		FROM dbo.eOfflineTranDtlMapping eotdm
		INNER JOIN cteData cd ON cd.wMappingStr = eotdm.wMappingStr
		WHERE eotdm.wHeadTranDtlRID = @pOfflineDtlRID;
		-- End Update Mapping with Offline RID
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
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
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
                EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName,
                    @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;             			
                      
    END CATCH;
END
GO
