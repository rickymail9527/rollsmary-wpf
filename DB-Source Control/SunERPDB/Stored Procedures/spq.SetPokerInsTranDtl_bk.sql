SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


create PROCEDURE [spq].[SetPokerInsTranDtl_bk]
    (	
		@pPokerInsTranDtlRID bigint,
		@pPokerInsTranRID BIGINT,
		@pAgentCodeIn VARCHAR(14),
		@pInsuranceAmt NUMERIC(18,4),
		@pInsuranceRate NUMERIC(12,6),
		@pInsuranceWinLoss  NUMERIC(18,4),
		@pActionType CHAR(1),
		@pMainCompNo    INT=10,
		@pUpdBy			BIGINT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
    )
AS 
    BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @sPokerInsTranDtlRID BIGINT;
	-- for dbml
		DECLARE @result TABLE(
			RowID BIGINT
		)
		 SELECT * FROM @result 
		 RETURN;



	    SET @pErrCode = 0;
        SET @pErrMsg  = NULL;
		  
		DECLARE @sBeginTranCount INT = 0,
				@sRowID BIGINT = 0,			
				@sTableName	VARCHAR(50) = 'PokerSettlementTranDtl', -- For RowID
				@sLoopStart		INT	 = 1;
				
	
		BEGIN TRY;
			IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END;

		IF @pActionType='I' BEGIN
		
		EXEC spa.GetRowID @pMainCompNo, 'PokerInsuranceTranDtl', @sPokerInsTranDtlRID OUTPUT
		
		IF @pInsuranceWinLoss<>0  BEGIN
        		INSERT INTO dbo.PokerInsuranceTranDtl
			(
				RowID,
				PokerInsTranRID,
				AgentCodeIn,
				RecType,
				InsuranceAmt,
				InsuranceRate,
				RecStatus,
				RecStage,
				Amount,
				UpdBy,
				UpdDT,
				CardDetail,
				CrtBy,
				CrtTimestamp
			)
			VALUES
			(   @sPokerInsTranDtlRID,             -- RowID - bigint
				@pPokerInsTranRID,             -- PokerInsTranRID - bigint
				@pAgentCodeIn,            -- AgentCodeIn - varchar(14)
				'INSURANCE',            -- RecType - varchar(10)
				@pInsuranceAmt,          -- InsuranceAmt - numeric(18, 4)
				@pInsuranceRate,          -- InsuranceRate - numeric(12, 6)
				'T',            -- RecStatus - char(1)
				'COMPENSATE',            -- RecStage - varchar(10)
				@pInsuranceWinLoss,          -- Amount - numeric(18, 4)
				@pUpdBy,             -- UpdBy - bigint
				@sNow, -- UpdDT - datetime2(7)
				N'',           -- CardDetail - nvarchar(500)
				@pUpdBy,             -- CrtBy - bigint
				@sNow   -- CrtTimestamp - datetime2(7)
				)

		END 
		ELSE BEGIN
        

				INSERT INTO dbo.PokerInsuranceTranDtl
				(
					RowID,
					PokerInsTranRID,
					AgentCodeIn,
					RecType,
					InsuranceAmt,
					InsuranceRate,
					RecStatus,
					RecStage,
					Amount,
					UpdBy,
					UpdDT,
					CardDetail,
					CrtBy,
					CrtTimestamp
				)
				VALUES
				(   @sPokerInsTranDtlRID,             -- RowID - bigint
					@pPokerInsTranRID,             -- PokerInsTranRID - bigint
					@pAgentCodeIn,            -- AgentCodeIn - varchar(14)
					'INSURANCE',            -- RecType - varchar(10)
					@pInsuranceAmt,          -- InsuranceAmt - numeric(18, 4)
					@pInsuranceRate,          -- InsuranceRate - numeric(12, 6)
					'A',            -- RecStatus - char(1)
					'INSURANCE',            -- RecStage - varchar(10)
					@pInsuranceWinLoss,          -- Amount - numeric(18, 4)
					@pUpdBy,             -- UpdBy - bigint
					@sNow, -- UpdDT - datetime2(7)
					N'',           -- CardDetail - nvarchar(500)
					@pUpdBy,             -- CrtBy - bigint
					@sNow  -- CrtTimestamp - datetime2(7)
					)        
			END     
		END
        ELSE IF @pActionType='U' BEGIN
        
			IF @pInsuranceWinLoss<>0  BEGIN
			   UPDATE dbo.PokerInsuranceTranDtl 
				SET InsuranceAmt=@pInsuranceAmt,
					InsuranceRate=@pInsuranceRate,
					RecStage='COMPENSATE',
					Amount=@pInsuranceWinLoss,
					UpdBy=@pUpdBy,
					UpdDT=@sNow
				WHERE RowID=@pPokerInsTranDtlRID			
			END 
			ELSE BEGIN
        
				UPDATE dbo.PokerInsuranceTranDtl 
				SET InsuranceAmt=@pInsuranceAmt,
					InsuranceRate=@pInsuranceRate,
					RecStage='INSURANCE',
					Amount=@pInsuranceWinLoss,
					UpdBy=@pUpdBy,
					UpdDT=@sNow
				WHERE RowID=@pPokerInsTranDtlRID
			       
			END		
		END
		 
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN			
			COMMIT

		END
	END TRY	
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg
	END CATCH	
	END





GO
