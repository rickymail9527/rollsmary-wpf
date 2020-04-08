SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAuthListDtl_ByAgentCodeIn]
    (
      @pAgentCodeIn NVARCHAR(20) ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  wAgentCodeIn ,
                wAgentCode ,
                CASE WHEN @pwLangCd = 'en-GB' THEN wEName
                     ELSE wCName
                END AS wCName ,
                wSex ,
                wTel
        FROM    RollsMary.dbo.mAgent
        WHERE   wAgentCodeIn = @pAgentCodeIn;
    END;




GO
