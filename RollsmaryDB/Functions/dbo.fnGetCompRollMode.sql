SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetCompRollMode]
(
	/*
		Select * FROM  dbo.fnGetCompRollMode()		
	*/
)
RETURNS
@sModeList Table
	(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAllSelectMode VARCHAR(1),				-- 轉碼可Select ChipCode, CurrCode, PlayType
		wSelectChipCode VARCHAR(1),				-- 轉碼可Select ChipCode
		wSelectCurrCode VARCHAR(1),				-- 轉碼可Select CurrCode	
		wSelectPlayType VARCHAR(1),				-- 轉碼可Select PlayType
		wCreateSettleSetWhenRoll VARCHAR(1),	-- 轉碼先自動Create eSettleItemSet
		wLocation VARCHAR(50),					-- Location
		wBPlayMthComm VARCHAR(1),				-- B數佣金月結
		wBPlayCheckChipCurr VARCHAR(1)			-- B數設定表檢查CHIPCODE,CURRCODE
	)
AS
BEGIN
	----	
	INSERT @sModeList
	(
	    wCompNo,
		wCageCodeIn,
		wAllSelectMode,
		wSelectChipCode,
		wSelectCurrCode,
		wSelectPlayType,
		wCreateSettleSetWhenRoll,
		wLocation,
		wBPlayMthComm,
		wBPlayCheckChipCurr
	)
	-- 33,34,36,37,38,39,41 (manila comp but 晨麗撲克王 no Rolling)
	SELECT item AS wCompNo, mc.wCageCodeIn, '1' AS wAllSelectMode, '1' AS wSelectChipCode,  '1' AS wSelectCurrCode,  '1' AS wSelectPlayType, '1' AS wCreateSettleSetWhenRoll, 'manila' AS wLocation, '1' AS wBPlayMthComm , '1' AS wBPlayCheckChipCurr
		FROM fnSplit((Select wValue from mSysTable Where wItemCode='MANILA_COMP'), ',')
		INNER JOIN dbo.mCage mc
			ON item = mc.wCompNo
	UNION ALL
	-- 51 (vietname comp)
	SELECT item AS wCompNo, mc.wCageCodeIn, '1' AS wAllSelectMode, '1' AS wSelectChipCode,  '1' AS wSelectCurrCode,  '1' AS wSelectPlayType, '1' AS wCreateSettleSetWhenRoll, 'vietnam' AS wLocation, '1' AS wBPlayMthComm , '0' AS wBPlayCheckChipCurr
		FROM fnSplit((Select wValue from mSysTable Where wItemCode='VIETNAM_COMP'), ',')
		INNER JOIN dbo.mCage mc
			ON item = mc.wCompNo
	UNION ALL
	-- 52 (cambodia comp)
	SELECT item AS wCompNo, mc.wCageCodeIn, '1' AS wAllSelectMode, '1' AS wSelectChipCode,  '1' AS wSelectCurrCode,  '1' AS wSelectPlayType, '1' AS wCreateSettleSetWhenRoll, 'cambodia' AS wLocation, '1' AS wBPlayMthComm , '1' AS wBPlayCheckChipCurr
		FROM fnSplit((Select wValue from mSysTable Where wItemCode='CAMBODIA_COMP'), ',')
		INNER JOIN dbo.mCage mc
			ON item = mc.wCompNo
	UNION ALL
	-- 51 (Australia comp)
	SELECT item AS wCompNo, mc.wCageCodeIn, '0' AS wAllSelectMode, '0' AS wSelectChipCode,  '0' AS wSelectCurrCode,  '0' AS wSelectPlayType, '0' AS wCreateSettleSetWhenRoll, 'australia' AS wLocation, '1' AS wBPlayMthComm , '1' AS wBPlayCheckChipCurr
		FROM fnSplit((Select wValue from mSysTable Where wItemCode='AUSTRALIA_COMP'), ',')
		INNER JOIN dbo.mCage mc
			ON item = mc.wCompNo
	RETURN ;
END

GO
