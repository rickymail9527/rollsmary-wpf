SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetCompShift]
(
	@pCompMainNo int,
    @pCompNo int,
    @pCageCodeIn varchar(14),
    @pCreateRec varchar(1),    
    @pLineGrp nvarchar(10),					-- LineGrp ('',V,F,Q,I,P)
    @pAutoCreate varchar(1) = 'N'			-- Y/N Auto Add
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCompShiftList TABLE
    (
        wCompNo int,
        wCageCodeIn varchar(14),
        wInputDate datetime,
        wInputShift varchar(1),
        wStartTime datetime,
        wEndTime datetime,
        wLineGrp nvarchar(10)
    );    
    ----------------------------------------------------------------------------------------------------------------------
    Declare @sRID bigint, @sCurDateTime datetime, @sCurDate datetime, @sCurTime nvarchar(4)
    Declare @sCurCompShift nvarchar(10)
    Declare @sSysDate datetime, @sSysShift nvarchar(1), @sSysStartTime datetime, @sSysEndTime datetime, @sSysPeriod nvarchar(9)
    Declare @sPrcRowID bigint,@sPrcDate datetime, @sPrcShift varchar(1), @sPrcStartTime datetime, @sPrcEndTime datetime, @sPrcPeriod nvarchar(9)
    Declare @sUpdEndTime datetime
    Declare @sSyncQ_Filter nvarchar(100), @sSyncQ_LastUpdDt datetime    
    ----------------------------------------------------------------------------------------------------------------------
	-- Using Current Date to Get System Shift
	SET @sCurDateTime = convert(datetime, convert(nvarchar(8), GETDATE(), 112) +' '+convert(nvarchar(8), GETDATE(), 108));
	SET @sCurDate = DATEADD(dd, 0, DATEDIFF(dd, 0, @sCurDateTime));
	SET @sCurTime = replace(convert(nvarchar(8), @sCurDateTime, 108),':','');
	IF (@sCurTime between '080000' And '155959')		
	BEGIN
		-- Shift 1
		SET @sSysDate = @sCurDate;
		SET @sSysShift = '1';
		SET @sSysStartTime = convert(datetime, convert(nvarchar(8), @sCurDate, 112) + '  ' + '08:00:00');			
	END	
	ELSE IF (@sCurTime between '160000' And '235959')		
	BEGIN
		-- Shift 2
		SET @sSysDate = @sCurDate;
		SET @sSysShift = '2';
		SET @sSysStartTime = convert(datetime, convert(nvarchar(8), @sCurDate, 112) + '  ' + '16:00:00');
	END
	ELSE IF (@sCurTime between '000000' And '075959')		
	BEGIN
		-- Shift 3
		SET @sSysDate = DATEADD(dd, -1, @sCurDate);
		SET @sSysShift = '3';
		SET @sSysStartTime = convert(datetime, convert(nvarchar(8), @sCurDate, 112) + '  ' + '00:00:00');	
	END		
	SET @sSysEndTime = dateadd(ss, -1, dateadd(hh, 8, @sSysStartTime))
	SET @sSysPeriod = Convert(nvarchar(8), @sSysDate, 112) + @sSysShift;
--Select '1', @sSysDate, @sSysShift, @sSysStartTime, @sSysEndTime, @sSysPeriod
	----------------------------------------------------------------------------------------------------------------------
	-- Find Previous Date Shift And compare with System Shift	
		--Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcShift= wShift, @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime 
		--	From eCompShift Where wCompNo = @pCompNo And wCageCodeIn = @pCageCodeIn And wLineGrp = @pLineGrp Order by wDate desc, wShift desc
	Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcShift= wShift, @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime 
		From eCompShift Where wCompNo = @pCompNo And wCageCodeIn = @pCageCodeIn Order by wDate desc, wShift desc		
	-- SET the End Time When EndTime is Null
	SET @sPrcEndTime = (CASE WHEN @sPrcEndTime is null THEN 
							convert(datetime, convert(nvarchar(8), (CASE WHEN @sPrcShift = '3' THEN DATEADD(day, 1, @sPrcDate) ELSE @sPrcDate END), 112) + 
							'  ' + (CASE WHEN @sPrcShift = '1' THEN '15:59:59' WHEN @sPrcShift = '2' THEN '23:59:59' WHEN @sPrcShift = '3' THEN '07:59:59' END))
						ELSE @sPrcEndTime END);	
--select 1, @sPrcEndTime
	-- Create New Record If Can't Find or Last Shift Rec greater than 60 min of Current Shift
	IF (@sPrcRowID is null or (@pAutoCreate = 'Y' And isnull(DateDiff(mi, @sPrcEndTime, @sCurDateTime),0) > 120))    
    BEGIN
		-- Create And Update Rec
		IF (@pCreateRec = 'Y')
		BEGIN
			-- Update Last Rec to Complete
			IF (@sPrcRowID is not null  or (@pAutoCreate = 'Y' And isnull(DateDiff(mi, @sPrcEndTime, @sCurDateTime),0) > 120))
			BEGIN
				IF (@sPrcShift = '1') 				
				BEGIN
					-- Shift 1 End at 15:59 - Shift 2 Start at 16:00
					SET @sUpdEndTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '15:59:59');		
					SET @sPrcDate = @sPrcDate;
					SET @sPrcShift = '2';
					SET @sPrcStartTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '16:00:00');					
				END
				ELSE IF (@sPrcShift = '2') 
				BEGIN
					-- Shift 2 End at 23:59 - Shift 3 Start at 00:00 (Next Date)
					SET @sUpdEndTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '23:59:59');
					SET @sPrcDate = @sPrcDate;
					SET @sPrcShift = '3';
					SET @sPrcStartTime = convert(datetime, convert(nvarchar(8), dateadd(d, 1, @sPrcDate), 112) + '  ' + '00:00:00');
				END
				ELSE IF (@sPrcShift = '3') 
				BEGIN
					-- Shift 3 End at 07:59 - Shift 1 Start at 08:00
					SET @sUpdEndTime = convert(datetime, convert(nvarchar(8), dateadd(day, 1, @sPrcDate), 112) + '  ' + '07:59:59');					
					SET @sPrcDate = dateadd(d, 1, @sPrcDate);
					SET @sPrcShift = '1';
					SET @sPrcStartTime = convert(datetime, convert(nvarchar(8), @sPrcDate, 112) + '  ' + '08:00:00');					
				END
				SET @sPrcEndTime = dateadd(ss, -1, dateadd(hh, 8, @sPrcStartTime));
				--				
				Update eCompShift set wComplete=1, wEndDateTime = @sUpdEndTime Where RowID=@sPrcRowID And wComplete = 0;
				-- Add SyncQ, not in used anymore
				--Set @sSyncQ_Filter = 'RowID=' + convert(nvarchar(15), @sPrcRowID);
				--Set @sSyncQ_LastUpdDt = getdate();
				--exec spaInsertSyncQ @pCompMainNo, 'eCompShift', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
--Select 2, @sUpdEndTime, @sPrcDate, @sPrcShift, @sPrcStartTime
			END			
			ELSE
			BEGIN
				SET @sPrcDate = @sSysDate;
				SET @sPrcShift = @sSysShift;
				SET @sPrcStartTime = @sSysStartTime;
				SET @sPrcEndTime = @sSysEndTime;
			END
			SET @sPrcPeriod = Convert(nvarchar(8), @sPrcDate, 112) + @sPrcShift;
			-- Create New Shift Record
			WHILE @sPrcPeriod <= @sSysPeriod
			BEGIN
				EXEC spaGetRowID @pCompMainNo, 'eCompShift', @rtn = @sRID output ;
				Insert into eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)			
					Select @sRID, @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, 
							(CASE WHEN @sPrcPeriod = @sSysPeriod THEN null ELSE @sPrcEndTime END),
							(CASE WHEN @sPrcPeriod = @sSysPeriod THEN 0 ELSE 1 END), 0, getdate(), ''
					--Select @sRID, @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, 
					--		(CASE WHEN @sPrcPeriod = @sSysPeriod THEN null ELSE @sPrcEndTime END),
					--		(CASE WHEN @sPrcPeriod = @sSysPeriod THEN 0 ELSE 1 END), 0, getdate(), @pLineGrp	
				-- Add SyncQ, not in used anymore
				--Set @sSyncQ_Filter = 'RowID=' + convert(nvarchar(15), @sRID);
				--Set @sSyncQ_LastUpdDt = getdate();
				--exec spaInsertSyncQ @pCompMainNo, 'eCompShift', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;			
--Select 3, @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime			
				-- 
				if @sPrcPeriod = @sSysPeriod
				BEGIN
					GOTO EXITCREATE;
				END
				ELSE
				BEGIN
					SET @sPrcDate = (CASE WHEN @sPrcShift = '3' THEN Dateadd(d, 1, @sPrcDate) ELSE @sPrcDate END);
					SET @sPrcShift = (CASE WHEN @sPrcShift = '3' THEN '1' ELSE CAST((CAST(@sPrcShift as int) + 1) as nvarchar(1)) END);
					SET @sPrcStartTime = dateadd(ss, 1, @sPrcEndTime);
					SET @sPrcEndTime = dateadd(ss, -1, dateadd(hh, 8, @sPrcStartTime));
					SET @sPrcPeriod = Convert(nvarchar(8), @sPrcDate, 112) + @sPrcShift;
					if (@sPrcPeriod = @sSysPeriod) SET @sPrcEndTime =null;
 --Select 4, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime, @sPrcPeriod								
				END
			END			
EXITCREATE:	
			-- Create New Period if Need
			exec spqGetCompPeriod @pCompMainNo, @pCompNo, @sPrcDate, 'Y', 'N'
		END
		ELSE
		BEGIN
			SET @sPrcDate = @sSysDate;
			SET @sPrcShift = @sSysShift;
			SET @sPrcStartTime = @sSysStartTime;
			SET @sPrcEndTime = @sSysEndTime;	
		END
    END    
	-- 
	Insert into @sCompShiftList
			(wCompNo, wCageCodeIn, wInputDate, wInputShift, wStartTime, wEndTime, wLineGrp)
		Select @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime, ''
		--Select @pCompNo, @pCageCodeIn, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime, @pLineGrp
    ----------------------------------------------------------------------------------------------------------------------
    Select * from @sCompShiftList

END




GO
