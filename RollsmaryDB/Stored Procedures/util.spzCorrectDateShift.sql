SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCorrectDateShift]
(
	-- exec spzCorrectDateShift 25, '08/24/2012', '3', '', 'Y'
	@pCompNo int,
	@pDate datetime,
	@pShift varchar(1),
	@pLineGrp nvarchar(10),
	@pPreview varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON 
	Declare @sStartTime datetime, @sEndTime datetime
	------------------------------------------------------------------------		
	select @sStartTime = wStartDateTime, @sEndTime = wEndDateTime From eCompShift 
		Where wCompNo = @pCompNo And wDate = @pDate And wShift=@pShift And wLineGrp =@pLineGrp
	IF (@sEndTime is null)
	BEGIN
		SET @sEndTime = GETDATE();
	END
	IF (@pPreview = 'Y')
	BEGIN
		select RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt from eCompShift where wCompNo = @pCompNo And wDate = @pDate And wShift=@pShift And wLineGrp =@pLineGrp
		----
		Select 'RollTran' as wTableType, wInDateTime as wCurDateTime, wDate, wShift from eRollTran Where wCompNo = @pCompNo And
			wInDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		union all
		Select 'eRollTranDtl', wRollDateTime, wDate, wShift from eRollTranDtl Where wCompNo = @pCompNo And
			wRollDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		union all
		select 'eIOUTran', wCurDateTime, wDate, wShift from eIOUTran Where wCompNo = @pCompNo  And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		union all
		Select 'eChipTran', wCurDateTime, wDate, wShift from eChipTran Where wCompNo = @pCompNo  And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		union all
		Select 'eCounterTran', wCurDateTime, wDate, wShift from eCounterTran Where wCompNo = @pCompNo And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		Order by wTableType, wCurDateTime
		--union all
		--Select 'eBFTran', COUNT(*) from eBFTran Where wCompNo = @pCompNo And wDate = @pWrongDate And wShift=@pWrongShift
		--union all
		--Select 'eCounterBal', COUNT(*) from eCounterBal Where wCompNo = @pCompNo And wDate = @pWrongDate And wShift=@pWrongShift
		--union all
		--Select 'eSMS', COUNT(*) from eSMS Where wCompNo = @pCompNo And wDate = @pWrongDate And wShift=@pWrongShift		
	END
	ELSE
	BEGIN
		Declare @sTest int
		--Delete from eCompShift where wCompNo = @pCompNo And wDate = @pWrongDate And wShift=@pWrongShift And wLineGrp =@pLineGrp
		--Update e Set wEndDateTime=null, wComplete =0
		--	from eCompShift e where wCompNo = @pCompNo And wDate = @pRightDate And wShift=@pRightShift And wLineGrp =@pLineGrp
		Update e set wDate=@pDate, wShift=@pShift
			from eRollTran e Where wCompNo = @pCompNo And
			wInDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		Update e set wDate=@pDate, wShift=@pShift
			from eRollTranDtl e Where wCompNo = @pCompNo And
			wRollDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		Update e set wDate=@pDate, wShift=@pShift
			from eIOUTran e Where wCompNo = @pCompNo  And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		Update e set wDate=@pDate, wShift=@pShift
			from eChipTran e Where wCompNo = @pCompNo  And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
		Update e set wDate=@pDate, wShift=@pShift
			from eCounterTran e Where wCompNo = @pCompNo And
			wCurDateTime between @sStartTime And @sEndTime And (wDate <> @pDate Or wShift<> @pShift)
	END
END




GO
