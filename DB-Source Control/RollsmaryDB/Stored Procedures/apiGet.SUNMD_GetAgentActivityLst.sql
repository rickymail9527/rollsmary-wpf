SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentActivityLst] (
	/*
		SUN MD 1.3 GetAgentMDInfo

		EXEC [apiGet].[SUNMD_GetAgentActivityLst] '<DataSet>
  <Record wAgentCodeIn="1000029724" />
  <Record wAgentCodeIn="1000010180" />
</DataSet>', '2017-01-01', '2018-01-01'
	*/
	@pAgentListXML AS XML,
	@pStartDateTime AS DATETIME2(7),
	@pEndDateTime AS DATETIME2(7)
	)
AS
BEGIN
    SET FMTONLY OFF;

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
	SELECT eaa.RowID ,
           eaa.wAgentCodeIn ,
           eaa.wLocationGrp ,
		   mc.wLocation,
           eaa.wStartDateTime ,
           eaa.wEndDateTime ,
           eaa.wExpCategory ,
           eaa.wWholeDay ,
           eaa.wReminder ,
           eaa.wReminderDt,
		   et.RowID AS wTripRid,
		   eaa.wStatus
	FROM dbo.eAgentActivities eaa
	INNER JOIN cteAgentList sdsal
		ON sdsal.wAgentCodeIn = eaa.wAgentCodeIn
	INNER JOIN cteLocationGrp mc
		ON mc.wLocationGrp = eaa.wLocationGrp
	LEFT JOIN dbo.eTripDtl etd
		ON etd.wAgentActivitiesRid = eaa.RowID
	LEFT JOIN dbo.eTrip et
		ON etd.wTripRid = et.RowID
	WHERE eaa.wStartDateTime >= @pStartDateTime
		AND eaa.wEndDateTime <= @pEndDateTime
		AND eaa.wTableName <> 'eTripCustomActivity'

	EXEC sp_xml_removedocument @sDocHandle
END
GO
