SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzImportBFTran]
(
	-- exec spzImportBFTran 16, '201207', 'Y', 'V', 0
	@pCompNo int,
	@pYearMth varchar(6),
	@pPreview varchar(1),
	@pLineGrp nvarchar(10),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON;		
	DECLARE @sBFTran TABLE
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wPeriodCodeIn] [varchar](14) NULL,
		[wDate] [datetime] NULL,
		[wShift] [varchar](1) NULL,
		[wCurDateTime] [datetime] NULL,
		[wTranNo] [varchar](14) NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wFrAgentCodeIn] [varchar](14) NULL,
		[wCurrCode] [varchar](3) NULL,
		[wFxRate] NUMERIC(12,6) NULL,
		[wInAmt] NUMERIC(18,4) NULL,
		[wOutAmt] NUMERIC(18,4) NULL,
		[wExpirePeriod] [varchar](14) NULL,
		[wActionType] [varchar](10) NULL,
		[wItemGrp] [varchar](15) NULL,
		[wRemark] [nvarchar](150) NULL,
		[wTotSetAmt] NUMERIC(18,4) NULL,
		[wLastSettleDate] [datetime] NULL,
		[wStatus] [varchar](2) NULL,
		wSettleTranNo [varchar](14) NULL,
		wPeriodCodeIn_Process [varchar](6) NULL,
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime] NULL
    );	
    ------------------------------------------------------------------------------------------------------------
    Declare @sStartRID bigint, @sRecCount int, @sRID bigint, @sCageCodeIn varchar(14)
    Declare @sCurYearMthCodeIn varchar(14), @sNextYearMthCodeIn varchar(14), @sCreateDate datetime
    SET @sCageCodeIn = CAST(@pCompNo as varchar(2))+ '00000001';
    SET @sCurYearMthCodeIn = '_' + @pYearMth + '_00';
    SET @sNextYearMthCodeIn = '_' + CONVERT(varchar(6), DATEAdd(m, 1, 
						Convert(datetime, Left(@pYearMth,4) + Right(@pYearMth,2) + '01')),112) + '_00';
	SET @sCreateDate = '07/30/2012';
    ------------------------------------------------------------------------------------------------------------
    Insert into @sBFTran (RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
			wFrAgentCodeIn, wCurrCode,wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
			wTotSetAmt, wLastSettleDate, wStatus, wSettleTranNo, wPeriodCodeIn_Process, wUpdBy, wUpdDt)
	Select 0, @pCompNo, @sCageCodeIn, CAST(@pCompNo as varchar(2)) + @sCurYearMthCodeIn, @sCreateDate, '3', GETDATE(), 
			'', wAgentCodeIn, '', 'HKD',1, wTotal*-1, 0, '', '', wItemGrp, wRemark, 0, null, 'O', '', 
			CAST(@pCompNo as varchar(2)) + @sNextYearMthCodeIn, '1000000001', GETDATE()
		From zImportBFTran Where wItemGrp ='BFEXP' And wPeriodDesc=@pYearMth And wLineGrp = @pLineGrp
	Union all
	Select 0, 16, '1600000001', '16' + @sCurYearMthCodeIn, @sCreateDate, '3', GETDATE(), '', wAgentCodeIn, 
		'', 'HKD',1, wMGM, 0, '201208', '', wItemGrp, wRemark, 0, null, 'O', '', 
		'16' + @sNextYearMthCodeIn, '1000000001', GETDATE()
		From zImportBFTran Where wItemGrp ='DRINK' And wPeriodDesc=@pYearMth And wMGM >0 And wLineGrp = @pLineGrp
	Union all
	Select 0, 60, '6000000001', '60' + @sCurYearMthCodeIn, '06/29/2012', '3', GETDATE(), '', wAgentCodeIn, 
		'', 'HKD',1, wWynn1, 0, '201212', '', wItemGrp, wRemark, 0, null, 'O', '', 
		'60' + @sNextYearMthCodeIn, '1000000001', GETDATE()
		From zImportBFTran Where wItemGrp ='DRINK' And wPeriodDesc=@pYearMth And wWynn1 >0 And wLineGrp = @pLineGrp
CREATEREC:
	------------------------------------------------------------------------------------------------------------
	-- Get RowID
	IF (@pPreview = 'Y')
	BEGIN
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wItemGrp, wPeriodCodeIn)), 
			wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
			wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,  
			wTotSetAmt, wLastSettleDate, wStatus, wSettleTranNo, wPeriodCodeIn_Process, wUpdBy, wUpdDt
			From @sBFTran
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		Select @sRecCount = count(*)+1 from @sBFTran;	
		EXEC spaGetRowID @pCompNo, 'eBFTran', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)
		-- Insert Record	
		Insert into eBFTran
			(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
				wTotSetAmt, wLastSettleDate, wStatus, wUpdBy, wUpdDt, wSettleTranNo, wPeriodCodeIn_Process)
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wItemGrp, wPeriodCodeIn)), 
				wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,  
				wTotSetAmt, wLastSettleDate, wStatus, wUpdBy, wUpdDt, wSettleTranNo, wPeriodCodeIn_Process
			From @sBFTran
		Update eBFTran set wTranNo=RowID Where wCompNo=@pCompNo And wTranNo='';
	END
END






GO
