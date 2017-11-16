
CREATE PROCEDURE [spq].[GetWarehouseLst]
    @pName NVARCHAR(100) ,
    @pWarehouseCd VARCHAR(30) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;   
		
        SET @pName = ISNULL(@pName, '');
        SET @pWarehouseCd = ISNULL(@pWarehouseCd, '');     
	
        WITH    cteData
                  AS ( SELECT   w_t.RowID ,
                                w_t.wDepartmentCode ,
                                w_t.wCName ,
                                w_t.wEName ,
                                w_t.wStatus ,
                                w_t.wCrtDt ,
                                w_t.wUpdDt ,
                                'N' AS RecordState
                       FROM     dbo.mWarehouse w_t
                       WHERE    ( @pName = ''
                                  OR w_t.wCName LIKE N'%' + @pName + '%'
                                  OR w_t.wEName LIKE N'%' + @pName + '%'
                                )
                                AND ( @pWarehouseCd = ''
                                      OR w_t.wDepartmentCode = @pWarehouseCd
                                    )
                                AND ( @pStatus = ' '
                                      OR w_t.wStatus = @pStatus
                                    )
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;