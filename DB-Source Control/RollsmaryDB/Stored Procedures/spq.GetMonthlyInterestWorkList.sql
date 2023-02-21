SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMonthlyInterestWorkList]
(
	/*					
		版面: 月息派發管理 (Load)
		 	
		exec [spqGetMonthlyInterestWorkList] 0, '2014-02-04 00:00:00','I',''				
		exec [spqGetMonthlyInterestWorkList] 0, '2014-03-01 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkList] 0, 'mac01',  '2014-02-09 00:00:00','I','V'	
		exec [spqGetMonthlyInterestWorkList] 0, 'mac01', '2014-11-21 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkList] 0, 'mac01', '2015-03-01 00:00:00','I','Y',''
		exec [spqGetMonthlyInterestWorkList] 0, 'mac01', '2015-02-01 00:00:00','I','Y',''
		exec spq.GetMonthlyInterestWorkList 0, 'mac01', '2015-02-01 00:00:00','I','Y',''
	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pLocationGrp		VARCHAR(15),
    @pDate				DATETIME2,
	--@pShowInterestDay	NVARCHAR(1),--A= Show All Day 
	@pStatus			VARCHAR(1),--A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息
	@pAction			VARCHAR(1) = 'N', -- Y = ReGen Use 當時 Recode   N = Use MonthlyInterest Record
	@pLineGrp			NVARCHAR(10),
	@pAgentCodeIn		VARCHAR(14),
	@pPageSize			INT = 20,
	@pPageNum			INT = 1

)
AS
BEGIN
	SET NOCOUNT ON;
 
	--DECLARE @sRtn TABLE(
	--	RowID	bigint, 
	--	wCapitalTranRID	bigint,   
	--	wAgentCodeIn			varchar(14),     
	--	wAgentCode				nvarchar(20),	     	     
	--	wAgentCode_Display		nvarchar(40),	     	     
	--	wAgentCName				nvarchar(50),	     	     
	--	wCustomerRid			bigint, 
	--	wCurrCode				varchar(3),     	     
	--	wCustCName				nvarchar(30),	     	     
	--	wCompName				nvarchar(30),
	--	wCageCodeIn				VARCHAR(14),
	--	wCageName				NVARCHAR(30),
	--	wCounter				VARCHAR(2),   	     
	--	wRefNo					varchar(15),	     
	--	wOrgDate				datetime2(7),    
	--	wInterestDate			datetime2(7),    
	--	wCapitalAmount			numeric(18,4),    
	--	wRate					numeric(7 ,4),    
	--	wInterestAmount			numeric(18,4),  
	--	wOrgInterestAmount			NUMERIC(18, 4), --原有息  
	--	wTtlPenalty				numeric(18,4),    
	--	wChargePenalty			numeric(18,4),    
	--	wRealPenalty			numeric(18,4),    
	--	wRealInterestAmount		numeric(18,4),    
	--	wConfrimInterestAmount	numeric(18,4),    
	--	wConfrimPenalty			numeric(18,4),    
	--	wPenaltyID				bigint,
	--	wRemark					nvarchar(1000),    
	--	wStatus					varchar(1),     
	--	wUpdByCName				nvarchar(30),    	     
	--	wUpdDt					datetime2(7),
	--	wRecordCount			int   
	--)
	--SELECT * FROM @sRtn sr RETURN;
	-----------------------------------------------------------------------------------------------------	

	 CREATE TABLE  #MonthlyInterestWorkList (
			RowID					BIGINT,
			wCapitalTranRID			BIGINT,
			wAgentCodeIn			varchar(14), 
			wAgentCode				NVARCHAR(20) ,
			wAgentCName				NVARCHAR(50) ,
			wAgentCode_Display		NVARCHAR(40) , 
			wCustomerRID			BIGINT,
			wCurrCode				VARCHAR(3),
			wCustCName				NVARCHAR(30) ,
			wCompNo					INT,
			wCompName				NVARCHAR(30),
			wCageCodeIn				VARCHAR(14),
			wCageName				NVARCHAR(30),
			wCounter				VARCHAR(2),
			--wMonthlyInterestDay		NVARCHAR(1),	--是否派息日
			wRefNo					VARCHAR(15),
			wOrgDate				DATETIME2,	     --存入日期
			wInterestDate			DATETIME2,	     --派息日期
			wCapitalAmount			NUMERIC(18, 4),  --本金
			wRate					NUMERIC(7, 4),	 --息率
			wInterestAmount			NUMERIC(18, 4),  --派息
			wOrgInterestAmount			NUMERIC(18, 4), --原有息
			wTtlPenalty				NUMERIC(18, 4),  --罰息
			wChargePenalty			NUMERIC(18, 4),  --扣減罰息
			wRealPenalty			NUMERIC(18, 4),  --尚餘罰息
			wRealInterestAmount		NUMERIC(18, 4),	 --實出利息
			wConfrimInterestAmount	NUMERIC(18, 4),	 --確認派息
			wConfrimPenalty			NUMERIC(18, 4),	 --確認罰息
			wPenaltyID				BIGINT,
			wRemark					NVARCHAR(1000),
			wStatus					VARCHAR(1),
			wUpdByCName				NVARCHAR(30),
			wUpdDt					DATETIME2
	);

	DECLARE @sMoneyRate AS NUMERIC(18,4)= 0.5
	
	DECLARE @sYearMth VARCHAR(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn Varchar(14)
	DECLARE @sEmployeeAgentCodeIn  VARCHAR(14) 
	select @sEmployeeAgentCodeIn = wAgentCodeIn from mAgent where wLineGrp='Z' And wShareGrp='ZZS' And wAgentCode_Old='ZZS1' And wType ='AGENT' AND wStatus = 'A'

	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

    -- 
	IF @pCompNo=0 BEGIN
		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	END
	ELSE BEGIN
			SET @sDefaultMainCompNo=@pCompNo
	END

	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage where wCompNo = @sDefaultMainCompNo And wCageCode ='001'

	DECLARE @sDate	DATE
	SET @sDate = CONVERT(DATE,@pDate)
	SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And @sDate between wStartDate And wEndDate 
	IF  @sYearMth is Null BEGIN
		SET @sYearMth=CAST(YEAR(@pDate) as VARCHAR(4)) +  RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, @pDate)),2 )
	END 

	DECLARE @sDayInterestRate AS NUMERIC(12,6) 
	SELECT @sDayInterestRate = (MIN(mir.wInterestRate) / 365 * 31)*100
	FROM dbo.mInterestRate mir
	WHERE mir.wYear + mir.wMonth = '202003'
	----
	PRINT @sYearMth

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCapitalTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = CONCAT(@sYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT;

	IF (@pStatus = 'A' OR @pStatus='I') BEGIN
			-- GET 尚餘罰息
			;WITH cteAllIOUPenalty AS 
			(
				SELECT wAgentCodeIn, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus,
				wLastSettleDate, wMType FROM dbo.eIOUPenalty AS eip
				UNION ALL
				SELECT wAgentCodeIn, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus,
				wLastSettleDate, wMType FROM arch.vwIOUPenalty AS vip
			)
			SELECT 
				ip.wAgentCodeIn, convert(NUMERIC(18,4),isnull(sum(ip.wCurPenalty),0) - isnull(sum(ip.wTotSettleAmt),0)) as wPenalty
			INTO #sTmpIOUPenaltyList
			FROM  
				cteAllIOUPenalty ip		
			inner join 
				mAgent ag on ag.wAgentCodeIn = ip.wAgentCodeIn
			WHERE 
				ip.wActionType = '' 
				and ip.wDisable_Current != 1 
				and ip.wDisable_Permanent != 1
				and (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > @pDate)
				and (ip.wMType='IOU')
				and (@pLineGrp = '' or (ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp))
			GROUP BY 
				ip.wAgentCodeIn
			HAVING 
				(isnull(SUM(ip.wCurPenalty),0)- isnull(SUM(ip.wTotSettleAmt),0))<>0

			--
			

			--GET 尚未派月息記錄
			;WITH cteAllCapitalTran AS (
				SELECT RowID, wCustomerRid, wCurrCode, wCompNo, wCageCodeIn, wCounter, wRefNo, wAmount, @sDayInterestRate AS wRate, wAgentCodeIn,
					   wType, wTranType, wOrgDate, wStatus, wLastSettleDate
				FROM dbo.eCapitalTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wCustomerRid, wCurrCode, wCompNo, wCageCodeIn, wCounter, wRefNo, wAmount, @sDayInterestRate AS wRate, wAgentCodeIn,
					   wType, wTranType, wOrgDate, wStatus, wLastSettleDate 
				FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
			)
			INSERT INTO #MonthlyInterestWorkList
			SELECT 
				isnull(emi.RowID,-1) as RowID,
				ect.RowID as wCapitalTranRID,
				ag.wAgentCodeIn,
				ag.wAgentCode,
				wAgentCode_Display,
				--(CASE WHEN ag.wLineGrp = 'V' THEN ag.wAgentCode_Old ELSE ag.wAgentCode END) AS wAgentCode,
				--(CASE WHEN ag.wLineGrp = 'V' THEN '('+ag.wAgentCode_Old+')'+ag.wAgentCode ELSE ag.wAgentCode_Display END) AS wAgentCode_Display,
				ag.wCName as wAgentCName,
				ect.wCustomerRid,
				ect.wCurrCode,
				mc.wCustCName,
				ect.wCompNo,
				mcp.wCName as wCompName,
				ect.wCageCodeIn,
				mc2.wCName AS wCageName,
				ect.wCounter,
				--CASE WHEN 
				--		CASE WHEN
				--			DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@pDate)) and DAY(@pDate)=1 and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),Convert(Date,DATEADD(DD,-1,@pDate))), Convert(Date,ect.wOrgDate)) = Convert(Date,DATEADD(DD,-1,@pDate))  
				--		THEN
				--			CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),Convert(Date,@pDate)), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),Convert(Date,@pDate)), Convert(Date,ect.wOrgDate))),101)
				--		WHEN 
				--			DAY(ect.wOrgDate)>DAY(@pDate)
				--		THEN	
				--			DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),Convert(Date,@pDate)), Convert(Date,ect.wOrgDate)))
				--		ELSE
				--			DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),Convert(Date,@pDate)), Convert(Date,ect.wOrgDate))
				--		END 
				--		=Convert(Date,@pDate)  
				--	THEN 
				--		'Y'
				--	ELSE 
				--		'N' 
				--	END  as wMonthlyInterestDay, -- 到派息日會顯示Y
				ect.wRefNo,
				ect.wOrgDate, 
				--CASE WHEN
				--	--IF @sDate = 1 號 ,就拿番大過上一個月最後一天的月息單出來 example: 月息單日期是 31/1 二月份的月息 會於 1/3 顯示
				--	DAY(@sDate)=1 and DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@sDate)) and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),DATEADD(DD,-1,@sDate)), Convert(Date,ect.wOrgDate)) = DATEADD(DD,-1,@sDate)  
				--THEN
				--	CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))),101)
				--WHEN 
				--	--If 該月只有28號, 就不顯示存款日期是29 以後的單出來 只顯示到28號
				--	DAY(ect.wOrgDate)>DAY(@pDate)
				--THEN	
				--	DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))
				--ELSE
				--	DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))
				--END 
				
				CASE WHEN emi.wStatus = 'S' THEN ISNULL(emi.wInterestDate,CONVERT(DATE,@pDate)) ELSE CONVERT(DATE,@pDate) END as wInterestDate,
				wCapitalAmount = CASE WHEN isnull(emi.RowID, - 1) = - 1 OR @pAction = 'N' THEN Convert(NUMERIC(18, 4), ect.wAmount) ELSE emi.wCapitalAmount END,
				ect.wRate, 

				wInterestAmount = 
				CASE WHEN isnull(emi.RowID, - 1) = - 1 OR @pAction = 'Y' THEN 
				Convert(NUMERIC(18,4),isnull(ect.wAmount,0) * (isnull(ect.wRate,0)/100)) 
				ELSE  emi.wInterestAmount END,
				wOrgInterestAmount = 
				CASE WHEN isnull(emi.RowID, - 1) = - 1 OR @pAction = 'Y' THEN 
				Convert(NUMERIC(18,4),isnull(ect.wAmount,0) * (isnull(ect.wRate,0)/100)) 
				ELSE  emi.wOrgInterestAmount END,
				wTtlPenalty = 
				CASE WHEN isnull(emi.RowID, - 1) = - 1 OR @pAction = 'Y' THEN 
				Convert(NUMERIC(18,4),isnull(wPenalty,0))  
				ELSE emi.wTtlPenalty END,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  Convert(NUMERIC(18,4),0) ELSE emi.wChargePenalty END as wChargePenalty,
				Convert(NUMERIC(18,4),0) as wRealPenalty,
				Convert(NUMERIC(18,4),0) as wRealInterestAmount,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  Convert(NUMERIC(18,4),0) ELSE emi.wConfrimInterestAmount END as wConfrimInterestAmount,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  Convert(NUMERIC(18,4),0) ELSE emi.wConfrimPenalty END as wConfrimPenalty,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  0 ELSE emi.wPenaltyID END as wPenaltyID,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  '' ELSE emi.wRemark END as wRemark,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  'N' ELSE emi.wStatus END as wStatus,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  null ELSE uu.wCName END as wUpdByCName,
				CASE WHEN isnull(emi.RowID,-1) = -1 OR @pAction = 'Y' THEN  null ELSE emi.wUpdDt END as wUpdDt

			FROM 
				cteAllCapitalTran ect 
			left join
				mCustomer mc on ect.wCustomerRid=mc.RowID
			left join 
				mCompany mcp on ect.wCompNo = mcp.wCompNo
			inner join
				mAgent ag on ag.wAgentCodeIn = ect.wAgentCodeIn
			left join
				#sTmpIOUPenaltyList tioupl on ect.wAgentCodeIn=tioupl.wAgentCodeIn
			inner join
				mCompanyLineGrp as mclg on mclg.wCompNo = ect.wCompNo AND mclg.wCageCodeIn = ect.wCageCodeIn and mclg.wLineGrp=@pLineGrp
			inner join
				mCompanyLineGrp as mclgt on mclgt.wCompNo = ect.wCompNo AND mclgt.wCageCodeIn = ect.wCageCodeIn and mclgt.wLineGrp=''
			left join 
				eMonthlyInterest as emi on ect.RowID=emi.wCapitalTranRID and emi.wYearMth=@sYearMth and emi.wStatus IN ('A','S', 'P')
			left outer join
				dbo.mUsr AS uu ON emi.wUpdBy = uu.RowID
			LEFT JOIN 
				dbo.mCage AS mc2 ON mc2.wCageCodeIn = ect.wCageCodeIn
			WHERE 
				ect.wType='M' 
			and 
				(ect.wStatus='O' or  Convert(Date,ect.wLastSettleDate) >@sDate)
			and 
				ect.wTranType='CS' 
			and 
				(@pCompNo=0 or ect.wCompNo=@pCompNo)
			and
				(@pCageCodeIn = '' or ect.wCageCodeIn = @pCageCodeIn)
			and 
				ect.RowID not in (SELECT wCapitalTranRID FROM eMonthlyInterest Where wStatus='S' and wYearMth=@sYearMth)
			and 
				Convert(Date, DateAdd (MM ,1,ect.wOrgDate)) <= @sDate
			and
				(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
			and 
				(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
			and 
				(
					(@pLineGrp =''
						and 
							ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
						and 
							ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
						--and 
						--	mclg.wLineGrp=''
					)
				or
					(@pLineGrp !=''
						and 
							--Exclude Mix Counter LineGrp
							(ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
								Or ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%')
						--and 
						--	mclg.wLineGrp=@pLineGrp
					)
				)
			and 
					((@pLineGrp = '' AND ag.wAgentCodeIn =@sEmployeeAgentCodeIn) 
						Or (ag.wLineGrp = @pLineGrp Or ag.wViewGrp =@pLineGrp))
			and 
				(@pLocationGrp = '' or mcp.wLocationGrp = @pLocationGrp)
			AND (ISNULL(@pAgentCodeIn,'') = ''	OR ect.wAgentCodeIn = @pAgentCodeIn)
			AND (@pCageCodeIn = '' OR ect.wCageCodeIn = @pCageCodeIn)


			--SELECT * FROM #MonthlyInterestWorkList ORDER BY wRefNo
			--DELETE FROM #MonthlyInterestWorkList WHERE Convert(Date,wInterestDate)  != @sDate

		--計萛每張月息單的實出月息及所扣罰息
		DECLARE @stmpPenalty			as NUMERIC(18, 4),
				@sCapitalTranRID		as BIGINT,
				@sAgentCodeIn			as varchar(14), 
				@sInterestAmount		as NUMERIC(18, 4),
				--@sMonthlyInterestDay	as NVARCHAR(1),
				--Update Field
				@sRealInterestAmount	as NUMERIC(18, 4),
				@sChargePenalty			as NUMERIC(18, 4),
				@sRealPenalty			as NUMERIC(18, 4)

		DECLARE cuCapitalTran CURSOR FORWARD_ONLY FOR
				SELECT wCapitalTranRID,wAgentCodeIn,wInterestAmount FROM #MonthlyInterestWorkList ORDER BY wAgentCodeIn,wOrgDate

			OPEN cuCapitalTran
			FETCH NEXT FROM cuCapitalTran INTO @sCapitalTranRID,@sAgentCodeIn, @sInterestAmount
			WHILE (@@FETCH_STATUS = 0) BEGIN
				SET @stmpPenalty=0
				SELECT @stmpPenalty =  wPenalty FROM #sTmpIOUPenaltyList WHERE wAgentCodeIn=@sAgentCodeIn


					SET @sRealInterestAmount =@sInterestAmount - @stmpPenalty 
					IF @sRealInterestAmount <= 0 BEGIN
						SET @sChargePenalty = @sInterestAmount
						SET @sRealPenalty = @sRealInterestAmount * -1
						SET @sRealInterestAmount = 0
					END
					ELSE BEGIN
						SET @sChargePenalty = @stmpPenalty
						SET @sRealPenalty = 0
					END
					UPDATE #sTmpIOUPenaltyList SET wPenalty = @sRealPenalty WHERE wAgentCodeIn = @sAgentCodeIn


				UPDATE #MonthlyInterestWorkList SET wChargePenalty = @sChargePenalty,wRealPenalty = @sRealPenalty , wRealInterestAmount = @sRealInterestAmount WHERE wCapitalTranRID = @sCapitalTranRID

				FETCH NEXT FROM cuCapitalTran INTO @sCapitalTranRID,@sAgentCodeIn, @sInterestAmount
		END
			CLOSE cuCapitalTran
			DEALLOCATE cuCapitalTran
				--Update 實際罰息及實際月息 到
				UPDATE #MonthlyInterestWorkList SET wConfrimInterestAmount = wRealInterestAmount, wConfrimPenalty = wChargePenalty, wStatus='A' WHERE wStatus='N'


	END

	IF @pStatus != 'A'  BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wCustomerRid, wCurrCode, wCompNo, wCageCodeIn, wCounter, wRefNo, wAmount, wRate, wAgentCodeIn,
				   wType, wTranType, wOrgDate, wStatus, wLastSettleDate
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCustomerRid, wCurrCode, wCompNo, wCageCodeIn, wCounter, wRefNo, wAmount, wRate, wAgentCodeIn,
				   wType, wTranType, wOrgDate, wStatus, wLastSettleDate 
			FROM arch.vwCapitalTran AS vct WITH (nolock) 
		)
		INSERT INTO #MonthlyInterestWorkList
		SELECT 
			emi.RowID,
			emi.wCapitalTranRID,
			emi.wAgentCodeIn,
			ag.wAgentCode,
			ag.wAgentCode_Display,
			ag.wCName as wAgentCName,
			emi.wCustomerRid,
			emi.wCurrCode,
			mc.wCustCName,
			ect.wCompNo,
			mcp.wCName as wCompName,
			ect.wCageCodeIn,
			mc2.wCName AS wCageName,
			ect.wCounter,
			emi.wRefNo,
			emi.wDepositDateTime as wOrgDate, 
			wInterestDate,
			wCapitalAmount,  
			emi.wRate,
			wInterestAmount,
			emi.wOrgInterestAmount,
			wTtlPenalty,
			wChargePenalty,
			wRealPenalty,
			wRealInterestAmount,
			wConfrimInterestAmount,
			wConfrimPenalty,
			emi.wPenaltyID,
			emi.wRemark,
			emi.wStatus,
			uu.wCName as wUpdByCName,
			emi.wUpdDt		
		FROM eMonthlyInterest  as emi
		inner join 
			cteAllCapitalTran as ect on emi.wCapitalTranRID=ect.RowID
		left join 
			mCompany mcp on ect.wCompNo = mcp.wCompNo
		inner join
			mAgent ag on ag.wAgentCodeIn = emi.wAgentCodeIn
		left join
			mCustomer mc on ect.wCustomerRid=mc.RowID
		left outer join
			dbo.mUsr as uu on emi.wUpdBy = uu.RowID
		inner join
				mCompanyLineGrp as mclg on mclg.wCompNo = ect.wCompNo AND mclg.wCageCodeIn = ect.wCageCodeIn and mclg.wLineGrp=@pLineGrp
		inner join
				mCompanyLineGrp as mclgt on mclgt.wCompNo = ect.wCompNo AND mclgt.wCageCodeIn = mclgt.wCageCodeIn and mclgt.wLineGrp=''
		LEFT JOIN 
				dbo.mCage AS mc2 ON mc2.wCageCodeIn = ect.wCageCodeIn
		WHERE 
			 emi.wYearMth=@sYearMth--(Convert(Date,emi.wInterestDate) =@sDate)
		and 
			Convert(Date, DateAdd (MM ,1,ect.wOrgDate)) <= @sDate
		and
			(emi.wStatus=@pStatus or (@pStatus='I' and emi.wStatus='S'))
		and 
			(@pCompNo=0 or ect.wCompNo=@pCompNo)
		and
			(@pCageCodeIn = '' or ect.wCageCodeIn = @pCageCodeIn)
		and 
			(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
		and 
			(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
		and 
			(
				(	@pLineGrp =''
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
					--and 
					--	mclg.wLineGrp=''
				)
			or
				(	@pLineGrp !=''
					and 
						--Exclude Mix Counter LineGrp
						(ISNULL(mclg.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
							Or ISNULL(mclg.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%')
					--and 
					--	mclg.wLineGrp=@pLineGrp
				)
			)
		and 
			((@pLineGrp = '' AND ag.wAgentCodeIn = @sEmployeeAgentCodeIn) 
				or (ag.wLineGrp = @pLineGrp Or ag.wViewGrp=@pLineGrp))
		and 
			(@pLocationGrp = '' or mcp.wLocationGrp = @pLocationGrp)
		AND 
			(ISNULL(@pAgentCodeIn,'') = '' OR emi.wAgentCodeIn = @pAgentCodeIn)
		AND (@pCageCodeIn = '' OR ect.wCageCodeIn = @pCageCodeIn)
	END	

	;WITH tResult AS (
		SELECT 
			RowID,
			wCapitalTranRID,
			wAgentCodeIn,
			wAgentCode,
			wAgentCode_Display,
			wAgentCName,
			wCustomerRid,
			wCurrCode,
			wCustCName,
			wCompName,
			tct.wCageCodeIn,
			tct.wCageName,
			tct.wCounter,
			wRefNo,
			wOrgDate, 
			wInterestDate,
			wCapitalAmount,  
			wRate,
			wInterestAmount,
			tct.wOrgInterestAmount,
			wTtlPenalty,
			wChargePenalty,
			wRealPenalty,
			wRealInterestAmount,
			wConfrimInterestAmount,
			wConfrimPenalty,
			wPenaltyID,
			wRemark,
			wStatus,
			wUpdByCName,
			wUpdDt		
		FROM #MonthlyInterestWorkList tct 
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
	--INTO 
	--#temp
		FROM tResult,tCount
		  ORDER BY wRefNo
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

	--EXEC tempdb.dbo.sp_help N'#temp';
	--drop table #temp


	IF OBJECT_ID('tempdb..#MonthlyInterestWorkList') IS NOT NULL
		DROP TABLE #MonthlyInterestWorkList

END


GO
