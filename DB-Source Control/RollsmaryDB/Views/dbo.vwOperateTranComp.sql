SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[vwOperateTranComp]
AS

select 
	otc.RowID, otc.wOperateTranRID, otc.wOperateCompRID, otc.wRatio, otc.wCommRate, otc.wFromApp, otc.wAgentCodeInBid, 
    otc.wUpdBy, otc.wUpdDt, oc.wCompGroup, otc.wLock,
    oc.wCName,oc.wIsOutside, oc.wCredit, occ.wCreditBalHKD, oc.wIsMainComp
From 
	eOperateTranComp otc
INNER JOIN 
	mOperateComp oc on otc.wOperateCompRID=oc.RowID
LEFT JOIN
	eOperateCompCredit occ ON otc.wOperateCompRID = occ.wOperateCompRID AND occ.wStatus = 'O'






GO
