SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mAgentFollow ****/
CREATE PROCEDURE [spa].[SetAgentFollowInfo] (
	/*
		版面: 代理跟進記錄
	*/
	@pXML XML,
	@pXMLDtl XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mAgentFollow', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sUpdDt DATETIME2 = dbo.fnUTC8Now();
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	-- For dbml 
	/*
	SELECT RowID 
	FROM @sReturnRowID
	--*/

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  mAgentFollow
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		wTempRowID = RowID,
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wDeptRid BIGINT,
			wDepartmentCode VARCHAR(30),
			wTeamRid BIGINT,
            wUserLineGrp NVARCHAR(10),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			RecordState CHAR
			)
	
	EXEC sys.sp_xml_removedocument @sDocHandle  

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDtl
	--  mAgentFollowDtl
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDtlDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentFollowRid VARCHAR(14),
			wUsrRid BIGINT,
			wStatus VARCHAR(30),
			wUpdBy BIGINT,
			wIsMainInCharge CHAR(1),
			RecordState CHAR
			)
			
	EXEC sys.sp_xml_removedocument @sDocHandle  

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
			---------------------------------------------------------
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet
			WHERE RecordState = 'I'

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo, 'mAgentFollow', @sRowID OUTPUT
				
				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex 

				SET @sRuningIndex = @sRuningIndex + 1;
			END
			--Insert into mAgentFollow
			INSERT INTO dbo.mAgentFollow
			        ( [RowID] ,
			          [wCurDateTime] ,
			          [wAgentCodeIn] ,
			          [wDeptRid] ,
			          [wTeamRid] ,
					  [wStatus],
			          [wUpdBy] ,
			          [wUpdDt],
					  [wYearMth],
					  [wOrgRID]
			        )
			SELECT s.RowID,
				@sUpdDt,
				s.wAgentCodeIn,
				s.wDeptRid,
				s.wTeamRid,
				s.wStatus,
				@pUpdBy,
				@sUpdDt,
				'',
				s.RowID
			FROM #sDataSet s
			WHERE s.RecordState = 'I'
				AND s.wTempRowID NOT IN ( -- Exclude duplicate record
					SELECT a.wTempRowID
					FROM (
						SELECT wTempRowID, ROW_NUMBER() OVER ( PARTITION BY wAgentCodeIn, wTeamRid ORDER BY wTempRowID ) AS [ItemNumber]
						FROM #sDataSet
						) a
					WHERE a.ItemNumber > 1
				)

			---------------------------------------------------------
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*)
			FROM #sDtlDataSet
			WHERE RecordState = 'I'

			SET @sRuningIndex = 1

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo, 'mAgentFollowDtl', @sRowID OUTPUT

				UPDATE #sDtlDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex 

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			-- New record
			UPDATE sd
			SET sd.wAgentFollowRid = s.RowID
			FROM #sDtlDataSet sd
			INNER JOIN #sDataSet s
				ON sd.wAgentFollowRid = s.wTempRowID

			--Insert into mAgentFollowDtl
			INSERT INTO dbo.mAgentFollowDtl
					( [RowID],
					  [wAgentFollowRid],
					  [wUsrRid],
					  [wStatus],
					  [wUpdBy],
					  [wUpdDt],
					  [wYearMth],
					  [wOrgRID],
					  [wIsMainInCharge] )			
			SELECT [RowID] ,
			       [wAgentFollowRid] ,
			       [wUsrRid] ,
			       [wStatus] ,
			       @pUpdBy,
				   @sUpdDt,
				   '',
				   [RowID],
				   wIsMainInCharge
			FROM #sDtlDataSet
			WHERE RecordState = 'I'
				AND wAgentFollowRid NOT IN ( -- Exclude duplicate record
					SELECT a.wTempRowID
					FROM (
						SELECT wTempRowID, ROW_NUMBER() OVER ( PARTITION BY wAgentCodeIn, wTeamRid ORDER BY wTempRowID ) AS [ItemNumber]
						FROM #sDataSet
						) a
					WHERE a.ItemNumber > 1
				)

			-- UPDATE record
			UPDATE mafd
			SET mafd.wAgentFollowRid = tmp.wAgentFollowRid,
				mafd.wUsrRid = tmp.wUsrRid,
				mafd.wStatus = tmp.wStatus,
				mafd.wIsMainInCharge = tmp.wIsMainInCharge,
				mafd.wUpdBy = @pUpdBy,
				mafd.wUpdDt = @sUpdDt
			FROM dbo.mAgentFollowDtl mafd
			INNER JOIN #sDtlDataSet tmp
				ON tmp.RowID = mafd.RowID
			WHERE tmp.RecordState = 'U';
					
			
			---------------------------------------------------------
			-- UPDATE Status
			UPDATE maf
			SET maf.wStatus = 'T',
				maf.wUpdBy = @pUpdBy,
				maf.wUpdDt = @sUpdDt
			--SELECT * 
			FROM dbo.mAgentFollow maf
			INNER JOIN #sDataSet s
				ON maf.RowID = s.RowID
			WHERE s.RecordState = 'D'

			UPDATE mafd
			SET mafd.wStatus = 'T', 
				mafd.wIsMainInCharge = 'N',
				mafd.wUpdBy = @pUpdBy,
				mafd.wUpdDt = @sUpdDt
			--SELECT * 
			FROM dbo.mAgentFollowDtl mafd
			INNER JOIN #sDtlDataSet sd
				ON mafd.RowID = sd.RowID
			WHERE sd.RecordState = 'D'

			SELECT maf.RowID, count(mafd.RowID) AS wActiveCount
			INTO #tmpCountLst
			FROM #sDtlDataSet sdds
			INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
			LEFT JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
			WHERE sdds.RecordState = 'D'
			GROUP BY maf.RowID

			UPDATE maf SET 
				maf.wStatus = 'T',
				maf.wUpdBy = @pUpdBy,
				maf.wUpdDt = @sUpdDt
			FROM #tmpCountLst tcl
			INNER JOIN dbo.mAgentFollow maf ON maf.RowID = tcl.RowID
			WHERE tcl.wActiveCount < 1
		END

		-- Return RowID affected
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

	IF OBJECT_ID('tempdb..#tmpCountLst') IS NOT NULL
	DROP TABLE #tmpCountLst
END

GO
