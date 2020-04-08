SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentContactPerson] (
	@pAgentCodeIn		VARCHAR(14),
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
    
    SELECT
    	a.RowID, a.wAgentCodeIn, a.wCName, a.wAuthIdentity, wLang1 = aLang.wCName, 
        a.wTel, 
        wHasPhoto = CASE WHEN 
        				ap.wPhoto IS NOT NULL OR ap.wPassport IS NOT NULL OR
                        ap.wIDCopy IS NOT NULL OR ap.wSignature IS NOT NULL OR
                        ap.wAppForm IS NOT NULL
        			THEN 'Y' ELSE 'N' END
    FROM
    	mAgent a
    LEFT JOIN
    	mAgentPhoto ap ON a.wAgentCodeIn = ap.wAgentCodeIn
    LEFT JOIN
    	mAgentLang alang ON a.wLang1 = aLang.wLangCode
    WHERE
    	a.wUpLvlAgentCodeIn = @pAgentCodeIn
    AND
    	a.wType = 'AUTH'
	AND
		a.wAuthIdentity IN ('AUTH','OWNER','BOSS','STAFF','WARRANTOR')  
    AND
    	a.wStatus = 'A'
	ORDER BY
    	a.wAuthIdentity
	OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT @pPageSize ROWS ONLY
END


GO
