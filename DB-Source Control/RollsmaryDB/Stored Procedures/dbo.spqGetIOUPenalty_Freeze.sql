SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetIOUPenalty_Freeze]
(	
	/*
		exec dbo.spqGetIOUPenalty_Freeze 0, '', '201301', null, null, ''
		exec dbo.spqGetIOUPenalty_Freeze 0, '', '201302', null, null, ''
	*/
	@pCompNo int,
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6),
	@pStartDate Datetime,
	@pEndDate Datetime,
	@pRefNo varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON	
	--Create table #sIOUList_Fin
 --   (
	--	wRowID bigint IDENTITY(1,1) NOT NULL,
	--	wDisPerm varchar(1),
	--	wDisCur varchar(1),    
	--	wAgentCodeIn varchar(14),
	--	wAgentCodeInRoll varchar(18),
	--	wIOURid bigint,
	--	wRtnRid bigint,
	--	wSortId int        
 --   );
    ----------------------------------------------------------------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @CurrDate Datetime
	Declare @sStartDate datetime, @sEndDate datetime
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '');
	SET @CurrDate = convert(DATE, getdate());
    ----------------------------------------------------------------------------------------------------------------------
	-- Get Start Date And End Date 	
	IF (@pStartDate != null and @pEndDate != null) BEGIN
		SET @sStartDate = @pStartDate;
		SET @sEndDate = @pEndDate;
	END
	ELSE IF (@pYearMth != '') BEGIN
		Select @sStartDate = p.wStartDate, @sEndDate = p.wEndDate
			From mSettlePeriod p 
			Where p.wCompNo = @sDefaultMainCompNo And p.wYear + p.wMonth = @pYearMth
    END
	ELSE BEGIN
		RETURN
	END
	----------------------------------------------------------------------------------------------------------------------
	;With TmpFreezeIOU as (
		Select wIOUType, wIOURefNo From eCapitalTranFreezeDtl fd 
		Where fd.wStartDate <= @sEndDate And isnull(fd.wEndDate, @CurrDate)>= @sStartDate 
	)
	Select c.wIOUType, c.wIOURefNo, c.wDate, c.wTranType, c.wAmount from eCapitalTran c
		inner join TmpFreezeIOU fi on fi.wIOUType = c.wIOUType And fi.wIOURefNo = c.wIOURefNo
	Where wType = 'F' Order by c.wIOUType, c.wIOURefNo, c.wDate
				
END





GO
