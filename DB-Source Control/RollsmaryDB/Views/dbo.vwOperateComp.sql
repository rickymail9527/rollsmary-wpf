SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwOperateComp]
AS
select 
	oc.RowID, oc.wCName as wCompCName, oc.wStatus, oc.wCreateDateTime, oc.wRemark, 
	oc.wTerminatedDateTime, oc.wMain, oc.wCompGrp, oc.wCompGrpMain, oc.wCommRate, 
    oc.wAppBidTakeRest, oc.wIsOutside, oc.wUpdBy, oc.wUpdDt, oc.wCredit, 
    oc.wCompGroup, oc.wIsCheckCredit, oc.wIsCheckCreditAddCapital, oc.wCreditHoldMultiple,
    wCreditBalHKD = ISNULL(occ.wCreditBalHKD, 0),
	p.wCName as wUpdCName, p.wName as wUpdEName, 'N' as wIsSystem, oc.wIsMainComp
	From 
    	mOperateComp oc
	LEFT JOIN
		eOperateCompCredit occ ON oc.RowID = occ.wOperateCompRID AND occ.wStatus = 'O'
	Left Join 
    	mUsr p on p.RowId = oc.wUpdBy
UNION ALL
Select 
	99998, N'營運部', 'O', getdate(), '' as wRemark, 
    wTerminatedDateTime = null, wMain = isnull(convert(bit, 1), convert(bit,0)), wCompGrp = '', wCompGrpMain = isnull(convert(bit, 1), convert(bit,0)), 0 as wCommRate, 
    wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
    wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
    wCreditBalHKD = 0,
    wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp
UNION ALL
Select 
	99999, N'海外部', 'O', getdate(), '' as wRemark, 
    wTerminatedDateTime = null, isnull(convert(bit, 1), convert(bit,0)) as wMain, '' as wCompGrp, isnull(convert(bit, 1), convert(bit,0)) as wCompGrpMain, 0 as wCommRate, 
    wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
    wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
    wCreditBalHKD = 0,
    wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp





GO
