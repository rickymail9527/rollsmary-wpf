SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleItemSetOther_ByRowID]
	@pRowID	Bigint
AS
    SET NOCOUNT ON;

	WITH cteAllSettleItemSetOther AS (
	   SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wYearMth, wSetCode, 
	   wValue, wRemark, wUpdBy, wUpdDt, wCurrCode,wFxRate FROM dbo.eSettleItemSetOther AS esiso
	   --UNION ALL
	   --SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wYearMth, wSetCode, 
	   --wValue, wRemark, wUpdBy, wUpdDt, wCurrCode,wFxRate FROM arch.vwSettleItemSetOther AS vsiso
	),
	cteVw 
	AS(	
		Select s.RowID, s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wYearMth, s.wSetCode, lk.wTitle as wSetName, lk.wDescr as wSetDesc, s.wValue, s.wRemark, s.wUpdBy, s.wUpdDt,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName,s.wCurrCode,s.wFxRate,		
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3
		From cteAllSettleItemSetOther s
		Left Join mCompany c on c.wCompNo = s.wCompNo	
		Left Join mUsr p on p.RowId = s.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
		Left Join mLookUp lk on lk.wType ='SETTLE_OTHERSET' and lk.wCode=s.wSetCode
	)
	SELECT  [RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wAgentCodeIn]
		  ,[wYearMth]
		  ,[wSetCode]
		  ,[wSetName]
		  ,[wSetDesc]
		  ,[wValue]
		  ,[wRemark]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCompCName]
		  ,[wCompEName]
		  ,[wCompSeq]
		  ,[wUpdCName]
		  ,[wUpdEName]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wAgentCode]
		  ,[wAgentCName]
		  ,[wAgentEName]
		  ,[wAgentCode_Display]
		  ,[wLineGrp]
		  ,[wSort1]
		  ,[wSort2]
		  ,[wSort3]
	  FROM cteVw WHERE RowID = @pRowID;
RETURN 0

GO
