SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOURejectLog] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;


    SELECT iourl_t.RowID,
           iourl_t.wCurDateTime,
           iourl_t.wCompNo,
           iourl_t.wType,
           iourl_t.wReason,
           iourl_t.wAppByType,
           iourl_t.wApprovedBy,
           iourl_t.wRole,
           iourl_t.wAgentCodeIn,
           iourl_t.wAgentCodeIn_Auth,
           CAST('' AS NVARCHAR(30)) AS wCustCName,
           iourl_t.wCustomer,
           iourl_t.wTelbCustomerID,
           iourl_t.wCurrCode,
           iourl_t.wAmount,
           iourl_t.wRemark,
           iourl_t.wShowCreditInfo,
           iourl_t.wShowUpLvlCreditInfo,
           iourl_t.wUpdBy,
           iourl_t.wUpdDt,
           iourl_t.wDate,
           iourl_t.wShift,
           iourl_t.wOriginalMsg,
           iourl_t.wModifiedMsg,
           'N' AS RecordState
    FROM dbo.eIOURejectLog iourl_t
    WHERE @pRowID = iourl_t.RowID;
END;
GO
