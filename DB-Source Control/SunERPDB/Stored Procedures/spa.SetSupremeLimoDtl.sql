SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSupremeLimoDtl]
    (
        @pBaseJson        nvarchar(max),
        @pJson            nvarchar(max),
        @pResultJson      nvarchar(max) OUTPUT,
        @pErrCode         int = 0 OUTPUT,
        @pErrMsg          nvarchar(200) OUTPUT
    )
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	-- For Generate sp output
	--DECLARE @sRtn TABLE (
	--	RowID BIGINT
    --)
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sTableName      varchar(50) = 'SupremeLimoDtl',
        @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''

    SELECT *
    INTO   #BaseJsonDataTable
    FROM
        dbo.fnGetBaseJson(@pBaseJson)

    SELECT *
    INTO #sDataSet_SetSupremeLimoDtl
    FROM
		OPENJSON(@pJson)
    WITH (
        [RowID] bigint '$.RowID', [LimoRid] bigint '$.LimoRid', [SeqNo] int '$.SeqNo', [PointName] nvarchar(200) '$.PointName', [Longitude] numeric(14, 10) '$.Longitude', [Latitude] numeric(14, 10) '$.Latitude', [CrtTimestamp] datetime2 '$.CrtTimestamp', [UpdDT] datetime2 '$.UpdDT', RecordState varchar(1)
    )

    CREATE TABLE #sResultTable_SetSupremeLimoDtl(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimoDtl WHERE RecordState = 'I') BEGIN
            INSERT INTO [dbo].[SupremeLimoDtl]([LimoRid], [SeqNo], [PointName], [Longitude], [Latitude], [CrtTimestamp], [UpdDT])
            OUTPUT INSERTED.RowID
            INTO #sResultTable_SetSupremeLimoDtl 
            SELECT [LimoRid], [SeqNo], [PointName], [Longitude], [Latitude], @sNow, @sNow FROM #sDataSet_SetSupremeLimoDtl WHERE RecordState = 'I'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimoDtl WHERE RecordState = 'U') BEGIN
            UPDATE sld_t SET 
					LimoRid = ISNULL(tmp.LimoRid, sld_t.LimoRid), 
					SeqNo = ISNULL(tmp.SeqNo, sld_t.SeqNo), 
					PointName = ISNULL(tmp.PointName, sld_t.PointName), 
					Longitude = ISNULL(tmp.Longitude, sld_t.Longitude), 
					Latitude = ISNULL(tmp.Latitude, sld_t.Latitude), 
					UpdDT = @sNow

            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeLimoDtl 
            FROM [dbo].[SupremeLimoDtl] sld_t INNER JOIN #sDataSet_SetSupremeLimoDtl tmp ON sld_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U'
        END

        IF EXISTS (SELECT 1 FROM #sDataSet_SetSupremeLimoDtl WHERE RecordState = 'D') BEGIN
            UPDATE sld_t SET RecStatus = 'T', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, sld_t.UpdBy)
            OUTPUT tmp.RowID
            INTO #sResultTable_SetSupremeLimoDtl 
            FROM [dbo].[SupremeLimoDtl] sld_t INNER JOIN #sDataSet_SetSupremeLimoDtl tmp ON sld_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D'
        END
		
        SET @pResultJson = (SELECT RowID FROM #sResultTable_SetSupremeLimoDtl FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_SetSupremeLimoDtl 
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000),
				@sMainCompNo	INT;
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
			SET @sMainCompNo = 95;
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
    
    DROP TABLE IF EXISTS #sResultTable_SetSupremeLimoDtl
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sDataSet_SetSupremeLimoDtl
END
GO
