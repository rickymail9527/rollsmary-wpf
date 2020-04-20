SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsSettleInstantSyncExp] (
	@pXML			XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT	
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @vDataSet_SetAdditionalExpense TABLE(
            wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
            wCompNo             INT,
            wDate               DATE,
			wAgentCodeIn        VARCHAR(14),
			wExpTranRid         BIGINT,
            wCurrCode            VARCHAR(30),
            wAmount             NUMERIC(18,4),
            wRemark             NVARCHAR(500)
        );

	DECLARE @vXML			XML,
			@sRecCount      INT= 0,
            @sRuningIndex   INT= 1

	INSERT INTO @vDataSet_SetAdditionalExpense
	(
	    wCompNo,
	    wDate,
	    wAgentCodeIn,
	    wExpTranRid,
	    wCurrCode,
	    wAmount,
	    wRemark
	)	
    SELECT
        wCompNo         = T.tmp.value('@wCompNo',       'INT'),
		wDate           = T.tmp.value('@wDate',         'DATE'),		
        wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',  'VARCHAR(14)'),
        wExpTranRid     = T.tmp.value('@wExpTranRid',   'BIGINT'),        
        wCurrCode        = T.tmp.value('@wCurrCode',      'VARCHAR(30)'),
        wAmount         = T.tmp.value('@wAmount',       'NUMERIC(18,4)'),
        wRemark         = T.tmp.value('@wRemark',       'NVARCHAR(500)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@wExpTranRid', 'BIGINT') > 0;
	
	IF EXISTS (SELECT 1 FROM @vDataSet_SetAdditionalExpense)
    BEGIN
		BEGIN TRY
			SET @sRecCount = (SELECT COUNT(1) FROM @vDataSet_SetAdditionalExpense);

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SELECT @vXML= (SELECT 
                                    vdssae.wCompNo,
                                    vdssae.wDate,
                                    vdssae.wAgentCodeIn,
                                    vdssae.wExpTranRid,
                                    vdssae.wCurrCode,
                                    vdssae.wAmount,
                                    vdssae.wRemark 
								FROM @vDataSet_SetAdditionalExpense vdssae
								WHERE vdssae.wRowNum = @sRuningIndex
								FOR XML RAW('Record'), ROOT('DataSet'))

				--select @vXML
				EXEC [spa].[SetQueProcs] 'SETTLEINSTANTSYNCEXP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

				IF @pErrCode <> 0 
					RAISERROR (@pErrMsg, 16, 1);

				SET @sRuningIndex = @sRuningIndex + 1;
			END;
			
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
	  		EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
	END
	
END
GO
