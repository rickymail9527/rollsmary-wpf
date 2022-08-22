SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckIsUpdateShiftDate]
/*
	Description:
	************
	This SP 

	Remarks: 
	********
	
	Example Execution:
	******************
	
	*/
    @pPitTranRID	BIGINT 
AS
BEGIN
    DECLARE 
	@sCurrPitDate DATE,
	@sPitTranPitDate DATE,
	@sIsUpdateShiftDate CHAR(1),
	@sCheckInDT DATETIME2(7),
	@sNow DATETIME2(7) = dbo.fnUTC8Now()
	-- TODO: get Latest PitShift Pitdate

	-- IF @sPitTranPitDate < @sCurrPitDate , 'N' else 'Y' -> check 有冇截更
	-- OR checkinDT is before midnight of next pitdate 'N' else 'Y' 
	-- 拎現更
	SELECT 
		@sCurrPitDate = ps.PitDate,
		@sPitTranPitDate = pt.PitDate,
		@sCheckInDT = pt.CheckInDT
	FROM dbo.PitShift ps 
	INNER JOIN dbo.PitTran pt 
	ON pt.CompNo = ps.CompNo AND pt.CageCodeIn = ps.CageCodeIn
	WHERE 
		ps.CompNo = pt.CompNo
		AND ps.CageCodeIn = pt.CageCodeIn
		AND ps.EndDT = dbo.fnShiftCurrEndDT()
		AND pt.RowID = @pPitTranRID

	-- Main Logic Here
	 -- if shift is cut OR if @sCheckInDT is before midnight of next pitdate -> 'N'
	IF (@sPitTranPitDate < @sCurrPitDate OR CONVERT(date, @sCheckInDT) < DATEADD(DAY, 1, @sCurrPitDate) )
	BEGIN
		SET @sIsUpdateShiftDate = 'N'
	END
	ELSE
	BEGIN
		SET @sIsUpdateShiftDate = 'Y'
	END

	SELECT @sIsUpdateShiftDate AS IsUpdateShiftDate


END
GO
