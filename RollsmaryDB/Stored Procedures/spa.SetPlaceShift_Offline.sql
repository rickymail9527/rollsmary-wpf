SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/****3- ePlaceShift ****/
CREATE PROCEDURE [spa].[SetPlaceShift_Offline] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pOfflineRIDMappingXML XML OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	-->>>>For dbml
	--DECLARE @sRtn bigint
	--SELECT @sRtn
	--return
	--<<<<
	DECLARE @sThisTableName VARCHAR(50) = 'ePlaceShift', -- For RowID		
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@dXmlCompNo INT = 0,
		@dXmlRowId BIGINT,
		@dLineGrp AS NVARCHAR(10),
		@sFirstRecCount INT = 0,
		@sFirstRuningIndex INT = 1,
		@vXML XML
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	CREATE TABLE #sDataSet_OfflineRIDMapping (
		RowID BIGINT ,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
		wTableName VARCHAR(50) ,
		wOfflineRID BIGINT ,
		wMappingStr VARCHAR(50) ,
		wOnlineRID BIGINT ,
		wIsDeleted CHAR(1)
	);

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	--  ePlaceShift
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wDate DATE,
			wEndDateTime DATETIME2(7),
			wComplete SMALLINT,
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7)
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
				EXEC spa.GetRowId_Offline @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT

				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			-- MAIN Logic here, example here is inserting dataset to ePlaceShift
			INSERT INTO [dbo].[ePlaceShift] (
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wEndDateTime,
				wComplete,
				wUpdBy,
				wUpdDt
				)
			SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('ePlaceShift','','N','N','N','') to get below string
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wEndDateTime,
				wComplete,
				wUpdBy,
				wUpdDt
			FROM #sDataSet

			--Offline Tran Dtl Row Mapping
			INSERT INTO #sDataSet_OfflineRIDMapping
			(
			    RowID,
			    wHeadTranDtlRID ,
				wTailTranDtlRID ,
			    wTableName,
			    wOfflineRID,
			    wMappingStr,
			    wOnlineRID,
			    wIsDeleted
			)
			SELECT	0,
					0,
					0,
					'ePlaceShift',
					RowID,
					CAST(RowID AS VARCHAR(50)),
					0,
					'Y'
			FROM #sDataSet;
			--End Offline Tran Dtl Row Mapping
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE ct
			SET
				-- Can use dbo.fnGetAllFieldNameInTable('ePlaceShift','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo,
				wCageCodeIn = tmp.wCageCodeIn,
				wDate = tmp.wDate,
				wEndDateTime = tmp.wEndDateTime,
				wComplete = tmp.wComplete,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt
			FROM [dbo].[ePlaceShift] ct
			INNER JOIN #sDataSet tmp
				ON ct.RowID = tmp.RowID
		END

		IF @pActionType IN ('I', 'U', 'D')
		BEGIN
			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet

			SET @sRuningIndex = 1;

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SELECT @dXmlCompNo = wCompNo,
					@dXmlRowId = RowID
				FROM #sDataSet
				WHERE wRowNum = @sRuningIndex;

				SELECT wFirstRowNum = ROW_NUMBER() OVER (
						ORDER BY RowID
						),
					wLineGrp
				INTO #sLineGrp
				FROM [dbo].[mCompanyLineGrp]
				WHERE wExpireYearMth = ''
					AND wLineGrp != ''
					AND wCompNo = @dXmlCompNo;

				SELECT @sFirstRecCount = COUNT(*)
				FROM #sLineGrp

				SET @sFirstRuningIndex = 1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				WHILE @sFirstRuningIndex <= @sFirstRecCount
				BEGIN
				    SET @dSyncUrl = NULL;
					SELECT @dLineGrp = wLineGrp
					FROM #sLineGrp
					WHERE wFirstRowNum = @sFirstRuningIndex;

					--EXEC spa.SynRecToOthLineGrp
					--(
					/*
						@pCompMainNo	 = @pMainCompNo,
						@pTableName		 = 'ePlaceShift',
						@pRowId			 = @dXmlRowId,
						@pActionType	 = @pActionType, -- I/U/D
						@pAgentLineGrp	 = @dLineGrp,
						@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
						@pIsPostNow		 = 0,
						@pErrCode		 = @pErrCode OUTPUT,
						@pErrMsg		 = @pErrMsg OUTPUT
						*/
					--)
					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dLineGrp;
					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML = (
								SELECT @pMainCompNo AS pCompMainNo,
									'ePlaceShift' AS pTableName,
									@dXmlRowId AS pRowId,
									@pActionType AS pActionType,
									@dLineGrp AS pAgentLineGrp,
									'DEFAULT' AS pSyncType,
									0 AS pIsPostNow
								FOR XML RAW('Record'),
									ROOT('DataSet')
								)

						EXEC [spa].[SetQueProcs] 'SYOTHGRP',
							@vXML,
							@pErrCode OUTPUT,
							@pErrMsg OUTPUT
					END

					SET @sFirstRuningIndex = @sFirstRuningIndex + 1;
				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			DROP TABLE #sLineGrp;

			IF @pErrCode <> 0
				RAISERROR (
						@pErrMsg,
						16,
						1
						);
		END

		IF @pActionType = 'D'
		BEGIN
			--DELETE [dbo].[ePlaceShift] WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;

			RAISERROR (
					'Deleted operation is not allowed',
					16,
					1
					);
		END

		-- Return RowID affected
		SELECT RowID = RowID
		FROM #sDataSet

		-- Start Offline Tran Dtl Row Mapping Output 20180424
		SET @pOfflineRIDMappingXML = (
			SELECT sdsorm.RowID ,
					sdsorm.wHeadTranDtlRID ,
					sdsorm.wTailTranDtlRID ,
					sdsorm.wTableName ,
					sdsorm.wOfflineRID ,
					sdsorm.wMappingStr ,
					sdsorm.wOnlineRID ,
					sdsorm.wIsDeleted
			FROM #sDataSet_OfflineRIDMapping sdsorm
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		-- End Offline Tran Dtl Row Mapping Output 20180424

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

	IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
		DROP TABLE #sDataSet_OfflineRIDMapping	
END


GO
