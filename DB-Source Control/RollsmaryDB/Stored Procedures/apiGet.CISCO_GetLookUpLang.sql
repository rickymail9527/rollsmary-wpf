SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[CISCO_GetLookUpLang] ( @pType AS VARCHAR(15),
                                                  @pCode AS VARCHAR(30),
                                                  @pLang AS VARCHAR(10) )
AS
    BEGIN	
        SET @pType = ISNULL(@pType, '');
        SET @pCode = ISNULL(@pCode, '');
        SET @pLang = ISNULL(@pLang, '');

        SELECT  mul.wType,
                mul.wCode,
                mul.wTitle,
                mul.wLang
        FROM    mLookUpLang mul WITH ( NOLOCK )
        WHERE   ( @pType = mul.wType
                  OR @pType = '' )
                AND ( @pCode = mul.wCode
                      OR @pCode = '' )
                AND ( @pLang = mul.wLang
                      OR @pLang = '' );
    END;


GO
