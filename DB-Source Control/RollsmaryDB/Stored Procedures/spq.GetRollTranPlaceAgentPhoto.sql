SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRollTranPlaceAgentPhoto] (
	/*
		版面:場面-->場面管理右邊戶口列表,ipad場面左邊列表未入場客人新增時候的查詢

		EXEC [spq].[GetRollTranPlaceAgentPhoto] 10,'1000000001',N'',N'',N'','2017-12-31 00:00:00',NULL
		EXEC [spq].[GetRollTranPlaceAgentPhoto] 30,'3000000001',N'',N'','N','2012-06-20 00:00:00',NULL
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pPlaceExcludeLineGrp NVARCHAR(10),
	@pShowOffline VARCHAR(1),
	@pDate DATETIME,
	@pRowID BIGINT = 0,--ipad中場面左邊列表的未入場客人新增的時候需要
	@pSizeType VARCHAR(1) = 'S'
	)
AS
BEGIN
	SET NOCOUNT ON;
	--SET @pSizeType = 'O'
	DECLARE @sYearMth VARCHAR(6)

	SELECT @sYearMth = wYear + wMonth
	FROM RollsMary.dbo.mSettlePeriod WITH (NOLOCK)
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
		AND (CONVERT(DATE, @pDate) BETWEEN wStartDateTime AND wEndDateTime)

	;WITH cteAllRollTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter,
		wAgentCodeIn, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wShowType
		FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter,
		wAgentCodeIn, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wShowType
		FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	), cteAgentPhoto AS (
		SELECT ed.wRefRID, MAX(ed.wUpdDt) AS wUpdDt, ed.wCategory, ed.wType
		FROM RollsMary_Doc.dbo.eDocument ed
		WHERE ed.wStatus = 'A' AND ed.wCategory = 'AGENT' AND ed.wType = 'PHOTO' AND (ed.wSizeType = @pSizeType OR ISNULL(ed.wGuid,'') = '')
		GROUP BY ed.wRefRID, ed.wCategory, ed.wType
	), cteAgentPhotoFile AS (
		SELECT cap.wRefRID, cap.wCategory, cap.wType, ed.wFileData, ed.wGuid, ed.wSizeType
		FROM cteAgentPhoto cap
		INNER JOIN RollsMary_Doc.dbo.eDocument ed ON cap.wRefRID = ed.wRefRID AND cap.wCategory = ed.wCategory AND cap.wType = ed.wType AND cap.wUpdDt = ed.wUpdDt
		WHERE (ed.wSizeType = @pSizeType OR ISNULL(ed.wGuid,'') = '')
	), cteRollAgent AS (
		SELECT rt.wAgentCodeIn, a.RowID AS wAgentRowID
		FROM cteAllRollTran rt
		INNER JOIN RollsMary.dbo.mAgent AS a WITH (NOLOCK)
			ON rt.wAgentCodeIn = a.wAgentCodeIn
				AND a.wStatus = 'A'
		WHERE rt.wCompNo = @pCompNo
			AND rt.wCageCodeIn = @pCageCodeIn
			AND (ISNULL(rt.wStatus_SMS, '') = '')
			AND a.wType = 'AGENT'
			AND (
				a.wLineGrp = @pLineGrp
				OR a.wViewGrp = @pLineGrp  --R#30577 LineGrp處理 加上wViewGrp
				OR @pLineGrp = ''
				)
			AND (CHARINDEX(a.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
			AND (ISNULL(@pRowID, 0) = 0 OR rt.RowID = @pRowID)
			AND rt.wShowType NOT LIKE '%E%'
		GROUP BY rt.wAgentCodeIn, a.RowID
	)
	SELECT cra.wAgentCodeIn, capf.wFileData, capf.wGuid, capf.wSizeType FROM cteRollAgent cra
	INNER JOIN cteAgentPhotoFile capf ON cra.wAgentRowID = capf.wRefRID

END

GO
