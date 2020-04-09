SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetNameCardLst]
    @pRefTable VARCHAR(50) ,
    @pRefRid BIGINT ,
    @pStatus CHAR(1) ,
    @pLangCd VARCHAR(10) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLangCd = UPPER(ISNULL(@pLangCd, ''));
	
        WITH    cteData
                  AS ( SELECT   nc_t.RowID ,
                                nc_t.wRefTable ,
                                nc_t.wRefRid ,
                                nc_t.wCountry ,
                                nc_t.wCompanyName ,
                                nc_t.wTitle ,
                                nc_t.wAddress ,
                                nc_t.wPhone ,
                                nc_t.wEmail ,
                                nc_t.wStatus ,
                                nc_t.wUpdBy ,
                                CASE WHEN @pLangCd = 'EN-US' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                nc_t.wUpdDt ,
                                'N' AS RecordState
                       FROM     dbo.mNameCard nc_t
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = nc_t.wUpdBy
                       WHERE    ( @pStatus = ' '
                                  OR nc_t.wStatus = @pStatus
                                )
                                AND ( nc_t.wRefTable = @pRefTable
                                      AND nc_t.wRefRid = @pRefRid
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
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
