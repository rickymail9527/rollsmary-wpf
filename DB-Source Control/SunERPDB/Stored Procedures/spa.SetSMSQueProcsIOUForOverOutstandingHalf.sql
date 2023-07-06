SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsIOUForOverOutstandingHalf]
(
    @pGuid AS  VARCHAR(30), 
	@pIsSpecial BIT, 
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sAgentCodeIn VARCHAR(14), 
			@sUpdBy BIGINT, 
			@sMainCompNo INT, 
			@sIsOver	BIT
	--DECLARE @sResult TABLE (
	--	IsOver BIT
	--)
	--SELECT * FROM @sResult
	--RETURN;
	IF (@pIsSpecial <> 1) BEGIN
		SELECT 
    		DISTINCT 
				@sAgentCodeIn = iou.wAgentCodeIn, 
				@sUpdBy = iou.wUpdBy, 
				@sMainCompNo = iou.wCompNo
		FROM 
			RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
		WHERE 
    		iou.wGuid = @pGuid
	END 

	ELSE 
	BEGIN
		 SELECT 
    		DISTINCT 
				@sAgentCodeIn = iou.wAgentCodeIn, 
				@sUpdBy = iou.wUpdBy, 
				@sMainCompNo = iou.wCompNo
		FROM 
			RollsMary.dbo.eSpecialIOUTran iou WITH (NOLOCK)
		WHERE 
    		iou.wGuid = @pGuid
	END
    DECLARE @sNow DATETIME2 = GETDATE(), 
			@sSpParam VARCHAR(500);

	DECLARE @sGetAgentSummaryCredit_UpLvlResult TABLE
	(
		wAgentCodeIn               VARCHAR(14),
		wAgentCode                 NVARCHAR(40),
		wAgentCode_Display         NVARCHAR(60),
		wCName                     NVARCHAR(60),
		wAgentLevel                INT,
		wIsDirectCreditAcc         CHAR(1),
		wUpLvlAgentCodeIn          VARCHAR(14),
		wUpLvlAgentCode_Display    NVARCHAR(60),
		wUpLvlCName                NVARCHAR(60),
		wURemark                   VARCHAR(20),
		wCreditAmt                 DECIMAL(18, 4),
		wCapitalAmt                DECIMAL(18, 4),
		wMthInterestAmt            DECIMAL(18, 4),
		wCreditCapitalAmt          DECIMAL(18, 4),
		wCashLoanAmt               DECIMAL(18, 4),
		wMasterCasinoCreditAmt     DECIMAL(18, 4),
		wEXPCreditAmt              DECIMAL(18, 4),
		wTTLEXPCreditAmt           DECIMAL(18, 4),
		wCreditAmtYellow           DECIMAL(18, 4),
		wCreditAmtForeign          DECIMAL(18, 4),
		wPokerCreditAmt            DECIMAL(18, 4),
		wFreezeAmt                 DECIMAL(18, 4),
		wTTLFreezeAmt              DECIMAL(18, 4),
		wIOUFreezeAmt              DECIMAL(18, 4),
		wIOUFreezeAmt_OD           DECIMAL(18, 4),
		wTTLIOUFreezeAmt           DECIMAL(18, 4),
		wTTLIOUFreezeAmt_OD        DECIMAL(18, 4),
		wOutstanding_CAP           DECIMAL(18, 4),
		wOutstanding_MTH           DECIMAL(18, 4),
		wOutstanding_MASTER        DECIMAL(18, 4),
		wOutstanding_CREDIT        DECIMAL(18, 4),
		wOutstanding_IOU           DECIMAL(18, 4),
		wOutstanding_CIO           DECIMAL(18, 4),
		wOutstanding_CH            DECIMAL(18, 4),
		wOutstanding_Y             DECIMAL(18, 4),
		wOutstanding_Y_loan        DECIMAL(18, 4),
		wOutstanding_Y_Store       DECIMAL(18, 4),
		wOutstanding_Y_NSettle     DECIMAL(18, 4),
		wOutstanding_F             DECIMAL(18, 4),
		wOutstanding_F_loan        DECIMAL(18, 4),
		wOutstanding_F_Store       DECIMAL(18, 4),
		wOutstanding_F_NSettle     DECIMAL(18, 4),
		wOutstanding_POKER         DECIMAL(18, 4),
		wOutstanding_CAP_N         DECIMAL(18, 4),
		wOutstanding_MTH_N         DECIMAL(18, 4),
		wOutstanding_MASTER_N      DECIMAL(18, 4),
		wOutstanding_CREDIT_N      DECIMAL(18, 4),
		wOutstanding_IOU_N         DECIMAL(18, 4),
		wOutstanding_CIO_N         DECIMAL(18, 4),
		wOutstanding_CH_N          DECIMAL(18, 4),
		wOutstanding_Y_N           DECIMAL(18, 4),
		wOutstanding_Y_N_loan      DECIMAL(18, 4),
		wOutstanding_F_N           DECIMAL(18, 4),
		wOutstanding_F_N_loan      DECIMAL(18, 4),
		wOutstanding_POKER_N       DECIMAL(18, 4),
		wOutstanding_CAP_OD        DECIMAL(18, 4),
		wOutstanding_MTH_OD        DECIMAL(18, 4),
		wOutstanding_MASTER_OD     DECIMAL(18, 4),
		wOutstanding_CREDIT_OD     DECIMAL(18, 4),
		wOutstanding_IOU_OD        DECIMAL(18, 4),
		wOutstanding_CIO_OD        DECIMAL(18, 4),
		wOutstanding_CH_OD         DECIMAL(18, 4),
		wOutstanding_Y_OD          DECIMAL(18, 4),
		wOutstanding_Y_OD_loan     DECIMAL(18, 4),
		wOutstanding_F_OD          DECIMAL(18, 4),
		wOutstanding_F_OD_loan     DECIMAL(18, 4),
		wOutstanding_POKER_OD      DECIMAL(18, 4),
		wTTLOutstanding_CAP        DECIMAL(18, 4),
		wTTLOutstanding_MTH        DECIMAL(18, 4),
		wTTLOutstanding_MASTER     DECIMAL(18, 4),
		wTTLOutstanding_CREDIT     DECIMAL(18, 4),
		wTTLOutstanding_IOU        DECIMAL(18, 4),
		wTTLOutstanding_CIO        DECIMAL(18, 4),
		wTTLOutstanding_CH         DECIMAL(18, 4),
		wTTLOutstanding_Y          DECIMAL(18, 4),
		wTTLOutstanding_Y_loan     DECIMAL(18, 4),
		wTTLOutstanding_Y_Store    DECIMAL(18, 4),
		wTTLOutstanding_Y_NSettle  DECIMAL(18, 4),
		wTTLOutstanding_F          DECIMAL(18, 4),
		wTTLOutstanding_F_loan     DECIMAL(18, 4),
		wTTLOutstanding_F_Store    DECIMAL(18, 4),
		wTTLOutstanding_F_NSettle  DECIMAL(18, 4),
		wTTLOutstanding_POKER      DECIMAL(18, 4),
		wTTLOutstanding_CAP_N      DECIMAL(18, 4),
		wTTLOutstanding_MTH_N      DECIMAL(18, 4),
		wTTLOutstanding_MASTER_N   DECIMAL(18, 4),
		wTTLOutstanding_CREDIT_N   DECIMAL(18, 4),
		wTTLOutstanding_IOU_N      DECIMAL(18, 4),
		wTTLOutstanding_CIO_N      DECIMAL(18, 4),
		wTTLOutstanding_CH_N       DECIMAL(18, 4),
		wTTLOutstanding_Y_N        DECIMAL(18, 4),
		wTTLOutstanding_Y_N_loan   DECIMAL(18, 4),
		wTTLOutstanding_F_N        DECIMAL(18, 4),
		wTTLOutstanding_F_N_loan   DECIMAL(18, 4),
		wTTLOutstanding_POKER_N    DECIMAL(18, 4),
		wTTLOutstanding_CAP_OD     DECIMAL(18, 4),
		wTTLOutstanding_MTH_OD     DECIMAL(18, 4),
		wTTLOutstanding_MASTER_OD  DECIMAL(18, 4),
		wTTLOutstanding_CREDIT_OD  DECIMAL(18, 4),
		wTTLOutstanding_IOU_OD     DECIMAL(18, 4),
		wTTLOutstanding_CIO_OD     DECIMAL(18, 4),
		wTTLOutstanding_CH_OD      DECIMAL(18, 4),
		wTTLOutstanding_Y_OD       DECIMAL(18, 4),
		wTTLOutstanding_Y_OD_loan  DECIMAL(18, 4),
		wTTLOutstanding_F_OD       DECIMAL(18, 4),
		wTTLOutstanding_F_OD_loan  DECIMAL(18, 4),
		wTTLOutstanding_POKER_OD   DECIMAL(18, 4),
		wRealOutstanding_CAP       DECIMAL(18, 4),
		wRealOutstanding_MTH       DECIMAL(18, 4),
		wRealOutstanding_MASTER    DECIMAL(18, 4),
		wRealOutstanding_CREDIT    DECIMAL(18, 4),
		wRealOutstanding_IOU       DECIMAL(18, 4),
		wRealOutstanding_CIO       DECIMAL(18, 4),
		wRealOutstanding_CH        DECIMAL(18, 4),
		wRealOutstanding_Y         DECIMAL(18, 4),
		wRealOutstanding_F         DECIMAL(18, 4),
		wRealOutstanding_POKER     DECIMAL(18, 4),
		wRealOutstanding_CAP_N     DECIMAL(18, 4),
		wRealOutstanding_MTH_N     DECIMAL(18, 4),
		wRealOutstanding_MASTER_N  DECIMAL(18, 4),
		wRealOutstanding_CREDIT_N  DECIMAL(18, 4),
		wRealOutstanding_IOU_N     DECIMAL(18, 4),
		wRealOutstanding_CIO_N     DECIMAL(18, 4),
		wRealOutstanding_CH_N      DECIMAL(18, 4),
		wRealOutstanding_Y_N       DECIMAL(18, 4),
		wRealOutstanding_F_N       DECIMAL(18, 4),
		wRealOutstanding_POKER_N   DECIMAL(18, 4),
		wRealOutstanding_CAP_OD    DECIMAL(18, 4),
		wRealOutstanding_MTH_OD    DECIMAL(18, 4),
		wRealOutstanding_MASTER_OD DECIMAL(18, 4),
		wRealOutstanding_CREDIT_OD DECIMAL(18, 4),
		wRealOutstanding_IOU_OD    DECIMAL(18, 4),
		wRealOutstanding_CIO_OD    DECIMAL(18, 4),
		wRealOutstanding_CH_OD     DECIMAL(18, 4),
		wRealOutstanding_Y_OD      DECIMAL(18, 4),
		wRealOutstanding_F_OD      DECIMAL(18, 4),
		wRealOutstanding_POKER_OD  DECIMAL(18, 4),
		wIOUPenalty                DECIMAL(18, 4),
		wIOUPenalty_Y              DECIMAL(18, 4),
		wIOUPenalty_F              DECIMAL(18, 4),
		wTTLIOUPenalty             DECIMAL(18, 4),
		wTTLIOUPenalty_Y           DECIMAL(18, 4),
		wTTLIOUPenalty_F           DECIMAL(18, 4),
		wIOUPenalty_CH             DECIMAL(18, 4),
		wTTLIOUPenalty_CH          DECIMAL(18, 4),
		wIOUPenalty_CH_ExpiryDate  DATE,
		wDnLvlAgentCodeIn          VARCHAR(14)
	)
	--SELECT @sAgentCodeIn
    INSERT INTO @sGetAgentSummaryCredit_UpLvlResult
        EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @sAgentCodeIn,
                                                          'N',
                                                          'A',
                                                          'HKD';
	SELECT 
		@sIsOver = CASE WHEN (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wRealOutstanding_F + wRealOutstanding_Y) >= 
							(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt) / 2.0 
				THEN 1 ELSE 0 END
	FROM
		@sGetAgentSummaryCredit_UpLvlResult
	
	IF @sIsOver = 1 BEGIN
		DECLARE @sBeginTranCount	INT = 0, 
				@sIOUOverOutstandingHalfXML_SMSQue             XML = NULL,
				@sIOUOverOutstandingHalfJsonSMSQueRequest      NVARCHAR(4000)
		SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		BEGIN TRY
				-- Try to make the transaction scope as small as possible to reduce locking

				IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
			IF @pIsSpecial <> 1 
			BEGIN
			SET @sIOUOverOutstandingHalfJsonSMSQueRequest =
								(
									SELECT DISTINCT 'IOU_OVER_OUTSTANDING_HALF'                                      AS pSMSType,
											wAgentCodeIn                                            AS pAgentCodeIn,
											0                                                  AS pRowID,
											@pGUID                                                    AS pUUID,
											NULL                                                      AS pRefNoBPlay,
											NULL                                                      AS pCageCName,
											NULL                                                      AS pCageEName,
											@sMainCompNo                                              AS pCompNo,
											wCageCodeIn                                                        AS pCageCodeIn,
											@sUpdBy                                                  AS pUpdBy,
											0														AS pIsSpecial
											FROM 
												RollsMary.dbo.eIOUTran 
											WHERE 
												wGuid = @pGUID
									FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
								);
								IF @sIOUOverOutstandingHalfJsonSMSQueRequest IS NOT NULL
								BEGIN
									SET @sIOUOverOutstandingHalfXML_SMSQue =
									(
										SELECT --TOP 1
											0                    AS RowID,
											@sMainCompNo         AS CompNo,
											'IOU_OVER_OUTSTANDING_HALF' AS SMSType,
											0              AS ReferRID,
											@pGUID               AS UUID,
											@sIOUOverOutstandingHalfJsonSMSQueRequest  AS JsonRequest,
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
									EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sIOUOverOutstandingHalfXML_SMSQue,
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
								END
					END
					ELSE
					BEGIN
						SET @sIOUOverOutstandingHalfJsonSMSQueRequest =
						(
							SELECT DISTINCT 'IOU_OVER_OUTSTANDING_HALF'                                      AS pSMSType,
									wAgentCodeIn                                            AS pAgentCodeIn,
									0                                                  AS pRowID,
									@pGUID                                                    AS pUUID,
									NULL                                                      AS pRefNoBPlay,
									NULL                                                      AS pCageCName,
									NULL                                                      AS pCageEName,
									@sMainCompNo                                              AS pCompNo,
									wCageCodeIn                                                        AS pCageCodeIn,
									@sUpdBy                                                  AS pUpdBy,
									1														AS pIsSpecial
									FROM 
										RollsMary.dbo.eSpecialIOUTran 
									WHERE 
										wGuid = @pGUID
							FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
						);
						IF @sIOUOverOutstandingHalfJsonSMSQueRequest IS NOT NULL
						BEGIN
							SET @sIOUOverOutstandingHalfXML_SMSQue =
							(
								SELECT --TOP 1
									0                    AS RowID,
									@sMainCompNo         AS CompNo,
									'IOU_OVER_OUTSTANDING_HALF' AS SMSType,
									0              AS ReferRID,
									@pGUID               AS UUID,
									@sIOUOverOutstandingHalfJsonSMSQueRequest  AS JsonRequest,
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
							EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sIOUOverOutstandingHalfXML_SMSQue,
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
						END
					END
				IF @sBeginTranCount = 0
				   AND @@trancount > 0
				BEGIN
					COMMIT;
				END;
				 SELECT @sIsOver AS IsOver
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
END;



GO
