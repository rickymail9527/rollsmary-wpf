CREATE PROCEDURE [CRMspa].[SetDiarySchJob]
(
	/*
		exec CRMspa.SetDiarySchJob 
		exec CRMspa.SetDiarySchJob 'COUNTER', '', '2016-01-01' 
		select * from eCRMDiary order by wDate desc
	*/

	@pType varchar(10) ='COUNTER',   -- Default Counter 場館
	@pLineGrp nvarchar(10)='',
	@pDate datetime=null
)
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE	@sThisTableName VARCHAR(50) = 'eCRMDiary' , -- For RowID
			@sMainCompNo INT = 10,
		    @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT,
			@sUserRID BIGINT=0,
			@sCurDate Date;
			



CREATE TABLE #sDataSet
(
	wRowNum bigint,
	RowID bigint,
	wCounterRID bigint,
	wDate	Date,
	wLineGrp nvarchar(10)
)
	if @pDate is null
		set @sCurDate =cast(getdate() as date)
	else
		set @sCurDate =cast(@pDate as date)

	Select Top 1 
		@sUserRID=cast(wValue as bigint) 
	-- Select *
	from 
		dbo.mSysTable where wItemCode='SYSTEM_USER_RID'


	SET @sBeginTranCount = @@trancount;	
	BEGIN TRY
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			-- Close All Old Tasks
			update e set
				wStatus='C'
			from 
				dbo.eCRMDiary e
			where wDate<@sCurDate
				and wParentRID =-1

			-- Prepare Insert

			;with cteData as (
				Select
				0 as RowID, 
				RowID as wCounterRID, 
				@sCurDate as wDate,
				wLineGrp
			FROM            
				dbo.mCRMCounter
			where 
				wStatus='A' 
				and wLineGrp=@pLineGrp
				and RowID not in (Select wRefRID 
										from 
											dbo.eCRMDiary
										where wDate=@sCurDate and wParentRID=-1)
			)
			insert into #sDataSet (wRowNum, RowID, wCounterRID, wDate, wLineGrp)			
				Select 
					ROW_NUMBER() OVER(ORDER BY RowID),
					RowID, wCounterRID, wDate, wLineGrp
				from 
					cteData
			
				

			--Reset to Zero
			UPDATE  #sDataSet SET RowID = 0;
			
			--Count No. of Records
			SELECT  @sRecCount = COUNT(*) FROM #sDataSet;

			WHILE @sRuningIndex <= @sRecCount
				BEGIN
					EXEC spa.GetRowID @sMainCompNo, @sThisTableName,
						@sRowID OUTPUT;
					
					UPDATE   #sDataSet 
					SET     RowID = @sRowID
					WHERE   wRowNum = @sRuningIndex;
					SET @sRuningIndex = @sRuningIndex + 1;
				END;    	
				
			--add
			Insert into dbo.eCRMDiary ( RowID, wParentRID, wType, wSeqNo, wDate, wTitle, wRefRID, 
										wAgentCodeIn, wRelateToType, wRelateToRID, wCaseDate, wIsHighPriority, wStatus, 
										wCreateBy, wCreateDt, wRemark, wUpdBy, wUpdDt)

			Select 
				RowID, -1, @pType, 0 as wSeqNo, wDate, '' as wTitle,  wCounterRID,
					'' as wAgentCodeIn, '' as wRelateToType, '' as wRelateToRID, null as wCaseDate, 'N', 'O' as wStatus,
					@sUserRID, sysdatetime(), '' as wRemark, @sUserRID, sysdatetime()
			from  
				#sDataSet 

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
		END
		RETURN 0
	END TRY
	BEGIN CATCH
		DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000),
				@sErrMsg NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        SET @sErrMsg = CONCAT(@sErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		

		RETURN - 1
	END CATCH
IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		
END