SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessOperateSMSCustWinDoubleToOpsMan](
	/*
		版面: OP#38774,營運SMS - 客上2倍SMS報數
		Remark: 因為匯率需要從RollsMary那邊拿，直接跟離場的SMS的Flow又不是很好，所以手動離場的時候直接放到Queue去判斷要不要發送

		DECLARE @sErrCode INT,
				@sErrMsg NVARCHAR(200)

		EXEC [spa].[SetProcessOperateSMSCustWinDoubleToOpsMan] 'YTA100343', @sErrCode OUTPUT, @sErrMsg OUTPUT
	*/
	@pRefNo			VARCHAR(20),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRowID						BIGINT,
			@sCompNo					INT = 99,
			@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
			@sSpParam					NVARCHAR(MAX);

	BEGIN TRY
		IF ISNULL(@pRefNo,'') <> ''
		BEGIN
			EXEC spa.GetRowID @sCompNo, 'eQueProcs', @sRowID OUTPUT;

			SET @sSpParam = '@pRefNo=''' + @pRefNo + '''';

			INSERT INTO dbo.eQueProcs
			(
				RowID,
				wCompNo,
				wProcsType,
				wSpName,
				wSpParam,
				wStatus,
				wCrtDt,
				wCrtBy,
				wUpdDt,
				wUpdBy,
				wResponse,
				wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
				@sCompNo,             -- wCompNo - int
				'OPERATE_CUST_WIN_DOUBLE_SMS',            -- wProcsType - varchar(50)
				'',            -- wSpName - varchar(50)
				@sSpParam,           -- wSpParam - nvarchar(max)
				'O',            -- wStatus - varchar(1)
				@sNow, -- wCrtDt - datetime2(7)
				1000000000,             -- wCrtBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				1000000000,             -- wUpdBy - bigint
				NULL,           -- wResponse - nvarchar(max)
				5              -- wPriority - int
				)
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
	        
		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)
			
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		-- Write Log
	  	EXEC spa.WriteErrorLog @sCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END


GO
