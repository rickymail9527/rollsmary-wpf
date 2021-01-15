CREATE VIEW [dbo].[vwVouBal]
AS
SELECT  vh.wVouId, vh.wVouDate, vh.wVouPrefix, vh.wVouYearMth, vh.wVouNo, 
		vd.wCompNo, vd.wDeptCode, vd.wAcctCode, vd.wVouDesc, vd.wBalType, vd.wVouAmt, vd.wCurrCode, vd.wCurrRate, vd.wVouAmtMain,
		wVouDrAmt = iif(vd.wBalType='D',1,0) * vd.wVouAmt,
		wVouCrAmt = iif(vd.wBalType='C',1,0) * vd.wVouAmt,
		wVouDrAmtMain = iif(vd.wBalType='D',1,0) * vd.wVouAmtMain,
		wVouCrAmtMain = iif(vd.wBalType='C',1,0) * vd.wVouAmtMain
FROM	glvou vh inner join GlVouDtl vd on vh.wVouId = vd.wVouId