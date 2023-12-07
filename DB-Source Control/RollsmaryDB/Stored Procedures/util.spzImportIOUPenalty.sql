SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzImportIOUPenalty]
(
	-- exec spzImportIOUPenalty 10, 'Y', '', 0
	@pCompNo int,
	@pPreview varchar(1),
	@pLineGrp nvarchar(10),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sPenaltyList Table
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wYearMth varchar(6),
		wCompNo int,   
		wCageCodeIn varchar(14),    
        wAgentCodeIn varchar(14),
        wPenalty NUMERIC(18,4) default 0
    );   
    ------------------------------------------------------------------------------------------------------------
    Declare @sStartRID bigint, @sRecCount int, @sRID bigint    
	------------------------------------------------------------------------------------------------------------
	Insert into @sPenaltyList	
		Select wYearMth, @pCompNo, (select top 1 wCageCodeIn From mCage Where wCompNo=@pCompNo),
				wAgentCodeIn, wAmount  
			From zIOUPenaltyBFSet b 
			Where wLineGrp=@pLineGrp And (wAgentCodeIn is not null And wAgentCodeIn !='') And wStatus='O'
    ------------------------------------------------------------------------------------------------------------
	-- Get RowID
	IF (@pPreview = 'Y')
	BEGIN
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
				wCompNo, wCageCodeIn, '2012/07/30', '3', GETDATE(), CAST(wCompNo as varchar(2))+ '_201207_00',
				'' as wTranNo, wAgentCodeIn, wPenalty, 0, '', wPenalty, '' as wItemType, '' as wRemark, '' as wActionType,
				null as wLastSettleDate, '1000000000', GETDATE(), '' as wRefNo, 0, null, 0, 0 as wCreditDays, null,
				0 as wBFRemain, 0, null, 0 as wPenaltyDays, 0 as wPenaltyRate, wPenalty, 0 as wRemainAmt,
				0 as wDisable_Permanent, 0 as Disable_Current, 0, 'O'  
			From @sPenaltyList	
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		Select @sRecCount = count(*)+1 from @sPenaltyList;	
		EXEC spaGetRowID @pCompNo, 'eIOUPenalty', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount - 1)
		-----
			--Select * from eIOUPenalty where wPenaltyRID is null
		Insert into eIOUPenalty
			(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
			 wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wActionType, wLastSettleDate, 
			 wUpdBy, wUpdDt, wRefNo, wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
             wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, 
             wPenaltyRID, wStatus)		
			Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
				wCompNo, wCageCodeIn, '2012/07/30', '3', GETDATE(), CAST(wCompNo as varchar(2))+ '_201207_00',
				'' as wTranNo, wAgentCodeIn, wPenalty, 0, '', 0, '' as wItemType, '' as wRemark, '' as wActionType,
				null as wLastSettleDate, '1000000000', GETDATE(), '' as wRefNo, 0, null, 0, 0 as wCreditDays, null,
				0 as wBFRemain, 0, null, 0 as wPenaltyDays, 0 as wPenaltyRate, wPenalty, 0 as wRemainAmt,
				0 as wDisable_Permanent, 0 as Disable_Current, 0, 'O'  
			From @sPenaltyList			
		Update eIOUPenalty set wTranNo=RowID Where wCompNo=@pCompNo And wTranNo='';
	END
END






GO
