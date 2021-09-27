SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitContact]
/*
	Description:
	************
	This SP is used to insert or update dbo.PitContact

	Remarks: 
	********
	
	Example Execution:
	******************

	*/
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',
    @pNonceToken	VARCHAR(64),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'PitContact', -- For RowID
	@sRecCount				INT = 0,
	@sRuningIndex			INT = 1,
	@sRowID					BIGINT = 0,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now();

	DECLARE @vDataSet_SetPitContact	TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
	    CompNo INT,
	    CageCodeIn VARCHAR(14),
	    PitTranRID BIGINT,
	    CrtTimestamp DATETIME2(7),
		PitAuthType varchar(10),
		ReferRID BIGINT,
		CustName nvarchar(50),
	    ContactDetail  NVARCHAR(1000),
	    RecStatus CHAR(1),
		CreateBy BIGINT,
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7)
	);


	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitContact
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
		PitAuthType,
		ReferRID,
		CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID			= T.tmp.value('@RowID',					'BIGINT'),
	    CompNo			= T.tmp.value('@CompNo',				'INT'),
	    CageCodeIn		= T.tmp.value('@CageCodeIn',			'VARCHAR(14)'),
	    PitTranRID		= T.tmp.value('@PitTranRID',			'BIGINT'),
	    CrtTimestamp	= T.tmp.value('@CrtTimestamp',			'DATETIME2(7)'),
		PitAuthType		= T.tmp.value('@PitAuthType',			'VARCHAR(10)'),
		ReferRID		= T.tmp.value('@ReferRID',				'BIGINT'),
		CustName		= T.tmp.value('@CustName',				'NVARCHAR(50)'),
	    ContactDetail	= T.tmp.value('@ContactDetail',			'NVARCHAR(1000)'),
	    RecStatus		= T.tmp.value('@RecStatus',				'CHAR(1)'),
	    CreateBy		= T.tmp.value('@CreateBy',				'BIGINT'),
		UpdBy			= T.tmp.value('@UpdBy',					'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',					'DATETIME2(7)')
		FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
		

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			IF @pActionType = 'I' 
			BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetPitContact SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetPitContact
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetPitContact SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				SET @sRuningIndex = @sRuningIndex + 1;
			END    		        

			INSERT INTO dbo.PitContact 
			( 
			RowID ,
			CompNo ,
			CageCodeIn ,
			PitTranRID ,
			CrtTimestamp ,
			PitAuthType ,
			ReferRID ,
			CustName ,
			ContactDetail ,
			RecStatus ,
			CreateBy ,
			UpdBy ,
			UpdDT 
			)
			SELECT 
				vdsspc.RowID,
				vdsspc.CompNo,
				vdsspc.CageCodeIn,
				vdsspc.PitTranRID,
				@sUpdDt AS CrtTimestamp,
				vdsspc.PitAuthType,
				vdsspc.ReferRID,
				vdsspc.CustName,
				vdsspc.ContactDetail,
				vdsspc.RecStatus,
				vdsspc.CreateBy,
				vdsspc.UpdBy,
				@sUpdDt AS UpdDT
			FROM @vDataSet_SetPitContact vdsspc
			
			END -- end of case: @pActionType = 'I' 
			ELSE IF @pActionType = 'U' BEGIN
				UPDATE pc
				SET
				PitAuthType = tmp.PitAuthType,
				ReferRID = tmp.ReferRID,
				CustName = tmp.CustName,
				ContactDetail = tmp.ContactDetail,
				RecStatus = tmp.RecStatus,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt					
				FROM dbo.PitContact pc
				INNER JOIN
				@vDataSet_SetPitContact tmp ON pc.RowID = tmp.RowID
				
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetPitContact
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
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
