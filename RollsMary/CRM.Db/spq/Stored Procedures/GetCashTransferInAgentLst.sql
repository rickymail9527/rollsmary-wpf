
CREATE PROCEDURE [spq].[GetCashTransferInAgentLst]

AS
    BEGIN
        SET NOCOUNT ON;
        
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;      
			  
        SELECT  wAgentCode,
                wAgentCodeIn
        FROM    RollsMary.dbo.mAgent
        WHERE   wType IN ('AGENT','STORE','STOREC') AND (wAgentCode =N'消1' OR wAgentCode =N'馬消1' OR wAgentCode =N'韓國9') AND wStatus!='T';
    END;