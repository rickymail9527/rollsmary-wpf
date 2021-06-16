SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentJunket]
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
	    @sThisTableName			VARCHAR(50) = 'eAgentJunket', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,

		@dXmlCompNo INT = 0,
		@dXmlRowId BIGINT,
		@dLineGrp AS nvarchar(10),
		@sFirstRecCount INT = 0,
	    @sFirstRuningIndex	INT = 1,
		@vXML				XML
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--SELECT RowID FROM @sReturnRowID;RETURN;
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mExpense
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSetAgentJunket
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint ,
		wCompNo int,
		wAgentCodeIn varchar(14),
		wJunketID bigint,
		wJoinDate date,
		wCredit numeric(18, 4)  ,
		wCapital numeric(18, 4)  ,
		wMthInterest numeric(18, 4)  ,
		wTerminateDate date,
		wStatus char(1)  ,
		wUpdBy bigint  ,
		wUpdDt datetime2(7)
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
			UPDATE #sDataSetAgentJunket SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSetAgentJunket
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSetAgentJunket SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to mExpense
			INSERT INTO 
				[dbo].[eAgentJunket]([RowID],[wCompNo],[wAgentCodeIn],[wJunketID],[wJoinDate],[wCredit],[wCapital],[wMthInterest]
					,[wTerminateDate],[wStatus],[wUpdBy],[wUpdDt])
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','N','') to get below string
				[RowID],[wCompNo],[wAgentCodeIn],[wJunketID],[wJoinDate],[wCredit],[wCapital],[wMthInterest]
					,[wTerminateDate],[wStatus],[wUpdBy],[wUpdDt]
			FROM
				#sDataSetAgentJunket
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','Y','tmp') to get below string
				[RowID] = tmp.RowID
				,[wCompNo] = tmp.wCompNo
				,[wAgentCodeIn] = tmp.wAgentCodeIn
				,[wJunketID] = tmp.wJunketID
				,[wJoinDate] = tmp.wJoinDate
				,[wCredit] = tmp.wCredit
				,[wCapital] = tmp.wCapital
				,[wMthInterest] = tmp.wMthInterest
				,[wTerminateDate] = tmp.wTerminateDate
				,[wStatus] = tmp.wStatus
				,[wUpdBy] = tmp.wUpdBy
				,[wUpdDt] = tmp.wUpdDt
	        FROM
	            [dbo].[eAgentJunket] ct 
	        INNER JOIN
	            #sDataSetAgentJunket tmp ON ct.RowID = tmp.RowID
	    END
		ELSE IF @pActionType = 'D' BEGIN
	        DELETE [dbo].[eAgentJunket] WHERE RowID IN (SELECT RowID FROM #sDataSetAgentJunket);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        --SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSetAgentJunket
	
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
