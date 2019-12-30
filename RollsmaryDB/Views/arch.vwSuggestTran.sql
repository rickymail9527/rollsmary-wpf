SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSuggestTran]
AS
SELECT
	  st.RowID,
      st.wCompNo,
      st.wCageCodeIn,
      st.wLocation,
      st.wCurDateTime,
      st.wAgentCodeIn,
      st.wRemark,
      st.wUpdBy,
      st.wUpdDt,
      st.wCustFeature,
      st.wUserLineGrp,
      st.wStatus
FROM [RollsMary].[dbo].[eSuggestTran] AS st
WHERE 1 = 0;









GO
