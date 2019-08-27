SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	系統 -> 集團SMS發送管理
*/
CREATE PROCEDURE [spq].[GetSpecialSMSWorkLst] (
	 @pDate AS DATE,
	 @pStatus AS VARCHAR(1),
	 @pIsGen AS VARCHAR(1) = 'N',
	 @pMainCompNo AS INT,
	 @pUpdby AS BIGINT,
	 @pSetRowIDs AS VARCHAR(200) = NULL,
	 @pSort AS VARCHAR(20),
	 @pPageNum AS INT,
	 @pPageSize AS INT,
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	SET NOCOUNT ON;
	SET FMTONLY OFF;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSpecialSMS VARCHAR(1);

		SET @sTable = 'eSpecialSMS';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialSMS OUTPUT;	--varchar(1)

	DECLARE	@sSetRowIDList TABLE (
		 RowID BIGINT PRIMARY KEY
					  NOT NULL
		);

	DECLARE	@sRowIDList TABLE (
		 RowID BIGINT PRIMARY KEY
					  NOT NULL
		);

	DECLARE
		@sBeginTranCount INT = 0,
		@sLoopStart INT = 1,
		@sSpName VARCHAR(100),
		@sSpParam NVARCHAR(MAX),
		@sSqlStr NVARCHAR(MAX);

	SET @pStatus = ISNULL(@pStatus, '');
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
		--default sorting
    
	IF @pIsGen = 'Y'
		BEGIN
			INSERT	INTO @sSetRowIDList
			SELECT DISTINCT
				item
			FROM
				dbo.fnSplit(@pSetRowIDs, ',');

			SELECT
				wRowNum = ROW_NUMBER() OVER ( ORDER BY msss.RowID ),
				msss.RowID,
				msss.wTemplateType,
				msss.wSMSType,
				msss.wSMSGrp,
				msss.wUserType,
				msss.wSpName,
				msss.wSpParam,
				msss.wStatus,
				msss.wSeq,
				msss.wDesc
			INTO
				#ToDoList
			FROM
				dbo.mSpecialSMSSet AS msss
				INNER JOIN @sSetRowIDList AS ssril ON ssril.RowID = msss.RowID
			WHERE
				msss.wSpName <> '';

			SET @sBeginTranCount = @@trancount;

			BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
				IF @sBeginTranCount = 0
					BEGIN
						BEGIN TRAN;
					END;

				WHILE ( @sLoopStart <= (
										 SELECT
											COUNT(*)
										 FROM
											#ToDoList
									   ) )
					BEGIN
						SELECT
							@sSpName = tdl.wSpName,
							@sSpParam = tdl.wSpParam
						FROM
							#ToDoList AS tdl
						WHERE
							tdl.wRowNum = @sLoopStart;

						SET @sSqlStr = N'EXEC ' + @sSpName + N' ' + @sSpParam;

						INSERT	INTO @sRowIDList
								EXEC sp_executesql @sSqlStr,
									N'@pDate AS DATE, @pMainCompNo AS INT, @pUpdby AS BIGINT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
									@pDate = @pDate, @pMainCompNo = @pMainCompNo, @pUpdby = @pUpdby, @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

						IF @pErrCode <> 0
							BEGIN
								RAISERROR(@pErrMsg, 16, 1);
							END;

						SET @sLoopStart = @sLoopStart + 1;
					END;

				IF @sBeginTranCount = 0
					AND @@trancount > 0
					BEGIN
						COMMIT;
					END;
			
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
					BEGIN
				-- transaction created within this sp
						ROLLBACK;
					END;
	        
	        -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END CATCH;
		END;

	IF @pPageSize <= 0
		SET @pPageSize = 0;
	
	WITH	 cteAllSpecialSMS 
			AS (
				SELECT RowID, wDate, wSMSType, wSMSGrp, wUserType, wAgentCodeIn, wMessage, wSendDateTime, wStatus, wUpdBy,
				wUpdDt, wCurrDateTime
				FROM dbo.eSpecialSMS AS ess WITH (nolock)
				UNION ALL
				SELECT RowID, wDate, wSMSType, wSMSGrp, wUserType, wAgentCodeIn, wMessage, wSendDateTime, wStatus, wUpdBy,
				wUpdDt, wCurrDateTime 
				FROM arch.vwSpecialSMS AS vss WITH (nolock) WHERE @sUseArchSpecialSMS = 'Y'
				),
			cteSpecialSMSLst
			  AS (
				   SELECT
					ess.RowID,
					ess.wDate,
					ess.wSMSType,
					ess.wSMSGrp,
					ess.wUserType,
					ess.wAgentCodeIn,
					ess.wMessage,
					ess.wSendDateTime,
					ess.wStatus,
					ess.wUpdBy,
					ess.wUpdDt,
					ess.wCurrDateTime
				   FROM
					cteAllSpecialSMS AS ess
				   WHERE
					ess.wStatus <> 'T'
					AND ess.wDate = @pDate
				 ),
			cteData
			  AS (
				   SELECT
					ISNULL(cssl.RowID, 0) AS RowID,
					msss.RowID AS SetRowID,
					msss.wTemplateType,
					msss.wSMSType,
					msss.wSMSGrp,
					msss.wUserType,
					msss.wSpName,
					msss.wSpParam,
					msss.wSeq,
					msss.wDesc,
					cssl.wMessage,
					cssl.wSendDateTime,
					cssl.wStatus,
					cssl.wUpdBy,
					cssl.wUpdDt,
					cssl.wCurrDateTime
				   FROM
					dbo.mSpecialSMSSet AS msss
					LEFT JOIN cteSpecialSMSLst cssl ON cssl.wSMSGrp = msss.wSMSGrp
													   AND cssl.wSMSType = msss.wSMSType
													   AND cssl.wUserType = msss.wUserType
				   WHERE
					msss.wStatus = 'A'
					AND ( @pStatus = ''
						  OR cssl.wStatus = @pStatus )
				 ),
			cteCnt
			  AS (
				   SELECT
					COUNT(cd.wSMSGrp) AS wRecordCount
				   FROM
					cteData cd
				 )
		SELECT
			*
		FROM
			cteData cd,
			cteCnt cc
		ORDER BY
			cd.wSeq
			OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;

	IF OBJECT_ID('#ToDoList') IS NOT NULL
		DROP TABLE #ToDoList;


GO
