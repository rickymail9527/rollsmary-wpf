SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetTargetRolling] (
	--版面：會計報表>會計總表
	@pXML XML,
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml
	--DECLARE @sReturnRowID TABLE (
	--    RowID		BIGINT
	--)
	--select * from @sReturnRowID

	--DECLARE @RtnResult AS TABLE (
	--		RowID BIGINT,
	--		wYearMth VARCHAR(6),
	--		wCompNo INT,
	--		wCageCodeIn Varchar(14),
	--		wTargetAmt DECIMAL(18, 4),
	--		wStatus CHAR(1),
	--		wUpdBy BIGINT,
	--		wUpdDt DATETIME2(7)
	--		);

	--	SELECT *
	--	FROM @RtnResult;



	DECLARE @sThisTableName VARCHAR(50) = 'eTargetRolling', -- For RowID
		@sBeginTranCount INT = 0,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sLoopStart	INT = 1


	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	--  eTargetRolling
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_TargetRolling
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wYearMth VARCHAR(6),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wTargetAmt DECIMAL(18, 4),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			RecordState VARCHAR(1)
	)

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_TargetRolling))
			BEGIN

				IF (SELECT RecordState FROM #sDataSet_TargetRolling WHERE wRowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo,	@sThisTableName, @sRowID OUTPUT
				
					UPDATE #sDataSet_TargetRolling
					SET RowID = @sRowID
					WHERE wRowNum = @sLoopStart

					INSERT INTO [dbo].[eTargetRolling] (
						RowID,
						wYearMth,
						wCompNo,
						wCageCodeIn,
						wTargetAmt,
						wStatus,
						wUpdBy,
						wUpdDt
						)
					SELECT
						RowID,
						wYearMth,
						wCompNo,
						wCageCodeIn,
						wTargetAmt,
						wStatus,
						wUpdBy,
						dbo.fnUTC8Now()
					FROM #sDataSet_TargetRolling
					WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_TargetRolling where wRowNum = @sLoopStart) = 'U' BEGIN

					UPDATE etr
					SET
						-- Can use dbo.fnGetAllFieldNameInTable('mAgent','','N','N','Y','tmp') to get below string
						wYearMth = tmp.wYearMth,
						wCompNo = tmp.wCompNo,
						wCageCodeIn = tmp.wCageCodeIn,
						wTargetAmt = tmp.wTargetAmt,
						wStatus = tmp.wStatus,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = dbo.fnUTC8Now()
					FROM [dbo].[eTargetRolling] etr
					INNER JOIN #sDataSet_TargetRolling tmp
						ON etr.RowID = tmp.RowID
					where tmp.wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_TargetRolling where wRowNum = @sLoopStart) = 'D' BEGIN

					Update etr set etr.wStatus = 'T' 
					from eTargetRolling etr
					left join #sDataSet_TargetRolling tmp on tmp.RowID = etr.RowID
					where tmp.wRowNum = @sLoopStart

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet_TargetRolling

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

	IF OBJECT_ID('tempdb..#sDataSet_TargetRolling') IS NOT NULL 
		DROP TABLE #sDataSet_TargetRolling	
END
GO
