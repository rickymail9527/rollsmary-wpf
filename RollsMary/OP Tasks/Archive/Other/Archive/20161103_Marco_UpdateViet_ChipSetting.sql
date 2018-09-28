SELECT * FROM dbo.mChip WHERE wcompno=51
SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='viet01' ORDER BY wChipCode, wPlayType
select wChipCode, s.wPlayType, s.wCurrCode, * from mBPlaySet s where wcompno= 51 order by s.wChipCode, wCapitalType

/*
	DELETE FROM dbo.mChip WHERE wcompno=51 AND wChipCode='CNYB'
	UPDATE c SET wChipCode=N'HKDCNYB', wCName=N'港/人B', wEName=N'HKD/CNY B Chip', c.wCurrCodeRelate=N'HKD,CNY'
		FROM dbo.mChip c WHERE wcompno=51 AND wChipCode='HKDB'
	---
	UPDATE c SET wChipCode='HKDCNYB', wCounterChipCode=N'HKDCNYB', wRollCombo='HKDCNYB|CNY', wRollComboCName=N'港/人B賭人民幣', wRollComboEName=N'HKD/CNY B Chip Play RMB' 
		FROM dbo.mRollCombo c WHERE wLocationGrp='viet01' And wChipCode In ('CNYB')
	UPDATE c SET wChipCode='HKDCNYB',  wCounterChipCode=N'HKDCNYB', wRollCombo='HKDCNYB|HKD', wRollComboCName=N'港/人B賭港幣', wRollComboEName=N'HKD/CNY B Chip Play Hong Kong Dollar'  
		FROM dbo.mRollCombo c WHERE wLocationGrp='viet01' And wChipCode In ('HKDB')
	---
	Update s Set wChipCode=N'HKDCNYB' from mBPlaySet s where wcompno= 51 And wChipCode In ('CNYB','HKDB')
*/

