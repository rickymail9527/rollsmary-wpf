SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTripCentre]

/*
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	Set Process SP

	Remarks: 
	********

	checking  (done)
	call Log sp (後補)
	call Recall sp (後補)


	Example Execution:
	******************


	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pDtlJson			NVARCHAR(MAX),
	@pRecSource			VARCHAR(20),
	@pUpdBy				BIGINT,
    @pMainCompNo		INT,
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount	INT = 0,
	-- @sNewRowID			BIGINT = 0, --the rowid after inserting the 
	@sJson				NVARCHAR(MAX),
	-- @sTripCentreRID		BIGINT,
	@sRefNo				VARCHAR(50),
	@sRecTitle			NVARCHAR(100),
	@sNow				DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken		VARCHAR(64)


	-- temp tables
	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	
	CREATE TABLE #sSetTripCentre_DataSet(
		RowID			BIGINT,
		-- CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		-- RefNo				VARCHAR(30),
		RecTitle			NVARCHAR(100),
		IsDefaultTitle		CHAR(1),
		CustName			NVARCHAR(50),
		StartDate			DATE,
		EndDate				DATE,
		RecStatus			VARCHAR(20),
		CurrCode			VARCHAR(3),
		Remark				nvarchar(2000),
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #sSetTripCentreDtl_DataSet(
		RowID				BIGINT,
		TripCentreRID		BIGINT,
		RefTable			VARCHAR(50),
		RefRID				BIGINT,
		RefNo				VARCHAR(50),
		RecType				VARCHAR(20),
		RecStatus			CHAR(1),
		RecordState			VARCHAR(1)
	)



	CREATE TABLE #sReturnRID (
		RowID BIGINT
	)


	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	



	INSERT INTO #sSetTripCentre_DataSet
	(
	    RowID,
	    AgentCodeIn,
	    RecTitle,
	    IsDefaultTitle,
	    CustName,
	    StartDate,
	    EndDate,
	    RecStatus,
	    CurrCode,
	    Remark,
	    RecordState
	)
	SELECT
		RowID,
	    AgentCodeIn,
	    RecTitle,
	    IsDefaultTitle,
	    CustName,
	    StartDate,
	    EndDate,
	    RecStatus,
	    CurrCode,
	    Remark,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
		RecTitle	NVARCHAR(100) '$.RecTitle',
		IsDefaultTitle	CHAR(1)	'$.IsDefaultTitle',
		CustName	NVARCHAR(50)	'$.CustName',
		StartDate	DATE	'$.StartDate',
		EndDate		DATE	'$.EndDate',
		RecStatus	VARCHAR(20)	'$.RecStatus',
		CurrCode	VARCHAR(3)	'$.CurrCode',
		Remark		NVARCHAR(2000)	'$.Remark',
		RecordState	VARCHAR(1)	'$.RecordState'
	)

	INSERT INTO #sSetTripCentreDtl_DataSet
	(
	    RowID,
	    TripCentreRID,
	    RefTable,
	    RefRID,
	    RefNo,
	    RecType,
	    RecStatus,
	    RecordState
	)
	SELECT
		RowID,
	    TripCentreRID,
	    RefTable,
	    RefRID,
	    RefNo,
	    RecType,
	    RecStatus,
	    RecordState
	FROM OPENJSON(@pDtlJson) WITH (
		RowID BIGINT '$.RowID', 
		TripCentreRID BIGINT '$.TripCentreRID', 
		RefTable	NVARCHAR(50) '$.RefTable',
		RefRID BIGINT '$.RefRID', 
		RefNo	NVARCHAR(50) '$.RefNo',
		RecType	NVARCHAR(20) '$.RecType',
		RecStatus	CHAR(1) '$.RecStatus',
		RecordState	VARCHAR(1)	'$.RecordState'
	)




	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	BEGIN TRY
		

		-- checking


		IF (
		SELECT
		COUNT(1)
		FROM #sSetTripCentre_DataSet AS sstcds WHERE sstcds.RecordState = 'I'
		) > 0
		AND
		(
		SELECT
		COUNT(1)
		FROM #sSetTripCentreDtl_DataSet AS sstcdds
		) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'新增旅程記錄時不能新增博彩記錄/訂務記錄/貨品記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END
		

		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentreDtl_DataSet AS sstcdds
			INNER JOIN dbo.TripCentre tc
				ON tc.RowID = sstcdds.TripCentreRID
		) = 0
		AND 
		(
			SELECT COUNT(1)
			FROM #sSetTripCentreDtl_DataSet AS sstcdds
		) <> 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'找不到相關旅程記錄, 不能修改博彩記錄/訂務記錄/貨品記錄';
			RAISERROR(@pErrMsg, 11, 1);

		END

		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentre_DataSet AS sstcds
			INNER JOIN dbo.TripCentre tc
				ON tc.RowID = sstcds.RowID
			WHERE sstcds.RecordState = 'U'
		) = 0
		AND 
		(
			SELECT COUNT(1)
			FROM #sSetTripCentre_DataSet AS sstcds
			WHERE sstcds.RecordState = 'U'
		) <> 0
		BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N'找不到相關旅程記錄, 不能修改旅程記錄';
			RAISERROR(@pErrMsg, 11, 1);

		END

		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentre_DataSet AS sstcds
			INNER JOIN dbo.TripCentre tc
				ON tc.RowID = sstcds.RowID
			WHERE 
			sstcds.RecordState = 'U' AND tc.RecStatus NOT IN ( 'EDITING', 'PENDING')
		) > 0
		OR 
		(
			SELECT
			COUNT(1)
			FROM #sSetTripCentreDtl_DataSet AS sstcdds
			INNER JOIN dbo.TripCentre AS tc
				ON tc.RowID = sstcdds.TripCentreRID
			WHERE 
			tc.RecStatus NOT IN ( 'EDITING', 'PENDING')
		) > 0

		BEGIN
			SET @pErrCode = 4;
			SET @pErrMsg =  N'旅程狀態非"處理中"/"修改中"時, 不能修改相關資料及記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentreDtl_DataSet AS sstcdds
			INNER JOIN dbo.TripCentreDtl AS tcd
				ON sstcdds.RefTable = tcd.RefTable AND sstcdds.RefRID = tcd.RefRID
		) > 0 
		BEGIN
			SET @pErrCode = 5;
			SET @pErrMsg =  N'有旅程的相關記錄已存在, 不能新增記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END
		

		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentre_DataSet AS sstcds
			WHERE sstcds.RecordState = 'I'
			AND sstcds.RecStatus <> 'PENDING'
		) > 0
		BEGIN
			SET @pErrCode = 6;
			SET @pErrMsg =  N'新增旅程時, 狀態必須為"處理中"';
			RAISERROR(@pErrMsg, 11, 1);
		END
		
		-- handle Dtl first

		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentreDtl_DataSet AS sstcdds
		) > 0
		BEGIN

			SET @sJson = ''
			SELECT @sJson = 
				(SELECT
					0 AS RowID,
					@sNow AS CrtTimestamp,
					sstcdds.TripCentreRID,
					sstcdds.RefTable,
					sstcdds.RefRID,
					sstcdds.RefNo,
					sstcdds.RecType,
					sstcdds.RecStatus,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT,
					'I' AS RecordState
				FROM #sSetTripCentreDtl_DataSet AS sstcdds
				FOR JSON PATH, INCLUDE_NULL_VALUES
				)
				EXEC spa.SetTripCentreDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
				                          @pJson = @sJson,                 -- nvarchar(max)
				                          @pMainCompNo = @pMainCompNo,             -- int
				                          @pIsReturnRID = 'N',           -- char(1)
				                          @pErrCode = @pErrCode OUTPUT, -- int
				                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END

		-- HANDLE Header
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		IF (
			SELECT
			COUNT(1)
			FROM #sSetTripCentre_DataSet AS sstcds
		) > 0 
		BEGIN
			
			-- Gen IsDefaultTitle
			
			SELECT
			@sRecTitle = FORMAT(sstcds.StartDate , 'MM-dd') + N'~' + FORMAT(sstcds.EndDate , 'MM-dd') + N' ' + sstcds.CustName + N'的旅程' 
			FROM #sSetTripCentre_DataSet AS sstcds
			WHERE sstcds.IsDefaultTitle = 'Y'
			

			-- Gen RefNo
			IF (
				SELECT
				COUNT(1)
				FROM #sSetTripCentre_DataSet AS sstcds
				WHERE sstcds.RowID = 0
			) > 0
			BEGIN
				EXEC util.GenRefNo 
								@pRecType = 'TRIP_CENTRE',          -- varchar(30)
								@pRefNo = @sRefNo OUTPUT -- varchar(50)
			END

			

			SET @sJson = ''
			SELECT @sJson = 
				(SELECT
				sstcds.RowID,
				CASE WHEN sstcds.RowID = 0 THEN @sNow ELSE tc.CrtTimestamp END AS CrtTimestamp,
				sstcds.AgentCodeIn,
				CASE WHEN sstcds.RowID = 0 THEN @sRefNo ELSE tc.RefNo END AS RefNo,
				CASE WHEN sstcds.IsDefaultTitle = 'Y' THEN @sRecTitle ELSE sstcds.RecTitle END AS RecTitle,
				sstcds.IsDefaultTitle,
				sstcds.CustName,
				sstcds.StartDate,
				sstcds.EndDate,
				CASE WHEN sstcds.RowID = 0 THEN 'PENDING' ELSE sstcds.RecStatus END AS RecStatus,
				sstcds.CurrCode,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.MaxCapitalAmt END AS MaxCapitalAmt,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.TtlCapitalAmt END AS TtlCapitalAmt,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.RollingAmt END AS RollingAmt,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.RollingMultiple END AS RollingMultiple,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.WinLoss END AS WinLoss,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.CommAmt END AS CommAmt,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.BonusShareAmt END AS BonusShareAmt,
				CASE WHEN sstcds.RowID = 0 THEN 0 ELSE tc.BonusShareSettleAmt END AS BonusShareSettleAmt,
				sstcds.Remark,
				@pUpdBy AS UpdBy,
				@sNow AS UpdDT,
				CASE WHEN sstcds.RowID = 0 THEN 'I' ELSE 'U' END AS RecordState
				FROM #sSetTripCentre_DataSet AS sstcds
				LEFT JOIN dbo.TripCentre AS tc
					ON tc.RowID = sstcds.RowID
				FOR JSON PATH, INCLUDE_NULL_VALUES)


			INSERT INTO #sReturnRID
			(
			    RowID
			)
			EXEC spa.SetTripCentre @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                       @pJson = @sJson,                 -- nvarchar(max)
			                       @pMainCompNo = @pMainCompNo,             -- int
			                       @pIsReturnRID = 'Y',           -- char(1)
			                       @pErrCode = @pErrCode OUTPUT, -- int
			                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

		END




		-- LOG  sp (後補)

		-- RECAL sp (後補)


		IF (@pIsReturnRID = 'Y') BEGIN	
			IF (
			SELECT COUNT(1) FROM #sSetTripCentre_DataSet AS sstcds
			) > 0 
			BEGIN
				SELECT 
				RowID 
				FROM #sReturnRID AS sri
			END
			ELSE 
			BEGIN
				SELECT
				sstcdds.TripCentreRID AS RowID
				FROM #sSetTripCentreDtl_DataSet AS sstcdds
			END
		END


		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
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
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


		IF OBJECT_ID('tempdb..#sReturnRID') IS NOT NULL
		DROP TABLE #sReturnRID

END
GO
