SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****41- mCustomerPhoto ****/
CREATE PROCEDURE [spa].[SetCustomerPhoto]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mCustomerPhoto', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@vXML					XML,

		@dXmlRowId BIGINT,
		@dAgentLineGrp AS nvarchar(10),
		@dAgentCodeIn AS varchar(14),
		@dRefRid BIGINT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mCustomerPhoto
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wRefRid bigint,wPhoto varbinary(max),wIDCopy varbinary(max),wPassport varbinary(max),
	                wAppForm varbinary(max),wUpdBy bigint,wUpdDt datetime2(7),wPhotoDt datetime2(7),wIDCopyDt datetime2(7),
	                wPassportDt datetime2(7),wAppFormDt datetime2(7),wImportRid bigint
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to mCustomerPhoto
			INSERT INTO 
				[dbo].[mCustomerPhoto](RowID,wRefRid,wPhoto,wIDCopy,wPassport,
	                wAppForm,wUpdBy,wUpdDt,wPhotoDt,wIDCopyDt,
	                wPassportDt,wAppFormDt,wImportRid)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mCustomerPhoto','','N','N','N','') to get below string
				RowID,wRefRid,wPhoto,wIDCopy,wPassport,
	                wAppForm,wUpdBy,wUpdDt,wPhotoDt,wIDCopyDt,
	                wPassportDt,wAppFormDt,wImportRid
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET	wRefRid = tmp.wRefRid,wPhoto = tmp.wPhoto,wIDCopy = tmp.wIDCopy,wPassport = tmp.wPassport,wAppForm = tmp.wAppForm,
	            wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wPhotoDt = tmp.wPhotoDt,wIDCopyDt = tmp.wIDCopyDt,wPassportDt = tmp.wPassportDt,
	            wAppFormDt = tmp.wAppFormDt,wImportRid = tmp.wImportRid
	        FROM
	            [dbo].[mCustomerPhoto] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END

			
		IF @pActionType IN('I','U','D') BEGIN
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			SET @sRuningIndex=1;
			DECLARE @dSyncUrl	AS nvarchar(3000);
			WHILE @sRuningIndex <= @sRecCount BEGIN
			        SET @dSyncUrl = NULL;
					SELECT @dRefRid = wRefRid,@dXmlRowId=RowID FROM #sDataSet WHERE wRowNum=@sRuningIndex;
					SELECT TOP 1 @dAgentCodeIn=wAgentCodeIn FROM dbo.mCustomer WHERE RowID=@dRefRid;
					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');
					--EXEC spa.SynRecToOthLineGrp
					--(
						/*
						@pCompMainNo	 = @pMainCompNo,
						@pTableName		 = 'mCustomerPhoto',
						@pRowId			 = @dXmlRowId,
						@pActionType	 = @pActionType, -- I/U/D
						@pAgentLineGrp	 = @dAgentLineGrp,
						@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
						@pIsPostNow		 = 0,
						@pErrCode		 = @pErrCode OUTPUT,
						@pErrMsg		 = @pErrMsg OUTPUT
						*/
					--)
					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'mCustomerPhoto'		AS pTableName,
									@dXmlRowId			AS pRowId,
									@pActionType		AS pActionType,
									@dAgentLineGrp			AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
					END
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END

	    IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mCustomerPhoto] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet
	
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
