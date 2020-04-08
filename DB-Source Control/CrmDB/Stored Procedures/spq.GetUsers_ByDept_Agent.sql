SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsers_ByDept_Agent]
    (
      @pDept VARCHAR(15) ,
      @pStatus VARCHAR(10) ,
      @pLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  RowID ,
                CASE WHEN @pLangCd = 'en-GB' THEN wName
                     ELSE wCName
                END AS wCName ,
                wPrivateTel = '+' + wPrivateTelCountryCode + '-' + wPrivateTel ,
                wCName AS ChName ,
                wName AS Ename
        FROM    RollsMary.dbo.mUsr
        WHERE   ( ISNULL(@pStatus, '') = ''
                  OR wStatus = @pStatus
                )
                AND ( ISNULL(@pDept, '') = ''
                      OR wDept = @pDept
                    );
    END;



GO
