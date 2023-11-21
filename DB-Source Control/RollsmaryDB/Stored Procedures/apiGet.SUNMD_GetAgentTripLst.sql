SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentTripLst] (
	/*
		SUN MD 1.3 GetAgentMDInfo

		EXEC [apiGet].[SUNMD_GetAgentMDInfo] '1000013712'
	*/
	@pAgentListXML AS XML,
	@pStartDateTime AS DATETIME2(7),
	@pEndDateTime AS DATETIME2(7)
	)
AS
BEGIN
	DECLARE @sDocHandle INT
	
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML

	SELECT *
	INTO #sDataSet_AgentList
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wAgentCodeIn VARCHAR(14)
	)

	;WITH cteLocationGrp AS (
		SELECT mc.wLocationGrp, mc.wLocation
		FROM dbo.mCompany mc
		WHERE mc.wStatus = 'A'
		GROUP BY mc.wLocationGrp, mc.wLocation
	), cteAgentList AS (
		SELECT sdsal.wAgentCodeIn
		FROM #sDataSet_AgentList sdsal
		GROUP BY sdsal.wAgentCodeIn
	)	    
	SELECT et.RowID ,
           et.wAgentCodeIn ,
           et.wTripTitle ,
		   et.wLocationGrp,
           mc.wLocation,
           et.wStartDateTime ,
           et.wEndDateTime ,
           et.wTripType ,
           et.wRemark ,
           et.wCreateDateTime ,
           et.wCreateBy,
		   mu.wCName AS wCreateByCName
	FROM dbo.eTrip et
	INNER JOIN cteAgentList sdsal
		ON sdsal.wAgentCodeIn = et.wAgentCodeIn
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = et.wCreateBy
	INNER JOIN cteLocationGrp mc
		ON mc.wLocationGrp = et.wLocationGrp
	WHERE et.wStartDateTime >= @pStartDateTime
	AND et.wEndDateTime <= @pEndDateTime

	EXEC sp_xml_removedocument @sDocHandle
END
GO
