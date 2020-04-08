SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEventGift_ByEventDtlRid]
/*BTM Visa卡申請管理*/
	@pEventDtlRid bigint
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllEventGift AS (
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
		cteAllEventGift eeg
	INNER JOIN 
		dbo.mGift mg ON mg.RowID = eeg.wGiftRid
	WHERE eeg.wEventDtlRid = @pEventDtlRid
END
GO
