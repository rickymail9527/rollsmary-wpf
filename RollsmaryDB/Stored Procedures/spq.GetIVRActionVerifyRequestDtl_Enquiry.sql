SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRActionVerifyRequestDtl_Enquiry]
/*
	版面：電話記錄查詢 -> 詳情->選中 wType = 'IVR_VERIFY_TO_PLAY_ACTION'  要顯示右邊
	 EXEC [spq].[GetIVRActionVerifyRequestDtl_Enquiry]  '','10000000010050'	
	Update 2018-06-28 11:49 加入OP#19745 新IVR ACTION流程
*/  @pGuid AS VARCHAR(200),--這個參數暫時不用
	@pRowID AS BIGINT
AS
BEGIN	
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	SELECT ivrd.RowID,
        ivrd.wIVRActionVerifyRequestRid,
		ivr.wGuid,
		ivr.wIsTeleBet,
		ivrd.wSeqNo,
		ivrd.wActionType,
		ivrd.wCurrCode,
		ivrd.wAmount,
		ivrd.wRatio,
		ivrd.wTranGuid,
		ivrd.wSourceCurrCode,
		ivrd.wSourceAmount,		
		a.wAgentCodeIn AS wFrAgentCodeIn,
		a.wAgentCode_Display AS wFrAgentCode_Display,	
		a.wCName AS wFrAgentCName,	
		ma.wAgentCodeIn AS 	wToAgentCodeIn,
		ma.wAgentCode_Display AS wToAgentCode_Display,
		ma.wCName AS wToAgentCName
	FROM dbo.eIVRActionVerifyRequestDtl AS ivrd INNER	JOIN	
		 dbo.eIVRActionVerifyRequest AS ivr ON ivrd.wIVRActionVerifyRequestRid = ivr.RowID LEFT JOIN
         dbo.mAgent a ON a.wAgentCodeIn = ivr.wAgentCodeIn AND a.wStatus = 'A' LEFT JOIN
         dbo.mAgent ma ON ivrd.wAgentCodeIn = ma.wAgentCodeIn AND ma.wStatus = 'A'
		 WHERE ivr.RowID = @pRowID;

END	

GO
