SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 
CREATE PROCEDURE [spq].[GetEventCodeList]
    (
      @pStatus VARCHAR(6) ,
      @pLangCd VARCHAR(10) = 'en-GB'	
    )
AS
    BEGIN  
        SET NOCOUNT ON;  
  
        SELECT  mec.RowID ,
                mec.wEventCode ,
                Name = CASE WHEN @pLangCd = 'en-GB' THEN mec.wEName
                            ELSE mec.wCName
                       END ,
                mec.wStatus
        FROM    mEventCode AS mec
        WHERE   ( @pStatus = ''
                  OR @pStatus = '\0'
                  OR @pStatus IS NULL
                  OR @pStatus = mec.wStatus
                );    

    END;  
  
  
  




GO
