CREATE PROCEDURE [spq].[GetEventGift_ByEventRid]
(
	@pEventRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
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
		FROM dbo.eEventGift eeg
		INNER JOIN dbo.eEventDtl ee
		ON eeg.wEventDtlRid = ee.RowID
		LEFT JOIN dbo.mUsr mu
		ON eeg.wUpdBy = mu.RowID
		LEFT JOIN dbo.mGift mg
		ON eeg.wGiftRid = mg.RowID
		WHERE ee.wEventRid = @pEventRid
		AND eeg.wStatus = 'A'
END