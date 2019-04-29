CREATE PROCEDURE [spq].[GetAgentAuthList_ByAgentCodeIn] (
      @pAgentCodeIn VARCHAR(14) ,
      @pLangCd VARCHAR(10)
)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

		SELECT  t.wAgentCodeIn ,
                t.wNickName ,
                (CASE WHEN @pLangCd = 'en-GB' THEN t.wEName ELSE t.wCName END) AS wCName ,
                t.wSex ,
                SUBSTRING((SELECT ',+' + ust.wDialCode + '-' + wTel FROM RollsMary.dbo.eUsrSMSTel ust WHERE wAgentCodeIn = t.wAgentCodeIn AND ust.wSMSGrp = 'TEL_GRP_TEL' FOR XML PATH('')),2,200000) AS wTel,
                ISNULL(t.wAuthIdentity, 'AUTH') AS wAuthIdentity
        FROM    RollsMary.dbo.mAgent AS t
        WHERE   ( t.wUpLvlAgentCodeIn = @pAgentCodeIn)
                AND t.wType = 'AUTH'
				--AND t.wAuthIdentity IN('AUTH','BOSS','CLIENT','FAMILY','OWNER','PARTNER','STAFF','WARRANTOR') 
                AND t.wStatus = 'A';
    END;