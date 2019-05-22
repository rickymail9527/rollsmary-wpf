SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetRollPotentialAgentCheck_Thomas]
(
	/*		
		exec [test].[spqGetRollPotentialAgentCheck_Thomas] '1000280169'		
		exec test.spqGetRollPotentialAgentCheck_Thomas '1000218564'		
		 select * from eRollTranDtl where wTranNo='1000218564'
	*/	
	@pTranNo NVARCHAR(10)=''	
)
AS
BEGIN

	DECLARE @sRollDtl TABLE
    (		
		RowID BIGINT IDENTITY(1,1) NOT NULL primary key,
		wSeqNo					INT,
		wRollDateTime			DATETIME NULL, 
		wAddInAmt				NUMERIC(18,4)  DEFAULT 0, 
		wAddInBalAmt			NUMERIC(18,4)  DEFAULT 0
	);
	
	DECLARE @sRtnLst TABLE
    (
		
		RowID BIGINT IDENTITY(1,1) NOT NULL primary key,
		wCompNo					INT, 
		wCompCName				NVARCHAR(30),
		wTranNo					NVARCHAR(10),		
		wAgentCodeIn			varchar(18), 
		wAgentCode				NVARCHAR(20), 
		wAgentCName				NVARCHAR(30), 
		wAgentCode_Display		NVARCHAR(40),
		wInDateTime				DATETIME NULL,
		wLastAddInDateTime		DATETIME NULL,		
		wAddInAmt				NUMERIC(18,4)  DEFAULT 0, 
		wRollingAmt				NUMERIC(18,4)  DEFAULT 0,		
		wActionStatus			NVARCHAR(30)
		
	);

		/*
		-- For EDMX
		insert into @sRtnLst(wCompNo,  wCompCName, wTranNo, wAgentCodeIn , wAgentCode, 
					wAgentCName , wAgentCode_Display, wInDateTime,											
					wLastAddInDateTime, wAddInAmt, wRollingAmt, wActionStatus)
			select			
				cast(0 as INT) as wCompNo						, 
				cast('' as NVARCHAR(30)) as wCompCName			,
				cast('' as NVARCHAR(10)) as wTranNo				,		
				cast('' as	varchar(18)) as wAgentCodeIn		, 
				cast('' as	NVARCHAR(20)) as wAgentCode			, 
				cast('' as	NVARCHAR(30)) as wAgentCName		, 
				cast('' as	NVARCHAR(40)) as wAgentCode_Display	,
				cast(null as	DATETIME) as wInDateTime		,
				cast(null as	DATETIME) as wLastAddInDateTime,		
				cast(0	as	NUMERIC(18,4)) as wAddInAmt			, 
				cast(0	as	NUMERIC(18,4)) as wRollingAmt		,		
				cast('OK'	as	NVARCHAR(30)) as wActionStatus	 ,
				wHaveRollingMonthCount			INT = 0,
				wPeriodRollingMonthCount		INT = 0,
				wAvgCheckInCount				NUMERIC(18,4) = 0.00,
				wAvgCheckInAmount				NUMERIC(18,4) = 0.00,
				wSavingAmt						NUMERIC(18,4) = 0.00,
				wTtlCheckInCount				INT = 0,
				wDaysAfterLastCheckIn			INT = 0,
				wIsCageFirst					NVARCHAR(1) = '',
				wCompCount						INT = 0,
				wAveMonthlyRollAmt				NUMERIC(18,4) = 0.00,
				wTtlWinLossAmt					NUMERIC(18,4) = 0.00,
				wTtlRollingAmt					NUMERIC(18,4) = 0.00,
				wCompWinLossRatio				NUMERIC(18,4) = 0.00
			Select * from @sRtnLst 
	    return 
	--*/




	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	

		declare @sAddInMinRoll		NUMERIC(18,4) 
		declare @sStatus			NVARCHAR(30)
		declare @sAgentCodeIn		varchar(18)
		declare @sLineGrp			NVARCHAR(10)
		declare @sCurAddInAmt		NUMERIC(18,4)
		declare @sRollStatus		NVARCHAR(2)
		declare @sLastAddinDateTime DATETIME
		declare @sLastAddinAmt		NUMERIC(18,4)
		declare @sIsPotentialAgent  VARCHAR(1)
		declare @sCompNo			INT
		DECLARE
		@sHaveRollingMonthCount			INT = 0,
		@sPeriodRollingMonthCount		INT = 0,
		@sAvgCheckInCount				NUMERIC(18,4) = 0.00,
		@sAvgCheckInAmount				NUMERIC(18,4) = 0.00,
		@sSavingAmt						NUMERIC(18,4) = 0.00,
		@sTtlCheckInCount				INT = 0,
		@sDaysAfterLastCheckIn			INT = 0,
		@sIsCageFirst					NVARCHAR(1) = '',
		@sCompCount						INT = 0,
		@sAveMonthlyRollAmt				NUMERIC(18,4) = 0.00,
		@sTtlWinLossAmt					NUMERIC(18,4) = 0.00,
		@sTtlRollingAmt					NUMERIC(18,4) = 0.00,
		@sCompWinLossRatio				NUMERIC(18,4) = 0.00
		/*
		For 分析有潛質的Rolling 數據
	
			2）每月入場次數	= @sAvgCheckInCount
			4）平均入場金額	= @sAvgCheckInAmount
			5）存款金額		= @sSavingAmt
			6）累積入場次數	= @sTtlCheckInCount
			7）離上次入場天數 = @sDaysAfterLastCheckIn
			8）是否首次在此場館入場 = @sIsCageFirst
			9）去過之場館數	= @sCompCount
			10）每月平均轉碼數 = @sAveMonthlyRollAmt
			11）累積輸贏數	= @sTtlWinLossAmt
			12）累積轉碼數	= @sTtlRollingAmt
			13）殺數比例		= @sCompWinLossRatio
		*/
		Create table #sCurrList 
		(	
			wCurr nvarchar(10),
			wCName nvarchar(20),
			wEName nvarchar(20),
			wFxRate NUMERIC(18,4) default 0,
			wFxRateDivide numeric(18,4) default 0,
			wToCurr nvarchar(10)
		);

		Select  @sAddInMinRoll =cast(wValue as NUMERIC(18,4))  from mSysTable where wItemCode ='POTENTIAL_ADDIN_ROLL'
		
		-- default value
		set @sAddInMinRoll=ISNULL (@sAddInMinRoll, 3000000)	
		
		set @sStatus ='NO RECORD'
		
		Select @sCompNo=wCompNo, @sRollStatus=wStatus, @sAgentCodeIn =wAgentCodeIn, @sIsPotentialAgent =wIsPotentialAgent from eRollTran where wTranNo =@pTranNo
		
		BEGIN TRY
		if (isnull(@sRollStatus,''))='O' begin
			insert into @sRollDtl (wSeqNo , wRollDateTime , wAddInAmt , wAddInBalAmt )
				Select wSeqNo, wRollDateTime, wRolling, 0 from eRollTranDtl where wTranNo =@pTranNo and wSetType='KEY' order by wSeqNo 
			
			update h set wAddInBalAmt =(Select sum(wAddInAmt) from @sRollDtl where wSeqNo <=h.wSeqNo) 
			from @sRollDtl h

			Select @sCurAddInAmt =max(wAddInBalAmt) from @sRollDtl 
			
			Select Top 1 @sLastAddinAmt =wAddInAmt, @sLastAddinDateTime =wRollDateTime from @sRollDtl order by wSeqNo desc

			Select	@sLineGrp=wLineGrp from mAgent where wAgentCodeIn =@sAgentCodeIn 

			if (isnull(@sCurAddInAmt,0)<@sAddInMinRoll) or (isnull(@sLineGrp,'') Not in ('X', 'Z', 'E')) or
						(isnull(@sAgentCodeIn,'')='') or isnull(@pTranNo,'')='' begin
				goto ErrorHandle
			end
			else if (Select count(*) 
				from eCreditTran 
				where wAgentCodeIn =@sAgentCodeIn  
						and wStatus='O' 
						and wMthInterestAmt >0 
						and wCreditAmt=0 
						and wCapitalAmt=0
						and wCreditCapitalAmt=0
						and wMasterCasinoCreditAmt=0)=0 begin
				goto ErrorHandle
			end
			-- Update Status is Potential Agent					
			if isnull(@sIsPotentialAgent ,'')<>'Y' begin
				begin transaction
					update eRollTran set wIsPotentialAgent='Y' where wTranNo =@pTranNo
				commit transaction
			end

			insert into @sRtnLst(wCompNo,  wCompCName, wTranNo, wAgentCodeIn , wAgentCode, 
					wAgentCName , wAgentCode_Display, wInDateTime,											
					wLastAddInDateTime, wAddInAmt, wRollingAmt, wActionStatus)
				select  h.wCompNo, c.wCName, h.wTranNo, h.wAgentCodeIn, m.wAgentCode,
						m.wCName, m.wAgentCode_Display, h.wInDateTime, 											 
						@sLastAddinDateTime,
						sum((case when d.wSetType ='KEY' then d.wRolling else 0 end)) as wAddInAmt,
						sum(d.wRolling) as wRolling,			
						'OK' as wActionStatus										
				from eRollTran h
				left join eRollTranDtl d on h.wTranNo=d.wTranNo 
				left join mAgent m on m.wAgentCodeIn =h.wAgentCodeIn
				left join mCompany c on c.wCompNo =d.wCompNo						  
				where	(h.wTranNo =@pTranNo)					 	
				group by h.wTranNo, h.wCompNo , h.wInDateTime, h.wAgentCodeIn, m.wAgentCode, m.wCName, m.wAgentCode_Display, c.wCName 
		
			-- Return Data

				--For COUNT 只計有Rolling 的月份
					;WITH cteHaveRollingMonth AS(
						SELECT 
							er.wAgentCodeIn 
						FROM 
							eRollTran er 
						INNER JOIN 
							mSettlePeriod ms on er.wPeriodCodeIn =ms.wPeriodCodeIn
						WHERE 
							er.wAgentCodeIn = @sAgentCodeIn
						GROUP BY er.wAgentCodeIn,ms.wYear,ms.wMonth
					),
					cteHaveRollingMonthCount AS (
						SELECT 
							wAgentCodeIn,
							wCount = COUNT(*) 
						FROM cteHaveRollingMonth 
						GROUP BY wAgentCodeIn
					)
			
					SELECT @sHaveRollingMonthCount = hr.wCount
					FROM 
					cteHaveRollingMonthCount hr 
			
					--由開始有Rolling 最後有Rolling 的月份
					
						SELECT 
							@sPeriodRollingMonthCount = DATEDIFF(MONTH,MIN(er.wDate),MAX(er.wDate)) + 1
						FROM 
							eRollTran er
						WHERE
							er.wAgentCodeIn = @sAgentCodeIn
						GROUP BY er.wAgentCodeIn
					
						
					--搵累積入場次數,去過之場館數
					;WITH cteRollingCal AS(
						SELECT 
							er.wCompNo,
							wCount			= COUNT(*)
						FROM 
							eRollTran er
						WHERE 
							er.wAgentCodeIn = @sAgentCodeIn
						GROUP BY er.wCompNo
					)
					
						SELECT 
							@sAvgCheckInCount = ISNULL(SUM(wCount),0) / @sPeriodRollingMonthCount,
							@sTtlCheckInCount = ISNULL(SUM(wCount),0),
							@sCompCount		= ISNULL(COUNT(*),0)
						FROM 
							cteRollingCal
					
					--搵平均入場金額,每月平均轉碼數,累積轉碼數
					
						SELECT 
							@sAvgCheckInAmount =  SUM(CASE WHEN wSetType = 'KEY' THEN wRolling * wFxRate ELSE 0 END) / @sPeriodRollingMonthCount,
							@sAveMonthlyRollAmt = SUM(wRolling * wFxRate)/ @sHaveRollingMonthCount,
							@sTtlRollingAmt  = SUM(wRolling * wFxRate)
						FROM 
							eRollTranDtl erd
						WHERE 
							wAgentCodeIn = @sAgentCodeIn
				
			
					--搵累積輸贏數,殺數比例
					
						SELECT 
							
							@sTtlWinLossAmt	= SUM(ec.wWinLoss * ec.wFxRate),
							@sCompWinLossRatio = SUM(ec.wWinLoss * ec.wFxRate) / @sTtlRollingAmt
						FROM 
							eRollTran er
						INNER JOIN 
							eCustWinLossTran ec on er.wTranNo = ec.wRollTranNo
						WHERE 
							wAgentCodeIn = @sAgentCodeIn
			
					INSERT INTO #sCurrList
						EXEC dbo.spqGetCurrList '', 'HKD', '', ''
			

					
						SELECT 
							
							@sSavingAmt	=	SUM(ma.wStoreCashChip * ISNULL(cu.wFxRate,0))
						FROM 
							mAgentBal ma 
						LEFT JOIN 
							#sCurrList AS cu ON ma.wCurrCode = cu.wCurr
						WHERE	
							wAgentCodeIn = @sAgentCodeIn
						GROUP BY 
							ma.wAgentCodeIn
					
					
					DECLARE	@sStartTime				DATETIME
					

					SELECT 
						@sIsCageFirst = wIsCageFirst,
						@sStartTime  = wInDateTime
					FROM 
						eRollTran WITH (NOLOCK)
					WHERE 
						RowID = @pTranNo

					 SELECT 
            			TOP 1
    	    			@sDaysAfterLastCheckIn = DATEDIFF(DAY, rt.wInDateTime, @sStartTime) 
        			FROM 
        				eRollTran rt WITH (NOLOCK)
					WHERE 
        				rt.wAgentCodeIn = @sAgentCodeIn
					AND
    	    			rt.wTranNo != @pTranNo
        			AND 
        				wInDateTime <= @sStartTime 
					ORDER BY 
    	    			wInDateTime DESC

					
			Select 
				* ,
				wAvgCheckInCount		= @sAvgCheckInCount,
				wsAvgCheckInAmount		= @sAvgCheckInAmount,
				wSavingAmt				= @sSavingAmt,
				wTtlCheckInCount		= @sTtlCheckInCount,
				wDaysAfterLastCheckIn	= @sDaysAfterLastCheckIn,
				wIsCageFirst			= @sIsCageFirst,
				wCompCount				= @sCompCount,
				wAvgCheckInCount		= @sAvgCheckInCount,
				wSavingAmt				= @sSavingAmt,
				wTtlCheckInCount		= @sTtlCheckInCount,
				wDaysAfterLastCheckIn	= @sDaysAfterLastCheckIn,
				wIsCageFirst			= @sIsCageFirst,
				wCompCount				= @sCompCount,
				wAveMonthlyRollAmt		= @sAveMonthlyRollAmt,
				wTtlWinLossAmt			= @sTtlWinLossAmt,
				wTtlRollingAmt			= @sTtlRollingAmt,
				wCompWinLossRatio		= @sCompWinLossRatio
				
			from @sRtnLst
			return 0
		end
		END TRY				
		BEGIN CATCH
			IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        		ROLLBACK TRANSACTION;
			END
			DECLARE @vLogInfo NVARCHAR(MAX), @sProc VARCHAR(100)
			DECLARE @sRtnCodeLog INT;
			DECLARE @sErrMessageLog NVARCHAR(MAX)
			SET @vLogInfo = 'Update eRollTran===> wIsPotentialAgent:' +@pTranNo;
    		SELECT @sProc = OBJECT_NAME(@@PROCID)		
			SET @sErrMessageLog = ERROR_MESSAGE();
			EXEC spa.WriteErrorLog @sCompNo, @sCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT		
			SET @sStatus ='Update Error'
		END CATCH
ErrorHandle:
		insert into @sRtnLst (wCompNo,  
							wCompCName, 
							wTranNo, 
							wAgentCodeIn, 
							wAgentCode, 
							wAgentCName, 
							wAgentCode_Display, 
							wInDateTime,											
							wAddInAmt, 
							wRollingAmt,				
							wActionStatus)
					Select   0 as wCompNo, 
							'' as wCompCName, 
							'' as wTranNo, 
							'' as wAgentCodeIn, 
							'' as wAgentCode,
							'' as wAgentCName, 
							'' as wAgentCode_Display,
							null as wInDateTime,
							0  as wAddInAmt, 
							0  as wRollingAmt,
							@sStatus  as wActionStatus		
					Select 
						*,
							wAvgCheckInCount		= @sAvgCheckInCount,
							wsAvgCheckInAmount		= @sAvgCheckInAmount,
							wSavingAmt				= @sSavingAmt,
							wTtlCheckInCount		= @sTtlCheckInCount,
							wDaysAfterLastCheckIn	= @sDaysAfterLastCheckIn,
							wIsCageFirst			= @sIsCageFirst,
							wCompCount				= @sCompCount,
							wAvgCheckInCount		= @sAvgCheckInCount,
							wSavingAmt				= @sSavingAmt,
							wTtlCheckInCount		= @sTtlCheckInCount,
							wDaysAfterLastCheckIn	= @sDaysAfterLastCheckIn,
							wIsCageFirst			= @sIsCageFirst,
							wCompCount				= @sCompCount,
							wAveMonthlyRollAmt		= @sAveMonthlyRollAmt,
							wTtlWinLossAmt			= @sTtlWinLossAmt,
							wTtlRollingAmt			= @sTtlRollingAmt,
							wCompWinLossRatio		= @sCompWinLossRatio
					from @sRtnLst			
				return 0 	

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList	
END





GO
