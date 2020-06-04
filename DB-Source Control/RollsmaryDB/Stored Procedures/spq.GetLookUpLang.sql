SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetLookUpLang] ( -- spq.GetLookUpLang '', '', ''
                                        @pType AS VARCHAR(15),
                                        @pCode AS VARCHAR(30),
                                        @pLang AS VARCHAR(10) )
AS
    BEGIN	
        SET @pType = ISNULL(@pType, '');
        SET @pCode = ISNULL(@pCode, '');
        SET @pLang = ISNULL(@pLang, '');
        SELECT  wType,
                wCode,
                wTitle,
                wLang
        FROM    mLookUpLang WITH ( NOLOCK )
        WHERE   ( @pType = wType
                  OR @pType = '' )
                AND ( @pCode = wCode
                      OR @pCode = '' )
                AND ( @pLang = wLang
                      OR @pLang = '' );
    END;


GO
