SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMarkerCutPenalty_AA77770_ChipTranSum]
(
	/*
		exec [spq].[GetRptMarkerCutPenalty_AA77770_ChipTranSum] 'FI', '', 'macau', 'mac01', 'N'

		OP#36164,借貸截息現況列表
		Remark:參考sp:GetRptChipTranSum, 獲取AA77770包下線的存碼

		2020-02-25 加上分貨幣
	*/
	@pIBType		  VARCHAR(5),
	@pLineGrp 		  NVARCHAR(10),
	@pLocation		  VARCHAR(50) = 'macau',
	@pLocationGrp	  VARCHAR(15) = 'mac01',
	@pShowByCurrCode  VARCHAR(1) --只有FY(營運)/FF(海外)用到
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtnResult TABLE(
		wIBType VARCHAR(5), --FI(借貸)/FY(營運)/FF(海外),
		wLineGrpName NVARCHAR(10), --線組
		wShareGrp NVARCHAR(15), --線組
		wCurrCode VARCHAR(3), --貨幣
		wTranAmt_Round NUMERIC(18,1) NOT NULL DEFAULT 0 --AA77770凍結(四捨五入)
	)
	/*
	SELECT * FROM @sRtnResult
	RETURN
	*/

	DECLARE @sAgentCodeIn				VARCHAR(14) = '9500031312', --AA77770
			@sTDate						DATETIME2(7) = GETDATE(),
			@sShowSubAgent				VARCHAR(1) ='Y', --'Y' or 'N'
			@sAmtUnit					INT = 10000,
			@sYearMth					VARCHAR(6)

	CREATE TABLE #sTempAgentAmt(
		wIBType VARCHAR(5), --FI/FY/FF
		wShareGrp NVARCHAR(15), --線組
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTranAmt NUMERIC(18,6) NOT NULL DEFAULT 0 --AA77770凍結(四捨五入)
	)

    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
    )

	SELECT @sYearMth = CAST(YEAR(@sTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@sTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@sTDate) AS VARCHAR(2))  

    INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@sAgentCodeIn, '0', 'Y')

	IF (@pIBType = 'FI' OR ISNULL(@pIBType,'') =  '') 
	BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wCurDateTime, wType, wAgentCodeIn, wTranType, wCurrCode, wAmount, wIOURefNo, wIOUType
			FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wCurDateTime, wType, wAgentCodeIn, wTranType, wCurrCode, wAmount, wIOURefNo, wIOUType
			FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
		),cteAllIOUTran AS (
			SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM arch.vwIOUTran AS vit
		),ChipSumCS AS (
			SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode
			FROM cteAllCapitalTran ct
			WHERE ct.wCurDateTime <= @sTDate AND
				  ct.wType = 'F' AND
				  ct.wTranType = 'CS'
			GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo,ct.wCurrCode
		),ChipSum AS (
			SELECT ct.wAgentCodeIn, ct.wIOURefNo, cs.wCurrCode, SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * ISNULL(ct.wAmount, 0))/@sAmtUnit AS wTranAmt
			FROM ChipSumCS cs
			INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
			WHERE ct.wCurDateTime <= @sTDate AND
				  ct.wType = 'F'
			GROUP BY ct.wAgentCodeIn, ct.wIOURefNo, cs.wCurrCode
		),ChipSum_Grp AS (
			SELECT IIF(a.wShareGrp IS NULL,'',CONCAT('(',a.wShareGrp,')')) AS wShareGrp, cs.wAgentCodeIn, cs.wCurrCode, cs.wTranAmt
			FROM ChipSum cs
			LEFT JOIN dbo.mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN cteAllIOUTran cait ON cait.wRefNo = cs.wIOURefNo AND cait.wTranType IN ('SO', 'IO', 'CIO','PO')
			INNER JOIN dbo.mCompany c ON c.wCompNo = cait.wCompNo
			WHERE (@sAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn)) AND
				  (@pLocation='' OR c.wLocation= @pLocation) AND
				  (@pLocationGrp = '' OR c.wLocationGrp = @pLocationGrp) AND
				  (@pLineGrp = '' OR a.wLineGrp = @pLineGrp) AND
				  ROUND(cs.wTranAmt,6) <> 0
		)
		INSERT INTO #sTempAgentAmt
		(
			wIBType,
		    wShareGrp,
		    wAgentCodeIn,
			wCurrCode,
		    wTranAmt
		)
		SELECT 'FI', csg.wShareGrp, csg.wAgentCodeIn, csg.wCurrCode, SUM(csg.wTranAmt) AS wTranAmt
		FROM ChipSum_Grp csg
		GROUP BY csg.wShareGrp, csg.wAgentCodeIn, csg.wCurrCode
		HAVING SUM(csg.wTranAmt) <> 0
	END
	 
	IF (@pIBType IN  ('FY','FF') OR ISNULL(@pIBType,'') =  '')
    BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wCurDateTime, wType, wAgentCodeIn, wTranType, wCurrCode, wAmount, wAmountHKD, wIOURefNo, wIOUType
			FROM dbo.eCapitalTran AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wCurDateTime, wType, wAgentCodeIn, wTranType, wCurrCode, wAmount, wAmountHKD, wIOURefNo, wIOUType
			FROM arch.vwCapitalTran AS vct WITH (NOLOCK)
		),cteAllIOUTran AS (
			SELECT wType, wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM dbo.eSpecialIOUTran AS eit WHERE (ISNULL(@pIBType,'') =  '' AND eit.wType IN ('Y','F')) OR (ISNULL(@pIBType,'') <> '' AND eit.wType = IIF(@pIBType = 'FY','Y','F'))
			UNION ALL
			SELECT wType, wRefNo, wTranType, wCompNo, wCageCodeIn, wAgentCodeIn FROM arch.vwSpecialIOUTran AS vit WHERE (ISNULL(@pIBType,'') =  '' AND vit.wType IN ('Y','F')) OR (ISNULL(@pIBType,'') <> '' AND vit.wType = IIF(@pIBType = 'FY','Y','F'))
		),ChipSumCS AS (
			SELECT ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode
			FROM cteAllCapitalTran ct
			WHERE ct.wCurDateTime <= @sTDate AND
				  ct.wType = 'F' AND
				  ct.wTranType = 'CS'
			GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo, ct.wCurrCode
		),ChipSum AS (
			SELECT ct.wAgentCodeIn, ct.wIOURefNo, IIF(@pShowByCurrCode = 'Y',cs.wCurrCode,'HKD') AS wCurrCode, SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * ISNULL(IIF(@pShowByCurrCode = 'Y',ct.wAmount,ct.wAmountHKD), 0))/@sAmtUnit AS wTranAmt
			FROM ChipSumCS cs
			INNER JOIN cteAllCapitalTran ct ON cs.wAgentCodeIn = ct.wAgentCodeIn AND cs.wIOUType = ct.wIOUType AND cs.wIOURefNo = ct.wIOURefNo AND cs.wCurrCode = ct.wCurrCode 
			WHERE ct.wCurDateTime <= @sTDate AND
					ct.wType = 'F'
			GROUP BY ct.wAgentCodeIn, ct.wIOURefNo, IIF(@pShowByCurrCode = 'Y',cs.wCurrCode,'HKD')
		),ChipSum_Grp AS (
			SELECT IIF(cait.wType = 'Y','FY','FF') AS wIBType,IIF(a.wShareGrp IS NULL,'',CONCAT('(',a.wShareGrp,')')) AS wShareGrp, cs.wAgentCodeIn, cs.wCurrCode, cs.wTranAmt
			FROM ChipSum cs
			LEFT JOIN dbo.mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN cteAllIOUTran cait ON cait.wRefNo = cs.wIOURefNo AND cait.wTranType IN ('SO', 'IO', 'CIO')
			INNER JOIN dbo.mCompany c ON c.wCompNo = cait.wCompNo
			WHERE (@sAgentCodeIn ='' OR cs.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sAgentCodeIn)) AND
					(@pLocation='' OR c.wLocation= @pLocation) AND
					(@pLocationGrp = '' OR c.wLocationGrp = @pLocationGrp) AND
					(@pLineGrp = '' OR a.wLineGrp = @pLineGrp) AND
				    ROUND(cs.wTranAmt,6) <> 0
		)
		INSERT INTO #sTempAgentAmt
		(
			wIBType,
		    wShareGrp,
		    wAgentCodeIn,
			wCurrCode,
		    wTranAmt
		)
		SELECT csg.wIBType, csg.wShareGrp, csg.wAgentCodeIn, csg.wCurrCode, SUM(csg.wTranAmt) AS wTranAmt
		FROM ChipSum_Grp csg
		GROUP BY csg.wIBType, csg.wShareGrp, csg.wAgentCodeIn, csg.wCurrCode
		HAVING SUM(csg.wTranAmt) <> 0
    END

	;WITH cteAgentBal AS(
		SELECT mab.wAgentCodeIn
		FROM dbo.mAgentBal mab
		GROUP BY mab.wAgentCodeIn
		HAVING SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt) > 0
	),cteShareAgentLevel AS(
		SELECT staa.wAgentCodeIn,MIN(mal.wAgentLevel + 1) AS wAgentLevel --股東組的下一層(看最頂的股東組，User特別要求，說： 因為2線股東睇一次線的CASE 比較多)
		FROM #sTempAgentAmt staa
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = staa.wAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  mal.wIsShareGrp = 'Y'
		GROUP BY staa.wAgentCodeIn
	),cteShareLineAgentList AS(
		SELECT csal.wAgentCodeIn --股東組的下一層如果是股東就是股東線，否則就是代理線，注意：股東組正常是不會有借貸單的
		FROM cteShareAgentLevel csal
		INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = csal.wAgentCodeIn AND mal.wAgentLevel = csal.wAgentLevel
		INNER JOIN cteAgentBal cab ON cab.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  cab.wAgentCodeIn IS NOT NULL
		GROUP BY csal.wAgentCodeIn
	)
	INSERT INTO @sRtnResult
	(
		wIBType,
		wLineGrpName,
	    wShareGrp,
		wCurrCode,
	    wTranAmt_Round
	)
	SELECT staa.wIBType, IIF(cslal.wAgentCodeIn IS NOT NULL,N'股東線組',N'代理線組'), staa.wShareGrp, staa.wCurrCode, ROUND(ISNULL(SUM(staa.wTranAmt),0),1)
	FROM #sTempAgentAmt staa
	LEFT JOIN cteShareLineAgentList cslal ON cslal.wAgentCodeIn = staa.wAgentCodeIn
	GROUP BY  staa.wIBType, staa.wShareGrp, IIF(cslal.wAgentCodeIn IS NOT NULL,N'股東線組',N'代理線組'), staa.wCurrCode

	SELECT *
	FROM @sRtnResult
END


GO
