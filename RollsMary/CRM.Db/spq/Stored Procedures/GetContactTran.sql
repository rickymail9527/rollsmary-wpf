CREATE PROCEDURE [spq].[GetContactTran] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
     
        SELECT  ct.RowID,
                ct.wCompNo,
                ct.wContactType,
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
                ct.wUpdBy
        FROM    dbo.eContactTran ct
        WHERE   ct.RowID = @pRowID;
    END;