SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetAgentAccFormTranLog]
/*
	Description:
	************
	This SP is used to log the raw data of Agent forms for PDF Preview/ Generation

	Remarks: 
	********
	
	Example Execution:
	******************

	*/
	@pRowID						BIGINT,
	@pAgentCodeIn				VARCHAR(14),
	@pXMLAgentData				XML,
	@pXMLAgentExtData			XML,
	@pXMLUsrSMSTelData			XML,
	@pXMLAuthAccessData			XML,
	@pXMLSunAppsPermissionData	XML, -- added on 26/11/2019
	@pSeqNo						INT,
	@pFormNumber				VARCHAR(20),
	@pAccFormSignID			BIGINT,
	@pAgentType				VARCHAR(10),
	@pTermsVer				INT, -- added on 19/07/2019
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE
    @sThisTableName			VARCHAR(50) = 'AgentAccFormTranLog', -- For RowID
    @sBeginTranCount		INT = 0,
    --@sRecCount				INT = 0,
    --@sRuningIndex			INT = 1,
    @sRowID					BIGINT = 0,
	@sTermsVer				INT = @pTermsVer;

	-- set trancount 
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	-- get newest TermsVersion if @sTermsVer is Null
	-- IF clause added on 19/07/2019
	IF @sTermsVer IS NULL BEGIN
		SELECT TOP(1)
		@sTermsVer = appt.TermsVer
		FROM dbo.AppTerms appt
		WHERE
		 appt.RecStatus = 'A'  -- RecStatus -> 'A' means newest Record 
	END
	-- declare table

	DECLARE @vDataSet_AgentAccFormTranLog TABLE (
		RowNum          BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT,
        SeqNo			INT,
        AgentType		VARCHAR(10),
		AgentCodeIn		VARCHAR(14),
        FormNumber		VARCHAR(20),
		TermsVer		INT,
        AgentData		XML,		
        AgentExtData	XML,
        AccFormSignID	BIGINT,
        UsrSMSTelData	XML,
        AuthAccessData	XML,
		SunAppsPermissionData XML  -- added on 26/11/2019
	);

	INSERT INTO @vDataSet_AgentAccFormTranLog
	(
	    RowID,
	    SeqNo,
	    AgentType,
		AgentCodeIn,
	    FormNumber,
		TermsVer,
	    AgentData,
	    AgentExtData,
	    AccFormSignID,
	    UsrSMSTelData,
	    AuthAccessData,
		SunAppsPermissionData  -- added on 26/11/2019
	)
	VALUES
	(   
		@pRowID,    -- RowID - bigint
		@pSeqNo,    -- SeqNo - int
		@pAgentType,   -- AgentType - varchar(10)
		@pAgentCodeIn,   -- AgentCodeIn - varchar(14)
		@pFormNumber,   -- FormNumber - varchar(20)
		@sTermsVer,		
		@pXMLAgentData, -- AgentData - xml
		@pXMLAgentExtData, -- AgentExtData - xml
		@pAccFormSignID,    -- AccFormSignID - bigint
		@pXMLUsrSMSTelData, -- UsrSMSTelData - xml
		@pXMLAuthAccessData,  -- AuthAccessData - xml
		@pXMLSunAppsPermissionData -- SunAppsPermissionData - xml -- added on 26/11/2019
	)


	BEGIN TRY
	-- if @pActionType = 'I'
	-- Get RowID 
		IF @pActionType = 'I' BEGIN
			UPDATE @vDataSet_AgentAccFormTranLog SET RowID = 0;
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
			UPDATE @vDataSet_AgentAccFormTranLog 
			SET RowID = @sRowID 
			WHERE RowNum = 1 -- we assume there's only one record



			INSERT INTO dbo.AgentAccFormTranLog
			(
			    RowID,
			    SeqNo,
			    AgentType,
				AgentCodeIn,
			    FormNumber,
				TermsVer,
			    AgentData,
			    AgentExtData,
			    AccFormSignID,
			    UsrSMSTelData,
			    AuthAccessData,
				SunAppsPermissionData -- added on 26/11/2019
			)
			SELECT
            RowID,
            SeqNo,
            AgentType,
			AgentCodeIn,
            FormNumber,
			TermsVer,
            AgentData,
            AgentExtData,
            AccFormSignID,
            UsrSMSTelData,
            AuthAccessData,
			SunAppsPermissionData -- added on 26/11/2019
			FROM 
			@vDataSet_AgentAccFormTranLog


		END
		ELSE IF  @pActionType = 'U' BEGIN
			UPDATE	aaft
			SET
            SeqNo = tmp.SeqNo,
            AgentType = tmp.AgentType,
            FormNumber = tmp.FormNumber,
			TermsVer = tmp.TermsVer,
            AgentData = tmp.AgentData,
            AgentExtData = tmp.AgentData,
            AccFormSignID = tmp.AccFormSignID,
            UsrSMSTelData = tmp.UsrSMSTelData,
            AuthAccessData = tmp.AuthAccessData,
			SunAppsPermissionData = tmp.SunAppsPermissionData  -- added on 26/11/2019
			FROM 
			dbo.AgentAccFormTranLog aaft
			INNER JOIN @vDataSet_AgentAccFormTranLog tmp
			ON tmp.RowID = aaft.RowID
		END
		ELSE IF @pActionType = 'D' BEGIN        	
            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END


	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		--SELECT 
        	SET @sErrorNum = ERROR_NUMBER()
            SET @sCatchErrorMessage = ERROR_MESSAGE()
            SET @xstate = XACT_STATE()
		    SET  @sProcedureName = OBJECT_NAME(@@PROCID)
		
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
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;


END


GO
