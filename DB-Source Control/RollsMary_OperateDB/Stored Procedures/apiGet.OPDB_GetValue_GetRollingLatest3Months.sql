SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetRollingLatest3Months]
	/*
	  版面：RollsMary.Web\Api_For_CRM\AgentNumbersInfo.aspx.cs
	  Remark:這個sp是為了GetRollingLastest3Months分Operate DB
	*/
	@pXML XML
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
		wAgentCodeIn VARCHAR(14) NOT NULL 
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	INSERT INTO @sKeyList(wAgentCodeIn)
	SELECT
	    wAgentCodeIn
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wAgentCodeIn VARCHAR(14)
	);

	SELECT 
        rt.wPeriodCodeIn,
        rtd.wRolling
    FROM
        eOperateTran rt WITH (NOLOCK)
    INNER JOIN
        @sKeyList a ON rt.wAgentCodeIn = a.wAgentCodeIn
    INNER JOIN
    	eOperateTranDtl rtd WITH (NOLOCK) ON rtd.wOperateTranRID = rt.RowID
END
GO
