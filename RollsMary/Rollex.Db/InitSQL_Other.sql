SET IDENTITY_INSERT [dbo].[mOperateComp] ON 
INSERT INTO [dbo].[mOperateComp](RowID,wCName,wStatus,wCreateDateTime,wRemark,wTerminatedDateTime,wMain,
                                   wCompGrp,wCompGrpMain,wCommRate,wAppBidTakeRest,wIsOutside,wUpdBy,wUpdDt,wCredit,
								   wCompGroup,wIsCheckCredit,wIsCheckCreditAddCapital,wCreditHoldMultiple,wIsMainComp,wIsSystem)
Select 
	99998, N'營運部', 'O', getdate(), '' as wRemark, 
    wTerminatedDateTime = null, wMain = isnull(convert(bit, 1), convert(bit,0)), wCompGrp = '', wCompGrpMain = isnull(convert(bit, 1), convert(bit,0)), 0 as wCommRate, 
    wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
    wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,'N' AS wIsMainComp,'Y' AS wIsSystem
UNION ALL
Select 
	99999, N'海外部', 'O', getdate(), '' as wRemark, 
    wTerminatedDateTime = null, isnull(convert(bit, 1), convert(bit,0)) as wMain, '' as wCompGrp, isnull(convert(bit, 1), convert(bit,0)) as wCompGrpMain, 0 as wCommRate, 
    wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
    wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,'N' AS wIsMainComp,'Y' AS wIsSystem

SET IDENTITY_INSERT [dbo].[mOperateComp] OFF 