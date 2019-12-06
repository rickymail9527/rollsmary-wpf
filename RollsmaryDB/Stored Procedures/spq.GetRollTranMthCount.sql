SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranMthCount] (
	/*
		版面:場面-->場面管理右邊戶口列表,ipad場面左邊列表未入場客人新增時候的查詢

		EXEC [spq].[GetRollTranInForPlaceByCageV2] 10,'1000000001',N'',N'',N'','2017-12-31 00:00:00',NULL
		EXEC [spq].[GetRollTranInForPlaceByCageV2] 30,'3000000001',N'',N'','N','2012-06-20 00:00:00',NULL
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pPlaceExcludeLineGrp NVARCHAR(10),
	@pDate DATETIME,
	@pAgentCodeIn varchar(14)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDateOnly DATE = CONVERT(DATE, @pDate)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sDateOnly)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = @sDateOnly;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	;WITH cteAllSettlePeriod AS
	(
		SELECT wPeriodCodeIn
		FROM dbo.mSettlePeriod
		WHERE wCompNo = @pCompNo
			AND @sDateOnly BETWEEN wStartDateTime AND wEndDateTime
	),
	cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wChipCode,
		wAgentCodeIn, wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
		vrt.wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wRefNoOperate, wRefNoForeign, 
		wRefNoBPlay, wTelbSessionID, wPlayType
		FROM arch.vwRollTran vrt WITH (nolock)
		INNER JOIN cteAllSettlePeriod csp ON csp.wPeriodCodeIn = vrt.wPeriodCodeIn
		WHERE @sUseArchRollTran = 'Y' AND vrt.wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		Select rt.RowID, rt.wCompNo, rt.wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wChipCode,
		wAgentCodeIn, wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
		rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, wAgentStaffName, wRefNoOperate, wRefNoForeign, 
		wRefNoBPlay, wTelbSessionID, wPlayType
		FROM dbo.eRollTran rt WITH (nolock)
		INNER JOIN cteAllSettlePeriod csp ON csp.wPeriodCodeIn = rt.wPeriodCodeIn
		WHERE rt.wAgentCodeIn = @pAgentCodeIn
	), 
	cteAgentFollow 
	AS (
		SELECT maf.wAgentCodeIn, MIN(mafd.wUsrRid) AS wUsrRid
		FROM dbo.mDepartment d
		INNER JOIN dbo.mAgentFollow maf ON maf.wDeptRid = d.RowID AND maf.wStatus = 'A' AND maf.wAgentCodeIn = @pAgentCodeIn
		LEFT JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wIsMainInCharge = 'Y' AND mafd.wStatus = 'A'
		WHERE d.wCode = 'DEVELOP'
		GROUP BY wAgentCodeIn
	),
	cteAgentFollowUsr
	AS (
		SELECT CAF.wAgentCodeIn,caf.wUsrRid,mu.wCName 
		FROM cteAgentFollow caf
		INNER JOIN mUsr mu ON caf.wUsrRid = mu.RowID
	)
	SELECT
		rt.RowID, 
		rt.wCompNo, rt.wCageCodeIn, 
		rt.wTranNo, 
		rt.wDate, 
		rt.wShift, 
		rt.wInDateTime, 
		rt.wOutDateTime, 
		rt.wCounter, 
		rt.wChipCode,
		rt.wAgentCodeIn,
		a.wAgentCode_Display,
		a.wCName,
		a.wEName,
		a.wNickName,
		rt.wCurrCode, 
		rt.wFxRate, 
		rt.wCardCode, 
		rt.wRolling, 
		rt.wRollingKey, 
		rt.wCustWinLoss, 
		rt.wStatus, 
		rt.wStatus_Place, 
		rt.wStatus_SMS,
		rt.wPeriodCodeIn, 
		rt.wUpdBy, 
		rt.wUpdDt, 
		rt.wAgentStaffName, 
		rt.wRefNoOperate, 
		rt.wRefNoForeign, 
		rt.wRefNoBPlay, 
		rt.wTelbSessionID, 
		rt.wPlayType,
		emn.wOnSiteContactBy,
		mu.wCName AS wOnSiteContactByCName,
		(CASE WHEN ISNULL(emn.wFollowBy,0) <> 0 THEN emn.wFollowBy ELSE cafu.wUsrRid END) AS wFollowBy,
		(CASE WHEN ISNULL(emn.wFollowBy,0) <> 0 THEN mu2.wCName ELSE cafu.wCName END) AS wFollowByCName,
		emn.wUpdBy AS wContactUpdBy,
		mu3.wCName AS wContactUpdByCName
	FROM cteAllRollTran rt
	INNER JOIN cteAllSettlePeriod csp ON csp.wPeriodCodeIn = rt.wPeriodCodeIn
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON rt.wAgentCodeIn = a.wAgentCodeIn
			AND a.wStatus = 'A'
	LEFT OUTER JOIN dbo.mCage AS mc
		ON mc.wCageCodeIn = rt.wCageCodeIn
			AND mc.wStatus = 'A'
	LEFT OUTER JOIN cteAgentFollowUsr cafu
		ON rt.wAgentCodeIn = cafu.wAgentCodeIn
	LEFT OUTER JOIN dbo.eMDContactNotes emn
		ON rt.wTranNo = emn.wRollTranNo
	LEFT OUTER JOIN dbo.mUsr mu 
		ON mu.RowID = emn.wOnSiteContactBy
	LEFT OUTER JOIN dbo.mUsr mu2
		ON mu2.RowID = emn.wFollowBy
	LEFT OUTER JOIN dbo.mUsr mu3 
		ON mu3.RowID = emn.wUpdBy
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
		AND rt.wAgentCodeIn = @pAgentCodeIn
END

GO
