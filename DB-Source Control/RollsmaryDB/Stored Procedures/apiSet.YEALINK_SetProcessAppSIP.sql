SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[YEALINK_SetProcessAppSIP]
(
	/*
		版面：OP#21393，加入網絡撥號功能及APPS狀態， API登記AGENT網絡電話
	*/
	@pXML		    XML,
	@pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mAppSIP', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sActionType			CHAR(1),
		@sXMLStr				NVARCHAR(MAX),
		@sMainCompNo			INT = 10,
		@sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	-- RETURN 0;

	DECLARE @sChangeLimoOrder TABLE(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wFromType VARCHAR(10),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wStatus CHAR(1),
		wCreateDateTime DATETIME2(7),
		wCreateBy BIGINT,
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		RecordState VARCHAR(1)
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eLimoOrder
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SetProcessAppSIP
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wAgentCodeIn VARCHAR(14), wDialCode VARCHAR(5), wTel VARCHAR(20), wAppCode VARCHAR(20),wSIPNumber VARCHAR(25), wUpdDt DATETIME2(7), wRecordState VARCHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_SetProcessAppSIP
				  WHERE ISNULL(wAgentCodeIn,'') = '' OR 
						ISNULL(wDialCode,'') = '' OR 
						ISNULL(wTel,'') = '' OR 
						ISNULL(wAppCode,'') = '')
		BEGIN
			SET @pErrCode = 50001
			RAISERROR ('Exists param is null,cannot to update', 16, 1);
		END

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_SetProcessAppSIP ds
				  GROUP BY ds.wAgentCodeIn, ds.wDialCode, ds.wTel
				  HAVING COUNT(1) > 1)
		BEGIN
			SET @pErrCode = 50001
			RAISERROR ('Exists duplicate params:wAgentCodeIn、wDialCode、wTel,cannot to update', 16, 1);
		END

		IF NOT EXISTS(SELECT 1 
				  FROM #sDataSet_SetProcessAppSIP ds
				  INNER JOIN dbo.eUsrSMSTel ust WITH(NOLOCK) ON ust.wAgentCodeIn = ds.wAgentCodeIn AND ust.wDialCode = ds.wDialCode AND ust.wTel = ds.wTel AND ust.wSMSGrp IN ('TEL_GRP_OTHERS', 'TEL_GRP_TEL'))
		BEGIN
			SET @pErrCode = 51002
			RAISERROR ('No record found', 16, 1);
		END

		IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAppSIP ds WHERE ISNULL(ds.wSIPNumber,'') = '')
		BEGIN
			UPDATE ds
			SET ds.wRecordState = IIF(mas.RowID IS NULL,'I','U')
			FROM #sDataSet_SetProcessAppSIP ds
			LEFT JOIN dbo.mAppSIP mas ON mas.wAgentCodeIn = ds.wAgentCodeIn AND mas.wDialCode = ds.wDialCode AND mas.wTel = ds.wTel

	        
			IF EXISTS ( SELECT  1
						FROM    #sDataSet_SetProcessAppSIP
						WHERE   wRecordState = 'I' )
																																																																								BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetProcessAppSIP
			SET RowID = 0
			WHERE wRecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetProcessAppSIP
			WHILE @sRuningIndex <= @sRecCount BEGIN
				IF EXISTS ( SELECT 1 FROM #sDataSet_SetProcessAppSIP WHERE wRecordState = 'I' AND wRowNum = @sRuningIndex)
				BEGIN
					EXEC spa.GetRowId @sMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetProcessAppSIP SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				END
	            SET @sRuningIndex = @sRuningIndex + 1;
			END
			
			INSERT INTO 
				[dbo].[mAppSIP] (RowID, wAgentCodeIn, wDialCode, wTel, wAppCode, wSIPNumber, wUpdDt)
			SELECT
				RowID, wAgentCodeIn, wDialCode, wTel, UPPER(wAppCode), wSIPNumber, @sNow
			FROM
				#sDataSet_SetProcessAppSIP
			WHERE wRecordState = 'I'    		        
	    END
	    
			IF EXISTS ( SELECT  1
						FROM    #sDataSet_SetProcessAppSIP
						WHERE   wRecordState = 'U' )
			BEGIN
				UPDATE 
					mas
				SET
					mas.wAppCode = tmp.wAppCode,mas.wSIPNumber = tmp.wSIPNumber,mas.wUpdDt = @sNow
				FROM
					[dbo].[mAppSIP] mas 
				INNER JOIN
					#sDataSet_SetProcessAppSIP tmp ON tmp.wAgentCodeIn = mas.wAgentCodeIn AND tmp.wDialCode = mas.wDialCode AND tmp.wTel = mas.wTel
				WHERE tmp.wRecordState = 'U'
			END
		END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;
	    END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    --SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		SET @pErrMsg = CONCAT(@pErrMsg,@sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessAppSIP') IS NOT NULL
		DROP TABLE #sDataSet_SetProcessAppSIP
END
GO
