SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseDtl_CurrMTH]
	(
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pIsTelbRolling varchar(1),
	@pDrinkGrp INT = 0, --通用 = 0, 不通用 = 1
	@pCurrCode varchar(3)='',
	@pLocationGrp nvarchar(15)=''
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheAgentCommDrinkDtl VARCHAR(1);

	SET @sTable = 'eAgentCommDrinkDtl';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheAgentCommDrinkDtl OUTPUT;
							
	;WITH cteAllAgentCommDrinkDtl AS (
	   SELECT 
		  eacdd.RowID,
		  eacdd.wYearMth,
		  eacdd.wCurr,
		  eacdd.wRollingOrg,
		  eacdd.wDrinkRate,
		  eacdd.wDrinkShareOrg,
		  eacdd.wDrinkNonShareOrg,
		  eacdd.wDrinkGrp,
		  eacdd.wIsLocalCapital,
		  eacdd.wCompNo,
		  eacdd.wAgentCodeIn,
		  eacdd.wDnAgentCodeIn,
		  eacdd.wRollTypeCode,
		  eacdd.wIsTelbRolling
	   FROM dbo.eAgentCommDrinkDtl AS eacdd
	   WHERE eacdd.wAgentCodeIn = @pAgentCodeIn 
		   AND eacdd.wYearMth = @pYearMth 
		   AND (eacdd.wIsTelbRolling = @pIsTelbRolling OR @pYearMth < '201611' )--'201611先開始有電投積分'
		   AND (eacdd.wDrinkShareOrg <> 0 OR eacdd.wDrinkNonShareOrg <> 0)
		   AND (@pCurrCode= '' or eacdd.wCurr = @pCurrCode)
	   UNION ALL
	   SELECT  
		  vacdd.RowID,
		  vacdd.wYearMth,
		  vacdd.wCurr,
		  vacdd.wRollingOrg,
		  vacdd.wDrinkRate,
		  vacdd.wDrinkShareOrg,
		  vacdd.wDrinkNonShareOrg,
		  vacdd.wDrinkGrp,
		  vacdd.wIsLocalCapital,
		  vacdd.wCompNo,
		  vacdd.wAgentCodeIn,
		  vacdd.wDnAgentCodeIn,
		  vacdd.wRollTypeCode,
		  vacdd.wIsTelbRolling
	   FROM arch.vwAgentCommDrinkDtl AS vacdd
	   WHERE @sUseArcheAgentCommDrinkDtl = 'Y'
	   	   AND vacdd.wAgentCodeIn = @pAgentCodeIn 
		   AND vacdd.wYearMth = @pYearMth 
		   AND (vacdd.wIsTelbRolling = @pIsTelbRolling OR @pYearMth < '201611' )--'201611先開始有電投積分'
		   AND (vacdd.wDrinkShareOrg <> 0 OR vacdd.wDrinkNonShareOrg <> 0)
		   AND (@pCurrCode= '' or vacdd.wCurr = @pCurrCode)
	)
	SELECT CDD.RowID, CDD.wYearMth, CP.wCName AS wCompCName, ma.wAgentCode, ma.wCName AS wAgentCName,
		ma2.wAgentCode AS wDnAgentCode, ma2.wCName AS wDnAgentCName, mrt.wCName AS wRollTypeCodeCName, 
		CDD.wCurr AS wCurrCode, CDD.wRollingOrg, CDD.wDrinkRate, 
		CDD.wDrinkShareOrg, CDD.wDrinkNonShareOrg , 
		(CASE WHEN (CDD.wDrinkGrp = 1) THEN N'永利' ELSE N'共通' END) AS wDrinkGrpStr,
		(CASE WHEN (CDD.wIsLocalCapital = 'Y') THEN N'是' ELSE N'否' END) AS wIsLocalCapitalStr

	FROM cteAllAgentCommDrinkDtl CDD
	LEFT JOIN mCompany CP
	ON CDD.wCompNo = CP.wCompNo 
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = CDD.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma2
		ON ma2.wAgentCodeIn = CDD.wDnAgentCodeIn
	LEFT JOIN dbo.mRollType mrt
		ON mrt.wRollTypeCode = CDD.wRollTypeCode AND mrt.wCompNo = CP.wCompNo
	WHERE /*CDD.wAgentCodeIn = @pAgentCodeIn 
	AND CDD.wYearMth = @pYearMth 
	AND (CDD.wIsTelbRolling = @pIsTelbRolling OR @pYearMth < '201611' )--'201611先開始有電投積分'
	AND (CDD.wDrinkShareOrg <> 0 OR CDD.wDrinkNonShareOrg <> 0)
	AND */CDD.wDrinkGrp = @pDrinkGrp
	AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
									OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
	--AND (@pCurrCode= '' or CDD.wCurr = @pCurrCode)


END

GO
