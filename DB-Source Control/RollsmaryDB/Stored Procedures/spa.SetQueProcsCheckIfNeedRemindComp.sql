SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsCheckIfNeedRemindComp](
	/*
		Remark: R#67491,OP#35492 [新會籍] 客人入場提示會籍部SMS

		DECLARE @sErrCode INT, 
			    @sErrMsg NVARCHAR(200);

		EXEC [spa].[SetQueProcsCheckIfNeedRemindComp] '33000000010211', @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode,@sErrMsg
	*/
    @pRollTranNo	VARCHAR(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE
	   @sRowID			BIGINT = 0,
	   @sSpParam		NVARCHAR(MAX),
	   @sNow			DATETIME2(7) = dbo.fnUTC8Now(),
	   @sCompNo			INT = 10,
       @sAgentCodeIn	VARCHAR(14);

    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM dbo.eRollTran ert
		WHERE ert.wTranNo = @pRollTranNo;

		EXEC spa.GetRowID @sCompNo, 'eQueProcs', @sRowID OUTPUT;

		SET @sSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' + 
						',@pRollTranNo=''' + @pRollTranNo + '''' ;

		INSERT INTO RollsMary.dbo.eQueProcs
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
		( 
			@sRowID,	--RowId bigint
			@sCompNo,	-- wCompNo - int
			'CHECK_IF_NEED_CHECKIN_REMIND_COMP',		-- wProcsType - varchar(50)
			'',		-- wSpName - varchar(50)
			@sSpParam,		--wSpParam - nvarchar(max)
			'O',			-- wStatus - varchar(1)
			@sNow, -- wCrtDt - datetime2(7)
			1000000000,             -- wCrtBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			1000000000,             -- wUpdBy - bigint
			NULL,           -- wResponse - nvarchar(max)
			5              -- wPriority - int
		)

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

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END;


GO
