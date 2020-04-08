SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[spqGetAgWLShiftDate]
(
	@pCompNo		AS	INT
)
AS
BEGIN

	SET NOCOUNT ON
	declare @taResult table (rCompNo int, rDate datetime, rStartDateTime datetime, rEndDateTime datetime)
	declare @taPlaceShift table (rRowNo int identity(1,1), rCompNo int, rDate datetime, rEndDateTime datetime)

	insert into @taPlaceShift (rCompNo, rDate, rEndDateTime)
	select top 21 wCompNo, wDate, wEndDateTime 
		from ePlaceShift 
		where wCompNo = @pCompNo and wComplete = 1
		order by wDate desc

	 select a.rRowNo, a.rCompNo, a.rDate, b.rEndDateTime as wStartDateTime, a.rEndDateTime as wEndDateTime
		from @taPlaceShift a inner join @taPlaceShift b on a.rRowNo + 1 = b.rRowNo 
		where a.rRowNo <= 20
end


GO
