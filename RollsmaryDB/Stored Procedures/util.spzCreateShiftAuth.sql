SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateShiftAuth]
(	
	/*
		exec util.spzCreateShiftAuth 10, 95, 'authA', '03/25/2015', '03/24/2016', 'N'
		exec util.spzCreateShiftAuth 10, 10, 'authC', '03/25/2015', '03/24/2016', 'N'
		exec util.spzCreateShiftAuth 10, 10, 'authP', '03/25/2015', '03/24/2016', 'N'
	*/
	@pCompMainNo int,
	@pAuthCompNo int,
	@pUserId varchar(15),
	@pStartDate date,
	@pEndDate date,
	@pIsUpdate varchar(1)  -- Y/N
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	Create table #sShiftAuth
    (
		RowID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn varchar(14),
		wLineGrp nvarchar(10),
		wAuthCompNo int,
		wDate datetime,
		wShift varchar(1),
		wUserRID bigint
    );
	---------------------------------------------------------------------------------------------
	--SET @pIsUpdate = 'Y';
    ---------------------------------------------------------------------------------------------
	Declare @sCageCodeIn varchar(14), @sUserRID bigint, @sUpdBy bigint
	SET @sCageCodeIn = (Select wCageCodeIn From mCage Where wCompNo=@pCompMainNo)
	SET @sUserRID = (Select RowID From mUsr Where wUsrId=@pUserId)
	SET @sUpdBy = 1000000000	

	IF isnull(@sUserRID,0)=0 BEGIN
		RAISERROR ('User Not Found', 11, 1)
		goto SPReturn
	END
	--------------------------------------------------------------------------------------------------------------------
	/**** Start Process (loop from Start Date to CutOffDate) ***********************************************************/
	WHILE @pStartDate <= @pEndDate
	BEGIN			
			
		Insert into #sShiftAuth
			Select @pCompMainNo, @sCageCodeIn, '', @pAuthCompNo, @pStartDate, '4', @sUserRID			
		-----------------------------------------------------------------------------
		-- ******* Get Next Date ******
		SET @pStartDate = DATEADD(day, 1, @pStartDate);
	END
	---
	Delete ts 
		From #sShiftAuth ts
		inner join eShiftAuth s on s.wLineGrp=ts.wLineGrp And s.wAuthCompNo=ts.wAuthCompNo And s.wDate=ts.wDate and s.wShift=ts.wShift And s.wUserRID=ts.wUserRID
		
	---------------------------------------------------------------------------------------------			
	Declare @sUpdDt datetime
	SET @sUpdDt = GETDATE();
	---		
		
	IF (@pIsUpdate = 'Y')	
	BEGIN			
		BEGIN TRY
			BEGIN TRAN	
			---------------------------------------------------------------------------
			-- Add eShiftAuth Record
			Insert into eShiftAuth 
					(wCompNo, wCageCodeIn, wLineGrp, wAuthCompNo, wDate, wShift, wUserRID, wUpdBy, wUpdDt)
				Select wCompNo, wCageCodeIn, wLineGrp, wAuthCompNo, wDate, wShift, wUserRID, @sUpdBy, @sUpdDt
					From #sShiftAuth	
			---------------------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH		
	END
	ELSE BEGIN 
		Select * from #sShiftAuth Order by wDate
	END
	---------------------------------------------------------------------------------------------

SPReturn:	
	IF OBJECT_ID('tempdb..#sShiftAuth') IS NOT NULL
		DROP TABLE #sShiftAuth
END




GO
