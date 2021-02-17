SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetDailyLabelRecal]
(
	/*
	Description:
	************
	拎返labelSet 要Recal既LABEL 做Recal

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [util].[SetDailyLabelRecal] '1000048718', 'N'
	
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pIsUpdate		CHAR(1)
)
	AS
	BEGIN
	SET NOCOUNT ON;


	DECLARE @sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
			@sIsUpdate			CHAR(1)     = @pIsUpdate
	DECLARE @pErrCode INT ,
	        @pErrMsg NVARCHAR(200);

	BEGIN TRY
		EXEC util.SetAgentLabel_ROLLING @pAgentCodeIn = @sAgentCodeIn ,           -- varchar(14)
										@pIsUpdate = @sIsUpdate ,              -- char(1)
										@pErrCode = @pErrCode OUTPUT , -- int
										@pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END
				
		EXEC util.SetAgentLabel_NEWCREDITEXPIRED @pAgentCodeIn = @sAgentCodeIn ,            -- varchar(14)
		                                         @pIsUpdate = @sIsUpdate ,               -- char(1)
		                                         @pErrCode = @pErrCode OUTPUT , -- int
		                                         @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		EXEC util.SetAgentLabel_MD @pAgentCodeIn = @sAgentCodeIn ,            -- varchar(14)
		                           @pIsUpdate = @sIsUpdate ,               -- char(1)
		                           @pErrCode = @pErrCode OUTPUT , -- int
		                           @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		EXEC util.SetAgentLabel_CREDIT @pAgentCodeIn = @sAgentCodeIn ,            -- varchar(14)
		                           @pIsUpdate = @sIsUpdate ,               -- char(1)
		                           @pErrCode = @pErrCode OUTPUT , -- int
		                           @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END
		

		EXEC util.SetAgentLabel_AGENTDATA @pAgentCodeIn = @sAgentCodeIn,           -- varchar(14)
		                                  @pIsUpdate = @sIsUpdate,              -- char(1)
		                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		EXEC util.SetAgentLabel_PITTRAN @pAgentCodeIn = @sAgentCodeIn,           -- varchar(14)
		                                @pIsUpdate = @sIsUpdate,              -- char(1)
		                                @pErrCode = @pErrCode OUTPUT, -- int
		                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		EXEC util.SetAgentLabel_CREDITCONTROL @pAgentCodeIn = @sAgentCodeIn,    -- varchar(14)
                                      @pIsUpdate = @sIsUpdate,					-- char(1)
                                      @pUpdBy = NULL,							-- bigint
                                      @pIsSysGen = 'Y',							-- varchar(1)
                                      @pErrCode = @pErrCode OUTPUT,				-- int
                                      @pErrMsg = @pErrMsg OUTPUT				-- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

	END TRY
	    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);	
      
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
        
      
    END CATCH;

	
END
GO
