---------------------------INSERT PART --------------------------------
 IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','其他消費','zh-TW')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','其他消費','zh-CN')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','Other Expense','en-GB')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','Other Expense','ja-JP')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','Other Expense','th-TH')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','Other Expense','ko-KR')
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'DEPOSIT' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_EXPENSE_TYPE')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_EXPENSE_TYPE', 'DEPOSIT','Other Expense','en-US')
END

------------------------UPDATE PART-----------------------------------------
 Select * 
--Update mlu Set wTitle = N'マニラ'
 FROM RollsMary.dbo.mLookUpLang mlu Where wType = 'TT_LOCATION' And wCode = 'manila' And wLang = 'ja-JP' 
Select * 
--Update mlu Set wTitle = N'มานิลา'
 FROM RollsMary.dbo.mLookUpLang mlu Where wType = 'TT_LOCATION' And wCode = 'manila' And wLang = 'th-TH' 
Select * 
--Update mlu Set wTitle = N'ベトナム'
 FROM RollsMary.dbo.mLookUpLang mlu Where wType = 'TT_LOCATION' And wCode = 'vietnam' And wLang = 'ja-JP' 
Select * 
--Update mlu Set wTitle = N'베트남'
 FROM RollsMary.dbo.mLookUpLang mlu Where wType = 'TT_LOCATION' And wCode = 'vietnam' And wLang = 'ko-KR' 


