SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsTripActionFlow](
/*
	  用於Save  [spa].[SetProcessTripActionFlow] 到QueProcs
*/
	  @pXML	 XML,
	  @pMainCompNo INT = 10,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--DEFAULT
	DECLARE @sProcsType VARCHAR(50) = 'DEFAULT',
			@vUserId BIGINT,
			@sRowID BIGINT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(MAX);

	BEGIN TRY
		SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM';

		SET @vSpName = 'spa.SetProcessTripActionFlow';
				SET @vSpParam = '@pXML=''' + CONVERT(NVARCHAR(MAX),ISNULL(@pXML,'')) + '''' + 
								', @pMainCompNo=''' + CONVERT(VARCHAR(20), ISNULL(@pMainCompNo,10)) + '''' +
								', @pTestMode=''' + CONVERT(VARCHAR(20), @pTestMode) + '''' +
								', @pNonceToken=''''' +
								',@pReturnResultSet=''N''' +
								', @pRtnActivitiesRid=''''' +
								', @pRtnTripRid=''''' +
								', @pRtnTripDtlRid =''''' +
								', @pErrCode=@pErrCode OUTPUT' +
								', @pErrMsg=@pErrMsg OUTPUT' ;
		
		EXEC spa.GetRowId @pMainCompNo, 'eQueProcs', @sRowID OUTPUT

		INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
		VALUES(@sRowID, @pMainCompNo, @sProcsType, @vSpName, @vSpParam, 'O', @vUserId,GETDATE(),NULL,GETDATE())

		SET @pErrCode = 0;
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

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
