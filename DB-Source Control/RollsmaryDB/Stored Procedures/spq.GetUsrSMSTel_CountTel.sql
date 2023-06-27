SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel_CountTel] (
	@pTranAgentList		AS XML,
	@pUserLineGrp NVARCHAR(10) = ''
	/*
		exec spq.GetUsrSMSTel '1000010180', 0, 'AGENT', '', 'SMS_STORE'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle				INT

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pTranAgentList

	SELECT
    	wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
		*
	INTO
    	#sDataSet_GetAgent
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #tmpAgent(
		wAgentCodeIn varchar(14),
		wUpAgentCodeIn varchar(14),
		wType varchar(50)
	)

	INSERT INTO #tmpAgent
	SELECT ma.wAgentCodeIn, CASE WHEN ta.wAgentCodeIn = ma.wAgentCodeIn THEN ma.wAgentCodeIn ELSE ma.wUpLvlAgentCodeIn END, ma.wType
	FROM #sDataSet_GetAgent ta
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ta.wAgentCodeIn
	WHERE (ma.wStatus = 'A')
	AND ((ma.wAgentCodeIn = ta.wAgentCodeIn) OR (ma.wUpLvlAgentCodeIn = ta.wAgentCodeIn AND ma.wType = 'AUTH'))
	AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS'


	--SELECT ta.wAgentCodeIn as wUpAgentCodeIn, mae.wExcludeSMSNotice, COUNT(1) AS wTelCount, ma.wAgentCode_Old
	--FROM dbo.mAgent AS ta 
	--LEFT JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ta.wAgentCodeIn
	SELECT ta.wUpAgentCodeIn, 'Y' AS wExcludeSMSNotice, COUNT(eus.RowID) AS wTelCount, ma.wAgentCode_Old
	FROM #tmpAgent AS ta
	LEFT JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ta.wUpAgentCodeIn
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN dbo.eUsrSMSTel AS eus ON eus.wAgentCodeIn = ta.wAgentCodeIn AND (eus.wType IN ('AGENT','AUTH','STORE'))
		AND (eus.wUserLineGrp = @pUserLineGrp OR @pUserLineGrp = '') AND eus.wDialCode <> '86' AND eus.wSMSGrp = 'SMS_GRP_STORE' AND eus.wStatus <> 'T'
	GROUP BY ta.wUpAgentCodeIn, mae.wExcludeSMSNotice, ma.wAgentCode_Old, ma.wType
	--GROUP BY ta.wAgentCodeIn, mae.wExcludeSMSNotice, ma.wAgentCode_Old

	--OPTION  ( RECOMPILE )
END

GO
