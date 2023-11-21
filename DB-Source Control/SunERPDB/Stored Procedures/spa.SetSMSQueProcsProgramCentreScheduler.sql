SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsProgramCentreScheduler]
(
	@pNow DATETIME2,
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sNow DATETIME2 = ISNULL(@pNow, dbo.fnUTC8Now()),
		@sToday DATE
	SET @sToday = CAST(@sNow AS DATE)
	--DECLARE @sResult TABLE (
	--	IsOver BIT
	--)
	--SELECT * FROM @sResult
	--RETURN;

    DECLARE @sSentList TABLE (
		RowNum BIGINT,
		SMSType VARCHAR(50),
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		CompNo INT,
		CageCodeIn VARCHAR(14)
	)
	INSERT INTO
		@sSentList
	SELECT
		ROW_NUMBER() OVER(ORDER BY SeqNo, RowID),
		SMSType,
		RowID,
		AgentCodeIn,
		CompNo,
		CageCodeIn
	FROM
		(SELECT
			'PROGRAM_CENTRE_START' AS SMSType,
			RowID,
			AgentCodeIn,
			pc.CompNo,
			pc.CageCodeIn,
			1 AS SeqNo
		FROM
			dbo.ProgramCentre pc WITH (NOLOCK)
		WHERE
			pc.RecStatus = 'A'
		AND
			pc.StartDate = @sToday
		UNION ALL
		SELECT
			'PROGRAM_CENTRE_FINISH' AS SMSType,
			RowID,
			AgentCodeIn,
			pc.CompNo,
			pc.CageCodeIn,
			2 AS SeqNo
		FROM
			dbo.ProgramCentre pc WITH (NOLOCK)
		WHERE
			pc.RecStatus = 'A'
		AND
			pc.EndDate = @sToday) pc

	IF EXISTS(SELECT 1 FROM @sSentList)
	BEGIN
		DECLARE 
			@sRuningIndex INT = 1,
			@sRecCount INT,
			@sSMSType VARCHAR(50),
			@sRowID BIGINT,
			@sCompNo INT,
			@sSMSQueRequest      NVARCHAR(4000),
			@sXML_SMSQue XML = NULL ,
			@sBeginTranCount	INT = 0

		SELECT @sRecCount = COUNT(1) FROM @sSentList
		BEGIN TRY
			SET @sBeginTranCount = @@trancount;
				
					-- Try to make the transaction scope as small as possible to reduce locking
					IF @sBeginTranCount = 0
					BEGIN
						BEGIN TRAN;
					END;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT
					@sSMSType = SMSType,
					@sRowID = RowID,
					@sCompNo = CompNo
				FROM
					@sSentList
				WHERE
					RowNum = @sRuningIndex

				SELECT  
					@pErrCode = 0 ,
					@pErrMsg = '';
				SET @sSMSQueRequest =
					(
						SELECT  
							SMSType                                      AS pSMSType,
							AgentCodeIn                                            AS pAgentCodeIn,
							RowID                                                  AS pRowID,
							''                                                    AS pUUID,
							CompNo                                              AS pCompNo,
							CageCodeIn                                          AS pCageCodeIn
						FROM 
							@sSentList
						WHERE
							RowNum = @sRuningIndex
						FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
					);
				IF @sSMSQueRequest IS NOT NULL
				BEGIN
					SET @sXML_SMSQue =
					(
						SELECT --TOP 1
							0                    AS RowID,
							@sCompNo         AS CompNo,
							@sSMSType AS SMSType,
							@sRowID              AS ReferRID,
							''               AS UUID,
							@sSMSQueRequest  AS JsonRequest,
							''                   AS JsonContent,
							'O'                  AS RecStatus,
							@sNow           AS CrtDT,
							1000000000				AS CrtBy,
							@sNow            AS UpdDT,
							1000000000				 AS UpdBy,
							''                   AS Response,
							5                    AS Priority,
							@sNow           AS ActionDT,
							0				AS FailCount
						FOR XML RAW('Record'), ROOT('DataSet')
					);
					EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
														@pActionType = 'I',
														@pMainCompNo = @sCompNo,
														@pTestMode = 0,
														@pIsReturnRID = 'N',
														@pNonceToken = '',
														@pErrCode = @pErrCode OUTPUT,
														@pErrMsg = @pErrMsg OUTPUT;
					IF @pErrCode > 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END
		
			
				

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
				EXEC spa.WriteErrorLog @sCompNo,
										@sCompNo,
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
	SELECT * FROM @sSentList
END;
GO
