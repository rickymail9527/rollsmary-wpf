SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOpTeleBetMonitoringSMS](
/*
	版面:2019-01-02 OP#21797,營運電投轉枱追蹤訊息

	declare @sxml xml,
			@sErrCode	INT = 0,
			@sErrMsg	NVARCHAR(200)
	set @sxml = convert(xml,N'<DataSet><Record OpStatus="OPEN" OpRefNo="YTA100233" TelbCustomerID="AA1-0001" TableName="2301" SeatID="12"/></DataSet>')
	exec [spa].[GenOpTeleBetMonitoringSMS] @sxml, @sErrCode OUTPUT, @sErrMsg OUTPUT
*/
	@pXML			XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	
	DECLARE @sMainCompNo		INT = 95,
			@sQueXML			XML

	DECLARE @vDataSet_GenOpTeleBetMonitoringSMS TABLE
	(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        OpStatus VARCHAR(15), 
		OpRefNo VARCHAR(20), 
		TelbCustomerID VARCHAR(30), 
		TableName NVARCHAR(50), 
		SeatID INT
	)

	SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_GenOpTeleBetMonitoringSMS
	(
	    OpStatus,
	    OpRefNo,
	    TelbCustomerID,
	    TableName,
	    SeatID
	)
	SELECT OpStatus = T.tmp.value('@OpStatus', 'VARCHAR(15)'),
		   OpRefNo = T.tmp.value('@OpRefNo', 'VARCHAR(20)'),
		   TelbCustomerID = T.tmp.value('@TelbCustomerID', 'VARCHAR(30)'),
		   TableName = T.tmp.value('@TableName', 'NVARCHAR(50)'),
		   SeatID = T.tmp.value('@SeatID', 'INT')
	FROM @pXML.nodes('/DataSet/Record') T ( tmp )

	BEGIN TRY
		SELECT @sQueXML = (SELECT ds.OpStatus, ds.OpRefNo, ds.TelbCustomerID, ds.TableName, ds.SeatID
						FROM @vDataSet_GenOpTeleBetMonitoringSMS ds
						FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [RollsMary].[spa].[SetQueProcs] 'SCMV3_OP_TELEBET_MONITORING_SMS', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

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
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END 
GO
