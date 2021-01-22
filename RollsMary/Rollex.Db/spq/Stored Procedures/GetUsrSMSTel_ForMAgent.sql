CREATE PROCEDURE [spq].[GetUsrSMSTel_ForMAgent] 
( 
	/*
		版面:	一熊戶口同步時查找Agent的wDialCode,wTel
		Remark:			@ForUpdateMAgent, @ForInsertMAgent function
	*/
	@pAgentCodeIn	VARCHAR(14) 
)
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
        WHERE   ust.wAgentCodeIn = @pAgentCodeIn		
				AND ust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL') 

    END;