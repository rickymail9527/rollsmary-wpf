SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetExcludeLineGrpAgentAuthList]
(
	/*
		DECLARE @sAgentListXML xml
		SET @sAgentListXML=convert(xml,N'<DataSet><Record wAgentCodeIn="1600018871"/><Record wAgentCodeIn="1000018899"/></DataSet>')

		EXEC [dbo].[spqGetExcludeLineGrpAgentAuthList] @sAgentListXML
		
		Remark:R#53140, 外線所有sms都要發給授權人
	*/
	@pAgentListXML XML
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle INT

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML

	DECLARE @sAgentList TABLE(
		wAgentCodeIn VARCHAR(14)
	)

	INSERT INTO @sAgentList (wAgentCodeIn)
	SELECT wAgentCodeIn
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14)
	)

	;WITH cteCompanyLineGrp AS(
		SELECT DISTINCT wLineGrp FROM dbo.mCompanyLineGrp
		WHERE wExpireYearMth = '' AND
			  (wHaveCounter = 1 or wHaveCounter = -1) AND
		      wLineGrp <> ''
	),cteExclueLineGrpAgentList AS(
		SELECT sal.wAgentCodeIn
		FROM @sAgentList sal
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
		INNER JOIN cteCompanyLineGrp cclg ON cclg.wLineGrp = ma.wLineGrp
		GROUP BY sal.wAgentCodeIn
	)

	SELECT ma.wAgentCodeIn
	FROM cteExclueLineGrpAgentList celgal
	INNER JOIN dbo.mAgent ma ON ma.wUpLvlAgentCodeIn = celgal.wAgentCodeIn AND ma.wType = 'AUTH' AND ma.wStatus = 'A'

	EXEC sp_xml_removedocument @sDocHandle
END
GO
