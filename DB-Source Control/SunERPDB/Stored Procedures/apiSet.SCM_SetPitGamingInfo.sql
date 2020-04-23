SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_SetPitGamingInfo] (
	/*
		
		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)
		EXEC [apiSet].[SCM_SetPitGamingInfo] N'<DataSet><AdmissionID="1" RecType="CAPITAL" Amount="10000" /></DataSet>',0, @sErrCode OUTPUT, @sErrMsg OUTPUT
		SELECT @sErrCode, @sErrMsg

		Remark:OP#24350,海外現場路紙機加On/off tag，存本金，輸贏數，離檯數
	*/
	@pXML XML,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @vDataSet_SCM_SetPitGamingInfo TABLE(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		AdmissionID BIGINT,
		CrtTimestamp DATETIME2(7),
		RecType VARCHAR(20),
		Amount NUMERIC(18,4)
	)

	DECLARE @sBeginTranCount INT = 0,
			@sRecCount INT = 0,
	        @sCurrIndex INT = 1,
			@sNow	DATETIME2(7) = dbo.fnUTC8Now()

	INSERT INTO @vDataSet_SCM_SetPitGamingInfo
	(
	    RowID,
		AdmissionID,
	    CrtTimestamp,
	    RecType,
	    Amount
	)
	SELECT
		0, --api是不會傳的
		AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'),
		@sNow, --api是不會傳的
		RecType = T.tmp.value('@RecType', 'VARCHAR(20)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	SET @pErrCode = 0
	SET @pErrMsg = ''

	IF NOT EXISTS(SELECT 1 FROM @vDataSet_SCM_SetPitGamingInfo)
	BEGIN
		SET @pErrCode = 1000
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'
		RAISERROR (@pErrMsg, 16, 1);
	END

	IF EXISTS(SELECT 1 
			  FROM @vDataSet_SCM_SetPitGamingInfo ds
			  WHERE ISNULL(ds.AdmissionID,0) = 0 OR
				    ISNULL(ds.RecType,'') NOT IN ('CAPITAL','WINLOSS','CHECKOUT','TIPS'))
	BEGIN
		SET @pErrCode = 1000
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'
		RAISERROR (@pErrMsg, 16, 1);
	END

	IF EXISTS(SELECT 1 
			  FROM @vDataSet_SCM_SetPitGamingInfo ds
			  WHERE ISNULL(ds.RecType,'') IN ('WINLOSS','CHECKOUT')
			  GROUP BY ds.RecType
			  HAVING COUNT(1) > 1)
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_PARAMETER_DUPICATE'
		RAISERROR (@pErrMsg, 16, 1);
	END

	
	IF ISNULL(@pErrCode,0) = 0 AND ISNULL(@pErrMsg,'') = ''
	BEGIN
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		DECLARE @sXMLStr NVARCHAR(MAX) = ''

		--RecType 的記錄每個AdmissionID隻可以有一條，如果存在就直接update
		IF EXISTS(SELECT 1 
				  FROM @vDataSet_SCM_SetPitGamingInfo ds
				  INNER JOIN dbo.PitGamingInfo pgi ON pgi.AdmissionID = ds.AdmissionID AND pgi.RecType = ds.RecType)
		BEGIN
			UPDATE ds
			SET ds.RowID = pgi.RowID, ds.CrtTimestamp = pgi.CrtTimestamp
            FROM @vDataSet_SCM_SetPitGamingInfo ds
			INNER JOIN  dbo.PitGamingInfo pgi ON pgi.AdmissionID = ds.AdmissionID AND pgi.RecType = ds.RecType
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_SCM_SetPitGamingInfo WHERE ISNULL(RowID,0) = 0)
		BEGIN
			SELECT @sXMLStr = (
				SELECT 
					0 AS RowID,
					ds.AdmissionID,
					@sNow AS CrtTimestamp,
					ds.RecType,
				    ds.Amount
				FROM @vDataSet_SCM_SetPitGamingInfo ds
				WHERE ISNULL(ds.RowID,0) = 0
				FOR XML RAW('Record'),
					ROOT('DataSet')
			)

			EXEC spa.SetPitGamingInfo @pXML = @sXMLStr,                 -- xml
			                          @pActionType = 'I',            -- char(1)
			                          @pMainCompNo = 0,             -- int
			                          @pTestMode = 0,               -- int
			                          @pNonceToken = '',            -- varchar(64)
			                          @pReturnResultSet = 'N',       -- char(1)
			                          @pErrCode = @pErrCode OUTPUT, -- int
			                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
        END
		
		IF EXISTS(SELECT 1 FROM @vDataSet_SCM_SetPitGamingInfo WHERE ISNULL(RowID,0) > 0)
		BEGIN
			SELECT @sXMLStr = (
				SELECT 
					ds.RowID,
					ds.AdmissionID,
					ds.CrtTimestamp,
					ds.RecType,
					ds.Amount
				FROM @vDataSet_SCM_SetPitGamingInfo ds
				WHERE ISNULL(ds.RowID,0) > 0
				FOR XML RAW('Record'),
					ROOT('DataSet')
			)

			EXEC spa.SetPitGamingInfo @pXML = @sXMLStr,                 -- xml
			                          @pActionType = 'U',            -- char(1)
			                          @pMainCompNo = 0,             -- int
			                          @pTestMode = 0,               -- int
			                          @pNonceToken = '',            -- varchar(64)
			                          @pReturnResultSet = 'N',       -- char(1)
			                          @pErrCode = @pErrCode OUTPUT, -- int
			                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
	END
END TRY
BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	
	IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END
	ELSE
		THROW
END CATCH
GO
