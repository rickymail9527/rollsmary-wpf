SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompPeriod_Offline]
(
	/*		
		exec [spq].[GetCompPeriod] 10, 10, '1000000001', '2017/08/30', 'Y', 'Y'	
		exec [spq].[GetCompPeriod] 0, 18, '1800000001', '2013/08/30 15:40 ', 'N', 'Y'	  -- checking wrong parameter
	*/
	@pCompMainNo INT,
    @pCompNo INT,
	@pCageCodeIn VARCHAR(14),
    @pInputDate DATE,
    @pCreateRec VARCHAR(1),
    @pShowRec VARCHAR(1) ='Y',
	@pOfflineRIDMappingXML	XML OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCompPeriodList TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wPeriodCodeIn varchar(14),
        wYear varchar(4),
        wMonth varchar(2),
        wPeriod varchar(2),
        wStartDate date, 
        wEndDate date
    );
    ----------------------------------------------------------------------------------------------------------------------
    Declare @sRowID bigint, @sRID bigint, @sPeriodCodeIn varchar(14)
    Declare @sPrvYear varchar(4), @sPrvMonth varchar(2), @sPrvStartDate datetime, @sPrvEndDate datetime
    Declare @sYear varchar(4), @sMonth varchar(2), @sStartDate datetime, @sEndDate datetime, @sStartDateTime datetime, @sEndDateTime datetime
    Declare @sPrvDateDiff_LastDate int, @sTmpDate datetime
    Declare @sSyncQ_Filter nvarchar(100), @sSyncQ_LastUpdDt datetime, @sGenCount int, @sMaxGenCount INT
    DECLARE @sYearMth VARCHAR(6);

	CREATE TABLE #sDataSet_OfflineRIDMapping (
		RowID BIGINT ,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
		wTableName VARCHAR(50) ,
		wOfflineRID BIGINT ,
		wMappingStr VARCHAR(50) ,
		wOnlineRID BIGINT,
		wIsDeleted CHAR(1)
	);
    ----------------------------------------------------------------------------------------------------------------------
    SET @sGenCount = 1;
	SET @sMaxGenCount = 0;
	SET @pInputDate = Convert(Date, @pInputDate);
	SET @pCompMainNo = (CASE WHEN @pCompMainNo = 0 THEN @pCompNo ELSE @pCompMainNo END);

	--Get SettlePeriod
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT * INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

    -- Find Company Period
	SELECT @sRowID = RowID From #sAllSettlePeriod Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @pInputDate And wEndDate >= @pInputDate;

	--
	SET @sMaxGenCount =
					ISNULL((SELECT TOP 1 
							DATEDIFF(MONTH, CAST((wYear +'/'+ wMonth +'/01') AS DATE),
											CAST((CONVERT(nvarchar(4), Year(@pInputDate)) + '/' + Convert(nvarchar(2), Month(@pInputDate)) +'/01') AS DATE))
						FROM #sAllSettlePeriod 
						WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wEndDate < @pInputDate Order by wEndDate DESC
					), 12)

	-- If Not Find, Create the Period Record
    IF (@sRowID is null And @pCreateRec = 'Y')
    BEGIN
STARTGEN:
		-- Find Previous Period First
		SELECT top 1 @sPrvYear= wYear, @sPrvMonth= wMonth, @sPrvEndDate= wEndDate From #sAllSettlePeriod 
				Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wEndDate < @pInputDate Order by wEndDate desc;

		-- Set Current Period
		SET @sYear = Convert(nvarchar(4), Year(@pInputDate));
		SET @sMonth = Right('0' + Convert(nvarchar(2), Month(@pInputDate)),2);
        SET @sYearMth = CONCAT(@sYear, @sMonth);
		IF (@sPrvYear is not null)
		BEGIN		
			SET @sTmpDate = DateAdd(month, 1, Convert(datetime, @sPrvYear + '/' + @sPrvMonth + '/01'));
			SET @sYear = Convert(nvarchar(4), Year(@sTmpDate));
			SET @sMonth = Right('0' + Convert(nvarchar(2), Month(@sTmpDate)),2);
			--------------------------------------------------------------------------------------------
			-- Find Previous Date Diff Valid the Last Date of Month, Next Month will Add this Diff
			-- eg. Month End is 2 day before last day, then the create period is also same as before
			SET @sPrvDateDiff_LastDate = DateDiff(d, DateAdd(d, -1 , DateAdd(m, 1, Convert(datetime, @sPrvYear+@sPrvMonth+'01'))), @sPrvEndDate);
			SET @sStartDate = DateAdd(d, 1, @sPrvEndDate);
			SET @sEndDate = DateAdd(d, @sPrvDateDiff_LastDate, DateAdd(d, -1, DateAdd(m, 1, Convert(datetime, @sYear+@sMonth+'01'))));
-- Select 1 ,@sPrvDateDiff_LastDate, DateAdd(d, 1, DateAdd(m, 1, @sStartDate)), @sStartDate as rStartDate, @sEndDate as rEndDate, @pInputDate as rInputDate
			-- IF input Date more than one Month
			IF (@sEndDate < @pInputDate)
			BEGIN
				SET @sStartDate = DateAdd(d, @sPrvDateDiff_LastDate, Convert(datetime, @sYear+@sMonth+'01'));
				SET @sEndDate = DateAdd(d, @sPrvDateDiff_LastDate, DateAdd(d, -1, DateAdd(m, 1, Convert(datetime, @sYear+@sMonth+'01'))));
-- Select 2, @sStartDate, @sEndDate
			END
			--------------------------------------------------------------------------------------------
		END
		ELSE
		BEGIN
			SET @sStartDate = Convert(datetime, @sYear+@sMonth+'01');
			SET @sEndDate = DateAdd(d, -1, DateAdd(m, 1, @sStartDate));
		END
		SET @sStartDateTime = dateadd(hh, 8, @sStartDate);
		SET @sEndDateTime = dateadd(s, 115199, @sEndDate);
		-- Create New Period	
		EXEC spa.GetRowID_Offline @pCompMainNo, 'mSettlePeriod', @pReturnRID = @sRID output ;

		-------------- PeriodCodeIn Format   ----------------------------
		-------------- CompNo_YYYYMM_CageCode ----------------------------
		-------------- 10_201702_001 ----------------------------
		SET @sPeriodCodeIn = convert(nvarchar(2), @pCompNo) +'_' +@sYear +@sMonth + '_' + convert(nvarchar(3),(SELECT wCageCode FROM RollsMary.dbo.mCage mc WHERE mc.wCageCodeIn = @pCageCodeIn))
		Insert into RollsMary_Offline.dbo.mSettlePeriod (RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate,
								   wStartDateTime, wEndDateTime, wUpdBy, wUpdDt)			
			Select @sRID, @pCompNo, @pCageCodeIn, @sPeriodCodeIn, @sYear, @sMonth, '00', @sStartDate, @sEndDate, @sStartDateTime, @sEndDateTime, 0, getdate()

		--Offline Tran Dtl Row Mapping
		INSERT INTO #sDataSet_OfflineRIDMapping
		(
		    RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
		    wTableName,
		    wOfflineRID,
		    wMappingStr,
		    wOnlineRID,
		    wIsDeleted
		)
		VALUES
		(   0,  -- RowID - bigint
			0 , -- wHeadTranDtlRID - bigint
			0 , -- wTailTranDtlRID - bigint
		    'mSettlePeriod', -- wTableName - varchar(50)
		    @sRID,  -- wOfflineRID - bigint
		    @sPeriodCodeIn, -- wMappingStr - varchar(50)
		    0,  -- wOnlineRID - bigint
		    'Y'  -- wIsDeleted - char(1)
		    );
		--End Offline Tran Dtl Row Mapping

		SET @sRowID = @sRID;
        
		-- Add SyncQ, not in used anymore	
		--Set @sSyncQ_Filter = 'RowID=' + convert(nvarchar(15), @sRID);
		--Set @sSyncQ_LastUpdDt = getdate();
		--exec spaInsertSyncQ @pCompMainNo, 'mSettlePeriod', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
		-- Check the input date is between the period or not, if not create next period
		IF not (@pInputDate between @sStartDate and @sEndDate) And @sGenCount<=@sMaxGenCount begin
			SET @sGenCount += 1;
			GOTO STARTGEN;
		end
        
   --     BEGIN TRY
			--EXEC msdb.dbo.sp_start_job 'GenAgentLevelStaging'
   --     END TRY
   --     BEGIN CATCH
   --     END CATCH
    END 
	   
	INSERT into @sCompPeriodList
			Select wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate From #sAllSettlePeriod 
				Where RowID = @sRowID;
    ----------------------------------------------------------------------------------------------------------------------
    IF (@pShowRec = 'Y')
    BEGIN
		Select * from @sCompPeriodList
	END

	-- Start Offline Tran Dtl Row Mapping Output 20180424
	SET @pOfflineRIDMappingXML = (
		SELECT sdsorm.RowID ,
				sdsorm.wHeadTranDtlRID ,
				sdsorm.wTailTranDtlRID ,
				sdsorm.wTableName ,
				sdsorm.wOfflineRID ,
				sdsorm.wMappingStr ,
				sdsorm.wOnlineRID,
				sdsorm.wIsDeleted
		FROM #sDataSet_OfflineRIDMapping sdsorm
		FOR XML RAW('Record'), ROOT('DataSet')
	);
	-- End Offline Tran Dtl Row Mapping Output 20180424

	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod;

    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
        DROP TABLE #sDataSet_OfflineRIDMapping;
END

GO
