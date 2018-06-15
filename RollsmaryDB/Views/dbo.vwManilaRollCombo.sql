SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [dbo].[vwManilaRollCombo]
AS
	/*
		現+PHP+PHP	
		現+PHPA+HKD	現+PHPB+HKD	
		現+PHPA+CNY	現+PHPB+CNY	
		電+PHPA+CNY	電+PHPB+CNY
		電+HKD+CNY	
	*/
		-- CAGAYAN locationGrp = philip01 --
	--SELECT 'philip01' AS wLocationGrp, 'LIVE' as wPlayType, 'PHP' as wChipCode, 'PHP' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip01' AS wLocationGrp, 'TEL' as wPlayType, 'CNYA' as wChipCode, 'CNY' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip01' AS wLocationGrp, 'TEL' as wPlayType, 'CNYB' as wChipCode, 'CNY' as wCurrCode, 'B' as wShowType
	--union ALL
	--Select 'philip01' AS wLocationGrp, 'TEL' as wPlayType, 'CNYB' as wChipCode, 'CNY' as wCurrCode, 'BX' as wShowType
	--union ALL
	---- Manila locationGrp = philip02 --
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHP' as wChipCode, 'PHP' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'HKD' as wChipCode, 'CNY' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPA' as wChipCode, 'HKD' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPB' as wChipCode, 'HKD' as wCurrCode, 'B' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPB' as wChipCode, 'HKD' as wCurrCode, 'BX' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPA' as wChipCode, 'CNY' as wCurrCode, '' as wShowType
	--union all
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPB' as wChipCode, 'CNY' as wCurrCode, 'B' as wShowType
	--union all
	--Select 'philip02' AS wLocationGrp, 'LIVE' as wPlayType, 'PHPB' as wChipCode, 'CNY' as wCurrCode, 'BX' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPA' as wChipCode, 'HKD' as wCurrCode, '' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPB' as wChipCode, 'HKD' as wCurrCode, 'B' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPB' as wChipCode, 'HKD' as wCurrCode, 'BX' as wShowType
	--union ALL
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPA' as wChipCode, 'CNY' as wCurrCode, '' as wShowType
	--union all
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPB' as wChipCode, 'CNY' as wCurrCode, 'B' as wShowType
	--union all
	--Select 'philip02' AS wLocationGrp, 'TEL' as wPlayType, 'PHPB' as wChipCode, 'CNY' as wCurrCode, 'BX' as wShowType

	SELECT * FROM mRollCombo





GO
