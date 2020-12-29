
CREATE PROCEDURE [CRMspq].[GetIsExistAgent_ByAgentCodeIn_LineGrp]
    (
      @pAgentCodeIn VARCHAR(14) = '' ,
      @pLineGrp NVARCHAR(10) = ''		
    )
AS
    BEGIN
	
	/*
		Related Module:
		2016-07-15 Tony R#18448, OP#749, CRM.Marketing.AgentMembershipInfo 戶口會籍部相關資料管理
	
		exec CRMspq.GetIsExistAgent_ByAgentCodeIn_LineGrp '1000028085', ''
	*/


	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	
	
        SELECT  ma.RowID
        FROM    dbo.mAgent ma
        WHERE   ( ma.wAgentCodeIn = @pAgentCodeIn
                  OR ma.wAgentCode_Src = @pAgentCodeIn
                  OR ma.wAgentCode_Old = @pAgentCodeIn
                )
                AND ( @pLineGrp = ''
                      OR @pLineGrp IS NULL
                      OR ma.wLineGrp = @pLineGrp
                    );		
    END;