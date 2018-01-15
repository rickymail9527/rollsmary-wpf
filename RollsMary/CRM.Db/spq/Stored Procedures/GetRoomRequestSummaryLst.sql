CREATE PROCEDURE [spq].[GetRoomRequestSummaryLst]
(
      @pDeptCode VARCHAR(20),
	  @pHotelRid BIGINT,
	  @pDate date,
	  @pPageSize INT ,
      @pPageNum INT
)
AS
BEGIN  
	SET NOCOUNT ON;	
	--DECLARE @dHotelRid BIGINT,@dRoomRId BIGINT,@dRequestNo VARCHAR(30);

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

	DECLARE  @result TABLE
	(
		wAllotmentQty INT,
		wRequestCount INT,
		wCompletedCount INT,
		wHotelRid BIGINT,
		wRoomRid BIGINT,
		wHotelName NVARCHAR(100),
		wRoomName NVARCHAR(100),
		wRecordCount INT
	)

	DECLARE  @hotel TABLE
	(
		wHotelRid BIGINT,
		wHotelName NVARCHAR(100),
		wRecordCount INT
	)

	INSERT INTO  @tmp
	SELECT 
       wHotelRid,
       wRoomRid,
       1 AS wRequestCount,
       wCompletedCount=(SELECT COUNT(1) FROM dbo.eDeptRespRoom p WHERE p.wHotelRid = q.wHotelRid AND p.wRoomRid = q.wRoomRid AND wRepStatus = 'C')
	FROM dbo.eDeptReqRoom q
	WHERE (CONVERT(DATE,q.wCrtDt) = @pDate OR @pDate IS NULL) 
        AND wRespFlag = 'Y'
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
	WHERE (CONVERT(DATE,q.wCrtDt) = @pDate OR @pDate IS NULL) 
    AND q.wRespFlag = 'N'
	
	INSERT INTO @sum
	SELECT 
       wHotelRid,
       wRoomRid,
       wRequestCount=SUM(wRequestCount),
       wCompletedCount=SUM(wCompletedCount)
	FROM @tmp
	GROUP BY wHotelRid,wRoomRid;


	with hotel AS
	(
		SELECT RowID AS wHotelRid,wName AS wHotelName 
		FROM mHotel h
		WHERE (h.RowID = @pHotelRid OR @pHotelRid IS NULL OR @pHotelRid=-1) 
	),
	hCount AS (
		SELECT wRecordCount = COUNT(*) FROM hotel
		)
		INSERT INTO @hotel
		SELECT  r.wHotelRid,r.wHotelName ,wRecordCount
		FROM    hotel r ,
				hCount
		ORDER BY wHotelRid DESC
				OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
			OPTION  ( RECOMPILE );

	with tResult AS
	(
		SELECT CASE DATEPART(DW,@pDate) 
			WHEN 1 THEN SUM(ISNULL(ahd.wSunQty,0))
			WHEN 2 THEN SUM(ISNULL(ahd.wMonQty,0))
			WHEN 3 THEN SUM(ISNULL(ahd.wTueQty,0))
			WHEN 4 THEN SUM(ISNULL(ahd.wWedQty,0))
			WHEN 5 THEN SUM(ISNULL(ahd.wThuQty,0))
			WHEN 6 THEN SUM(ISNULL(ahd.wFriQty,0))
			WHEN 7 THEN SUM(ISNULL(ahd.wSatQty,0))
			ELSE SUM(ISNULL(ahd.wSunQty,0)+ISNULL(ahd.wMonQty,0)+ISNULL(ahd.wTueQty,0)+ISNULL(ahd.wWedQty,0)+ISNULL(ahd.wThuQty,0)+ISNULL(ahd.wFriQty,0)+ISNULL(ahd.wSatQty,0))
			END AS wAllotmentQty,
		MAX(ISNULL(req.wRequestCount,0)) AS wRequestCount,
        MAX(ISNULL(req.wCompletedCount,0)) AS wCompletedCount,
        m.wHotelRid,
        ah.wRoomRid,
        m.wHotelName,
        r.wName AS wRoomName,
		MAX(m.wRecordCount) AS wRecordCount
		FROM 
		@hotel AS m LEFT JOIN
		dbo.eAllotmentHotel AS ah ON ah.wHotelRid = m.wHotelRid 
        INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ah.RowID = ahd.wAllotmentHotelRid 
        LEFT JOIN @sum req ON req.wHotelRid = ah.wHotelRid AND req.wRoomRid = ah.wRoomRid 
		LEFT JOIN dbo.mHotelRoom as r on ah.wRoomRid = r.RowID
		WHERE ah.wDepartment = @pDeptCode 
            AND (ah.wHotelRid = @pHotelRid OR @pHotelRid IS NULL OR @pHotelRid=-1) 
            AND ah.wStatus = 'A' AND (@pDate IS NULL OR @pDate BETWEEN ah.wStartDate AND ISNULL(ah.wEndDate,CONVERT(DATE,N'2999-1-1')))
		GROUP BY m.wHotelRid,ah.wRoomRid,m.wHotelName,r.wName
	)
	INSERT INTO @result
	SELECT 
       wAllotmentQty,
       wRequestCount,
       wCompletedCount,
       wHotelRid,
       wRoomRid,
       wHotelName,
       wRoomName,
	   wRequestCount
	FROM tResult

	IF(@pHotelRid IS NULL OR @pHotelRid=-1)
	BEGIN
		INSERT 
        INTO @result(
                wAllotmentQty,
                wRequestCount,
                wCompletedCount,
                wHotelRid,
                wRoomRid,
                wHotelName,
                wRoomName
              )
		SELECT 
           SUM(wAllotmentQty), 
           SUM(wRequestCount),
           SUM(wCompletedCount),
           -1,
           -1,
           N'全部酒店',
           N''
		FROM @result 
	END;

	SELECT * FROM @result ORDER BY wHotelRid

	--with tCount
	--	AS (SELECT wRecordCount = COUNT(*)
	--		FROM @result
	--	   )
 --   SELECT  r.* ,
 --           wRecordCount
 --   FROM    @result r ,
 --           tCount
 --   ORDER BY wHotelRid DESC
 --           OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	--FETCH NEXT @pPageSize ROWS ONLY
	--	OPTION  ( RECOMPILE );
END;