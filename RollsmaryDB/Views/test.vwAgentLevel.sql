SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [test].[vwAgentLevel]
AS
SELECT 
RowID
,wAgentCodeIn
,wAgentLevel
,wLvlAgentCodeIn
,wType
,wEffectYearMth
,wExpireYearMth
,wIsShareGrp
,wShareLevel
,wGroupHasCapital
FROM mAgentLevel





GO
