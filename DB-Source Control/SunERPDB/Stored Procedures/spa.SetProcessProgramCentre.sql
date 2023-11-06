SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessProgramCentre]
/*
	Description:
	************
	版面 : 單場單次 - 客人新增/編輯

	Remarks: 
	********
	-- 12/02/2020 
	SetProcessProgramCentre, 結算/交易/取消 左唔可以改
	- check recordState = 'U' only
		Recstatus = 
		S(已結算)/
		T(取消)/
		C(已交易)
		-> 唔可以改


	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pMemberClubJson    NVARCHAR(MAX),
	@pUpdBy				BIGINT,
	@pUpdDT				DATETIME2(7), -- added on 31/01/2020
    @pMainCompNo		INT,
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount	INT = 0,
	@sNewRowID			BIGINT = 0, --the rowid after inserting the ProgramCentre
	@sJson				NVARCHAR(MAX),
	@sUpdBy				BIGINT = @pUpdBy,
	@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken		VARCHAR(64),
	@StartDate			DATE, -- added on 31/01/2020
	@sEndDate			DATE, -- added on 31/01/2020
	@sIsOneToOneRequest CHAR(1) = 'N',
	@sIsAddCapital      CHAR(1) = 'N'


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sSetProgramCentre(
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14), 
		ProgramGroupRID		BIGINT,
		ProgramRID			BIGINT,
		RefNo				VARCHAR(30),
		CustType			VARCHAR(10),
		CustomerRID			BIGINT,
		CustName			NVARCHAR(50),
		NickName			NVARCHAR(50),
		IDType				VARCHAR(10),
		IDNo				VARCHAR(30),
		CustRemark			NVARCHAR(500),
		BirthDate			DATE,
		RecStatus			CHAR(1),
		CurrCode			VARCHAR(3),
		CapitalAmt			NUMERIC(18,4),
		StartDate			DATE,
		EndDate				DATE,
		ExpFreeAmt			NUMERIC(18,4),
		Remark				NVARCHAR(1000),
		ReferrerRID			BIGINT,
		ReferrerRecStatus	VARCHAR(1),
		AddCapital          NUMERIC(18,4),
		RecordState			VARCHAR(1)	
	);

	CREATE TABLE #sProgramCentreCustMemberClub(
		RowID BIGINT,
		ProgramCentreRID BIGINT,
		MemberClubCode VARCHAR(30),
		MemberCodeID VARCHAR(50), -- 賭場會藉
		Remark NVARCHAR(2000),
		RecordState VARCHAR(1)
	
	);


	CREATE TABLE #sProgramCentreRowID (
		RowID BIGINT
	)


	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO #sSetProgramCentre
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CrtTimestamp,
	    AgentCodeIn,
	    ProgramGroupRID,
	    ProgramRID,
	    RefNo,
	    CustType,
	    CustomerRID,
	    CustName,
	    NickName,
	    IDType,
	    IDNo,
	    CustRemark,
	    BirthDate,
	    RecStatus,
	    CurrCode,
	    CapitalAmt,
	    StartDate,
	    EndDate,
	    ExpFreeAmt,
	    Remark,
	    ReferrerRID,
	    ReferrerRecStatus,
		AddCapital,
	    RecordState
	)
	SELECT
		RowID,
        CompNo,
        CageCodeIn,
        CrtTimestamp,
        AgentCodeIn,
        ProgramGroupRID,
        ProgramRID,
        RefNo,
        CustType,
        CustomerRID,
        CustName,
        NickName,
        IDType,
        IDNo,
        CustRemark,
        BirthDate,
        RecStatus,
        CurrCode,
        CapitalAmt,
        StartDate,
        EndDate,
        ExpFreeAmt,
        Remark,
        ReferrerRID,
        ReferrerRecStatus,
		AddCapital,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID                   BIGINT			'$.RowID',
		CompNo					INT				'$.CompNo',
		CageCodeIn				VARCHAR(14)		'$.CageCodeIn',
		CrtTimestamp			DATETIME2(7)	'$.CrtTimestamp',
		AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
		ProgramGroupRID			BIGINT			'$.ProgramGroupRID',
		ProgramRID				BIGINT			'$.ProgramRID',
		RefNo					VARCHAR(30)		'$.RefNo',
		CustType				VARCHAR(10)		'$.CustType',
		CustomerRID				BIGINT			'$.CustomerRID',
		CustName				NVARCHAR(50)	'$.CustName',
		NickName				NVARCHAR(50)	'$.NickName',
		IDType					VARCHAR(10)		'$.IDType',
		IDNo					VARCHAR(30)		'$.IDNo',
		CustRemark				NVARCHAR(500)	'$.CustRemark',
		BirthDate				DATE			'$.BirthDate',
		RecStatus				CHAR(1)			'$.RecStatus',
		CurrCode				VARCHAR(3)		'$.CurrCode',
		CapitalAmt				NUMERIC(18,4)	'$.CapitalAmt',
		StartDate				DATE			'$.StartDate',
		EndDate					DATE			'$.EndDate',
		ExpFreeAmt				NUMERIC(18,4)	'$.ExpFreeAmt',
		Remark					NVARCHAR(1000)	'$.Remark',
		ReferrerRID				BIGINT			'$.ReferrerRID',
		ReferrerRecStatus		VARCHAR(1)		'$.ReferrerRecStatus',
		AddCapital              NUMERIC(18,4)	'$.AddCapital',
		RecordState				VARCHAR(1)		'$.RecordState'
	)


	-- we assume there's only one record in the Json

	INSERT INTO #sProgramCentreCustMemberClub
	(
	    RowID,
	    ProgramCentreRID,
	    MemberClubCode,
	    MemberCodeID,
		Remark,
	    RecordState
	)
	SELECT
		RowID,
	    ProgramCentreRID,
	    MemberClubCode,
	    MemberCodeID,
		Remark,
	    RecordState
	FROM OPENJSON(@pMemberClubJson) WITH (
		RowID				BIGINT '$.RowID',
		ProgramCentreRID	BIGINT '$.ProgramCentreRID',
		MemberClubCode		VARCHAR(30) '$.MemberClubCode',
		MemberCodeID		VARCHAR(50) '$.MemberCodeID', -- 賭場會藉
		Remark				NVARCHAR(2000) '$.Remark',
		RecordState			VARCHAR(1) '$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY


		SELECT
        @StartDate = sspc.StartDate,
		@sEndDate = sspc.EndDate
		FROM  #sSetProgramCentre sspc

		IF @StartDate > @sEndDate BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'開始時間不能大於結束時間';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF (SELECT COUNT(*) FROM #sSetProgramCentre WHERE RecordState = 'U') > 0 BEGIN 
			-- 結算/交易/取消 左唔可以改
			IF (
				SELECT 
				COUNT(*)
				FROM dbo.ProgramCentre pc
				INNER JOIN #sSetProgramCentre sspc
				ON pc.RowID = sspc.RowID
				WHERE pc.RecStatus IN ('S','T','C') ) > 0  
			BEGIN 
				SET @pErrCode = 2;
				SET @pErrMsg = N'PROGRAM 結算/交易/取消 後不能修改';
				RAISERROR(@pErrMsg, 11, 1);
			END

		END


		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		SET @sJson = ''
		SELECT @sJson =
			( SELECT    
					sspc.RowID,
					sspc.CompNo,
					sspc.CageCodeIn,
					sspc.CrtTimestamp,
					sspc.AgentCodeIn,
					sspc.ProgramGroupRID,
					sspc.ProgramRID,
					sspc.RefNo,
					sspc.CustType,
					sspc.CustomerRID,
					sspc.CustName,
					sspc.NickName,
					sspc.IDType,
					sspc.IDNo,
					sspc.CustRemark,
					sspc.BirthDate,
					sspc.RecStatus,
					sspc.CurrCode,
					sspc.CapitalAmt,
					sspc.StartDate,
					sspc.EndDate,
					sspc.ExpFreeAmt,
					sspc.Remark,
					sspc.ReferrerRID,
					sspc.ReferrerRecStatus,
					@sUpdBy AS UpdBy,
					@sUpdDt AS UpdDT,
					sspc.RecordState 
				  FROM #sSetProgramCentre sspc
				  FOR JSON PATH, INCLUDE_NULL_VALUES)

		IF (SELECT COUNT(1) FROM #sSetProgramCentre AS spcri  
			INNER JOIN dbo.Program AS p ON p.ProgramGroupRID = spcri.ProgramGroupRID AND p.RowID = spcri.ProgramRID
			LEFT JOIN dbo.ProgramCentre AS pc ON pc.RowID = spcri.RowID
			WHERE p.CapitalType = 'CASH_OTO' AND ISNULL(pc.RecStatus,'P') = 'P' AND spcri.RecStatus = 'R' AND ISNULL(spcri.CapitalAmt,0) <> 0) > 0 BEGIN
			
			SET @sIsOneToOneRequest = 'Y'

		END
		IF(SELECT COUNT(1) FROM #sSetProgramCentre AS spcri 
			INNER JOIN dbo.Program AS p ON p.ProgramGroupRID = spcri.ProgramGroupRID AND p.RowID = spcri.ProgramRID
			INNER JOIN dbo.ProgramCentre AS pc ON pc.RowID = spcri.RowID
			WHERE p.CapitalType = 'CASH_OTO' AND (ISNULL(spcri.AddCapital,0) > 0 AND spcri.RecStatus IN ('P','A','R'))) > 0 BEGIN
			SET @sIsOneToOneRequest = 'Y'
			SET @sIsAddCapital = 'Y'
		END		

		INSERT INTO #sProgramCentreRowID
		(
			RowID
		)
		EXEC spa.SetProgramCentre   @pBaseJson		 = @pBaseJson,             -- nvarchar(max)
				                    @pJson			 = @sJson,                 -- nvarchar(max)
				                    @pMainCompNo	 = @pMainCompNo,             -- int
				                    @pIsReturnRID	 = 'Y',           -- char(1)
				                    @pErrCode		 = @pErrCode OUTPUT, -- int
				                    @pErrMsg		 = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		
		IF @sIsOneToOneRequest = 'Y' BEGIN
			--DECLARE @pErrCode INT,
			--		@pErrMsg  NVARCHAR(200);
			DECLARE @sCompNo INT, @sCurrCode VARCHAR(3), @sAppliedAmt NUMERIC(18,4), @sProgramCentreRID BIGINT, @sIndividualJson NVARCHAR(MAX), @sAgentCodeIn VARCHAR(14)
			SELECT @sAgentCodeIn = sspc.AgentCodeIn ,@sCompNo = sspc.CompNo, @sCurrCode = sspc.CurrCode, 
				@sAppliedAmt = CASE WHEN @sIsAddCapital = 'Y' THEN ISNULL(sspc.AddCapital,0) ELSE ISNULL(sspc.CapitalAmt,0) END--,
				--@sProgramCentreRID = sspc.RowID
			FROM #sSetProgramCentre AS sspc

			SELECT @sProgramCentreRID = RowID FROM #sProgramCentreRowID AS spcri

			SET @sIndividualJson = N'[{"CompNo":'+ CAST(@sCompNo AS VARCHAR(10)) +',"CurrCode":"'+@sCurrCode+'","AppliedAmt":'+CAST(@sAppliedAmt AS varchar(25))+', "ProgramCentreRID":' + CAST(@sProgramCentreRID AS VARCHAR(20)) + '}]'

			EXEC apiSet.SUN_SetAgentApplication @pAgARowID = 0,
                                    @pAgARecType = 'ROLLING_APP',
                                    @pAgASubRecType = 'ROLLING_APP',
                                    @pAgAExecutedBy = @pUpdBy, -- to edit
                                    @pAgAAgentCodeIn = @sAgentCodeIn, -- to edit
                                    @pAgARecStatus = 'W',
                                    @pAgAAppliedReason = N'一配一開工申請', -- to edit
                                    @pAgAExaminedReason = NULL,
                                    @pAgADeptRemark = N'',
                                    @pActionType = 'I',
                                    @pIsExamined = 0,
                                    @pMainCompNo = @pMainCompNo, -- to edit
                                    @pIndividualJson = @sIndividualJson, -- to edit
                                    @pDtlJson = N'[{"RowID":0,"MainType":"ONETOONE_CH_PROGRAM","RecordState":"I"}]', -- to edit
                                    @pNeedReturnResult = 0,
                                    @pTestMode = 0,
                                    @pErrCode = @pErrCode OUTPUT,
                                    @pErrMsg = @pErrMsg OUTPUT;
		END		

		-- get ProgramCentreRID from exec SetProgramCentre
		SELECT @sNewRowID = RowID FROM #sProgramCentreRowID

		-- exec MemberClub
		IF (SELECT COUNT(*) FROM #sProgramCentreCustMemberClub) > 0 BEGIN
			-- insert only when MemberClubJSON has Records

			IF  (SELECT COUNT(*) FROM #sSetProgramCentre WHERE RecordState = 'I') > 0
			BEGIN
				UPDATE spcmc
				SET spcmc.ProgramCentreRID = @sNewRowID
				FROM #sProgramCentreCustMemberClub spcmc
			END
			

			SET @sJson = ''
			SELECT @sJson =
			(	SELECT 
				RowID,
				ProgramCentreRID,
				MemberClubCode,
				MemberCodeID,
				@sUpdBy AS UpdBy,
				@sUpdDt AS UpdDT,
				Remark,
				RecordState FROM #sProgramCentreCustMemberClub
				FOR JSON PATH, INCLUDE_NULL_VALUES)

			EXEC spa.SetProgramCentreCustMemberClub @pBaseJson		= @pBaseJson,             -- nvarchar(max)
													@pJson			= @sJson,                 -- nvarchar(max)
													@pMainCompNo	= @pMainCompNo,             -- int
													@pIsReturnRID	= 'N',           -- char(1)
													@pErrCode		= @pErrCode OUTPUT, -- int
													@pErrMsg		= @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;		
		END
		IF (@pIsReturnRID = 'Y') BEGIN
			IF (SELECT COUNT(*) FROM #sSetProgramCentre WHERE RecordState = 'I') > 0 BEGIN
				SELECT
        			@sNewRowID AS RowID
			END
			ELSE 
				SELECT TOP 1 
				RowID AS RowID
				FROM #sSetProgramCentre
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentre') IS NOT NULL
		DROP TABLE #sDataSet_SetProgramCentre
	IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentreCustMemberClub') IS NOT NULL
		DROP TABLE #sDataSet_SetProgramCentreCustMemberClub
	IF OBJECT_ID('tempdb..#sProgramCentre') IS NOT NULL
		DROP TABLE #sProgramCentre
	IF OBJECT_ID('tempdb..#sProgramCentreCustMemberClub') IS NOT NULL
		DROP TABLE #sProgramCentreCustMemberClub
	IF OBJECT_ID('tempdb..#sProgramCentreRowID') IS NOT NULL
		DROP TABLE #sProgramCentreRowID
	
END
GO
