SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompanyCoverageLst]
	@pCompNo BIGINT,
	@pName NVARCHAR(100),
    @pStatus CHAR(1) ,
	@pLangCd VARCHAR(10),
	@pPageNum INT = 1,
    @pPageSize INT = 999     
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		SET @pStatus = ISNULL(@pStatus , '');
		SET @pName = ISNULL(@pName , '');
		SET @pCompNo = ISNULL(@pCompNo , '');

        WITH    cteData
                  AS ( SELECT   cc_t.RowID, cc_t.wCompNo, cc_t.wName, cc_t.wRadius, cc_t.wLatitude, cc_t.wLongitude, cc_t.wStatus, cc_t.wUpdDt, cc_t.wUpdBy, 'N' AS RecordState  FROM dbo.mCompanyCoverage cc_t 
				  WHERE (@pStatus = ''  OR cc_t.wStatus = @pStatus)
				  AND  (@pName = ''  OR cc_t.wName = @pName)
				  AND (@pCompNo = ''  OR cc_t.wCompNo = @pCompNo)
				   )
                     ,
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
