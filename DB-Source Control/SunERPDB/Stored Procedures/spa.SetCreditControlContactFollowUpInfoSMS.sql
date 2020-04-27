SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControlContactFollowUpInfoSMS]
	@pTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTotalSMS INT,
			@sSuccessfulRecords INT = 0,
			@sNow DATE = CAST(dbo.fnUTC8Now() AS DATE),
			@sRowID BIGINT,
			@sCompNo INT

	DECLARE @sDataSet_SetCreditControlContact TABLE(
			RowNum INT,
			RowID BIGINT,
			CompNo INT
	)
	
	INSERT INTO @sDataSet_SetCreditControlContact(
		RowNum,
		RowID,
		CompNo
	)
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		CompNo
    FROM 
		dbo.CreditControlContact AS ccc WITH (NOLOCK)
	WHERE
		ccc.NextFollowDate > @sNow

	SELECT @sTotalSMS = COUNT(1) FROM @sDataSet_SetCreditControlContact
	
	IF @sTotalSMS > 0
    BEGIN TRY
		DECLARE @sLoopStart INT = 1,
				@sXML_SMSQue             XML = NULL,
				@sJsonSMSQueRequest      NVARCHAR(4000)
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
		WHILE (@sLoopStart <= @sTotalSMS)
		BEGIN
			SELECT
				@sRowID = RowID,
				@sCompNo = CompNo
			FROM
				@sDataSet_SetCreditControlContact 
			WHERE 
				RowNum = @sLoopStart

				SET @sJsonSMSQueRequest =
			(
				SELECT 'CREDIT_CONTROL_CONTACT_FOLLOWUP_INFO'                                      AS pSMSType,
					   ccc.AgentCodeIn                                            AS pAgentCodeIn,
					   ccc.RowID                                                  AS pRowID,
					   NULL                                                    AS pUUID,
					   NULL                                                      AS pRefNoBPlay,
					   NULL                                                      AS pCageCName,
					   NULL                                                      AS pCageEName,
					   ccc.CompNo                                              AS pCompNo,
					   ''                                                        AS pCageCodeIn,
					   ccc.UpdBy                                                  AS pUpdBy,
					   JSON_QUERY('["01150001", "01150011"]') AS pAdditionalRecipients
				FROM dbo.CreditControlContact AS ccc
				WHERE ccc.RowID = @sRowID
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0                    AS RowID,
					@sCompNo         AS CompNo,
					'CREDIT_CONTROL_CONTACT_FOLLOWUP_INFO' AS SMSType,
					@sRowID              AS ReferRID,
					''               AS UUID,
					@sJsonSMSQueRequest  AS JsonRequest,
					''                   AS JsonContent,
					'O'                  AS RecStatus,
					GETDATE()            AS CrtDT,
					1000000000       AS CrtBy,
					GETDATE()            AS UpdDT,
					1000000000       AS UpdBy,
					''                   AS Response,
					5                    AS Priority,
					GETDATE()            AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
									@pActionType = 'I',
									@pMainCompNo = @sCompNo,
									@pTestMode = @pTestMode,
									@pIsReturnRID = 'N',
									@pNonceToken = '',
									@pErrCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT;
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
				ELSE
				BEGIN
					SET @sSuccessfulRecords = @sSuccessfulRecords + 1
				END
			Set @sLoopStart = @sLoopStart + 1
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
			BEGIN
				ROLLBACK;
			END
			ELSE
			BEGIN
				COMMIT;
			END
		END
		SELECT @sSuccessfulRecords AS SuccessfulRecords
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
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @sCompNo, @sCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
END
GO
