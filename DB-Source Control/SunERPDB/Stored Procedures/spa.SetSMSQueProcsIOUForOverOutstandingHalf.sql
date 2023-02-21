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
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)
		,wPokerPropsUnlimit CHAR(1)		
	
		,wCreditAmt NUMERIC(18,4)					NOT NULL
		,wCapitalAmt NUMERIC(18,4)					NOT NULL
		,wMthInterestAmt NUMERIC(18,4)				NOT NULL
		,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
		,wCashLoanAmt NUMERIC(18,4)					NOT NULL
		,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
		,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
		,wCreditAmtForeign NUMERIC(18,4)			NOT NULL
		,wPokerCreditAmt NUMERIC(18,4)				NOT NULL
    	,wPokerPropsCreditAmt NUMERIC(18,4)		    NOT NULL
		

		,wFreezeAmt NUMERIC(18,4)					NOT NULL
		,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
		,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
		,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
		,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
		,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
		,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
		,wOutstanding_CH NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_F NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_N NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	--------------------------------------------	--------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_POKER_OD NUMERIC(18,4)	NOT NULL

	--------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)					NOT NULL
		,wIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wIOUPenalty_F NUMERIC(18,4)				NOT NULL
													
		,wTTLIOUPenalty NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_F NUMERIC(18,4)				NOT NULL

	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)

	)
	SELECT @sAgentCodeIn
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
