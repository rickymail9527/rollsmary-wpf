SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitContactDtl]
/*
	Description:
	************
	This SP is used to insert or update dbo.PitContactDtl

	Remarks: 
	********
	
	Example Execution:
	******************

	*/
	@pXML			XML,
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
	@sThisTableName			VARCHAR(50) = 'PitContactDtl', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now();

	DECLARE @vDataSet_SetPitContactDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		PitContactRID		BIGINT,
		RecType				VARCHAR(30), -- added on 31/03/2020
		ItemCode			VARCHAR(30),
		ContactValue		CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitContactDtl
	(
	    RowID,
	    PitContactRID,
		RecType,  -- added on 31/03/2020
	    ItemCode,
	    ContactValue,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID				= T.tmp.value('@RowID',				'BIGINT'),
		PitContactRID		= T.tmp.value('@PitContactRID',		'BIGINT'), 
		RecType				= T.tmp.value('@RecType',			'VARCHAR(30)'),  -- added on 31/03/2020
		ItemCode			= T.tmp.value('@ItemCode',			'VARCHAR(30)'),
	    ContactValue		= T.tmp.value('@ContactValue',		'CHAR(1)'),
	    UpdBy				= T.tmp.value('@UpdBy',				'BIGINT'),
	    UpdDT				= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
	    RecordState			= T.tmp.value('@RecordState',		'VARCHAR(1)')

	FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitContactDtl))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetPitContactDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitContactDtl
					(
					    RowID,
						PitContactRID,
						RecType,  -- added on 31/03/2020
						ItemCode,
						ContactValue,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
						PitContactRID,
						RecType,  -- added on 31/03/2020
						ItemCode,
						ContactValue,
						UpdBy,
						@sUpdDt

					FROM
						@vDataSet_SetPitContactDtl 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitContactDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitContactDtl where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptr
					SET
						RecType = tmp.RecType,  -- added on 31/03/2020
						ItemCode = tmp.ItemCode,
						ContactValue = tmp.ContactValue,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitContactDtl ptr
					INNER JOIN @vDataSet_SetPitContactDtl tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptr.RowID

				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetPitContactDtl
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
