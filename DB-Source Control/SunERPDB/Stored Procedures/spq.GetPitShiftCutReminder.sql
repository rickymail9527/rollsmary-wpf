SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitShiftCutReminder]
/*
	Description:
	************
	This SP gets the reminder time for ShiftCut for a particular cage
	攞(該場館的)截更提示時間 
	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetPitShiftCutReminder] 10, '1000000001'

	*/
	@pCompNo			INT,	
	@pCageCodeIn		VARCHAR(14)
AS
BEGIN

DECLARE @sCompNo INT = @pCompNo,
        @sCageCodeIn VARCHAR(14) = @pCageCodeIn

	-- Get CurrPitDate
	DECLARE	
	@sCurEndDate			DATETIME2(7) = dbo.fnShiftCurrEndDT(), -- '2099-12-31 00:00:00.0000000' default endDT for a new PitShift
	@sCurrPitDate			DATE;

	-- get the latest pitdate for front-end validation
	-- stop reminder if the latest pitdate is beyond the local pitdate, then call GetPitShift to update client pitdate
	-- 比其他唔知截左更既 FRONTEND 機 CHECK 番 pitdate
	-- @sCurrPitDate 過左LOCAL pitdate 就要停REMINDER, 同CALL 番GetPitShift
	-- 每一次REMINDER 重響 都要GET 一次呢個API
	SELECT 
	@sCurrPitDate = ps.PitDate
	FROM dbo.PitShift ps
	WHERE 
	ps.EndDT = @sCurEndDate
	AND ps.CompNo = @sCompNo
	AND ps.CageCodeIn = @sCageCodeIn

    -- Main Fetch Starts Here
	SELECT
		CompNo,
        CageCodeIn,
        ReminderTime,
        ReminderInterval,
        CrtTimestamp,
		@sCurrPitDate AS CurrPitDate,
        UpdBy,
        UpdDT 
	FROM dbo.PitShiftCutReminder ptscr
	WHERE 
	ptscr.CompNo = @sCompNo
	AND
	ptscr.CageCodeIn = @sCageCodeIn

END
GO
