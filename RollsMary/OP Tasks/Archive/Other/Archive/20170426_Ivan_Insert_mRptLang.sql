
IF (SELECT COUNT(*) FROM dbo.mRptLang WHERE wType = 'AtRptSalaryStatement_BPointExp' AND wLang = 'zh-TW' AND wFieldName='txtTitle') = 0
BEGIN
	Insert Into mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) 
	Values ('AtRptSalaryStatement_BPointExp', 'zh-TW', 'txtTitle', N'B分消費明細' , N'B分消費明細',  N'新細明體', 11);

END

IF (SELECT COUNT(*) FROM dbo.mRptLang WHERE wType = 'AtRptSalaryStatement_BPointExp' AND wLang = 'zh-TW' AND wFieldName='txtUnLvlAgent') = 0
BEGIN
	Insert Into mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) 
	Values ('AtRptSalaryStatement_BPointExp', 'zh-TW', 'txtUnLvlAgent', N'下線戶口' , N'下線戶口',  N'新細明體', 11);

END

IF (SELECT COUNT(*) FROM dbo.mRptLang WHERE wType = 'AtRptSalaryStatement_BPointExp' AND wLang = 'en-GB' AND wFieldName='txtTitle') = 0
BEGIN
	Insert Into mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) 
	Values ('AtRptSalaryStatement_BPointExp', 'en-GB', 'txtTitle', 'B Point Expenses' , 'B Point Expenses',  N'新細明體', 11);

END

IF (SELECT COUNT(*) FROM dbo.mRptLang WHERE wType = 'AtRptSalaryStatement_BPointExp' AND wLang = 'en-GB' AND wFieldName='txtUnLvlAgent') = 0
BEGIN
	Insert Into mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) 
	Values ('AtRptSalaryStatement_BPointExp', 'en-GB', 'txtUnLvlAgent', 'Down Level Agent' , 'Down Level Agent',  N'新細明體', 11);

END


