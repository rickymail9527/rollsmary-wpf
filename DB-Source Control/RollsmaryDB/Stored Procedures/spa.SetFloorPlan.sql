SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFloorPlan] (
	@pXML XML,
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mFloorPlan', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sLoopStart INT = 1,
		@sUpdDt DATETIME2 = dbo.fnUTC8Now()
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	--  mFloorPlan
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_SetFloorPlan
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wRefRID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wType VARCHAR(50),
			wName VARCHAR(50),
			wLeft INT,
			wTop INT,
			wRotation INT,
			wStatus VARCHAR(10),
			wWidth INT,
			wHeight INT,
			wUpdBy BIGINT,
			wUpdDt DATETIME2,
			wSeatID INT,
			wSeatLeft INT,
			wSeatTop INT,
			RecordState VARCHAR(1)
			)

	-- Get param from select dbo.fnGetAllFieldNameInTable('mFloorPlan','','Y','N','N','')
	-- better don't put everything within try, for example
	-- getting mSysTable value
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		SET @sLoopStart = 1

		WHILE (
				@sLoopStart <= (
					SELECT COUNT(*)
					FROM #sDataSet_SetFloorPlan
					)
				)
		BEGIN
			IF (
					SELECT RecordState
					FROM #sDataSet_SetFloorPlan
					WHERE wRowNum = @sLoopStart
					) = 'I'
			BEGIN
				EXEC spa.GetRowId @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT

				IF(SELECT wType FROM #sDataSet_SetFloorPlan WHERE wRowNum = @sLoopStart) = 'PLACE_TABLE'
				BEGIN
					--2018-07-12 OP#20487,保存不了的bug是因為出現重複數據，
					IF(SELECT COUNT(1) FROM [dbo].[mFloorPlan] mfp INNER JOIN #sDataSet_SetFloorPlan tmp ON tmp.wRowNum = @sLoopStart AND mfp.wRefRID = tmp.wRefRID AND mfp.wType = tmp.wType) = 0
					BEGIN
						INSERT INTO dbo.mFloorPlan (
							--RowID,
							wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wLeft,
							wTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							wUpdDt,
							wObjectId
						)
						SELECT wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wLeft,
							wTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							@sUpdDt,
							NULL
						FROM #sDataSet_SetFloorPlan
						WHERE wRowNum = @sLoopStart
					END
					ELSE
					BEGIN
						UPDATE mfp
						SET
							-- Can use select dbo.fnGetAllFieldNameInTable('mFloorPlan','','N','N','Y','tmp') to get below string
							--RowID = tmp.RowID,
							wRefRID = tmp.wRefRID,
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wType = tmp.wType,
							wName = tmp.wName,
							wLeft = tmp.wLeft,
							wTop = tmp.wTop,
							wRotation = tmp.wRotation,
							wStatus = tmp.wStatus,
							wWidth = tmp.wWidth,
							wHeight = tmp.wHeight,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = @sUpdDt,
							wObjectId = NULL
						FROM [dbo].[mFloorPlan] mfp
						INNER JOIN #sDataSet_SetFloorPlan tmp
							ON tmp.wRowNum = @sLoopStart
								AND mfp.wRefRID = tmp.wRefRID
								AND mfp.wType = tmp.wType
						WHERE mfp.wType = 'PLACE_TABLE'
					END
					
				END

				IF(SELECT wType FROM #sDataSet_SetFloorPlan WHERE wRowNum = @sLoopStart) = 'PLACE_SEAT'
				BEGIN
					IF(SELECT COUNT(1) FROM [dbo].[mFloorPlan] mfp INNER JOIN #sDataSet_SetFloorPlan tmp ON tmp.wRowNum = @sLoopStart AND mfp.wRefRID = tmp.wRefRID AND mfp.wObjectId = tmp.wSeatID AND mfp.wType = tmp.wType) = 0
					BEGIN
						INSERT INTO dbo.mFloorPlan (
							--RowID,
							wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wLeft,
							wTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							wUpdDt,
							wObjectId
							)
						SELECT wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wSeatLeft,
							wSeatTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							@sUpdDt,
							wSeatID
						FROM #sDataSet_SetFloorPlan
						WHERE wRowNum = @sLoopStart
					END
					ELSE
					BEGIN
						UPDATE mfp
						SET
							-- Can use select dbo.fnGetAllFieldNameInTable('mFloorPlan','','N','N','Y','tmp') to get below string
							--RowID = tmp.RowID,
							wRefRID = tmp.wRefRID,
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wType = tmp.wType,
							wName = tmp.wName,
							wLeft = tmp.wSeatLeft,
							wTop = tmp.wSeatTop,
							wRotation = tmp.wRotation,
							wStatus = tmp.wStatus,
							wWidth = tmp.wWidth,
							wHeight = tmp.wHeight,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = @sUpdDt,
							wObjectId = wSeatID
						FROM [dbo].[mFloorPlan] mfp
						INNER JOIN #sDataSet_SetFloorPlan tmp
							ON tmp.wRowNum = @sLoopStart
								AND mfp.wRefRID = tmp.wRefRID
								AND mfp.wObjectId = tmp.wSeatID
								AND mfp.wType = tmp.wType
						WHERE mfp.wType = 'PLACE_SEAT'
					END
				END
			END
			ELSE IF (
					SELECT RecordState
					FROM #sDataSet_SetFloorPlan
					WHERE wRowNum = @sLoopStart
					) = 'U'
			BEGIN
				-- Comment field(s) not allow to update
				-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
				IF(SELECT wType FROM #sDataSet_SetFloorPlan WHERE wRowNum = @sLoopStart) = 'PLACE_TABLE'
				BEGIN
					UPDATE mfp
					SET
						-- Can use select dbo.fnGetAllFieldNameInTable('mFloorPlan','','N','N','Y','tmp') to get below string
						--RowID = tmp.RowID,
						wRefRID = tmp.wRefRID,
						wCompNo = tmp.wCompNo,
						wCageCodeIn = tmp.wCageCodeIn,
						wType = tmp.wType,
						wName = tmp.wName,
						wLeft = tmp.wLeft,
						wTop = tmp.wTop,
						wRotation = tmp.wRotation,
						wStatus = tmp.wStatus,
						wWidth = tmp.wWidth,
						wHeight = tmp.wHeight,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = @sUpdDt,
						wObjectId = NULL
					FROM [dbo].[mFloorPlan] mfp
					INNER JOIN #sDataSet_SetFloorPlan tmp
						ON tmp.wRowNum = @sLoopStart
							AND mfp.RowID = tmp.RowID
				END

				IF(SELECT wType FROM #sDataSet_SetFloorPlan WHERE wRowNum = @sLoopStart) = 'PLACE_SEAT'
				BEGIN
					IF(SELECT COUNT(1) FROM [dbo].[mFloorPlan] mfp INNER JOIN #sDataSet_SetFloorPlan tmp ON tmp.wRowNum = @sLoopStart AND mfp.wRefRID = tmp.wRefRID AND mfp.wObjectId = tmp.wSeatID AND mfp.wType = tmp.wType) > 0
						UPDATE mfp
						SET
							-- Can use select dbo.fnGetAllFieldNameInTable('mFloorPlan','','N','N','Y','tmp') to get below string
							--RowID = tmp.RowID,
							wRefRID = tmp.wRefRID,
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wType = tmp.wType,
							wName = tmp.wName,
							wLeft = tmp.wSeatLeft,
							wTop = tmp.wSeatTop,
							wRotation = tmp.wRotation,
							wStatus = tmp.wStatus,
							wWidth = tmp.wWidth,
							wHeight = tmp.wHeight,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = @sUpdDt,
							wObjectId = wSeatID
						FROM [dbo].[mFloorPlan] mfp
						INNER JOIN #sDataSet_SetFloorPlan tmp
							ON tmp.wRowNum = @sLoopStart
								AND mfp.wRefRID = tmp.wRefRID
								AND mfp.wObjectId = tmp.wSeatID
						WHERE mfp.wType = 'PLACE_SEAT'
					ELSE
					BEGIN
						--如果不存在對應wSeatID的坐標,插入一条wType為PLACE_SEAT的数据
						INSERT INTO dbo.mFloorPlan (
							--RowID,
							wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wLeft,
							wTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							wUpdDt,
							wObjectId
							)
						SELECT wRefRID,
							wCompNo,
							wCageCodeIn,
							wType,
							wName,
							wSeatLeft,
							wSeatTop,
							wRotation,
							wStatus,
							wWidth,
							wHeight,
							wUpdBy,
							@sUpdDt,
							wSeatID
						FROM #sDataSet_SetFloorPlan
						WHERE wRowNum = @sLoopStart
                    END
						
				END
			END
			ELSE IF (
					SELECT RecordState
					FROM #sDataSet_SetFloorPlan
					WHERE wRowNum = @sLoopStart
					) = 'D'
			BEGIN
				DELETE mfp
				FROM [dbo].[mFloorPlan] mfp
				INNER JOIN #sDataSet_SetFloorPlan tmp
					ON tmp.wRowNum = @sLoopStart
						AND mfp.RowID = tmp.RowID

				IF(SELECT wType FROM #sDataSet_SetFloorPlan WHERE wRowNum = @sLoopStart) = 'PLACE_TABLE'
				BEGIN
					DELETE mfp
					FROM [dbo].[mFloorPlan] mfp
					INNER JOIN #sDataSet_SetFloorPlan tmp
						ON tmp.wRowNum = @sLoopStart
							AND mfp.wRefRID = tmp.wRefRID
							--AND mfp.wObjectId = tmp.wSeatID  --2018-07-12 刪了PLACE_TABLE的話，所有相同wRefRID的PLACE_SEAT都要刪
					WHERE mfp.wType = 'PLACE_SEAT'
				END
			END

			SET @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		SELECT RowID = RowID
		FROM #sDataSet_SetFloorPlan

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
