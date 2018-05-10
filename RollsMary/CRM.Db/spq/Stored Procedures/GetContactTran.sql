CREATE PROCEDURE [spq].[GetContactTran] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
     
        SELECT  ct.RowID,
                ct.wCompNo,
				ct.wContactTypeName,
                ct.wRefNo,
                ct.wLocation,				
                ct.wCategoryCd,
				ct.wDeptCd,
                ct.wExpAmount,
				ct.wExpAmountCurrCode,
                ct.wDateFrom,
                ct.wDateTo,
                ct.wIsFullDay,
                ct.wContent,
                ct.wContactStatus,
                ct.wCancelRemark,
                ct.wStatus,
                ct.wCrtDt,
                ct.wCrtBy,
                ct.wUpdDt,
                ct.wUpdBy,
                ct.wReason,
                ct.wPurpose,
                ct.wAdviceRid,
                ct.wPeriod,
                ct.wApprover,
                ct.wRegion,
                ct.wAssistantDt,
                ct.wApproverDt
        FROM    dbo.eContactTran ct
        WHERE   ct.RowID = @pRowID;
    END;