SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [eli].[vwCustomer]
AS
SELECT        mc.RowID, mc.wCompNo, ma.wAgentCode, mc.wAgentCodeIn, mc.wCustCName, mc.wCustEName, mc.wIDNo, mc.wNickName, mc.wFeatureRemark, 
                         	CASE WHEN (e.wFileData IS NULL OR  e.wFileData = '') THEN 'N' ELSE 'Y' END AS wHavephoto, mu.wCName, mc.wStatus, mc.wLikeRemark, mc.wUpdBy, mc.wUpdDt, ma.wLineGrp, 
                         mc.wEliteCodeIn
FROM            dbo.mCustomer AS mc 
						OUTER APPLY (
									SELECT TOP 1 ed.wFileData,
										ed.wRefRID
									FROM RollsMary_Doc.dbo.eDocument AS ed
									WHERE ed.wType ='ID'
										AND  ed.wSizeType = 'M'
										AND  ed.wStatus = 'A'
										AND  mc.RowID = ed.wRefRID 
									ORDER BY ed.wUpdDt DESC 
									) AS e
						 LEFT OUTER JOIN  dbo.mAgent AS ma ON mc.wAgentCodeIn = ma.wAgentCodeIn 
						 LEFT OUTER JOIN  dbo.mUsr AS mu ON mc.wUpdBy = mu.RowID
WHERE        (ISNULL(mc.wEliteCodeIn, N'') <> '') OR
                         (mc.wStatus = 'A')







GO
