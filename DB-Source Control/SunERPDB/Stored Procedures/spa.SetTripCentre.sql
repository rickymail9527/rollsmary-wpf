SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripCentre]
/*
	Description:
	************
	This SP is used to insert or update dbo.TripCentre

	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'TripCentre', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetTripCentre TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		RefNo				VARCHAR(30),
		RecTitle			NVARCHAR(100),
		IsDefaultTitle		CHAR(1),
		CustName			NVARCHAR(50),
		StartDate			DATE,
		EndDate				DATE,
		RecStatus			VARCHAR(20),
		CurrCode			VARCHAR(3),
		MaxCapitalAmt		NUMERIC(18, 4),
		TtlCapitalAmt		NUMERIC(18, 4),
		RollingAmt			NUMERIC(18, 4),
		RollingMultiple		NUMERIC(12, 6),
		WinLoss				NUMERIC(18, 4),
		CommAmt				NUMERIC(18, 4),
		BonusShareAmt		NUMERIC(18, 4),
		BonusShareSettleAmt NUMERIC(18, 4),
		Remark				nvarchar(2000),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);
	--SELECT
 --       RowID
	--FROM @vDataSet_SetTripCentre
	--RETURN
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



	INSERT INTO @vDataSet_SetTripCentre
	(
	    RowID, 
		CrtTimestamp,
		AgentCodeIn,
		RefNo,
		RecTitle,
		IsDefaultTitle,
		CustName,
		StartDate,
		EndDate,
		RecStatus,
		CurrCode,
		MaxCapitalAmt,
		TtlCapitalAmt,
		RollingAmt,
		RollingMultiple,
		WinLoss,
		CommAmt,
		BonusShareAmt,
		BonusShareSettleAmt,
		Remark,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID, 
		CrtTimestamp,
		AgentCodeIn,
		RefNo,
		RecTitle,
		IsDefaultTitle,
		CustName,
		StartDate,
		EndDate,
		RecStatus,
		CurrCode,
		MaxCapitalAmt,
		TtlCapitalAmt,
		RollingAmt,
		RollingMultiple,
		WinLoss,
		CommAmt,
		BonusShareAmt,
		BonusShareSettleAmt,
		Remark,
	    UpdBy,
	    UpdDT,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
		RefNo	VARCHAR(30)	'$.RefNo',
		RecTitle	NVARCHAR(100) '$.RecTitle',
		IsDefaultTitle	CHAR(1)	'$.IsDefaultTitle',
		CustName	NVARCHAR(50)	'$.CustName',
		StartDate	DATE	'$.StartDate',
		EndDate		DATE	'$.EndDate',
		RecStatus	VARCHAR(20)	'$.RecStatus',
		CurrCode	VARCHAR(3)	'$.CurrCode',
		MaxCapitalAmt	NUMERIC(18,4)	'$.MaxCapitalAmt',
		TtlCapitalAmt	NUMERIC(18,4)	'$.TtlCapitalAmt',
		RollingAmt		NUMERIC(18,4)	'$.RollingAmt',
		RollingMultiple	NUMERIC(12,6)	'$.RollingMultiple',
		WinLoss		NUMERIC(18,4)	'$.WinLoss',
		CommAmt		NUMERIC(18,4)	'$.CommAmt',
		BonusShareAmt	NUMERIC(18,4)	'$.BonusShareAmt',
		BonusShareSettleAmt	NUMERIC(18,4)	'$.BonusShareSettleAmt',
		Remark		NVARCHAR(2000)	'$.Remark',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDT	DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetTripCentre))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetTripCentre WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.TripCentre
					(
					    RowID, 
						CrtTimestamp,
						AgentCodeIn,
						RefNo,
						RecTitle,
						IsDefaultTitle,
						CustName,
						StartDate,
						EndDate,
						RecStatus,
						CurrCode,
						MaxCapitalAmt,
						TtlCapitalAmt,
						RollingAmt,
						RollingMultiple,
						WinLoss,
						CommAmt,
						BonusShareAmt,
						BonusShareSettleAmt,
						Remark,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
					    @sUpdDT AS CrtTimestamp,
						AgentCodeIn,
						RefNo,
						RecTitle,
						IsDefaultTitle,
						CustName,
						StartDate,
						EndDate,
						RecStatus,
						CurrCode,
						MaxCapitalAmt,
						TtlCapitalAmt,
						RollingAmt,
						RollingMultiple,
						WinLoss,
						CommAmt,
						BonusShareAmt,
						BonusShareSettleAmt,
						Remark,
						UpdBy,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetTripCentre
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetTripCentre SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentre where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET
						RecTitle = tmp.RecTitle,
						IsDefaultTitle = tmp.IsDefaultTitle,
						CustName = tmp.CustName,
						StartDate = tmp.StartDate,
						EndDate = tmp.EndDate,
						RecStatus = tmp.RecStatus,
						CurrCode = tmp.CurrCode,
						MaxCapitalAmt = tmp.MaxCapitalAmt,
						TtlCapitalAmt = tmp.TtlCapitalAmt,
						RollingAmt = tmp.RollingAmt,
						RollingMultiple = tmp.RollingMultiple,
						WinLoss = tmp.WinLoss,
						CommAmt = tmp.CommAmt,
						BonusShareAmt = tmp.BonusShareAmt,
						BonusShareSettleAmt = tmp.BonusShareSettleAmt,
						Remark= tmp.Remark,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDT

					FROM dbo.TripCentre tc
					INNER JOIN @vDataSet_SetTripCentre tmp 
						ON tmp.RowID = tc.RowID
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentre where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
							tc
						SET
							RecStatus = 'CANCELLED',
							UpdBy = tmp.UpdBy,
							UpdDT = @sUpdDT						
					FROM dbo.TripCentre tc
						INNER JOIN @vDataSet_SetTripCentre tmp 
						ON tmp.RowID = tc.RowID
					WHERE tmp.wRowNum = @sLoopStart 
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetTripCentre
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
