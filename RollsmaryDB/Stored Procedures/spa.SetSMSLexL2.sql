SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****56- mSMSLexL2 ****/
CREATE PROCEDURE [spa].[SetSMSLexL2] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mSMSLexL2', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	--  mSMSLexL2
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wSMSLex2Id INT,
			wTemplateType VARCHAR(50),
			wLang VARCHAR(10),
			wRecipientType INT,
			wTemplateName VARCHAR(50),
			wPreCondition NVARCHAR(1000),
			wIfCondition NVARCHAR(1000),
			wIfTrueTemplateValue NVARCHAR(1000),
			wIfFalseTemplateValue NVARCHAR(1000),
			wL2FunctionCall NVARCHAR(500),
			wL3FormatCode NVARCHAR(100),
			wPostPrependText NVARCHAR(50),
			wPostAppendText NVARCHAR(50),
			wRemarks NVARCHAR(200),
			wIfTrueTemplateFunctionCall NVARCHAR(200),
			wIfFalseTemplateFunctionCall NVARCHAR(200),
			wFinalTemplateFunctionCall NVARCHAR(200)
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
				EXEC spa.GetRowId @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT

				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			-- MAIN Logic here, example here is inserting dataset to mSMSLexL2
			INSERT INTO [dbo].[mSMSLexL2] (
				RowID,
				wSMSLex2Id,
				wTemplateType,
				wLang,
				wRecipientType,
				wTemplateName,
				wPreCondition,
				wIfCondition,
				wIfTrueTemplateValue,
				wIfFalseTemplateValue,
				wL2FunctionCall,
				wL3FormatCode,
				wPostPrependText,
				wPostAppendText,
				wRemarks,
				wIfTrueTemplateFunctionCall,
				wIfFalseTemplateFunctionCall,
				wFinalTemplateFunctionCall
				)
			SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('mSMSLexL2','','N','N','N','') to get below string
				RowID,
				wSMSLex2Id,
				wTemplateType,
				wLang,
				wRecipientType,
				wTemplateName,
				wPreCondition,
				wIfCondition,
				wIfTrueTemplateValue,
				wIfFalseTemplateValue,
				wL2FunctionCall,
				wL3FormatCode,
				wPostPrependText,
				wPostAppendText,
				wRemarks,
				wIfTrueTemplateFunctionCall,
				wIfFalseTemplateFunctionCall,
				wFinalTemplateFunctionCall
			FROM #sDataSet
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE ct
			SET
				-- Can use dbo.fnGetAllFieldNameInTable('mSMSLexL2','','N','N','Y','tmp') to get below string
				wSMSLex2Id = tmp.wSMSLex2Id,
				wTemplateType = tmp.wTemplateType,
				wLang = tmp.wLang,
				wRecipientType = tmp.wRecipientType,
				wTemplateName = tmp.wTemplateName,
				wPreCondition = tmp.wPreCondition,
				wIfCondition = tmp.wIfCondition,
				wIfTrueTemplateValue = tmp.wIfTrueTemplateValue,
				wIfFalseTemplateValue = tmp.wIfFalseTemplateValue,
				wL2FunctionCall = tmp.wL2FunctionCall,
				wL3FormatCode = tmp.wL3FormatCode,
				wPostPrependText = tmp.wPostPrependText,
				wPostAppendText = tmp.wPostAppendText,
				wRemarks = tmp.wRemarks,
				wIfTrueTemplateFunctionCall = tmp.wIfTrueTemplateFunctionCall,
				wIfFalseTemplateFunctionCall = tmp.wIfFalseTemplateFunctionCall,
				wFinalTemplateFunctionCall = tmp.wFinalTemplateFunctionCall
			FROM [dbo].[mSMSLexL2] ct
			INNER JOIN #sDataSet tmp
				ON ct.RowID = tmp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN
			--DELETE [dbo].[mSMSLexL2] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
