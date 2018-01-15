CREATE PROCEDURE [spq].[GetDeptRoomCalendarSummary]
	@pDept VARCHAR(30),
	@pHotelRid BIGINT,
	@pStartDate DATE,
	@pEndDate DATE
AS
	BEGIN
		SET NOCOUNT ON;	
		--DECLARE @bom DATE = DATEADD(DAY,1-DAY(@pDate),@pDate);
		--DECLARE @eom DATE = DATEADD(DAY, -1, DATEADD(MONTH,1,@bom));
		DECLARE @date DATE = @pStartDate;
		DECLARE @dayInMonth TABLE
		(
			wDate DATE--,
			--wAllotmentQty INT,
			--wRequestCount INT,
			--wCompletedCount INT
		)

		WHILE @date <= @pEndDate
		BEGIN
			INSERT INTO @dayInMonth
			VALUES(@date);

			SET @date = DATEADD(DAY,1,@date);
		END

		DECLARE  @tmp TABLE
		(
			wHotelRid BIGINT,
			wRoomRid BIGINT,
			wRequestCount INT,
			wCompletedCount INT
		)

		DECLARE  @sum TABLE
		(
			wHotelRid BIGINT,
			wRoomRid BIGINT,
			wRequestCount INT,
			wCompletedCount INT
		)

		INSERT INTO  @tmp
		SELECT 
           wHotelRid,
           wRoomRid,
           1 AS wRequestCount,
           wCompletedCount=(SELECT COUNT(1) FROM dbo.eDeptRespRoom p WHERE p.wHotelRid = q.wHotelRid AND p.wRoomRid = q.wRoomRid AND wRepStatus = 'C')
		FROM dbo.eDeptReqRoom q 
		WHERE (CONVERT(DATE,wCrtDt) BETWEEN @pStartDate AND @pEndDate) AND wRespFlag = 'Y'
			GROUP BY wHotelRid,wRoomRid;

		INSERT INTO @tmp
		SELECT 
           p.wHotelRid,
           p.wRoomRid,
           1 AS wRequestCount,
           wCompletedCount=CASE p.wRepStatus WHEN 'C' THEN 1 ELSE 0 END
		FROM dbo.eDeptReqRoom q 
        INNER JOIN (SELECT TOP 1 wHotelRid,wRoomRid,wDeptReqRoomRid,wRepStatus 
                    FROM eDeptRespRoom rr 
				    WHERE wUpdDt = (SELECT MAX(wUpdDt) 
                                    FROM eDeptRespRoom rrr 
                                    WHERE rr.wDeptReqRoomRid = rrr.wDeptReqRoomRid)) p  ON q.RowID = p.wDeptReqRoomRid
		WHERE (CONVERT(DATE,wCrtDt) BETWEEN @pStartDate AND @pEndDate) 
           AND q.wRespFlag = 'N'
	
		INSERT INTO @sum
		SELECT 
        wHotelRid,
        wRoomRid,
        wRequestCount=SUM(wRequestCount),
        wCompletedCount=SUM(wCompletedCount)
		FROM @tmp
		GROUP BY wHotelRid,wRoomRid;

		WITH result AS
		(
			SELECT --dl.wAllotmentQty,
			   ahd.wSunQty,
               ahd.wMonQty,
               ahd.wTueQty,
               ahd.wWedQty,
               ahd.wThuQty,
               ahd.wFriQty,
               ahd.wSatQty, 
               ah.wStartDate,
               ISNULL(ah.wEndDate,CONVERT(DATE,N'2999-1-1')) AS wEndDate,
			   req.wRequestCount,
               req.wCompletedCount 
            FROM dbo.eAllotmentHotel AS ah 
            INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ah.RowID = ahd.wAllotmentHotelRid 
            LEFT JOIN dbo.mAllotmentGroup AS ag on ahd.wAllotmentGroupRid = ag.RowID 
            LEFT JOIN @sum req ON req.wHotelRid = ah.wHotelRid AND req.wRoomRid = ah.wRoomRid 
            LEFT JOIN dbo.mHotel as m on ah.wHotelRid = m.RowID 
            LEFT JOIN dbo.mHotelRoom as r on ah.wRoomRid = r.RowID
			WHERE --ag.wCode = @pDept AND dl.wDate BETWEEN @bom AND @eom AND
				--ah.wStartDate < @pStartDate --AND ah.wStartDate <
				ah.wStatus = 'A' AND ah.wDepartment = @pDept 
                AND (ah.wHotelRid = @pHotelRid OR @pHotelRid IS NULL OR @pHotelRid < = 0)
		)
		SELECT d.wDate,ISNULL(CASE DATEPART(DW,d.wDate) 
			WHEN 1 THEN r.wSunQty
			WHEN 2 THEN r.wMonQty
			WHEN 3 THEN r.wTueQty
			WHEN 4 THEN r.wWedQty
			WHEN 5 THEN r.wThuQty
			WHEN 6 THEN r.wFriQty
			WHEN 7 THEN r.wSatQty
			ELSE r.wSunQty+r.wMonQty+r.wTueQty+r.wWedQty+r.wThuQty+r.wFriQty+r.wSatQty 
			END,0) AS wAllotmentQty,
            ISNULL(r.wRequestCount,0) AS wRequestCount,
            ISNULL(r.wCompletedCount,0) AS wCompletedCount
		FROM @dayInMonth d LEFT JOIN result r ON d.wDate BETWEEN r.wStartDate AND r.wEndDate
	END;

	--select * from mHotel where wname=N'澳門金沙酒店'

	--select * from dbo.eAllotmentHotel AS ah 
 --           INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ah.RowID = ahd.wAllotmentHotelRid  
	--		where wHotelRid = 10000000010620