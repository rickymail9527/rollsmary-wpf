SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControlContact]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditControlContact @pJson = N'[{"RowID":"99000000010001",
		"CompNo": "80",
		"CageCodeIn": "100000001",
		"AgentCodeIn": "10000010000",
		"ContactType": "AAAAAA",
		"ContactDate": "2019-08-30",
		"Response": "AAAAAAA",
		"Solution": "AAAAAAA",
		"Remark": "AAAAAAA",
		"NextFollowDate": "2019-08-31",
		"RecStatus": "A",
		"UpdBy": "100000001",
		"UpdDT":"2019-10-03 15:12:39.1609705",
		"AppointmentStatus":"AAAAAA",
		"AppointmentContactDate": "2019-09-30",
		"AppointmentDate": "2019-10-30",
		"AppointmentCount":1,
		"SolutionExpDate":"2019-10-31",
		"SolutionStatus": "AAAAAA",
		"ResponseStatus": "AAAAAA",
		"CannotContactDate": "",
		"IsNotice":"N",
		"IOUOutstanding": 10000.0000,
		"IOUOverdue": 10000.0000,
		"Penalty":10000.0000,
		"IOUOutstandingF": 10000.0000,
		"IOUOutstandingY":10000.0000,
		"DayPassed": 2,
		"SolutionRID": 0,
		"HaveSolution": 'N',
		"PresidentAppointment": "N",
	    "RecordState":"D"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sLoopStart INT = 1,
			@sThisTableName VARCHAR(50) = 'CreditControlContact', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID BIGINT = 0,
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)
	CREATE TABLE #sDataSet_SetCreditControlContact(
			RowNum INT,
			RowID BIGINT, 
			CompNo INT, 
			CageCodeIn VARCHAR(14), 
			AgentCodeIn VARCHAR(14), 
			ContactType VARCHAR(10), 
			ContactDate DATE, 
			Response NVARCHAR(1000), 
			Solution NVARCHAR(1000), 
			Remark NVARCHAR(1000), 
			NextFollowDate DATE, 
			RecStatus CHAR(1), 
			UpdBy BIGINT, 
			UpdDT  DATETIME2(7),
			AppointmentStatus VARCHAR(10), 
			AppointmentContactDate DATE, 
			AppointmentDate DATE, 
			AppointmentCount INT, 
			SolutionExpDate DATE,
			SolutionStatus VARCHAR(15), 
			ResponseStatus VARCHAR(30), 
			CannotContactDate DATE, 
			IsNotice CHAR(1), 
			IOUOutstanding NUMERIC(18,4), 
			IOUOverdue NUMERIC(18,4), 
			Penalty NUMERIC(18,4), 
			IOUOutstandingF NUMERIC(18,4), 
			IOUOutstandingY NUMERIC(18,4),
			DayPassed	INT,
			SolutionRID BIGINT,
			HaveSolution CHAR(1), -- added on 18/03/2020
			PresidentAppointment CHAR(1), --added on 20/03/2020
			RecordState VARCHAR(1)
	)
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),	
			LastUpdDT DATETIME2(7)
	)
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			LastUpdDT
	)
	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetCreditControlContact (
				RowNum,
                RowID,
				CompNo, 
				CageCodeIn, 
				AgentCodeIn, 
				ContactType, 
				ContactDate, 
				Response, 
				Solution, 
				Remark, 
				NextFollowDate, 
				RecStatus, 
				UpdBy, 
				UpdDT,
				AppointmentStatus, 
				AppointmentContactDate, 
				AppointmentDate, 
				AppointmentCount, 
				SolutionExpDate,
				SolutionStatus, 
				ResponseStatus, 
				CannotContactDate, 
				IsNotice, 
				IOUOutstanding, 
				IOUOverdue, 
				Penalty, 
				IOUOutstandingF, 
				IOUOutstandingY,
				DayPassed,
				SolutionRID,
				HaveSolution, -- added on 18/03/2020
				PresidentAppointment,
				RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
				CompNo, 
				CageCodeIn, 
				AgentCodeIn, 
				ContactType, 
				ContactDate, 
				Response, 
				Solution, 
				Remark, 
				NextFollowDate, 
				RecStatus, 
				UpdBy, 
				UpdDT,
				AppointmentStatus, 
				AppointmentContactDate, 
				AppointmentDate, 
				AppointmentCount, 
				SolutionExpDate,
				SolutionStatus, 
				ResponseStatus, 
				CannotContactDate, 
				IsNotice, 
				IOUOutstanding, 
				IOUOverdue, 
				Penalty, 
				IOUOutstandingF, 
				IOUOutstandingY,
				DayPassed,
				SolutionRID,
				HaveSolution, -- added on 18/03/2020
				PresidentAppointment,
				RecordState
        FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CompNo INT '$.CompNo', 
		CageCodeIn VARCHAR(14) '$.CageCodeIn', 
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn', 
		ContactType VARCHAR(10) '$.ContactType', 
		ContactDate DATE '$.ContactDate', 
		Response NVARCHAR(1000) '$.Response', 
		Solution NVARCHAR(1000) '$.Solution', 
		Remark NVARCHAR(1000) '$.Remark', 
		NextFollowDate DATE '$.NextFollowDate', 
		RecStatus CHAR(1) '$.RecStatus', 
		UpdBy BIGINT '$.UpdBy', 
		UpdDT DATETIME2(7) '$.UpdDT', 
		AppointmentStatus VARCHAR(10) '$.AppointmentStatus', 
		AppointmentContactDate DATE '$.AppointmentContactDate', 
		AppointmentDate DATE '$.AppointmentDate', 
		AppointmentCount INT '$.AppointmentCount', 
		SolutionExpDate DATE '$.SolutionExpDate',
		SolutionStatus VARCHAR(15) '$.SolutionStatus', 
		ResponseStatus VARCHAR(30) '$.ResponseStatus', 
		CannotContactDate DATE '$.CannotContactDate', 
		IsNotice CHAR(1) '$.IsNotice', 
		IOUOutstanding NUMERIC(18,4) '$.IOUOutstanding', 
		IOUOverdue NUMERIC(18,4) '$.IOUOverdue', 
		Penalty NUMERIC(18,4) '$.Penalty', 
		IOUOutstandingF NUMERIC(18,4) '$.IOUOutstandingF', 
		IOUOutstandingY NUMERIC(18,4) '$.IOUOutstandingY',
		DayPassed	INT '$.DayPassed',	
		SolutionRID	BIGINT '$.SolutionRID',
		HaveSolution CHAR(1) '$.HaveSolution', 
		PresidentAppointment CHAR(1) '$.PresidentAppointment', 		
	    RecordState VARCHAR(1) '$.RecordState'
	)
	
	/*	RowID,
		CompNo, 
		CageCodeIn, 
		CrtTimestamp, 
		AgentCodeIn, 
		ContactType, 
		ContactDate, 
		Response, 
		Solution, 
		Remark, 
		NextFollowDate, 
		RecStatus, 
		UpdBy, 
		UpdDT, 
		AppointmentStatus, 
		AppointmentContactDate, 
		AppointmentDate, 
		AppointmentCount, 
		SolutionExpDate,
		SolutionStatus, 
		ResponseStatus, 
		CannotContactDate, 
		IsNotice, 
		IOUOutstanding, 
		IOUOverdue, 
		Penalty, 
		IOUOutstandingF, 
		IOUOutstandingY,
		DayPassed,
		SolutionRID,
		HaveSolution,
		PresidentAppointment,
	    RecordState*/
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCreditControlContact))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetCreditControlContact WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.CreditControlContact
					(
							RowID, 
							CompNo,
							CageCodeIn, 
							CrtTimestamp, 
							AgentCodeIn, 
							ContactType, 
							ContactDate, 
							Response, 
							Solution, 
							Remark, 
							NextFollowDate,
							RecStatus, 
							UpdBy, 
							UpdDT, 
							AppointmentStatus, 
							AppointmentContactDate, 
							AppointmentDate, 
							AppointmentCount, 
							SolutionExpDate, 
							SolutionStatus, 
							ResponseStatus, 
							CannotContactDate, 
							IsNotice,
							IOUOutstanding, 
							IOUOverdue, 
							Penalty, 
							IOUOutstandingF, 
							IOUOutstandingY,
							DayPassed,
							SolutionRID,
							HaveSolution, -- added on 18/03/2020
							PresidentAppointment
					)
					SELECT
						@sRowID,
						CompNo, 
						CageCodeIn, 
						@sUpdDt AS CrtTimestamp, 
						AgentCodeIn, 
						ContactType, 
						ContactDate, 
						Response, 
						Solution, 
						Remark, 
						NextFollowDate, 
						RecStatus, 
						UpdBy, 
						@sUpdDt AS UpdDT, 
						AppointmentStatus, 
						AppointmentContactDate, 
						AppointmentDate, 
						AppointmentCount, 
						SolutionExpDate,
						SolutionStatus, 
						ResponseStatus, 
						CannotContactDate, 
						IsNotice,
						IOUOutstanding, 
						IOUOverdue, 
						Penalty, 
						IOUOutstandingF, 
						IOUOutstandingY,
						DayPassed,
						SolutionRID,
						HaveSolution, -- added on 18/03/2020,
						PresidentAppointment

					FROM
						#sDataSet_SetCreditControlContact
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetCreditControlContact SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContact where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ccc
					SET
						ContactType = tmp.ContactType, 
						ContactDate = tmp.ContactDate, 
						Response = tmp.Response, 
						Solution = tmp.Solution, 
						Remark = tmp.Remark, 
						NextFollowDate = tmp.NextFollowDate, 
						RecStatus = tmp.RecStatus, 
						UpdBy = tmp.UpdBy, 
						UpdDT = @sUpdDt, 
						AppointmentStatus = tmp.AppointmentStatus, 
						AppointmentContactDate = tmp.AppointmentContactDate, 
						AppointmentDate = tmp.AppointmentDate, 
						AppointmentCount = tmp.AppointmentCount, 
						SolutionExpDate = tmp.SolutionExpDate,
						SolutionStatus = tmp.SolutionStatus, 
						ResponseStatus = tmp.ResponseStatus, 
						CannotContactDate = tmp.CannotContactDate, 
						IsNotice = tmp.IsNotice,
						IOUOutstanding = tmp.IOUOutstanding, 
						IOUOverdue = tmp.IOUOverdue, 
						Penalty = tmp.Penalty, 
						IOUOutstandingF = tmp.IOUOutstandingF, 
						IOUOutstandingY = tmp.IOUOutstandingY,
						DayPassed = tmp.DayPassed,
						SolutionRID = tmp.SolutionRID,
						HaveSolution = tmp.HaveSolution, -- added on 18/03/2020
						PresidentAppointment = tmp.PresidentAppointment
					FROM dbo.CreditControlContact ccc
					INNER JOIN #sDataSet_SetCreditControlContact tmp 
						ON tmp.RowID = ccc.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControlContact where RowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						ccc
					SET
						RecStatus = 'T', 
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM 
						dbo.CreditControlContact ccc
					INNER JOIN
						#sDataSet_SetCreditControlContact tmp ON tmp.RowID = ccc.RowID
						AND tmp.RowNum = @sLoopStart 
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
		IF (SELECT COUNT(1) FROM #sDataSet_SetCreditControlContact WHERE RecordState = 'I') > 0 BEGIN --有insert既話就只show insert完個條
			SELECT RowID
			FROM #sDataSet_SetCreditControlContact
			WHERE RecordState = 'I'
			END
			ELSE BEGIN
			SELECT RowID FROM #sDataSet_SetCreditControlContact		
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

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	
		
	 IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlContact') IS NOT NULL
        DROP TABLE #sDataSet_SetCreditControlContact;
END
GO
