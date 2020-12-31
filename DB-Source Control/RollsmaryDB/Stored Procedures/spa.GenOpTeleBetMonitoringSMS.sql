SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOpTeleBetMonitoringSMS](
/*
	版面:2018-09-07 OP#21797,營運電投轉枱追蹤訊息

	declare @sxml xml,
			@sErrCode	INT = 0,
			@sErrMsg	NVARCHAR(200)
	set @sxml = convert(xml,N'<DataSet><Record wOpStatus="OPEN" wOpRefNo="YTA100233" wTelbCustomerID="AA9999-0011" wTableName="2301" wSeatID="12"/></DataSet>')
	exec [spa].[GenOpTeleBetMonitoringSMS] @sxml, @sErrCode OUTPUT, @sErrMsg OUTPUT
*/
	@pXML			XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	
	DECLARE @sDocHandle			INT,
			@sMainCompNo		INT = 99,
			@sQueXML				XML

	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	SELECT
	    *
	INTO
	    #sDataSet_GenOpTeleBetMonitoringSMS
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wOpStatus VARCHAR(15), wOpRefNo VARCHAR(20), wTelbCustomerID VARCHAR(30), wTableName NVARCHAR(50), wSeatID INT
	)

	BEGIN TRY
		SELECT @sQueXML = (SELECT ds.wOpStatus, ds.wOpRefNo, ds.wTelbCustomerID, ds.wTableName, ds.wSeatID
						FROM #sDataSet_GenOpTeleBetMonitoringSMS ds
						FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[SetQueProcs] 'OP_TELEBET_MONITORING_SMS', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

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
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_GenOpTeleBetMonitoringSMS') IS NOT NULL
	DROP TABLE #sDataSet_GenOpTeleBetMonitoringSMS
END 
GO
