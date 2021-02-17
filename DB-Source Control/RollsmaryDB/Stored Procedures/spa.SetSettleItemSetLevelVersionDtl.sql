SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleItemSetLevelVersionDtl]
(
	@pXML XML,
	@pMainCompNo INT,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64),
	@pReturnResultSet CHAR(1) = 'N',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSettleItemSetLevelVersionDtl', -- For RowID
	    @sBeginTranCount INT = 0,
		@sDocHandle INT,
		@sRecCount INT = 0,
		@sCurrIndex INT = 1,
		@sRowID BIGINT = 0,
		@sNow DATETIME2 = dbo.fnUTC8Now();
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eSettleItemSetLevelVersionDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetSettleItemSetLevelVersionDtl
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
		wSettleItemSetVersionRid BIGINT,
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT,
		wType VARCHAR(6),
		wIsShareGrp VARCHAR(1),
		wShareLevel INT,
		RecordState VARCHAR(1)
	);
 
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF EXISTS (
				SELECT 1
				FROM #sDataSet_SetSettleItemSetLevelVersionDtl
				WHERE RecordState = 'I'
				)
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetSettleItemSetLevelVersionDtl
			SET RowID = 0
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_SetSettleItemSetLevelVersionDtl

			WHILE @sCurrIndex <= @sRecCount
			BEGIN
				IF EXISTS (
						SELECT 1
						FROM #sDataSet_SetSettleItemSetLevelVersionDtl
						WHERE RecordState = 'I'
							AND wRowNum = @sCurrIndex
						)
				BEGIN
					EXEC spa.GetRowId @pMainCompNo,
						@sThisTableName,
						@sRowID OUTPUT

					UPDATE #sDataSet_SetSettleItemSetLevelVersionDtl
					SET RowID = @sRowID
					WHERE wRowNum = @sCurrIndex
				END

				SET @sCurrIndex = @sCurrIndex + 1;
			END

			INSERT INTO [dbo].[eSettleItemSetLevelVersionDtl]
			(
			    RowID,
			    wSettleItemSetVersionRid,
			    wAgentCodeIn,
			    wLvlAgentCodeIn,
			    wAgentLevel,
			    wType,
			    wIsShareGrp,
			    wShareLevel
			)
			SELECT RowID,
				   wSettleItemSetVersionRid,
				   wAgentCodeIn,
				   wLvlAgentCodeIn,
				   wAgentLevel,
				   wType,
				   wIsShareGrp,
				   wShareLevel
			FROM #sDataSet_SetSettleItemSetLevelVersionDtl
			WHERE RecordState = 'I';
		END;

		IF EXISTS (
				SELECT 1
				FROM #sDataSet_SetSettleItemSetLevelVersionDtl
				WHERE RecordState = 'U'
				)
		BEGIN
			UPDATE esislvd
			SET wSettleItemSetVersionRid = tmp.wSettleItemSetVersionRid,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wLvlAgentCodeIn = tmp.wLvlAgentCodeIn,
				wAgentLevel = tmp.wAgentLevel,
				wType = tmp.wType,
				wIsShareGrp = tmp.wIsShareGrp,
				wShareLevel = tmp.wShareLevel
			FROM [dbo].[eSettleItemSetLevelVersionDtl] esislvd
			INNER JOIN #sDataSet_SetSettleItemSetLevelVersionDtl tmp
				ON esislvd.RowID = tmp.RowID
			WHERE tmp.RecordState = 'U';
		END;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

		-- Return RowID List
		IF @pReturnResultSet = 'Y'
		BEGIN
			SELECT RowID
			FROM #sDataSet_SetSettleItemSetLevelVersionDtl;
		END;
			
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
		SET @sCatchErrorMessage = ERROR_MESSAGE();
		SET @xstate = XACT_STATE();
		SET @sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 70001;
		END;

		SET @pErrMsg = CONCAT (
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
		BEGIN
			IF @xstate <> 0
				ROLLBACK;

			-- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo,
				@pMainCompNo,
				@sProcedureName,
				@pErrMsg,
				@sRtnCodeLog OUTPUT,
				@sErrMessageLog OUTPUT;
		END;
		ELSE
			THROW;
	END CATCH;

	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetSettleItemSetLevelVersionDtl') IS NOT NULL
		DROP TABLE #sDataSet_SetSettleItemSetLevelVersionDtl;
END
GO
