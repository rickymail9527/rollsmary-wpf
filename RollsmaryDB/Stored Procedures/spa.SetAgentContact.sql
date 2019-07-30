SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** eAgentContact ****/
CREATE PROCEDURE [spa].[SetAgentContact] (
	/*
		版面: 代理聯絡記錄
	*/
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT,
	@pReturnRID BIGINT OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eAgentContact', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sXMLStr NVARCHAR(MAX),
		@sCreateDateTime DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	
	--For VS DBML/EDMX
	--SELECT * FROM @sReturnRowID; RETURN;

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eAgentContact
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wDeptRid BIGINT,
			wTeamRid BIGINT,
			wContactMethod VARCHAR(10),
			wContactCategory varchar(20),
			wContactPersonRid BIGINT,
			wContactNumber VARCHAR(20),
			wContactLocation NVARCHAR(100),
			wContactDateTime DATETIME2(7),
			wContactContent NVARCHAR(2000),
			wCurrCode varchar(3), 
			wExpenseAmt DECIMAL(18, 4),
			wTeamShare VARCHAR(200),
			wDeptShare VARCHAR(200),
			wRemark NVARCHAR(2000),
			wUpdBy BIGINT
			)

	DECLARE @sChangeAgentContact TABLE(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wFromType VARCHAR(10),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wStatus CHAR(1),
		wCreateDateTime DATETIME2(7),
		wCreateBy BIGINT,
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		RecordState VARCHAR(1)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I'
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO [dbo].[eAgentContact] (
				RowID ,
				wAgentCodeIn ,
				wCurDateTime ,
				wDeptRid ,
				wTeamRid ,
				wContactMethod ,
				wContactCategory,
				wContactPersonRid ,
				wContactNumber ,
				wContactLocation ,
				wContactDateTime ,
				wContactContent ,
				wCurrCode,
				wExpenseAmt, 
				wTeamShare ,
				wDeptShare ,
				wRemark ,
				wUpdBy ,
				wUpdDt 
				)
			SELECT 
				RowID ,
				wAgentCodeIn ,
				dbo.fnUTC8Now() ,
				wDeptRid ,
				wTeamRid ,
				wContactMethod ,
				wContactCategory, 
				wContactPersonRid ,
				wContactNumber ,
				wContactLocation ,
				wContactDateTime ,
				wContactContent ,
				wCurrCode,
				wExpenseAmt,
				wTeamShare ,
				wDeptShare ,
				wRemark ,
				wUpdBy ,
				dbo.fnUTC8Now()
			FROM #sDataSet
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE eac
			SET wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, eac.wAgentCodeIn),
				wDeptRid = ISNULL(tmp.wDeptRid, eac.wDeptRid) ,
				wTeamRid = ISNULL(tmp.wTeamRid, eac.wTeamRid) ,
				wContactMethod = ISNULL(tmp.wContactMethod, eac.wContactMethod),
				wContactCategory = ISNULL(tmp.wContactCategory, eac.wContactCategory),
				wContactPersonRid = ISNULL(tmp.wContactPersonRid, eac.wContactPersonRid) ,
				wContactNumber = ISNULL(tmp.wContactNumber, eac.wContactNumber) ,
				wContactLocation = ISNULL(tmp.wContactLocation, eac.wContactLocation) ,
				wContactDateTime = ISNULL(tmp.wContactDateTime, eac.wContactDateTime) ,
				wContactContent = ISNULL(tmp.wContactContent, eac.wContactContent) ,
				wCurrCode = ISNULL(tmp.wCurrCode, eac.wCurrCode), 
				wExpenseAmt = ISNULL(tmp.wExpenseAmt, eac.wExpenseAmt), 
				wTeamShare = ISNULL(tmp.wTeamShare, eac.wTeamShare) ,
				wDeptShare = ISNULL(tmp.wDeptShare, eac.wDeptShare) ,
				wRemark = ISNULL(tmp.wRemark, eac.wRemark) ,
				wUpdBy = ISNULL(tmp.wUpdBy, eac.wUpdBy),
				wUpdDt = dbo.fnUTC8Now()
			FROM dbo.eAgentContact eac
			INNER JOIN #sDataSet tmp
				ON eac.RowID = tmp.RowID

		END
		ELSE IF @pActionType = 'D'
		BEGIN
			UPDATE eac
			SET wStatus = 'T',
				wUpdBy = ISNULL(tmp.wUpdBy, eac.wUpdBy),
				wUpdDt = dbo.fnUTC8Now()
			FROM dbo.eAgentContact eac
			INNER JOIN #sDataSet tmp
				ON eac.RowID = tmp.RowID

		END


		-- OP#16291:API : /ApiSUNMD/v1/GetAgentActivityByDate 針對目前的所有類型資料, 都需要有activityRowid 20180201
		IF	@pActionType <> 'I' BEGIN
			SELECT @sCreateDateTime = eac.wCurDateTime
				FROM dbo.eAgentContact eac
				INNER JOIN #sDataSet tmp
					ON eac.RowID = tmp.RowID
		END

		INSERT INTO @sChangeAgentContact
			        ( wAgentCodeIn ,
			          wLocationGrp ,
			          wFromType ,
			          wTableName ,
			          wTableRid ,
			          wStartDateTime ,
			          wEndDateTime ,
			          wStatus ,
			          wCreateDateTime ,
			          wCreateBy ,
			          wUpdBy ,
			          wUpdDt ,
			          RecordState
			        )
			SELECT wAgentCodeIn, 'mac01', 'MARY', 'eAgentContact', RowID, wContactDateTime, wContactDateTime,
					IIF(@pActionType = 'D','T','A'), @sCreateDateTime,0, wUpdBy, dbo.fnUTC8Now(), @pActionType
			FROM
				#sDataSet

		SELECT @sXMLStr = (SELECT clo.wAgentCodeIn, clo.wLocationGrp, clo.wFromType, clo.wTableName, clo.wTableRid, 
								  clo.wStartDateTime, clo.wEndDateTime, clo.wStatus, clo.wCreateDateTime, clo.wCreateBy,
								  clo.wUpdBy, clo.wUpdDt, clo.RecordState, 'spa.SetAgentContact' AS wCreateSrc
						   FROM @sChangeAgentContact clo
						   FOR XML RAW('Record'),ROOT('DataSet'))

		EXEC [spa].[SetProcessTripActionFlow] @sXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
		IF ISNULL(@pErrMsg,'') <> ''
		BEGIN
			RAISERROR(@pErrMsg, 11, 1);
		END


		-- Return RowID affected
		SELECT TOP 1 @pReturnRID = RowID
		FROM #sDataSet;

		SELECT RowID = RowID
		FROM #sDataSet

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
END

GO
