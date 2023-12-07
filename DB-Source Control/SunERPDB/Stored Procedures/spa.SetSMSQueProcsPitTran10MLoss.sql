SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsPitTran10MLoss]
(
    @pRowID AS BIGINT, 
	@pUUID AS  VARCHAR(30), 
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
			@sAgentCodeIn	AS VARCHAR(14),
			@sIsPlayer BIT = 0,
			@sUpdBy BIGINT, 
			@sIsCheckOut BIT = 0,
			@sIsOver	BIT = 0,
			@sMainCompNo INT
	--DECLARE @sResult TABLE (
	--	IsOver BIT
	--)
	--SELECT * FROM @sResult
	--RETURN;

    DECLARE @sNow DATETIME2 = GETDATE(),
			@sTriggerDT DATETIME2;

	SELECT
		@sAgentCodeIn = pt.AgentCodeIn,
		@sIsCheckOut = CASE pts.CheckOutSMS WHEN 'Y' THEN 1 ELSE 0 END,
		@sUpdBy = pts.UpdBy,
		@sMainCompNo = pt.CompNo,
		@sTriggerDT = pts.CrtTimestamp
	FROM 
		dbo.PitTranSMS AS pts WITH (NOLOCK)
	INNER JOIN
		dbo.PitTran pt WITH (NOLOCK)
	ON
		pts.PitTranRID = pt.RowID
    WHERE 
		pts.UUID = @pUUID
	AND
		pts.PitTranRID = @pRowID;

	IF @sIsCheckOut = 1 BEGIN
		SELECT @sIsPlayer = CASE WHEN ai.wAgentIdentity IN ( 'GAMBLERS', 'CREDIT_GAMBLERS') THEN 1 ELSE 0 END
		FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;
		DECLARE 
			@s10MLossJsonSMSQueRequest      NVARCHAR(4000),
			@s10MLossXML_SMSQue XML = NULL

		IF @sIsPlayer = 1
		BEGIN
			--Player
			DECLARE @sThisWinLoss              NUMERIC(18, 4),
					@sTotalWinLoss             NUMERIC(18, 4)
			DECLARE @sPitTranTripResult TABLE
			(
				RowID                    BIGINT,
				TripRid                  BIGINT,
				TripTitle                NVARCHAR(30),
				TripStartDateTime        DATETIME2(7),
				TripEndDateTime          DATETIME2(7),
				TripPlayType             NVARCHAR(10),
				TripType                 VARCHAR(10),
				TripRemark               NVARCHAR(200),
				TripStatus               CHAR(1),
				LastTripRid              BIGINT,
				AgentCodeIn              VARCHAR(14),
				AgentCode                NVARCHAR(20),
				AgentCode_Display        NVARCHAR(30),
				AgentName                NVARCHAR(50),
				AgentNickName            NVARCHAR(40),
				AgentWrittenLang         VARCHAR(50),
				CustName                 NVARCHAR(50),
				RollCount                INT,
				IsCageFirst              VARCHAR(1),
				IsGrpFirst               VARCHAR(1),
				Capital                  NUMERIC(18, 4),
				CurrCode                 VARCHAR(3),
				CustWinLoss              NUMERIC(18, 4),
				CustWinLossHKD           NUMERIC(18, 4),
				RecStatus                VARCHAR(1),
				StartTime                DATETIME2(7),
				EndTime                  DATETIME2(7),
				RealStartTime            DATETIME2(7),
				RealEndTime              DATETIME2(7),
				ThisWinLoss              NUMERIC(18, 4),
				WinLoss                  NUMERIC(18, 4),
				Rolling                  NUMERIC(18, 4),
				DaysAfterLastCheckIn     INT,
				DaysAfterLastCheckInComp NVARCHAR(30),
				DaysAfterLastCheckInDate DATETIME2(7),
				PlayType                 VARCHAR(10),
				DaysAfterAgentCreated    INT,
				Country                  NVARCHAR(100),
				Province                 NVARCHAR(20),
				City                     NVARCHAR(20),
				County                   NVARCHAR(20),
				Street                   NVARCHAR(20),
				CRMAgentIdentity         VARCHAR(20),
				FinishAdviceComplaint    INT,
				TotalAdviceComplaint     INT,
				TotalRolling             NUMERIC(18, 4),
				TotalWinLoss             NUMERIC(18, 4),
				MaxRollingKey            NUMERIC(18, 4),
				LastTripStartDateTime    DATETIME2,
				LastTripEndDateTime      DATETIME2,
				LastTripCapital          NUMERIC(18, 4),
				LastTripWinLoss          NUMERIC(18, 4),
				LastTripRolling          NUMERIC(22, 4),
				GiftAmount               NUMERIC(18, 4),
				LastGiftAmount           NUMERIC(18, 4),
				AdviceComplaintType      VARCHAR(30),
				AdviceComplaintRowID     BIGINT,
				GiftRid                  BIGINT,
				LastGiftRid              BIGINT,
				ContactRemark            NVARCHAR(4000),
				OnSiteRemark             NVARCHAR(4000),
				CustRemark               NVARCHAR(500),
				OnSiteContactDatetime    DATETIME2(7),
				OnSiteUsrCName           NVARCHAR(30),
				OnSiteUsrId              VARCHAR(15),
				FollowContactDatetime    DATETIME2(7),
				FollowUsrCName           NVARCHAR(30),
				FollowUsrId              VARCHAR(15),
				FollowTeam               NVARCHAR(30),
				IsAbsent                 CHAR(1),
				AbsentRemark             NVARCHAR(3800),
				BPlayRefNo               VARCHAR(15),
				BPlayAgentPortionStr     NVARCHAR(300),
				ThisRolling              NUMERIC(18, 4),
				OperateType              VARCHAR(5),
				SuggestCompAmt           NUMERIC(18, 4),
				InputType                VARCHAR(10),
				CheckInSMS               CHAR(1),
				CheckOutSMS              CHAR(1),
				EditSMS                  CHAR(1),
				AddCapitalSMS            CHAR(1),
				PotentialSMS             CHAR(1),
				FollowSMS                CHAR(1),
				ThisCompNo               INT,
				ThisCageCodeIn           VARCHAR(14),
				IsHighValued             VARCHAR(1),
				IsStar                   VARCHAR(1),
				IsCredit                 VARCHAR(1),
				SourceType               NVARCHAR(30),
				SourceLocation           NVARCHAR(50),
				AccountType              VARCHAR(15),
				LevelType                NVARCHAR(15),
				CompNo                   INT,
				LineGrpCompCName         NVARCHAR(40),
				CustAgentType            VARCHAR(15),
				PitAuthType              VARCHAR(10),
				CustType                 VARCHAR(10),
				RollTranNo               VARCHAR(14),
				IsHiddenPlay			 CHAR(1)
			);
			INSERT INTO
				@sPitTranTripResult
			EXEC [spq].[GetSMSPitTranTrip] @pRowID, @pUUID, NULL, 1
			SELECT @sTotalWinLoss = WinLoss, @sThisWinLoss = CustWinLossHKD FROM @sPitTranTripResult WHERE RowID = @pRowID
			IF @sTotalWinLoss <= -10000000 OR @sThisWinLoss <= -10000000
			BEGIN				
					SET @s10MLossJsonSMSQueRequest = NULL
					SELECT  
						@pErrCode = 0 ,
						@pErrMsg = '';
					SET @s10MLossJsonSMSQueRequest =
						(
							SELECT  
									'PITTRAN_10MLOSSPLAYER'                                      AS pSMSType,
									pt.AgentCodeIn                                            AS pAgentCodeIn,
									@pRowID                                                  AS pRowID,
									@pUUID                                                    AS pUUID,
									@sMainCompNo                                              AS pCompNo,
									pt.CageCodeIn                                          AS pCageCodeIn,
									@sUpdBy                                                  AS pUpdBy,
									@sTriggerDT													AS pUpdDT
									FROM 
										dbo.PitTran pt WITH (NOLOCK)
									WHERE 
										pt.RowID = @pRowID
							FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
						);
					IF @s10MLossJsonSMSQueRequest IS NOT NULL
					BEGIN
						SET @s10MLossXML_SMSQue =
						(
							SELECT --TOP 1
								0                    AS RowID,
								@sMainCompNo         AS CompNo,
								'PITTRAN_10MLOSSPLAYER' AS SMSType,
								@pRowID              AS ReferRID,
								@pUUID               AS UUID,
								@s10MLossJsonSMSQueRequest  AS JsonRequest,
								''                   AS JsonContent,
								'O'                  AS RecStatus,
								@sNow           AS CrtDT,
								@sUpdBy				AS CrtBy,
								@sNow            AS UpdDT,
								@sUpdBy				 AS UpdBy,
								''                   AS Response,
								5                    AS Priority,
								@sNow           AS ActionDT
							FOR XML RAW('Record'), ROOT('DataSet')
						);
					END
			END
		END
		ELSE
		BEGIN
			--Agent
			DECLARE	@sRollTranHistoies TABLE (
				RowID BIGINT,
				CompNo INT,
				LineGrpCompCName NVARCHAR(40),
				Rolling NUMERIC(18, 4),
				Amt NUMERIC(18, 4),
				CurrCode VARCHAR(3),
				AmtInHKD NUMERIC(18, 4),
				IsCheckOut BIT
			)
			INSERT INTO
				@sRollTranHistoies
			EXEC [spq].[GetSMS10MLossAgentPreviousPitTran] @pRowID, @pUUID

			--Agent
			IF (SELECT SUM(AmtInHKD) FROM @sRollTranHistoies) <= -10000000 OR (SELECT AmtInHKD FROM @sRollTranHistoies WHERE RowID = @pRowID) <= -10000000
			BEGIN					
				SET @s10MLossJsonSMSQueRequest =
					(
						SELECT  
								'PITTRAN_10MLOSSAGENT'                                      AS pSMSType,
								pt.AgentCodeIn                                            AS pAgentCodeIn,
								@pRowID                                                  AS pRowID,
								@pUUID                                                    AS pUUID,
								@sMainCompNo                                              AS pCompNo,
								pt.CageCodeIn                                          AS pCageCodeIn,
								@sUpdBy                                                  AS pUpdBy,
								@sTriggerDT													AS pUpdDT
								FROM 
									dbo.PitTran pt WITH (NOLOCK)
								WHERE 
									pt.RowID = @pRowID
						FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
					);
				IF @s10MLossJsonSMSQueRequest IS NOT NULL
				BEGIN
					SET @s10MLossXML_SMSQue =
					(
						SELECT --TOP 1
							0                    AS RowID,
							@sMainCompNo         AS CompNo,
							'PITTRAN_10MLOSSAGENT' AS SMSType,
							@pRowID              AS ReferRID,
							@pUUID               AS UUID,
							@s10MLossJsonSMSQueRequest  AS JsonRequest,
							''                   AS JsonContent,
							'O'                  AS RecStatus,
							@sNow           AS CrtDT,
							@sUpdBy				AS CrtBy,
							@sNow            AS UpdDT,
							@sUpdBy				 AS UpdBy,
							''                   AS Response,
							5                    AS Priority,
							@sNow           AS ActionDT,
							0				AS FailCount
						FOR XML RAW('Record'), ROOT('DataSet')
					);
				END
			END
		END



		IF @s10MLossXML_SMSQue IS NOT NULL
		BEGIN
			DECLARE
				@sBeginTranCount	INT = 0
			
			SET @sBeginTranCount = @@trancount;
			BEGIN TRY
				-- Try to make the transaction scope as small as possible to reduce locking
				IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
					EXEC SUNERP.spa.SetSMSQueProcs @pXML = @s10MLossXML_SMSQue,
														@pActionType = 'I',
														@pMainCompNo = @sMainCompNo,
														@pTestMode = 0,
														@pIsReturnRID = 'N',
														@pNonceToken = '',
														@pErrCode = @pErrCode OUTPUT,
														@pErrMsg = @pErrMsg OUTPUT;
								IF @pErrCode > 0
								BEGIN
									RAISERROR(@pErrMsg, 16, 1);
								END;
					SET @sIsOver = 1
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
					EXEC spa.WriteErrorLog @sMainCompNo,
										   @sMainCompNo,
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
		SELECT @sIsOver AS IsOver
	END
END;



GO
