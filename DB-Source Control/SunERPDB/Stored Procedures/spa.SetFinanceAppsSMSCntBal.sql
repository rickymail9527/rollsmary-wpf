SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppsSMSCntBal]
(
/*
   Table: FinanceAppsSMSCntBal (Insert/Update/Delete)


	EXEC [spa].[SetFinanceAppsSMSCntBal]
	"I",
	N'{
		
		"wDialCode"	: "90",
		"wTel": "62290222",
		"wAgentCodeIn": "1000010016",
		"wCompNo": "10",
		"wTotUnreadCnt": "123"
	}',
	0, "error",0

	
	EXEC [spa].[SetFinanceAppsSMSCntBal]
	"R",
	N'{
		"wRowID" : 1,
		"wTotUnreadCnt": "2"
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
	
	DECLARE	@sRowID			BIGINT,
			@sDialCode		VARCHAR(5),
			@sTel			VARCHAR(14),
			@sAgentCodeIn	VARCHAR(14),
			@sCompNo			INT,
			@sTotUnreadCnt	INT

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		SELECT
			*
		INTO
			#sDataSet_FinanceAppsSMSCntBal
		FROM OPENJSON(@pJsonData) 
		WITH (
			wRowID			BIGINT,
			wDialCode		VARCHAR(5),
			wTel			VARCHAR(14),
			wAgentCodeIn	VARCHAR(14),
			wCompNo			INT,
			wTotUnreadCnt	INT
		)

		/* FinanceAppsSMSCntBal - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			INSERT dbo.FinanceAppsSMSCntBal
			(
			    DialCode,
			    Tel,
			    AgentCodeIn,
			    CompNo,
			    TotUnreadCnt
			)
			SELECT 	
				sdsfas.wDialCode,
				sdsfas.wTel,
				sdsfas.wAgentCodeIn,
				sdsfas.wCompNo,
				sdsfas.wTotUnreadCnt
			FROM #sDataSet_FinanceAppsSMSCntBal sdsfas
			

			SET @pReturnRID = (SELECT SCOPE_IDENTITY() AS RowID);

		END
		/* FinanceAppsSMS - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN
			
			UPDATE 
				 SUNERP.dbo.FinanceAppsSMSCntBal 
			SET DialCode = sdsfas.wDialCode,
			    Tel = sdsfas.wTel,
			    AgentCodeIn = sdsfas.wAgentCodeIn,
			    CompNo = sdsfas.wCompNo,
			    TotUnreadCnt = sdsfas.wTotUnreadCnt
			FROM #sDataSet_FinanceAppsSMSCntBal sdsfas
			WHERE RowID = sdsfas.wRowID;

			SET @pReturnRID = (SELECT TOP 1 sdsfas.wRowID FROM #sDataSet_FinanceAppsSMSCntBal sdsfas) 

		END

		ELSE IF  @pActionType = 'R' 
		BEGIN
			SELECT TOP 1
					@sRowID = sdsfas.wRowID,
					@sDialCode = sdsfas.wDialCode,
					@sTel = sdsfas.wTel,
					@sAgentCodeIn = sdsfas.wAgentCodeIn,
					@sCompNo = sdsfas.wCompNo,
					@sTotUnreadCnt = sdsfas.wTotUnreadCnt
			FROM 
				#sDataSet_FinanceAppsSMSCntBal sdsfas

			IF ISNULL(@sDialCode,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMSCntBal 
				SET DialCode = @sDialCode
				WHERE RowID = @sRowID;    
			END

			
			IF ISNULL(@sTel,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMSCntBal 
				SET Tel = @sTel
				WHERE RowID = @sRowID; 
			END

			IF ISNULL(@sAgentCodeIn,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMSCntBal 
				SET AgentCodeIn = @sAgentCodeIn
				WHERE RowID = @sRowID; 
			END


			IF ISNULL(@sCompNo,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMSCntBal 
				SET CompNo = @sCompNo
				WHERE RowID = @sRowID;    
			END

			IF ISNULL(@sTotUnreadCnt,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMSCntBal 
				SET TotUnreadCnt = @sTotUnreadCnt
				WHERE RowID = @sRowID;    
			END


		END

		/* FinanceAppsSMS - (Delete) */ 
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

	IF object_id('tempdb..#sDataSet_FinanceAppsSMSCntBal') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppsSMSCntBal

END

--SELECT '[SetFinanceAppsSMSCntBal]' , @pErrMsg, @pReturnRID


GO
