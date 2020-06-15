SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetCreditApplication]
(   
	  @pCARowID BIGINT,
	  @pCAExecutedBy BIGINT,
  	  @pCAAgentCodeIn VARCHAR(14),
	  @pCARecStatus CHAR(1),
	  @pCACreditType VARCHAR(10),
	  @pCAEffectiveDate DATE,
	  @pCACreditExpiryDate DATE,
	  @pCAAppliedAmt NUMERIC(18,4),
	  @pCACurrCode VARCHAR(20),
	  @pCAAppliedReason NVARCHAR(MAX),
	  @pCAExaminedReason NVARCHAR(MAX),
	  @pCACageRemark NVARCHAR(MAX) = '',
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pCreditTranRID BIGINT  = NULL,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

        ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'CreditApplication', -- For RowID
			@sRowID BIGINT,
            @sBeginTranCount	INT = 0 ,
			@sCARecStatus CHAR(1),
			@sCACreditType VARCHAR(10),
			@sCAEffectiveDate DATE,
			@sCACreditExpiryDate DATE,
			@sCAAppliedAmt NUMERIC(18,4),
			@sCACurrCode VARCHAR(20),
			@sCAAppliedReason NVARCHAR(MAX),
			@sCAExaminedReason NVARCHAR(MAX),
			@sCAExaminedDt DATETIME2,
			@sCACageDt DATETIME2,
			--@sCARowID BIGINT,
			--@sCACreditTranID BIGINT,
			--@sCARefNo VARCHAR(30),
			--@sCAAgentCodeIn VARCHAR(14),
			--@sCAType VARCHAR(10),
			--@sCAAppliedAmount NUMERIC(18,4),
			--@sCACurrCode VARCHAR(3),
			--@sCAAppliedReason NVARCHAR(MAX),
			--@sCAPermanentArea VARCHAR(20),
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sXML_SMSQue             XML = NULL,
			@sJsonSMSQueRequest      NVARCHAR(4000),
			@vFigureXML     XML,
            @vUserXML       XML,
			@sIsStateUpdate BIT = 0,
			@sIsResubmit BIT,
			@sCreatedBy BIGINT, 
			@sOneDayInMilli BIGINT = 86400000, 
			@sUUID					VARCHAR(30),
			@sDefaultNoticeGrp VARCHAR(10);
		DECLARE @vTeamMembers TABLE(wADAccount VARCHAR(40) PRIMARY KEY);
		
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		--DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )

		--SELECT RowID from @sReturnRowID
		--RETURN
		
		--SELECT
		--	@sCARowID = RowID,
		--	@sCACreditTranID = CreditTranID,
		--	@sCARefNo = RefNo,
		--	@sCAAgentCodeIn = AgentCodeIn,
		--	@sCAType = Type,
		--	@sCAAppliedAmount = AppliedAmount,
		--	@sCACurrCode = CurrCode,
		--	@sCAAppliedReason = AppliedReason,
		--	@sCAPermanentArea = PermanentArea
		--FROM    
		--	OPENJSON(@pJson)		
		--WITH (
		--	RowID BIGINT,
		--	CreditTranID BIGINT,
		--	RefNo VARCHAR(30),
		--	AgentCodeIn VARCHAR(14),
		--	RecStatus CHAR(1),
		--	Type VARCHAR(10),
		--	AppliedAmount NUMERIC(18,4),
		--	CurrCode VARCHAR(3),
		--	AppliedReason NVARCHAR(MAX),
		--	PermanentArea VARCHAR(20))	
	IF @pCARowID > 0
	BEGIN
		IF NOT EXISTS(SELECT 1 FROM [dbo].[CreditApplication] WHERE RowID = @pCARowID)
		BEGIN
			SET @pErrCode = 202;
			SET @pErrMsg = 'The credit application id does not exist.';
			RETURN;
		END
	END
	IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mUsr u WHERE u.RowID = @pCAExecutedBy)
	BEGIN
	    SET @pErrCode = 201;
        SET @pErrMsg = 'Executor id does not exist.';
		RETURN;
	END

	DECLARE @sIsReviewer BIT = 0,
			@sIsApprover BIT = 0,
			@sIsReadonly BIT = 0
		SELECT 
			@sIsReviewer = CASE WHEN @sIsReviewer = 1 OR ApproverType = 'REVIEWER' THEN 1 ELSE 0 END,
			@sIsApprover = CASE WHEN @sIsApprover = 1 OR ApproverType = 'APPROVER' THEN 1 ELSE 0 END,
			@sIsReadonly = CASE WHEN @sIsReadonly = 1 OR ApproverType = 'READONLY' THEN 1 ELSE 0 END
		FROM 
			Approver 
		WHERE 
			GroupType = 'CREDITAPPLICATION' 
		AND 
			RecStatus = 'A' 
		AND 
			UserID = @pCAExecutedBy
		AND
			ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY')

	IF @pActionType = 'I'
	BEGIN
		IF @sIsReviewer = 1　OR @sIsApprover = 1 OR @sIsReadonly = 1
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'Reviewer, Approver and Readonly users cannot create a credit application.';
				RETURN;
			END
	END
	ELSE
	BEGIN
		SELECT @sCreatedBy = CreatedBy, @sCARecStatus = RecStatus, @sCACreditType = CreditType, @sCAEffectiveDate = EffectiveDate, @sCACreditExpiryDate = CreditExpiryDate, @sCAAppliedAmt = AppliedAmt, @sCACurrCode = CurrCode, @sCAAppliedReason = AppliedReason, @sCAExaminedReason = ExaminedReason, @sCAExaminedDt = ExaminedDt, @sCACageDt = CageDt FROM [dbo].[CreditApplication] WHERE RowID = @pCARowID
		DECLARE @sIsNonChangableProcessingFieldUpdate BIT



		IF (@pCACreditType <> @sCACreditType OR @pCAEffectiveDate <> @sCAEffectiveDate OR @pCACreditExpiryDate <> @sCACreditExpiryDate OR @pCACurrCode <> @sCACurrCode) OR (@pCAAppliedAmt <> @sCAAppliedAmt AND @sIsApprover <> 1)
		BEGIN
			SET @sIsNonChangableProcessingFieldUpdate = 1
		END
		ELSE
		BEGIN
			SET @sIsNonChangableProcessingFieldUpdate = 0
		END
		IF (@pActionType = 'U')
		BEGIN
			IF @pCARecStatus = 'W' AND @pCARecStatus <> @sCARecStatus AND ((@sCARecStatus <> 'R' AND @sCARecStatus <> 'T') OR @sCAExaminedDt IS NULL OR @sCreatedBy <> @pCAExecutedBy OR (@sCARecStatus = 'R' AND DATEDIFF_BIG(millisecond, @sCAExaminedDt, @sNow) > @sOneDayInMilli) OR (@sCARecStatus = 'T' AND DATEDIFF_BIG(millisecond, @sCACageDt, @sNow) > @sOneDayInMilli))
			BEGIN
				SET @pErrCode = 208;
				SET @pErrMsg = 'The credit application cannot be resubmitted.';
				RETURN;
			END
			ELSE IF @pIsExamined = 1　AND @sIsApprover <> 1
			BEGIN
				SET @pErrCode = 204;
				SET @pErrMsg = 'The credit application can only be approved/rejected by the permitted users.';
				RETURN;
			END
			ELSE IF @pIsExamined = 0 AND (@sCreatedBy = @pCAExecutedBy) AND @pCAExaminedReason IS NOT NULL AND @pCAExaminedReason <> @sCAExaminedReason
			BEGIN
				SET @pErrCode = 205;
				SET @pErrMsg = 'Creator cannot edit the examined reason.';
				RETURN;
			END
			ELSE IF @pIsExamined = 0 AND @pCAExaminedReason IS NOT NULL AND @sCARecStatus IN ('W', 'P')
			BEGIN
				SET @pErrCode = 206;
				SET @pErrMsg = 'The credit application is not approved/rejected/cancelled so its examined reason cannot be updated.';
				RETURN;
			END
			ELSE IF (@pCARecStatus <> 'W' AND @sCARecStatus <> 'W' AND @sIsNonChangableProcessingFieldUpdate = 1) OR (@pIsExamined = 0 AND @sCreatedBy <> @pCAExecutedBy AND @sIsReviewer = 0 AND @sIsApprover = 1 AND @sCARecStatus IN ('W', 'P'))
			BEGIN
				SET @pErrCode = 209;
				SET @pErrMsg = 'The credit application cannot be edited.';
				RETURN;
			END
			ELSE IF @pCARecStatus IN ('M', 'T') AND @sCARecStatus <> 'A'
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'The credit application is not approved.';
				RETURN;
			END
			--ELSE IF (@pIsExamined IS NULL OR @pIsExamined = 0) AND @sCARecStatus = 'R' AND (@pCAExaminedReason IS NULL OR @pCAExaminedReason = '')
			--BEGIN
			--	SET @pErrCode = 210;
			--	SET @pErrMsg = 'For the recStatus being rejected, the examined reason must be inputted.';
			--	RETURN;
			--END
		END
		IF (@pIsExamined = 1　OR @pActionType = 'C') AND @sCARecStatus IN ('A', 'R', 'C')
		BEGIN
			SET @pErrCode = 207;
			SET @pErrMsg = 'The credit application has been approved/rejected/cancelled.';
			RETURN;
		END
		
		ELSE IF (@pActionType = 'C' OR @sIsNonChangableProcessingFieldUpdate = 1) AND @sIsReviewer <> 1 AND @pCAExecutedBy <> @sCreatedBy
		BEGIN
			SET @pErrCode = 212;
			SET @pErrMsg = 'The credit application can only be edited/cancelled by the creator or a reviewer.';
			RETURN;
		END

		ELSE IF @pActionType = 'U' AND @sCARecStatus = 'W' AND @pCARecStatus = 'P' AND @sIsReviewer <> 1
		BEGIN
			SET @pErrCode = 213;
			SET @pErrMsg = 'The credit application can only be applied by a reviewer.';
			RETURN;
		END
	END

	IF @pCAAppliedReason IS NOT NULL
	BEGIN
		SET @sCAAppliedReason = @pCAAppliedReason
	END
	IF @pCAExaminedReason IS NOT NULL
	BEGIN
		SET @sCAExaminedReason = @pCAExaminedReason
	END

	SET @sDefaultNoticeGrp = '=bw56a'
	IF (@pActionType = 'I' OR @pActionType = 'C' OR (@pActionType = 'U' AND (@pIsExamined = 1 OR @pCARecStatus <> @sCARecStatus)))
	BEGIN
		SET @sIsStateUpdate = 1
		--IF @sCAAgentCodeIn IS NULL AND @pCAAgentCodeIn IS NOT NULL
		--BEGIN
		--	SET @sCAAgentCodeIn = @pCAAgentCodeIn
		--END
		IF ISNULL(@pCARowID, 0) <= 0
		BEGIN
			SET @sCreatedBy = @pCAExecutedBy
		END
		
		-- 更改數據會影響到： 跟進人 + 跟進組Leader
		INSERT INTO @vTeamMembers( wADAccount )
		SELECT mu.wADAccount
		FROM RollsMary.dbo.mUsr mu
		WHERE mu.RowID = @sCreatedBy
			AND mu.wStatus <> 'DELETED'
			AND NULLIF(mu.wADAccount, '') IS NOT NULL;
		IF EXISTS (SELECT 1 FROM @vTeamMembers)
		BEGIN
			SET @vUserXML = (SELECT wADAccount FROM @vTeamMembers FOR XML RAW('Record'), ROOT('DataSet'));
			SET @vFigureXML = (SELECT wFunction = 'APPROVAL' FOR XML RAW('Record'), ROOT('DataSet'));
		END
	END

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		IF @pActionType = 'I'
		BEGIN
			DECLARE @sRefNo VARCHAR(30);
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
            EXEC SUNERP.spa.GetAutoGenRefNo @pCompNo = @pMainCompNo,
											@pCageCodeIn = '',
                                                  @pLocationGrp = '',
                                                  @pType = 'CREDIT_APP',
                                                  @rtn = @sRefNo OUTPUT;

			INSERT INTO [dbo].[CreditApplication]
			(
				RowID,
				RefNo,
				CreatedBy,
				AgentCodeIn,
				RecStatus,
				CreditType,
			    EffectiveDate,
			    CreditExpiryDate,
				AppliedAmt,
				CurrCode,
				AppliedReason,
				CurDateTime,
				UpdDt,
				UpdBy,
				NoticeGrp
			)
			VALUES(
				@sRowID,
				@sRefNo,
			    @pCAExecutedBy,
				@pCAAgentCodeIn,
				'W',
				@pCACreditType,
			    @pCAEffectiveDate,
			    @pCACreditExpiryDate,
				@pCAAppliedAmt,
				@pCACurrCode,
				@pCAAppliedReason,
				@sNow,
				@sNow,
				@pCAExecutedBy,
				@sDefaultNoticeGrp)	
        END
		ELSE IF @pActionType = 'U'
		BEGIN
			SET @sRowID = @pCARowID
			IF @pIsExamined = 1
			BEGIN
				UPDATE [dbo].[CreditApplication] 
				SET [RecStatus] = @pCARecStatus, ExaminedReason = @sCAExaminedReason, AppliedAmt = ISNULL(@pCAAppliedAmt, AppliedAmt), ExaminedDt = @sNow, ExaminedBy = @pCAExecutedBy, UpdDt = @sNow, UpdBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
				WHERE RowID = @pCARowID
			END
			ELSE
			BEGIN
				IF @pCARecStatus = 'W' AND @sCARecStatus = 'W'
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET [RecStatus] = @pCARecStatus, CreditType = ISNULL(@pCACreditType, CreditType), EffectiveDate = ISNULL(@pCAEffectiveDate, EffectiveDate), CreditExpiryDate = @pCACreditExpiryDate, AppliedAmt = ISNULL(@pCAAppliedAmt, AppliedAmt), CurrCode = ISNULL(@pCACurrCode, CurrCode), AppliedReason = ISNULL(@sCAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pCARowID
				END
				ELSE IF @pCARecStatus = 'P'
				BEGIN
					IF @sCARecStatus = 'P'
					BEGIN
						UPDATE [dbo].[CreditApplication] 
						SET AppliedReason = @sCAAppliedReason, UpdDt = @sNow, UpdBy = @pCAExecutedBy, AppliedDt = @sNow, AppliedBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pCARowID
					END
					ELSE IF @sCARecStatus = 'W'
					BEGIN
						UPDATE [dbo].[CreditApplication] 
						SET [RecStatus] = @pCARecStatus, CreditType = ISNULL(@pCACreditType, CreditType), EffectiveDate = ISNULL(@pCAEffectiveDate, EffectiveDate), CreditExpiryDate = @pCACreditExpiryDate, AppliedAmt = ISNULL(@pCAAppliedAmt, AppliedAmt), CurrCode = ISNULL(@pCACurrCode, CurrCode), AppliedReason = ISNULL(@sCAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pCAExecutedBy, AppliedDt = @sNow, AppliedBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pCARowID
					END
				END
				ELSE IF @pCARecStatus = 'M'
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET [RecStatus] = @pCARecStatus, UpdDt = @sNow, UpdBy = @pCAExecutedBy, CageDt = @sNow, CageBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp), CreditTranRID = @pCreditTranRID
					WHERE RowID = @pCARowID
				END
				ELSE IF @pCARecStatus = 'T'
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET [RecStatus] = @pCARecStatus, UpdDt = @sNow, UpdBy = @pCAExecutedBy, CageRemark = ISNULL(@pCACageRemark, CageRemark), CageDt = @sNow, CageBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pCARowID
				END
				ELSE
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET [RecStatus] = CASE WHEN @pCARecStatus = 'W' AND RecStatus IN ('R', 'T') THEN 'W' ELSE RecStatus END, AppliedReason = ISNULL(@sCAAppliedReason, AppliedReason), ExaminedReason = ISNULL(@sCAExaminedReason, ExaminedReason), AppliedAmt = ISNULL(@pCAAppliedAmt, AppliedAmt), UpdDt = @sNow, UpdBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pCARowID
				END
			END
		END
		ELSE IF @pActionType = 'C'
		BEGIN
			SET @sRowID = @pCARowID
			UPDATE [dbo].[CreditApplication] 
				SET [RecStatus] = 'C', [ExaminedReason] = @sCAExaminedReason, UpdDt = @sNow, UpdBy = @pCAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
				WHERE RowID = @pCARowID
		END
		EXEC [spa].[SetCreditApplicationChange]
			@pMainCompNo	= @pMainCompNo,
			@pRowID  = @sRowID,
			@pIsStateUpdate = @sIsStateUpdate,
			@pUUID = @sUUID OUTPUT,
			@pErrCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		IF (@sIsStateUpdate = 1)
		BEGIN
			IF @vUserXML IS NOT NULL AND @vFigureXML IS NOT NULL
			BEGIN
				EXEC RollsMary.spa.SUNMD_SetAssistantMonitorSummary @pUserXML   = @vUserXML,
																	@pFigureXML = @vFigureXML,
																	@pTimeStamp = @sNow;
			END
			--SET @sJsonSMSQueRequest
			--	= N'{"pSMSType":"CREDIT_APPLICATION","pAgentCodeIn":"' + @pCAAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + CAST(@pMainCompNo AS VARCHAR(2)) + N',"pCageCodeIn":"","pUpdBy":' 
			--	  + CAST(@pCAExecutedBy AS VARCHAR(14)) + N'}';

			--SELECT @sJsonSMSQueRequest
			--	= N'{"pSMSType":"CREDIT_APPLICATION","pAgentCodeIn":"' + ca.AgentCodeIn + N'","pRowID":' + CAST(ca.RowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + CAST(@pMainCompNo AS VARCHAR(2)) + N',"pCageCodeIn":"","pUpdBy":' 
			--	  + CAST(ca.UpdBy AS VARCHAR(14)) + N'}'
			--	  FROM dbo.CreditApplication ca WHERE ca.RowID = @sRowID
		IF (@sCARecStatus = 'R' OR @sCARecStatus = 'T') AND @pCARecStatus = 'W' AND @pActionType = 'U'
		BEGIN
			SET @sIsResubmit = 1
		END
		ELSE
		BEGIN
			SET @sIsResubmit = 0
		END

		IF @pActionType <> 'I' AND (@pActionType <> 'C' OR @sCARecStatus <> 'W') AND @sIsResubmit = 0
		BEGIN
			SET @sJsonSMSQueRequest =
			(
				SELECT 'CREDIT_APPLICATION'                                      AS pSMSType,
					   ca.AgentCodeIn                                            AS pAgentCodeIn,
					   ca.RowID                                                  AS pRowID,
					   @sUUID                                                    AS pUUID,
					   NULL                                                      AS pRefNoBPlay,
					   NULL                                                      AS pCageCName,
					   NULL                                                      AS pCageEName,
					   @pMainCompNo                                              AS pCompNo,
					   ''                                                        AS pCageCodeIn,
					   ca.UpdBy                                                  AS pUpdBy,
					   IIF(@sIsResubmit = 1, 'Y', 'N') AS pIsReSubmit
				FROM dbo.CreditApplication AS ca
				WHERE ca.RowID = @sRowID
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0                    AS RowID,
					@pMainCompNo         AS CompNo,
					'CREDIT_APPLICATION' AS SMSType,
					@sRowID              AS ReferRID,
					@sUUID               AS UUID,
					@sJsonSMSQueRequest  AS JsonRequest,
					''                   AS JsonContent,
					'O'                  AS RecStatus,
					GETDATE()            AS CrtDT,
					@pCAExecutedBy       AS CrtBy,
					GETDATE()            AS UpdDT,
					@pCAExecutedBy       AS UpdBy,
					''                   AS Response,
					5                    AS Priority,
					GETDATE()            AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
									@pActionType = 'I',
									@pMainCompNo = 99,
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
		END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
			BEGIN
                COMMIT;
			END
        END;
		SELECT @sRowID AS RowID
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
