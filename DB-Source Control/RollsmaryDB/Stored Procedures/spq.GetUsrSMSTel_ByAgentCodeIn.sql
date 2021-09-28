SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel_ByAgentCodeIn] ( @pAgentCodeIn VARCHAR(14) )
AS
    BEGIN
        SET NOCOUNT ON;
	
		;WITH cteAllUsrSMSTel AS (
			SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq, wCountryCode, eust.wSunBinding,eust.wStatus--, eust.wReferrerProfileRID
			FROM dbo.eUsrSMSTel AS eust WITH (nolock)
			WHERE eust.wStatus <> 'T'
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq, wCountryCode 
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
                IIF(ust.wSeq=0,1,ust.wSeq) AS wSeq,
				ust.wCountryCode,
				ust.wSunBinding,
				ust.wStatus
				--, ust.wReferrerProfileRID
        FROM    cteAllUsrSMSTel ust
        WHERE   ust.wAgentCodeIn = @pAgentCodeIn
		;

    END;
GO
