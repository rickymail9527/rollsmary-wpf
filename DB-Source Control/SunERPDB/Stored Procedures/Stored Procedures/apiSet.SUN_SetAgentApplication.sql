SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetAgentApplication]
(   
	  @pAgARowID BIGINT,
	  @pAgARecType VARCHAR(30),
	  @pAgASubRecType VARCHAR(30),
	  @pAgAExecutedBy BIGINT,
  	  @pAgAAgentCodeIn VARCHAR(14),
	  @pAgARecStatus CHAR(1),
	  @pAgAAppliedReason NVARCHAR(MAX),
	  @pAgAExaminedReason NVARCHAR(MAX),
	  @pAgADeptRemark NVARCHAR(MAX) = '',
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pIndividualJson NVARCHAR(MAX),
	  @pDtlJson NVARCHAR(MAX),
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentApplication', -- For RowID
			@sRowID BIGINT,
            @sBeginTranCount	INT = 0,
			@sAgAAppRID BIGINT = NULL,
			@sAgARecType VARCHAR(30),
			@sAgASubRecType VARCHAR(30),
			@sAgARecStatus CHAR(1),
			@sAgAAppliedReason NVARCHAR(MAX),
			@sAgAExaminedReason NVARCHAR(MAX),
			@sAgAExaminedDt DATETIME2,
			@sAgADeptDt DATETIME2,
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
			@sDefaultNoticeGrp VARCHAR(10),
			@sIsCreator BIT = 0;
		DECLARE @vTeamMembers TABLE(wADAccount VARCHAR(40) PRIMARY KEY);
		DECLARE @sRecTypeKey INT,
			@sRecTypeKeyAA INT = 1,
			@sRecTypeKeyCA INT = 2,
			@sRecTypeKeyPNA INT = 4,
			@sRecTypeKeySA INT = 5,
			@sRecTypeKeyPA INT = 6,
			@sRecTypeKeySCA INT = 7,
			@sRecTypeKeyRCA INT = 8
		IF @pAgARecType = 'ACCOUNT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyAA
		END
		ELSE IF @pAgARecType = 'CREDIT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyCA
		END
		ELSE IF @pAgARecType = 'PENALTY_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyPNA
		END
		ELSE IF @pAgARecType = 'SHARE_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeySA
		END
		ELSE IF @pAgARecType = 'POINT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyPA
		END
		ELSE IF @pAgARecType = 'SPECIFICCOMM_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeySCA
		END
		ELSE IF @pAgARecType = 'RETURNCOMM_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyRCA
		END
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		--DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )

		--SELECT RowID from @sReturnRowID
		--RETURN
		
	IF @pAgARowID > 0
	BEGIN
		SELECT @sAgAAppRID = AppRID, @sAgARecType = RecType, @sAgASubRecType = SubRecType, @sCreatedBy = CreatedBy, @sAgARecStatus = RecStatus, @sAgAAppliedReason = AppliedReason, @sAgAExaminedReason = ExaminedReason, @sAgAExaminedDt = ExaminedDt, @sAgADeptDt = DeptDt FROM [dbo].[AgentApplication] WHERE RowID = @pAgARowID
		IF @sAgAAppRID IS NULL
		BEGIN
			SET @pErrCode = 202;
			SET @pErrMsg = 'The application id does not exist.';
			RETURN;
		END
	END
	IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mUsr u WHERE u.RowID = @pAgAExecutedBy)
	BEGIN
	    SET @pErrCode = 201;
        SET @pErrMsg = 'Executor id does not exist.';
		RETURN;
	END

	DECLARE @sGroupType VARCHAR(20),
			@sIsReviewer BIT = 0,
			@sIsApprover BIT = 0,
			@sIsReadonly BIT = 0
		SELECT @sGroupType = CASE @sRecTypeKey WHEN @sRecTypeKeyAA THEN 'ACCOUNTAPPLICATION' WHEN @sRecTypeKeyCA THEN 'CREDITAPPLICATION'  WHEN @sRecTypeKeyPNA THEN 'PENALTYAPPLICATION' WHEN @sRecTypeKeySA THEN 'SHAREAPPLICATION' WHEN @sRecTypeKeyPA THEN 'POINTAPPLICATION' WHEN @sRecTypeKeySCA THEN 'SPECCOMMAPPLICATION' WHEN @sRecTypeKeyRCA THEN 'RTNCOMMAPPLICATION' END
		SELECT 
			@sIsReviewer = CASE WHEN @sIsReviewer = 1 OR ApproverType = 'REVIEWER' THEN 1 ELSE 0 END,
			@sIsApprover = CASE WHEN @sIsApprover = 1 OR ApproverType = 'APPROVER' THEN 1 ELSE 0 END,
			@sIsReadonly = CASE WHEN @sIsReadonly = 1 OR ApproverType = 'READONLY' THEN 1 ELSE 0 END
		FROM 
			Approver 
		WHERE 
			GroupType = @sGroupType 
		AND 
			RecStatus = 'A' 
		AND 
			UserID = @pAgAExecutedBy
		AND
			ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY')

	IF @pActionType = 'I'
	BEGIN
		IF @sIsReviewer = 1　OR @sIsApprover = 1 OR @sIsReadonly = 1
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'Reviewer, Approver and Readonly users cannot create a application.';
				RETURN;
			END
	END
	ELSE
	BEGIN
		IF @pAgAExecutedBy = @sCreatedBy
		BEGIN
			SET @sIsCreator = 1
		END
		IF (@pActionType = 'U')
		BEGIN
			IF ISNULL(@pAgARecType, '') <> '' AND ISNULL(@pAgASubRecType, '') <> '' AND @pAgARecType <> @sAgARecType OR @pAgASubRecType <> @sAgASubRecType
			BEGIN
			SELECT @pAgARecType, @pAgASubRecType
				SET @pErrCode = 203;
				SET @pErrMsg = 'The rec and sub rec type cannot be changed.';
				RETURN;
			END
			ELSE IF @sIsCreator = 0 AND @sIsReviewer = 0 AND @sAgARecStatus = 'W' AND @pAgARecStatus IN ('W', 'P')
			BEGIN
			SELECT @pAgARecType, @pAgASubRecType
				SET @pErrCode = 212;
				SET @pErrMsg = 'Only creator and reviewer are allowed to edit the application at reviewing.';
				RETURN;
			END
			ELSE IF @sIsCreator = 0 AND @sIsApprover = 0 AND @sAgARecStatus = 'P'
			BEGIN
			SELECT @pAgARecType, @pAgASubRecType
				SET @pErrCode = 215;
				SET @pErrMsg = 'Only creator and approver are allowed to edit the application at pending.';
				RETURN;
			END
			ELSE IF @sIsCreator = 0 AND @pAgARecStatus = 'W' AND @sAgARecStatus IN ('R', 'T')
			BEGIN
				SET @pErrCode = 210;
				SET @pErrMsg = 'Only the creator is allowed to resubmit the application data.';
				RETURN;
			END
			ELSE IF @pAgARecStatus = 'W' AND @pAgARecStatus <> @sAgARecStatus AND ((@sAgARecStatus <> 'R' AND @sAgARecStatus <> 'T') OR @sAgAExaminedDt IS NULL OR @sIsCreator = 0 OR (@sAgARecStatus = 'R' AND DATEDIFF_BIG(millisecond, @sAgAExaminedDt, @sNow) > @sOneDayInMilli) OR (@sAgARecStatus = 'T' AND DATEDIFF_BIG(millisecond, @sAgADeptDt, @sNow) > @sOneDayInMilli))
			BEGIN
				SET @pErrCode = 208;
				SET @pErrMsg = 'The application cannot be resubmitted.';
				RETURN;
			END
			ELSE IF @pIsExamined = 1　AND @sIsApprover <> 1
			BEGIN
				SET @pErrCode = 204;
				SET @pErrMsg = 'The application can only be approved/rejected by the permitted users.';
				RETURN;
			END
			ELSE IF @pIsExamined = 0 AND (@sIsCreator = 1) AND @pAgAExaminedReason IS NOT NULL AND @pAgAExaminedReason <> @sAgAExaminedReason
			BEGIN
				SET @pErrCode = 205;
				SET @pErrMsg = 'Creator cannot edit the examined reason.';
				RETURN;
			END
			ELSE IF @pIsExamined = 0 AND @pAgAExaminedReason IS NOT NULL AND @sAgARecStatus IN ('W', 'P')
			BEGIN
				SET @pErrCode = 206;
				SET @pErrMsg = 'The application is not approved/rejected/cancelled so its examined reason cannot be updated.';
				RETURN;
			END
			ELSE IF @pAgARecStatus IN ('F') AND @sAgARecStatus <> 'A'
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'The application is not approved.';
				RETURN;
			END
			ELSE IF @pAgARecStatus IN ('M', 'T') AND @sAgARecStatus <> 'F'
			BEGIN
				SET @pErrCode = 250;
				SET @pErrMsg = 'The application is not department fellow.';
				RETURN;
			END
			--ELSE IF (@pIsExamined IS NULL OR @pIsExamined = 0) AND @sAgARecStatus = 'R' AND (@pAgAExaminedReason IS NULL OR @pAgAExaminedReason = '')
			--BEGIN
			--	SET @pErrCode = 210;
			--	SET @pErrMsg = 'For the recStatus being rejected, the examined reason must be inputted.';
			--	RETURN;
			--END
		END
		IF (@pIsExamined = 1　OR @pActionType = 'C') AND @sAgARecStatus IN ('A', 'R', 'C')
		BEGIN
			SET @pErrCode = 207;
			SET @pErrMsg = 'The application has been approved/rejected/cancelled.';
			RETURN;
		END
		
		ELSE IF @pActionType = 'C' AND @sIsReviewer <> 1 AND @sIsCreator = 0
		BEGIN
			SET @pErrCode = 212;
			SET @pErrMsg = 'The application can only be edited/cancelled by the creator or a reviewer.';
			RETURN;
		END

		ELSE IF @pActionType = 'U' AND @sAgARecStatus = 'W' AND @pAgARecStatus = 'P' AND @sIsReviewer <> 1
		BEGIN
			SET @pErrCode = 213;
			SET @pErrMsg = 'The application can only be applied by a reviewer.';
			RETURN;
		END
	END


	DECLARE @sAppliedAmt NUMERIC(18, 4),
			@sCurrCode VARCHAR(3)
	IF @sRecTypeKey = @sRecTypeKeyAA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckAccountApplication(@sAgAAppRID,
				@pActionType,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeyCA
	BEGIN
		DECLARE 
			  @sCreditExpiryDate DATE,
			  @sCreditTranRID BIGINT
	
		SELECT 
			@sCreditExpiryDate = CreditExpiryDate,
			@sAppliedAmt = AppliedAmt,
			@sCurrCode = CurrCode,
			@sCreditTranRID = CreditTranRID
		FROM OPENJSON(@pIndividualJson) WITH (
		CreditExpiryDate DATE '$.CreditExpiryDate',
		AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
		CurrCode VARCHAR(3) '$.CurrCode',
		CreditTranRID BIGINT '$.CreditTranRID')

		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckCreditApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@sCreditExpiryDate,
				@sAppliedAmt,
				@sCurrCode,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeyPNA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckPenaltyApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeySA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckShareApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeyPA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckPointApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeySCA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckSpecificCommissionApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	ELSE IF @sRecTypeKey = @sRecTypeKeyRCA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckReturnedCommissionApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson)
	END
	IF @pErrCode <> 0
	BEGIN
		RETURN;
	END
	IF @pAgAAppliedReason IS NOT NULL
	BEGIN
		SET @sAgAAppliedReason = @pAgAAppliedReason
	END
	IF @pAgAExaminedReason IS NOT NULL
	BEGIN
		SET @sAgAExaminedReason = @pAgAExaminedReason
	END

	SET @sDefaultNoticeGrp = '=bw56a'
	IF (@pActionType = 'I' OR @pActionType = 'C' OR (@pActionType = 'U' AND (@pIsExamined = 1 OR @pAgARecStatus <> @sAgARecStatus)))
	BEGIN
		SET @sIsStateUpdate = 1
		--IF @sAgAAgentCodeIn IS NULL AND @pAgAAgentCodeIn IS NOT NULL
		--BEGIN
		--	SET @sAgAAgentCodeIn = @pAgAAgentCodeIn
		--END
		IF ISNULL(@pAgARowID, 0) <= 0
		BEGIN
			SET @sIsCreator = 1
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
		IF @sRecTypeKey = @sRecTypeKeyAA
		BEGIN
			EXEC [spa].[SUN_SetAccountApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeyCA
		BEGIN
			EXEC [spa].[SUN_SetCreditApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pCreditExpiryDate = @sCreditExpiryDate,
			  @pAppliedAmt = @sAppliedAmt,
			  @pCurrCode  = @sCurrCode,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pCreditTranRID = @sCreditTranRID,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeyPNA
		BEGIN
			EXEC [spa].[SUN_SetPenaltyApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeySA
		BEGIN
			EXEC [spa].[SUN_SetShareApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeyPA
		BEGIN
			EXEC [spa].[SUN_SetPointApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeySCA
		BEGIN
			EXEC [spa].[SUN_SetSpecificCommissionApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		ELSE IF @sRecTypeKey = @sRecTypeKeyRCA
		BEGIN
			EXEC [spa].[SUN_SetReturnedCommissionApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT
		END
		IF @pErrCode <> 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

		IF @pActionType = 'I'
		BEGIN
			DECLARE @sRefNo VARCHAR(30);
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
            EXEC SUNERP.spa.GetAutoGenRefNo @pCompNo = @pMainCompNo,
											@pCageCodeIn = '',
                                                  @pLocationGrp = '',
                                                  @pType = @pAgARecType,
                                                  @rtn = @sRefNo OUTPUT;

			INSERT INTO [dbo].[AgentApplication]
			(
				RowID,
				AppRID,
				RefNo,
				RecType,
				SubRecType,
				CreatedBy,
				AgentCodeIn,
				RecStatus,
				AppliedReason,
				CrtTimestamp,
				UpdDt,
				UpdBy,
				NoticeGrp
			)
			VALUES(
				@sRowID,
				@sAgAAppRID,
				@sRefNo,
				@pAgARecType,
				@pAgASubRecType,
			    @pAgAExecutedBy,
				@pAgAAgentCodeIn,
				'W',
				@pAgAAppliedReason,
				@sNow,
				@sNow,
				@pAgAExecutedBy,
				@sDefaultNoticeGrp)	
        END
		ELSE IF @pActionType = 'U'
		BEGIN
			SET @sRowID = @pAgARowID
			IF @pIsExamined = 1
			BEGIN
				UPDATE [dbo].[AgentApplication] 
				SET [RecStatus] = @pAgARecStatus, ExaminedReason = @sAgAExaminedReason, ExaminedDt = @sNow, ExaminedBy = @pAgAExecutedBy, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
				WHERE RowID = @pAgARowID
			END
			ELSE
			BEGIN
				IF @pAgARecStatus = 'W' AND @sAgARecStatus = 'W'
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus,  AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID
				END
				ELSE IF @pAgARecStatus = 'P'
				BEGIN
					IF @sAgARecStatus = 'P'
					BEGIN
						UPDATE [dbo].[AgentApplication] 
						SET AppliedReason = @sAgAAppliedReason, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, AppliedDt = @sNow, AppliedBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pAgARowID
					END
					ELSE IF @sAgARecStatus = 'W'
					BEGIN
						UPDATE [dbo].[AgentApplication] 
						SET [RecStatus] = @pAgARecStatus, AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, AppliedDt = @sNow, AppliedBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pAgARowID
					END
				END
				ELSE IF @pAgARecStatus IN ('F', 'M')
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, DeptDt = @sNow, DeptBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID
				END
				ELSE IF @pAgARecStatus = 'T'
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, DeptRemark = ISNULL(@pAgADeptRemark, DeptRemark), DeptDt = @sNow, DeptBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID
				END
				ELSE
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = CASE WHEN @pAgARecStatus = 'W' AND RecStatus IN ('R', 'T') THEN 'W' ELSE RecStatus END, AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), ExaminedReason = ISNULL(@sAgAExaminedReason, ExaminedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID
				END
			END
		END
		ELSE IF @pActionType = 'C'
		BEGIN
			SET @sRowID = @pAgARowID
			UPDATE [dbo].[AgentApplication] 
				SET [RecStatus] = 'C', [ExaminedReason] = @sAgAExaminedReason, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
				WHERE RowID = @pAgARowID
		END
		EXEC [spa].[SetAgentApplicationChange]
			@pRecTypeKey = @sRecTypeKey,
			@pMainCompNo	= @pMainCompNo,
			@pRowID  = @sRowID,
			@pAppRID = @sAgAAppRID,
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
			--	= N'{"pSMSType":"CREDIT_APPLIAgATION","pAgentCodeIn":"' + @pAgAAgentCodeIn + N'","pRowID":' + AgAST(@sRowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pDeptCName":null,"pDeptEName":null,"pCompNo":' + AgAST(@pMainCompNo AS VARCHAR(2)) + N',"pAgentCodeIn":"","pUpdBy":' 
			--	  + AgAST(@pAgAExecutedBy AS VARCHAR(14)) + N'}';

			--SELECT @sJsonSMSQueRequest
			--	= N'{"pSMSType":"CREDIT_APPLIAgATION","pAgentCodeIn":"' + ca.AgentCodeIn + N'","pRowID":' + AgAST(ca.RowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pDeptCName":null,"pDeptEName":null,"pCompNo":' + AgAST(@pMainCompNo AS VARCHAR(2)) + N',"pAgentCodeIn":"","pUpdBy":' 
			--	  + AgAST(ca.UpdBy AS VARCHAR(14)) + N'}'
			--	  FROM dbo.AgentApplication ca WHERE ca.RowID = @sRowID
		IF (@sAgARecStatus = 'R' OR @sAgARecStatus = 'T') AND @pAgARecStatus = 'W' AND @pActionType = 'U'
		BEGIN
			SET @sIsResubmit = 1
		END
		ELSE
		BEGIN
			SET @sIsResubmit = 0
		END

		IF @pActionType <> 'I' AND (@pActionType <> 'C' OR @sAgARecStatus <> 'W') AND @sIsResubmit = 0
		BEGIN
			DECLARE @sSMSType VARCHAR(30)
			SELECT @sSMSType = CASE @sRecTypeKey WHEN @sRecTypeKeyAA THEN 'ACCOUNT_APPLICATION' WHEN @sRecTypeKeyCA THEN 'CREDIT_APPLICATION' WHEN @sRecTypeKeyPNA THEN 'PENALTY_APPLICATION' WHEN @sRecTypeKeySA THEN 'SHARE_APPLICATION' WHEN @sRecTypeKeyPA THEN 'POINT_APPLICATION' WHEN @sRecTypeKeySCA THEN 'SPECIFICCOMMISSION_APPLICATION' WHEN @sRecTypeKeyRCA THEN 'RETURNED_APPLICATION' END
			SET @sJsonSMSQueRequest =
			(
				SELECT @sSMSType												 AS pSMSType,
					   aga.AgentCodeIn                                            AS pAgentCodeIn,
					   aga.RowID                                                  AS pRowID,
					   @sUUID                                                    AS pUUID,
					   NULL                                                      AS pRefNoBPlay,
					   NULL                                                      AS pDeptCName,
					   NULL                                                      AS pDeptEName,
					   @pMainCompNo                                              AS pCompNo,
					   ''                                                        AS pAgentCodeIn,
					   aga.UpdBy                                                  AS pUpdBy,
					   IIF(@sIsResubmit = 1, 'Y', 'N') AS pIsReSubmit
				FROM dbo.AgentApplication AS aga
				WHERE aga.RowID = @sRowID
				FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			);

			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0                    AS RowID,
					@pMainCompNo         AS CompNo,
					@sSMSType			 AS SMSType,
					@sRowID              AS ReferRID,
					@sUUID               AS UUID,
					@sJsonSMSQueRequest  AS JsonRequest,
					''                   AS JsonContent,
					'O'                  AS RecStatus,
					GETDATE()            AS CrtDT,
					@pAgAExecutedBy       AS CrtBy,
					GETDATE()            AS UpdDT,
					@pAgAExecutedBy       AS UpdBy,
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
