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
	  --@pTranJson NVARCHAR(MAX) = NULL,
	  @pNeedReturnResult BIT = 1,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

        ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		DECLARE @sThisTableName     VARCHAR(50)   = 'AgentApplication', -- For RowID
				@sRowID             BIGINT,
				@sBeginTranCount    INT           = 0,
				@sAgAAppRID         BIGINT        = NULL,
				@sAgARecType        VARCHAR(30),
				@sAgASubRecType     VARCHAR(30),
				@sAgARecStatus      CHAR(1),
				@sAgAAppliedReason  NVARCHAR(MAX),
				@sAgAExaminedReason NVARCHAR(MAX),
				@sAgAExaminedDt     DATETIME2,
				@sAgADeptDt         DATETIME2,
				@sNow               DATETIME2     = dbo.fnUTC8Now(),
				@sXML_SMSQue        XML           = NULL,
				@sJsonSMSQueRequest NVARCHAR(4000),
				@vFigureXML         XML,
				@vUserXML           XML,
				@sIsStateUpdate     BIT           = 0,
				@sIsResubmit        BIT,
				@sCreatedBy         BIGINT,
				@sOneDayInMilli     BIGINT        = 86400000,
				@sUUID              VARCHAR(30),
				@sDefaultNoticeGrp  VARCHAR(10),
				@sIsCreator         BIT           = 0,
				-- OP#44500
				@stmpMainType		VARCHAR(30) = ''; 

		DECLARE @vTeamMembers TABLE(wADAccount VARCHAR(40) PRIMARY KEY);

		DECLARE @sRecTypeKey    INT,
				@sRecTypeKeyAA  INT = 1,
				@sRecTypeKeyCA  INT = 2,
				@sRecTypeKeyPNA INT = 4,
				@sRecTypeKeySA  INT = 5,
				@sRecTypeKeyPA  INT = 6,
				@sRecTypeKeySCA INT = 7,
				@sRecTypeKeyRCA INT = 8,
				-- OP#42114
				@sRecTypeKeyALA INT = 9,
				@sRecTypeKeyRA  INT = 10,
				@sRecTypeKeyAIA INT = 11,
				@sRecTypeKeyRBA INT = 12,
				@sRecTypeKeyCCA INT = 13,
				-- OP#44272
				@sRecTypeKeyIRA INT = 14,
				-- OP#44264 現金客可月結申請
				@sRecTypeKeyMCA INT = 15;


		IF @pAgARecType = 'ACCOUNT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyAA;
		END;
		ELSE IF @pAgARecType = 'CREDIT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyCA;
		END;
		ELSE IF @pAgARecType = 'PENALTY_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyPNA;
		END;
		ELSE IF @pAgARecType = 'SHARE_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeySA;
		END;
		ELSE IF @pAgARecType = 'POINT_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyPA;
		END;
		ELSE IF @pAgARecType = 'SPECIFICCOMM_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeySCA;
		END;
		ELSE IF @pAgARecType = 'RETURNCOMM_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyRCA;
		END;
		-- OP#42114
		ELSE IF @pAgARecType = 'AGLABEL_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyALA;
		END;
		ELSE IF @pAgARecType = 'ROLLING_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyRA;
		END;
		ELSE IF @pAgARecType = 'ACCTINFO_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyAIA;
		END;
		ELSE IF @pAgARecType = 'REBATE_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyRBA;
		END;
		ELSE IF @pAgARecType = 'CREDITCONTROL_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyCCA;
		END;
		-- OP#44272
		ELSE IF @pAgARecType = 'INSREBATE_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyIRA;
		END;
		-- OP#44264 現金客可月結申請
		ELSE IF @pAgARecType = 'MTHENDCOMM_APP'
		BEGIN
			SET @sRecTypeKey = @sRecTypeKeyMCA;
		END;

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
		SELECT @sAgAAppRID = AppRID, @sAgARecType = RecType, @sAgASubRecType = SubRecType, @sCreatedBy = CreatedBy, @sAgARecStatus = RecStatus, @sAgAAppliedReason = AppliedReason, @sAgAExaminedReason = ExaminedReason, @sAgAExaminedDt = ExaminedDt, @sAgADeptDt = DeptDt FROM [dbo].[AgentApplication] WHERE RowID = @pAgARowID;
		IF @sAgAAppRID IS NULL
		BEGIN
			SET @pErrCode = 202;
			SET @pErrMsg = 'The application id does not exist.';
			RETURN;
		END;
	END;
	IF NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mUsr u WHERE u.RowID = @pAgAExecutedBy)
	BEGIN
	    SET @pErrCode = 201;
        SET @pErrMsg = 'Executor id does not exist.';
		RETURN;
	END;

	DECLARE @sGroupType VARCHAR(20),
			@sIsReviewer BIT = 0,
			@sIsApprover BIT = 0,
			@sIsReadonly BIT = 0,
			@sIsReadCreator BIT = 0;

	SELECT @sGroupType = CASE @sRecTypeKey
							 WHEN @sRecTypeKeyAA THEN
								 'ACCOUNTAPPLICATION'
							 WHEN @sRecTypeKeyCA THEN
								 'CREDITAPPLICATION'
							 WHEN @sRecTypeKeyPNA THEN
								 'PENALTYAPPLICATION'
							 WHEN @sRecTypeKeySA THEN
								 'SHAREAPPLICATION'
							 WHEN @sRecTypeKeyPA THEN
								 'POINTAPPLICATION'
							 WHEN @sRecTypeKeySCA THEN
								 'SPECCOMMAPPLICATION'
							 WHEN @sRecTypeKeyRCA THEN
								 'RTNCOMMAPPLICATION'
							 -- OP#42114
							 WHEN @sRecTypeKeyALA THEN
								 'AGLABELAPPLICATION'
							 WHEN @sRecTypeKeyRA THEN
								 'ROLLINGAPPLICATION'
							 WHEN @sRecTypeKeyAIA THEN
								 'ACCTINFOAPPLICATION'
							 WHEN @sRecTypeKeyRBA THEN
								 'REBATEAPPLICATION'
							 WHEN @sRecTypeKeyCCA THEN
								 'CREDITCONAPPLICATION'
							 WHEN @sRecTypeKeyIRA THEN
								 'INSREBATEAPPLICATION'
							WHEN @sRecTypeKeyMCA THEN -- OP#44264 
								 'MTHENDCOMAPPLICATION'
						 END;
		SELECT 
			@sIsReviewer = CASE WHEN @sIsReviewer = 1 OR ApproverType = 'REVIEWER' THEN 1 ELSE 0 END,
			@sIsApprover = CASE WHEN @sIsApprover = 1 OR ApproverType = 'APPROVER' THEN 1 ELSE 0 END,
			@sIsReadonly = CASE WHEN @sIsReadonly = 1 OR ApproverType = 'READONLY' THEN 1 ELSE 0 END,
			@sIsReadCreator = CASE WHEN @sIsReadCreator = 1 OR ApproverType = 'READCREATOR' THEN 1 ELSE 0 END
		FROM 
			Approver 
		WHERE 
			GroupType = @sGroupType 
		AND 
			RecStatus = 'A' 
		AND 
			UserID = @pAgAExecutedBy
		AND
			ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY', 'READCREATOR');

	IF @pActionType = 'I'
	BEGIN
		IF @sIsReviewer = 1　OR @sIsApprover = 1 OR @sIsReadonly = 1
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'Reviewer, Approver and Readonly users cannot create a application.';
				RETURN;
			END;
	END;
	ELSE
	BEGIN
		IF @pAgAExecutedBy = @sCreatedBy
		BEGIN
			SET @sIsCreator = 1;
		END;
		IF (@pActionType = 'U')
		BEGIN
			IF (ISNULL(@pAgARecType, '') <> '' AND @pAgARecType <> @sAgARecType) OR (ISNULL(@pAgASubRecType, '') <> '' AND @pAgASubRecType <> @sAgASubRecType)
			BEGIN
				SET @pErrCode = 203;
				SET @pErrMsg = 'The rec and sub rec type cannot be changed.';
				RETURN;
			END;
			ELSE IF @sIsCreator = 0 AND @sIsReviewer = 0 AND @sAgARecStatus = 'W' AND @pAgARecStatus IN ('W', 'P')
			BEGIN
				SET @pErrCode = 212;
				SET @pErrMsg = 'Only creator and reviewer are allowed to edit the application at reviewing.';
				RETURN;
			END;
			ELSE IF @sIsCreator = 0 AND @sIsApprover = 0 AND @sAgARecStatus = 'P'
			BEGIN
				SET @pErrCode = 215;
				SET @pErrMsg = 'Only creator and approver are allowed to edit the application at pending.';
				RETURN;
			END;
			ELSE IF @sIsCreator = 0 AND @pAgARecStatus = 'W' AND @sAgARecStatus IN ('R', 'T')
			BEGIN
				SET @pErrCode = 210;
				SET @pErrMsg = 'Only the creator is allowed to resubmit the application data.';
				RETURN;
			END;
			ELSE IF @pAgARecStatus = 'W' AND @pAgARecStatus <> @sAgARecStatus AND ((@sAgARecStatus <> 'R' AND @sAgARecStatus <> 'T') OR @sAgAExaminedDt IS NULL OR @sIsCreator = 0 OR (@sAgARecStatus = 'R' AND DATEDIFF_BIG(MILLISECOND, @sAgAExaminedDt, @sNow) > @sOneDayInMilli) OR (@sAgARecStatus = 'T' AND DATEDIFF_BIG(MILLISECOND, @sAgADeptDt, @sNow) > @sOneDayInMilli))
			BEGIN
				SET @pErrCode = 208;
				SET @pErrMsg = 'The application cannot be resubmitted.';
				RETURN;
			END;
			ELSE IF @pIsExamined = 1　AND @sIsApprover <> 1
			BEGIN
				SET @pErrCode = 204;
				SET @pErrMsg = 'The application can only be approved/rejected by the permitted users.';
				RETURN;
			END;
			ELSE IF @pIsExamined = 0 AND (@sIsCreator = 1) AND @pAgAExaminedReason IS NOT NULL AND @pAgAExaminedReason <> @sAgAExaminedReason
			BEGIN
				SET @pErrCode = 205;
				SET @pErrMsg = 'Creator cannot edit the examined reason.';
				RETURN;
			END;
			ELSE IF @pIsExamined = 0 AND @pAgAExaminedReason IS NOT NULL AND @sAgARecStatus IN ('W', 'P')
			BEGIN
				SET @pErrCode = 206;
				SET @pErrMsg = 'The application is not approved/rejected/cancelled so its examined reason cannot be updated.';
				RETURN;
			END;
			ELSE IF @pAgARecStatus IN ('F') AND @sAgARecStatus <> 'A'
			BEGIN
				SET @pErrCode = 214;
				SET @pErrMsg = 'The application is not approved.';
				RETURN;
			END;
			ELSE IF (@pAgARecStatus IN ('M', 'T') AND @sAgARecStatus <> 'F' AND @sRecTypeKey NOT IN( @sRecTypeKeyRA, @sRecTypeKeyIRA))
					OR
					(@pAgARecStatus IN ('M', 'T') AND @sAgARecStatus <> 'A' AND @sRecTypeKey IN( @sRecTypeKeyRA, @sRecTypeKeyIRA)) -- OP#42191, 合資申請項目改approval flow
			BEGIN
				SET @pErrCode = 250;
				SET @pErrMsg = 'Change to Department Complete/Cancel is not allowed.';
				RETURN;
			END;
			--ELSE IF (@pIsExamined IS NULL OR @pIsExamined = 0) AND @sAgARecStatus = 'R' AND (@pAgAExaminedReason IS NULL OR @pAgAExaminedReason = '')
			--BEGIN
			--	SET @pErrCode = 210;
			--	SET @pErrMsg = 'For the recStatus being rejected, the examined reason must be inputted.';
			--	RETURN;
			--END
		END;

		IF @pIsExamined = 1 AND @sAgARecStatus <> 'P'
		BEGIN
			SET @pErrCode = 207;
			SET @pErrMsg = 'The application can only be approved/rejected when it is PENDING.';
			RETURN;
		END;
		ELSE IF @pActionType = 'C' AND @sAgARecStatus NOT IN ('W', 'P')
		BEGIN
			SET @pErrCode = 251;
			SET @pErrMsg = 'The application can only be cancelled when it is REVIEWING/PENDING.';
			RETURN;
		END;
		ELSE IF @pActionType = 'C' AND @sIsCreator = 0
		BEGIN
			SET @pErrCode = 212;
			SET @pErrMsg = 'The application can only be cancelled by the creator.';
			RETURN;
		END;

		ELSE IF @pActionType = 'U' AND @sAgARecStatus = 'W' AND @pAgARecStatus = 'P' AND @sIsReviewer <> 1
		BEGIN
			SET @pErrCode = 213;
			SET @pErrMsg = 'The application can only be applied by a reviewer.';
			RETURN;
		END;
	END;


	DECLARE @sAppliedAmt NUMERIC(18, 4),
			@sCurrCode VARCHAR(3);

	SET @pIndividualJson = IIF(@pIndividualJson = N'', NULL, @pIndividualJson);

	-- Handle IndividualJson & Checking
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
				@pDtlJson);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeyCA
	BEGIN
		DECLARE 
			  @sCreditExpiryDate DATE,
			  @sCreditTranRID BIGINT;
	
		SELECT 
			@sCreditExpiryDate = CreditExpiryDate,
			@sAppliedAmt = AppliedAmt,
			@sCurrCode = CurrCode,
			@sCreditTranRID = CreditTranRID
		FROM OPENJSON(@pIndividualJson) WITH (
		CreditExpiryDate DATE '$.CreditExpiryDate',
		AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
		CurrCode VARCHAR(3) '$.CurrCode',
		CreditTranRID BIGINT '$.CreditTranRID');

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
				@pDtlJson);
	END;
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
				@pDtlJson);
	END;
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
				@pDtlJson);
	END;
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
				@pDtlJson);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeySCA
	BEGIN
		DECLARE @sRollSourceTypeList NVARCHAR(MAX)

		SELECT @sRollSourceTypeList = RollSourceTypeList
		FROM
			OPENJSON(@pIndividualJson)
			WITH
			(
				RollSourceTypeList NVARCHAR(MAX) AS JSON
			);
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckSpecificCommissionApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@sRollSourceTypeList,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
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
				@pDtlJson);
	END;
	-- OP#42114
	ELSE IF @sRecTypeKey = @sRecTypeKeyALA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckAgentLabelApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeyRA
	BEGIN
		DECLARE @sRACompNo         INT,
				@sRACurrCode       VARCHAR(3),
				@sRAAppliedAmt     NUMERIC(18, 4),
				@sRAStartDateTime  DATETIME2(7),
				@sRAEndDateTime    DATETIME2(7),
				@sTokenStatus      CHAR(1),
				@sTokenUpdBy       BIGINT,
				@sTokenUpdDt       DATETIME2(7),
				@sProgramCentreRID BIGINT,
				@sAgentLst         NVARCHAR(MAX);
	
		SELECT @sRACompNo         = CompNo,
			   @sRACurrCode       = CurrCode,
			   @sRAAppliedAmt     = AppliedAmt,
			   @sRAStartDateTime  = StartDateTime,
			   @sRAEndDateTime    = EndDateTime,
			   @sTokenStatus      = TokenStatus,
			   @sTokenUpdBy       = TokenUpdBy,
			   @sTokenUpdDt       = TokenUpdDt,
			   @sProgramCentreRID = ProgramCentreRID,
			   @sAgentLst         = AgentLst
		FROM
			OPENJSON(@pIndividualJson)
			WITH
			(
				CompNo INT '$.CompNo',
				CurrCode VARCHAR(3) '$.CurrCode',
				AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
				StartDateTime DATETIME2(7) '$.StartDateTime',
				EndDateTime DATETIME2(7) '$.EndDateTime',
				TokenStatus CHAR(1) '$.TokenStatus',
				TokenUpdBy BIGINT '$.TokenUpdBy',
				TokenUpdDt DATETIME2(7) '$.TokenUpdDt',
				ProgramCentreRID BIGINT '$.ProgramCentreRID',
				AgentLst NVARCHAR(MAX) AS JSON
			);

		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckRollingApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@sRACompNo,
				@sRAStartDateTime,
				@sRAEndDateTime,
				@sRAAppliedAmt,
				@sRACurrCode,
				@pAgAAppliedReason,
				@pDtlJson,
				@sAgentLst);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeyAIA
	BEGIN
		DECLARE @sAIACompNo              INT,
				@sAIACageCodeIn          VARCHAR(14),
				@sAIAAgentCodeIn          VARCHAR(14),
				@sAIAAgentUpdateJson     NVARCHAR(MAX),
				@sAIAAgentExtUpdateJson  NVARCHAR(MAX),
				@sAIAAllAlteredStr       NVARCHAR(MAX),
				@sAIAAllAlteredManageStr NVARCHAR(MAX),
				@sAIASensitiveAlteredStr NVARCHAR(MAX),
				@sAIANegativeSMSJson     NVARCHAR(MAX),
				@sAIAAgentTypeSMSStr     NVARCHAR(MAX),
				@sAgentAuthAccessJson    NVARCHAR(MAX),
				@sAIAAgentTelUpdateJson  NVARCHAR(MAX),
				@sAIAAuthBy				 BIGINT;

		SELECT @sAIACompNo              = CompNo,
			   @sAIACageCodeIn          = CageCodeIn,
			   @sAIAAgentCodeIn			= AgentCodeIn,
			   @sAIAAgentUpdateJson     = AgentUpdateJson,
			   @sAIAAgentExtUpdateJson  = AgentExtUpdateJson,
			   @sAIAAllAlteredStr       = AllAlteredStr,
			   @sAIAAllAlteredManageStr = AllAlteredManageStr,
			   @sAIASensitiveAlteredStr = SensitiveAlteredStr,
			   @sAIANegativeSMSJson     = NegativeSMSJson,
			   @sAIAAgentTypeSMSStr     = AgentTypeSMSStr,
			   @sAgentAuthAccessJson	= AgentAuthAccessJson,
			   @sAIAAgentTelUpdateJson  = AgentTelUpdateJson,
			   @sAIAAuthBy				= AuthBy
		FROM
			OPENJSON(@pIndividualJson)
			WITH
			(
				CompNo INT '$.CompNo',
				CageCodeIn VARCHAR(14) '$.CageCodeIn',
				AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
				AgentUpdateJson NVARCHAR(MAX) '$.AgentUpdateJson',				
				AgentExtUpdateJson NVARCHAR(MAX) '$.AgentExtUpdateJson',
				AllAlteredStr NVARCHAR(MAX) '$.AllAlteredStr',
				AllAlteredManageStr NVARCHAR(MAX) '$.AllAlteredManageStr',
				SensitiveAlteredStr NVARCHAR(MAX) '$.SensitiveAlteredStr',
				NegativeSMSJson NVARCHAR(MAX) '$.NegativeSMSJson',
				AgentTypeSMSStr NVARCHAR(MAX) '$.AgentTypeSMSStr',
				AgentAuthAccessJson NVARCHAR(MAX) '$.AgentAuthAccessJson',
				AgentTelUpdateJson NVARCHAR(MAX) '$.AgentTelUpdateJson',
				AuthBy BIGINT '$.AuthBy'
			);

		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
		dbo.CheckAccountInfoApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAgentCodeIn,
				@sAIAAgentCodeIn,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeyRBA
	BEGIN
		DECLARE @sJsonContent NVARCHAR(MAX);
		DECLARE @sHoldChipIntTbl TABLE
		(
			RowID        BIGINT,
			wYear        VARCHAR(4),
			wMonth       VARCHAR(2),
			wAgentCodeIn VARCHAR(14),
			wCurrCode    VARCHAR(3),
			wFxRate      DECIMAL(12, 6),
			wInterest    DECIMAL(18, 4),
			wNormInterst DECIMAL(18, 4),
			wLocationGrp VARCHAR(15)
		);
		
		INSERT INTO @sHoldChipIntTbl
		EXEC RollsMary.spq.GetHoldChipIntList @pAgentCodeIn = @pAgAAgentCodeIn;		

		IF (SELECT COUNT(1) FROM @sHoldChipIntTbl AS shcit) > 0
		BEGIN
		    SET @sJsonContent = (SELECT * FROM @sHoldChipIntTbl AS shcit FOR JSON PATH);
		END

		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckRebateApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@sJsonContent,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
	IF @sRecTypeKey = @sRecTypeKeyCCA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckCreditControlApplication(@sAgAAppRID,
				@pActionType,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
	ELSE IF @sRecTypeKey = @sRecTypeKeyIRA
	BEGIN
		DECLARE @sIRACompNo        INT,
				@sIRACurrCode      VARCHAR(3),
				@sIRAAppliedAmt    NUMERIC(18, 4),
				@sIRACustomerRID   BIGINT,
				@sIRATokenStatus   CHAR(1),
				@sIRATokenUpdBy    BIGINT,
				@sIRATokenUpdDt    DATETIME2(7),
				-- OP#44522
				@sIRAReferRID			BIGINT,
				@sIRACustType			VARCHAR(10)
	
		SELECT @sIRACompNo        = CompNo,
			   @sIRACurrCode      = CurrCode,
			   @sIRAAppliedAmt    = AppliedAmt,
			   @sIRACustomerRID   = CustomerRID,
			   @sIRATokenStatus   = TokenStatus,
			   @sIRATokenUpdBy    = TokenUpdBy,
			   @sIRATokenUpdDt    = TokenUpdDt,
			   @sIRAReferRID		  = ReferRID,
			   @sIRACustType		  = CustType
		FROM
			OPENJSON(@pIndividualJson)
			WITH
			(
				CompNo INT '$.CompNo',
				CurrCode VARCHAR(3) '$.CurrCode',
				AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
				CustomerRID BIGINT '$.CustomerRID',
				TokenStatus CHAR(1) '$.TokenStatus',
				TokenUpdBy BIGINT '$.TokenUpdBy',
				TokenUpdDt DATETIME2(7) '$.TokenUpdDt',
				ReferRID  BIGINT '$.ReferRID',
				CustType  varchar(10) '$.CustType'
			);

		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckInstantRebateApplication(@sAgAAppRID,
				@pActionType,
				@sIsApprover,
				@pAgARecStatus,
				@sIRACompNo,
				@sIRACustomerRID,
				@sIRAAppliedAmt,
				@sIRACurrCode,
				-- OP#44522
				@sIRAReferRID,
				@sIRACustType,
				@pAgAAppliedReason,
				@pDtlJson);
	END;
	-- OP#44264 add check dbo.CheckMthEndCommissionApplication
	ELSE IF @sRecTypeKey = @sRecTypeKeyMCA
	BEGIN
		SELECT
			@pErrCode = ErrCode,
			@pErrMsg = ErrMsg
		FROM
			dbo.CheckMthEndCommissionApplication(@sAgAAppRID,
				@pActionType,
				@sIsReviewer,
				@sIsApprover,
				@pAgARecStatus,
				@pAgAAppliedReason,
				@pDtlJson);
	END;



	IF @pErrCode <> 0
	BEGIN
		RETURN;
	END;
	IF @pAgAAppliedReason IS NOT NULL
	BEGIN
		SET @sAgAAppliedReason = @pAgAAppliedReason;
	END;
	IF @pAgAExaminedReason IS NOT NULL
	BEGIN
		SET @sAgAExaminedReason = @pAgAExaminedReason;
	END;

	SET @sDefaultNoticeGrp = '=bw56a';
	IF (@pActionType = 'I' OR @pActionType = 'C' OR (@pActionType = 'U' AND (@pIsExamined = 1 OR @pAgARecStatus <> @sAgARecStatus)))
	BEGIN
		SET @sIsStateUpdate = 1;
		--IF @sAgAAgentCodeIn IS NULL AND @pAgAAgentCodeIn IS NOT NULL
		--BEGIN
		--	SET @sAgAAgentCodeIn = @pAgAAgentCodeIn
		--END
		IF ISNULL(@pAgARowID, 0) <= 0
		BEGIN
			SET @sCreatedBy = @pAgAExecutedBy;
		END;
		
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
		END;
	END;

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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
		ELSE IF @sRecTypeKey = @sRecTypeKeySA
		BEGIN
			EXEC [spa].[SUN_SetShareApplication]
			  @pRowID = @sAgAAppRID,
			  @pRecStatus = @pAgARecStatus,
			  @pActionType = @pActionType, -- I/U/C
			  @pIsExamined = @pIsExamined,
			  @pMainCompNo = @pMainCompNo,
			  @pDtlJson = @pDtlJson,
			  --@pTranJson = @pTranJson,
			  @pExecutedBy = @pAgAExecutedBy,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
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
			  @pRollSourceTypeList = @sRollSourceTypeList,
			  @pTestMode = @pTestMode, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			  --@pNonceToken VARCHAR(64) ,
			  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			  @pErrCode = @pErrCode OUTPUT ,
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
		-- OP#42114
		ELSE IF @sRecTypeKey = @sRecTypeKeyALA
		BEGIN
			EXEC spa.SUN_SetAgentLabelApplication @pRowID = @sAgAAppRID,
			                                      @pRecStatus = @pAgARecStatus,
			                                      @pActionType = @pActionType, -- I/U/C
			                                      @pIsExamined = @pIsExamined,
			                                      @pMainCompNo = @pMainCompNo,
			                                      @pDtlJson = @pDtlJson,
			                                      @pExecutedBy = @pAgAExecutedBy,
			                                      @pTestMode = @pTestMode,
			                                      @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                      @pErrCode = @pErrCode OUTPUT,
			                                      @pErrMsg = @pErrMsg OUTPUT			
		END;
		ELSE IF @sRecTypeKey = @sRecTypeKeyRA
		BEGIN
			EXEC spa.SUN_SetRollingApplication @pRowID = @sAgAAppRID,
			                                   @pRecStatus = @pAgARecStatus,
			                                   @pCompNo = @sRACompNo,
			                                   @pCurrCode = @sRACurrCode,
			                                   @pAppliedAmt = @sRAAppliedAmt,
			                                   @pStartDateTime = @sRAStartDateTime,
			                                   @pEndDateTime = @sRAEndDateTime,
											   @pProgramCentreRID = @sProgramCentreRID,
			                                   @pActionType = @pActionType, -- I/U/C
			                                   @pIsExamined = @pIsExamined,
			                                   @pMainCompNo = @pMainCompNo,
			                                   @pDtlJson = @pDtlJson,
			                                   @pExecutedBy = @pAgAExecutedBy,
			                                   @pTokenStatus = @sTokenStatus,
			                                   @pTokenUpdBy = @sTokenUpdBy,
			                                   @pTokenUpdDt = @sTokenUpdDt,
											   @pAgentLst = @sAgentLst,
			                                   @pTestMode = @pTestMode,
			                                   @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                   @pErrCode = @pErrCode OUTPUT,
			                                   @pErrMsg = @pErrMsg OUTPUT			
		END;
		ELSE IF @sRecTypeKey = @sRecTypeKeyAIA
		BEGIN
			EXEC spa.SUN_SetAccountInfoApplication @pRowID = @sAgAAppRID,
			                                       @pRecStatus = @pAgARecStatus,
			                                       @pCompNo = @sAIACompNo,
			                                       @pCageCodeIn = @sAIACageCodeIn,
												   @pAgentCodeIn = @sAIAAgentCodeIn,
			                                       @pAgentUpdateJson = @sAIAAgentUpdateJson,
												   @pAgentExtUpdateJson = @sAIAAgentExtUpdateJson,
			                                       @pAllAlteredStr = @sAIAAllAlteredStr,
			                                       @pAllAlteredManageStr = @sAIAAllAlteredManageStr,
			                                       @pSensitiveAlteredStr = @sAIASensitiveAlteredStr,
			                                       @pNegativeSMSJson = @sAIANegativeSMSJson,
			                                       @pAgentTypeSMSStr = @sAIAAgentTypeSMSStr,
												   @pAgentAuthAccessJson = @sAgentAuthAccessJson,
												   @pAgentTelUpdateJson = @sAIAAgentTelUpdateJson,
			                                       @pActionType = @pActionType, -- I/U/C
			                                       @pIsExamined = @pIsExamined,
			                                       @pMainCompNo = @pMainCompNo,
			                                       @pDtlJson = @pDtlJson,
			                                       @pExecutedBy = @pAgAExecutedBy,
			                                       @pTestMode = @pTestMode,
			                                       @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                       @pErrCode = @pErrCode OUTPUT,
			                                       @pErrMsg = @pErrMsg OUTPUT			
		END;
		ELSE IF @sRecTypeKey = @sRecTypeKeyRBA
		BEGIN
			EXEC spa.SUN_SetRebateApplication @pRowID = @sAgAAppRID,
			                                  @pRecStatus = @pAgARecStatus,
			                                  @pActionType = @pActionType, -- I/U/C
											  @pJsonContent = @sJsonContent,
			                                  @pIsExamined = @pIsExamined,
			                                  @pMainCompNo = @pMainCompNo,
			                                  @pDtlJson = @pDtlJson,
			                                  @pExecutedBy = @pAgAExecutedBy,
			                                  @pTestMode = @pTestMode,
			                                  @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                  @pErrCode = @pErrCode OUTPUT,
			                                  @pErrMsg = @pErrMsg OUTPUT			
		END;
		ELSE IF @sRecTypeKey = @sRecTypeKeyCCA
		BEGIN
			EXEC [spa].[SUN_SetCreditControlApplication]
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
			  @pErrMsg  = @pErrMsg OUTPUT;
		END;
		-- OP#44272
		ELSE IF @sRecTypeKey = @sRecTypeKeyIRA
		BEGIN
			EXEC spa.SUN_SetInstantRebateApplication @pRowID = @sAgAAppRID,
			                                         @pRecStatus = @pAgARecStatus,
			                                         @pCompNo = @sIRACompNo,
			                                         @pCurrCode = @sIRACurrCode,
			                                         @pAppliedAmt = @sIRAAppliedAmt,
											         @pCustomerRID = 0,
			                                         @pActionType = @pActionType, -- I/U/C
			                                         @pIsExamined = @pIsExamined,
			                                         @pMainCompNo = @pMainCompNo,
			                                         @pDtlJson = @pDtlJson,
			                                         @pExecutedBy = @pAgAExecutedBy,
			                                         @pTokenStatus = @sIRATokenStatus,
			                                         @pTokenUpdBy = @sIRATokenUpdBy,
			                                         @pTokenUpdDt = @sIRATokenUpdDt,
													 @pReferRID = @sIRAReferRID,
													 @pCustType = @sIRACustType,
			                                         @pTestMode = @pTestMode,
			                                         @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                         @pErrCode = @pErrCode OUTPUT,
			                                         @pErrMsg = @pErrMsg OUTPUT			
		END;

		-- OP#44264
		ELSE IF @sRecTypeKey = @sRecTypeKeyMCA
		BEGIN
			EXEC spa.SUN_SetMthEndCommissionApplication @pRowID = @sAgAAppRID,
			                                      @pRecStatus = @pAgARecStatus,
			                                      @pActionType = @pActionType, -- I/U/C
			                                      @pIsExamined = @pIsExamined,
			                                      @pMainCompNo = @pMainCompNo,
			                                      @pDtlJson = @pDtlJson,
			                                      @pExecutedBy = @pAgAExecutedBy,
			                                      @pTestMode = @pTestMode,
			                                      @pUpdatedRowID = @sAgAAppRID OUTPUT,
			                                      @pErrCode = @pErrCode OUTPUT,
			                                      @pErrMsg = @pErrMsg OUTPUT			
		END;


		IF @pErrCode <> 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

		-- OP#44500 SET @stmpMainType
		SELECT 
		@stmpMainType = rad.MainType 
		FROM dbo.RollingApplicationDtl rad WHERE rad.RefRID = @sAgAAppRID 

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
				@sDefaultNoticeGrp);
				
			-- OP#42114 點下"提交"的USER為建立人 & 檢視人, 申請提交時狀態為"申請中" , OP#44264
			IF (@sRecTypeKey IN ( @sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyAIA, @sRecTypeKeyRBA, @sRecTypeKeyIRA, @sRecTypeKeyMCA ))
			BEGIN
				UPDATE aa
				SET aa.RecStatus = 'P',
					aa.AppliedBy = IIF(@sRecTypeKey = @sRecTypeKeyAIA, @sAIAAuthBy, aa.CreatedBy), -- 戶口資料, 授權人為檢視人
					aa.AppliedDt = @sNow
				FROM dbo.AgentApplication AS aa
				WHERE aa.RowID = @sRowID
			END

			--一配一審批直接批
			IF (@sRecTypeKey IN ( @sRecTypeKeyRA))
			BEGIN
				IF EXISTS
				(
					SELECT 1
					FROM dbo.AgentApplication            AS aa
					INNER JOIN dbo.RollingApplicationDtl AS rad
						ON aa.AppRID = rad.RefRID
					WHERE aa.RowID = @sRowID
						  AND rad.MainType = 'ONETOONE_CH_PROGRAM'
						  AND aa.RecType = 'ROLLING_APP' AND aa.RecStatus = 'P'
				)
				BEGIN
					EXEC spa.SUN_SetRollingApplication @pRowID = @sAgAAppRID,
													   @pRecStatus = 'A',
													   @pCompNo = @sRACompNo,
													   @pCurrCode = @sRACurrCode,
													   @pAppliedAmt = @sRAAppliedAmt,
													   @pStartDateTime = @sRAStartDateTime,
													   @pEndDateTime = @sRAEndDateTime,
													   @pProgramCentreRID = @sProgramCentreRID,
													   @pActionType = 'U', -- I/U/C
													   @pIsExamined = 1,
													   @pMainCompNo = @pMainCompNo,
													   @pDtlJson = NULL,
													   @pExecutedBy = 1000000000, -- 系統
													   @pTokenStatus = @sTokenStatus,
													   @pTokenUpdBy = @sTokenUpdBy,
													   @pTokenUpdDt = @sTokenUpdDt,
													   @pAgentLst = NULL,
													   @pTestMode = @pTestMode,
													   @pUpdatedRowID = @sAgAAppRID OUTPUT,
													   @pErrCode = @pErrCode OUTPUT,
													   @pErrMsg = @pErrMsg OUTPUT

					IF @pErrCode <> 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;
				END

				UPDATE aa
				SET aa.RecStatus = 'A',
					aa.ExaminedBy = 1000000000, -- 系統
					aa.ExaminedDt = @sNow,
					aa.AppliedBy = aa.CreatedBy, -- 戶口資料, 授權人為檢視人
					aa.AppliedDt = @sNow
				FROM dbo.AgentApplication AS aa
				INNER JOIN dbo.RollingApplicationDtl rad
				ON aa.AppRID = rad.RefRID				
				WHERE aa.RowID = @sRowID
				AND rad.MainType = 'ONETOONE_CH_PROGRAM'
				AND aa.RecType = 'ROLLING_APP'				
				
			END
        END;
		ELSE IF @pActionType = 'U'
		BEGIN
			SET @sRowID = @pAgARowID;
			IF @pIsExamined = 1
			BEGIN
				-- OP#42114, 戶口標籤 & 入場轉碼, 當審批人APPROVE申請時, 申請狀態自動轉成"部門完成", 跟單員工為"系統", 跟單時間為轉成"部門完成"的時間, 2020-12-11
				-- OP#42191, 1. 審批人對 [合資申請項目] 的項目審批後, Status 先轉成 : "已批核", 2. 之後特Token 使用後, 才把對應的 申請單轉為 : "部門完成", 2020-12-18
				IF (@sRecTypeKey IN ( @sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyAIA, @sRecTypeKeyRBA, @sRecTypeKeyIRA , @sRecTypeKeyMCA ) AND @pAgARecStatus = 'A')
				BEGIN
					--UPDATE dbo.AgentApplication
					--SET RecStatus = IIF(@sRecTypeKey = @sRecTypeKeyAIA, 'F', 'M'),
					--	DeptRemark = IIF(@sRecTypeKey = @sRecTypeKeyAIA, DeptRemark, ''),
					--	DeptBy = IIF(@sRecTypeKey = @sRecTypeKeyAIA, DeptBy, 1000000000),
					--	DeptDt = IIF(@sRecTypeKey = @sRecTypeKeyAIA, DeptDt, @sNow),
					--	AppliedReason = ISNULL(@pAgAAppliedReason, AppliedReason),
					--	ExaminedReason = @sAgAExaminedReason,
					--	ExaminedDt = @sNow,
					--	ExaminedBy = @pAgAExecutedBy,
					--	UpdDt = @sNow,
					--	UpdBy = 1000000000,
					--	NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					--WHERE RowID = @pAgARowID;

					-- DECLARE @stmpMainType varchar(20) = ''
					-- SELECT @stmpMainType = rad.MainType FROM dbo.RollingApplicationDtl rad WHERE rad.RefRID = @sAgAAppRID 

					UPDATE dbo.AgentApplication
					SET RecStatus = CASE @sRecTypeKey
										WHEN @sRecTypeKeyALA THEN
											'M'										
										WHEN @sRecTypeKeyRA THEN
											CASE WHEN @stmpMainType = 'RESET_ON_COUNT' THEN 'M' ELSE 'A' END
										WHEN @sRecTypeKeyAIA THEN
											'F'
										WHEN @sRecTypeKeyRBA THEN 
											'F'
										WHEN @sRecTypeKeyIRA THEN
											'A'
										-- OP#44264
										WHEN @sRecTypeKeyMCA THEN
											'M'
									END,
						DeptRemark = IIF((@sRecTypeKey = @sRecTypeKeyALA OR @sRecTypeKey = @sRecTypeKeyMCA), '', DeptRemark),
						DeptBy = IIF((@sRecTypeKey = @sRecTypeKeyALA OR @sRecTypeKey = @sRecTypeKeyMCA), 1000000000, DeptBy),
						DeptDt = IIF((@sRecTypeKey = @sRecTypeKeyALA OR @sRecTypeKey = @sRecTypeKeyMCA), @sNow, DeptDt),
						AppliedReason = ISNULL(@pAgAAppliedReason, AppliedReason),
						ExaminedReason = @sAgAExaminedReason,
						ExaminedDt = @sNow,
						ExaminedBy = @pAgAExecutedBy,
						UpdDt = @sNow,
						UpdBy = IIF((@sRecTypeKey = @sRecTypeKeyALA OR @sRecTypeKey = @sRecTypeKeyMCA), 1000000000, @pAgAExecutedBy),
						NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END
				ELSE
				BEGIN
					UPDATE dbo.AgentApplication
					SET RecStatus = @pAgARecStatus,
						AppliedReason = ISNULL(@pAgAAppliedReason, AppliedReason),
						ExaminedReason = @sAgAExaminedReason,
						ExaminedDt = @sNow,
						ExaminedBy = @pAgAExecutedBy,
						UpdDt = @sNow,
						UpdBy = @pAgAExecutedBy,
						NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END;
			END;
			ELSE
			BEGIN
				IF @pAgARecStatus = 'W' AND @sAgARecStatus = 'W'
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus,  AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END;
				ELSE IF @pAgARecStatus = 'P'
				BEGIN
					IF @sAgARecStatus = 'P'
					BEGIN
						UPDATE [dbo].[AgentApplication] 
						SET AppliedReason = @sAgAAppliedReason, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pAgARowID;
					END;
					ELSE IF @sAgARecStatus = 'W'
					BEGIN
						UPDATE [dbo].[AgentApplication] 
						SET [RecStatus] = @pAgARecStatus, AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, AppliedDt = @sNow, AppliedBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
						WHERE RowID = @pAgARowID;
					END;
				END;
				ELSE IF @pAgARecStatus IN ('F')
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, DeptDt = @sNow, DeptBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END;
				ELSE IF @pAgARecStatus IN ('M', 'T')
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = @pAgARecStatus, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, DeptRemark = ISNULL(@pAgADeptRemark, DeptRemark), DeptDt = @sNow, DeptBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END;
				ELSE
				BEGIN
					UPDATE [dbo].[AgentApplication] 
					SET [RecStatus] = CASE WHEN @pAgARecStatus = 'W' AND RecStatus IN ('R', 'T') THEN 'W' ELSE RecStatus END, AppliedReason = ISNULL(@sAgAAppliedReason, AppliedReason), ExaminedReason = ISNULL(@sAgAExaminedReason, ExaminedReason), UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
					WHERE RowID = @pAgARowID;
				END;
			END;
		END;
		ELSE IF @pActionType = 'C'
		BEGIN
			SET @sRowID = @pAgARowID;
			UPDATE [dbo].[AgentApplication] 
				SET [RecStatus] = 'C', [ExaminedReason] = @sAgAExaminedReason, UpdDt = @sNow, UpdBy = @pAgAExecutedBy, NoticeGrp = ISNULL(NoticeGrp, @sDefaultNoticeGrp)
				WHERE RowID = @pAgARowID;
		END;
		PRINT 'Finish Insert/Update AgentApplication';
		EXEC [spa].[SetAgentApplicationChange]
			@pRecTypeKey = @sRecTypeKey,
			@pMainCompNo	= @pMainCompNo,
			@pRowID  = @sRowID,
			@pAppRID = @sAgAAppRID,
			@pIsStateUpdate = @sIsStateUpdate,
			@pUUID = @sUUID OUTPUT,
			@pErrCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT;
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
			END;
			--SET @sJsonSMSQueRequest
			--	= N'{"pSMSType":"CREDIT_APPLIAgATION","pAgentCodeIn":"' + @pAgAAgentCodeIn + N'","pRowID":' + AgAST(@sRowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pDeptCName":null,"pDeptEName":null,"pCompNo":' + AgAST(@pMainCompNo AS VARCHAR(2)) + N',"pAgentCodeIn":"","pUpdBy":' 
			--	  + AgAST(@pAgAExecutedBy AS VARCHAR(14)) + N'}';

			--SELECT @sJsonSMSQueRequest
			--	= N'{"pSMSType":"CREDIT_APPLIAgATION","pAgentCodeIn":"' + ca.AgentCodeIn + N'","pRowID":' + AgAST(ca.RowID AS VARCHAR(14)) + N',"pUUID":"' + N''
			--	  + N'","pRefNoBPlay":null,"pDeptCName":null,"pDeptEName":null,"pCompNo":' + AgAST(@pMainCompNo AS VARCHAR(2)) + N',"pAgentCodeIn":"","pUpdBy":' 
			--	  + AgAST(ca.UpdBy AS VARCHAR(14)) + N'}'
			--	  FROM dbo.AgentApplication ca WHERE ca.RowID = @sRowID
			IF (@sAgARecStatus = 'R' OR @sAgARecStatus = 'T') AND @pAgARecStatus = 'W' AND @pActionType = 'U' AND 
				(@sRecTypeKey NOT IN ( @sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyAIA, @sRecTypeKeyRBA, @sRecTypeKeyCCA )) -- OP#42114
			BEGIN
				SET @sIsResubmit = 1;
			END;
			ELSE
			BEGIN
				SET @sIsResubmit = 0;
			END;

			--W: REVIEWING, P:PENDING, A:APPROVED, R:REJECTED, C:CANCELLED, F:DEPTFELLOW; M:DEPTCOMPLETE, T:DEPTCANCEL
			IF (@pActionType <> 'I' AND (@pActionType <> 'C' OR @sAgARecStatus <> 'W') AND @sIsResubmit = 0 AND @sRecTypeKey NOT IN (@sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyAIA, @sRecTypeKeyRBA, @sRecTypeKeyCCA, @sRecTypeKeyIRA, @sRecTypeKeyMCA)) OR
				(@sRecTypeKey IN (@sRecTypeKeyAIA, @sRecTypeKeyRBA) AND @pAgARecStatus IN ('W', 'M'))  -- OP#42114, 戶口資料, "已審批"時不 send, 等待"部門完成"時先 send, RecStatus is actually 'P' instead of 'W'
				OR 
				(@sRecTypeKey IN (@sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyCCA, @sRecTypeKeyIRA, @sRecTypeKeyMCA) AND @pAgARecStatus IN ('P','A','W','M') 
				-- OP#44500 (一配一現金PROGRAM申請_所有狀態更改都不發送SMS_)
				AND 
				@stmpMainType <> 'ONETOONE_CH_PROGRAM')
			BEGIN
				DECLARE @sSMSType VARCHAR(50);
				SELECT @sSMSType = IIF(@sRecTypeKey IN ( @sRecTypeKeyALA, @sRecTypeKeyRA, @sRecTypeKeyAIA, @sRecTypeKeyRBA, @sRecTypeKeyCCA, @sRecTypeKeyMCA ), 'CFAGENT_APPLICATION', 'AGENT_APPLICATION'); -- TO ask david (CFAGENT_APPLICATION???)
				SET @sJsonSMSQueRequest =
				(
					SELECT @sSMSType       AS pSMSType,
						   @pAgARecType    AS pRecType,
						   aga.AgentCodeIn AS pAgentCodeIn,
						   aga.RowID       AS pRowID,
						   @sUUID          AS pUUID,
						   NULL            AS pRefNoBPlay,
						   NULL            AS pDeptCName,
						   NULL            AS pDeptEName,
						   @pMainCompNo    AS pCompNo,
						   aga.UpdBy       AS pUpdBy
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
						@pAgAExecutedBy      AS CrtBy,
						GETDATE()            AS UpdDT,
						@pAgAExecutedBy      AS UpdBy,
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
			END;
		END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
			BEGIN
                COMMIT;
			END;
        END;
		IF @pNeedReturnResult = 1
		BEGIN
			SELECT @sRowID AS RowID;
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
END;

GO
