SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetTipsTranDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN


	/*
	Declare @pXML AS  XML;
	Declare @pErrCode INT		   = 0;
	Declare @pErrMsg  NVARCHAR(200) = '';

	--set @pXML = N'<DataSet><Record RowID="-1" wTipsTranRowID="99000000010049" wType="AGENT" wAgentCodeIn=""/><Record RowID="-1" wType="STAFF" wUsrRID="0"/></DataSet>';
	set @pXML = N'<DataSet><Record RowID="0" wTipsTranRowID="99000000010051" wType="AGENT" wAgentCodeIn="1000010053"/></DataSet>';

	exec [spa].[SetTipsTranDtl] @pXML, 'U', @pErrCode,@pErrMsg
	
	*/

		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eTipsTranDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@wType					VARCHAR(10)

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID srri return

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_Dtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wTipsTranRowID bigint,
			wType varchar(10),
			wAgentCodeIn varchar(14),
			wUsrRID bigint
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--remove dummy record
			IF (SELECT TOP 1 RowID FROM #sDataSet_Dtl) = -1
			BEGIN
				--DELETE FROM eTipsTranDtl WHERE wTipsTranRowID = (SELECT TOP 1 wTipsTranRowID FROM #sDataSet_Dtl) AND wType = (SELECT TOP 1 wType FROM #sDataSet_Dtl) 
				DELETE ttd FROM eTipsTranDtl ttd INNER JOIN #sDataSet_Dtl tmp ON ttd.wTipsTranRowID=tmp.wTipsTranRowID --AND ttd.wType=tmp.wType
				DELETE FROM #sDataSet_Dtl 
			END

			IF @pActionType = 'U' BEGIN
				DELETE ttd FROM eTipsTranDtl ttd INNER JOIN #sDataSet_Dtl tmp ON ttd.wTipsTranRowID=tmp.wTipsTranRowID AND ttd.wType=tmp.wType --WHERE wTipsTranRowID = (SELECT TOP 1 wTipsTranRowID FROM #sDataSet_Dtl) AND wType = (SELECT TOP 1 wType FROM #sDataSet_Dtl) 
			END

			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_Dtl))
			BEGIN
	
	        IF @pActionType = 'I' or  @pActionType = 'U' BEGIN

				EXEC spa.GetRowId null, @sThisTableName, @sRowID OUTPUT
				UPDATE #sDataSet_Dtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart ;

				--check valid staff and agent ID
				SELECT TOP 1 @wType = wtype FROM #sDataSet_Dtl WHERE wRowNum = @sLoopStart;
				IF(@wType = 'STAFF')
				BEGIN
					IF NOT EXISTS (SELECT * FROM dbo.mUsr WHERE RowID = (SELECT wUsrRID FROM #sDataSet_Dtl WHERE wRowNum = @sLoopStart  ) )
					BEGIN
						SET @pErrCode = 1;
						RAISERROR ('StaffID does not exist', 16, 1);
					END
				END
				ELSE IF (@wType = 'AGENT')
				BEGIN
					IF NOT EXISTS (SELECT * FROM dbo.mAgent WHERE RowID = (SELECT wAgentCodeIn FROM #sDataSet_Dtl WHERE wRowNum = @sLoopStart  ) )
					BEGIN
						SET @pErrCode = 1;
						RAISERROR ('AgentID does not exist', 16, 1);
					END
				END
                
                


				INSERT INTO dbo.eTipsTranDtl
				(RowID ,
				wTipsTranRowID ,
				wType ,
				wAgentCodeIn ,
				wUsrRID)
				SELECT
				  	[RowID],[wTipsTranRowID],[wType],[wAgentCodeIn],[wUsrRID]
				FROM #sDataSet_Dtl WHERE wRowNum = @sLoopStart 

	        END
	 --       ELSE IF @pActionType = 'U' BEGIN

		--	--if update, remove all of the orginal record then insert new record

		--		--UPDATE 
		--		--	ttd
		----         SET
		--		--	ttd.[wTipsTranRowID] = tmp.[wTipsTranRowID],
		--		--	ttd.[wType] = tmp.[wType],
		--		--	ttd.[wAgentCodeIn] = tmp.[wAgentCodeIn],
		--		--	ttd.[wUsrRID] = tmp.[wUsrRID]
	 --  --         FROM
	 --  --         	[dbo].[eTipsTranDtl] ttd
	 --  --         INNER JOIN
	 --  --         	#sDataSet tmp ON ttd.RowID = tmp.RowID
		----            WHERE wRowNum = @sLoopStart 
				

	 --       END

	        IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgent] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	           -- SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);

				DELETE FROM dbo.eTipsTranDtl WHERE wTipsTranRowID = 
				(
					SELECT TOP 1 [wTipsTranRowID]
					FROM #sDataSet_Dtl WHERE wRowNum = @sLoopStart 
				)

	        END
			Set @sLoopStart = @sLoopStart + 1
		END

			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_Dtl


	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)

			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)

	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END

	        -- Write Log
	  		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH

	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_Dtl') IS NOT NULL
			DROP TABLE #sDataSet_Dtl

	END


GO
