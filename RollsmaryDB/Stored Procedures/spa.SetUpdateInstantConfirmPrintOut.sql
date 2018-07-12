SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetUpdateInstantConfirmPrintOut]
(	
	/*			

		--- Confirm for Print out
		exec spa.SetUpdateInstantConfirmPrintOut 10,'06/07/2014', 1, '10_20140607_000578',1000000000
		

	*/
	@pCompNo int,							-- 唔會有 zero
 	@pDate datetime,
	@pShift varchar(1),
	@pSettleTranNo varchar(20),			-- if it has Settlement transaction
	@pUpdBy bigint

	/** 		
		-> 
			
	**/
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	declare @sRtnStatus VARCHAR(100)

	Declare @sDefaultMainCompNo int
	Declare @sProc varchar(50) = 'SetUpdateInstantConfirmPrintOut'
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')


	--for edmx
	/*
	Select 	
		cast(0 as bigint) as RowID,	
		cast(''as varchar(100)) as wRtnStatus,
		cast(''as varchar(20)) as wRtnSettleTran,
		cast('' as nvarchar(1000)) as sRtnMessage
	return 
	*/

	------------------------------------------------------------------------------------------------
	CREATE TABLE #sResult
	(
		RowId						BIGINT,	
		wRtnStatus					VARCHAR(100),
		wRtnSettleTran				VARCHAR(20),
		wRtnMessage					NVARCHAR(1000)
	)


	/***************************************************
	Mode C - Confirm Paid Commision
	****************************************************/
	declare @sLocationGrp nvarchar(15)
	declare @sRowID bigint
	declare @sRtnMessage nvarchar(1000)
	set @sLocationGrp='mac01'
	set @sRtnStatus ='FAIL'
	BEGIN TRY
		 set @sRtnStatus ='FAIL'
    	 Select @sRowID=RowID from dbo.eSettleTranInstant where wSettleTranNo =@pSettleTranNo
		 if isnull(@sRowID,0)>0 
		 begin
			BEGIN transaction 	
			update eSettleTranInstant set	wStatus ='C', 
											wPaidCompNo=@pCompNo, 
											wPaidDate=@pDate, 
											wPaidShift=@pShift, 
											wPaidBy=@pUpdBy, 
											wPaidDt=getdate()
				where wSettleTranNo =@pSettleTranNo 
						and  wStatus = 'O'
			set @sRtnStatus ='OK'
			COMMIT
			insert into #sResult (RowID, wRtnStatus, wRtnSettleTran , wRtnMessage)
			Select	@sRowID as RowID,
				@sRtnStatus as wRtnStatus, 
				@pSettleTranNo as wRtnSettleTran,
				'' as wRtnMessage
		 end
		 else
		 begin
			set @sRtnMessage ='Transaction Not Found'
			insert into #sResult (RowID, wRtnStatus, wRtnSettleTran , wRtnMessage)
			Select	0 as RowID,
				@sRtnStatus as wRtnStatus, 
				@pSettleTranNo as wRtnSettleTran,
				@sRtnMessage as wRtnMessage

		 end
	END TRY
	BEGIN CATCH
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
		IF @xstate = -1 BEGIN
			ROLLBACK;
		END	
		--- Write Error Log
		declare @vLogInfo nvarchar(max)
		declare @sRtnCode int
		SET @sRtnCode = -1
		set @vLogInfo = '<pCompNo:' + fns.ToString(@pCompNo) +'>'+
						'<pDate:' + fns.ToString(@pDate) +'>' +
						'<pShift:' + fns.ToString(@pShift) +'>'+
						'<pTranID:' + fns.ToString(@pSettleTranNo) +'>'+
						'<pUpdBy:' + fns.ToString(@pUpdBy)+'>' +
						'<Err Message:' +@message +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @sRtnCode output
		
		insert into #sResult (RowID, wRtnStatus, wRtnMessage)
		Select	0 as RowID,
				fns.ToString(@error) as wRtnStatus, 
				@pSettleTranNo as wRtnSettleTran
	END CATCH

	Select RowID, wRtnStatus, wRtnMessage 
	from #sResult 
	
	if OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	return 
END
SET ANSI_NULLS ON

GO
