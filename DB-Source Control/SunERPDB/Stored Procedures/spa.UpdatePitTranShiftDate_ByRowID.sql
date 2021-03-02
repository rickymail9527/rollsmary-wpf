SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[UpdatePitTranShiftDate_ByRowID]
	@pPitTranRID	BIGINT ,
	@pUpdBy			BIGINT,
    @pMainCompNo	INT,     
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
	
DECLARE
    @sBeginTranCount		INT = 0,		
	@sUUID					VARCHAR(30),
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sIsNextShiftCheckIn		CHAR(1), -- added on 27/05/2019
	@sCurrShift DATETIME2(7),
	@sCurrPitDate DATE
		
	DECLARE 
	@sCageCodeIn VARCHAR(14);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	SELECT @sCurrShift =  dbo.fnShiftCurrEndDT()
	;WITH ctePitDateDetail AS (
	SELECT 
	CompNo,
	CageCodeIn,
	IsNextShiftCheckIn -- added on 27/05/2019
	FROM dbo.PitTran WHERE RowID = @pPitTranRID)

	-- Current PitDate and save IsNewShiftCheckIn

	SELECT 
		@sCageCodeIn = cpdd.CageCodeIn,
		@sCurrPitDate = ps.PitDate,
		@sIsNextShiftCheckIn = cpdd.IsNextShiftCheckIn   -- added on 27/05/2019
	FROM dbo.PitShift ps
	INNER JOIN ctePitDateDetail cpdd
	ON cpdd.CompNo = ps.CompNo
	AND cpdd.CageCodeIn = ps.CageCodeIn
	AND @sCurrShift = ps.EndDT

	--SELECT @sIsNewShiftCheckIn = pt.IsNewShiftCheckIn 
	--FROM dbo.PitTran pt WHERE RowID = @pPitTranRID



	
	
	BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		DECLARE @sNextShiftPitDate DATE = DATEADD(DAY, 1, @sCurrPitDate) 
		-- TODO: check checkin flag
		--搬上更
		--PitTranRoll全部搬
			IF @sIsNextShiftCheckIn = 'Y' -- if else added on 27/05/2019
			BEGIN
			
				UPDATE dbo.PitTran SET PitDate = @sCurrPitDate, IsNextShiftCheckIn = 'N' , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE RowID = @pPitTranRID 
				UPDATE dbo.PitTranRoll SET PitDate = @sCurrPitDate , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID 
				UPDATE dbo.PitTranCapital SET PitDate = @sCurrPitDate , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' AND PitDate = @sNextShiftPitDate
			END
			ELSE 
			BEGIN
			--搬下更 
			--PitTranRoll全部搬
				UPDATE dbo.PitTran 
					SET 
					PitDate = @sNextShiftPitDate, 
					IsNextShiftCheckIn = 'Y',
					UpdDT = @sUpdDT, 
					UpdBy = @pUpdBy
				WHERE RowID = @pPitTranRID
				UPDATE dbo.PitTranRoll 
					SET 
					PitDate = @sNextShiftPitDate ,
					UpdDT = @sUpdDT,
					UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID 
				UPDATE dbo.PitTranCapital 
					SET 
					PitDate = @sNextShiftPitDate,
					UpdDT = @sUpdDT,
					UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' AND PitDate = @sCurrPitDate
			END

		IF @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

		SELECT @sCageCodeIn AS CageCodeIn
		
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
