SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlExt]
/*
	Description:
	************
	This SP is an integrated Set SP for inserting or updating dbo.CreditControlExt
	dbo.CreditControlExt carries 3 types of data, which are distinguished by RecType
	SPECCOMM         - 特批佣金差
	APPOINTMENT		 - 約見
	PENALTY          - 利息問題


	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	-- @pRecType		VARCHAR(20),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',

    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'CreditControlExt', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64), -- added on 28/08/2019
	@sMainCompNo INT = @pMainCompNo, -- added on 26/06/2019
	@sCrtBy BIGINT , -- added on 26/06/2019
    @sCrtDept VARCHAR(30),  -- added on 26/06/2019
	@pReturnRID BIGINT;


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditControlExt TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		InputDate			DATE,
		Content				NVARCHAR(2000),
		ContentType			VARCHAR(10),
		CurrCode			VARCHAR(3),
		Amount				NUMERIC(18,4),
		RecType				VARCHAR(20),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);

	-- insert baseJson and Json into temp tables 

	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
	TestMode,
	NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END



	INSERT INTO @vDataSet_SetCreditControlExt
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
		CrtTimestamp,
		AgentCodeIn,
        InputDate,
        Content,
        ContentType,
        CurrCode,
        Amount,
        RecType,
        RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID,
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		AgentCodeIn,
        InputDate,
        Content,
        ContentType,
        CurrCode,
        Amount,
        RecType,
        RecStatus,
		UpdBy,
		UpdDT,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CompNo INT '$.CompNo', 
		CageCodeIn VARCHAR(14) '$.CageCodeIn', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		AgentCodeIn	VARCHAR(14) '$.AgentCodeIn',
		InputDate	DATE '$.InputDate',
		Content		NVARCHAR(2000) '$.Content',
		ContentType		VARCHAR(10) '$.ContentType',
		CurrCode		VARCHAR(3) '$.CurrCode',
		Amount			NUMERIC(18,4) '$.Amount',
		RecType			VARCHAR(20) '$.RecType',
		RecStatus	CHAR(1) '$.RecStatus',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDT	DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
	)



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlExt))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditControlExt WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlExt
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    CrtTimestamp,
						AgentCodeIn,
						InputDate,
						Content,
						ContentType,
						CurrCode,
						Amount,
						RecType,
						RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT
						@sRowID,
						CompNo,
						CageCodeIn,
						@sUpdDt AS CrtTimestamp,
						AgentCodeIn,
						InputDate,
						Content,
						ContentType,
						CurrCode,
						Amount,
						RecType,
						RecStatus,
						UpdBy,
						@sUpdDt AS UpdDT

					FROM
						@vDataSet_SetCreditControlExt
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditControlExt SET RowID = @sRowID WHERE wRowNum = @sLoopStart

					-- TODO: call RollsMary.dbo.SetAgentRemarkHis for RecType = 'PENALTY' or 'SPECCOMM'
					-- 信貸管理V4 - 特批佣金差同步到戶口備註 logic OP# 33012
					------------------------------------------------------------------------------------------------------------------
					IF  (SELECT Rectype FROM @vDataSet_SetCreditControlExt WHERE wRowNum = @sLoopStart) IN ('SPECCOMM', 'PENALTY')  BEGIN

							SELECT  
								@sCrtBy = UpdBy					
                            FROM    @vDataSet_SetCreditControlExt
                            WHERE   wRowNum = @sLoopStart;

							 IF ISNULL(@sCrtBy, 0) > 0
                                SELECT  
									@sCrtDept = mu.wDept
                                FROM RollsMary.[dbo].[mUsr] mu
                                WHERE mu.RowID = @sCrtBy;

						
						DECLARE @sXML XML = N'';
						SET @sXML = (
							SELECT 
							0 AS RowID,
							vdscce.CompNo AS wCompNo,
							vdscce.CageCodeIn AS wCageCodeIn,
							vdscce.AgentCodeIn AS wAgentCodeIn,
							@sUpdDt AS wCurDateTime,
							NULL AS wForCompNo,
							vdscce.Content AS wRemark,
							'DEVELOP,IT,CENTRALCREDIT' AS wLocation,
							1 AS wImportance,
							@sCrtBy AS wCrtBy,
							N'' AS wUserLineGrp,
							'REMARK' AS wType,
							vdscce.UpdBy AS wUpdBy,
							@sUpdDt AS wUpdDt,
							@sCrtDept AS wCrtDept,
							'' AS wForFunction,
							'N' AS wIsIncludeSubLevel
							FROM
								@vDataSet_SetCreditControlExt vdscce
							WHERE 
								wRowNum = @sLoopStart
							FOR XML RAW('Record'), ROOT('DataSet')
						);

						-- this temp table is added to avoid returning the RowID from SetAgentRemarkHis. Instead, dbo.CreditControlExt's RowID is returned
						DECLARE @AgentRemarkHis TABLE (
							RowID BIGINT
						);
						INSERT INTO 
						@AgentRemarkHis (RowID)
						EXEC RollsMary.spa.SetAgentRemarkHis @sXML, 'I', @sMainCompNo , @sNonceToken , @pErrCode OUTPUT, @pErrMsg OUTPUT, @pReturnRID OUTPUT;
						
						IF @pErrCode > 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;	
					END
					-----------------------------------------------------------------------------------------------------------------------------------------

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlExt where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						cce
					SET
						InputDate = tmp.InputDate,
						Content = tmp.Content,
						ContentType = tmp.ContentType,
						CurrCode = tmp.CurrCode,
						Amount = tmp.Amount,
						RecType = tmp.RecType,
						RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt

					FROM dbo.CreditControlExt cce
					INNER JOIN @vDataSet_SetCreditControlExt tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cce.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlExt where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						cce
					SET
						
						RecStatus = 'T',
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt

					FROM dbo.CreditControlExt cce
					INNER JOIN @vDataSet_SetCreditControlExt tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cce.RowID
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditControlExt
		END

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



END
GO
