
create PROCEDURE [spq].[GetUsrSMSTel_ByAgentCodeIn] ( @pAgentCodeIn VARCHAR(14) )
AS
    BEGIN
        SET NOCOUNT ON;
	
        SELECT  ust.RowID,
                ust.wAgentCodeIn,
                ust.wCustomerRid,
                ust.wType,
                ust.wUserLineGrp,
                ust.wDialCode,
                ust.wTel,
                ust.wSMSGrp,
                ust.wManageLvlAgentCodeIn,
                ust.wSeq
        FROM    dbo.eUsrSMSTel ust
        WHERE   ust.wAgentCodeIn = @pAgentCodeIn;

    END;