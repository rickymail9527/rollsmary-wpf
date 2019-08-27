SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMContactTranLst]
  @pAgentCodeIn	VARCHAR(14),
  @pDeptCd VARCHAR(15),
  @pCategoryCd	VARCHAR(30),
  @pContactStatus VARCHAR(30),
  @pFromDateTime DATETIME2,
  @pToDateTime DATETIME2,
  @pLangCd VARCHAR(30),
  @pPageSize INT = 999,
  @pPageNum INT = 1
AS
  BEGIN
    SET NOCOUNT ON;	

	SET @pDeptCd = ISNULL(@pDeptCd,'');
	SET @pCategoryCd = ISNULL(@pCategoryCd,'');
	SET @pContactStatus = ISNULL(@pContactStatus,'');
    SET @pFromDateTime = ISNULL(@pFromDateTime, CAST('1900-01-01' AS DATETIME2));
    SET @pToDateTime = ISNULL(@pToDateTime, CAST('2099-12-31' AS DATETIME2));    	
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
				
    IF @@trancount = 0
      SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
    ;WITH  cteData
            AS ( SELECT ct.RowID,
                        ct.wRefNo,
                        '' AS wContactType , --ct.wContactType,
                        ct.wContactTypeName,
                        ct.wDateFrom,
                        ct.wDateTo,
                        ct.wLocation,
                        ct.wCategoryCd,
                        ct.wContactStatus,
                        ct.wUpdDt,
                        ct.wUpdBy,
                        wUpdByName = CASE WHEN @pLangCd = 'en-GB' THEN u.wName ELSE u.wCName END
                 FROM CRM.dbo.eContactTran ct
				 LEFT JOIN CRM.dbo.eContactTranParticipant ctp ON ct.RowID = ctp.wContactTranRid
                 LEFT JOIN dbo.mUsr u ON u.RowID = ct.wUpdBy
                 WHERE  ( @pDeptCd = '' OR ct.wDeptCd = @pDeptCd )
                        AND ( @pContactStatus = '' OR ct.wContactStatus = @pContactStatus )
						-- R#48223 CRM.dbo.eContactTran 的 wCategoryCd 字段是多值 相關的sp要改為Like 20180510
                        --AND (@pCategoryCd = '' OR ct.wCategoryCd = @pCategoryCd)
						AND (@pCategoryCd = '' OR ct.wCategoryCd LIKE '%' + @pCategoryCd +'%' )  
                        AND ( ct.wDateTo >= @pFromDateTime )
                        AND ( ct.wDateFrom < DATEADD(DAY, 1, @pToDateTime) )
						AND (@pAgentCodeIn = '' OR ctp.wAgentCodeIn = @pAgentCodeIn )),
          cteCount AS (
               SELECT wRecordCount = COUNT(*)
               FROM cteData
          )

      SELECT  d.*,
              c.wRecordCount
      FROM    cteData d,
              cteCount c
      ORDER BY d.wUpdDt DESC
              OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION  ( RECOMPILE );

  END;



GO
