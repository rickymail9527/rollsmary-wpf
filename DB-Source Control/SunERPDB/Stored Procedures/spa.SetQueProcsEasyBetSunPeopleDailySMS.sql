SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsEasyBetSunPeopleDailySMS] (
	/*
		版面：需要用job去call，insert data 到RollsMary.dbo.eQueProcs
		Remark: R#55694,OP#23490,[SP] 好E投戶口日結 SMS (SUNPEOPLE) （聯盟E城）

		exec [spa].[SetQueProcsEasyBetSunPeopleDailySMS] '2018-11-13', 0, ''
	*/
	@pDate			DATE = NULL,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @vXML XML

	IF (@pDate IS NULL)
	BEGIN 
		SET @pDate = GETDATE()
	END
	
	BEGIN TRY
		SELECT @vXML= (SELECT 
						   	@pDate AS pDate
						FOR XML RAW('Record'), ROOT('DataSet'))

		--select @vXML
		EXEC [RollsMary].[spa].[SetQueProcs] 'SCMV3_EASYBET_SUNPEOPLE_DAILY_SMS', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT
		IF @pErrCode <> 0 
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);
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
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	--   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
		
		-- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH
END
GO
