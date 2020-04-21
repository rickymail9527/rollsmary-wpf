SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[SetPokerInsRatio]
    (	@pPokerInsTranRID BIGINT,			
		@pPokerInsRatioXML XML,	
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


	DECLARE @vPokerInsRatioTable TABLE(
		RowNum INT,
		AgentCodeIn VARCHAR(14),
		Ratio  numeric(12, 6),
		ActionType CHAR(1)
	);

	   IF @pPokerInsRatioXML IS NOT NULL
        BEGIN
            INSERT INTO @vPokerInsRatioTable(
               RowNum,
			   AgentCodeIn,
			   Ratio,
			   ActionType
            )
            SELECT RowNum       = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')),
                   AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   Ratio  = T.tmp.value('@Ratio',   'numeric(12, 6)')  ,     
				   ActionType  = T.tmp.value('@ActionType',   'char(1)')             
            FROM @pPokerInsRatioXML.nodes('/DataSet/Record') T(tmp);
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

		
		;WITH cteInsertResult as(
			SELECT @pPokerInsTranRID AS PokerInsTranRID,
					AgentCodeIn,Ratio
					FROM @vPokerInsRatioTable WHERE ActionType='I'
		)
		INSERT INTO dbo.PokerInsuranceRatio
		(
		    PokerInsTranRID,
		    AgentCodeIn,
		    Ratio,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp
		)
		SELECT cteInsertResult.PokerInsTranRID,
				cteInsertResult.AgentCodeIn,
				cteInsertResult.Ratio,
				@pUpdBy,
				@sNow,
				@pUpdBy,
				@sNow
		FROM cteInsertResult




		;WITH cteUpdateResult as(
			SELECT @pPokerInsTranRID AS PokerInsTranRID,
					AgentCodeIn,Ratio
					FROM @vPokerInsRatioTable WHERE ActionType='U'
		)
		UPDATE pir SET pir.Ratio=cteur.Ratio		
		FROM dbo.PokerInsuranceRatio pir inner JOIN cteUpdateResult cteur ON cteur.PokerInsTranRID=pir.PokerInsTranRID AND cteur.AgentCodeIn=pir.AgentCodeIn

		 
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
