SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****71- mUsr ****/
CREATE PROCEDURE [spa].[UpdateLimoUsr]
	(
	--2019-12-13,OP#35774,權限加停用,停用加check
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
        --SET FMTONLY OFF;

		DECLARE
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@vNow DATETIME2,
			@sDocHandle INT;
		DECLARE	@sReturnRowID TABLE ( userId INT );

		DECLARE @vEmailContent NVARCHAR(MAX) = '',
				@vDummyTable XML = '',
				@vRecipients NVARCHAR(500);

	--	SELECT * FROM @sReturnRowID RETURN;

		SET @sBeginTranCount = @@trancount;

		SELECT
			@pErrCode = 0,
			@pErrMsg = '',
			@vNow = dbo.fnUTC8Now()

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	--  mUsr
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY userId ),
			*
		INTO
			#sDataSet
		FROM
			OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			userId INT
			);

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
		BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
			--IF @sBeginTranCount = 0
			--	BEGIN
			--		BEGIN TRAN;
			--	END;

			UPDATE liu SET 
				liu.status = 'LOCKED',
				liu.dateUpdated = @vNow
			FROM #sDataSet ds 
			INNER JOIN LSLimo.limoDb.limo.[User] AS liu ON ds.userId = liu.userId


			--IF @sBeginTranCount = 0
			--	AND @@trancount > 0
			--BEGIN
			--	COMMIT;
			--END;

			IF EXISTS(SELECT TOP 1 1 FROM #sDataSet) BEGIN
				SET @vEmailContent = N'<h3>Limo User Disable List</h3><p />';
				SET @vDummyTable = util.CreateHTMLTable((
									SELECT s.staffCd, liu.username, liu.adAccount
									FROM #sDataSet ds
									INNER JOIN LSLimo.limoDb.limo.[User] AS liu ON ds.userId = liu.userId
									INNER JOIN LSLimo.limoDb.limo.Staff AS s ON s.staffId = liu.staffId
									FOR XML RAW,ELEMENTS XSINIL));
				SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');
				SELECT @vRecipients = mst.wValue FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'LDAP_DISABLE_EMAIL'
			END

			IF @vEmailContent <> '' 
			EXEC msdb.dbo.sp_send_dbmail @profile_name = 'SUNCITY', 
									@recipients= @vRecipients,
									@subject = 'Limo User Disable',
									@body = @vEmailContent,
									@body_format = 'HTML';

			SELECT * FROM #sDataSet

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

			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
			--	BEGIN
			---- transaction created within this sp
			--		ROLLBACK;
			--	END;

		-- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		EXEC sp_xml_removedocument @sDocHandle;
	END;




GO
