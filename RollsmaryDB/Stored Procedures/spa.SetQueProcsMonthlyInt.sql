SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsMonthlyInt]
	/*
		版面: 月息派發管理
	*/
	@pXML XML,
	@pCageCodeIn VARCHAR(14),
	@pCompNo INT,
	@pInputDate DATETIME,
	@pInputShift VARCHAR(1) = '',
	@pPeriodCodeIn NVARCHAR(14) = '',
	@pCounter NVARCHAR(2) = '1',
	@pLineGrp NVARCHAR(10),
	@pIsMonthlySendInterest BIT,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64) = '',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
AS
	BEGIN
		DECLARE
			@sRowID BIGINT = 0,
			@vUserId BIGINT,
			@vDocHandle INT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(MAX),
			@pProcsType VARCHAR(50) = 'MONTHLYINT';

		--DECLARE @rtn TABLE
		--(
		--	RowId INT
		--);

		--SELECT @sRowID AS RowId; RETURN;

		BEGIN TRY
			SELECT TOP 1
				@vUserId = RowID
			FROM
				mUsr
			WHERE
				wUsrId = 'SYSTEM';

			--EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
			--DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
			--FOR
			--	SELECT
			--		*
			--	FROM
			--		OPENXML (@vDocHandle, 'DataSet/Record', 1)
			--		WITH (

			--			wXML XML '@pXML', 
			--			wCageCodeIn VARCHAR(14) '@pCageCodeIn',
			--			wCompNo INT '@pCompNo',
			--			wInputDate DATETIME '@pInputDate',
			--			wInputShift VARCHAR(1) '@pInputShift',
			--			wPeriodCodeIn NVARCHAR(14) '@pPeriodCodeIn',
			--			wCounter NVARCHAR(2) '@pCounter',
			--			wLineGrp NVARCHAR(10) '@pLineGrp',
			--			wIsMonthlySendInterest BIT '@pIsMonthlySendInterest',
			--			wActionType CHAR(1) '@pActionType', -- I/U/D
			--			wMainCompNo INT '@pMainCompNo',
			--			wMainCageCodeIn VARCHAR(14) '@pMainCageCodeIn',
			--			wMainCounter VARCHAR(2) '@pMainCounter',
			--			wNonceToken VARCHAR(64) '@pNonceToken'

			--		);

			--OPEN vRecCursor;
			--FETCH NEXT FROM vRecCursor
			--INTO @pXML, @pCageCodeIn, @pCompNo, @pInputDate, @pInputShift, @pPeriodCodeIn, @pCounter, @pLineGrp, @pIsMonthlySendInterest, @pActionType,
			--	@pMainCompNo, @pMainCageCodeIn, @pMainCounter, @pNonceToken;
			--CLOSE vRecCursor;
			--DEALLOCATE vRecCursor;


			SET @vSpName = 'spa.SetProcessMonthlyInterest';

			SET @vSpParam = N'@pXML=N''' + CAST(@pXML AS NVARCHAR(MAX)) + '''';
				
			SET @vSpParam = @vSpParam + N', @pCageCodeIn=''' + @pCageCodeIn + '''';
				
			SET @vSpParam = @vSpParam + N', @pCompNo=' + CAST(@pCompNo AS VARCHAR(20));
				
			SET @vSpParam = @vSpParam + N', @pInputDate=''' + CAST(@pInputDate AS VARCHAR(19)) + '''';
				
			SET @vSpParam = @vSpParam + N', @pInputShift=''' + @pInputShift + '''';
				
			SET @vSpParam = @vSpParam + N', @pCounter=''' + @pCounter + '''';
				
			SET @vSpParam = @vSpParam + N', @pLineGrp=''' + @pLineGrp + '''';
				
			SET @vSpParam = @vSpParam + N', @pIsMonthlySendInterest=' + CAST(@pIsMonthlySendInterest AS VARCHAR(1));
				
			SET @vSpParam = @vSpParam + N', @pActionType=''' + @pActionType + '''';
				
			SET @vSpParam = @vSpParam + N', @pMainCompNo=''' + CAST(@pMainCompNo AS VARCHAR(20)) + '''';
				
			SET @vSpParam = @vSpParam + N', @pMainCageCodeIn=''' + @pMainCageCodeIn + '''';
				
			SET @vSpParam = @vSpParam + N', @pMainCounter=''' + @pMainCounter + '''';
				
			SET @vSpParam = @vSpParam + N', @pNonceToken=''' + ISNULL(@pNonceToken, '') + '''';
				
			SET @vSpParam = @vSpParam + ', @pRtnGuid=@pRtnGuid OUTPUT' + ', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
				', @pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

			EXEC spa.GetRowID @pMainCompNo, 'eQueProcs', @sRowID OUTPUT;

			INSERT	INTO eQueProcs
					( RowID,
					  wCompNo,
					  wProcsType,
					  wSpName,
					  wSpParam,
					  wStatus,
					  wCrtBy,
					  wCrtDt,
					  wUpdBy,
					  wUpdDt )
			VALUES
					( @sRowID,
					  @pMainCompNo,
					  @pProcsType,
					  @vSpName,
					  @vSpParam,
					  'O',
					  @vUserId,
					  GETDATE(),
					  NULL,
					  GETDATE() );

			SELECT
				@sRowID AS RowID;

			SET @pErrCode = 0;
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);

			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);

			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(VARCHAR, ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		--EXEC sp_xml_removedocument @vDocHandle;

	END;

GO
