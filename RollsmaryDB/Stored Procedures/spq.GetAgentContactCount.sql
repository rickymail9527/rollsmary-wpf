SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentContactCount] (
	/*
		MD 殺數報表-> 接觸次數
		exec [spq].[GetAgentContactCount] '1000010180', 'zh-tw'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pLang VARCHAR(10) = 'zh-tw'
)
AS
BEGIN
    /*
    OP#17487 發現數不對, 所以改, 

	SELECT 
		cc.wCode, 
		cc.wTitle,
		SUM(CASE WHEN ISNULL(ectp.RowID, '') <> '' THEN 1 ELSE 0 END) AS wConactCount
	FROM cteContactCat cc
	LEFT JOIN CRM.dbo.eContactTran ect
		ON cc.wCode = ect.wCategoryCd
	LEFT JOIN crm.dbo.eContactTranParticipant ectp
		ON ectp.wContactTranRid = ect.RowID
		AND ectp.wAgentCodeIn = @pAgentCodeIn
		AND ectp.wParticipated = 'Y'
	GROUP BY
		cc.wCode,
		cc.wTitle
	ORDER BY
		cc.wCode
		*/
    -- OP#17487 2018-04-10 eContactTran.wCategoryCd 有包含多個值 e.g. '02,03' , 所以改為Like
   ;WITH cteContactCat AS (
		SELECT 
			mlu.wCode, mlu.wTitle
		FROM crm.dbo.mLookUp mlu
		WHERE 
			mlu.wType = 'CONTACT_CATEGORY'
			AND mlu.wLangCd = @pLang
			AND mlu.wStatus = 'A'
			AND mlu.wParentCode = '' --2018-05-08,有同事加了  指定飯局, 但是不需要顯示
	),cteContactCatRecord AS (
	 SELECT cc.wCode, 
		cc.wTitle,
		SUM(CASE WHEN ISNULL(ectp.RowID, '') <> '' THEN 1 ELSE 0 END) AS wConactCount
	   FROM cteContactCat AS cc,  CRM.dbo.eContactTran ect INNER JOIN 
		  CRM.dbo.eContactTranParticipant ectp
		    ON ectp.wContactTranRid = ect.RowID
		    AND ectp.wAgentCodeIn = @pAgentCodeIn
		    AND ectp.wParticipated = 'Y' 
		WHERE ect.wCategoryCd like '%' + cc.wCode +'%'  --eContactTran.wCategoryCd 有包含多個值 e.g. '02,03' , 所以改為Like
	     GROUP BY 
		  cc.wCode,cc.wTitle
	)
    SELECT cc.wCode, cc.wTitle, ISNULL(ccr.wConactCount,0) AS wConactCount
		  FROM cteContactCat as cc LEFT JOIN
		        cteContactCatRecord ccr ON cc.wCode = ccr.wCode
		  ORDER BY cc.wCode;
END
GO
