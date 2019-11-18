SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRActionVerifyRequestDtlByRid]
(
/*
  版面: IVR-->綜合借貸
  Remark: OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)

  exec [spq].[GetIVRActionVerifyRequestDtlByRid] 10000000010001
*/
  @pRowID bigint
)
AS 
BEGIN	
	SET NOCOUNT ON;

	SELECT ivrd.RowID,
           ivrd.wIVRActionVerifyRequestRid,
           ivrd.wSeqNo,
           ivrd.wAgentCodeIn,
           ivrd.wActionType,
           ivrd.wCurrCode,
           ivrd.wAmount,
           ivrd.wRatio,
           ivrd.wTranGuid,
           ivrd.wSourceCurrCode,
           ivrd.wSourceAmount 
		FROM dbo.eIVRActionVerifyRequestDtl AS ivrd 
		WHERE ivrd.RowID = @pRowID;


END	
GO
