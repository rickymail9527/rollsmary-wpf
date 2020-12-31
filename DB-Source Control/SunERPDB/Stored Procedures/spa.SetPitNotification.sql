SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitNotification]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitNotification', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitNotification TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE, 
		ReferRID			BIGINT,
		TableRID			BIGINT, 
		FollowBy			BIGINT, 
		RecType				VARCHAR(30), 
		ContentMsg			NVARCHAR(500),
		RecStatus			CHAR(1), 
		IsRead				CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitNotification
	(
	    RowID,	    
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    ReferRID,
		TableRID,		
	    FollowBy,
	    RecType,
		ContentMsg,
	    RecStatus,
	    IsRead,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 		
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 		
		PitDate			= T.tmp.value('@PitDate',		'DATE'), 
		ReferRID		= T.tmp.value('@ReferRID',		'BIGINT'), 
		TableRID		= T.tmp.value('@TableRID',		'BIGINT'), 
		FollowBy		= T.tmp.value('@FollowBy',		'BIGINT'), 
		RecType			= T.tmp.value('@RecType',		'VARCHAR(30)'), 
		ContentMsg		= T.tmp.value('@ContentMsg',	'NVARCHAR(500)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		IsRead			= T.tmp.value('@IsRead',		'CHAR(1)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END		
        
        SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitNotification))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitNotification WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitNotification
					(
					    RowID,					    
					    CompNo,
					    CageCodeIn,
					    CrtTimestamp,
					    PitDate,
						ReferRID,
					    TableRID,
					    FollowBy,
					    RecType,
						ContentMsg,
					    RecStatus,
					    IsRead,
					    UpdBy,
					    UpdDT
					)			
					SELECT
                        @sRowID,                        
                        CompNo,
                        CageCodeIn,
						dbo.fnUTC8Now(),
                        PitDate,
						ReferRID,
                        TableRID,
                        FollowBy,
                        RecType,
						ContentMsg,
                        RecStatus,
                        IsRead,
                        UpdBy,
                        UpdDT
					FROM
						@vDataSet_SetPitNotification 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE vdsspn SET vdsspn.RowID = @sRowID FROM @vDataSet_SetPitNotification vdsspn WHERE vdsspn.wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitNotification where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						pn
					SET
						RecStatus = tmp.RecStatus,
						IsRead = tmp.IsRead,
						UpdBy = tmp.UpdBy, 
						UpdDt = pn.UpdDT
					FROM dbo.PitNotification pn
					INNER JOIN @vDataSet_SetPitNotification tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pn.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitNotification where wRowNum = @sLoopStart) = 'D' BEGIN										
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		--SELECT
  --      	RowID = RowID
  --      FROM
  --      	@vDataSet_SetPitNotification

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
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
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
