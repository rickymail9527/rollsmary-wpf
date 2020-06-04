SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetPitContactLog]
(

	@pXML		    XML  ,
	@pActionType	CHAR(1) , -- I/U/D
	@pMainCompNo	INT ,
	@pNonceToken	VARCHAR(64) , 
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'PitContactLog', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
		@sStep					INT = 1,
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sPitContactRID			BIGINT = 0
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    

	DECLARE @vDataSet_PitContactLog TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
			RowID BIGINT ,
			PitContactRID BIGINT ,
			PitTranRID BIGINT ,
			Step INT ,
			CrtTimestamp DATETIME2(7) ,
			ContactCode VARCHAR(1000) ,
			PersonalizedContactType VARCHAR(1000),
			ContactContentCode	VARCHAR(1000),
			PitAuthType varchar(10),
			ReferRID BIGINT,
			CustName nvarchar(50),
			ContactDetail NVARCHAR(1000) ,
			CreateBy BIGINT ,
			UpdBy BIGINT ,
			UpdDT DATETIME2(7)
		);

	INSERT INTO @vDataSet_PitContactLog
	(
	    RowID,
	    PitContactRID,
	    PitTranRID,
		Step,
	    CrtTimestamp,
	    ContactCode,
		PersonalizedContactType,
		ContactContentCode,
		PitAuthType,
		ReferRID,
		CustName,
	    ContactDetail,
	    CreateBy,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		RowID					= T.tmp.value('@RowID', 'BIGINT'),
		PitContactRID			= T.tmp.value('@PitContactRID', 'BIGINT'),
		PitTranRID				= T.tmp.value('@PitTranRID', 'BIGINT'),
		Step					= T.tmp.value('@Step', 'INT'),
		CrtTimestamp			= T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		ContactCode				= T.tmp.value('@ContactCode', 'VARCHAR(1000)'),
		PersonalizedContactType = T.tmp.value('@PersonalizedContactType', 'VARCHAR(1000)'),
		ContactContentCode		= T.tmp.value('@ContactContentCode', 'VARCHAR(1000)'),
		PitAuthType				= T.tmp.value('@PitAuthType', 'VARCHAR(10)'),
		ReferRID				= T.tmp.value('@ReferRID', 'BIGINT'),
		CustName				= T.tmp.value('@CustName', 'NVARCHAR(50)'),
		ContactDetail			= T.tmp.value('@ContactDetail', 'NVARCHAR(1000)'),
		CreateBy				= T.tmp.value('@CreateBy', 'BIGINT'),
		UpdBy					= T.tmp.value('@UpdBy', 'BIGINT'),
		UpdDT					= T.tmp.value('@UpdDT', 'DATETIME2(7)')
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


	
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
		
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
		
			SELECT TOP 1 @sPitContactRID = PitContactRID FROM @vDataSet_PitContactLog
			SELECT TOP 1  @sStep = ISNULL(Step,1) + 1 
			FROM dbo.PitContactLog 
			WHERE PitContactRID = @sPitContactRID 
			ORDER BY Step DESC
				
				
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_PitContactLog;
			
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE @vDataSet_PitContactLog SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    	

			INSERT INTO dbo.PitContactLog ( 
					RowID ,
					PitContactRID ,
					PitTranRID ,
					Step ,
					CrtTimestamp ,
					ContactCode ,
					PersonalizedContactType,
					ContactContentCode,
					PitAuthType ,
					ReferRID ,
					CustName ,
					ContactDetail ,
					CreateBy ,
					UpdBy ,
					UpdDT 
			)
			SELECT 
                   RowID,
                   PitContactRID,
                   PitTranRID,
				   @sStep,
                   CrtTimestamp,
                   ContactCode,
				   PersonalizedContactType,
				   ContactContentCode,
				   PitAuthType,
				   ReferRID,
				   CustName,
                   ContactDetail,
                   CreateBy,
                   UpdBy,
                   @sUpdDT 
			FROM @vDataSet_PitContactLog
	    END
	    ELSE IF @pActionType = 'U' BEGIN

		UPDATE pcl SET
               ContactCode = tmp.ContactCode ,
			   PersonalizedContactType = tmp.PersonalizedContactType,
			   ContactContentCode = tmp.ContactContentCode,
               ContactDetail = tmp.ContactDetail,
               UpdBy = tmp.UpdBy ,
               UpdDT = @sUpdDT  FROM dbo.PitContactLog pcl
			   INNER JOIN @vDataSet_PitContactLog AS tmp ON pcl.RowID = tmp.RowID 
		

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	       		
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	


	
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
	        @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH
	
END























GO
