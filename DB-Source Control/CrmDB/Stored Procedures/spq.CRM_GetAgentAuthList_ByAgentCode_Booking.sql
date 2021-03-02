SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[CRM_GetAgentAuthList_ByAgentCode_Booking]
    (
      @pAgentCode NVARCHAR(20) ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  wAgentCodeIn ,
                CASE WHEN @pwLangCd = 'en-GB' THEN wEName
                     ELSE wCName
                END AS wCName ,
                wCName AS ChName ,
                wSex ,
                wTel
        FROM    RollsMary.dbo.mAgent
        WHERE   wAgentCode_Old = @pAgentCode;
    END;



GO
