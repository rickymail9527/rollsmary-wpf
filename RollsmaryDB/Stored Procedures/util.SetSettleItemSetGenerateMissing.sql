SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetSettleItemSetGenerateMissing] (
    -- exec [util].[SetSettleItemSetGenerateMissing]
    @sAgentCodeIn VARCHAR(14) = '',
    @sYearMth	   VARCHAR(6),
    @sShowType	   VARCHAR(3),
    @sIsUpdate	   CHAR(1)	= 'N' -- N: select only; Y: insert record
)
/*

*/
AS
BEGIN
    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

    CREATE TABLE #sTmpRollData (
	   wCompNo	 INT,
	   wCageCodeIn	 VARCHAR(14),
	   wAgentCodeIn VARCHAR(14),
	   wYearMth	 VARCHAR(6),
	   wCurrCode	 VARCHAR(3),
	   wFxRate	 NUMERIC(12, 6),
	   wChipCode	 VARCHAR(10),
	   wPlayType	 VARCHAR(10),
	   wShowType	 VARCHAR(3),
	   wLocationGrp VARCHAR(15)
    );

    CREATE TABLE #sUpdateList (
	   RowID		 BIGINT,
	   wCompNo	 INT,
	   wCageCodeIn	 VARCHAR(14),
	   wAgentCodeIn VARCHAR(14),
	   wYearMth	 VARCHAR(6),
	   wCurrCode	 VARCHAR(3),
	   wFxRate	 NUMERIC(12, 6),
	   wChipCode	 VARCHAR(10),
	   wPlayType	 VARCHAR(10),
	   wShowType	 VARCHAR(3)
    )

    ;WITH cteAllRollTran AS
    (
	   SELECT ert.wCompNo, ert.wCageCodeIn, ert.wAgentCodeIn, ert.wCurrCode, ert.wChipCode, ert.wPlayType, ert.wShowType, ert.wTranNo
	   FROM dbo.eRollTran AS ert
	   WHERE (   @sAgentCodeIn = ''
			   OR ert.wAgentCodeIn = @sAgentCodeIn
		    )
		    AND ert.wShowType = @sShowType
	   UNION ALL
	   SELECT vrt.wCompNo, vrt.wCageCodeIn, vrt.wAgentCodeIn, vrt.wCurrCode, vrt.wChipCode, vrt.wPlayType, vrt.wShowType, vrt.wTranNo
	   FROM arch.vwRollTran AS vrt
	    WHERE @sUseArch = 'Y'
	       AND (   @sAgentCodeIn = ''
			   OR vrt.wAgentCodeIn = @sAgentCodeIn
		    )
		    AND vrt.wShowType = @sShowType
    ),
	    cteAllRollTranDtl AS
    (
	   SELECT ertd.wYear, ertd.wMonth, ertd.wFxRate, ertd.wTranNo, ertd.wSeqNo FROM dbo.eRollTranDtl AS ertd WHERE ertd.wYear + ertd.wMonth = @sYearMth AND ertd.wSeqNo = 1
	   UNION ALL
	   SELECT vrtd.wYear, vrtd.wMonth, vrtd.wFxRate, vrtd.wTranNo, vrtd.wSeqNo FROM arch.vwRollTranDtl AS vrtd  WHERE @sUseArch = 'Y' AND vrtd.wYear + vrtd.wMonth = @sYearMth AND vrtd.wSeqNo = 1
    )
    INSERT INTO #sTmpRollData (   wCompNo,
						    wCageCodeIn,
						    wAgentCodeIn,
						    wYearMth,
						    wCurrCode,
						    wFxRate,
						    wChipCode,
						    wPlayType,
						    wShowType,
						    wLocationGrp
						)
    SELECT
	   ert.wCompNo,
	   ert.wCageCodeIn,
	   ert.wAgentCodeIn,
	   ertd.wYear + ertd.wMonth AS wYearMth,
	   ert.wCurrCode,
	   ertd.wFxRate,
	   ert.wChipCode,
	   ISNULL(ert.wPlayType, ''),
	   ert.wShowType,
	   mc.wLocationGrp
    FROM cteAllRollTran ert
    INNER JOIN cteAllRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
    INNER JOIN dbo.mCompany mc ON mc.wCompNo = ert.wCompNo
    WHERE ertd.wYear + ertd.wMonth = @sYearMth
		AND ertd.wSeqNo = 1
		AND (   @sAgentCodeIn = ''
			   OR ert.wAgentCodeIn = @sAgentCodeIn
		    )
		AND ert.wShowType = @sShowType;


    -- Update Setting
    /*
			--mac01
			ChipCode -- HKD
			CurrCode -- HKD, CNY

			-- kor01
			ChipCode -- HKD
			CurrCode -- HKD

			-- aust01
			ChipCode -- HKD
			CurrCode -- HKD

			-- philip02
			跟RollCombo
		*/

    UPDATE strd
    SET strd.wChipCode = CASE WHEN strd.wLocationGrp IN ('mac01', 'kor01', 'aust01') THEN 'HKD' ELSE strd.wChipCode END
    FROM #sTmpRollData strd
    WHERE strd.wShowType != 'BX';


    UPDATE strd
    SET strd.wCurrCode = CASE WHEN strd.wLocationGrp IN ('kor01', 'aust01') THEN 'HKD' ELSE strd.wCurrCode END
    FROM #sTmpRollData strd;

    -- Update BX to A Chip
    UPDATE strd
    SET
	   strd.wChipCode = mrc.wChipCode,
	   strd.wShowType = ''
    FROM #sTmpRollData strd
    INNER JOIN dbo.mRollCombo mrc ON mrc.wLocationGrp = strd.wLocationGrp
							  AND mrc.wPlayType = strd.wPlayType
							  AND mrc.wCurrCode = strd.wCurrCode
							  AND mrc.wShowType = ''
    WHERE strd.wShowType = 'BX';
	
    WITH cteAllSettleItemSet AS (
	   SELECT
		  wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wChipCode, wPlayType, wType, wExpireYearMth
	   FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT
		  wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wChipCode, wPlayType, wType, wExpireYearMth
	   FROM arch.vwSettleItemSet AS vsis
    ),
    cteCurrSettleItemList AS
    (
	   SELECT DISTINCT
		  esis.wCompNo,
		  esis.wCageCodeIn,
		  esis.wAgentCodeIn,
		  esis.wCurrCode,
		  esis.wChipCode,
		  ISNULL(esis.wPlayType, '') AS wPlayType
	   FROM cteAllSettleItemSet esis
	   WHERE esis.wType = 'I'
		    AND esis.wExpireYearMth = ''
    )
    INSERT INTO #sUpdateList (   RowID,
						   wCompNo,
						   wCageCodeIn,
						   wAgentCodeIn,
						   wYearMth,
						   wCurrCode,
						   wFxRate,
						   wChipCode,
						   wPlayType,
						   wShowType
					    )
    SELECT
	   ROW_NUMBER() OVER (ORDER BY tr.wCompNo),
	   tr.wCompNo,
	   tr.wCageCodeIn,
	   tr.wAgentCodeIn,
	   tr.wYearMth,
	   tr.wCurrCode,
	   tr.wFxRate,
	   tr.wChipCode,
	   tr.wPlayType,
	   tr.wShowType
    FROM #sTmpRollData tr
    LEFT JOIN cteCurrSettleItemList esis ON esis.wCompNo = tr.wCompNo
								    AND esis.wCageCodeIn = tr.wCageCodeIn
								    AND esis.wAgentCodeIn = tr.wAgentCodeIn
								    AND esis.wCurrCode = tr.wCurrCode
								    AND esis.wChipCode = tr.wChipCode
								    AND esis.wPlayType = tr.wPlayType
    WHERE esis.wCompNo IS NULL;


    IF (@sIsUpdate = 'Y')
    BEGIN
	   DECLARE
		  @sLoopStart	 INT = 0,
		  @sLoopCount	 INT = (SELECT COUNT(*)FROM #sUpdateList),
		  @cCompNo	 INT,
		  @cCageCodeIn	 VARCHAR(14),
		  @cAgentCodeIn VARCHAR(14),
		  @cYearMth	 VARCHAR(6),
		  @cCurrCode	 VARCHAR(3),
		  @cFxRate	 NUMERIC(12, 6),
		  @cChipCode	 VARCHAR(10),
		  @cPlayType	 VARCHAR(10),
		  @cShowType	 VARCHAR(3);

	   WHILE (@sLoopStart < @sLoopCount)
	   BEGIN
		  SELECT
			 @cCompNo = wCompNo,
			 @cCageCodeIn = wCageCodeIn,
			 @cAgentCodeIn = wAgentCodeIn,
			 @cYearMth = wYearMth,
			 @cCurrCode = wCurrCode,
			 @cFxRate = wFxRate,
			 @cChipCode = wChipCode,
			 @cPlayType = wPlayType,
			 @cShowType = wShowType
		  FROM #sUpdateList
		  WHERE RowID = @sLoopStart + 1;

		  EXEC spa.SetSettleItemSetGenerate
			 @pCompNo = @cCompNo,
			 @pCageCodeIn = @cCageCodeIn,
			 @pAgentCodeIn = @cAgentCodeIn,
			 @pYearMth = @cYearMth,
			 @pCurrCode = @cCurrCode,
			 @pFxRate = @cFxRate,
			 @pChipCode = @cChipCode,
			 @pPlayType = @cPlayType,
			 @pShowType = @cShowType,
			 @pUpdBy = 0,
			 @pUpdDt = @sNow;

		  SET @sLoopStart = @sLoopStart + 1;
	   END;
    END;
    ELSE
    BEGIN
	   SELECT
		  sul.wCompNo,
		  sul.wCageCodeIn,
		  sul.wAgentCodeIn,
		  sul.wYearMth,
		  sul.wCurrCode,
		  sul.wFxRate,
		  sul.wChipCode,
		  sul.wPlayType,
		  sul.wShowType
	   FROM #sUpdateList sul;
    END;

    IF OBJECT_ID('tempdb..#sTmpRollData') IS NOT NULL
	   DROP TABLE #sTmpRollData;

    IF OBJECT_ID('tempdb..#sUpdateList') IS NOT NULL
	   DROP TABLE #sUpdateList;
END;



GO
