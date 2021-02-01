SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcesseSettleTranAdditionalFee]
(
	/*	
		-- 2020-01-28 , SUNERP-6508 OP#42456,月結加入額外支出 -- 

		/****** Sample  ******/
		EXEC [spa].[SetProcesseSettleTranAdditionalFee]
		"SET_RECORD",
		N'{
			"wYearMth" : "202101",
			"wAgentCodeIn" : "1234856",
			"wCurrCode" : "HKD",
			"wAmount" : "10",
			"wTotSetAmt" : "20",
			"wUpdBy" : "1000000",
			"wUpdDt" : ""
		}',
		0, "error",0


		EXEC [spa].[SetProcesseSettleTranAdditionalFee]
		"UPDATE_RECORD",
		N'{
			"RowID" : 5,
			"wYearMth" : "202101",
			"wAgentCodeIn" : "10000000015857",
			"wCurrCode" : "HKD",
			"wAmount" : "10",
			"wTotSetAmt" : "20",
			"wUpdBy" : "1000000",
			"wUpdDt" : ""
		}',
		0, "error",0
	*/

	@pActionType			CHAR(30), --
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT,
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

		IF 1 = 0
		BEGIN
			SELECT TOP 1 * FROM eSettleTranAdditionalFee 
			RETURN ;
		END

		SELECT
			*
		INTO
			#sDataSet_eSettleTranAdditionalFeeMain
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


		---------------------
		IF @pActionType = 'SET_RECORD' 
		BEGIN
		
			IF  (SELECT COUNT(*)
					FROM　RollsMary.dbo.eSettleTranAdditionalFee fasms 
					INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm ON fasms.wYearMth = sdsestafm.wYearMth AND fasms.wAgentCodeIn = sdsestafm.wAgentCodeIn AND fasms.wCurrCode = sdsestafm.wCurrCode) = 0
			BEGIN
				EXEC RollsMary.spa.SeteSettleTranAdditionalFee	@pActionType = 'I',               -- char(1)
																@pJsonData = @pJsonData,                -- nvarchar(max)
																@pErrCode = @pErrCode OUTPUT,    -- int
																@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
																@pReturnRID = @pReturnRID OUTPUT -- bigint
				
				SELECT  fasms.* FROM RollsMary.dbo.eSettleTranAdditionalFee fasms
				INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm ON fasms.wYearMth = sdsestafm.wYearMth AND fasms.wAgentCodeIn = sdsestafm.wAgentCodeIn AND fasms.wCurrCode = sdsestafm.wCurrCode
			END
			ELSE
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = 'Duplicate Record';
			END


		END
		-------------------------------------------------
		ELSE IF @pActionType = 'UPDATE_RECORD' 
		BEGIN


			/* Update Record - Checking */

			-- 1. Check Duplicate Record(s) - Update AgentCodein, CurrCode or YearMth
			IF (SELECT COUNT(*)
					FROM　RollsMary.dbo.eSettleTranAdditionalFee fasms 
					INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm 
						ON fasms.RowID = sdsestafm.RowID AND fasms.wYearMth = sdsestafm.wYearMth AND fasms.wAgentCodeIn = sdsestafm.wAgentCodeIn AND fasms.wCurrCode = sdsestafm.wCurrCode) <> 1
			BEGIN
				IF (SELECT COUNT(*)
					FROM　RollsMary.dbo.eSettleTranAdditionalFee fasms 
					INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm ON fasms.wYearMth = sdsestafm.wYearMth AND fasms.wAgentCodeIn = sdsestafm.wAgentCodeIn AND fasms.wCurrCode = sdsestafm.wCurrCode) >= 1
				BEGIN
					SET @pErrCode = 1;
					SET @pErrMsg = 'Duplicate Record';
				END
			END

			-- Check Record Exists or not
			IF  (SELECT COUNT(*)
					FROM　RollsMary.dbo.eSettleTranAdditionalFee fasms 
					INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm ON fasms.RowID = sdsestafm.RowID) < 1
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = 'Record Not Found';
			END
			/* Update Record - Checking End*/


			IF  (@pErrCode = 0)
			BEGIN
				EXEC RollsMary.spa.SeteSettleTranAdditionalFee	@pActionType = 'U',               -- char(1)
																@pJsonData = @pJsonData,                -- nvarchar(max)
																@pErrCode = @pErrCode OUTPUT,    -- int
																@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
																@pReturnRID = @pReturnRID OUTPUT -- bigint
				
				SELECT  sdsestafm.* 
				FROM RollsMary.dbo.eSettleTranAdditionalFee fasms
				INNER JOIN #sDataSet_eSettleTranAdditionalFeeMain sdsestafm ON fasms.RowID = sdsestafm.RowID
			END
		

		END
		-------------------------------------------------
	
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
	 END CATCH;

	IF object_id('tempdb..#sDataSet_eSettleTranAdditionalFeeMain') IS NOT NULL
	DROP TABLE #sDataSet_eSettleTranAdditionalFeeMain

END

--SELECT '[SetProcesseSettleTranAdditionalFee]' , @pErrMsg, @pReturnRID


GO
