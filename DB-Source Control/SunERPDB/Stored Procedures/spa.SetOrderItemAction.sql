SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOrderItemAction] 
/*
	Description:
	************
	This SP is a process SP To insert or update dbo.OrderItem and dbo.ItemPrintLocation

	Remarks: 
	********
	打印地點 -> foodPrintLocSettingRID 

	itemCategoryRID 入法( 入最後個層CATEGORYRID)

	e.g.
	1. 只揀第一層水吧: 入第一層 categoryRID
	2. 揀第一層 -> 再揀第二層: 入第二層 categoryRID

	狀態 MAPPING
	A - 在售
	T - 停售
	(唔比DELETE)
	

	*/
    @pXML			XML,
    @pMainCompNo	INT,
	@pIsSharedPage CHAR(1) = 'N',
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	/*
		0.1 Declare Variables 
		0.2 Declare Temp Tables

		1.1 Validation
		1.2 call SetOrderItem
		1.3 call SetItemPrintLocation
	
	*/


	SET NOCOUNT ON;

	-- 0.1  Declare Variables 
	DECLARE
	@sBeginTranCount			INT = 0,
	@sActionType				CHAR(1),
	@sRowID						BIGINT = 0,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sIsPrintLocationInsert		CHAR(1) = 'N',
	@sUpdBy						BIGINT,
	@sOrderItemXML				XML,
	@sItemPrintLocationXML		XML;

	-- 0.2  Declare Temp Tables
	CREATE TABLE #sSetOrderItem(
		RowID					BIGINT, 
		CompNo					INT,
		FoodPrintLocSettingRID BIGINT,
		ItemCategoryRID			BIGINT, 
		SubCategoryCName		NVARCHAR(100), 
		SubCategoryEName		VARCHAR(100), 
		Amt						NUMERIC(18,4), 
		ServiceCharge			INT, 
		ItemChoiceRID			BIGINT, 
		RecStatus				CHAR(1), 
		UpdBy					BIGINT, 
		UpdDT					DATETIME2(7)
	);


	CREATE TABLE #sSetOrderItemRID (
		RowID			BIGINT
	)


	-- 1.1 insert xml to temp table
	INSERT INTO #sSetOrderItem
	(
	    RowID,
		CompNo,
		FoodPrintLocSettingRID,
	    ItemCategoryRID,
	    SubCategoryCName,
	    SubCategoryEName,
	    Amt,
	    ServiceCharge,
	    ItemChoiceRID,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID						= T.tmp.value('@RowID',				'BIGINT'), 
		CompNo						= T.tmp.value('@CompNo',				'INT'), 
		FoodPrintLocSettingRID		= T.tmp.value('@FoodPrintLocSettingRID',	'BIGINT'), 
		ItemCategoryRID				= T.tmp.value('@ItemCategoryRID',	'BIGINT'), 
		SubCategoryCName			= T.tmp.value('@SubCategoryCName',	'NVARCHAR(100)'), 
		SubCategoryEName			= T.tmp.value('@SubCategoryEName',	'VARCHAR(100)'), 
		Amt							= T.tmp.value('@Amt',				'NUMERIC(18,4)'), 
		ServiceCharge				= T.tmp.value('@ServiceCharge',		'INT'), 
		ItemChoiceRID				= T.tmp.value('@ItemChoiceRID',		'BIGINT'), 
		RecStatus					= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		UpdBy						= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT						= T.tmp.value('@UpdDT',				'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL




	SELECT TOP (1)
	@sRowID = ssoi.RowID,
	@sUpdBy = ssoi.UpdBy,
	@sActionType = CASE WHEN  ssoi.RowID = 0 THEN 'I' ELSE 'U' END
	FROM #sSetOrderItem AS ssoi
	


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';



	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		-- 1.1 validation
		-- check input ItemCategoryRID, SubCategoryCName, Amt, ServiceCharge, RecStatus
		IF 
		(	SELECT
			COUNT(*)
			FROM #sSetOrderItem ssoi
			WHERE
			ssoi.ItemCategoryRID = 0
			OR
			ssoi.SubCategoryCName = N''
			OR
			ssoi.Amt < 0
			OR
			ssoi.ServiceCharge < 0
			OR
			ssoi.RecStatus NOT IN ('A','T')
		) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'菜品名稱/分類/價格/服務費/狀態 為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END

		IF 
		(
			SELECT
			COUNT(*)
			FROM #sSetOrderItem ssoi
			WHERE 
			(ssoi.CompNo = 0 
			OR
			ssoi.FoodPrintLocSettingRID = 0
			)
			AND @pIsSharedPage = 'N'

		) > 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'在場館內頁面編輯 共用/非共用菜品 的 打印地點 為必填'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		IF 
		(
			SELECT
			COUNT(*)
			FROM #sSetOrderItem ssoi
			INNER JOIN dbo.ItemCategory AS ic
							ON ic.RowID = ssoi.ItemCategoryRID
			LEFT JOIN dbo.ItemCategory AS ic2
					ON ic2.CategoryRID = ic.RowID
			WHERE 
			ic2.RowID IS NOT NULL
		) > 0
		BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N'分類如多於一層,必須輸入最底層分類'
			RAISERROR (@pErrMsg, 11, 1);
		END 

		IF 
		(
			SELECT
			COUNT(*)
			FROM #sSetOrderItem ssoi
			INNER JOIN dbo.ItemCategory AS ic
							ON ic.RowID = ssoi.ItemCategoryRID
			WHERE
            ic.RecStatus = 'T'
		) > 0
		BEGIN
			SET @pErrCode = 4;
			SET @pErrMsg = N'你所選擇的分類已被刪除, 請再輸入其他有效分類'
			RAISERROR (@pErrMsg, 11, 1);
		END 


		-- 1.2 call SetOrderItem
		
		IF (
			@sActionType = 'I' 
			OR
			(
				-- 有CHANGES 先可CALL SetOrderItemRID 做UPDATE 
				(SELECT 
				COUNT(*)
				FROM #sSetOrderItem AS ssoi
				INNER JOIN dbo.OrderItem AS oi
					ON ssoi.RowID = oi.RowID
				WHERE 
				oi.ItemCategoryRID <> ssoi.ItemCategoryRID
				OR
				oi.SubCategoryCName <> ssoi.SubCategoryCName
				OR
				oi.SubCategoryEName  <> ssoi.SubCategoryEName
				OR
				oi.Amt <> ssoi.Amt
				OR
				oi.ServiceCharge  <> ssoi.ServiceCharge
				OR
				oi.RecStatus  <> ssoi.RecStatus
		
				) > 0 
				AND  
				(
					(    -- 場館頁面內非共用菜品 先可CALL SetOrderItemRID 做UPDATE
						(SELECT
						COUNT(*)
						FROM #sSetOrderItem AS ssoi
						INNER JOIN dbo.OrderItem AS oi
							ON ssoi.RowID = oi.RowID
						INNER JOIN dbo.ItemCategory AS ic
							ON ic.RowID = oi.ItemCategoryRID
						WHERE 
						ic.CompNo <> 0 
						) > 0 
						AND @pIsSharedPage = 'N'
					)
					OR
                    @pIsSharedPage = 'Y'
				)
			)
		)
		BEGIN

			SET @sOrderItemXML = ''

			SELECT @sOrderItemXML = (
				SELECT
				ssoi.RowID,
				ssoi.ItemCategoryRID,
				ssoi.SubCategoryCName,
				ssoi.SubCategoryEName,
				ssoi.Amt,
				ssoi.ServiceCharge,
				ssoi.ItemChoiceRID,
				ssoi.RecStatus,
				ssoi.UpdBy,
				ssoi.UpdDT,
				@sActionType AS RecordState
				FROM #sSetOrderItem AS ssoi
				FOR XML RAW('Record'),
						ROOT('DataSet')
			);
	
			INSERT INTO #sSetOrderItemRID (RowID)
			EXEC spa.SetOrderItem @pXML = @sOrderItemXML,                 -- xml
								  @pMainCompNo = @pMainCompNo,             -- int
								  @pTestMode = @pTestMode,               -- int
								  @pIsReturnRID = 'Y',           -- char(1)
								  @pNonceToken = @pNonceToken,            -- varchar(64)
								  @pErrCode = @pErrCode OUTPUT, -- int
								  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		SELECT 
		@sRowID = ssoir.RowID
		FROM #sSetOrderItemRID AS ssoir



		---------------------------


		-- call only when @pFoodPrintLocSettingRID has changed or it is a insert
		-- 1.3 call SetItemPrintLocation

		SELECT 
		@sIsPrintLocationInsert = 'Y'
		FROM dbo.ItemPrintLocation AS ipl
			INNER JOIN #sSetOrderItem AS ssoi
				ON ipl.OrderItemRID = ssoi.RowID and ipl.CompNo = ssoi.CompNo -- AND ipl.FoodPrintLocSettingRID = ssoi.FoodPrintLocSettingRID
		HAVING COUNT(*) = 0 


		IF
		@pIsSharedPage = 'N'
		AND 
		(
			(SELECT 
			COUNT(*)
			FROM dbo.ItemPrintLocation AS ipl
			INNER JOIN #sSetOrderItem AS ssoi
				ON ipl.OrderItemRID = ssoi.RowID and ipl.CompNo = ssoi.CompNo
			WHERE 
			ipl.FoodPrintLocSettingRID <> ssoi.FoodPrintLocSettingRID ) > 0	
			OR
			-- 本身共用個場館打印地點未入
			@sIsPrintLocationInsert = 'Y'
		)
		BEGIN	
			SET @sItemPrintLocationXML = ''
			SELECT @sItemPrintLocationXML = (
				SELECT
				@sRowID AS OrderItemRID,
				ssoi.CompNo AS CompNo,
				ssoi.FoodPrintLocSettingRID AS FoodPrintLocSettingRID,
				@sUpdBy AS UpdBy,
				@sNow AS UpdDT,
				CASE WHEN @sIsPrintLocationInsert = 'Y' THEN 'I' ELSE 'U' END AS RecordState
				FROM #sSetOrderItem AS ssoi
				FOR XML RAW('Record'),
						ROOT('DataSet')
			);


			EXEC spa.SetItemPrintLocation @pXML = @sItemPrintLocationXML,       -- xml
										  @pMainCompNo = @pMainCompNo,          -- int
										  @pTestMode = @pTestMode,              -- int
										  @pNonceToken = @pNonceToken,          -- varchar(64)
										  @pErrCode = @pErrCode OUTPUT,         -- int
										  @pErrMsg = @pErrMsg OUTPUT            -- nvarchar(200)
		
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

		END
		
		-- Return RowID
		SELECT 
		@sRowID AS RowID
		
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


	IF OBJECT_ID('tempdb..#sSetOrderItem') IS NOT NULL
		DROP TABLE #sSetOrderItem

	IF OBJECT_ID('tempdb..#sSetOrderItemRID') IS NOT NULL
		DROP TABLE #sSetOrderItemRID
	

END
GO
