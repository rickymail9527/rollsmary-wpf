SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	
		;WITH cteAllUsrSMSTel AS (
			SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq--, wReferrerProfileRID
			FROM dbo.eUsrSMSTel AS eust WITH (nolock)
			WHERE eust.wStatus <> 'T'
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq 
			-- FROM arch.vwUsrSMSTel AS vust WITH (nolock)
		)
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
				--ust.wReferrerProfileRID
        FROM    cteAllUsrSMSTel ust
        WHERE   ust.wAgentCodeIn = @pAgentCodeIn		
				AND ust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL') 

    END;
GO
