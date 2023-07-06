SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetCompPeriod]
(
	/*		
		exec [spq].[GetCompPeriod] 10, 10, '1000000001', '2017/08/30', 'Y', 'Y'	
		exec [spq].[GetCompPeriod] 0, 18, '1800000001', '2013/08/30 15:40 ', 'N', 'Y'	  -- checking wrong parameter
	*/
	@pCompMainNo int,
    @pCompNo int,
	@pCageCodeIn VARCHAR(14),
    @pInputDate date,
    @pCreateRec varchar(1),
    @pShowRec varchar(1) ='Y'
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
    ----------------------------------------------------------------------------------------------------------------------
    SET @sGenCount = 1;
	SET @sMaxGenCount = 0;
	SET @pInputDate = Convert(Date, @pInputDate);
	SET @pCompMainNo = (CASE WHEN @pCompMainNo = 0 THEN @pCompNo ELSE @pCompMainNo END);
    -- Find Company Period
	Select @sRowID = RowID From mSettlePeriod Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @pInputDate And wEndDate >= @pInputDate
	--
	SET @sMaxGenCount =
			ISNULL((SELECT TOP 1 
					DATEDIFF(MONTH, CAST((wYear +'/'+ wMonth +'/01') AS DATE),
									CAST((CONVERT(nvarchar(4), Year(@pInputDate)) + '/' + Convert(nvarchar(2), Month(@pInputDate)) +'/01') AS DATE))
				FROM mSettlePeriod 
				WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wEndDate < @pInputDate Order by wEndDate DESC
			), 12)

	-- If Not Find, Create the Period Record
    IF (@sRowID is null And @pCreateRec = 'Y')
    BEGIN
STARTGEN:
		-- Find Previous Period First
		Select top 1 @sPrvYear= wYear, @sPrvMonth= wMonth, @sPrvEndDate= wEndDate From mSettlePeriod 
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

			SELECT @sTmpDate, @sYear, @sMonth, @sPrvDateDiff_LastDate, @sPrvEndDate, @sStartDate, @sEndDate
 Select 1 ,@sPrvDateDiff_LastDate, DateAdd(d, 1, DateAdd(m, 1, @sStartDate)), @sStartDate as rStartDate, @sEndDate as rEndDate, @pInputDate as rInputDate
			-- IF input Date more than one Month
			IF (@sEndDate < @pInputDate)
			BEGIN
				SET @sStartDate = DateAdd(d, @sPrvDateDiff_LastDate, Convert(datetime, @sYear+@sMonth+'01'));
				SET @sEndDate = DateAdd(d, @sPrvDateDiff_LastDate, DateAdd(d, -1, DateAdd(m, 1, Convert(datetime, @sYear+@sMonth+'01'))));
 Select 2, @sStartDate, @sEndDate
			END
			SELECT @sTmpDate, @sYear, @sMonth, @sPrvDateDiff_LastDate, @sStartDate, @sEndDate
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
		EXEC spa.GetRowID @pCompMainNo, 'mSettlePeriod', @pReturnRID = @sRID output ;

		-------------- PeriodCodeIn Format   ----------------------------
		-------------- CompNo_YYYYMM_CageCode ----------------------------
		-------------- 10_201702_001 ----------------------------
		SET @sPeriodCodeIn = convert(nvarchar(2), @pCompNo) +'_' +@sYear +@sMonth + '_' + convert(nvarchar(3),(SELECT wCageCode FROM dbo.mCage mc WHERE mc.wCageCodeIn = @pCageCodeIn))
		--Insert into mSettlePeriod (RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate,
		--						   wStartDateTime, wEndDateTime, wUpdBy, wUpdDt)			
			Select @sRID, @pCompNo, @pCageCodeIn, @sPeriodCodeIn, @sYear, @sMonth, '00', @sStartDate, @sEndDate, @sStartDateTime, @sEndDateTime, 0, getdate()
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
	Insert into @sCompPeriodList
		Select wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate From mSettlePeriod 
			Where RowID = @sRowID
    ----------------------------------------------------------------------------------------------------------------------
    IF (@pShowRec = 'Y')
    BEGIN
		Select * from @sCompPeriodList
	END

END



GO
