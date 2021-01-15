SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcesseSettleTranAdditionalFee]
(
/*
	/****** Sample  ******/
	EXEC [spa].[SetProcesseSettleTranAdditionalFee]
	"SET_SMS_RECORD",
	N'{
		"wDialCode"	: "90",
		"wTel": "62290222",
		"wAgentCodeIn": "",
		"wCompNo": "10",
		"wMessageId": "18235"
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

	DECLARE	@sRowID					BIGINT,
			@sYearMth				VARCHAR(6),
			@sCurrCode				VARCHAR(3),
			@sAgentCodeIn			VARCHAR(14);
		


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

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

		SELECT TOP 1
			@sRowID = fasms.RowID,
			@sYearMth = fasms.wYearMth,
	        @sCurrCode = fasms.wCurrCode,
			@sAgentCodeIn = fasms.wAgentCodeIn
		FROM 
			#sDataSet_eSettleTranAdditionalFeeMain



		---------------------------------------

		IF @pActionType = 'SET_RECORD' 
		BEGIN

			/* Checking Parm */
			IF (SELECT COUNT(fasms.RowID) FROM RollsMary.dbo.eSettleTranAdditionalFee fasms WHERE fasms.wYearMth = @sYearMth AND fasms.wCurrCode = @sCurrCode AND fasms.wAgentCodeIn = @sAgentCodeIn) = 0
			BEGIN
				EXEC SUNERP.spa.SeteSettleTranAdditionalFee	 @pActionType = 'I',               -- char(1)
															@pJsonData = @pJsonData,                -- nvarchar(max)
															@pErrCode = @pErrCode OUTPUT,    -- int
															@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
															@pReturnRID = @pReturnRID OUTPUT -- bigint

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
