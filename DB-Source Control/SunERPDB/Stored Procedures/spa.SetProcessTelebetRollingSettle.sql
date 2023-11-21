SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetRollingSettle]
/*
	版面: 
*/
(
    @pPitDate				DATE,
	@pUpdBy					BIGINT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

	/*		
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);
	EXEC [spa].[SetProcessTelebetRollingSettle] @pPitDate = '2022-10-02',     -- date
												@pUpdBy = 1000000000,                  -- bigint
												@pTestMode = 0,               -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE
		@sBeginTranCount		INT = 0,
		
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),  
		@sXMLStr				NVARCHAR(MAX)	-- For Update Record

	------------------------------------------------------------------------------------
	-- 1. Check Settle date record
	IF ((
		SELECT COUNT(1) 
		FROM dbo.TelebetRollingSettleTran trst
		WHERE trst.PitDate = @pPitDate
		) > 0)
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_SETTLE_IS_EXIST'
		RETURN;
	END

	------------------------------------------------------------------------------------
	DECLARE @sCommRate AS TABLE (
		CurrCode VARCHAR(3),
		Ratio NUMERIC(12,6),
		CommRate NUMERIC(12,6)
	)

	INSERT INTO @sCommRate ( CurrCode, Ratio, CommRate)
	VALUES  ('PHP', 0, 1.4),
			('PHP', 45, 0),
			('HKD', 0, 1.85),
			('HKD', 50, 0.75),
			('HKD', 80, 0),
			('UDC', 0, 1.9),
			('UDC', 50, 0.9),
			('UDC', 85, 0)

			
	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		IF @sBeginTranCount = 0 
		BEGIN
	        BEGIN TRAN
	    END

		SELECT @sXMLStr = (
			SELECT 
				0 AS RowID,
				ps.PitDate AS PitDate,
				ps.PitYear AS PitYear,
				ps.PitMonth AS PitMonth, 
				ma.wAgentCodeIn AS AgentCodeIn, 
				tt.CurrCode AS CurrCode,
				SUM(ttds.Rolling * ISNULL(scr.CommRate, 0)) / 100 AS RollingCommission,
				'' AS UUID,
				'O' AS SysStatus,
				@pUpdBy AS UpdBy
			FROM dbo.TelebetTranDailySettlement ttds
			INNER JOIN dbo.TelebetTran tt
				ON tt.AdmissionID = ttds.AdmissionID
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = tt.AgentCodeIn
			INNER JOIN RollsMary.dbo.mCustomer mc
				ON tt.CustomerRID = mc.RowID
			INNER JOIN dbo.PitShift ps
				ON ps.PitDate = @pPitDate
				AND ttds.CompNo = ps.CompNo
			LEFT JOIN @sCommRate scr
				ON scr.CurrCode = tt.CurrCode
				AND scr.Ratio = tt.Ratio
			WHERE ttds.PitDate = @pPitDate
			GROUP BY 
				ps.PitDate,
				ps.PitYear,
				ps.PitMonth, 
				ma.wAgentCodeIn, 
				tt.CurrCode
			FOR XML RAW('Record'),
				ROOT('DataSet')
		)

		EXEC [spa].[SetTelebetRollingSettleTran] @pXML = @sXMLStr,                 -- xml
		                                         @pActionType = 'I',            -- char(1)
		                                         @pMainCompNo = 33,             -- int
		                                         @pTestMode = 0,               -- int
		                                         @pNonceToken = '',            -- varchar(64)
		                                         @pReturnResultSet = 'N',       -- char(1)
		                                         @pErrCode = @pErrCode OUTPUT, -- int
		                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		


		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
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
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 33, 33, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	--*/
END









GO
