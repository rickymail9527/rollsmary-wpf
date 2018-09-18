Select * 
--Update rptl Set wValue = N'*カード消費含む'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtIncludeCardExp' And wLang = 'ja-JP' 
Select * 
--Update rptl Set wValue = N'*충전 카드 소비 포함'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtIncludeCardExp' And wLang = 'ko-KR' 
Select * 
--Update rptl Set wValue = N'*รวมบัตรใช้จ่ายด้วย'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtIncludeCardExp' And wLang = 'th-TH' 
Select * 
--Update rptl Set wValue = N'カード消費'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtCardExpenses' And wLang = 'ja-JP' 
Select * 
--Update rptl Set wValue = N'충전 카드 소비 포함'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtCardExpenses' And wLang = 'ko-KR' 
Select * 
--Update rptl Set wValue = N'รวมบัตรใช้จ่ายด้วย'
 FROM RollsMary.dbo.mRptLang rptl Where wType = 'AtRptSalaryStatement_PointExp' And wFieldName = 'txtCardExpenses' And wLang = 'th-TH' 
