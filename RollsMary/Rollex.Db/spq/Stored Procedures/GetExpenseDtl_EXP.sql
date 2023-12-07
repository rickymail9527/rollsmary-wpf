CREATE PROCEDURE [spq].[GetExpenseDtl_EXP]
	
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pExpGroup nvarchar(10),
	@pDrinkGrp INT = 0, --通用 = 0, 不通用 = 1
	@pCurrCode varchar(3)='',
	@pLocationGrp nvarchar(15)=''

	
AS
BEGIN

	SET NOCOUNT ON;	

	SELECT CP.wCName AS wCompCName, cg.wCName AS wCageCName, ET.wDate, ET.wCurDateTime, ET.wCustName, 
	 ET.wVoucherNo, ET.wRoomNo, ET.wExpTypeCode, ET.wExpDesc, ISNULL(ET.wUnit, 0) AS wUnit, ET.wCurCode,
	 ET.wPrice, ISNULL(ET.wAmount, 0) as wAmount, ISNULL(ET.wRoomExpAmt, 0) AS wRoomExpAmt, ET.wRoomBookDt,
	 ET.wRoomCheckInDt, ET.wRoomDeptDt, ET.wRemark, ET.wRoomCfmCode, ET.wVoucherDt
	FROM eExpTran ET
	INNER JOIN mCompany CP
	ON ET.wCompNo = CP.wCompNo 
	INNER JOIN mCage cg
	ON cg.wCageCodeIn = ET.wCageCodeIn
	LEFT JOIN mSettlePeriod SP 
	ON SP.wPeriodCodeIn = ET.wPeriodCodeIn
	WHERE ET.wAgentCodeIn = @pAgentCodeIn
	AND (SP.wYear + SP.wMonth) = @pYearMth
	--AND ((ET.wExpGroup = @pExpGroup and @pExpGroup='UO') OR (ET.wExpGroup <> 'UO' and @pExpGroup = ''))
	AND CP.wDrinkGrp = @pDrinkGrp
	AND ET.wCurCode = @pCurrCode
	AND (@pLocationGrp= ''  
	or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
									OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02

END