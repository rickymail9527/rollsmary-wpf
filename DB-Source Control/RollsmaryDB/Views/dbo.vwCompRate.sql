SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwCompRate]
AS
SELECT  s.RowID,  c.wLocationGrp, s.wLineGrp, c.wDrinkGrp, c.wCName AS wCompCName, c.wShortName AS wCompShortName, s.wEffectYearMth, s.wExpireYearMth,
				CASE WHEN ISNULL(s.wChipCode,'') != '' THEN  s.wChipCode ELSE　'' END + 
				CASE WHEN ISNULL(s.wCurrCode,'')!='' THEN ',' +  s.wCurrCode ELSE '' END + 
				CASE WHEN ISNULL(s.wPlayType,'') != '' THEN ',' + ml.wTitle ELSE ''END AS wDisplayType,
				s.wChipCode,
				s.wCurrCode,
				s.wPlayType,
                (ISNULL(s.wCommRate01,0) + ISNULL(s.wCommRate02,0) + ISNULL(s.wCommRate03,0) + ISNULL(s.wCommRate04,0) + ISNULL(s.wCommRate05,0) + 
				 ISNULL(s.wCommRate06,0) + ISNULL(s.wCommRate07,0) + ISNULL(s.wCommRate08,0) + ISNULL(s.wCommRate09,0) + ISNULL(s.wCommRate10,0) + 
				 ISNULL(s.wIntroCommRate01,0) + ISNULL(s.wIntroCommRate02,0) + ISNULL(s.wRewardsCommRate01,0)) AS wCommRate, c.wCompNo, c.wSortSeq
FROM   dbo.eSettleItemSet AS s 
		INNER JOIN dbo.mCompany AS c ON C.wCompNo = S.wCompNo
		LEFT JOIN mLookup AS ml ON ml.wCode  = s.wPlayType AND ml.wType = 'PLAYTYPE'
WHERE  s.wType = 'D' AND s.wRollTypeCode = 'C'













GO
