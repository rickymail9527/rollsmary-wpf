SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	查數易 - 代理各公司(已出即出)轉碼總數
*/
CREATE PROCEDURE [spq].[GetRollChkSum_ByCurrCode_Instant_Offline]
(
	/* 
		
		exec spq.GetRollChkSum_ByCurrCode_Instant '1000010180', '2015', '10','macau', '',0,'', 1, 1000,1	-- AA1		
	*/
	@pAgentCodeIn varchar(14),	
	@pYear varchar(4),
	@pMonth varchar(2),
	@pLocation AS VARCHAR(50) = '',
	@pCurrCode  as VARCHAR(3) = '',
	@pCompNo as int,
	@pCageCodeIn	as varchar(14),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT
)
AS
BEGIN
	SET NOCOUNT ON;
	--dbml
	/*
	declare @sResult table (
		wAgentCodeIn		varchar(14),
		wAgentCode_Display	nvarchar(60),
		wAgentCName			nvarchar(60),
		wCompNo				int,
		wCompName			nvarchar(60),
		wChipCode			varchar(10),
		wCurDateTime		datetime2(7),
		wTotRollAmt			NUMERIC(18,4),
		wCurrCode			varchar(3),
		wCashRollS			NUMERIC(18,4),
		wCashRollC			NUMERIC(18,4),
		wIOURoll			NUMERIC(18,4),
		wCIOURoll			NUMERIC(18,4),
		wCashRollMI			NUMERIC(18,4),
		wUpdByCName			nvarchar(60),
		wRecordCount		int
    );
	Select * from @sResult
	return 
	*/
	DECLARE @dFirstRow AS INT,
		@dLastRow AS INT;

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		@dLastRow = @pPageNum * @pPageSize;	
	----------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTranInstant VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eSettleTranInstant';
		SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTranInstant OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	;With cteAllWriteRollTran AS
	(
		Select RowID, wTranNo, wShowType, wChipCode from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType, wChipCode from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	)
	, cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wTranNo, vrt.wShowType, vrt.wChipCode from RollsMary.arch.vwRollTran vrt WITH (nolock) 
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
    WHERE wrt.wTranNo IS NULL
    AND @sUseArchRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wTranNo, ert.wShowType, ert.wChipCode from RollsMary.dbo.eRollTran ert WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
    WHERE ert.wTranNo IS NULL
	)
	, cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType, wChipCode from cteAllWriteRollTran
		UNION ALL
		Select RowID, wTranNo, wShowType, wChipCode from cteAllReadRollTran
	)
	, 
	cteAllRollTranDtl
	AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wSettleInstantTranNo,
		wCageCodeIn, wRolling, wRollDateTime, wCurrCode, wYear, wMonth, wUpdBy
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wSettleInstantTranNo,
		wCageCodeIn, wRolling, wRollDateTime, wCurrCode, wYear, wMonth, wUpdBy
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
    UNION ALL
    Select RowID, wAgentCodeIn, wTranNo, wCompNo, wSettleInstantTranNo,
		wCageCodeIn, wRolling, wRollDateTime, wCurrCode, wYear, wMonth, wUpdBy
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wSettleInstantTranNo,
		wCageCodeIn, wRolling, wRollDateTime, wCurrCode, wYear, wMonth, wUpdBy
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	),
	cteAllRollTranDtlRatio AS (
    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK) 
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
    UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK) 
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	), 
	cteAllSettleTranInstant AS (
    SELECT RowID, wSettleTranNo, wAgentCodeIn, wYearMth, wType FROM RollsMary.dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wAgentCodeIn, wYearMth, wType FROM RollsMary.arch.vwSettleTranInstant AS vsti WITH (nolock) WHERE @sUseArchSettleTranInstant = 'Y'
	),
	cteRollSum as (
		Select 
        	wRollTranDtlRowID = rd.RowID,
            rt.wChipCode,			
			Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio  * -1 ELSE 0 END)) as wCashRollC,
			Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio  * -1 ELSE 0 END)) as wCashRollS,
			Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio  * -1 ELSE 0 END)) as wIOURoll,
			Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio * -1 ELSE 0 END)) as wCIOURoll,
			SUM((CASE WHEN rr.wRollTypeCode IN ('MI') THEN rr.wRollRatio * -1 ELSE 0 END)) AS wCashRollMI
		From 
        	cteAllRollTranDtl rd (NOLOCK)
		inner join 
			cteAllSettleTranInstant inst (nolock) on inst.wSettleTranNo =rd.wSettleInstantTranNo
		inner Join 
        	cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
		inner Join 
        	cteAllRollTran rt (NOLOCK) on rt.wTranNo = rd.wTranNo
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
				inst.wAgentCodeIn=@pAgentCodeIn
			AND 
				inst.wYearMth=@pYear+@pMonth
			AND
				inst.wType ='NORMAL'
		Group by 
			rd.RowID, rt.wChipCode
    )
	,
	cteData
	AS (
	SELECT 
    	a.wAgentCodeIn, 
		a.wAgentCode_Display, 
		wAgentCName = a.wCName, 
		rtd.wCompNo, 
        wCompName = c.wCName, 
		rtd.wCageCodeIn,
		wCageCName = cg.wCName,
		s.wChipCode,
        wCurDateTime = rtd.wRollDateTime,
        wTotRollAmt = rtd.wRolling * -1,
        rtd.wCurrCode, s.wCashRollS, 
		s.wCashRollC, s.wIOURoll, s.wCIOURoll, s.wCashRollMI,       
        wUpdByCName = u.wCName 
	FROM 
    	cteRollSum s
	INNER JOIN
    	cteAllRollTranDtl rtd ON s.wRollTranDtlRowID = rtd.RowID
    LEFT JOIN
    	RollsMary.dbo.mAgent a ON rtd.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCompany c ON rtd.wCompNo = c.wCompNo
	LEFT JOIN
		RollsMary.dbo.mCage cg ON rtd.wCageCodeIn = cg.wCageCodeIn
    LEFT JOIN
    	RollsMary.dbo.mUsr u ON rtd.wUpdBy = u.RowID
	WHERE 
		(@pLocation = '' OR c.wLocation = @pLocation)
	),
	cteCnt
	AS (
		SELECT count(cd.wAgentCodeIn) AS wRecordCount
		FROM cteData cd
		)
	Select * FROM cteData cd, cteCnt cc		
		ORDER BY wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION (RECOMPILE)

	--IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	--	DROP TABLE #sTmpLevelList
END
GO
