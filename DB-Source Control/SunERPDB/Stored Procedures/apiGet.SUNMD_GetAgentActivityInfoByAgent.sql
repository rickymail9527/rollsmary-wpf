SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetAgentActivityInfoByAgent] (
	/*
		EXEC [apiGet].[SUNMD_GetAgentActivityInfoByAgent] '1000013712'
	*/
	@pAgentListXML		XML
	)
AS
BEGIN
	DECLARE @sDocHandle INT
	DECLARE @sTmpAgentList AS TABLE (wAgentCodeIn VARCHAR(14));
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML;

    INSERT INTO @sTmpAgentList(wAgentCodeIn)
    SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH ( wAgentCodeIn VARCHAR(14) ); -- 戶口去重
	-----------------------------------------------------------------------------------------------------------------
	;WITH cteOnFloor AS (
		SELECT ert.wAgentCodeIn
		FROM RollsMary.dbo.eRollTran ert
		INNER JOIN PitTran pt
			ON ert.wTranNo = pt.RollTranNo
		WHERE ert.wStatus = 'O'
			AND pt.CheckOutDT IS NULL
		GROUP BY ert.wAgentCodeIn
	), cteMDBossAgent AS (
		SELECT ma.wAgentCodeIn,
			ma.wCName,
			ma.wNickName
		FROM RollsMary.dbo.mAgent ma
		INNER JOIN RollsMary.dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ma.wType = 'AUTH'
			AND ma.wAuthIdentity = 'MDBoss'
			AND wIsPatron = 'Y'
			AND ma.wStatus = 'A'
	)
	SELECT 
		ma.wAgentCodeIn, 
		ma.wAgentCode_Display,
		(CASE WHEN ma.wNickName = '' THEN ma.wCName ELSE CONCAT(ma.wCName, N' (',  ma.wNickName, N')') END) AS wAgentCName,
		(CASE WHEN ISNULL(cmdba.wNickName, N'') = '' THEN ISNULL(cmdba.wCName, N'') ELSE CONCAT(ISNULL(cmdba.wCName, N''), N' (',  ISNULL(cmdba.wNickName, N''), N')') END) AS wMDBossCName,
		(CASE WHEN (cof.wAgentCodeIn IS NULL) THEN 'N' ELSE 'Y' END) AS wIsOnFloor
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN @sTmpAgentList stal
		ON stal.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteMDBossAgent cmdba
		ON cmdba.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteOnFloor cof
		ON cof.wAgentCodeIn = ma.wAgentCodeIn

	EXEC sp_xml_removedocument @sDocHandle
END
GO
