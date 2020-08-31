SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetSpecificCommissionApplicationSettleItemSetMap]
(   
	  @pAppRID BIGINT,
	  @pSettleItemSetRIDs VARCHAR(MAX),
	  @pUpdBy BIGINT,
	  @pUpdDt DATETIME2,
	  @pMainCompNo INT,
	  @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sSettleItemSetRIDs VARCHAR(MAX),
			@sBeginTranCount	INT = 0,
			@sNow DATETIME2 = ISNULL(@pUpdDt, dbo.fnUTC8Now())

	SET @sSettleItemSetRIDs = ISNULL(@pSettleItemSetRIDs, '')

	DECLARE @sSettleItemSet TABLE(
		SettleItemSetRID BIGINT
	)
	IF @sSettleItemSetRIDs <> ''
	BEGIN
	INSERT INTO
		@sSettleItemSet
	SELECT CAST(item AS BIGINT) FROM dbo.fnSplit(@sSettleItemSetRIDs,'|') WHERE item <> ''
	END

	SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	BEGIN TRY
    -- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		INSERT INTO
			[dbo].[SpecificCommissionApplicationSettleItemSetMap]
		SELECT
			@pAppRID,
			SettleItemSetRID,
			@sNow,
			@pUpdBy,
			@sNow,
			@pUpdBy
		FROM
			@sSettleItemSet tmp
		WHERE
			NOT EXISTS(SELECT 1 FROM [dbo].[SpecificCommissionApplicationSettleItemSetMap] scasism WHERE AppRID = @pAppRID AND scasism.SettleItemSetRID = tmp.SettleItemSetRID)

		UPDATE
			scasism
		SET
			UpdDt = @sNow,
			UpdBy = @pUpdBy
		FROM
			@sSettleItemSet tmp
		INNER JOIN
			[dbo].[SpecificCommissionApplicationSettleItemSetMap] scasism
		ON
			scasism.AppRID = @pAppRID AND tmp.SettleItemSetRID = scasism.SettleItemSetRID

		IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
			COMMIT;
        END;
	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END
GO
