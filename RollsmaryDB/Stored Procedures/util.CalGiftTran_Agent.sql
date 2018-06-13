SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CalGiftTran_Agent]
	@pEventDtlRid bigint,
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()

	CREATE TABLE #tmpGiftTran(
		wAgentCodeIn varchar(14),
		wEventDtRid bigint,
		wGiftType varchar(10),
		wGotValue numeric(18,4),
		wGiftRid bigint
	)

	CREATE TABLE #tmpUpdateGiftTran(
		wCurDateTime datetime2(7),
		wAgentCodeIn varchar(14),
		wEventDtRid bigint,
		wGiftType varchar(10),
		wGotValue numeric(18,4),
		wUsedValue numeric(18,4),
		wGiftRid bigint,
		wStatus char(1),
		wUpdDt datetime2(7),
		wLastUpdDt datetime2(7),
		wActionType char(1)
	)

	DECLARE @sCheckQuery nvarchar(max)
	DECLARE @sCalQuery nvarchar(max)
	DECLARE @sGiftType varchar(10)
	DECLARE @sInsertGiftTranXml xml, @sUpdateGiftTranXml XML;

	WITH cteAllEventDtl AS (
	   SELECT wEventRuleRid FROM dbo.eEventDtl AS eed
	   UNION ALL
	   SELECT wEventRuleRid FROM arch.vwEventDtl AS ved
	)
	SELECT @sCheckQuery = mer.wCheckQuery, @sCalQuery = mer.wCalQuery, @sGiftType = mer.wGiftType
	FROM cteAllEventDtl eed
	INNER JOIN dbo.mEventRule mer ON eed.wEventRuleRid = mer.RowID

	SET @sCheckQuery = REPLACE(@sCheckQuery, '@pAgentCodeIn', ''''+ISNULL(@pAgentCodeIn,'')+'''')

	EXECUTE(@sCheckQuery);

	WITH cteAlleGiftTran AS (
	   SELECT wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftType, wUsedValue, wLastUpdDt FROM dbo.eGiftTran AS egt
	--    UNION ALL
	--    SELECT wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftType, wUsedValue, wLastUpdDt FROM arch.vwGiftTran AS vgt
	)
	INSERT INTO #tmpUpdateGiftTran
	(
	    wCurDateTime,
	    wAgentCodeIn,
	    wEventDtRid,
	    wGiftType,
	    wGotValue,
	    wUsedValue,
	    wGiftRid,
	    wStatus,
	    wUpdDt,
	    wLastUpdDt,
		wActionType
	)
	SELECT ISNULL(egt.wCurDateTime,@sNow), ISNULL(egt.wAgentCodeIn,tgt.wAgentCodeIn),ISNULL(egt.wEventDtlRid,tgt.wEventDtRid), 
		ISNULL(egt.wGiftType, @sGiftType), tgt.wGotValue, ISNULL(egt.wUsedValue,0), tgt.wGiftRid,'O',@sNow,ISNULL(egt.wLastUpdDt,@sNow), 
		CASE WHEN egt.wAgentCodeIn IS NULL THEN 'I' ELSE 'U' END
	FROM #tmpGiftTran tgt
	LEFT JOIN cteAlleGiftTran egt ON tgt.wAgentCodeIn = egt.wAgentCodeIn AND tgt.wEventDtRid = egt.wEventDtlRid

	SELECT @sInsertGiftTranXml = (SELECT * 
					FROM #tmpUpdateGiftTran
					WHERE #tmpUpdateGiftTran.wActionType = 'I'
					FOR XML RAW('Record'), ROOT('DataSet'));

	SELECT @sUpdateGiftTranXml = (SELECT * 
					FROM #tmpUpdateGiftTran
					WHERE #tmpUpdateGiftTran.wActionType = 'U'
					FOR XML RAW('Record'), ROOT('DataSet'));

	 BEGIN TRY
	
	        BEGIN TRAN

			EXEC spa.SetGiftTran @sInsertGiftTranXml,'I',10,'','N',@pErrCode output,@pErrMsg OUTPUT
			
			IF @pErrCode > 0 BEGIN
				RAISERROR ('Insert Gift Tran ERROR', 16, 1);
			END

			EXEC spa.SetGiftTran @sUpdateGiftTranXml,'U',10,'','N',@pErrCode output,@pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
				RAISERROR ('Update Gift Tran ERROR', 16, 1);
			END
			COMMIT
			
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
	    IF (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	    
	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
