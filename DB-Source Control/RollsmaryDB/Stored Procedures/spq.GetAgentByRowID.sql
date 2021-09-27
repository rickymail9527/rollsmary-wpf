SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByRowID]
	@pRowID	Bigint
AS
    SET NOCOUNT ON;
	SELECT      a.RowID,a.wAgentCode_Src, a.wAgentCode_Display, a.wAgentCode
    FROM        dbo.mAgent AS a LEFT OUTER JOIN
				(SELECT DISTINCT wAgentCodeIn, wAgentLevel, wShareLevel
				FROM            dbo.mAgentLevel
				WHERE        (wIsShareGrp = 'Y') AND (wExpireYearMth = '')) AS v ON v.wAgentCodeIn = a.wAgentCodeIn AND v.wShareLevel = a.wShareLevel LEFT OUTER JOIN
				dbo.mCage AS ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn LEFT OUTER JOIN
				dbo.mCompany AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo LEFT OUTER JOIN
				dbo.mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID LEFT OUTER JOIN
				dbo.mUsr AS uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID LEFT OUTER JOIN
				dbo.mAgent AS mg WITH (NOLOCK) ON a.wIntroducerCodeIn = mg.wAgentCodeIn
	WHERE       a.RowID=@pRowID;

RETURN 0
GO
