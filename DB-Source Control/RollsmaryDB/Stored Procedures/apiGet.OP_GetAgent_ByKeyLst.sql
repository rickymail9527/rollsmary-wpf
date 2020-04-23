SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetAgent_ByKeyLst]( 
	/*

	版面:	查詢->資料日誌查詢(營運)
	Remark:  用於OperateDbInfo中 @PerfectEnquiryTranLog   function

	*/
	 @pXML XML 
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
		@sDocHandle INT;

	DECLARE @sKeyList TABLE(
		wAgentCodeIn   NVARCHAR(14)
	    	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	INSERT INTO @sKeyList(wAgentCodeIn)
	SELECT
	    wAgentCodeIn
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	   wAgentCodeIn VarChar(14)
	);

	WITH tResult AS(
		SELECT A.wAgentCodeIn, A.wLineGrp
		FROM [dbo].[mAgent] A,@sKeyList AS S
		WHERE A.wAgentCodeIn = S.wAgentCodeIn
	)
	SELECT wAgentCodeIn, wLineGrp
	FROM tResult;

END
GO
