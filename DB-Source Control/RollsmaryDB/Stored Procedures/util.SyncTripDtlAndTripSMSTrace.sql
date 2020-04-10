SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SyncTripDtlAndTripSMSTrace](
	/*
		2018-03-31 R#46530 補全eTripDtl和eTripSMSTrace的data,因為時間比較長，所以放到eQueProcs裡面run,真正run的sp是[util].[RecalTripDtlAndTripSMSTrace]

		DECLARE @pErrCode INT = 0, @pErrMsg NVARCHAR(200)
		EXEC  [util].[SyncTripDtlAndTripSMSTrace] @pErrCode OUTPUT, @pErrMsg OUTPUT

		SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg
	*/
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	DECLARE @sXML XML
	SELECT @sXML = (SELECT t.RowID AS wTripRid
					FROM dbo.eAgentActivities AS a 
					INNER JOIN dbo.eTrip t ON a.wAgentCodeIn = t.wAgentCodeIn AND a.wLocationGrp = t.wLocationGrp  
					LEFT JOIN dbo.eTripDtl AS dtl ON a.RowID = dtl.wAgentActivitiesRid AND dtl.wStatus = 'A'
					WHERE dtl.wAgentActivitiesRid IS NULL AND 
							a.wStatus = 'A' AND 
							(a.wStartDateTime > = t.wStartDateTime AND a.wStartDateTime <= t.wEndDateTime) AND
							(a.wEndDateTime IS NULL OR(a.wEndDateTime <= t.wEndDateTime))
					GROUP BY t.RowID
					FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[SetQueProcs] 'RECALTRIPDTLANDTRIPSMSTRACE', @sXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
END 
GO
