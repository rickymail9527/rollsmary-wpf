SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAuthList_ByCName]
    (
      @pCName NVARCHAR(30) ,
      @pType VARCHAR(50) ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  wAgentCodeIn ,
                CASE WHEN @pwLangCd = 'en-GB' THEN wEName
                     ELSE wCName
                END AS wCName ,
                wSex ,
                wTel
        FROM    RollsMary.dbo.mAgent
        WHERE   wCName = @pCName
                AND wType = @pType
                AND wStatus = 'A';
    END;




GO
