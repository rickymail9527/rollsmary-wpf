
CREATE PROCEDURE [spq].[GetGiftLst]
	@pAgentCodeIn VARCHAR(14),
	@pDate	DATE,
	@pCompNo INT,
	@pType	VARCHAR(30),
	@pDeptCd	VARCHAR(30),
    @pStatus CHAR(1),
	@pLangCd	VARCHAR(30),
	@pPageNum INT = 1,
    @pPageSize INT = 999
/*
-- Test Call
EXEC [spq].[GetGiftLst] @pAgentCodeIn = '', @pDate = '0001-01-01', @pCompNo = 10, @pType = NULL, @pDeptCd = '', @pStatus = ' ', @pLangCd = 'zh-TW', @pPageNum = 1, @pPageSize = 20;
*/
AS
    BEGIN
        SET NOCOUNT ON;

		SET @pDate = ISNULL(@pDate, '0001-01-01');
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
        WITH    cteData
                  AS ( SELECT   
						g_t.RowID, g_t.wCompNo, g_t.wCageCodeIn, g_t.wDeptCd, g_t.wAgentCodeIn, 
						g_t.wDate, g_t.wRecipient, g_t.wCurrCode, g_t.wAmount, g_t.wType, g_t.wSubType, g_t.wRemark, 
						g_t.wStatus, g_t.wCrtDt, g_t.wUpdDt, 'N' AS RecordState
						
						,a.wAgentCode_Display
						,wCompName = CASE WHEN @pLangCd = 'en-GB' THEN c.wEName ELSE c.wCName END
						,wStaffName = CASE WHEN @pLangCd = 'en-GB' THEN uStaff.wName ELSE uStaff.wCName END
						,CASE WHEN @pLangCd = 'en-GB' THEN usr.wName ELSE usr.wCName END AS wUpdByName
						,CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByName
					FROM 
						dbo.eGift g_t
					LEFT JOIN
						RollsMary.dbo.mAgent a ON g_t.wAgentCodeIn = a.wAgentCodeIn
					LEFT JOIN
						RollsMary.dbo.mCompany c ON g_t.wCompNo = c.wCompNo
					LEFT JOIN 
						[RollsMary].[dbo].[mUsr] uStaff ON uStaff.RowID = g_t.wStaffRid 
					LEFT JOIN 
						[RollsMary].[dbo].[mUsr] usr ON usr.RowID = g_t.wUpdBy 
					LEFT JOIN
						[RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = g_t.wCrtBy
					WHERE 
						(@pStatus = ' ' OR g_t.wStatus = @pStatus)
					AND
						(@pAgentCodeIn = '' OR g_t.wAgentCodeIn = @pAgentCodeIn)
					AND
						(@pDate = '0001-01-01' OR g_t.wDate = @pDate)
					AND
						(@pCompNo = 0 OR g_t.wCompNo = @pCompNo)
					AND
						(ISNULL(@pType, '') = '' OR g_t.wType = @pType)
					AND
						(@pDeptCd = '' OR g_t.wDeptCd = @pDeptCd)
						--AND g_t.wStatus = 'A'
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