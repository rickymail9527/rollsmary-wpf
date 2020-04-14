SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetmLookUp_CRM] (
	@pType VARCHAR(15) = null,
	@pLang VARCHAR(10) = 'zh-tw'
	/*
		exec [spq].[GetmLookUp_CRM]
		exec [spq].[GetmLookUp_CRM] 'REGION','zh-tw'
	*/
)

AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT	mlu.wType ,
            mlu.wCode ,
            mlu.wParentCode ,
            mlu.wLangCd ,
            mlu.wSeqNo ,
            mlu.wTitle ,
            mlu.wDescr ,
            mlu.wStatus ,
            mlu.wCanEdit ,
            mlu.wCanSelect ,
            mlu.wCrtBy ,
            mlu.wCrtDt ,
            mlu.wUpdBy ,
            mlu.wUpdDt
	FROM 
		CRM.dbo.mLookUp mlu 
	WHERE  
		(@pType IS NULL OR (mlu.wType = @pType)) 
		AND mlu.wLangCd = @pLang 
		AND mlu.wStatus = 'A'
	ORDER BY mlu.wSeqNo

END



GO
