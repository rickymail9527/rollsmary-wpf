SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCreditControlContact]
/*
	Description:
	************
	版面 : 個人資料 - 聯絡紀錄更新 (打電話後popup)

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
EXEC spa.SetProcessCreditControlContact @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                -- nvarchar(max)
                                        @pJson = N'{   
										"RowID":"0",
										"AgentCodeIn": "2500030538",
										"CompNo": "80",
										"CageCodeIn": "800000001",  
										"ContactType": "PHONE",
										"ContactDate": "2019-09-12",
										"Response": "Response2",
										"Solution": "Solution2",
										"Remark": "Remark2",
										"CannotContactDate": "2019-09-12",
										"AppointmentContactDate": "2019-08-31",
										"SolutionStatus": "SUCCESS",
										"AppointmentCount": "2",
										"NextFollowDate": "2019-08-31",       
										"IsNotice" : "Y",
										"AppointmentStatus" :"SUCCESS",
										"AppointmentDate": "2019-10-30",
										"SolutionExpDate": "2019-10-31",              
										"ResponseStatus": "SHUTDOWN",
										"AssetDate": "2019-08-30",
										"AssetRemark": "RemarkRemark114",
										"LabelCode": "DISCONNECT,SOLUTION,HASPLAN,LATE",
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
    									"compNo":95,
    									"cageCodeIn":"9500000001",
    									"agentCodeIn":"2500030538",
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
	1.2 SetProcessCreditControlSolution
	1.3 SetCreditControl
	1.4 SetCreditControlContact
	1.45 handle 冇轉番有方案 call SetCreditControlSolution
	1.5 SetCreditControlContactDtl
	1.6 SetCreditControlContactLabel
	1.7 SetCreditControlContactRecord
	1.8 SetSMSQueProcs
	1.9 SUNERP.util.SetAgentLabel_CreditControl
	1.10 SetAgentExt
	*/
	--DECLARE
	--@pBaseJson		NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	--@pJson			NVARCHAR(MAX) = N'{   
	--									"RowID":"95000000010013",
	--									"AgentCodeIn": "2500030538",
	--									"CompNo": "95",
	--									"CageCodeIn": "950000001",  
	--									"ContactType": "PHONE",
	--									"ContactDate": "2019-09-12",
	--									"Response": "Response2",
	--									"Solution": "Solution2",
	--									"Remark": "Remark2",
	--									"CannotContactDate": "2019-09-12",
	--									"AppointmentContactDate": "2019-08-31",
	--									"SolutionStatus": "SUCCESS",
	--									"AppointmentCount": "2",
	--									"NextFollowDate": "2019-08-31",       
	--									"IsNotice" : "Y",
	--									"AppointmentStatus" :"SUCCESS",
	--									"AppointmentDate": "2019-10-30",
	--									"SolutionExpDate": "2019-10-31",              
	--									"ResponseStatus": "SHUTDOWN",
	--									"AssetDate": "2019-08-30",
	--									"AssetRemark": "RemarkRemark114",
	--									"LabelCode": "DISCONNECT,SOLUTION,HASPLAN,LATE",
	--									"HaveSolution":"Y",
	--									"PresidentAppointment":"N"
	--									}',                    -- nvarchar(max),
	--@pRecordJson    NVARCHAR(MAX) = N'{}',
	----@pSolutionJson  NVARCHAR(MAX)  = N'{}',
	--@pSolutionJson    NVARCHAR(MAX) = N'{"RowID": 95000000010018,
	--									"CompNo":95,
	--									"CageCodeIn":"9500000001",
	--									"AgentCodeIn":"2500030538",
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
	@sNewRowID				BIGINT = 0, --the rowid after inserting the CreditControlContact
	@sNewSolutionRowID      BIGINT = 0,
	@sNextFollowDate		DATETIME2,
	@sOriginalNextFollowDate DATETIME2 = NULL,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken			VARCHAR(64), -- added on 28/08/2019
	@sSolutionInsertCount	INT = 0,
	@sSolutionEditCount		INT = 0

	
	DECLARE 
		@sAgentCodeIn				VARCHAR(14) , 
		@sNow						DATETIME2(7) = dbo.fnUTC8Now(), 
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sIsNotice					CHAR(1), --提示
		@sUpdBy						BIGINT = @pUpdBy,
		@sJson						NVARCHAR(MAX),
		@sLatestContactRID			BIGINT,
		@sOldSolutionRID			BIGINT = 0,
		@sRefNo						VARCHAR(8000),
		@sIOUOutstanding			NUMERIC(18, 4),
		@sIOUOutstandingF			NUMERIC(18, 4),
		@sIOUOutstandingY			NUMERIC(18, 4),
		@sOverdue					NUMERIC(18, 4),
		@sDayPassed					INT,
		@sHaveBlackList				CHAR(1) = 'N',
		@sEditCreditControlContact	CHAR(1) = 'Y', -- 是否有update CreditControlContact,
		@sXML_SMSQue				XML = NULL,
		@sJsonSMSQueRequest			NVARCHAR(4000);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCreditControlContact TABLE(
		RowID					BIGINT ,
		AgentCodeIn				VARCHAR(14),
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		ContactType				varchar(10)	,--聯絡方式
		ContactDate				DATE, --聯絡日期
		Response				nvarchar(1000), --回應
		Solution				nvarchar(1000), --方案
		Remark					nvarchar(1000), --傭註
		CannotContactDate		DATE, --開始聯絡不上
		AppointmentContactDate	DATE, --開始通知約見
		SolutionStatus			VARCHAR(15), --方案達標情況
		AppointmentCount		INT, --約見次數
		NextFollowDate			DATE, --下次跟進日期
		IsNotice				char(1), --提示
		AppointmentStatus		VARCHAR(10), --約見狀態
		AppointmentDate			DATE, --約見日期
		SolutionExpDate			DATE, --方案到期日 
		ResponseStatus			VARCHAR(30), --接聽狀態
		--LitigateDate			DATE, --訴訟日期
		AssetDate				DATE, --資產日期
		--LitigateRemark			nvarchar(2000), --訴訟情況
		AssetRemark				nvarchar(2000), --資產情況
		LabelCode				varchar(1000), --標籤
		HaveSolution			CHAR(1), -- added on 18/03/2020
		PresidentAppointment	CHAR(1) --總裁約見

	);

	DECLARE @vDataSet_SetCreditControlContactRecord Table(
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

	-- added on 02/03/2020
	DECLARE @vDataSet_SetCreditControlSolution TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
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

	CREATE TABLE #sCreditControlLabel (
		ContactRID		BIGINT,
		LabelCode		VARCHAR(20) ,
		LabelTotalCount INT ,
		ContinuousCount INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #sTmpCreditControlLabelList (
		ContactRID		BIGINT,
		LabelCode		VARCHAR(20) ,
		LabelTotalCount INT ,
		ContinuousCount INT,
		AgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sContactRowID (
		RowID BIGINT
	)

	CREATE TABLE #sSolutionRowID2 (
		RowID BIGINT
	)

	CREATE TABLE #sLabelList (
		LabelCode varchar(20)
	)

	CREATE TABLE #sCreditControlContactDtl (
		RowID			BIGINT,
		ContactRID		BIGINT, 
		RecType			VARCHAR(20), 
		RecDate			DATE, 
		RecStartDate	DATE,
		RecRemark		NVARCHAR(2000), 
		UpdBy			BIGINT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #sCreditControlContact (
		RowID  bigint,
		CompNo  int,
		CageCodeIn  varchar(14),
		CrtTimestamp  datetime2(7),
		AgentCodeIn  varchar(14),
		ContactType  varchar(10),
		ContactDate  date,
		Response  nvarchar(1000),
		Solution  nvarchar(1000),
		Remark  nvarchar(1000),
		NextFollowDate  date,
		RecStatus  char(1),
		UpdBy  bigint,
		UpdDT  datetime2(7),
		AppointmentStatus  varchar(10),
		AppointmentContactDate  date,
		AppointmentDate  date,
		AppointmentCount  int,
		SolutionExpDate  date,
		SolutionStatus  varchar(15),
		ResponseStatus  varchar(30),
		CannotContactDate  date,
		IsNotice  char(1),
		IOUOutstanding  numeric(18, 4),
		IOUOverdue  numeric(18, 4),
		Penalty  numeric(18, 4),
		IOUOutstandingF  numeric(18, 4),
		IOUOutstandingY  numeric(18, 4)	,
		DayPassed		 INT,
		SolutionRID		 BIGINT, -- added on 02/03/2020
		HaveSolution	 CHAR(1), -- added on 18/03/2020
		PresidentAppointment CHAR(1),
		RecordState		 VARCHAR(1)	
	)

	CREATE TABLE #sTmpCreditControlContact (
		RowID			BIGINT, 
		AgentCodeIn		VARCHAR(14),
		CrtTimestamp	DATETIME2(7)
	)
	 
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);   
                    
    CREATE TABLE #sIOURefNo (
        wRefNo 				VARCHAR(50),
        wOutstanding		NUMERIC(18, 4),
		wIOUOutstandingF	NUMERIC(18, 4),
		wIOUOutstandingY	NUMERIC(18, 4),
        wOverdue			NUMERIC(18, 4)
    )
    
	CREATE TABLE #sAgentList (
		AgentCodeIn			VARCHAR(14)
	)
	
	----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------       
	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM RollsMary.dbo.mCompanyLineGrp clg 
	WHERE (wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter IN (1,-2)) GROUP BY wLineGrp

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	DELETE FROM #sExcludeLineGrp WHERE wLineGrp In ('Q', 'R')
    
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
	
	INSERT INTO @vDataSet_SetCreditControlContact 
	( RowID ,
	  AgentCodeIn ,
	  CompNo,
	  CageCodeIn,
	  ContactType ,
	  ContactDate ,
	  Response ,
	  Solution ,
	  Remark ,
	  CannotContactDate ,
	  AppointmentContactDate ,
	  SolutionStatus ,
	  AppointmentCount ,
	  NextFollowDate ,
	  IsNotice ,
	  AppointmentStatus ,
	  AppointmentDate ,
	  SolutionExpDate ,
	  ResponseStatus ,
	  --LitigateDate ,
	  AssetDate ,
	  --LitigateRemark ,
	  AssetRemark ,
	  LabelCode,
	  HaveSolution ,-- added on 18/03/2020
	  PresidentAppointment
	)
	SELECT
	  RowID ,
	  AgentCodeIn ,
	  CompNo,
	  CageCodeIn,
	  ContactType ,
	  ContactDate ,
	  Response ,
	  Solution ,
	  Remark ,
	  CannotContactDate ,
	  AppointmentContactDate ,
	  SolutionStatus ,
	  AppointmentCount ,
	  NextFollowDate ,
	  IsNotice ,
	  AppointmentStatus ,
	  AppointmentDate ,
	  SolutionExpDate ,
	  ResponseStatus ,
	  --LitigateDate ,
	  AssetDate ,
	  --LitigateRemark ,
	  AssetRemark ,
	  LabelCode,
	  HaveSolution ,-- added on 18/03/2020
	  PresidentAppointment
	FROM OPENJSON(@pJson) WITH (
		RowID                   BIGINT  '$.RowID',
		AgentCodeIn             VARCHAR(14) '$.AgentCodeIn',
		CompNo					INT '$.CompNo',
		CageCodeIn				VARCHAR(14) '$.CageCodeIn',
		ContactType             varchar(10)      '$.ContactType',
		ContactDate             DATE '$.ContactDate', 
		Response                nvarchar(1000) '$.Response', 
		Solution                nvarchar(1000) '$.Solution', 
		Remark                  nvarchar(1000) '$.Remark', 
		CannotContactDate       DATE '$.CannotContactDate', 
		AppointmentContactDate  DATE '$.AppointmentContactDate', 
		SolutionStatus			VARCHAR(15) '$.SolutionStatus', 
		AppointmentCount        INT '$.AppointmentCount', 
		NextFollowDate			DATE '$.NextFollowDate', 
		IsNotice                char(1) '$.IsNotice', 
		AppointmentStatus		VARCHAR(10) '$.AppointmentStatus', 
		AppointmentDate			DATE '$.AppointmentDate',
		SolutionExpDate			DATE '$.SolutionExpDate',
		ResponseStatus			VARCHAR(30) '$.ResponseStatus', 
		--LitigateDate			DATE '$.LitigateDate',
		AssetDate               DATE '$.AssetDate',
		--LitigateRemark			NVARCHAR(2000) '$.LitigateRemark',
		AssetRemark             nvarchar(2000) '$.AssetRemark',
		LabelCode               VARCHAR(1000) '$.LabelCode',
		HaveSolution            CHAR(1) '$.HaveSolution' ,
		PresidentAppointment	CHAR(1) '$.PresidentAppointment' 
	)
	
	INSERT INTO @vDataSet_SetCreditControlContactRecord ( RowID ,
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
	                                                      RecordState )
	SELECT      RowID,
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
			RowID	BIGINT '$.RowID',
			ContactRID	BIGINT '$.ContactRID',
			Extension	varchar(20) '$.Extension',
			ExtensionName	varchar(20) '$.ExtensionName',
			Src	varchar(20) '$.Src',
			Dst	varchar(20) '$.Dst',
			StartTime	datetime2(7) '$.StartTime',
			Answer	datetime2(7) '$.Answer',
			EndTime	datetime2(7) '$.EndTime',
			Duration	int '$.Duration',
			Billsec	int '$.Billsec',
			Disposition	varchar(20) '$.Disposition',
			RecordFile	varchar(1000) '$.RecordFile',
			Direct varchar(20) '$.Direct',
			RecStatus char(1) '$.RecStatus',
			RecordState VARCHAR(1)  '$.RecordState'
	)

	INSERT INTO @vDataSet_SetCreditControlSolution
	(
	    RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		StartDate, -- added on 18/03/2020
		EndDate, -- added on 18/03/2020
	    Solution,
		Postpone, -- added on 18/03/2020
	    SolutionExpDate,
	    SolutionStatus,
		TargetRtnAmt, -- added on 18/03/2020
		TargetPenaltyRtnAmt, -- added on 18/03/2020
		OverdueAmt, -- added on 18/03/2020
		RealRtnAmt, -- added on 18/03/2020
		RealPenaltyRtnAmt,
		-- OP# 38519  分期方案管理
		ReturnType, -- added on 15/05/2020
		TotalRtnAmt,  -- added on 15/05/2020
		CurrPeriod, -- added on 15/05/2020
		TotalPeriod -- added on 15/05/2020
		--
	)
	SELECT 
		RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		StartDate, -- added on 18/03/2020
		EndDate, -- added on 18/03/2020
		Solution,
		Postpone, -- added on 18/03/2020
		SolutionExpDate,
		SolutionStatus,
		TargetRtnAmt, -- added on 18/03/2020
		TargetPenaltyRtnAmt, -- added on 18/03/2020
		OverdueAmt, -- added on 18/03/2020
		RealRtnAmt, -- added on 18/03/2020
		RealPenaltyRtnAmt,
		ReturnType, -- added on 15/05/2020
		TotalRtnAmt,  -- added on 15/05/2020
		CurrPeriod, -- added on 15/05/2020
		TotalPeriod -- added on 15/05/2020
	FROM OPENJSON(@pSolutionJson) WITH (
		RowID					BIGINT			'$.RowID',
		CompNo					INT				'$.CompNo',
		CageCodeIn				VARCHAR(14)		'$.CageCodeIn',
		AgentCodeIn             VARCHAR(14)		'$.AgentCodeIn',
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


	
	SELECT @sEditCreditControlContact = CASE WHEN COUNT(1) = 0 THEN 'N' ELSE 'Y' END FROM @vDataSet_SetCreditControlContact
	SELECT @sSolutionInsertCount = COUNT(1)
	FROM @vDataSet_SetCreditControlSolution
	WHERE RowID = 0
	SELECT @sSolutionEditCount = COUNT(1)
	FROM @vDataSet_SetCreditControlSolution
	WHERE RowID != 0


	IF @sEditCreditControlContact = 'Y' BEGIN 
		SELECT TOP 1 
			@sAgentCodeIn = AgentCodeIn, 
			@sRowID = RowID,
			@sIsNotice = IsNotice,
			@sCompNo = CompNo,
			@sCageCodeIn = CageCodeIn,
			@sNextFollowDate = NextFollowDate
		FROM @vDataSet_SetCreditControlContact

		SELECT 
		@sOldSolutionRID = ISNULL(ccc.SolutionRID, 0),
		@sOriginalNextFollowDate = ccc.NextFollowDate
		FROM dbo.CreditControlContact ccc 
		WHERE ccc.AgentCodeIn = @sAgentCodeIn AND ccc.RecStatus = 'A'

		INSERT INTO #sTmpCreditControlContact ( RowID ,
	                                        AgentCodeIn ,
	                                        CrtTimestamp )
		SELECT	
			RowID ,
			AgentCodeIn ,
			CrtTimestamp 
		FROM dbo.CreditControlContact 
		WHERE AgentCodeIn = @sAgentCodeIn

		--IOU相關用既CurrList
		INSERT INTO #sCurrRate_IOU
		(
			CurrCode,
			ToCurrCode,
			FxRate,
			RateType
		)	
		SELECT 
			wToCurr AS wCurrCode,
			wCurr AS wToCurrCode,
			1/ISNULL(wFxRate,1) AS wFxRate,
			'D' AS wRateType
		FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())     

	END

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		--1.1 Checking 
		SELECT @sLatestContactRID = RowID FROM dbo.CreditControlContact WHERE RecStatus = 'A' AND AgentCodeIn = @sAgentCodeIn
		IF @sEditCreditControlContact = 'Y' BEGIN
			IF @sRowID != 0 BEGIN				
				IF (@sLatestContactRID != @sRowID ) BEGIN
					SET @pErrCode = 1;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
			END
		END
		ELSE BEGIN -- 只有recordJson需update, 而所更改的contactRID已非最latest / Missing ContactRID
			IF (SELECT COUNT (*) FROM @vDataSet_SetCreditControlContactRecord ) > 0  BEGIN
				IF (SELECT TOP 1 ISNULL(ContactRID, 0) FROM @vDataSet_SetCreditControlContactRecord) = 0 BEGIN
					SET @pErrCode = 2;
					SET @pErrMsg = N'Missing ContactRID';
					RAISERROR(@pErrMsg, 11, 1);
				END

				IF (SELECT COUNT(1) FROM dbo.CreditControlContact ccc
				INNER JOIN @vDataSet_SetCreditControlContactRecord vdsccr 
				ON ccc.RowID = vdsccr.ContactRID
				WHERE ccc.RecStatus = 'A' ) = 0 BEGIN
					SET @pErrCode = 3;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
			END
		END

		-- new error checking 
		IF @sSolutionEditCount > 0  BEGIN
			IF (SELECT COUNT(1) FROM dbo.CreditControlSolution ccs
				INNER JOIN @vDataSet_SetCreditControlSolution vdsccs
				ON ccs.RowID = vdsccs.RowID
				WHERE ccs.RecStatus = 'A' ) = 0 BEGIN
					SET @pErrCode = 6;
					SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
					RAISERROR(@pErrMsg, 11, 1);
				END
		END

		
		IF (@sEditCreditControlContact = 'N' AND @sSolutionInsertCount > 0) 
		BEGIN
			SET @pErrCode = 7;
			SET @pErrMsg = N'不能沒有聯絡記錄下新增方案';
			RAISERROR(@pErrMsg, 11, 1);
		END

		
		IF (@sSolutionEditCount > 0 AND @pIsEditSolution = 'N')  BEGIN
			IF (SELECT 
				COUNT(1) 
				FROM dbo.CreditControlSolution ccs
				INNER JOIN @vDataSet_SetCreditControlSolution vdsccs
				ON ccs.RowID = vdsccs.RowID
				WHERE 
					vdsccs.RowID <> 0
					AND 
					(	
						vdsccs.StartDate <> ccs.StartDate
						OR
						vdsccs.EndDate <> ccs.EndDate
						OR
						vdsccs.TargetRtnAmt <> ccs.TargetRtnAmt
						OR
						vdsccs.TargetPenaltyRtnAmt <> ccs.TargetPenaltyRtnAmt
						OR
						vdsccs.OverdueAmt <> ccs.OverdueAmt
						OR
						vdsccs.RealRtnAmt <> ccs.RealRtnAmt
						OR
						vdsccs.RealPenaltyRtnAmt <> ccs.RealPenaltyRtnAmt
						OR
						vdsccs.ReturnType <> ccs.ReturnType -- added on 15/05/2020
						OR
						vdsccs.TotalRtnAmt  <> ccs.TotalRtnAmt -- added on 15/05/2020
						OR
						vdsccs.CurrPeriod <> ccs.CurrPeriod -- added on 15/05/2020
						OR
						vdsccs.TotalPeriod <> ccs.TotalPeriod -- added on 15/05/2020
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



		--1.2 SetProcessCreditControlSolution -----------------------------------------------------------------------------------------  
	
		IF 
			(	SELECT COUNT(1) 
				FROM  @vDataSet_SetCreditControlSolution sccs
				
			) > 0 
		
			
		BEGIN	
		DECLARE @pNewRowID BIGINT = 0
		EXEC spa.SetProcessCreditControlSolution @pBaseJson = @pBaseJson,                -- nvarchar(max)
		                                         @pJson = @pSolutionJson,
		                                         @pPage = 'CONTACT',                     -- varchar(20)
		                                         @pMainCompNo = @pMainCompNo,                -- int
		                                         @pIsReturnRID = 'Y',              -- char(1)
		                                         @pIsEditSolution = @pIsEditSolution,           -- char(1)
		                                         @pUpdBy = @pUpdBy,                     -- bigint
		                                         @pUpdDT = @pUpdDT, -- datetime2(7)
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
	
		--1.3 SetCreditControl -----------------------------------------------------------------------------------------  
		IF @sEditCreditControlContact = 'Y' BEGIN
		--check if the AgentCodeIn exist in CreditControl table, if not, insert it
			IF (SELECT COUNT(AgentCodeIn) FROM dbo.CreditControl WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A') < 1 BEGIN
				SET @sJson = ''
					SELECT @sJson =
					( SELECT  
						@sAgentCodeIn AS AgentCodeIn,
						'A' AS RecStatus, 
						@sUpdBy AS CrtBy,
						'' AS Remark,
						'' AS Summary, -- added on 27/02/2020
						@sUpdBy AS UpdBy,
						@sNow AS UpdDT,
						'I' AS RecordState		 
						FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER )

				EXEC spa.SetCreditControl @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                          @pJson = @sJson ,                 -- nvarchar(max)
				                          @pMainCompNo = @pMainCompNo ,             -- int
				                          @pIsReturnRID = 'N' ,           -- char(1)
				                          @pErrCode = @pErrCode OUTPUT , -- int
				                          @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);
				END;	
			END

		--1.4 SetCreditControlContact------------------------------------------------------------------------------------------------------------

	
				INSERT INTO #sCreditControlContact ( RowID ,
		                                        CompNo ,
		                                        CageCodeIn ,
		                                        AgentCodeIn ,
		                                        ContactType ,
		                                        ContactDate ,
		                                        Response ,
		                                        Solution ,
		                                        Remark ,
		                                        NextFollowDate ,
		                                        RecStatus ,
		                                        UpdBy ,
		                                        UpdDT ,
		                                        AppointmentStatus ,
		                                        AppointmentContactDate ,
		                                        AppointmentDate ,
		                                        AppointmentCount ,
		                                        SolutionExpDate ,
		                                        SolutionStatus ,
		                                        ResponseStatus ,
		                                        CannotContactDate ,
		                                        IsNotice ,
		                                        IOUOutstanding ,
		                                        IOUOverdue ,
		                                        Penalty ,
		                                        IOUOutstandingF ,
		                                        IOUOutstandingY , 
												DayPassed,
												SolutionRID, -- added on 02/03/2020
												HaveSolution, -- added on 18/03/2020
												PresidentAppointment,
												RecordState)
			SELECT 0 ,                
                   vdssccc.CompNo ,
                   vdssccc.CageCodeIn ,
				   vdssccc.AgentCodeIn ,
                   vdssccc.ContactType ,
                   vdssccc.ContactDate ,
                   vdssccc.Response ,
                   vdssccc.Solution ,
                   vdssccc.Remark ,
				   vdssccc.NextFollowDate ,
				   'A',
				   @sUpdBy ,
                   @sNow ,
                   vdssccc.AppointmentStatus ,
				   vdssccc.AppointmentContactDate ,
				   vdssccc.AppointmentDate ,
				   vdssccc.AppointmentCount ,
				   vdssccc.SolutionExpDate ,
				   ISNULL(ccs.SolutionStatus, vdssccc.SolutionStatus) ,
				   vdssccc.ResponseStatus ,
				   vdssccc.CannotContactDate ,
				   vdssccc.IsNotice ,
				   0 ,
				   0 ,
				   0 ,
				   0 ,
				   0 ,
				   0 , 
				   CASE WHEN @sSolutionInsertCount > 0 THEN @sNewSolutionRowID ELSE @sOldSolutionRID END AS SolutionRID, -- added on 02/03/2020
				   vdssccc.HaveSolution, -- added on 18/03/2020
				   vdssccc.PresidentAppointment,
                   'I' 
				   FROM @vDataSet_SetCreditControlContact vdssccc
				   LEFT JOIN dbo.CreditControlSolution ccs ON 
				   ccs.RowID = CASE WHEN @sSolutionInsertCount > 0 THEN @sNewSolutionRowID ELSE @sOldSolutionRID END

			INSERT INTO #sCreditControlContact ( 
			RowID ,
			CompNo ,
			CageCodeIn ,
			CrtTimestamp ,
			AgentCodeIn ,
			ContactType ,
			ContactDate ,
			Response ,
			Solution ,
			Remark ,
			NextFollowDate ,
			RecStatus ,
			UpdBy ,
			UpdDT ,
			AppointmentStatus ,
			AppointmentContactDate ,
			AppointmentDate ,
			AppointmentCount ,
			SolutionExpDate ,
			SolutionStatus ,
			ResponseStatus ,
			CannotContactDate ,
			IsNotice ,
			IOUOutstanding ,
			IOUOverdue ,
			Penalty ,
			IOUOutstandingF ,
			IOUOutstandingY ,
			DayPassed ,
			SolutionRID, -- added on 02/03/2020
			HaveSolution, -- added on 18/03/2020
			PresidentAppointment,
			RecordState 
			)
			SELECT ccc.RowID ,
                ccc.CompNo ,
                ccc.CageCodeIn ,
                ccc.CrtTimestamp ,
                ccc.AgentCodeIn ,
                ccc.ContactType ,
                ccc.ContactDate ,
                ccc.Response ,
                ccc.Solution ,
                ccc.Remark ,
                ccc.NextFollowDate ,
                'T' ,
                @sUpdBy ,
                @sNow ,
                ccc.AppointmentStatus ,
                ccc.AppointmentContactDate ,
                ccc.AppointmentDate ,
                ccc.AppointmentCount ,
                ccc.SolutionExpDate ,
                ccc.SolutionStatus ,
                ccc.ResponseStatus ,
                ccc.CannotContactDate ,
                ccc.IsNotice ,
                ccc.IOUOutstanding ,
                ccc.IOUOverdue ,
                ccc.Penalty ,
                ccc.IOUOutstandingF ,
                ccc.IOUOutstandingY, 
				ccc.DayPassed,
				ccc.SolutionRID, -- added on 02/03/2020
				ccc.HaveSolution, -- added on 18/03/2020
				ccc.PresidentAppointment,
				'D' FROM dbo.CreditControlContact ccc
				INNER JOIN @vDataSet_SetCreditControlContact  vdscc ON ccc.AgentCodeIn = vdscc.AgentCodeIn
				WHERE ccc.RecStatus = 'A'
		
					  
				--HaveSolution 由有轉冇, SolutionStatus = FOLLOWUP -->不能轉
				--HaveSolution 由冇轉有, SolutionStatus 不用睇
				DECLARE @sToday DATE = dbo.fnUTC8Now()
				DECLARE @sOldHaveSolution CHAR(1) = 'N'
				SELECT @sOldHaveSolution = HaveSolution
				FROM dbo.CreditControlContact
				WHERE RowID = @sLatestContactRID
				--case 1 經由@vDataSet_SetCreditControlSolution 改埋postpone/endDate, 以致solutionStatus有可能改至跟進中
				IF (SELECT COUNT(1)
				FROM @vDataSet_SetCreditControlSolution vdssccs
				INNER JOIN #sCreditControlContact sccc
				ON vdssccs.AgentCodeIn = sccc.AgentCodeIn
				WHERE vdssccs.RowID != 0 AND sccc.HaveSolution = 'N'
				AND @sOldHaveSolution = 'Y'
				AND DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), vdssccs.EndDate) < @sToday --跟進中
				) > 0 
				BEGIN
					SET @pErrCode = 9;
					SET @pErrMsg = N'方案正跟進中, 不能更改有方案至沒有方案';
					RAISERROR(@pErrMsg, 11, 1);
				END

				--case 2 純粹改#sCreditControlContact 的haveSolution
				IF (SELECT COUNT(1)
				FROM #sCreditControlContact sccc
				WHERE sccc.HaveSolution = 'N'
				AND @sOldHaveSolution = 'Y'
				AND sccc.SolutionStatus = 'FOLLOWUP'
				) > 0 
				BEGIN
					SET @pErrCode = 10;
					SET @pErrMsg = N'方案正跟進中, 不能更改有方案至沒有方案';
					RAISERROR(@pErrMsg, 11, 1);
				END

		--update IOUOutstanding, IOUOverdue, Penalty, IOUOutstandingF, IOUOutstandingY

		-- add linegrp checking

					INSERT #sIOURefNo ( wRefNo ,
				                    wOutstanding ,
				                    wIOUOutstandingF ,
				                    wIOUOutstandingY ,
				                    wOverdue )
				SELECT
					miou.wRefNo,
					wOutstanding = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1),
					wIOUOutstandingF = CASE WHEN miou.wMType = 'F' THEN (miou.wAmount - miou.wTotSetAmt) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1) ELSE 0 END,
					wIOUOutstandingY =  CASE WHEN miou.wMType = 'Y' THEN (miou.wAmount - miou.wTotSetAmt) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1) ELSE 0 END,
					wOverdue = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.FxRate ELSE miou.wFxRate END ELSE 0 END
				FROM RollsMary.dbo.mAgent ma
				LEFT JOIN RollsMary.dbo.mAgentIOU miou 
					ON miou.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sCurrRate_IOU scr 
					ON miou.wCurrCode = scr.CurrCode
				LEFT JOIN #sExcludeLineGrp filLineGrp 
					ON ma.wLineGrp = filLineGrp.wLineGrp
				WHERE 
					miou.wAgentCodeIn = @sAgentCodeIn 
				AND
                    (
						(
							ma.wLineGrp = 'Q'
							AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
							)
						OR (
							ma.wLineGrp = 'R'
							AND miou.wCompNo != 29
							)
						OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R'))
					)
				AND miou.wMType <> 'CH'

				SELECT 
					@sIOUOutstanding = SUM(ISNULL(wOutstanding, 0)), 
					@sOverdue = SUM(wOverdue),  
					@sIOUOutstandingF = SUM(wIOUOutstandingF),
					@sIOUOutstandingY = SUM(wIOUOutstandingY)			
				FROM #sIOURefNo

						
				--計最長天數
					
				-- added on 22/10/2019
				SELECT 
				@sDayPassed = MAX(CASE WHEN miou.wMType IN ('Y','F')
					THEN  
						DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					ELSE
						DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					END)
				FROM 
				RollsMary.dbo.mAgent ma
				LEFT JOIN RollsMary.dbo.mAgentIOU miou
					ON miou.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN #sExcludeLineGrp filLineGrp 
					ON ma.wLineGrp = filLineGrp.wLineGrp	
				WHERE
				miou.wAgentCodeIn = @sAgentCodeIn
				AND
                    (
						(
							ma.wLineGrp = 'Q'
							AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
							)
						OR (
							ma.wLineGrp = 'R'
							AND miou.wCompNo != 29
							)
						OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R'))
					)
				AND miou.wMType <> 'CH'
				GROUP BY
				miou.wAgentCodeIn

				;WITH cteIOUPenalty AS (
					SELECT 
        				ioup.wAgentCodeIn,
						wIOUPenalty = SUM(ISNULL(ioup.wCurPenalty,0)- ISNULL(ioup.wTotSettleAmt,0)),
						wIOUPenaltyHKD = SUM(ISNULL(ioup.wCurPenaltyHKD,0)- ISNULL(ioup.wTotSettleAmtHKD,0))
					FROM 
        				RollsMary.dbo.eIOUPenalty ioup
					WHERE ioup.wAgentCodeIn = @sAgentCodeIn 
        					AND ioup.wActionType = '' 
							AND ioup.wDisable_Current != 1 
							AND ioup.wDisable_Permanent != 1 
							AND ioup.wStatus = 'O'
					GROUP BY
        				ioup.wAgentCodeIn
				)


				UPDATE scc
				SET 
				IOUOutstanding = ISNULL(@sIOUOutstanding, 0),
				IOUOutstandingF = ISNULL(@sIOUOutstandingF, 0),
				IOUOutstandingY = ISNULL(@sIOUOutstandingY, 0),
				IOUOverdue = ISNULL(@sOverdue, 0),
				scc.Penalty = ISNULL(cioup.wIOUPenaltyHKD, 0),
				DayPassed = ISNULL(CASE WHEN @sDayPassed < 0 THEN 0 ELSE @sDayPassed END , 0)
				FROM #sCreditControlContact scc
				LEFT JOIN cteIOUPenalty cioup ON scc.AgentCodeIn = cioup.wAgentCodeIn
				WHERE RecordState = 'I'
			

				SET @sJson = ''
				 SELECT @sJson =
				( SELECT  RowID ,
						  CompNo ,
						  CageCodeIn ,
						  CrtTimestamp ,
						  AgentCodeIn ,
						  ContactType ,
						  ContactDate ,
						  Response ,
						  Solution ,
						  Remark ,
						  NextFollowDate ,
						  RecStatus ,
						  UpdBy ,
						  UpdDT ,
						  AppointmentStatus ,
						  AppointmentContactDate ,
						  AppointmentDate ,
						  AppointmentCount ,
						  SolutionExpDate ,
						  SolutionStatus ,
						  ResponseStatus ,
						  CannotContactDate ,
						  IsNotice ,
						  IOUOutstanding ,
						  IOUOverdue ,
						  Penalty ,
						  IOUOutstandingF ,
						  IOUOutstandingY ,
						  DayPassed,
						  SolutionRID,
						  HaveSolution, -- added on 18/03/2020
						  PresidentAppointment,
						  RecordState 
						  FROM #sCreditControlContact 
						  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sContactRowID ( RowID )
				EXEC spa.SetCreditControlContact @pBaseJson = @pBaseJson ,             -- nvarchar(max)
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



			 -- 1.45 handle 冇轉番有方案 call SetCreditControlSolution-----------------------------

			  IF (SELECT COUNT(1)
				FROM #sCreditControlContact AS sccc
				WHERE sccc.HaveSolution = 'Y'
				AND @sOldHaveSolution = 'N'
				) > 0 
			BEGIN
				SET @sJson = ''
				SELECT @sJson =
					( SELECT ccs.RowID,
                             ccs.CompNo,
                             ccs.CageCodeIn,
                             ccs.CrtTimestamp,
                             ccs.AgentCodeIn,
                             ccs.StartDate,
                             ccs.EndDate,
                             ccs.Solution,
                             ccs.Postpone,
                             ccs.SolutionExpDate,
                             ccs.SolutionStatus,
                             ccs.TargetRtnAmt,
                             ccs.TargetPenaltyRtnAmt,
                             ccs.OverdueAmt,
                             ccs.RealRtnAmt,
                             ccs.RealPenaltyRtnAmt,
                             'T' AS RecStatus,
                             ccs.ReturnType,
                             ccs.TotalRtnAmt,
                             ccs.CurrPeriod,
                             ccs.TotalPeriod,
							 @sUpdBy AS UpdBy,
							 @sUpdDt AS UpdDT,
							 'U' AS RecordState
							 FROM dbo.CreditControlSolution AS ccs
							 WHERE ccs.RowID = @sOldSolutionRID
						  FOR JSON PATH, INCLUDE_NULL_VALUES)

				IF ISNULL(@sJson , '') <> '' 
				BEGIN
					EXEC spa.SetCreditControlSolution	@pBaseJson = @pBaseJson,             -- nvarchar(max)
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


			 ------------------------------------------



			--1.5 CreditControlContactDtl------------------------------------------------------------------------------------------------------------
			

			INSERT INTO #sCreditControlContactDtl ( RowID ,
			                                           ContactRID ,
			                                           RecType ,
			                                           RecDate ,
			                                           RecStartDate ,
			                                           RecRemark ,
			                                           UpdBy ,
			                                           RecordState )
			SELECT 0 ,
                   @sNewRowID ,
                   'ASSET' ,
                   @sNow,
                   AssetDate ,
                   AssetRemark ,
                   @sUpdBy ,
                   'I' FROM @vDataSet_SetCreditControlContact
				    WHERE AssetDate != '0001-01-01' 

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
                     RecordState FROM #sCreditControlContactDtl
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				
				
			EXEC spa.SetCreditControlContactDtl @pBaseJson = @pBaseJson ,             -- nvarchar(max)
			                                    @pJson = @sJson ,                 -- nvarchar(max)
			                                    @pMainCompNo = @pMainCompNo ,             -- int
			                                    @pIsReturnRID = 'N' ,           -- char(1)
			                                    @pErrCode = @pErrCode OUTPUT , -- int
			                                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
				
			--1.6 CreditControlContactLabel------------------------------------------------------------------------------------------------------------

			INSERT INTO #sLabelList ( LabelCode )
			SELECT value  AS LabelCode FROM STRING_SPLIT((SELECT labelCode FROM @vDataSet_SetCreditControlContact where ISNULL(LabelCode, '') != ''), ',')

			
				


			IF @sRowID = 0 BEGIN --new record and its agentcodein never appeared in CreditControlContact table before
	
				INSERT INTO #sCreditControlLabel 
				( 
					ContactRID ,
					LabelCode ,
					LabelTotalCount ,
					ContinuousCount ,
					RecordState
				)
				SELECT 
					@sNewRowID,
					sll.LabelCode , 
					1,
					1,
					'I'
				FROM #sLabelList sll
			
			END
			ELSE BEGIN --已有record

				INSERT INTO #sTmpCreditControlLabelList ( ContactRID ,
				                    LabelCode ,
				                    LabelTotalCount ,
				                    ContinuousCount,
									AgentCodeIn )
				SELECT  ContactRID ,
						LabelCode ,
						LabelTotalCount ,
						ContinuousCount ,
						tccc.AgentCodeIn
						FROM #sTmpCreditControlContact tccc
						INNER JOIN dbo.CreditControlContactLabel cccl 
						ON tccc.RowID = cccl.ContactRID
					

				--update LabelTotalCount
				;WITH cteLabelTotalCountList AS (
					SELECT LabelCode, MAX(LabelTotalCount) AS LabelTotalCount FROM #sTmpCreditControlLabelList
					GROUP BY LabelCode
				), cteLabelConCountList AS (
					SELECT LabelCode, ContinuousCount FROM #sTmpCreditControlLabelList WHERE ContactRID = @sRowID AND @sRowID != 0
				)
				UPDATE scll 
				SET 
					scll.LabelTotalCount = ISNULL(clt.LabelTotalCount, 0) ,
					scll.ContinuousCount = ISNULL(clct.ContinuousCount, 0)
				FROM #sTmpCreditControlLabelList scll 
				LEFT JOIN cteLabelTotalCountList clt ON scll.LabelCode = clt.LabelCode
				LEFT JOIN cteLabelConCountList clct ON scll.LabelCode = clct.LabelCode

				INSERT INTO #sCreditControlLabel 
				( 
					ContactRID ,
					LabelCode ,
				    LabelTotalCount ,
				    ContinuousCount ,
				    RecordState
				)
				SELECT DISTINCT
					@sNewRowID,
					sll.LabelCode , 
					ISNULL(scll.LabelTotalCount, 0) + 1,
					ISNULL(scll.ContinuousCount, 0) + 1,
					'I'
				FROM #sLabelList sll
				LEFT JOIN #sTmpCreditControlLabelList scll ON sll.LabelCode = scll.LabelCode
			

			END
			
			SET @sJson = ''
			SELECT @sJson =
			( SELECT ContactRID ,
                     LabelCode ,
                     LabelTotalCount ,
                     ContinuousCount ,
                     RecordState FROM #sCreditControlLabel
				  FOR JSON PATH, INCLUDE_NULL_VALUES)

			EXEC spa.SetCreditControlContactLabel @pBaseJson = @pBaseJson ,             -- nvarchar(max)
			                                      @pJson = @sJson ,                 -- nvarchar(max)
			                                      @pMainCompNo = @pMainCompNo ,             -- int
			                                      @pIsReturnRID = 'N' ,           -- char(1)
			                                      @pErrCode = @pErrCode OUTPUT , -- int
			                                      @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			
			IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

			END -- End of @sEditCreditControlContact = ''
			--1.7 SetCreditControlContactRecord----------------------------------------------------------------------------------------------------------------------------------------------
			--update ContactRID
			 UPDATE @vDataSet_SetCreditControlContactRecord 
			 SET ContactRID = @sNewRowID WHERE @sEditCreditControlContact = 'Y'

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
                     RecordState FROM @vDataSet_SetCreditControlContactRecord
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				  
			EXEC spa.SetCreditControlContactRecord @pBaseJson = @pBaseJson ,             -- nvarchar(max)
			                                       @pJson = @sJson ,                 -- nvarchar(max)
			                                       @pMainCompNo = @pMainCompNo ,             -- int
			                                       @pIsReturnRID = 'N' ,           -- char(1)
			                                       @pErrCode = @pErrCode OUTPUT , -- int
			                                       @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

			--當只update recordJson, 要update 返CreditControlContact 既updBy, upddDt
			IF @sEditCreditControlContact = 'N' BEGIN
			INSERT INTO #sCreditControlContact ( RowID ,
                                     CompNo ,
                                     CageCodeIn ,
                                     AgentCodeIn ,
                                     ContactType ,
                                     ContactDate ,
                                     Response ,
                                     Solution ,
                                     Remark ,
                                     NextFollowDate ,
                                     RecStatus ,
                                     UpdBy ,
                                     UpdDT ,
                                     AppointmentStatus ,
                                     AppointmentContactDate ,
                                     AppointmentDate ,
                                     AppointmentCount ,
                                     SolutionExpDate ,
                                     SolutionStatus ,
                                     ResponseStatus ,
                                     CannotContactDate ,
                                     IsNotice ,
                                     IOUOutstanding ,
                                     IOUOverdue ,
                                     Penalty ,
                                     IOUOutstandingF ,
                                     IOUOutstandingY ,
                                     DayPassed ,
									 SolutionRID, -- added on 02/03/2020
									 HaveSolution, -- added on 18/03/2020
									 PresidentAppointment,
                                     RecordState )
            SELECT ccc.RowID ,
                   ccc.CompNo ,
                   ccc.CageCodeIn ,
                   ccc.AgentCodeIn ,
                   ccc.ContactType ,
                   ccc.ContactDate ,
                   ccc.Response ,
                   ccc.Solution ,
                   ccc.Remark ,
                   ccc.NextFollowDate ,
                   ccc.RecStatus ,
                   @sUpdBy AS UpdBy ,
                   @sNow AS UpdDT ,
                   ccc.AppointmentStatus ,
                   ccc.AppointmentContactDate ,
                   ccc.AppointmentDate ,
                   ccc.AppointmentCount ,
                   ccc.SolutionExpDate ,
                   ccc.SolutionStatus ,
                   ccc.ResponseStatus ,
                   ccc.CannotContactDate ,
                   ccc.IsNotice ,
                   ccc.IOUOutstanding ,
                   ccc.IOUOverdue ,
                   ccc.Penalty ,
                   ccc.IOUOutstandingF ,
                   ccc.IOUOutstandingY ,
                   ccc.DayPassed ,
				   ccc.SolutionRID, -- added on 02/03/2020
				   ccc.HaveSolution, -- added on 18/03/2020
				   ccc.PresidentAppointment,
                   'U' AS RecordState
            FROM   dbo.CreditControlContact ccc
			INNER JOIN @vDataSet_SetCreditControlContactRecord vdssccr
			ON ccc.RowID = vdssccr.ContactRID;

		SET @sJson = ''
		SELECT @sJson =
		( SELECT RowID ,
                 CompNo ,
                 CageCodeIn ,
                 CrtTimestamp ,
                 AgentCodeIn ,
                 ContactType ,
                 ContactDate ,
                 Response ,
                 Solution ,
                 Remark ,
                 NextFollowDate ,
                 RecStatus ,
                 UpdBy ,
                 UpdDT ,
                 AppointmentStatus ,
                 AppointmentContactDate ,
                 AppointmentDate ,
                 AppointmentCount ,
                 SolutionExpDate ,
                 SolutionStatus ,
                 ResponseStatus ,
                 CannotContactDate ,
                 IsNotice ,
                 IOUOutstanding ,
                 IOUOverdue ,
                 Penalty ,
                 IOUOutstandingF ,
                 IOUOutstandingY ,
                 DayPassed ,
				 SolutionRID, -- added on 02/03/2020
				 HaveSolution, -- added on 18/03/2020
				 PresidentAppointment,
                 RecordState FROM #sCreditControlContact
			FOR JSON PATH, INCLUDE_NULL_VALUES)
			
 
				SELECT @sRowID = RowID,
				@sAgentCodeIn = AgentCodeIn,
				@sNewRowID = RowID FROM #sCreditControlContact

                INSERT INTO #sContactRowID ( RowID )
				EXEC spa.SetCreditControlContact @pBaseJson = @pBaseJson ,             -- nvarchar(max)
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
			
			--1.8 SetSMSQueProcs------------------------------------------------------------------------------------------------------
			IF @sIsNotice = 'Y' BEGIN
				SET @sJsonSMSQueRequest =
				(
					SELECT 'CREDIT_CONTROL_CONTACT_RESPONSE' AS pSMSType,
						   ccc.AgentCodeIn                   AS pAgentCodeIn,
						   ccc.RowID                         AS pRowID,
						   NULL                              AS pUUID,
						   NULL                              AS pRefNoBPlay,
						   NULL                              AS pCageCName,
						   NULL                              AS pCageEName,
						   @pMainCompNo                      AS pCompNo,
						   @sCageCodeIn                      AS pCageCodeIn,
						   ccc.UpdBy                         AS pUpdBy
					FROM dbo.CreditControlContact AS ccc
					WHERE ccc.RowID = @sNewRowID
					FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
				);

				SET @sXML_SMSQue =
				(
					SELECT --TOP 1
						0                                 AS RowID,
						@pMainCompNo                      AS CompNo,
						'CREDIT_CONTROL_CONTACT_RESPONSE' AS SMSType,
						@sNewRowID                           AS ReferRID,
						''                                AS UUID,
						@sJsonSMSQueRequest               AS JsonRequest,
						''                                AS JsonContent,
						'O'                               AS RecStatus,
						@sNow                             AS CrtDT,
						@sUpdBy                           AS CrtBy,
						@sNow                             AS UpdDT,
						@sUpdBy                           AS UpdBy,
						''                                AS Response,
						5                                 AS Priority,
						@sNow                             AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
										@pActionType = 'I',
										@pMainCompNo = @pMainCompNo,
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

			IF (@sNextFollowDate IS NOT NULL AND @sOriginalNextFollowDate IS NULL) OR @sNextFollowDate <> @sOriginalNextFollowDate
			BEGIN
				EXEC [spa].[SetCreditControlContactFollowUpInfoSMS] @pRowID = @sNewRowID,
																	@pTestMode = 0,               -- int
																	@pErrCode = @pErrCode OUTPUT, -- int
																	@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;		
			END
		

		SELECT 
			@sCompNo = ccc.CompNo
		FROM dbo.CreditControlContact ccc
		WHERE ccc.AgentCodeIn = @sAgentCodeIn 
		AND ccc.RecStatus = 'A'

		--1.9 SUNERP.util.SetAgentLabel_CreditControl---------------------------------------------------------------------------------------------------------------------
		DECLARE 
			@qRowID         BIGINT,
			@sSpParam	    VARCHAR(2000)

		SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
						',@pIsUpdate = ''Y''' +
						',@pUpdBy =''' + CONVERT(VARCHAR(20), @sUpdBy) + '''' +
						',@pIsSysGen = ''N''' +
						',@pErrCode=@pErrCode OUTPUT' + 
						',@pErrMsg=@pErrMsg OUTPUT' 

		EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

		INSERT INTO RollsMary.dbo.eQueProcs
		(
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
		)
		VALUES
		(   
			@sRowID,             -- RowID - bigint
			@sCompNo,             -- wCompNo - int
			'SETAGENTLABEL_CREDITCONCROL',            -- wProcsType - varchar(50)
			'SUNERP.util.SetAgentLabel_CreditControl',            -- wSpName - varchar(50)
			@sSpParam,           -- wSpParam - nvarchar(max)
			'O',            -- wStatus - varchar(1)
			SYSDATETIME(), -- wCrtDt - datetime2(7)
			@sUpdBy,             -- wCrtBy - bigint
			SYSDATETIME(), -- wUpdDt - datetime2(7)
			@sUpdBy,             -- wUpdBy - bigint
			N'',           -- wResponse - nvarchar(max)
			5              -- wPriority - int
		)

		--1.10 SetAgentExt---------------------------------------------------------------------------------------------------------------------
		-- Update agentExt 黑名單
		IF (SELECT COUNT(1) FROM dbo.CreditControlContact ccc 
			INNER JOIN dbo.CreditControlContactLabel cccl
				ON cccl.ContactRID = ccc.RowID
			WHERE 
				ccc.AgentCodeIn = @sAgentCodeIn 
				AND ccc.RecStatus = 'A'
				AND cccl.LabelCode = 'BLACKLIST') > 0
		BEGIN
			SET @sHaveBlackList = 'Y'
		END
		ELSE
		BEGIN
			SET @sHaveBlackList = 'N'
		END

		IF (SELECT mae.wCreditBlackList FROM Rollsmary.dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn) <> @sHaveBlackList BEGIN
			DECLARE
				@sXMLmAgentExt			NVARCHAR(MAX) = '',
				@sXMLmAgent				NVARCHAR(MAX) = '';

			SET @sXMLmAgentExt = ''
			SET @sXMLmAgentExt = 
				(
					SELECT 					
						ae.wAgentCodeIn ,
						ae.wOutsideCreditRemark ,
						ae.wIntroducerCredit ,
						@sUpdBy AS wUpdBy ,
						@sNow AS wUpdDt,
						ae.wStopM ,
						ae.wStopMRecoverCount,
						ae.wStopSettleTran,
						@sHaveBlackList AS wCreditBlackList,
						ae.wLastSettleDt ,
						ae.wLastOverdueSettleDt ,
						ae.wExpCreditAmt ,
						ae.wStopExp ,
						ae.wExpAutoPay ,
						ae.wMarketLevelType ,
						ae.wAccAppFormData ,
						ae.wAccAppFormSignRID ,
						ae.wSmallAmount ,
						ae.wRollSMSUnderAgent,
						ae.wDownloadSunCityApp,
						ae.wSubscribeSunCity,
						ae.wIntroSunChat,
						ae.wDoNotDistrubList,
						ae.wCardValidFrom,
						ae.wFirstChoiceMessage,
						ae.wMembershipClubRemark,
						ae.wInternalUse,
						ae.wPlaceOfIssue,
						ae.wBindingSunAppTel,
						ae.wIsSupremacy,
						ae.wStoreOutPeriodLimit,
						ae.wStoreOutPeriodLimitAmt,
						ae.wStoreOutOneTimeLimit,
						ae.wStoreOutOneTimeLimitAmt,
						ae.wIsManualAgentType,
						ae.wIsPatron,
						ae.wIsMDCount,
						ae.wMDAdjust,
						ae.wIsNewsSubscripted,
						ae.wIsIntroSunChat,
						ae.wIsOnDontDisturbList,
						ae.wAgentTypeRemark,
						ae.wExtGrpProfitRate,
						ae.wIsExtGrp,
						ae.wLabelCashSecretPlay,
						ae.wLabelCreditSecretPlay,
						ae.wLabelIsFreeMargin,
						ae.wIsFamous,
						ae.wSunAppTransferLimit,
						ae.wIsSpecApprovedCredit,
						ae.wProvinceCode,
						ae.wCityCode,
						ae.wCountyCode,
						ae.wStreetCode,
						ae.wIsCompRelate,
						ae.wAgentCodeIn_CompRelate,
						ae.wIsAgentNameChanged
					FROM RollsMary.dbo.mAgentExt ae				
					WHERE 
						ae.wAgentCodeIn = @sAgentCodeIn
			
					FOR XML RAW('Record'), ROOT('DataSet')
				)
                           
			IF	(ISNULL(@sXMLmAgentExt,'')!='')
			BEGIN
				INSERT INTO #sAgentList
				(
				    AgentCodeIn
				)
				EXEC RollsMary.spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, 'Y', @sNonceToken, NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
				END                    
			END			   
						    
            -- Update Agent
			SET @sXMLmAgent = (
				SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
						ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
						ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
						ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
						ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
						ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
						ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
						ma.wCurAgentCode, ma.wType, 
						wUpdBy = @sUpdBy, 
						wUpdDt = @sNow, 
						ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
						ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
						ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
						ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
						ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
						ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
						ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
						ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
						ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
						ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
						ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
						ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
						ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
						ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
						ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
						ma.wIsDirectCreditAcc, ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
						ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
						ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
						ma.wLvl2CreditContractNo ,
						ma.wGroupID
				FROM RollsMary.dbo.mAgent ma
				WHERE ma.wAgentCodeIn = @sAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'));

			IF	(ISNULL(@sXMLmAgent,'')!='')
			BEGIN 
				INSERT INTO #sAgentList
				(
				    AgentCodeIn
				)
				EXEC RollsMary.spa.SetAgent @pXML = @sXMLmAgent, -- xml
					@pActionType = 'U', -- char(1)
					@pMainCompNo = @pMainCompNo, -- int
					@pNonceToken = @sNonceToken, -- varchar(64)
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE SetAgent ERROR', 16, 1);
				END
			END
		END

		SET @sLatestContactRID = 0
		;WITH cteContactRIDList AS (		
			SELECT	
			 ROW_NUMBER() OVER (PARTITION BY AgentCodeIn ORDER BY CrtTimestamp DESC ) AS RowNum, RowID
			 RowID ,
			CrtTimestamp FROM dbo.CreditControlContact 
			WHERE AgentCodeIn = @sAgentCodeIn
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
			IF (SELECT COUNT(1) FROM dbo.CreditControlContact WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A') > 1 BEGIN
				SET @pErrCode = 5;
				SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
				RAISERROR(@pErrMsg, 16, 1);
			END
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			IF @sEditCreditControlContact = 'Y' BEGIN
			SELECT
        		@sNewRowID AS RowID
			END
			ELSE 
			SELECT TOP 1 ContactRID AS RowID FROM @vDataSet_SetCreditControlContactRecord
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

	
	IF OBJECT_ID('tempdb..#sCreditControlContact') IS NOT NULL
        DROP TABLE #sCreditControlContact;

	IF OBJECT_ID('tempdb..#sCreditControlLabel') IS NOT NULL
        DROP TABLE #sCreditControlLabel;

	IF OBJECT_ID('tempdb..#sContactRowID') IS NOT NULL
        DROP TABLE #sContactRowID;
		 
	IF OBJECT_ID('tempdb..#sSolutionRowID2') IS NOT NULL
        DROP TABLE #sSolutionRowID2;

	IF OBJECT_ID('tempdb..#sCreditControlContactDtl') IS NOT NULL
        DROP TABLE #sCreditControlContactDtl;

	IF OBJECT_ID('tempdb..#sTmpCreditControlLabelList') IS NOT NULL
        DROP TABLE #sTmpCreditControlLabelList;

	IF OBJECT_ID('tempdb..#sLabelList') IS NOT NULL
        DROP TABLE #sLabelList;

	IF OBJECT_ID('tempdb..#sTmpCreditControlContact') IS NOT NULL
        DROP TABLE #sTmpCreditControlContact;

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
        DROP TABLE #sCurrRate_IOU;

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp
	
	IF OBJECT_ID('tempdb..#sIOURefNo') IS NOT NULL
		DROP TABLE #sIOURefNo
			
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END
GO
