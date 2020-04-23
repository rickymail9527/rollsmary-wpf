SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranWinLoss_ByReferRID]
/*
	Description:
	************
	- 攞番PitTranRID所有更期的WINLOSS數

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetPitTranWinLoss_ByReferRID] 10000000010028
	EXEC [spq].[GetPitTranWinLoss_ByReferRID] 95000000010020
	EXEC [spq].[GetPitTranWinLoss_ByReferRID] 95000000010015
						

	*/
	@pPitTranRID		BIGINT,
	@pIsNextShiftCheckOut CHAR(1)
AS
BEGIN

DECLARE 	
@sPitTranRID		BIGINT = @pPitTranRID,
@sIsNextShiftCheckOut CHAR(1) = @pIsNextShiftCheckOut

    -- result table
				/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		PitDate				Date,
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4)
	)
	*/

	-- TEMP TABLE added on  28/05/2019
	CREATE TABLE #sNextShiftPitTranRoll(
		RowID				BIGINT,
		PitDate				Date,
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4)
	)

	-- this is a temp table is used to store the UNIONED results from other temp tables for filtering out unwanted pitdates based on @sIsNextShiftCheckOut 
	 CREATE TABLE #sDataLst(
		RowID				BIGINT,
		PitDate				Date,
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4)
	)

	DECLARE 
		@sCurrPitDate			DATE
	-- get current Pitdate for that @sPitTranRID
	SELECT 
		@sCurrPitDate = ps.PitDate
	FROM dbo.PitShift ps 
	INNER JOIN dbo.pittran pt 
	ON pt.CompNo = ps.CompNo AND pt.CageCodeIn = ps.CageCodeIn
	WHERE 
		ps.CompNo = pt.CompNo
		AND ps.CageCodeIn = pt.CageCodeIn
		AND ps.EndDT = dbo.fnShiftCurrEndDT()
		AND pt.RowID = @sPitTranRID


	-- Get lastest PitTranRoll if  @sIsNextShiftCheckOut is 'Y'
	-- IF @sIsNextShiftCheckOut is 'Y'
	   -- select FROM PitTranRoll WHERE PitDate = @currPiteDate + 1
	   -- note that is logic can retrieve next pitdate's PitTranRoll record even if the next PitShift Record doesn't exist
	   IF @sIsNextShiftCheckOut = 'Y'
	   BEGIN
			INSERT INTO #sNextShiftPitTranRoll
			(
			    RowID,
			    PitDate,
			    WinLoss,
			    TableAmt
			)
			SELECT
			ptr.RowID,
			ptr.PitDate,
			ptr.WinLoss,
			ptr.TableAmt
		FROM PitTranRoll ptr
		WHERE
			ptr.PitDate =  DATEADD(DAY, 1, @sCurrPitDate)
			AND
            ptr.PitTranRID = @sPitTranRID
			AND 
			ptr.RecStatus = 'A'

	   END

--用checkin, checkout拎PitDate
	;WITH cteTmpPitDate AS (
	SELECT pt.RowID, pts.PitDate FROM dbo.pittran pt
	INNER JOIN dbo.PitShift pts ON pt.CompNo = pts.CompNo AND pt.CageCodeIn = pts.CageCodeIn
	AND (
			(pt.RecStatus = 'A' AND pt.CheckInDT <= pts.EndDT AND pt.PitDate <= pts.PitDate) -- 個更完結前入場 * 有唔同要留意
			OR (pt.RecStatus = 'T' AND 
				((pt.CheckOutDT >= pts.StartDT AND pt.CheckOutDT <= pts.EndDT) -- 當日離場
				OR (pt.CheckInDT <= pts.StartDT AND pt.CheckOutDT > pts.EndDT AND pt.PitDate <= pts.PitDate) -- 已離場 + 當日在場 * 有唔同要留意
				OR (pt.CheckInDT >= pts.StartDT AND pt.CheckInDT <= pts.EndDT AND pt.PitDate <= pts.PitDate) -- 已離場 + 當日入場 * 有唔同要留意
				OR (pt.CheckOutDT < pts.StartDT AND pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate >= pts.PitDate) -- 已離場 + 跨更離場 * 有唔同要留意
				)
			)
		)
	WHERE pt.RowID = @sPitTranRID
	)
	 --拎TableAmt & WinLoss			
	,cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.RowID,
			ptr.PitDate,
			ptr.WinLoss,
			ptr.TableAmt
		FROM PitTranRoll ptr
		INNER JOIN cteTmpPitDate ctpd ON ctpd.PitDate = ptr.PitDate AND ctpd.RowID = ptr.PitTranRID
	)

	-- UNION LOGIC added on 28/05/2019
	-- temp table insert added on 30/05/2019
	INSERT INTO #sDataLst
	(
	    RowID,
	    PitDate,
	    WinLoss,
	    TableAmt
	)
	SELECT 
		ptr.RowID,
		ptr.PitDate,
		ptr.WinLoss,
		ptr.TableAmt
	FROM cteTmpPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1
	UNION ALL
		SELECT
		snsptr.RowID,
		snsptr.PitDate,
		snsptr.WinLoss,
		snsptr.TableAmt
	FROM #sNextShiftPitTranRoll snsptr -- if @sIsNextShiftCheckOut = 'N', this table should be empty


	-- new filtering logic added on 30/05/2019
	SELECT
	sdl.RowID,
	sdl.PitDate,
	sdl.WinLoss,
	sdl.TableAmt
	FROM #sDataLst sdl
	WHERE 
	(
		@sIsNextShiftCheckOut = 'Y' 
	AND 
		(sdl.PitDate = @sCurrPitDate OR sdl.PitDate = DATEADD(DAY, 1, @sCurrPitDate))
	) OR (
		@sIsNextShiftCheckOut = 'N'  -- SELECT ALL records if @sIsNextShiftCheckOut ='N'
	)
	

	IF OBJECT_ID('tempdb..#sNextShiftPitTranRoll') IS NOT NULL 
		DROP TABLE #sNextShiftPitTranRoll
	IF OBJECT_ID('tempdb..#sDataLst') IS NOT NULL 
		DROP TABLE #sDataLst


END






GO
