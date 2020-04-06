SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwForeignTour]
AS
Select ft.RowID,ft.wCageCodeIn,ft.wCompNo,ft.wAgentCodeIn, m.wAgentCode_Display, 
	   m.wCName as wAgentCName, ft.wTourType, ft.wForeignTourNo, ft.wDate, ft.wGameSite, l.wTitle as wGameSiteName, ft.wStartDate, ft.wRemark,
       ft.wStatus, ft.wTerminatedDateTime, ft.wUpdBy, p.wCName as wCName, ft.wUpdDt, 
	   (CASE WHEN fta.wForeignTourNo is null THEN 'N' ELSE 'Y' END) as wForeignTranExist --Y for 全團客戶開單,N for 個別客戶開單
	From mForeignTour ft
	LEFT JOIN mUsr p ON p.RowId = ft.wUpdBy
	LEFT JOIN mLookup l ON ft.wGameSite = l.wCode and l.wType = 'F_GAMESITE'
	LEFT JOIN mAgent m ON m.wAgentCodeIn = ft.wAgentCodeIn
	LEFT JOIN (Select distinct wForeignTourNo From eForeignTran) fta on fta.wForeignTourNo = ft.wForeignTourNo
	






GO
