SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SeteSettleTranAdditionalFee]
(
/*
	-- 2020-01-28 , SUNERP-6508 OP#42456,月結加入額外支出 -- 

	Table: eSettleTranAdditionalFee (Insert/Update/Delete)

	EXEC [spa].[SeteSettleTranAdditionalFee]
	"I",
	N'{
		"wYearMth" : "202010",
		"wAgentCodeIn" : "1234856",
		"wCurrCode" : "HKD",
		"wAmount" : "10",
		"wTotSetAmt" : "20",
		"wUpdBy" : "1000000",
		"wUpdDt" : ""
	}',
	0, "error",0

	
*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		SELECT
			*
		INTO
			#sDataSet_eSettleTranAdditionalFee
		FROM OPENJSON(@pJsonData) 
		WITH (
			RowID			BIGINT,
			wYearMth		VARCHAR(6),
			wAgentCodeIn	VARCHAR(14),
			wCurrCode		VARCHAR(3),
			wAmount			NUMERIC(18, 4),
			wTotSetAmt		numeric(18, 4),
			wUpdBy 			BIGINT,
			wUpdDt			datetime2(7)
		)

		/* eSettleTranAdditionalFee - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			INSERT RollsMary.dbo.eSettleTranAdditionalFee
			(
				wYearMth,
				wAgentCodeIn,
				wCurrCode,
				wAmount,
				wTotSetAmt,
				wUpdBy,
				wUpdDt
			)
			SELECT
				sdsfas.wYearMth,
				sdsfas.wAgentCodeIn,
				sdsfas.wCurrCode,
				sdsfas.wAmount,
				sdsfas.wTotSetAmt,
				sdsfas.wUpdBy,
				sdsfas.wUpdDt
			FROM #sDataSet_eSettleTranAdditionalFee sdsfas
			

			SET @pReturnRID = (SELECT SCOPE_IDENTITY() AS RowID);

		END
		/* eSettleTranAdditionalFee - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN
			
			UPDATE 
				RollsMary.dbo.eSettleTranAdditionalFee
			SET 
				wYearMth = ISNULL(sdsfas.wYearMth,etaf.wYearMth),
				wAgentCodeIn = ISNULL(sdsfas.wAgentCodeIn, etaf.wAgentCodeIn),
				wCurrCode = ISNULL(sdsfas.wCurrCode,etaf.wCurrCode),
				wAmount = ISNULL(sdsfas.wAmount,etaf.wAmount),
				wTotSetAmt = ISNULL(sdsfas.wTotSetAmt,etaf.wTotSetAmt),
				wUpdBy = ISNULL(sdsfas.wUpdBy,etaf.wUpdBy),
				wUpdDt= ISNULL(sdsfas.wUpdDt,etaf.wYearMth)
			FROM #sDataSet_eSettleTranAdditionalFee sdsfas
			INNER JOIN RollsMary.dbo.eSettleTranAdditionalFee etaf ON etaf.RowID = sdsfas.RowID
			WHERE etaf.RowID = sdsfas.RowID 

			SET @pReturnRID = (SELECT TOP 1 sdsfas.RowID FROM #sDataSet_eSettleTranAdditionalFee sdsfas) 

		END

		/* eSettleTranAdditionalFee - (Delete) */ 
		ELSE IF  @pActionType = 'D' 
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	IF object_id('tempdb..#sDataSet_eSettleTranAdditionalFee') IS NOT NULL
	DROP TABLE #sDataSet_eSettleTranAdditionalFee

END

--SELECT '[SeteSettleTranAdditionalFee]' , @pErrMsg, @pReturnRID


GO
