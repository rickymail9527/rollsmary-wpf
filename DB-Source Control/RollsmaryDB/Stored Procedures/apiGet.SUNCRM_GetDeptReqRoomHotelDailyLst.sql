SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetDeptReqRoomHotelDailyLst]
	@pResponseRID    BIGINT, -- eDeptRespRoom ->RowID , for TotalRoomQty
	@pRoomRID   BIGINT,
    @pStartDate DATE,
    @pEndDate   DATE
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*

	Description:
	************
	apiGet.SUNCRM_GetDeptReqRoomHotelDailyLst
	ref sp: CRM.spq.GetDeptReqRoomHotelDailyLst



	Remarks: 
	********	
	C:\Project\rollsmary\RollsMary\CRM.Booking\Model\DeptRequestRoom\CheckInModel.cs
	房間售價: 
	RoomAmount =  RoomPrice + BreakfastPrice

	加左 TotalRoomQty
	

	

	Example Execution:
	******************
	EXEC  [apiGet].[SUNCRM_GetDeptReqRoomHotelDailyLst] 10000000012700, 10000000010063 , '2021-07-23','2021-07-30'

	*/


DECLARE 
	@sResponseRID BIGINT = @pResponseRID,
	@sRoomRID BIGINT = @pRoomRID,
	@sStartDate DATE = ISNULL(@pStartDate, CONVERT(DATE, dbo.fnUTC8Now())),
    @sEndDate   DATE;

	SET @sEndDate = ISNULL(@pEndDate, @pStartDate);


	/*
	DECLARE @sResult TABLE (
		RequestRID			BIGINT, -- 
		RoomRID				VARCHAR(20),
		RecDate				DATE,
		CurrCode			VARCHAR(6),
		RoomAmount			NUMERIC(22,4),
		TotalRoomQty		INT

	)

	SELECT * from @sResult;
	RETURN;
	--*/


	DECLARE @vDay TABLE ( wRoomRID BIGINT, wDate DATE, PRIMARY KEY(wRoomRID, wDate) );
    -- 把日期範圍轉換成每一天
    IF @sStartDate IS NOT NULL AND @sEndDate IS NOT NULL
    BEGIN
        INSERT INTO @vDay ( wRoomRID, wDate )
        SELECT @sRoomRID, wDate = DATEADD(DAY, number, @sStartDate)
        FROM master.dbo.spt_values WITH(NOLOCK)
        WHERE type = 'P' AND number < DATEDIFF(DAY, @sStartDate, @sEndDate) ;
    END;



	CREATE TABLE #sAllotmentHotelDaily (
		RowID			BIGINT,
		wRoomRid		BIGINT, 
        wDate			DATE,
        wCurrCode		VARCHAR(6),
        wRoomPrice		NUMERIC(18,4),
        wBreakfastPrice NUMERIC(18,4)
	)



	INSERT INTO #sAllotmentHotelDaily
	(
	    RowID,
	    wRoomRid,
	    wDate,
	    wCurrCode,
	    wRoomPrice,
	    wBreakfastPrice
	)
	SELECT
	eahd.RowId AS RowID,
	eahd.wRoomRid,
	eahd.wDate,
	eahd.wCurrCode,
	eahd.wRoomPrice,
	eahd.wBreakfastPrice
	FROM CRM.dbo.eAllotmentHotelDaily eahd WITH(NOLOCK)
    WHERE 
	eahd.wRoomRid = @sRoomRID
    AND eahd.wDate >= @sStartDate
    AND eahd.wDate < @sEndDate
    AND eahd.wStatus = 'A'


	;WITH tHotelRoomDaily AS (
        SELECT RowID = MAX(sahd.RowID)
        FROM #sAllotmentHotelDaily sahd
        GROUP BY sahd.wDate, sahd.wRoomRid
    ),
    tResult AS (
        SELECT  
		ahd.wRoomRid, 
		ahd.wDate,
		ahd.wCurrCode,
		ahd.wRoomPrice,
		ahd.wBreakfastPrice
        FROM tHotelRoomDaily tmp
        INNER JOIN #sAllotmentHotelDaily ahd 
			ON ahd.RowID = tmp.RowID
    ),
	tTotalRoomQty AS (
		SELECT
		(edrr.wBigBedQty + edrr.wTwinBedQty + edrr.wSuiteRoom1Qty + edrr.wSuiteRoom2Qty + edrr.wSuiteRoom3Qty) AS TotalRoomQty
		FROM  CRM.dbo.eDeptRespRoom AS edrr
		WHERE edrr.RowID = @sResponseRID
	),
	cteTmp AS (
		SELECT  
		RoomRID            = d.wRoomRID,
		RecDate            = d.wDate,
		CurrCode           = ISNULL(r.wCurrCode, 'HKD'),
		RoomPrice          = ISNULL(r.wRoomPrice, 0),
		BreakfastPrice     = ISNULL(r.wBreakfastPrice, 0)
		
		FROM @vDay d
		LEFT JOIN tResult r ON r.wRoomRid = d.wRoomRID AND r.wDate = d.wDate
		WHERE d.wRoomRID > 0
	)
	SELECT
	ct.RoomRID,
    ct.RecDate,
    ct.CurrCode,
    (ct.RoomPrice + ct.BreakfastPrice) AS RoomAmount,
	ttrq.TotalRoomQty
	FROM cteTmp ct, tTotalRoomQty ttrq
	ORDER BY ct.RecDate

	IF OBJECT_ID('tempdb..#sAllotmentHotelDaily') IS NOT NULL
		DROP TABLE #sAllotmentHotelDaily

END
GO
