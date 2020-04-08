SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[SC_GetCompanyList]
    (
      /*
	SC API 
	2.3 Get RollsMary Company List
	*/
	-- exec [spq].[SC_GetCompanyList]  'en-gb'	
      @pLangCd VARCHAR(30) = 'zh-TW' ,
      @pCode INT = 0 OUTPUT ,
      @pMsg NVARCHAR(200) = '' OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;	
	
        SELECT  wCompNo ,
                CASE WHEN @pLangCd = 'en-gb' THEN wEName
                     ELSE wCName
                END AS wName ,
                wSortSeq
        FROM    RollsMary.dbo.mCompany
        WHERE   wStatus = 'A'
        ORDER BY wSortSeq;
    END;




GO
