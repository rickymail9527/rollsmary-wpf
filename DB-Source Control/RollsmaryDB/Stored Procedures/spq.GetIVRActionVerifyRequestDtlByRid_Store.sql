SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRActionVerifyRequestDtlByRid_Store] 
(
/*
        Remark:
        OP#19745 綜合理財 / 綜合借貸版面		
        EXEC [spq].[GetIVRActionVerifyRequestDtlByRid_Store] 10000000010001
*/
  @pIVRActionVerifyRequestRowId BIGINT
)
AS
   BEGIN
       SET NOCOUNT ON;

	    IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SELECT vr.RowID,vr.wIVRActionVerifyRequestRid,vr.wSeqNo,vr.wAgentCodeIn,vr.wActionType,vr.wCurrCode,vr.wAmount,vr.wRatio,vr.wTranGuid,vr.wSourceCurrCode,vr.wSourceAmount
	    FROM dbo.eIVRActionVerifyRequestDtl vr WHERE RowID = @pIVRActionVerifyRequestRowId

   END;

  
  
GO
