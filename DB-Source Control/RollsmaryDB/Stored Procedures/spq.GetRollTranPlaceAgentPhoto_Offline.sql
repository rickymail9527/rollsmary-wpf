SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollTranPlaceAgentPhoto_Offline] (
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
	SET @pSizeType = 'O'
	DECLARE @sDbml TABLE(
      [wAgentCodeIn] VARCHAR(14) ,
      [wFileData] VARBINARY(MAX) ,
      [wGuid] VARCHAR(30) ,
      [wSizeType] CHAR(1)
    );
	--SELECT * FROM @sDbml;
	--RETURN;

	DECLARE @sYearMth VARCHAR(6)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate);
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod msp WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (CONVERT(DATE, @pDate) BETWEEN wStartDateTime AND wEndDateTime)) > 0)
	BEGIN
		SELECT @sYearMth = wYear + wMonth
		FROM RollsMary_Offline.dbo.mSettlePeriod WITH (NOLOCK)
		WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
			AND (CONVERT(DATE, @pDate) BETWEEN wStartDateTime AND wEndDateTime);
    END
    ELSE
    BEGIN
		SELECT @sYearMth = wYear + wMonth
		FROM RollsMary.dbo.mSettlePeriod WITH (NOLOCK)
		WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
			AND (CONVERT(DATE, @pDate) BETWEEN wStartDateTime AND wEndDateTime);
    END;

	WITH cteAllWriteRollTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter,
		wAgentCodeIn, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn
		FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK)
		WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter,
		wAgentCodeIn, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn
		FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
	), cteAllReadRollTran AS
	(
		SELECT vrt.RowID, vrt.wCompNo, vrt.wCageCodeIn, vrt.wTranNo, vrt.wDate, vrt.wShift, vrt.wInDateTime, vrt.wOutDateTime, vrt.wCounter,
		vrt.wAgentCodeIn, vrt.wStatus, vrt.wStatus_Place, vrt.wStatus_SMS, vrt.wPeriodCodeIn
		FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE @sUseArchRollTran = 'Y'
		AND wrt.wTranNo IS NULL
		UNION ALL
		SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter,
		ert.wAgentCodeIn, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn
		FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS (
		SELECT * FROM cteAllWriteRollTran
		UNION ALL
		SELECT * FROM cteAllReadRollTran
	)
	SELECT rt.* INTO #sAllRollTran FROM cteAllRollTran rt;

	;WITH cteAgentPhoto AS (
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
		FROM #sAllRollTran rt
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
		GROUP BY rt.wAgentCodeIn, a.RowID
	)
	SELECT cra.wAgentCodeIn, capf.wFileData, capf.wGuid, capf.wSizeType FROM cteRollAgent cra
	INNER JOIN cteAgentPhotoFile capf ON cra.wAgentRowID = capf.wRefRID

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran;
END


GO
