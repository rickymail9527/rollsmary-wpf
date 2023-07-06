SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	查數易 - 代理各公司轉碼總數
*/
CREATE PROCEDURE [spq].[GetRollChkSum_ByCurrCode]
(
	/* 
		exec spqGetRollChkSum '1000010016', '2013', '02'	-- A
		exec spq.GetRollChkSum_ByCurrCode '1000010180', '2015', '10','','macau','',0,'',1,20	-- AA1		
	*/
	@pAgentCodeIn varchar(14),	
	@pYear varchar(4),
	@pMonth varchar(2),
	@pLocation AS VARCHAR(50) = '',
	@pCurrCode  as VARCHAR(3) = '',
	@pCompNo as int,
	@pCageCodeIn VARCHAR(14),
	@pWithHiddenPlay CHAR(1),
	@pPageNum INT,
	@pPageSize INT
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(50),
		[wCompNo] INT,
		[wCompName] NVARCHAR(30),
		[wCageCodeIn] VARCHAR(14),
		[wCageCName] NVARCHAR(30),
		[wChipCode] VARCHAR(10),
		[wCurDateTime] DATETIME2(7),
		[wTotRollAmt] DECIMAL(22, 4),
		[wCurrCode] VARCHAR(3),
		[wCashRollS] DECIMAL(38, 4),
		[wCashRollC] DECIMAL(38, 4),
		[wIOURoll] DECIMAL(38, 4),
		[wCIOURoll] DECIMAL(38, 4),
		[wMIOURoll] DECIMAL(38, 4),
		[wDailyBal] DECIMAL(22, 4),
		[wMthBal] DECIMAL(22, 4),
		[wCageDailyBal] DECIMAL(22, 4),
		[wCageMthBal] DECIMAL(22, 4),
		[wUpdByCName] NVARCHAR(30),
		[wRecordCount] INT
	);

	SELECT * FROM @sResult
	RETURN
	--*/

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	SET @pWithHiddenPlay = ISNULL(@pWithHiddenPlay,'N');

	IF @pPageSize <= 0
		SET @pPageSize = 20;


	DECLARE @sTable VARCHAR(50),
		@sDateTime VARCHAR(20),
		@sUseArchRollTran VARCHAR(1);


	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType, wChipCode, ISNULL(wProgramCentreRID, 0) AS wProgramCentreRID, wIsHiddenPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wChipCode, ISNULL(wProgramCentreRID, 0) AS wProgramCentreRID, wIsHiddenPlay from dbo.eRollTran WITH (nolock)
	)
	, 
	cteAllRollTranDtl
	AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wCurrCode, wCompNo, wCageCodeIn, wRollDateTime, wRolling,
		wDailyBal, wMthBal, wCageDailyBal, wCageMthBal, wUpdBy
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wYear, wMonth, wCurrCode, wCompNo, wCageCodeIn, wRollDateTime, wRolling,
		wDailyBal, wMthBal, wCageDailyBal, wCageMthBal, wUpdBy
		from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	),
	cteRollSum 
	as (
		Select 
        	wRollTranDtlRowID = rd.RowID,
            rt.wChipCode,
			Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
			SUM((CASE WHEN rr.wRollTypeCode IN ('MI') THEN rr.wRollRatio ELSE 0 END)) AS wMIOURoll
		From 
        	cteAllRollTranDtl rd (NOLOCK)
		inner Join 
        	cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
		inner Join 
        	cteAllRollTran rt (NOLOCK) on rt.wTranNo = rd.wTranNo
		LEFT JOIN SUNERP.dbo.ProgramCentre pc
			ON pc.RowID = rt.wProgramCentreRID
		WHERE
        	rd.wAgentCodeIn = @pAgentCodeIn
        AND
			rd.wYear = @pYear And rd.wMonth = @pMonth
		AND 
        	ISNULL(rt.wShowType,'') in ('','BX','E')
		AND 
        	(@pCurrCode = '' OR rd.wCurrCode = @pCurrCode)
        AND
        	(@pCompNo = 0 OR rd.wCompNo = @pCompNo)
		AND 
			(@pCageCodeIn = '' OR rd.wCageCodeIn = @pCageCodeIn)
		AND 
			ISNULL(pc.RecStatus, 'P') != 'C'
		AND 
			(@pWithHiddenPlay = 'Y' OR rt.wIsHiddenPlay = 'N')			
		Group by rd.RowID, rt.wChipCode
    )
	,
	cteData
	AS (
	SELECT 
    	a.wAgentCodeIn, a.wAgentCode_Display, wAgentCName = a.wCName, rtd.wCompNo, 
        wCompName = c.wCName, rtd.wCageCodeIn, cg.wCName AS wCageCName, s.wChipCode,
        wCurDateTime = rtd.wRollDateTime,
        wTotRollAmt = rtd.wRolling,
        rtd.wCurrCode, s.wCashRollS, s.wCashRollC, s.wIOURoll, s.wCIOURoll,s.wMIOURoll,
        rtd.wDailyBal, rtd.wMthBal, rtd.wCageDailyBal, rtd.wCageMthBal,
        wUpdByCName = u.wCName 
	FROM 
    	cteRollSum s
	INNER JOIN
    	cteAllRollTranDtl rtd ON s.wRollTranDtlRowID = rtd.RowID
    LEFT JOIN
    	mAgent a ON rtd.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	mCompany c ON rtd.wCompNo = c.wCompNo
	LEFT JOIN
		mCage cg ON rtd.wCageCodeIn = cg.wCageCodeIn
    LEFT JOIN
    	mUsr u ON rtd.wUpdBy = u.RowID
	WHERE 
		(@pLocation = '' OR c.wLocation = @pLocation)
	),
	cteCnt
	AS (
		SELECT count(cd.wAgentCodeIn) AS wRecordCount
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION (RECOMPILE);

	--IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	--	DROP TABLE #sTmpLevelList
END;
GO
