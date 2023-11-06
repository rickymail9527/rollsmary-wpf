SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Supreme_SetProcessLimo]
(
	/*
	Description:
	************
	OP# 45398 SunSupreme上訂Limo
	Set Process SP

	apiSet.Supreme_SetProcessLimo

	Remarks: 
	********
	暫時得INSERT OPERATION ONLY

	Example Execution:
	******************

	*/
	@pBaseJson nvarchar(max),
	@pJson  nvarchar(max),
	@pDtlJson  nvarchar(max),
	@pResultJson NVARCHAR(MAX) OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;


	DECLARE 
	@sBeginTranCount INT = 0,
	@sNow DATETIME2(7) = [dbo].[fnUTC8Now](),
	@sIsReturnResult CHAR(1),
	@sRowID BIGINT,
	@sRefNo VARCHAR(10),
	@sJson NVARCHAR(MAX),
	@sBaseJson		NVARCHAR(MAX),
	@sMainCompNo INT = 95,
	@sTestMode INT = 0 -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test


	CREATE TABLE #sReturnRID
    (
        RowID BIGINT,
    );

	CREATE TABLE #sSetSupremeLimo (	
		RefNo				VARCHAR(10), 
		AgentCodeIn			VARCHAR(14), 
		DialCode			VARCHAR(5), 
		Tel					VARCHAR(50), 
		ReqAgentCodeIn		VARCHAR(14), 
		BookingDT			DATETIME2(7), 
		PassengerNum		INT, 
		Remark				NVARCHAR(500), 
		RecStatus			VARCHAR(15), 
		OrderRid			BIGINT
	
	)


	CREATE TABLE #sSetSupremeLimoDtl (
		LimoRid				BIGINT,
		SeqNo				INT,
		PointName			NVARCHAR(20),
		Latitude			NUMERIC(14,10),  
		Longitude			NUMERIC(14,10)	
	
	);


	 
	SELECT *
    INTO #sBaseJsonDataTable
    FROM dbo.fnGetBaseJson(@pBaseJson);

    IF EXISTS (SELECT 1 FROM #sBaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
               @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'),
               @sTestMode = ISNULL(b.TestMode, 0)
        FROM #sBaseJsonDataTable b;
    END;


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	 BEGIN TRY
        
		INSERT INTO #sSetSupremeLimo
		(
		    RefNo,
		    AgentCodeIn,
		    DialCode,
		    Tel,
		    ReqAgentCodeIn,
		    BookingDT,
		    PassengerNum,
		    Remark,
		    RecStatus,
		    OrderRid
		)
		SELECT
		RefNo,
		AgentCodeIn,
		DialCode,
		Tel,
		ReqAgentCodeIn,
		BookingDT,
		PassengerNum,
		Remark,
		RecStatus,
		OrderRid
		FROM OPENJSON(@pJson)
		WITH 
		(
			RefNo			VARCHAR(10)	'$.RefNo', 
			AgentCodeIn		VARCHAR(14) '$.AgentCodeIn',
			DialCode		VARCHAR(5)	'$.DialCode',
			Tel				VARCHAR(50)	'$.Tel',
			ReqAgentCodeIn	VARCHAR(14)  '$.ReqAgentCodeIn',
			CrtTimestamp	DATETIME2(7) '$.CrtTimestamp',
			BookingDT		DATETIME2(7) '$.BookingDT',
			PassengerNum	INT			'$.PassengerNum',
			Remark			NVARCHAR(500)	'$.Remark',
			RecStatus		VARCHAR(15)		'$.RecStatus',
			OrderRid		BIGINT	'$.OrderRid'
		);
		
		INSERT INTO #sSetSupremeLimoDtl
		(
		    -- RowID,
		    LimoRid,
		    SeqNo,
		    PointName,
		    Latitude,
		    Longitude
		)
		SELECT
		-- RowID,
		LimoRid,
		SeqNo,
		PointName,
		Latitude,
		Longitude
		FROM OPENJSON(@pDtlJson)
		WITH
		(
			-- RowID			BIGINT			'$.RowID',
			LimoRid			BIGINT			'$.LimoRid',
			SeqNo			INT				'$.SeqNo',
			PointName		NVARCHAR(20)	'$.PointName',
			Latitude		NUMERIC(14,10)	'$.Latitude',
			Longitude		NUMERIC(14,10)	'$.Longitude'
		);
		
		IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		EXEC util.GenRefNo 
		@pRecType = 'SUPREME_LIMO',          -- varchar(30)
		@pRefNo = @sRefNo OUTPUT -- varchar(50)


		-- SetSupremeLimo
		SET @sJson = '';
		SET @sJson =
		(
			SELECT
			0 AS RowID,
            @sRefNo AS RefNo,
            sssl.AgentCodeIn,
            sssl.DialCode,
            sssl.Tel,
            sssl.ReqAgentCodeIn,
            @sNow AS CrtTimestamp,
            sssl.BookingDT,
            sssl.PassengerNum,
            sssl.Remark,
            sssl.RecStatus,
            sssl.OrderRid,
            @sNow AS UpdDT,
			'I' AS RecordState
			FROM #sSetSupremeLimo AS sssl
			FOR JSON PATH, INCLUDE_NULL_VALUES
		);
		INSERT INTO #sReturnRID
		(
		    RowID
		)
		EXEC spa.SetSupremeLimo @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                        @pJson = @sJson,                       -- nvarchar(max)
		                        @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
		                        @pErrCode = @pErrCode OUTPUT,       -- int
		                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
		
		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;


		UPDATE ssld
		SET ssld.LimoRid = srr.RowID
		FROM #sSetSupremeLimoDtl ssld, #sReturnRID AS srr


		-- SetSupremeLimoDtl
		SET @sJson = '';
		SET @sJson = (
			Select 0 AS RowID,
                   sssld.LimoRid,
                   sssld.SeqNo,
                   sssld.PointName,
                   sssld.Latitude,
                   sssld.Longitude,
                   @sNow AS CrtTimestamp,
                   @sNow AS UpdDT,
				   'I' AS RecordState
			FROM #sSetSupremeLimoDtl AS sssld
			FOR JSON PATH, INCLUDE_NULL_VALUES
	
		)

		SET @sBaseJson = [dbo].[fnModifyIsReturnResult](@pBaseJson, 'N');
		EXEC spa.SetSupremeLimoDtl @pBaseJson = @sBaseJson,                   -- nvarchar(max)
		                           @pJson = @sJson,                       -- nvarchar(max)
		                           @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
		                           @pErrCode = @pErrCode OUTPUT,       -- int
		                           @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END


		--Return
        SET @pResultJson =
        (
            SELECT RowID FROM #sReturnRID FOR JSON PATH
        );


		 IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT RowID
            FROM #sReturnRID;
        END;

        IF @sBeginTranCount = 0
           AND @@TRANCOUNT > 0
        BEGIN
            IF @sTestMode = 1
            BEGIN
                ROLLBACK;
            END;
            ELSE
            BEGIN
                COMMIT;
            END;
        END;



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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sReturnRID') IS NOT NULL
        DROP TABLE #sReturnRID;

    IF OBJECT_ID('tempdb..#sBaseJsonDataTable') IS NOT NULL
        DROP TABLE #sBaseJsonDataTable;

	IF OBJECT_ID('tempdb..#sSetSupremeLimo') IS NOT NULL
        DROP TABLE #sSetSupremeLimo;

	IF OBJECT_ID('tempdb..#sSetSupremeLimoDtl') IS NOT NULL
        DROP TABLE #sSetSupremeLimoDtl;

END;
GO
