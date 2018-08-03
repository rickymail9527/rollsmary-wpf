SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwTranLog]
AS
Select  e.RowID, e.wCurDateTime, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wRecRid, e.wDataCode, e.wLogDesc, e.wOperation, e.wRemark, e.wUpdBy, e.wUpdDt,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, 
		tt.wCName as wDataCName, tt.wEName as wDataEName,
		p.wCName as wUpdCName, p.wName as wUpdEName,
		a.wAgentCode as wAgentCode, a.wAgentCode_Display as wAgentCode_Display, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp,
		(CASE WHEN e.wOperation =1 THEN N'刪除' WHEN e.wOperation = 2 THEN N'新增' WHEN e.wOperation = 3 THEN N'更新' END) as wOperationDesc
	From eTranLog e
	Left Join mCompany c on c.wCompNo = e.wCompNo
	Left Join mUsr p on p.RowId = e.wUpdBy 
	Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
	Left Join mTranLogTable tt on tt.wDataCode = e.wDataCode






GO
