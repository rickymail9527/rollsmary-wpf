CREATE PROCEDURE [spq].[GetEventGift_ByEventDtlRid]
/*BTM Visa卡申請管理*/
	@pEventDtlRid bigint
AS
BEGIN
	SET NOCOUNT ON;


	SELECT
		eeg.RowID,
		eeg.wCurDateTime,
		eeg.wEventDtlRid,
		eeg.wGiftRid,
		eeg.wValue,
		eeg.wQuantity,
		eeg.wUsedQuantity,
		eeg.wQuantity - eeg.wUsedQuantity AS wQuantityBal,
		eeg.wStatus,
		eeg.wIsVoid,
		eeg.wUpdBy,
		eeg.wUpdDt,
		mg.wName,
		mg.wRemark
	FROM 
		dbo.eEventGift eeg
	INNER JOIN 
		dbo.mGift mg ON mg.RowID = eeg.wGiftRid
	WHERE eeg.wEventDtlRid = @pEventDtlRid
END