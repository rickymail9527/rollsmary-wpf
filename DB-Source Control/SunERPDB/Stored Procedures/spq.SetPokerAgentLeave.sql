SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[SetPokerAgentLeave]

    (	@pPokerTranRID BIGINT,
		@pPokaiAppRID VARCHAR(36),	
		@pAgentListXML   XML,		
		@pMainCompNo    INT=10,
		@pUpdBy			BIGINT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT	
    )
AS 
    BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();


		DECLARE @result TABLE(
			RowID BIGINT
	)
		 SELECT * FROM @result 
		 RETURN;	


	DECLARE @vAgentListTable TABLE(
		AgentCodeIn VARCHAR(14),
		RecStatus VARCHAR(10),
		CapitalAmt NUMERIC(18,4),
		ChipAmt NUMERIC(18,4),
		tableChipAmt numeric(18,4),
		WinLossAmt NUMERIC(18,4)
	);
	  IF @pAgentListXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentListTable(
               AgentCodeIn,
			   RecStatus,
			   CapitalAmt,
			   ChipAmt,
			   tableChipAmt,
			   WinLossAmt
            )
            SELECT AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   RecStatus  = T.tmp.value('@RecStatus',   'VARCHAR(10)'),
				   CapitalAmt = T.tmp.value('@CapitalAmt',   'NUMERIC(18,4)'),
				   ChipAmt = T.tmp.value('@ChipAmt',   'NUMERIC(18,4)'),
				   tableChipAmt = T.tmp.value('@tableChipAmt',   'NUMERIC(18,4)'),
				   WinLossAmt = T.tmp.value('@WinLossAmt',   'NUMERIC(18,4)')
            FROM @pAgentListXML.nodes('/DataSet/Record') T(tmp);
        END;






	    SET @pErrCode = 0;
        SET @pErrMsg  = NULL;
		  
		DECLARE @sBeginTranCount INT = 0,
				@sRowID BIGINT = 0,			
				@sTableName	VARCHAR(50) = 'PokerSettlementTran', -- For RowID
				@sLoopStart		INT	 = 1;
				
	
		BEGIN TRY;
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END;

		-- 離場  Update Poker Tran Agent

			UPDATE pta SET pta.RecStage=alt.RecStatus,							
							pta.CapitalAmt=alt.CapitalAmt,
							pta.TableChipAmt=alt.tableChipAmt,
							pta.ChipAmt =alt.ChipAmt,
							pta.WinLossAmt=alt.WinLossAmt,
							pta.UpdBy=@pUpdBy,
							pta.UpdDT=@sNow								
			FROM dbo.PokerTranAgent pta 
			INNER JOIN @vAgentListTable alt ON alt.AgentCodeIn = pta.AgentCodeIn		
			WHERE pta.PokerTranRID=@pPokerTranRID	
		

	
		 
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
