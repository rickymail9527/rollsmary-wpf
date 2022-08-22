SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetItemCategory]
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
        @sThisTableName			VARCHAR(50) = 'ItemCategory', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetItemCategory TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CategoryRID			BIGINT, 
		CompNo				INT, 
		CategoryCName		NVARCHAR(40), 
		CategoryEName		VARCHAR(50), 
		FreeItem			CHAR(1), 
		CategoryLevel		BIGINT, 
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetItemCategory
	(
	    RowID,
	    CategoryRID,
	    CompNo,
	    CategoryCName,
	    CategoryEName,
	    FreeItem,
	    CategoryLevel,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID				= T.tmp.value('@RowID',			'BIGINT'), 
		CategoryRID			= T.tmp.value('@CategoryRID',	'BIGINT'), 
		CompNo				= T.tmp.value('@CompNo',		'INT'), 
		CategoryCName		= T.tmp.value('@CategoryCName', 'NVARCHAR(40)'), 
		CategoryEName		= T.tmp.value('@CategoryEName', 'VARCHAR(50)'), 
		FreeItem			= T.tmp.value('@FreeItem',		'CHAR(1)'), 
		CategoryLevel		= T.tmp.value('@CategoryLevel', 'BIGINT'), 
		RecStatus			= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		UpdBy				= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT				= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState			= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			

			IF (
				SELECT COUNT(*)
				FROM @vDataSet_SetItemCategory vdssic 
				INNER JOIN dbo.ItemCategory AS ic 
					ON vdssic.RowID = ic.CategoryRID
				WHERE 
				vdssic.RecordState = 'U'
				AND
				vdssic.RecStatus = 'T'
				AND 
                vdssic.CategoryLevel = 1
				and
				ic.RecStatus = 'A'
			) > 0 
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'此分類還有有效的下一屠分類, 不能直接刪除'
				RAISERROR (@pErrMsg, 11, 1);
			END

			--- 如果USER 想DELETE 分類, 但菜品用緊個分類既話, 唔比DEL
			IF (
			SELECT COUNT(*)
				FROM @vDataSet_SetItemCategory vdssic
				INNER JOIN dbo.ItemCategory AS ic 
					ON vdssic.RowID = ic.RowID
				INNER JOIN dbo.OrderItem AS oi
					ON oi.ItemCategoryRID = ic.RowID
				WHERE
				vdssic.RecordState = 'U'
				AND
				vdssic.RecStatus = 'T'
				AND
				oi.RecStatus = 'A'
				AND
                ic.RecStatus = 'A'
			) > 0
			BEGIN
				SET @pErrCode = 2;
				SET @pErrMsg = N'還有菜品使用此分類, 不能直接刪除'
				RAISERROR (@pErrMsg, 11, 1);
			END

				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetItemCategory))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetItemCategory WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.ItemCategory
					(
					    RowID,
					    CategoryRID,
					    CompNo,
					    CategoryCName,
					    CategoryEName,
					    FreeItem,
					    CategoryLevel,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        CategoryRID,
                        CompNo,
                        CategoryCName,
                        CategoryEName,
                        FreeItem,
                        CategoryLevel,
                        RecStatus,
                        UpdBy,                     
                        @sUpdDt
					FROM
						@vDataSet_SetItemCategory 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetItemCategory SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemCategory where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ic
					SET
						CategoryCName = tmp.CategoryCName,
						CategoryEName = tmp.CategoryEName,
						FreeItem = tmp.FreeItem,
						RecStatus = tmp.RecStatus
					FROM dbo.ItemCategory ic
					INNER JOIN @vDataSet_SetItemCategory tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ic.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemCategory where wRowNum = @sLoopStart) = 'D' BEGIN
					
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetItemCategory
		END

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
