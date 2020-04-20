SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPService] (
	@pRowID BIGINT = 0
	--@pTipsTranUsrID BIGINT = 0,
	--@pTranStartDateTime datetime2(7) = null,
	--@pTranEndDateTime datetime2(7) = null,
	--@pStatus char(1) = 'O'

	/*
		EXEC [spq].[GetVIPService] 10000000010001
		select * from dbo.eVIPService
	*/
)

AS
BEGIN
	SET NOCOUNT ON;
			       
	; With cteVIPService AS(
		SELECT 
		  VIPs.[RowID]
		  ,VIPs.[wCompNo]
		  ,VIPs.[wLatitude]
		  ,VIPs.[wLongitude]
		  ,VIPs.[wPublicIP]
		  ,VIPs.[wAgentCodeIn]
		  ,VIPs.[wInTouchType]
		  ,VIPs.[wServiceCategory]
		  ,VIPs.[wServiceSubCategory]
		  ,VIPs.[wRollTranNo]
		  ,VIPs.[wCurDateTime]
		  ,VIPs.[wUpdDt]
		  ,VIPs.[wUpdBy]
		  ,VIPs.[wIsCrossborder]
		  ,VIPs.[wRecordDatetime]
		  ,VIPs.[wIsAPI]
		,VIPs.wUsrRid
		--INTO #sVIPService
		FROM dbo.eVIPService VIPs
		WHERE (VIPs.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
	), cteDtlRid AS (
		SELECT MAX(vd.RowID) AS RowID, vd.wVIPServiceRid
		FROM eVIPService vs
		INNER JOIN eVIPServiceDtl vd
		ON vs.RowID = wVIPServiceRid
		GROUP BY vd.wVIPServiceRid
	)
	SELECT DISTINCT vs.*, vd.wRemark, vd.wStatus
	
	FROM cteVIPService vs
	INNER JOIN cteDtlRid dr
	ON vs.RowID = dr.wVIPServiceRid
	INNER JOIN eVIPServiceDtl vd
	ON vd.RowID = dr.RowID AND vd.wStatus <> 'D'


	
END
GO
