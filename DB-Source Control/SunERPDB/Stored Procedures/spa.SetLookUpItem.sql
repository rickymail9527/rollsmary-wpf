SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****48- mLookUp ****/
CREATE PROCEDURE [spa].[SetLookUpItem]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pUpdBy			BIGINT,
	@pMainCompNo	INT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sBeginTranCount		INT = 0,
	    @sDocHandle				INT, 
		@sNow					DATETIME2 = dbo.fnUTC8Now()
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--SELECT * FROM @sReturnRowID;
	--RETURN;
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mLookUp
	SELECT
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, RecType varchar(30),RecCode varchar(30), SeqNo smallint, Title nvarchar(50),
	                RecDesc nvarchar(500), RecStatus char(1), UserLineGrp varchar(10),
	                ParentCode varchar(15), CanEdit CHAR(1), CanSelect CHAR(1)
	)
	
	IF @pActionType = 'I'
	BEGIN
		DECLARE @sDuplicatedLookUpItems VARCHAR(5000)
		SELECT  @sDuplicatedLookUpItems = CONCAT(@sDuplicatedLookUpItems, ', ', RecType, ': ', RecCode)FROM #sDataSet GROUP BY RecType, RecCode HAVING COUNT(1) > 1
		IF @sDuplicatedLookUpItems IS NOT NULL
		BEGIN
			SELECT @pErrCode = 201, @pErrMsg = '[' + @sDuplicatedLookUpItems + '] are duplicated.';
			RETURN;
		END
		ELSE
		BEGIN
			SELECT @sDuplicatedLookUpItems = CONCAT(@sDuplicatedLookUpItems, ', ', RecType, ': ', RecCode) FROM #sDataSet ds WHERE EXISTS(SELECT 1 FROM dbo.LookUpItem lui WHERE lui.RecType = ds.RecType AND lui.RecCode = ds.RecCode)
			IF @sDuplicatedLookUpItems IS NOT NULL
			BEGIN
				SELECT @pErrCode = 201, @pErrMsg = '[' + @sDuplicatedLookUpItems + '] are duplicated.';
				RETURN;
			END
		END
	END
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN 		        
				
			-- MAIN Logic here, example here is inserting dataset to mLookUp
			INSERT INTO 
				[dbo].[LookUpItem](RecType,RecCode,SeqNo,Title,
	                RecDesc,RecStatus,UpdBy,UpdDT,UserLineGrp,
	                ParentCode,CanEdit,CanSelect)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mLookUp','','N','N','N','') to get below string
				RecType,RecCode,SeqNo,Title,
	                RecDesc,RecStatus,@pUpdBy,@sNow,UserLineGrp,
	                ParentCode,CanEdit,CanSelect
			FROM
				#sDataSet

			UPDATE
				ds
			SET
				ds.RowID = lui.RowID
			FROM
				#sDataSet ds
			INNER JOIN
				[dbo].[LookUpItem] lui WITH(NOLOCK)
			ON
				ds.RecType = lui.RecType
			AND
				ds.RecCode = lui.RecCode
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mLookUp','','N','N','Y','tmp') to get below string
					RecType = tmp.RecType,RecCode = tmp.RecCode, SeqNo = tmp.SeqNo, Title = tmp.Title, RecDesc = tmp.RecDesc,
	                RecStatus = tmp.RecStatus, UpdBy = @pUpdBy, UpdDt = @sNow, UserLineGrp = tmp.UserLineGrp, ParentCode = tmp.ParentCode,
					CanEdit = tmp.CanEdit, CanSelect = tmp.CanSelect
	        FROM
	            [dbo].[LookUpItem] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mLookUp] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.eb.Service.cf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
		
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet		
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
