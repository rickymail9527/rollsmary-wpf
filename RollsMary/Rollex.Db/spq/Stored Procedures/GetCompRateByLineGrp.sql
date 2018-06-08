CREATE PROCEDURE [spq].[GetCompRateByLineGrp]
	@pLineGrp		NVARCHAR(10),
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pLocationGrp = ISNULL(@pLocationGrp,'');
	SET @pYearMth = ISNULL(@pYearMth,'');
	WITH vwTemp
		AS(
		SELECT  s.RowID,  c.wLocationGrp, s.wLineGrp, c.wDrinkGrp, c.wCName as wCompCName, c.wShortName as wCompShortName, s.wEffectYearMth, s.wExpireYearMth,
			CASE WHEN ISNULL(s.wChipCode,'') != '' THEN  s.wChipCode ELSE　'' END + 
				CASE WHEN ISNULL(s.wCurrCode,'')!='' THEN ',' +  s.wCurrCode ELSE '' END + 
				CASE WHEN ISNULL(s.wPlayType,'') != '' THEN ',' + ml.wTitle ELSE ''END AS wDisplayType,
				s.wChipCode,
				s.wCurrCode,
				s.wPlayType,
                (isnull(s.wCommRate01,0) + isnull(s.wCommRate02,0) + isnull(s.wCommRate03,0) + isnull(s.wCommRate04,0) + isnull(s.wCommRate05,0) + 
				 isnull(s.wCommRate06,0) + isnull(s.wCommRate07,0) + isnull(s.wCommRate08,0) + isnull(s.wCommRate09,0) + isnull(s.wCommRate10,0) + 
				 isnull(s.wIntroCommRate01,0) + isnull(s.wIntroCommRate02,0)) AS wCommRate, c.wCompNo, c.wSortSeq
		FROM   dbo.eSettleItemSet AS s 
			INNER JOIN dbo.mCompany AS c ON C.wCompNo = S.wCompNo
			LEFT JOIN mLookup AS ml ON ml.wCode  = s.wPlayType AND ml.wType = 'PLAYTYPE'
		WHERE  s.wType = 'D' AND s.wRollTypeCode = 'C'
		)
	SELECT * FROM vwTemp 
	WHERE (wLineGrp = @pLineGrp) AND
		  (@pLocationGrp = '' OR
		   wLocationGrp = @pLocationGrp OR
		  (@pLocationGrp = 'philip02' AND 
		  (wLocationGrp = 'philip02' OR wLocationGrp = 'philip01'))) AND
		  ((wEffectYearMth <= @pYearMth) AND
		  (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth ))
END
