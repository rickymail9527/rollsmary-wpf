SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanContact]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetCashLoanContact @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									@pJson = N'[{"RowID":0,"RefNo":"A146156","ContactType":"PHONE","ContactDate":"2019-11-07","Remark":"**AAC232阮玉榮授權人伍小姐通知營運單#YS052831天期會由3個月改回1個月,金額亦會按相應佣金率調整回CNY1971.45萬,但目前待IT還原處理中**\n有數到期通知授權人伍小姐\n另外下線AAC9786朱錦有數到期通知伍小姐","NextFollowDate":"2019-09-23","RecStatus":"A","UpdBy":10000000019783,"UpdDT":"2019-11-07T16:35:16.1191286","AppointmentStatus":"NONE","AppointmentCount":0,"ResponseStatus":"ReceiveCall","SolutionRID":10000000010000,"HaveSolution":"Y","IsNotice":"N","PresidentAppointment":"N","RecordState":"I"}]',
									@pMainCompNo = 10,
									@pIsReturnRID = 'Y',
									@pErrCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'CashLoanContact', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanContact TABLE(
		RowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID					BIGINT, 
		RefNo					VARCHAR(15), 
		ContactType				VARCHAR(10), 
		ContactDate				DATE, 
		Remark					NVARCHAR(1000), 
		NextFollowDate			DATE, 
		RecStatus				CHAR(1), 
		UpdBy					BIGINT, 
		UpdDT					DATETIME2(7), 
		AppointmentStatus		VARCHAR(10), 
		AppointmentContactDate	DATE, 
		AppointmentDate			DATE, 
		AppointmentCount		INT, 
		ResponseStatus			VARCHAR(30), 
		CannotContactDate		DATE, 
		SolutionRID				BIGINT, 
		HaveSolution			CHAR(1), 
		IsNotice				CHAR(1), 
		PresidentAppointment	CHAR(1),
		RecordState				VARCHAR(1)
	);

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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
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
	    Remark,
	    NextFollowDate,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    AppointmentStatus,
	    AppointmentContactDate,
	    AppointmentDate,
	    AppointmentCount,
	    ResponseStatus,
	    CannotContactDate,
	    SolutionRID,
	    HaveSolution,
	    IsNotice,
	    PresidentAppointment,
	    RecordState
	)
	SELECT 
		RowID,
        RefNo,
        ContactType,
        ContactDate,
        Remark,
        NextFollowDate,
        RecStatus,
        UpdBy,
        UpdDT,
        AppointmentStatus,
        AppointmentContactDate,
        AppointmentDate,
        AppointmentCount,
        ResponseStatus,
        CannotContactDate,
        SolutionRID,
        HaveSolution,
        IsNotice,
        PresidentAppointment,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID					BIGINT			'$.RowID',
		RefNo					VARCHAR(15)		'$.RefNo',
		ContactType				VARCHAR(10)		'$.ContactType', 
		ContactDate				DATE			'$.ContactDate', 
		Remark					NVARCHAR(1000)	'$.Remark', 
		NextFollowDate			DATE			'$.NextFollowDate', 
		RecStatus				CHAR(1)			'$.RecStatus', 
		UpdBy					BIGINT			'$.UpdBy', 
		UpdDT					DATETIME2(7)	'$.UpdDT', 
		AppointmentStatus		VARCHAR(10)		'$.AppointmentStatus', 
		AppointmentContactDate	DATE			'$.AppointmentContactDate', 
		AppointmentDate			DATE			'$.AppointmentDate', 
		AppointmentCount		INT				'$.AppointmentCount', 
		ResponseStatus			VARCHAR(30)		'$.ResponseStatus', 
		CannotContactDate		DATE			'$.CannotContactDate', 
		SolutionRID				BIGINT			'$.SolutionRID', 
		HaveSolution			CHAR(1)			'$.HaveSolution', 
		IsNotice				CHAR(1)			'$.IsNotice', 
		PresidentAppointment	CHAR(1)			'$.PresidentAppointment',
		RecordState				VARCHAR(1)		'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanContact))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanContact WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanContact
				(
				    RowID,
				    RefNo,
				    CrtTimestamp,
				    ContactType,
				    ContactDate,
				    Remark,
				    NextFollowDate,
				    RecStatus,
				    UpdBy,
				    UpdDT,
				    AppointmentStatus,
				    AppointmentContactDate,
				    AppointmentDate,
				    AppointmentCount,
				    ResponseStatus,
				    CannotContactDate,
				    SolutionRID,
				    HaveSolution,
				    IsNotice,
				    PresidentAppointment
				)
				SELECT 
                    @sRowID,
                    vdssclc.RefNo,
					@sUpdDt AS CrtTimestamp,
                    vdssclc.ContactType,
                    vdssclc.ContactDate,
                    vdssclc.Remark,
                    vdssclc.NextFollowDate,
                    vdssclc.RecStatus,
					vdssclc.UpdBy,
                    @sUpdDt AS UpdDT,                    
                    vdssclc.AppointmentStatus,
                    vdssclc.AppointmentContactDate,
                    vdssclc.AppointmentDate,
                    vdssclc.AppointmentCount,
                    vdssclc.ResponseStatus,
                    vdssclc.CannotContactDate,
                    vdssclc.SolutionRID,
                    vdssclc.HaveSolution,
                    vdssclc.IsNotice,
                    vdssclc.PresidentAppointment                    
				FROM @vDataSet_SetCashLoanContact vdssclc
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanContact SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContact where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					clc
				SET
					clc.ContactType = tmp.ContactType, 
					clc.ContactDate = tmp.ContactDate, 
					clc.Remark = tmp.Remark, 
					clc.NextFollowDate = tmp.NextFollowDate, 
					clc.RecStatus = tmp.RecStatus, 
					clc.UpdBy = tmp.UpdBy, 
					clc.UpdDT = @sUpdDt, 
					clc.AppointmentStatus = tmp.AppointmentStatus, 
					clc.AppointmentContactDate = tmp.AppointmentContactDate, 
					clc.AppointmentDate = tmp.AppointmentDate, 
					clc.AppointmentCount = tmp.AppointmentCount, 
					clc.ResponseStatus = tmp.ResponseStatus, 
					clc.CannotContactDate = tmp.CannotContactDate, 
					clc.SolutionRID = tmp.SolutionRID, 
					clc.HaveSolution = tmp.HaveSolution, 
					clc.IsNotice = tmp.IsNotice, 
					clc.PresidentAppointment = tmp.PresidentAppointment
				FROM dbo.CashLoanContact clc
				INNER JOIN @vDataSet_SetCashLoanContact tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = clc.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContact where RowNum = @sLoopStart) = 'D' 
			BEGIN											
				--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR('Deleted operation is not allowed', 16, 1);
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			--SELECT
   --     		RowID
			--FROM @vDataSet_SetCashLoanContact

			IF (SELECT COUNT(1) FROM @vDataSet_SetCashLoanContact WHERE RecordState = 'I') > 0 BEGIN --有insert既話就只show insert完個條
				SELECT RowID
				FROM @vDataSet_SetCashLoanContact
				WHERE RecordState = 'I'
			END
			ELSE BEGIN
				SELECT RowID FROM @vDataSet_SetCashLoanContact		
			END	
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
END
GO
