SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentContactPerson] (
	@pAgentCodeIn		VARCHAR(14),
    @pPageSize			INT = 20,
    @pPageNum			INT = 1

	--EXEC [spq].[GetCreditControlAgentContactPerson]  '1000018080',20,1
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
	SET NOCOUNT ON;
    
    SELECT
    	a.RowID, a.wAgentCodeIn, a.wCName, a.wAuthIdentity, wLang1 = aLang.wCName, 
        a.wTel, 
        wHasPhoto = CASE WHEN 
        				--ap.wPhoto IS NOT NULL OR ap.wPassport IS NOT NULL OR
						--ap.wIDCopy IS NOT NULL OR ap.wSignature IS NOT NULL OR
						--ap.wAppForm IS NOT NULL
						ed.RowID IS NOT NULL 
        			THEN 'Y' ELSE 'N' END
    FROM
    	mAgent a
    LEFT JOIN
    	--mAgentPhoto ap ON a.wAgentCodeIn = ap.wAgentCodeIn
		RollsMary_Doc.dbo.eDocument ed ON ed.wRefRID = a.wAgentCodeIn 
			AND ed.wRefTable ='magent' 
			AND ed.wStatus = 'A' 
			AND ed.wType IN ('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION')
			AND ed.wFileData IS NOT NULL 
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
