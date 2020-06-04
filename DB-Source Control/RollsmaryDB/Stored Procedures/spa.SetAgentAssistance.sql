SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentAssistance]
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
	    @sThisTableName			VARCHAR(50) = 'mAgentAssistance', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mAgentAssistance
	SELECT
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		    wAgentCodeIn nvarchar(18),wBdGroup nvarchar(50),wPriResponseStaff nvarchar(50),wPriResponseTel nvarchar(150),
	        wSecResponseStaff nvarchar(50),wSecResponseTel nvarchar(150),wMarketResponseStaff nvarchar(50),wMarketResponseTel nvarchar(150),wOverseaResponseStaff nvarchar(50),
	        wOverseaResponseTel nvarchar(150),wSenseResponseStaff nvarchar(50),wSenseResponseTel nvarchar(150),wMainResponseStaff nvarchar(50),wMainResponseTel nvarchar(150),
	        wUpdBy int,wUpdDt datetime2(7)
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
				
			-- MAIN Logic here, example here is inserting dataset to mAgentAssistance
			INSERT INTO 
				[dbo].[mAgentAssistance](wAgentCodeIn,wBdGroup,wPriResponseStaff,wPriResponseTel,
	                wSecResponseStaff,wSecResponseTel,wMarketResponseStaff,wMarketResponseTel,wOverseaResponseStaff,
	                wOverseaResponseTel,wSenseResponseStaff,wSenseResponseTel,wMainResponseStaff,wMainResponseTel,
	                wUpdBy,wUpdDt)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mAgentAssistance','','N','N','N','') to get below string
				    wAgentCodeIn,wBdGroup,wPriResponseStaff,wPriResponseTel,
	                wSecResponseStaff,wSecResponseTel,wMarketResponseStaff,wMarketResponseTel,wOverseaResponseStaff,
	                wOverseaResponseTel,wSenseResponseStaff,wSenseResponseTel,wMainResponseStaff,wMainResponseTel,
	                wUpdBy,wUpdDt
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mAgentAssistance','','N','N','Y','tmp') to get below string
                    wBdGroup = tmp.wBdGroup,wPriResponseStaff = tmp.wPriResponseStaff,wPriResponseTel = tmp.wPriResponseTel,wSecResponseStaff = tmp.wSecResponseStaff,
	                wSecResponseTel = tmp.wSecResponseTel,wMarketResponseStaff = tmp.wMarketResponseStaff,wMarketResponseTel = tmp.wMarketResponseTel,wOverseaResponseStaff = tmp.wOverseaResponseStaff,wOverseaResponseTel = tmp.wOverseaResponseTel,
	                wSenseResponseStaff = tmp.wSenseResponseStaff,wSenseResponseTel = tmp.wSenseResponseTel,wMainResponseStaff = tmp.wMainResponseStaff,wMainResponseTel = tmp.wMainResponseTel,wUpdBy = tmp.wUpdBy,
	                wUpdDt = tmp.wUpdDt
	        FROM
	            [dbo].[mAgentAssistance] t 
	        INNER JOIN
	            #sDataSet tmp ON t.wAgentCodeIn = tmp.wAgentCodeIn
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mAgentAssistance] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		---- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --       #sDataSet
	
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
