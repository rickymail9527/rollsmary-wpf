SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerCountryList]
    (	
		@pLang	VARCHAR(10)
    )
AS 
    BEGIN	 
	
	;WITH cteCountryList AS (
	 		SELECT mc.wCurrCode
			,wTitle = ISNULL(ml.wTitle, mc.wLocation)
			,mc.wLocation
			,wLocationGrp = ISNULL(mc.wLocationGrp, '')
			,(CASE WHEN mc.wLocationGrp = 'mac01' THEN 'N' ELSE 'Y' END) AS wIsOverseaLocation
		FROM RollsMary.DBO.mCompany mc
		LEFT JOIN RollsMary.dbo.mLookUp ml
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
		GROUP BY mc.wCurrCode
			,ml.wSeqNo
			,ml.wTitle
			,mc.wLocation
			,mc.wLocationGrp	
		)
		SELECT ccl.wLocation AS Location ,
               ccl.wLocationGrp AS LocationGrp,
			   ccl.wCurrCode AS CurrCode,
               lul.Title AS  Title,
               lul.Lang
		 FROM cteCountryList ccl
		 INNER JOIN dbo.LookUpLang lul ON lul.RecCode=ccl.wLocation AND lul.RecType='Country' AND lul.Lang=@pLang
		 
    END;

GO
