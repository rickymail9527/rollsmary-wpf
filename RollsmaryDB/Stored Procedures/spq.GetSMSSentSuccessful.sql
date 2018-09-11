SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSSentSuccessful]
(
	@pType		VARCHAR(50),
	@pReferRid	BIGINT
)
AS
BEGIN
	;With cteAllSMS AS
	(
		Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType 
		from eSMS WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType 
		from arch.vwSMS WITH (nolock)
	)
	SELECT RowID, wCompNo, wCageCodeIn, wDate , wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType,
			wLineGrp, wStatus, wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid,
			wActionDt, wSendType 
	FROM cteAllSMS WHERE wType = @pType AND wReferRid = @pReferRid
END
GO
