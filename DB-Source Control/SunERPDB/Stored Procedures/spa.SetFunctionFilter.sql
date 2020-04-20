SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFunctionFilter]

	/*
		DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);
		EXEC spa.SetFunctionFilter @pJson = N'[{"RowID":"0",
			"FunctionCd": "SUNERP_CEFCREDITCONTRLV4",
			"LineGrp": "",
			"DeptCode": "CENTRALCREDIT",
			"SeqNo": 1,
			"FilterName": "方案",
			"RecStatus": "A",
			"UpdBy": "1000000000",
			"UpdDT":"2019-10-03 15:12:39.1609705",
			"RecordState":"I"}]',      

			@pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
			@pFilterJson = N'{"AgentCodeIn": "","CountryRID": 0,"CountryDtlRID": 0,"ShowType": "N","ShowIdentity": "L","AgentType": "A","HaveFollower": "A","Team": 0,"ShowALL": "A","FreezeAmt": "A","ShowHoldComm": "A","ShowShare": "A","ShowMthInterest": "A","ShowHoldStore": "A","ShowInterestOnly": "A","IsNoIOU": "A","Label": "","ContactDateFm": "","ContactDateTo": "","ContactType": "","ResponseStatus": "","FollowDateFm": null,"FollowDateTo": null,"NoFollowDaysFm": 0,"NoFollowDaysTo": 0,"NoticeDateFm": null,"NoticeDateTo": null,"NoNoticeDaysFm": 0,"NoNoticeDaysTo": 0,"AppointmentStatus":"","AppointmentDateFm": null,"AppointmentDateTo": null,"AppointmentCountFm": 0,"AppointmentCountTo": 0,"HavePlan": "A","SolutionExpDateFm": null,"SolutionExpDateTo": null,"SolutionStatus": "","SolutionFailCountFm": 0,"SolutionFailCountTo": 0,"CreditAmountFm": 0,"CreditAmountTo": 0,"CreditDateFm": null,"CreditDateTo": null,"NoReturnDaysFm": 0,"NoReturnDaysTo": 0,"DisconnectDaysFm": 0,"DisconnectDaysTo": 0,"OverdueAmtFm": 0,"OverdueAmtTo": 0,"DayPassedFm": 0,"DayPassedTo": 0,"LitigateDateFm": null,"LitigateDateTo": null,"AssetDateFm": null,"AssetDateTo": null,"HavePenaltyRecord": "A","HaveSpecCommRecord": "A","HaveBoss": "A","IsUploadAsset": "A","IsUploadContract": "A","IsUploadFile": "A","Borrower": ""}',                 -- nvarchar(max)
			@pMainCompNo = 80,             -- int
			@pIsReturnRID = 'Y',
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
						   
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pFilterJson	NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount		INT = 0,
			@sLoopStart				INT = 1,
			@sThisTableName			VARCHAR(50) = 'FunctionFilter', --generating RowID
			@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID					BIGINT = 0,
			@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken			VARCHAR(64),
			@sMaxSeqNo				INT = 1

	CREATE TABLE #sDataSet_SetFunctionFilter(
			RowNum INT,
			RowID BIGINT, 
			FunctionCd VARCHAR(50), 
			LineGrp nvarchar(10), 
			DeptCode VARCHAR(30), 
			SeqNo int, 
			FilterName NVARCHAR(100), 
			Solution NVARCHAR(1000), 
			RecStatus CHAR(1), 
			UpdBy BIGINT, 
			UpdDT DATETIME2,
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
		INSERT INTO #sDataSet_SetFunctionFilter(
			
			RowNum,
			RowID, 
			FunctionCd, 
			LineGrp, 
			DeptCode, 
			SeqNo, 
			FilterName, 
			Solution, 
			RecStatus, 
			UpdBy, 
			UpdDT,
			RecordState
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
				FunctionCd,
				LineGrp,
				DeptCode,
				SeqNo,
				FilterName,
				Solution,
				RecStatus,
				UpdBy,
				UpdDT,
				RecordState
       FROM OPENJSON(@pJson) WITH (
			RowID BIGINT '$.RowID', 
			FunctionCd VARCHAR(50) '$.FunctionCd', 
			LineGrp nvarchar(10) '$.LineGrp', 
			DeptCode VARCHAR(30) '$.DeptCode', 
			SeqNo int '$.SeqNo', 
			FilterName NVARCHAR(100) '$.FilterName', 
			Solution NVARCHAR(1000) '$.Solution', 
			RecStatus CHAR(1) '$.RecStatus', 
			UpdBy BIGINT '$.UpdBy', 
			UpdDT DATETIME2(7) '$.UpdDT',
			RecordState VARCHAR(1) '$.RecordState'
		)
	
	
	

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetFunctionFilter))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetFunctionFilter WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					SELECT @sMaxSeqNo = MAX(ff.SeqNo) FROM dbo.FunctionFilter ff
					INNER JOIN #sDataSet_SetFunctionFilter sdssff
						ON sdssff.DeptCode = ff.DeptCode
						AND sdssff.FunctionCd = ff.FunctionCd
					WHERE 
						ff.RecStatus <> 'D'

					SET @sMaxSeqNo = @sMaxSeqNo + 1

					INSERT INTO dbo.FunctionFilter
					(
							RowID, 
							FunctionCd, 
							CrtTimestamp,
							LineGrp, 
							DeptCode, 
							SeqNo, 
							FilterName, 
							FilterJson, 
							RecStatus, 
							IsGenTag,
							UpdBy, 
							UpdDT
					)
					SELECT
						@sRowID,
						FunctionCd, 
						@sUpdDt AS CrtTimestamp, 
						LineGrp, 
						DeptCode, 
						ISNULL(@sMaxSeqNo, 1), 
						FilterName, 
						@pFilterJson, 
						RecStatus, 
						'Y' ,
						UpdBy, 
						@sUpdDt AS UpdDT
					FROM
						#sDataSet_SetFunctionFilter
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetFunctionFilter SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetFunctionFilter where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ff
					SET
						
						FunctionCd = tmp.FunctionCd, 
						LineGrp = tmp.LineGrp, 
						DeptCode = tmp.DeptCode, 
						SeqNo = tmp.SeqNo, 
						FilterName = tmp.FilterName, 
						FilterJson= @pFilterJson, 
						RecStatus = tmp.RecStatus, 
						UpdBy = tmp.UpdBy, 
						UpdDT = @sUpdDt
					FROM dbo.FunctionFilter ff
					INNER JOIN #sDataSet_SetFunctionFilter tmp 
						ON tmp.RowID = ff.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetFunctionFilter where RowNum = @sLoopStart) = 'D' BEGIN
							
							
						UPDATE 
							ff
						SET
							RecStatus = 'D', 
							UpdBy = tmp.UpdBy, 
							UpdDT = @sUpdDt
						FROM dbo.FunctionFilter ff
						INNER JOIN #sDataSet_SetFunctionFilter tmp 
							ON tmp.RowID = ff.RowID
						WHERE tmp.RowNum = @sLoopStart 				
						--SET @pErrCode = 1;
						--RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID
			FROM #sDataSet_SetFunctionFilter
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
	IF OBJECT_ID('tempdb..#sDataSet_SetFunctionFilter') IS NOT NULL 
		DROP TABLE #sDataSet_SetFunctionFilter

	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
