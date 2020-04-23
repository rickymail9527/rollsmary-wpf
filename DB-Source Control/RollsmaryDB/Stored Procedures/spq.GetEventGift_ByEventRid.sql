SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEventGift_ByEventRid]
(
	@pEventRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
		WITH cteAllEventDtl AS (
		  SELECT eed.RowID, eed.wEventRid FROM dbo.eEventDtl AS eed
		  UNION ALL
		  SELECT ved.RowID, ved.wEventRid FROM arch.vwEventDtl AS ved
		),
		cteAllEventGift AS (
		  SELECT eeg.RowID,
			    eeg.wCurDateTime,
			    eeg.wEventDtlRid,
			    eeg.wGiftRid,
			    eeg.wValue,
			    eeg.wQuantity,
			    eeg.wUsedQuantity,
			    eeg.wStatus,
			    eeg.wIsVoid,
			    eeg.wUpdBy,
			    eeg.wUpdDt FROM dbo.eEventGift AS eeg
		  UNION ALL
		  SELECT veg.RowID,
			    veg.wCurDateTime,
			    veg.wEventDtlRid,
			    veg.wGiftRid,
			    veg.wValue,
			    veg.wQuantity,
			    veg.wUsedQuantity,
			    veg.wStatus,
			    veg.wIsVoid,
			    veg.wUpdBy,
			    veg.wUpdDt FROM arch.vwEventGift AS veg
	     )
		SELECT eeg.RowID
		,eeg.wCurDateTime
		,eeg.wEventDtlRid
		,eeg.wGiftRid
		,eeg.wValue
		,eeg.wQuantity
		,eeg.wUsedQuantity
		,eeg.wStatus
		,eeg.wIsVoid
		,eeg.wUpdBy
		,eeg.wUpdDt
		,mu.wCName AS wUpdByCName
		,mg.wName AS wGiftName
		,mg.wGiftType
		FROM cteAllEventGift eeg
		INNER JOIN cteAllEventDtl ee
		ON eeg.wEventDtlRid = ee.RowID
		LEFT JOIN dbo.mUsr mu
		ON eeg.wUpdBy = mu.RowID
		LEFT JOIN dbo.mGift mg
		ON eeg.wGiftRid = mg.RowID
		WHERE ee.wEventRid = @pEventRid
		AND eeg.wStatus = 'A'
END
GO
