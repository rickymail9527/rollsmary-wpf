SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentEventLst] (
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
     SET FMTONLY OFF;

	DECLARE @sDocHandle INT
	
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML

	SELECT *
	INTO #sDataSet_AgentList
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			wAgentCodeIn VARCHAR(14)
	)

	;WITH cteAgentList AS (
		SELECT sdsal.wAgentCodeIn
		FROM #sDataSet_AgentList sdsal
		GROUP BY sdsal.wAgentCodeIn
	)
	SELECT 
		etca.RowID,
		eaa.wAgentCodeIn,
		eaa.wWholeDay,
		eaa.wStartDateTime,
		eaa.wEndDateTime,
		etca.wActivityTitle,
		etca.wRemark,
		etca.wActivityLocation,
		eaa.wReminder,
		eaa.wReminderDt,
		et.RowID AS wTripRid,
		eaa.wExpCategory,
		etca.wStatus
	FROM dbo.eTripCustomActivity etca
	INNER JOIN dbo.eAgentActivities eaa
		ON eaa.wTableRid = etca.RowID
			AND eaa.wTableName = 'eTripCustomActivity'
	INNER JOIN cteAgentList sdsal
		ON sdsal.wAgentCodeIn = eaa.wAgentCodeIn
	LEFT JOIN dbo.eTripDtl etd
		ON etd.wAgentActivitiesRid = eaa.RowID
	LEFT JOIN dbo.eTrip et
		ON etd.wTripRid = et.RowID
	WHERE eaa.wStartDateTime >= @pStartDateTime
		AND eaa.wEndDateTime <= @pEndDateTime


	EXEC sp_xml_removedocument @sDocHandle
END
GO
