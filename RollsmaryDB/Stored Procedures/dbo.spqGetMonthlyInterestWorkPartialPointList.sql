SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetMonthlyInterestWorkPartialPointList] (
	/*
						
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, '2014-02-04 00:00:00','I',''				
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, '2014-03-01 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkList] 0,'mac01',  '2014-02-09 00:00:00','I','V'	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, 'mac01', '2014-11-21 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201503','I','Y',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201410','I',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201506','A','Y',''	
	*/
	@pCompNo INT,
	@pLocationGrp VARCHAR(15),
	@pYearMth VARCHAR(6),
	--@pShowInterestDay	NVARCHAR(1),--A= Show All Day 
	@pStatus VARCHAR(1), --A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息
	@pAction VARCHAR(1) = 'N', -- Y = ReGen Use 當時 Recode   N = Use MonthlyInterest Record
	--@pToHKDFxRate NUMERIC(12,6) = 0 ,
	@pLineGrp NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON;

	/* -- EDMX
	DECLARE @MonthlyInterestWorkList TABLE (
		RowID BIGINT,
		wCapitalTranRID BIGINT,
		wAgentCodeIn VARCHAR(18),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wCustomerRID BIGINT,
		wCurrCode NVARCHAR(5),
		wCustCName NVARCHAR(30),
		wCompNo INT,
		wCompName NVARCHAR(30),
		wRefNo NVARCHAR(15),
		wOrgDate DATETIME2, --存入日期
		wInterestDate DATETIME2, --派息日期
		wYearMth NVARCHAR(6),
		wCapitalAmount NUMERIC(18, 4), --本金
		wTtlCapitalAmount NUMERIC(18, 4), --總本金
		wTtlRolling NUMERIC(22, 4), --總轉碼
		wRate NUMERIC(7, 4), --息率
		wInterestAmount NUMERIC(18, 4), --派息
		wPoint NUMERIC(18, 4), --派積分
		wOrgPoint NUMERIC(18, 4), --派積分(原本貨幣)
		wOrgInterestAmount NUMERIC(18, 4), --原有息
		wTtlPenalty NUMERIC(18, 4), --罸息
		wChargePenalty NUMERIC(18, 4), --扣減罸息
		wOrgChargePenalty NUMERIC(18, 4), --扣減罸息(原本貨幣)
		wRealPenalty NUMERIC(18, 4), --尚餘罸息
		wRealInterestAmount NUMERIC(18, 4), --實出利息
		wConfrimInterestAmount NUMERIC(18, 4), --確認派息
		wConfrimPenalty NUMERIC(18, 4), --確認罸息
		wConfrimPoint NUMERIC(18, 4), --確認積分
		wPenaltyID BIGINT,
		wGuid VARCHAR(30),
		wRemark NVARCHAR(1000),
		wStatus NVARCHAR(1),
		wUpdByCName NVARCHAR(30),
		wUpdDt DATETIME2
		);

	SELECT *
	FROM @MonthlyInterestWorkList
	--*/

		-----------------------------------------------------------------------------------------------------	
	CREATE TABLE #MonthlyInterestWorkList (
		RowID BIGINT,
		wCapitalTranRID BIGINT,
		wAgentCodeIn varchar(14),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wCustomerRID BIGINT,
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wCustCName NVARCHAR(30),
		wCompNo INT,
		wCompName NVARCHAR(30),
		--wMonthlyInterestDay		NVARCHAR(1),	--是否派息日
		wRefNo VARCHAR(15),
		wOrgDate DATETIME2, --存入日期
		wInterestDate DATETIME2, --派息日期
		wYearMth VARCHAR(6),
		wCapitalAmount NUMERIC(18, 4), --本金
		wTtlCapitalAmount NUMERIC(18, 4), --總本金
		wTtlRolling NUMERIC(22, 4), --總轉碼
		wRate NUMERIC(7, 4), --息率
		wInterestAmount NUMERIC(18, 4), --派息
		wPoint NUMERIC(18, 4), --派積分
		wOrgPoint NUMERIC(18, 4), --派積分(原本貨幣)
		wOrgInterestAmount NUMERIC(18, 4), --原有息
		wTtlPenalty NUMERIC(18, 4), --罸息
		wChargePenalty NUMERIC(18, 4), --扣減罸息
		wOrgChargePenalty NUMERIC(18, 4), --扣減罸息(原本貨幣)
		wRealPenalty NUMERIC(18, 4), --尚餘罸息
		wRealInterestAmount NUMERIC(18, 4), --實出利息
		wConfrimInterestAmount NUMERIC(18, 4), --確認派息
		wConfrimPenalty NUMERIC(18, 4), --確認罸息
		wConfrimPoint NUMERIC(18,4),
		wPenaltyID BIGINT,
		wRemark NVARCHAR(1000),
		wGuid VARCHAR(30),
		wIsPaidInterestOnly VARCHAR(1),  -- 全利息(not 9+1)
		wStatus VARCHAR(1),
		wUpdByCName NVARCHAR(30),
		wUpdDt DATETIME2
		);

	CREATE table #sTmpIOUPenaltyList (
		wAgentCodeIn varchar(14),
		wPenalty NUMERIC(18,4)
    );
	CREATE CLUSTERED INDEX idx_tmp_taAgentOverDue ON #sTmpIOUPenaltyList(wAgentCodeIn)	

	CREATE table #sTmpAgentList_PaidInterestOnly (
		wAgentCodeIn varchar(14)
    );
	
	--------------------------------------------------------------
	-- 全利息Agent
	Insert into #sTmpAgentList_PaidInterestOnly (wAgentCodeIn)
		Select wAgentCodeIn 
			From mAgent Where wType IN ('AGENT','STORE') And 
					(wAgentCode_Old In (N'GG68B', N'ZZ12830', N'AA414', N'RR1', N'力1', N'文協1',N'AA2928',N'AA9899',N'回3',N'AK966',N'AW68',N'MM8') 
					 Or wAgentCode In (N'GG68B', N'ZZ12830', N'AA414', N'RR1', N'力1', N'文協1',N'AA2928',N'AA9899',N'回3',N'AK966',N'AW68',N'MM8'))

	--------------------------------------------------------------
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sEmployeeAgentCodeIn  varchar(14) 
	select @sEmployeeAgentCodeIn = wAgentCodeIn from mAgent where wLineGrp='Z' And wShareGrp='ZZS' And wAgentCode_Old='ZZS1' And wType ='AGENT' AND wStatus = 'A'

	DECLARE @sMoneyRate AS NUMERIC(18,4)= 0.9
	DECLARE @sShareRate AS NUMERIC(18,4)= 0.1
	
	DECLARE @sToHKDFxRate NUMERIC(12,6) =0
	 SELECT @sToHKDFxRate = wFxRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) WHERE wCurr = 'CNY' AND wToCurr = 'HKD'

	EXEC [util].[RecalAgentBalRollingMth]
	@pYearMth = @pYearMth,
	@pReturnDiffRecord = 'N',
	@pUpdate = N'Y'

	-- 
	IF @pCompNo = 0
	BEGIN
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	END
	ELSE
	BEGIN
		SET @sDefaultMainCompNo = @pCompNo
	END

	DECLARE @sDate DATE
	DECLARE @sFirstDate DATE

	SET @sDate = DATEADD(DAY, - 1, DATEADD(MM,1,LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01'))
	SET @sFirstDate =  LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01'

	
	----
	IF (
			@pStatus = 'A'
			OR @pStatus = 'I'
			)
	BEGIN

		-- GET 尚餘罸息
		INSERT INTO #sTmpIOUPenaltyList
		SELECT ip.wAgentCodeIn,
			convert(NUMERIC(18, 4), isnull(sum(ip.wCurPenaltyHKD), 0) - isnull(sum(ip.wTotSettleAmtHKD), 0)) AS wPenalty
		FROM eIOUPenalty ip
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = ip.wAgentCodeIn
		LEFT JOIN mCompany mc
			ON ip.wCompNo = mc.wCompNo
		WHERE ip.wActionType = ''
			AND ip.wDisable_Current != 1
			AND ip.wDisable_Permanent != 1
			AND (
				ip.wStatus = 'O'
				OR ip.wLastSettleDate IS NULL
				OR ip.wLastSettleDate > @sDate
				)
			AND (
				@pCompNo = 0
				OR ip.wCompNo = @pCompNo
				)
			AND (ip.wMType = 'IOU')
			AND (
				@pLineGrp = ''
				OR ag.wLineGrp = @pLineGrp
				)
			--AND (
			--	@pLocationGrp = ''
			--	OR mc.wLocationGrp = @pLocationGrp
			--	)
		GROUP BY ip.wAgentCodeIn
		HAVING (isnull(SUM(ip.wCurPenaltyHKD), 0) - isnull(SUM(ip.wTotSettleAmtHKD), 0)) <> 0
		

		;WITH cteCapital AS (
			SELECT * 
			FROM eCapitalTran ect
				WHERE ect.wType = 'M'
					AND ect.wTranType = 'CS'
					AND (
						ect.wStatus = 'O'
						OR Convert(DATE, ect.wLastSettleDate) >= @sDate
						)
					AND (
						Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sDate)
						)
					AND ect.wRefNo NOT IN (SELECT wRefNo 
											FROM dbo.eCapitalTran ect2 WHERE 
												ect2.wType = 'M'
											AND 
												ect2.wTranType = 'CS'
											AND 
											 (
												ect.wStatus = 'O'
												OR Convert(DATE, ect.wLastSettleDate) >= @sDate
											)
											AND
												Convert(DATE, ect2.wCurDateTime) >= @sDate
											AND 
												ISNULL(ect2.wLinkRefNo ,'')!=''
											)
					AND ( ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY') -- only hkd, have cny later but rollex have not handle now 20150928
		
		)
		--GET 尚未派月息記錄
		INSERT INTO #MonthlyInterestWorkList
		(
			RowID ,
			wCapitalTranRID ,
			wAgentCodeIn ,
			wAgentCode ,
			wAgentCName,
			wAgentCode_Display,
			wCustomerRID ,
			wCurrCode,
			wFxRate,
			wCustCName ,
			wCompNo,
			wCompName,
			--wMonthlyInterestDay		NVARCHAR(1),	--是否派息日
			wRefNo,
			wOrgDate,
			wInterestDate, --派息日期
			wYearMth,
			wCapitalAmount,
			wTtlCapitalAmount,
			wTtlRolling,
			wRate,
			wOrgInterestAmount,
			wTtlPenalty,
			wChargePenalty,
			wRealPenalty,
			wRealInterestAmount,
			wConfrimInterestAmount,
			wConfrimPenalty,
			wConfrimPoint,
			wPenaltyID,
			wRemark,
			wGuid,
			wIsPaidInterestOnly,
			wStatus,
			wUpdByCName,
			wUpdDt
		)
		SELECT isnull(emi.RowID, - 1) AS RowID,
			ect.RowID AS wCapitalTranRID,
			ag.wAgentCodeIn,
			ag.wAgentCode,
			wAgentCode_Display,
			ag.wCName AS wAgentCName,
			ect.wCustomerRid,
			ect.wCurrCode,
			CASE WHEN ect.wCurrCode = 'HKD' THEN 1 ELSE @sToHKDFxRate END,
			mc.wCustCName,
			ect.wCompNo,
			wCompName =mcp.wCName ,
			ect.wRefNo,
			ect.wOrgDate,
			wInterestDate =
			CASE WHEN
				--IF @sDate = 1 號 ,就拿番大過上一個月最後一天的月息單出來 example: 月息單日期是 31/1 二月份的月息 會於 1/3 顯示
				DAY(@sDate)=1 and DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@sDate)) and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),DATEADD(DD,-1,@sDate)), Convert(Date,ect.wOrgDate)) = DATEADD(DD,-1,@sDate)  
			THEN
				CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))),101)
			WHEN 
				--If 該月只有28號, 就不顯示存款日期是29 以後的單出來 只顯示到28號
				DAY(ect.wOrgDate)>DAY(@sDate)
			THEN	
				DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))
			ELSE
				DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))
			END 
			 ,
			wYearMth = @pYearMth,
			wCapitalAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), ect.wAmount) ELSE emi.wCapitalAmount END,
			wTtlCapitalAmount =CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN   ttlect.wTtlCapital ELSE emi.wTtlCapitalAmount END ,
			wTtlRolling = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN  ISNULL(eRollSum.wRolling,0) ELSE emi.wTtlRolling END,
			ect.wRate,
			--Convert(NUMERIC(18,4),isnull(ect.wAmount,0) * (isnull(ect.wRate,0)/100)) as wInterestAmount,
			
			wOrgInterestAmount = 
			CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 

				CASE WHEN @pYearMth = '201502' THEN 
					CASE WHEN CONVERT(DATE, ect.wOrgDate) <= '2015-01-31'
						THEN Convert(NUMERIC(18, 4), ect.wAmount) * (ect.wRate/100) /  (DATEDIFF(DAY,@sFirstDate ,@sDate)+ 1) *	
																															(DATEDIFF(DAY,
																															CASE WHEN
																																--IF @sDate = 1 號 ,就拿番大過上一個月最後一天的月息單出來 example: 月息單日期是 31/1 二月份的月息 會於 1/3 顯示
																																DAY(@sDate)=1 and DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@sDate)) and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),DATEADD(DD,-1,@sDate)), Convert(Date,ect.wOrgDate)) = DATEADD(DD,-1,@sDate)  
																															THEN
																																CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))),101)
																															WHEN 
																																--If 該月只有28號, 就不顯示存款日期是29 以後的單出來 只顯示到28號
																																DAY(ect.wOrgDate)>DAY(@sDate)
																															THEN	
																																DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))
																															ELSE
																																DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))
																															END 
																															,@sDate) + 1)		
						ELSE 
							--當月新增月息
							CASE WHEN CAST(YEAR(ect.wOrgDate) as NVARCHAR(4)) +  RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, ect.wOrgDate)),2 ) = @pYearMth THEN
								 ect.wAmount * (ect.wRate /100) / (DATEDIFF(DAY,@sFirstDate ,@sDate) + 1)  * (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sDate) + 1 )
							ELSE 
								
								ect.wAmount * (ect.wRate /100) /  (DATEDIFF(DAY,@sFirstDate ,@sDate)+ 1) *	
																											(DATEDIFF(DAY,
																												CASE WHEN
																												--IF @sDate = 1 號 ,就拿番大過上一個月最後一天的月息單出來 example: 月息單日期是 31/1 二月份的月息 會於 1/3 顯示
																													DAY(@sDate)=1 and DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@sDate)) and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),DATEADD(DD,-1,@sDate)), Convert(Date,ect.wOrgDate)) = DATEADD(DD,-1,@sDate)  
																												THEN
																													CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))),101)
																												WHEN 
																												--If 該月只有28號, 就不顯示存款日期是29 以後的單出來 只顯示到28號
																													DAY(ect.wOrgDate)>DAY(@sDate)
																												THEN	
																													DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))
																												ELSE
																													DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))
																												END 
																												,@sDate) + 1)		
							END

						END 
				ELSE 
					CASE WHEN CONVERT(DATE, ect.wOrgDate) <= '2015-01-31'  
					THEN Convert(NUMERIC(18, 4), ect.wAmount) * (ect.wRate/100)
					ELSE 
						--當月新增月息
						CASE WHEN CAST(YEAR(ect.wOrgDate) as NVARCHAR(4)) +  RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, ect.wOrgDate)),2 ) = @pYearMth THEN
							ect.wAmount * (ect.wRate /100) / (DATEDIFF(DAY,@sFirstDate ,@sDate) + 1)  * (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sDate) + 1)  
						ELSE 
							ect.wAmount * (ect.wRate /100 )
						END

					END 
				END
			ELSE emi.wOrgInterestAmount END ,
			 CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), isnull(wPenalty, 0)) ELSE emi.wTtlPenalty END  AS wTtlPenalty,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y'  THEN Convert(NUMERIC(18, 4), 0) ELSE emi.wChargePenalty END AS wChargePenalty,
			Convert(NUMERIC(18, 4), 0) AS wRealPenalty,
			Convert(NUMERIC(18, 4), 0) AS wRealInterestAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN  Convert(NUMERIC(18, 4), 0) ELSE emi.wConfrimInterestAmount  END AS wConfrimInterestAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimPenalty END AS wConfrimPenalty,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimPoint END AS wConfrimPoint,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN 0 ELSE  emi.wPenaltyID  END AS wPenaltyID,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN '' ELSE emi.wRemark END AS wRemark,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN '' ELSE emi.wGuid END AS wGuid,
			(CASE WHEN pio.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END) AS wIsPaidInterestOnly,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN 'N' ELSE emi.wStatus END AS wStatus,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN NULL ELSE uu.wCName END AS wUpdByCName,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN NULL ELSE emi.wUpdDt END AS wUpdDt
		FROM cteCapital ect
		LEFT JOIN mCustomer mc
			ON ect.wCustomerRid = mc.RowID
		LEFT JOIN mCompany mcp
			ON ect.wCompNo = mcp.wCompNo
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = ect.wAgentCodeIn
		LEFT JOIN #sTmpAgentList_PaidInterestOnly pio
			ON pio.wAgentCodeIn = ect.wAgentCodeIn
		LEFT JOIN #sTmpIOUPenaltyList tioupl
			ON ect.wAgentCodeIn = tioupl.wAgentCodeIn
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wAmount * CASE WHEN wCurrCode = 'HKD' THEN 1 ELSE @sToHKDFxRate END) AS wTtlCapital
			FROM cteCapital ect
			GROUP BY ect.wAgentCodeIn
			) ttlect
			ON ect.wAgentCodeIn = ttlect.wAgentCodeIn
		LEFT JOIN (
				SELECT wAgentCodeIn = wLvlAgentCodeIn ,
				SUM(mabrm.wRollingHKD - mabrm.wRollingBPlayHKD) AS wRolling
			FROM 
			(
				SELECT ect.wAgentCodeIn
				FROM cteCapital ect
				GROUP BY ect.wAgentCodeIn

				) haveCapital

				INNER JOIN ( SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE (wEffectYearMth <= @pYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @pYearMth)) )mal

				ON mal.wLvlAgentCodeIn = haveCapital.wAgentCodeIn
				INNER JOIN mAgentBalRollingMth mabrm
				ON mal.wAgentCodeIn = mabrm.wAgentCodeIn
			
				WHERE mabrm.wYearMth = @pYearMth
				GROUP BY mal.wLvlAgentCodeIn
			) eRollSum
			ON  ect.wAgentCodeIn = eRollSum.wAgentCodeIn
		INNER JOIN mCompanyLineGrp AS mclg
			ON mclg.wCompNo = ect.wCompNo
				AND mclg.wLineGrp = @pLineGrp
		INNER JOIN mCompanyLineGrp AS mclgt
			ON mclgt.wCompNo = ect.wCompNo
				AND mclgt.wLineGrp = ''
		LEFT JOIN eMonthlyInterest AS emi
			ON ect.RowID = emi.wCapitalTranRID
				AND emi.wYearMth = @pYearMth
				AND emi.wStatus = 'A'
		LEFT OUTER JOIN dbo.mUsr AS uu
			ON emi.wUpdBy = uu.RowID
		WHERE (
				@pCompNo = 0
				OR ect.wCompNo = @pCompNo
				)
			AND ect.RowID NOT IN (
				SELECT wCapitalTranRID
				FROM eMonthlyInterest
				WHERE wStatus = 'S'
					AND wYearMth = @pYearMth
				)
			--AND Convert(DATE, DateAdd(MM, 1, ect.wOrgDate)) <= @sDate
			AND ag.wAgentCodeIn != @sEmployeeAgentCodeIn
			AND (
				mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				mclgt.wEffectYearMth <= @pYearMth
				AND (
					mclgt.wExpireYearMth = ''
					OR mclgt.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				(
					@pLineGrp = ''
					AND ISNULL(mclg.wCounterExcludeLineGrp, '') NOT LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
					AND ISNULL(mclg.wCounterExcludeLineGrp, '') NOT LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					--and 
					--	mclg.wLineGrp=''
					)
				OR (
					@pLineGrp != ''
					AND
					--Exclude Mix Counter LineGrp
					(ISNULL(mclgt.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
						Or ISNULL(mclgt.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					)
					--and 
					--	mclg.wLineGrp=@pLineGrp
					)
				)
			AND (
				@pLineGrp = ''
				OR (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp)
				)
			--AND (
			--	@pLocationGrp = ''
			--	OR mcp.wLocationGrp = @pLocationGrp
			--	)

		--SELECT * FROM #MonthlyInterestWorkList ORDER BY wRefNo
		--DELETE
		--FROM #MonthlyInterestWorkList
		--WHERE CAST(YEAR(wInterestDate) as NVARCHAR(4)) +  RIGHT ('0'+convert(NVARCHAR(2), DATEPART(mm, wInterestDate)),2 ) != @pYearMth

		UPDATE tmi
		SET
		    wInterestDate = @sDate,
			wInterestAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
									CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
										tmi.wOrgInterestAmount
									ELSE
											CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And wIsPaidInterestOnly='N') THEN 
												tmi.wOrgInterestAmount * @sMoneyRate
											ELSE 
												tmi.wOrgInterestAmount
											END
									END
								ELSE 
									
									emi.wInterestAmount
								END,
			wOrgPoint = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
									CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
										0
									ELSE
											CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And wIsPaidInterestOnly='N') THEN
												tmi.wOrgInterestAmount * @sShareRate
											ELSE 
												0
											END
									END
								ELSE 
									
									emi.wOrgPoint
								END,
			wPoint = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
									CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
										0
									ELSE
											CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And wIsPaidInterestOnly='N') THEN
												tmi.wOrgInterestAmount * @sShareRate * tmi.wFxRate
											ELSE 
												0
											END
									END
								ELSE 
									
									emi.wPoint
								END




		FROM #MonthlyInterestWorkList tmi
		LEFT JOIN eMonthlyInterest AS emi
			ON tmi.RowID = emi.wCapitalTranRID

		--計萛每張月息單的實出月息及所扣罸息
		DECLARE @stmpPenalty AS NUMERIC(18, 4),
			@sCapitalTranRID AS BIGINT,
			@sAgentCodeIn AS varchar(18),
			@sInterestAmount AS NUMERIC(18, 4),
			--@sMonthlyInterestDay	as NVARCHAR(1),
			--Update Field
			@sRealInterestAmount AS NUMERIC(18, 4),
			@sChargePenalty AS NUMERIC(18, 4),
			@sRealPenalty AS NUMERIC(18, 4)

		DECLARE cuCapitalTran CURSOR FORWARD_ONLY
		FOR
		SELECT wCapitalTranRID,
			wAgentCodeIn,
			wInterestAmount * wFxRate
		FROM #MonthlyInterestWorkList
		ORDER BY wAgentCodeIn,
			wOrgDate

		OPEN cuCapitalTran

		FETCH NEXT
		FROM cuCapitalTran
		INTO @sCapitalTranRID,
			@sAgentCodeIn,
			@sInterestAmount

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @stmpPenalty = 0

			SELECT @stmpPenalty = wPenalty
			FROM #sTmpIOUPenaltyList
			WHERE wAgentCodeIn = @sAgentCodeIn

			SET @sRealInterestAmount = @sInterestAmount - @stmpPenalty

			IF @sRealInterestAmount <= 0
			BEGIN
				SET @sChargePenalty = @sInterestAmount
				SET @sRealPenalty = @sRealInterestAmount * - 1
				SET @sRealInterestAmount = 0
			END
			ELSE
			BEGIN
				SET @sChargePenalty = @stmpPenalty
				SET @sRealPenalty = 0
			END

			UPDATE #sTmpIOUPenaltyList
			SET wPenalty = @sRealPenalty
			WHERE wAgentCodeIn = @sAgentCodeIn

			UPDATE #MonthlyInterestWorkList
			SET wChargePenalty = @sChargePenalty,
				wRealPenalty = @sRealPenalty,
				wRealInterestAmount = @sRealInterestAmount / wFxRate
			WHERE wCapitalTranRID = @sCapitalTranRID

			FETCH NEXT
			FROM cuCapitalTran
			INTO @sCapitalTranRID,
				@sAgentCodeIn,
				@sInterestAmount
		END

		CLOSE cuCapitalTran

		DEALLOCATE cuCapitalTran

		--Update 實際罸息及實際月息 到
		UPDATE #MonthlyInterestWorkList
		SET wConfrimInterestAmount = wRealInterestAmount,
			wConfrimPenalty = wChargePenalty,
			wOrgChargePenalty = wChargePenalty / wFxRate,
			wStatus = 'A',
			wConfrimPoint = wPoint
		WHERE wStatus = 'N'
	END

	IF @pStatus != 'A'
	BEGIN
		INSERT INTO #MonthlyInterestWorkList
		SELECT RowID = emi.RowID,
			wCapitalTranRID = emi.wCapitalTranRID,
			wAgentCodeIn = emi.wAgentCodeIn,
			wAgentCode = ag.wAgentCode,
			wAgentCode_Display =ag.wAgentCode_Display,
			wAgentCName =ag.wCName,
			wCustomerRid = emi.wCustomerRid,
			wCurrCode =emi.wCurrCode,
			wFxRate = emi.wFxRate,
			wCustCName = mc.wCustCName,
			wCompNo =ect.wCompNo,
			wCompName = mcp.wCName ,
			wRefNo = emi.wRefNo,
			wOrgDate = emi.wDepositDateTime,
			wInterestDate = wInterestDate,
			wYearMth = emi.wYearMth,
			wCapitalAmount = wCapitalAmount,
			wTtlCapitalAmount = emi.wTtlCapitalAmount,
			wTtlRolling = emi.wTtlRolling,
			wRate = emi.wRate,
			wInterestAmount = wInterestAmount,
			wPoint = emi.wPoint,
			wOrgPoint = emi.wOrgPoint,
			wOrgInterestAmount = wOrgInterestAmount,
			wTtlPenalty = emi.wTtlPenalty,
			wOrgChargePenalty = wOrgChargePenalty,
			wChargePenalty = wChargePenalty,
			wRealPenalty = wRealPenalty,
			wRealInterestAmount = wRealInterestAmount,
			wConfrimInterestAmount = wConfrimInterestAmount,
			wConfrimPenalty = wConfrimPenalty,
			wConfrimPoint = wConfrimPoint,
			wPenaltyID = emi.wPenaltyID,
			wRemark = emi.wRemark,
			wGuid = emi.wGuid,
			wIsPaidInterestOnly = 'N',
			wStatus = emi.wStatus,
			wUpdByCName = uu.wCName,
			wUpdDt = emi.wUpdDt
		FROM eMonthlyInterest AS emi
		INNER JOIN eCapitalTran AS ect
			ON emi.wCapitalTranRID = ect.RowID
		LEFT JOIN mCompany mcp
			ON ect.wCompNo = mcp.wCompNo
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = emi.wAgentCodeIn
		LEFT JOIN mCustomer mc
			ON ect.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu
			ON emi.wUpdBy = uu.RowID
		INNER JOIN mCompanyLineGrp AS mclg
			ON mclg.wCompNo = ect.wCompNo
				AND mclg.wLineGrp = @pLineGrp
		INNER JOIN mCompanyLineGrp AS mclgt
			ON mclgt.wCompNo = ect.wCompNo
				AND mclgt.wLineGrp = ''
		WHERE  emi.wYearMth = @pYearMth
			AND (
				emi.wStatus = @pStatus
				OR (
					@pStatus = 'I'
					AND emi.wStatus = 'S'
					)
				)
			AND ag.wAgentCodeIn != @sEmployeeAgentCodeIn
			AND (
				@pCompNo = 0
				OR ect.wCompNo = @pCompNo
				)
			AND (
				mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				mclgt.wEffectYearMth <= @pYearMth
				AND (
					mclgt.wExpireYearMth = ''
					OR mclgt.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				(
					@pLineGrp = ''
					AND ISNULL(mclg.wCounterExcludeLineGrp, '') NOT LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
					AND ISNULL(mclg.wCounterExcludeLineGrp, '') NOT LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					--and 
					--	mclg.wLineGrp=''
					)
				OR (
					@pLineGrp != ''
					AND
					--Exclude Mix Counter LineGrp
					(ISNULL(mclg.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
						Or ISNULL(mclg.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					)
					--and 
					--	mclg.wLineGrp=@pLineGrp
					)
				)
			AND (
				@pLineGrp = ''
				OR (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp)
				)
			AND (
				@pLocationGrp = ''
				OR mcp.wLocationGrp = @pLocationGrp
				)
	END
	IF (@pYearMth < '201502') BEGIN 
		DELETE #MonthlyInterestWorkList
	END
	SELECT RowID,
		wCapitalTranRID,
		wAgentCodeIn,
		wAgentCode,
		wAgentCode_Display,
		wAgentCName,
		wCustomerRid,
		tct.wCompNo,
		wCurrCode,
		wFxRate,
		wCustCName,
		wCompName,
		wRefNo,
		wOrgDate,
		wInterestDate,
		wYearMth,
		wCapitalAmount,
		wRate,
		wInterestAmount,
		wOrgPoint,
		wPoint,
		tct.wOrgInterestAmount,
		wTtlRolling,
		wTtlCapitalAmount,
		wTtlPenalty,
		wOrgChargePenalty,
		wChargePenalty,
		wRealPenalty,
		wRealInterestAmount,
		wConfrimInterestAmount,
		wConfrimPenalty,
		wConfrimPoint,
		wPenaltyID,
		wGuid,
		wRemark,
		wStatus,
		wUpdByCName,
		wUpdDt
	FROM #MonthlyInterestWorkList tct
--	WHERE tct.wAgentCodeIn='1000010226'
	ORDER BY wRefNo
		IF OBJECT_ID('tempdb..#MonthlyInterestWorkList') IS NOT NULL
			DROP TABLE #MonthlyInterestWorkList
END


GO
