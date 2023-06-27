SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReferrer]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetReferrer @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
							 @pJson = N'[{"RowID":0,"ReferrerName":"陳大文","BirthDate":"1979-05-01","IDType":"HKID","IDNo":"A525252525","RecStatus":"A","UpdBy":1000000000,"UpdDT":"2020-10-20T10:02:44.8375794"}]',
							 @pActionType = 'I',
							 @pMainCompNo = 10,
							 @pIsReturnRID = 'Y',
							 @pErrCode = @pErrCode OUTPUT,
							 @pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'Referrer', -- For RowID
		@sRowID					BIGINT			= 0,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode	INT, 
		NonceToken	VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetReferrer TABLE(
        RowID        BIGINT,
        ReferrerName NVARCHAR(50),
        BirthDate    DATE,
        IDType       VARCHAR(10),
        IDNo         VARCHAR(30),
        StartDate    DATE,
        RecStatus    CHAR(1),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7)
    );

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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetReferrer
	(
	    RowID,
	    ReferrerName,
	    BirthDate,
	    IDType,
	    IDNo,
	    StartDate,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		RowID,
        ReferrerName,
        BirthDate,
        IDType,
        IDNo,
        StartDate,
        RecStatus,
        UpdBy,
        UpdDT
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		ReferrerName	NVARCHAR(50)	'$.ReferrerName', 
		BirthDate		DATE			'$.BirthDate', 
		IDType			VARCHAR(10)		'$.IDType', 
		IDNo			VARCHAR(30)		'$.IDNo', 
		StartDate		DATE			'$.StartDate', 
		RecStatus		CHAR(1)			'$.RecStatus', 
		UpdBy			BIGINT			'$.UpdBy', 
		UpdDT			DATETIME2(7)	'$.UpdDT'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY

		
		IF (
			(SELECT COUNT(1) 
			FROM @vDataSet_SetReferrer AS vdssr
			INNER JOIN dbo.Referrer AS r
				ON vdssr.ReferrerName = r.ReferrerName 
			WHERE 
			r.RecStatus = 'A'
			AND @pActionType = 'I'
			AND (vdssr.BirthDate = r.BirthDate OR vdssr.IDNo = r.IDNo)
			) > 0 
			

		)
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'推薦人的 姓名 + 出生日期 / 姓名 + 證件編號 有重複, 不能建立記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (
			(SELECT COUNT(1) 
			FROM @vDataSet_SetReferrer AS vdssr
			INNER JOIN dbo.Referrer AS r
				ON vdssr.ReferrerName = r.ReferrerName 
				AND r.RowID <> vdssr.RowID
			WHERE 
			r.RecStatus = 'A' 
			AND @pActionType = 'U'
			AND (vdssr.BirthDate = r.BirthDate OR vdssr.IDNo = r.IDNo)
			) > 0 
		
		)
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'推薦人的 姓名 + 出生日期 / 姓名 + 證件編號 有重複, 不能修改記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END

	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		IF @pActionType = 'I'
		BEGIN								
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

			INSERT INTO dbo.Referrer
			(
			    RowID,
			    CrtTimestamp,
			    ReferrerName,
			    BirthDate,
			    IDType,
			    IDNo,
			    StartDate,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT 
                @sRowID,                
				@sUpdDt AS CrtTimestamp,
                vdssr.ReferrerName,
                vdssr.BirthDate,
                vdssr.IDType,
                vdssr.IDNo,
                vdssr.StartDate,
                vdssr.RecStatus,
                vdssr.UpdBy,
                @sUpdDt AS UpdDT
			FROM @vDataSet_SetReferrer vdssr

			UPDATE vdssr SET vdssr.RowID = @sRowID FROM @vDataSet_SetReferrer vdssr
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE 
				r
			SET
				r.ReferrerName = tmp.ReferrerName, 
				r.BirthDate = tmp.BirthDate, 
				r.IDType = tmp.IDType, 
				r.IDNo = tmp.IDNo, 
				r.StartDate = tmp.StartDate, 
				r.RecStatus = tmp.RecStatus, 
				r.UpdBy = tmp.UpdBy,
				r.UpdDT = @sUpdDt
			FROM dbo.Referrer r
			INNER JOIN @vDataSet_SetReferrer tmp 				
				ON tmp.RowID = r.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN											
			--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR('Deleted operation is not allowed', 16, 1);
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetReferrer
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
