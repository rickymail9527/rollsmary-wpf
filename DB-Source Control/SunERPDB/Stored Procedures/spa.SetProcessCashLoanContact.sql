SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCashLoanContact]
/*
	Description: 
	************
	現金借貸 -> 聯絡紀錄更新 (打電話後popup)

	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pRecordJson    NVARCHAR(MAX),
	@pSolutionJson    NVARCHAR(MAX),
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pIsEditSolution CHAR(1) = 'N',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	/*
		DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetProcessCashLoanContact @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                -- nvarchar(max)
                                        @pJson = N'{   
										"RowID":"0",
										
										"RefNo": "H138373",  
										"ContactType": "PHONE",
										"ContactDate": "2019-09-12",
										"Response": "Response2",
										
										"Remark": "Remark2",
										"CannotContactDate": "2019-09-12",
										"AppointmentContactDate": "2019-08-31",
										
										"AppointmentCount": "2",
										"NextFollowDate": "2019-08-31",       
										"IsNotice" : "Y",
										"AppointmentStatus" :"SUCCESS",
										"AppointmentDate": "2019-10-30",
										
										"ResponseStatus": "SHUTDOWN",
										"AssetDate": "2019-08-30",
										"AssetRemark": "RemarkRemark114",
										
										"HaveSolution":"Y",
										"PresidentAppointment":"N"
										}',                    -- nvarchar(max)
                                        @pRecordJson = N'[{"RowID":0, 
										"ContactRID":0,
										"Extension":"08534003",
										"ExtensionName":"08534003",
										"Src":"08534003",
										"Dst":"08534000",
										"StartTime":"2019-09-25 13:33:59",
										"Answer":"2019-09-25 13:34:01",
										"EndTime":"2019-09-25 13:34:05",
										"Duration":6,
										"Billsec":4,
										"Disposition":"ANSWERED",
										"RecordFile":"08534000_08534003__20190925133359",
										"Direct":"INCOMING",
										"RecordState":"I"
										}]',              -- nvarchar(max)
                                        @pSolutionJson = N'{
    									"rowID": 0,
    									"refNo":"H138373",
    									"startDate":"2019-06-05",
										"endDate":"2019-06-10",
										"postpone": 1,
    									"solution":"test add new 6",
    									"solutionStatus":"SUCCESS",
    									"solutionExpDate":"2019-06-11",
    									"targetRtnAmt": 275.412,
										"targetPenaltyRtnAmt": 43490.34,
										"overdueAmt": 52394.34,
										"realRtnAmt": 323.34,
										"realPenaltyRtnAmt": 0,
										"ReturnType":"SINGLE",
										"TotalRtnAmt":100000,
										"CurrPeriod": 1,
										"TotalPeriod": 1
    									}',            -- nvarchar(max)
                                        @pUpdBy = 1000000001,                     -- bigint
                                        @pUpdDT = '2020-03-18 08:32:34', -- datetime2(7)
                                        @pMainCompNo = 80,                -- int
                                        @pIsReturnRID = '',              -- char(1)
                                        @pErrCode = @pErrCode OUTPUT,    -- int
                                        @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)

	*/


	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/
	--SET NOCOUNT ON added to prevent extra result sets from
	--interfering with SELECT statements.

	 /*
	1.1 Checking
	1.2 SetProcessCashLoanSolution
	1.3 SetCashLoanContact
	1.35 handle 冇轉番有方案 call SetCashLoanSolution
	1.4 SetCashLoanContactDtl
	1.5 SetCashLoanContactRecord
	*/

	-- execution testing code
	--DECLARE
	--@pBaseJson		NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	--@pJson			NVARCHAR(MAX) = N'{   
	--									"RowID":"95000000010013",
	--									"RefNo":"H138373",
	--									"ContactType": "PHONE",
	--									"ContactDate": "2019-09-12",
	--									"Response": "Response2",
	--									"Remark": "Remark2",
	--									"CannotContactDate": "2019-09-12",
	--									"AppointmentContactDate": "2019-08-31",
	--									"AppointmentCount": "2",
	--									"NextFollowDate": "2019-08-31",       
	--									"IsNotice" : "Y",
	--									"AppointmentStatus" :"SUCCESS",
	--									"AppointmentDate": "2019-10-30",            
	--									"ResponseStatus": "SHUTDOWN",
	--									"AssetDate": "2019-08-30",
	--									"AssetRemark": "RemarkRemark114",
	--									"HaveSolution":"Y",
	--									"PresidentAppointment":"N"
	--									}',                    -- nvarchar(max),
	--@pRecordJson    NVARCHAR(MAX) = N'{}',
	----@pSolutionJson  NVARCHAR(MAX)  = N'{}',
	--@pSolutionJson    NVARCHAR(MAX) = N'{"RowID": 95000000010018,
	--									"RefNo":"H138373",
	--									"StartDate":"2019-01-01",
	--									"EndDate":"2019-01-31",
	--									"Postpone": 10,
	--									"Solution":"test add new 6",
	--									"SolutionStatus":"FOLLOWUP",
	--									"SolutionExpDate":"2019-06-11",
	--									"TargetRtnAmt": 320,
	--									"TargetPenaltyRtnAmt": 20,
	--									"OverdueAmt": 1000000.0000,
	--									"RealRtnAmt": 0,
	--									"RealPenaltyRtnAmt": 0,
	--									"ReturnType":"SINGLE",
	--									"TotalRtnAmt":100000,
	--									"CurrPeriod": 1,
	--									"TotalPeriod": 1
	--									}',            -- nvarchar(max),
	--@pUpdBy			BIGINT = 1000000001,
	--@pUpdDT			DATETIME2(7) = '2020-03-18 08:32:34',
 --   @pMainCompNo	INT = 95,
	--@pIsReturnRID	CHAR(1) = 'Y',
	--@pIsEditSolution CHAR(1) = 'N',
 --   @pErrCode		INT = 0 ,
 --   @pErrMsg		NVARCHAR(200) 

	SET NOCOUNT ON;

	DECLARE 
	@sBeginTranCount		INT = 0,
	@sRowID					BIGINT = 0, -- the rowid from param
	@sNewRowID				BIGINT = 0, --the rowid after inserting the CashLoanContact
	@sNewSolutionRowID      BIGINT = 0,
	@sNextFollowDate		DATETIME2,
	@sOriginalNextFollowDate DATETIME2 = NULL,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken			VARCHAR(64), -- added on 28/08/2019
	@sSolutionInsertCount	INT = 0,
	@sSolutionEditCount		INT = 0,

	@sRefNo				VARCHAR(15) , 
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(), 
	@sIsNotice					CHAR(1), --提示
	@sUpdBy						BIGINT = @pUpdBy,
	@sJson						NVARCHAR(MAX),
	@sLatestContactRID			BIGINT,
	@sOldSolutionRID			BIGINT = 0,
	@sEditCashLoanContact	CHAR(1) = 'Y', -- 是否有update CashLoanContact,
	@sXML_SMSQue				XML = NULL,
	@sJsonSMSQueRequest			NVARCHAR(4000);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);


	DECLARE @vDataSet_SetCashLoanContact TABLE(
		RowID					BIGINT ,
		RefNo					VARCHAR(15),
		ContactType				varchar(10)	,--聯絡方式
		ContactDate				DATE, --聯絡日期
		Response				nvarchar(1000), --回應
		Remark					nvarchar(1000), --傭註
		CannotContactDate		DATE, --開始聯絡不上
		AppointmentContactDate	DATE, --開始通知約見
		AppointmentCount		INT, --約見次數
		NextFollowDate			DATE, --下次跟進日期
		IsNotice				char(1), --提示
		AppointmentStatus		VARCHAR(10), --約見狀態
		AppointmentDate			DATE, --約見日期
		-- SolutionExpDate			DATE, --方案到期日 
		ResponseStatus			VARCHAR(30), --接聽狀態
		AssetDate				DATE, --資產日期
		AssetRemark				nvarchar(2000), --資產情況
		--LabelCode				varchar(1000), --標籤
		HaveSolution			CHAR(1), -- added on 18/03/2020
		PresidentAppointment	CHAR(1) --總裁約見

	);


	DECLARE @vDataSet_SetCashLoanContactRecord Table(
		RowID				BIGINT,
		ContactRID			bigint,
		Extension			varchar(20),
		ExtensionName		VARCHAR(20),
		Src					varchar(20),
		Dst					varchar(20),
		StartTime			DATETIME2(7),
		Answer				datetime2(7),
		EndTime				datetime2(7),
		Duration			INT,
		Billsec				INT,
		Disposition			varchar(20),
		RecordFile			varchar(1000),
		Direct				VARCHAR(20),
		RecStatus			CHAR(1),
		RecordState			VARCHAR(1) 
	)

	DECLARE @vDataSet_SetCashLoanSolution TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		RefNo				VARCHAR(15),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		OverdueAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020
		-- OP# 38519  分期方案管理
		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT -- added on 15/05/2020
		--
		
	);


	CREATE TABLE #sContactRowID (
		RowID BIGINT
	)

	CREATE TABLE #sSolutionRowID2 (
		RowID BIGINT
	)

	CREATE TABLE #sCashLoanContactDtl (
		RowID			BIGINT,
		ContactRID		BIGINT, 
		RecType			VARCHAR(20), 
		RecDate			DATE, 
		RecStartDate	DATE,
		RecRemark		NVARCHAR(2000), 
		UpdBy			BIGINT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #sCashLoanContact (
		RowID  bigint,
		RefNo				VARCHAR(15),
		CrtTimestamp  datetime2(7),
		ContactType  varchar(10),
		ContactDate  date,
		Remark  nvarchar(1000),
		NextFollowDate  date,
		RecStatus  char(1),
		UpdBy  bigint,
		UpdDT  datetime2(7),
		AppointmentStatus  varchar(10),
		AppointmentContactDate  date,
		AppointmentDate  date,
		AppointmentCount  int,
		ResponseStatus  varchar(30),
		CannotContactDate  date,
		IsNotice  char(1),
		SolutionRID		 BIGINT, -- added on 02/03/2020
		HaveSolution	 CHAR(1), -- added on 18/03/2020
		PresidentAppointment CHAR(1),
		RecordState		 VARCHAR(1)	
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
	
	INSERT INTO @vDataSet_SetCashLoanContact
	(
	    RowID,
	    RefNo,
	    ContactType,
	    ContactDate,
	    Response,
	    Remark,
	    CannotContactDate,
	    AppointmentContactDate,
	    AppointmentCount,
	    NextFollowDate,
	    IsNotice,
	    AppointmentStatus,
	    AppointmentDate,
	    ResponseStatus,
	    AssetDate,
	    AssetRemark,
	    HaveSolution,
	    PresidentAppointment
	)
	SELECT
		RowID,
	    RefNo,
	    ContactType,
	    ContactDate,
	    Response,
	    Remark,
	    CannotContactDate,
	    AppointmentContactDate,
	    AppointmentCount,
	    NextFollowDate,
	    IsNotice,
	    AppointmentStatus,
	    AppointmentDate,
	    ResponseStatus,
	    AssetDate,
	    AssetRemark,
	    HaveSolution,
	    PresidentAppointment
	FROM OPENJSON(@pJson) WITH (
		RowID                   BIGINT  '$.RowID',
		RefNo					VARCHAR(15) '$.RefNo',
		ContactType             varchar(10)      '$.ContactType',
		ContactDate             DATE '$.ContactDate', 
		Response                nvarchar(1000) '$.Response', 
		Remark                  nvarchar(1000) '$.Remark', 
		CannotContactDate       DATE '$.CannotContactDate', 
		AppointmentContactDate  DATE '$.AppointmentContactDate', 
		AppointmentCount        INT '$.AppointmentCount', 
		NextFollowDate			DATE '$.NextFollowDate', 
		IsNotice                char(1) '$.IsNotice', 
		AppointmentStatus		VARCHAR(10) '$.AppointmentStatus', 
		AppointmentDate			DATE '$.AppointmentDate',
		ResponseStatus			VARCHAR(30) '$.ResponseStatus', 
		AssetDate               DATE '$.AssetDate',
		AssetRemark             nvarchar(2000) '$.AssetRemark',
		HaveSolution            CHAR(1) '$.HaveSolution' ,
		PresidentAppointment	CHAR(1) '$.PresidentAppointment' 
	)
	
	INSERT INTO @vDataSet_SetCashLoanContactRecord
	(
	    RowID,
	    ContactRID,
	    Extension,
	    ExtensionName,
	    Src,
	    Dst,
	    StartTime,
	    Answer,
	    EndTime,
	    Duration,
	    Billsec,
	    Disposition,
	    RecordFile,
	    Direct,
	    RecStatus,
	    RecordState
	)
	SELECT      
		RowID,
		ContactRID,
		Extension,
		ExtensionName,
		Src,
		Dst,
		StartTime,
		Answer,
		EndTime,
		Duration,
		Billsec,
		Disposition,
		RecordFile,
		Direct,
		RecStatus,
		RecordState 
    FROM OPENJSON(@pRecordJson) WITH (
		RowID				BIGINT '$.RowID',
		ContactRID			BIGINT '$.ContactRID',
		Extension			VARCHAR(20) '$.Extension',
		ExtensionName		VARCHAR(20) '$.ExtensionName',
		Src					VARCHAR(20) '$.Src',
		Dst					VARCHAR(20) '$.Dst',
		StartTime			DATETIME2(7) '$.StartTime',
		Answer				DATETIME2(7) '$.Answer',
		EndTime				DATETIME2(7) '$.EndTime',
		Duration			INT '$.Duration',
		Billsec				INT '$.Billsec',
		Disposition			VARCHAR(20) '$.Disposition',
		RecordFile			VARCHAR(1000) '$.RecordFile',
		Direct				VARCHAR(20) '$.Direct',
		RecStatus			CHAR(1) '$.RecStatus',
		RecordState			VARCHAR(1)  '$.RecordState'
	)

	INSERT INTO @vDataSet_SetCashLoanSolution
	(
	    RowID,
	    RefNo,
	    StartDate,
	    EndDate,
	    Solution,
	    Postpone,
	    SolutionExpDate,
	    SolutionStatus,
	    TargetRtnAmt,
	    TargetPenaltyRtnAmt,
	    OverdueAmt,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    ReturnType,
	    TotalRtnAmt,
	    CurrPeriod,
	    TotalPeriod
	)
	SELECT
		RowID,
	    RefNo,
	    StartDate,
	    EndDate,
	    Solution,
	    Postpone,
	    SolutionExpDate,
	    SolutionStatus,
	    TargetRtnAmt,
	    TargetPenaltyRtnAmt,
	    OverdueAmt,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    ReturnType,
	    TotalRtnAmt,
	    CurrPeriod,
	    TotalPeriod
	FROM OPENJSON(@pSolutionJson) WITH (
		RowID					BIGINT			'$.RowID',
		RefNo					VARCHAR(15)		'$.RefNo',
		StartDate				DATE			'$.StartDate',
		EndDate					DATE			'$.EndDate',
		Solution                nvarchar(1000)	'$.Solution', 
		Postpone				INT				'$.Postpone',
		SolutionExpDate			DATE			'$.SolutionExpDate',
		SolutionStatus			VARCHAR(15)		'$.SolutionStatus',
		TargetRtnAmt			NUMERIC(18,4)	'$.TargetRtnAmt',
		TargetPenaltyRtnAmt		NUMERIC(18,4)	'$.TargetPenaltyRtnAmt',
		OverdueAmt				NUMERIC(18,4)	'$.OverdueAmt',
		RealRtnAmt				NUMERIC(18,4)	'$.RealRtnAmt',
		RealPenaltyRtnAmt		NUMERIC(18,4)	'$.RealPenaltyRtnAmt',
		ReturnType				VARCHAR(15)		'$.ReturnType', -- added on 15/05/2020
		TotalRtnAmt				NUMERIC(18,4)	'$.TotalRtnAmt',  -- added on 15/05/2020
		CurrPeriod				INT				'$.CurrPeriod', -- added on 15/05/2020
		TotalPeriod				INT				'$.TotalPeriod' -- added on 15/05/2020
	)

	SELECT @sEditCashLoanContact = CASE WHEN COUNT(1) = 0 THEN 'N' ELSE 'Y' END FROM @vDataSet_SetCashLoanContact
	SELECT @sSolutionInsertCount = COUNT(1)
	FROM @vDataSet_SetCashLoanSolution
	WHERE RowID = 0
	SELECT @sSolutionEditCount = COUNT(1)
	FROM @vDataSet_SetCashLoanSolution
	WHERE RowID <> 0

	IF @sEditCashLoanContact = 'Y' BEGIN 
		SELECT TOP 1 
			@sRefNo = RefNo, 
			@sRowID = RowID,
			@sIsNotice = IsNotice,
			@sNextFollowDate = NextFollowDate
		FROM @vDataSet_SetCashLoanContact

		SELECT 
		@sOldSolutionRID = ISNULL(clc.SolutionRID, 0),
		@sOriginalNextFollowDate = clc.NextFollowDate
		FROM dbo.CashLoanContact clc 
		WHERE clc.RefNo = @sRefNo AND clc.RecStatus = 'A'	 

	END

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		 -- Try to make the transaction scope as small as possible to reduce locking
		--1.1 Checking 
		SELECT @sLatestContactRID = RowID FROM dbo.CashLoanContact clc WHERE clc.RecStatus = 'A' AND clc.RefNo = @sRefNo
		IF @sEditCashLoanContact = 'Y' BEGIN
			IF @sRowID != 0 BEGIN				
				IF (@sLatestContactRID != @sRowID ) BEGIN
					SET @pErrCode = 1;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
			END
		END
		ELSE BEGIN -- 只有recordJson需update, 而所更改的contactRID已非最latest / Missing ContactRID
			IF (SELECT COUNT (*) FROM @vDataSet_SetCashLoanContactRecord ) > 0  BEGIN
				IF (SELECT TOP 1 ISNULL(ContactRID, 0) FROM @vDataSet_SetCashLoanContactRecord) = 0 BEGIN
					SET @pErrCode = 2;
					SET @pErrMsg = N'Missing ContactRID';
					RAISERROR(@pErrMsg, 11, 1);
				END

				IF (SELECT COUNT(1) FROM dbo.CashLoanContact clc
				INNER JOIN @vDataSet_SetCashLoanContactRecord vdsccr 
				ON clc.RowID = vdsccr.ContactRID
				WHERE clc.RecStatus = 'A' ) = 0 BEGIN
					SET @pErrCode = 3;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
			END
		END


		-- new error checking 
		IF @sSolutionEditCount > 0  BEGIN
			IF (SELECT COUNT(1) FROM dbo.CashLoanSolution cls
				INNER JOIN @vDataSet_SetCashLoanSolution vdsccs
				ON cls.RowID = vdsccs.RowID
				WHERE cls.RecStatus = 'A' ) = 0 BEGIN
					SET @pErrCode = 6;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
		END

		IF (@sEditCashLoanContact = 'N' AND @sSolutionInsertCount > 0) 
		BEGIN
			SET @pErrCode = 7;
			SET @pErrMsg = N'不能沒有聯絡記錄下新增方案';
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (@sSolutionEditCount > 0 AND @pIsEditSolution = 'N')  BEGIN
			IF (SELECT 
				COUNT(1) 
				FROM dbo.CashLoanSolution cls
				INNER JOIN @vDataSet_SetCashLoanSolution vdsccs
				ON cls.RowID = vdsccs.RowID
				WHERE 
					vdsccs.RowID <> 0
					AND 
					(	
						vdsccs.StartDate <> cls.StartDate
						OR
						vdsccs.EndDate <> cls.EndDate
						OR
						vdsccs.TargetRtnAmt <> cls.TargetRtnAmt
						OR
						vdsccs.TargetPenaltyRtnAmt <> cls.TargetPenaltyRtnAmt
						OR
						vdsccs.OverdueAmt <> cls.OverdueAmt
						OR
						vdsccs.RealRtnAmt <> cls.RealRtnAmt
						OR
						vdsccs.RealPenaltyRtnAmt <> cls.RealPenaltyRtnAmt
						OR
						vdsccs.ReturnType <> cls.ReturnType -- added on 15/05/2020
						OR
						vdsccs.TotalRtnAmt  <> cls.TotalRtnAmt -- added on 15/05/2020
						OR
						vdsccs.CurrPeriod <> cls.CurrPeriod -- added on 15/05/2020
						OR
						vdsccs.TotalPeriod <> cls.TotalPeriod -- added on 15/05/2020
					)
				) > 0 BEGIN
					SET @pErrCode = 8;
					SET @pErrMsg = N'修改方案時, 不能修改方案延期, 方案內容以外的資料';
					RAISERROR(@pErrMsg, 11, 1);
				END
		END

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		--1.2 SetProcessCashLoanSolution -----------------------------------------------------------------------------------------  
		IF 
			(	SELECT COUNT(1) 
				FROM  @vDataSet_SetCashLoanSolution sccs
				
			) > 0 
		BEGIN	
		
		
		SET @sJson = ''
			SELECT @sJson =
			( SELECT RowID,
                     RefNo,
                     StartDate,
                     EndDate,
                     Solution,
                     Postpone,
                     SolutionExpDate,
                     SolutionStatus,
                     TargetRtnAmt,
                     TargetPenaltyRtnAmt,
                     OverdueAmt,
                     RealRtnAmt,
                     RealPenaltyRtnAmt,
                     ReturnType,
                     TotalRtnAmt,
                     CurrPeriod,
                     TotalPeriod,
					 @sUpdBy AS UpdBy,
					 @sUpdDt AS UpdDT
					 FROM @vDataSet_SetCashLoanSolution
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
		
		
		DECLARE @pNewRowID BIGINT = 0
		EXEC spa.SetProcessCashLoanSolution @pBaseJson = @pBaseJson,                -- nvarchar(max)
		                                         @pJson = @sJson,
		                                         @pPage = 'CONTACT',                     -- varchar(20)
		                                         @pMainCompNo = @pMainCompNo,                -- int
		                                         @pIsEditSolution = @pIsEditSolution,           -- char(1)
												 @pNewRowID = @pNewRowID OUTPUT,
		                                         @pErrCode = @pErrCode OUTPUT,    -- int
		                                         @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
	


			
				IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;	
				SELECT @sNewSolutionRowID = @pNewRowID

		END

		--1.3 SetCashLoanContact------------------------------------------------------------------------------------------------------------

				INSERT INTO #sCashLoanContact ( RowID ,
												RefNo,
		                                        ContactType ,
		                                        ContactDate ,
		                                        Remark ,
		                                        NextFollowDate ,
		                                        RecStatus ,
		                                        UpdBy ,
		                                        UpdDT ,
		                                        AppointmentStatus ,
		                                        AppointmentContactDate ,
		                                        AppointmentDate ,
		                                        AppointmentCount ,
		                                        ResponseStatus ,
		                                        CannotContactDate ,
		                                        IsNotice ,
												SolutionRID, -- added on 02/03/2020
												HaveSolution, -- added on 18/03/2020
												PresidentAppointment,
												RecordState)
			SELECT 0 ,       
				   vdssccc.RefNo,
                   vdssccc.ContactType ,
                   vdssccc.ContactDate ,
                   vdssccc.Remark ,
				   vdssccc.NextFollowDate ,
				   'A',
				   @sUpdBy ,
                   @sNow ,
                   vdssccc.AppointmentStatus ,
				   vdssccc.AppointmentContactDate ,
				   vdssccc.AppointmentDate ,
				   vdssccc.AppointmentCount ,
				   vdssccc.ResponseStatus ,
				   vdssccc.CannotContactDate ,
				   vdssccc.IsNotice ,
				   CASE WHEN @sSolutionInsertCount > 0 THEN @sNewSolutionRowID ELSE @sOldSolutionRID END AS SolutionRID, -- added on 02/03/2020
				   vdssccc.HaveSolution, -- added on 18/03/2020
				   vdssccc.PresidentAppointment,
                   'I' 
				   FROM @vDataSet_SetCashLoanContact vdssccc
				   --LEFT JOIN dbo.CashLoanSolution ccs ON 
				   --ccs.RowID = CASE WHEN @sSolutionInsertCount > 0 THEN @sNewSolutionRowID ELSE @sOldSolutionRID END

			INSERT INTO #sCashLoanContact ( 
				RowID ,
				RefNo,
				CrtTimestamp,
				ContactType ,
				ContactDate ,
				Remark ,
				NextFollowDate ,
				RecStatus ,
				UpdBy ,
				UpdDT ,
				AppointmentStatus ,
				AppointmentContactDate ,
				AppointmentDate ,
				AppointmentCount ,
				ResponseStatus ,
				CannotContactDate ,
				IsNotice ,
				SolutionRID, -- added on 02/03/2020
				HaveSolution, -- added on 18/03/2020
				PresidentAppointment,
				RecordState
			)
			SELECT ccc.RowID ,
                ccc.RefNo ,
                ccc.CrtTimestamp ,
                ccc.ContactType ,
                ccc.ContactDate ,
                ccc.Remark ,
                ccc.NextFollowDate ,
                'T' ,
                @sUpdBy ,
                @sNow ,
                ccc.AppointmentStatus ,
                ccc.AppointmentContactDate ,
                ccc.AppointmentDate ,
                ccc.AppointmentCount ,
                ccc.ResponseStatus ,
                ccc.CannotContactDate ,
                ccc.IsNotice ,
				ccc.SolutionRID, 
				ccc.HaveSolution, 
				ccc.PresidentAppointment,
				'U' FROM dbo.CashLoanContact ccc
				INNER JOIN @vDataSet_SetCashLoanContact  vdscc ON ccc.RefNo = vdscc.RefNo
				WHERE ccc.RecStatus = 'A'
		
					  
				--HaveSolution 由有轉冇, SolutionStatus = FOLLOWUP -->不能轉
				--HaveSolution 由冇轉有, SolutionStatus 不用睇
				DECLARE @sToday DATE = dbo.fnUTC8Now()
				DECLARE @sOldHaveSolution CHAR(1) = 'N'
				SELECT @sOldHaveSolution = HaveSolution
				FROM dbo.CashLoanContact
				WHERE RowID = @sLatestContactRID
				--case 1 經由@vDataSet_SetCashLoanSolution 改埋postpone/endDate, 以致solutionStatus有可能改至跟進中
				IF (SELECT COUNT(1)
				FROM @vDataSet_SetCashLoanSolution vdssccs
				INNER JOIN #sCashLoanContact sccc
				ON vdssccs.RefNo = sccc.RefNo
				WHERE vdssccs.RowID <> 0 AND sccc.HaveSolution = 'N'
				AND @sOldHaveSolution = 'Y'
				AND DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), vdssccs.EndDate) < @sToday --跟進中
				) > 0 
				BEGIN
					SET @pErrCode = 9;
					SET @pErrMsg = N'方案正跟進中, 不能更改有方案至沒有方案';
					RAISERROR(@pErrMsg, 11, 1);
				END

				--case 2 純粹改#sCashLoanContact 的haveSolution
				IF (SELECT COUNT(1)
				FROM #sCashLoanContact sccc
				WHERE sccc.HaveSolution = 'N'
				AND @sOldHaveSolution = 'Y'
				) > 0 
				AND (SELECT ccs.SolutionStatus FROM dbo.CashLoanSolution ccs  WHERE ccs.RowID = @sOldSolutionRID ) = 'FOLLOWUP' 
				BEGIN
					SET @pErrCode = 10;
					SET @pErrMsg = N'方案正跟進中, 不能更改有方案至沒有方案';
					RAISERROR(@pErrMsg, 11, 1);
				END
		--
				SET @sJson = ''
				 SELECT @sJson =
				( SELECT  RowID ,
						  RefNo,
						  CrtTimestamp ,
						  ContactType ,
						  ContactDate ,
						  Remark ,
						  NextFollowDate ,
						  RecStatus ,
						  UpdBy ,
						  UpdDT ,
						  AppointmentStatus ,
						  AppointmentContactDate ,
						  AppointmentDate ,
						  AppointmentCount ,
						  ResponseStatus ,
						  CannotContactDate ,
						  IsNotice ,
						  SolutionRID,
						  HaveSolution, -- added on 18/03/2020
						  PresidentAppointment,
						  RecordState 
						  FROM #sCashLoanContact 
						  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sContactRowID ( RowID )
				EXEC spa.SetCashLoanContact @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                                    @pJson = @sJson ,                 -- nvarchar(max)
				                                    @pMainCompNo = @pMainCompNo ,             -- int
				                                    @pIsReturnRID = 'Y' ,           -- char(1)
				                                    @pErrCode = @pErrCode OUTPUT , -- int
				                                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
			
			 SELECT @sNewRowID = RowID FROM #sContactRowID

			 -- 1.35 handle 冇轉番有方案 call SetCashLoanSolution --------------------------------

			 IF (SELECT COUNT(1)
				FROM #sCashLoanContact sccc
				WHERE sccc.HaveSolution = 'Y'
				AND @sOldHaveSolution = 'N'
				) > 0 
			BEGIN
				SET @sJson = ''
				SELECT @sJson =
					( SELECT cls.RowID,
                             cls.RefNo,
                             cls.CrtTimestamp,
                             cls.StartDate,
                             cls.EndDate,
                             cls.Solution,
                             cls.Postpone,
                             cls.SolutionExpDate,
                             cls.SolutionStatus,
                             cls.TargetRtnAmt,
                             cls.TargetPenaltyRtnAmt,
                             cls.OverdueAmt,
                             cls.RealRtnAmt,
                             cls.RealPenaltyRtnAmt,
                             'T' AS RecStatus,
                             cls.ReturnType,
                             cls.TotalRtnAmt,
                             cls.CurrPeriod,
                             cls.TotalPeriod,
							 @sUpdBy AS UpdBy,
							 @sUpdDt AS UpdDT,
							 'U' AS RecordState
							 FROM dbo.CashLoanSolution AS cls
							 WHERE cls.RowID = @sOldSolutionRID
						  FOR JSON PATH, INCLUDE_NULL_VALUES)

				IF ISNULL(@sJson , '') <> '' 
				BEGIN
					EXEC spa.SetCashLoanSolution	@pBaseJson = @pBaseJson,             -- nvarchar(max)
													@pJson = @sJson,                 -- nvarchar(max)
													@pMainCompNo = @pMainCompNo,             -- int
													@pIsReturnRID = 'N',           -- char(1)
													@pErrCode = @pErrCode OUTPUT, -- int
													@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
					IF @pErrCode > 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;	
				END

			END

			 --------------------------------------


			 
			--1.4 CashLoanContactDtl------------------------------------------------------------------------------------------------------------

			INSERT INTO #sCashLoanContactDtl (
				RowID ,
			    ContactRID ,
			    RecType ,
			    RecDate ,
			    RecStartDate ,
			    RecRemark ,
			    UpdBy ,
			    RecordState 
			)
			SELECT 
				0,
                @sNewRowID,
                'ASSET',
                @sNow,
                AssetDate,
                AssetRemark,
                @sUpdBy,
                'I'  AS RecordState
			FROM @vDataSet_SetCashLoanContact
			WHERE AssetDate <> '0001-01-01' 
			
			INSERT INTO #sCashLoanContactDtl  ( 
				RowID ,
				ContactRID ,
				RecType ,
				RecDate ,
				RecStartDate ,
				RecRemark ,
				UpdBy ,
				RecordState 
			)
			SELECT 
				0,
                @sNewRowID,
                'RESPONSE',
                @sNow,
                ContactDate,
                Response,
                @sUpdBy,
                'I'  AS RecordState
			FROM @vDataSet_SetCashLoanContact
	
			SET @sJson = ''
			SELECT @sJson =
			( SELECT RowID ,
                     ContactRID ,
                     RecType ,
                     RecDate ,
                     RecStartDate ,
                     RecRemark ,
                     UpdBy ,
					 @sNow AS UpdDT,
                     RecordState FROM #sCashLoanContactDtl
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				
				
			EXEC spa.SetCashLoanContactDtl @pBaseJson = @pBaseJson ,             -- nvarchar(max)
			                                    @pJson = @sJson ,                 -- nvarchar(max)
			                                    @pMainCompNo = @pMainCompNo ,             -- int
			                                    @pIsReturnRID = 'N' ,           -- char(1)
			                                    @pErrCode = @pErrCode OUTPUT , -- int
			                                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
			
			
			--1.5 SetCashLoanContactRecord----------------------------------------------------------------------------------------------------------------------------------------------
			--update ContactRID
			 UPDATE @vDataSet_SetCashLoanContactRecord 
			 SET ContactRID = @sNewRowID WHERE @sEditCashLoanContact = 'Y'
	
			SET @sJson = ''
			SELECT @sJson =
			( SELECT RowID ,
                     ContactRID ,
                     Extension ,
                     ExtensionName ,
                     Src ,
                     Dst ,
                     StartTime ,
                     Answer ,
                     EndTime ,
                     Duration ,
                     Billsec ,
                     Disposition ,
                     RecordFile ,
                     Direct ,
					 RecStatus,
					 @sUpdBy AS UpdBy,
					 @sUpdDt AS UpdDT,
                     RecordState FROM @vDataSet_SetCashLoanContactRecord
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				  
			EXEC spa.SetCashLoanContactRecord @pBaseJson = @pBaseJson ,             -- nvarchar(max)
			                                       @pJson = @sJson ,                 -- nvarchar(max)
			                                       @pMainCompNo = @pMainCompNo ,             -- int
			                                       @pIsReturnRID = 'N' ,           -- char(1)
			                                       @pErrCode = @pErrCode OUTPUT , -- int
			                                       @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

			--當只update recordJson, 要update 返CashLoanContact 既updBy, upddDt
			IF @sEditCashLoanContact = 'N' BEGIN
			INSERT INTO #sCashLoanContact ( RowID ,
									 RefNo,
                                     ContactType ,
                                     ContactDate ,
                                     Remark ,
                                     NextFollowDate ,
                                     RecStatus ,
                                     UpdBy ,
                                     UpdDT ,
                                     AppointmentStatus ,
                                     AppointmentContactDate ,
                                     AppointmentDate ,
                                     AppointmentCount ,
                                     ResponseStatus ,
                                     CannotContactDate ,
                                     IsNotice ,
									 SolutionRID, -- added on 02/03/2020
									 HaveSolution, -- added on 18/03/2020
									 PresidentAppointment,
                                     RecordState )
            SELECT ccc.RowID ,
                   ccc.RefNo,
                   ccc.ContactType ,
                   ccc.ContactDate ,
                   ccc.Remark ,
                   ccc.NextFollowDate ,
                   ccc.RecStatus ,
                   @sUpdBy AS UpdBy ,
                   @sNow AS UpdDT ,
                   ccc.AppointmentStatus ,
                   ccc.AppointmentContactDate ,
                   ccc.AppointmentDate ,
                   ccc.AppointmentCount ,
                   ccc.ResponseStatus ,
                   ccc.CannotContactDate ,
                   ccc.IsNotice ,
				   ccc.SolutionRID, -- added on 02/03/2020
				   ccc.HaveSolution, -- added on 18/03/2020
				   ccc.PresidentAppointment,
                   'U' AS RecordState
            FROM   dbo.CashLoanContact ccc
			INNER JOIN @vDataSet_SetCashLoanContactRecord vdssccr
			ON ccc.RowID = vdssccr.ContactRID;

		SET @sJson = ''
		SELECT @sJson =
		( SELECT RowID ,
                 RefNo,
                 CrtTimestamp ,
                 ContactType ,
                 ContactDate ,
                 
                 Remark ,
                 NextFollowDate ,
                 RecStatus ,
                 UpdBy ,
                 UpdDT ,
                 AppointmentStatus ,
                 AppointmentContactDate ,
                 AppointmentDate ,
                 AppointmentCount ,
                 
                 ResponseStatus ,
                 CannotContactDate ,
                 IsNotice ,
                 
				 SolutionRID, -- added on 02/03/2020
				 HaveSolution, -- added on 18/03/2020
				 PresidentAppointment,
                 RecordState FROM #sCashLoanContact
			FOR JSON PATH, INCLUDE_NULL_VALUES)
			
 
				SELECT @sRowID = RowID,
				@sRefNo = RefNo,
				@sNewRowID = RowID FROM #sCashLoanContact

                INSERT INTO #sContactRowID ( RowID )
				EXEC spa.SetCashLoanContact @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                                    @pJson = @sJson ,                 -- nvarchar(max)
				                                    @pMainCompNo = @pMainCompNo ,             -- int
				                                    @pIsReturnRID = 'Y' ,           -- char(1)
				                                    @pErrCode = @pErrCode OUTPUT , -- int
				                                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
			END



		SET @sLatestContactRID = 0
		;WITH cteContactRIDList AS (		
			SELECT	
			 ROW_NUMBER() OVER (PARTITION BY RefNo ORDER BY CrtTimestamp DESC ) AS RowNum,
			 RowID ,
			CrtTimestamp FROM dbo.CashLoanContact 
			WHERE RefNo = @sRefNo
		)
		
		SELECT @sLatestContactRID = ISNULL(RowID, 0) FROM cteContactRIDList WHERE RowNum = 1 

		IF @sRowID != 0 BEGIN
			IF (@sLatestContactRID != @sNewRowID AND @sLatestContactRID != 0) BEGIN
				SET @pErrCode = 4;
				SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
				RAISERROR(@pErrMsg, 15, 1);
			END
		END
		ELSE
		BEGIN
			IF (SELECT COUNT(1) FROM dbo.CashLoanContact WHERE RefNo = @sRefNo AND RecStatus = 'A') > 1 BEGIN
				SET @pErrCode = 5;
				SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
				RAISERROR(@pErrMsg, 16, 1);
			END
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			IF @sEditCashLoanContact = 'Y' BEGIN
			SELECT
        		@sNewRowID AS RowID
			END
			ELSE 
			SELECT TOP 1 ContactRID AS RowID FROM @vDataSet_SetCashLoanContactRecord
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
		PRINT @pErrMsg
		--PRINT @pErrCode
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
	IF OBJECT_ID('tempdb..#sContactRowID') IS NOT NULL
        DROP TABLE #sContactRowID;
		 
	IF OBJECT_ID('tempdb..#sSolutionRowID2') IS NOT NULL
        DROP TABLE #sSolutionRowID2;
	
	IF OBJECT_ID('tempdb..#sCashLoanContactDtl') IS NOT NULL
        DROP TABLE #sCashLoanContactDtl;

	IF OBJECT_ID('tempdb..#sCashLoanContact') IS NOT NULL
        DROP TABLE #sCashLoanContact;

END
GO
