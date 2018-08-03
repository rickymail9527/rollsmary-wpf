SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaSwitchCompShift]
(
	-- exec spaSwitchCompShift 10, 10, '1000000001', ''
	@pCompMainNo int,
    @pCompNo int,
    @pCageCodeIn varchar(14),
    @pLineGrp nvarchar(10)					-- LineGrp ('',V,F,Q,I,P)
)
AS
BEGIN
	SET NOCOUNT ON;	
    
    ----------------------------------------------------------------------------------------------------------------------
    Declare @sRID bigint, @sPrcSwitchDate datetime, @sPrcSwicthShift nvarchar(1)
    Declare @sPrcRowID bigint,@sPrcDate datetime, @sPrcShift varchar(1), @sPrcStartTime datetime, @sPrcEndTime datetime, @sPrcPeriod nvarchar(9)
    Declare @sUpdEndTime datetime, @sNewStartTime datetime, @sPeriodStartRid bigint, @sPeriodEndRid bigint
    Declare @sPeriodCodeIn varchar(14)   
	Declare @sSwitchShiftCheck varchar(1)
	SET @sSwitchShiftCheck = (Select wValue from mSysTable Where wItemCode = 'IS_ENABLE_SWITCHSHIFT_CHECK')
	----------------------------------------------------------------------------------------------------------------------
	DECLARE @sYearMth varchar(6)
	DECLARE @sCurrCode varchar(3)
	DECLARE @sToCurrCode varchar(3)
	DECLARE @count int
	DECLARE @rowId bigint

	DECLARE @CurrperiodCombo TABLE (
	wCurrCode varchar(3),
	wToCurrCode varchar(3)
	)
	DECLARE @YearMthMissingCombo TABLE (
	wCurrCode varchar(3),
	wToCurrCode varchar(3)
	)
	DECLARE @DateMissingCombo TABLE (
	wCurrCode varchar(3),
	wToCurrCode varchar(3)
	)
	
	INSERT INTO @CurrperiodCombo ( wCurrCode, wToCurrCode)
	SELECT mcp.wCurrCode, mcp.wToCurrCode
		FROM dbo.mCurrencyPeriod mcp
		GROUP BY mcp.wCurrCode,
			mcp.wToCurrCode 
    ----------------------------------------------------------------------------------------------------------------------
	-- Find Previous Date Shift And compare with System Shift	
		--Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcSwitchDate = wDate, @sPrcShift= wShift, @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime 
		--	From eCompShift Where wCompNo = @pCompNo And wLineGrp = @pLineGrp 
		--	Order by wDate desc, wShift desc
	Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcSwitchDate = wDate, @sPrcShift= wShift, @sPrcSwicthShift= wShift, 
				 @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime
		From eCompShift Where wCompNo = @pCompNo
		Order by wDate desc, wShift desc			
	-- Create New Record (Last Cut Shift Time must greater than Current DateTime 60 min)
    IF (@sPrcRowID is not null And (@sSwitchShiftCheck = 'N' Or (@sSwitchShiftCheck ='Y' And DateDiff(minute, @sPrcStartTime, GETDATE()) > 60)))
    BEGIN
		SET @sUpdEndTime = convert(datetime, convert(varchar(8), GETDATE(), 112) +' '+convert(nvarchar(8), GETDATE(), 108));
		SET @sNewStartTime = dateadd(ss, 1, @sUpdEndTime);
--Select 1, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime		
		IF (@sPrcShift = '1') 
		BEGIN
			SET @sPrcDate = @sPrcDate;
			SET @sPrcShift = '2';
			SET @sPrcStartTime = @sNewStartTime;		
			SET @sPrcEndTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '23:59:59');	
		END
		ELSE IF (@sPrcShift = '2') 
		BEGIN
			SET @sPrcDate = @sPrcDate;
			SET @sPrcShift = '3';
			SET @sPrcStartTime = @sNewStartTime;
			SET @sPrcEndTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '07:59:59');
		END
		ELSE IF (@sPrcShift = '3') 
		BEGIN					
			SET @sPrcDate = dateadd(d, 1, @sPrcDate);
			SET @sPrcShift = '1';
			SET @sPrcStartTime = @sNewStartTime;
			SET @sPrcEndTime = convert(datetime, convert(nvarchar(8), dateadd(d, 1, @sPrcDate), 112) + '  ' + '15:59:59');					
		END
		------------------------------------------------------------------------------------------
		Update eCompShift set wComplete=1, wEndDateTime = @sUpdEndTime Where RowID=@sPrcRowID And wComplete = 0;	

		------------------------------------------------------------------------------------------
		-- Create NewRecord
		EXEC spaGetRowID @pCompMainNo, 'eCompShift', @rtn = @sRID output ;
		Insert into eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)			
			Select @sRID, @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, null, 0, 0, getdate(), ''

		------------------------------------------------------------------------------------------
		-- Create New Period if Need
		exec spqGetCompPeriod @pCompMainNo, @pCompNo, @sPrcDate, 'Y', 'N'
		------------------------------------------------------------------------------------------
		-- Update Period wStartDateTime, wEndDateTime
		IF @sPrcShift = 1
		BEGIN
			Select top 1 @sPeriodStartRid=RowID From mSettlePeriod Where wPeriod = '00' And wCompNo = @pCompNo 
				And wStartDate = @sPrcDate;
			IF @sPeriodStartRid is not null And @sPeriodStartRid != 0
			BEGIN
				Update mSettlePeriod Set wStartDateTime = @sPrcStartTime Where RowID = @sPeriodStartRid;
			END
		END
		--
		IF @sPrcSwicthShift = 3
		BEGIN
			Select top 1 @sPeriodEndRid=RowID From mSettlePeriod Where wPeriod = '00' And wCompNo = @pCompNo 
				And wEndDate = @sPrcSwitchDate;
			IF @sPeriodEndRid is not null And @sPeriodEndRid !=0
			BEGIN
				Update mSettlePeriod Set wEndDateTime = @sUpdEndTime Where RowID = @sPeriodEndRid;
			END
		END
		------------------------------------------------------------------------------------------	
		-- Check YearMth mCurrencyPeriod and auto gen 
		Select 
    		@sYearMth = wYear + wMonth
	    From 
	    	mSettlePeriod 
		Where 
	    	wCompNo=@pCompNo And @sPrcDate Between wStartDate And wEndDate

		;WITH cteCurrYearMthCombo
		AS (
			SELECT *
			FROM dbo.mCurrencyPeriod mcp
			WHERE mcp.wYearMth = @sYearMth
				AND wType = 'MONTH'
			),
		cteMissingCombo
		AS (
			SELECT ccc.wCurrCode,
				ccc.wToCurrCode
			FROM @CurrperiodCombo AS ccc
			LEFT JOIN cteCurrYearMthCombo AS ccymc
				ON ccc.wCurrCode = ccymc.wCurrCode
					AND ccc.wToCurrCode = ccymc.wToCurrCode
			WHERE ccymc.RowID IS NULL
			)
		INSERT INTO @YearMthMissingCombo (wCurrCode, wToCurrCode)
		SELECT wCurrCode, wToCurrCode
		FROM cteMissingCombo
		
		DECLARE @merge_cursor CURSOR

		SELECT @count = count(*) FROM @YearMthMissingCombo

		IF (@count > 0)
		BEGIN 
			SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT mc.wCurrCode, mc.wToCurrCode FROM @YearMthMissingCombo mc
			
			OPEN @merge_cursor
			
			FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
			    EXEC spaGetRowID 10, 'mCurrencyPeriod', 1, @rowId OUTPUT
				
				INSERT INTO dbo.mCurrencyPeriod
				(
				    RowID,
				    wCompNo,
				    wCageCodeIn,
				    wCurrCode,
				    wPeriodCodeIn,
				    wFxRate,
				    wFxRateDivide,
				    wToCurrCode,
				    wYearMth,
				    wUpdBy,
				    wUpdDt,
					wDate,
					wType
				)
				SELECT TOP 1 @rowId,
				    wCompNo,
				    wCageCodeIn,
				    wCurrCode,
				    wPeriodCodeIn,
				    wFxRate,
				    wFxRateDivide,
				    wToCurrCode,
				    @sYearMth,
				    0,
				    GETDATE(),
					null,
					'MONTH'
				FROM dbo.mCurrencyPeriod mcp
				WHERE mcp.wCurrCode = @sCurrCode AND mcp.wToCurrCode = @sToCurrCode AND mcp.wYearMth < @sYearMth AND wType = 'MONTH'
				ORDER BY mcp.wYearMth DESC

				FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
			END
			
			CLOSE @merge_cursor 
			DEALLOCATE @merge_cursor 
		END 
		------------------------------------------------------------------------------------------	
		-- Check Date mCurrencyPeriod and auto gen 
		;WITH cteCurrDateCombo
		AS (
			SELECT *
			FROM dbo.mCurrencyPeriod mcp
			WHERE mcp.wDate = @sPrcDate
				AND wType = 'DATE'
			),
		cteMissingCombo
		AS (
			SELECT ccc.wCurrCode,
				ccc.wToCurrCode
			FROM @CurrperiodCombo AS ccc
			LEFT JOIN cteCurrDateCombo AS ccymc
				ON ccc.wCurrCode = ccymc.wCurrCode
					AND ccc.wToCurrCode = ccymc.wToCurrCode
			WHERE ccymc.RowID IS NULL
			)
		INSERT INTO @DateMissingCombo (wCurrCode, wToCurrCode)
		SELECT wCurrCode, wToCurrCode
		FROM cteMissingCombo
		
		SELECT @count = count(*) FROM @DateMissingCombo

		IF (@count > 0)
		BEGIN 
			SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT mc.wCurrCode, mc.wToCurrCode FROM @DateMissingCombo mc
			
			OPEN @merge_cursor
			
			FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
			
			WHILE @@FETCH_STATUS = 0
			BEGIN
			    EXEC spaGetRowID 10, 'mCurrencyPeriod', 1, @rowId OUTPUT
				
				INSERT INTO dbo.mCurrencyPeriod
				(
				    RowID,
				    wCompNo,
				    wCageCodeIn,
				    wCurrCode,
				    wPeriodCodeIn,
				    wFxRate,
				    wFxRateDivide,
				    wToCurrCode,
				    wYearMth,
				    wUpdBy,
				    wUpdDt,
					wDate,
					wType
				)
				SELECT TOP 1 @rowId,
				    wCompNo,
				    wCageCodeIn,
				    wCurrCode,
				    wPeriodCodeIn,
				    wFxRate,
				    wFxRateDivide,
				    wToCurrCode,
				    NULL,
				    0,
				    GETDATE(),
					@sPrcDate,
					'DATE'
				FROM dbo.mCurrencyPeriod mcp
				WHERE mcp.wCurrCode = @sCurrCode AND mcp.wToCurrCode = @sToCurrCode AND mcp.wDate < @sPrcDate AND wType = 'DATE'
				ORDER BY mcp.wDate DESC

				FETCH NEXT FROM @merge_cursor INTO @sCurrCode, @sToCurrCode
			END
			
			CLOSE @merge_cursor 
			DEALLOCATE @merge_cursor 
		END 
    END
	--
	Select 
    	@sPeriodCodeIn= wPeriodCodeIn 
    From 
    	mSettlePeriod 
	Where 
    	wCompNo=@pCompNo And @sPrcDate Between wStartDate And wEndDate

	Select 
    	RowID = @sRID, wCompNo = @pCompNo, wCageCodeIn = @pCageCodeIn, 
        wInputDate = @sPrcDate, wInputShift = @sPrcShift, wStartTime = @sPrcStartTime, 
        wEndTime = @sPrcEndTime, wPeriodCodeIn = @sPeriodCodeIn, wLineGrp = ''

END
GO
