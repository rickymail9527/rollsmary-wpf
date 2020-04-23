SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoomAllotment_Master]
    @pName      NVARCHAR(50) ,
    @pCode      VARCHAR(30) ,
    @pStatus    VARCHAR(1) ,
    @pLangCd    VARCHAR(10) ,
    @pPageSize  INT,
    @pPageNum   INT
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pName = NULLIF(@pName, '');
        SET @pCode = NULLIF(@pCode, '');
        SET @pStatus = NULLIF(@pStatus, '');
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'en-GB')

        ;WITH tResult AS ( 
            SELECT  ag.RowID ,
                    ag.wCode ,
                    ag.wName ,
                    ag.wRemark AS wRemarks ,
                    ag.wSeqNo ,
                    ag.wStatus ,
                    ag.wCrtDt ,
                    ag.wCrtBy ,
                    ag.wUpdDt ,
                    ag.wUpdBy ,
                    wRoomRid = CAST(0 AS BIGINT) ,
                    ag.wDept,
                    wUpdByCName = CASE WHEN @pLangCd = 'en-GB' THEN usr.wName ELSE usr.wCName END,
                    wCreatedByCName = CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName ELSE crusr.wCName END
            FROM dbo.mAllotmentGroup ag WITH(NOLOCK)
            INNER JOIN RollsMary.dbo.mUsr (NOLOCK) usr ON usr.RowID = ag.wUpdBy
            INNER JOIN RollsMary.dbo.mUsr (NOLOCK) crusr ON crusr.RowID = ag.wCrtBy
            WHERE ( @pStatus IS NULL OR @pStatus = ag.wStatus )
                AND ( @pName IS NULL OR ag.wName LIKE '%' + @pName + '%' )
                AND ( @pCode IS NULL OR ag.wCode = @pCode )
        ),
        tCount AS ( 
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT  *
        FROM tResult , tCount
        ORDER BY wCrtDt DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);
    END;
GO
