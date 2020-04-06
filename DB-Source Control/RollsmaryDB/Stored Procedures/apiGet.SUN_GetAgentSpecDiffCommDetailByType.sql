SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSpecDiffCommDetailByType]
(
/*
	OP#21934 Feature [一熊API] M特批佣金差額明細
	1.18 GetAgent Spec Diff Comm Detail By Type
	exec [apiGet].[SUN_GetAgentSpecDiffCommDetailByType]  '2100040755','',''

	2018-09-30
	API 根據pYearMth分兩個情況?
	1.已經結算, 佣差 = 本月 +  上月的HOLD_COMM (FROM dbo.eSettleTranIOUSpecialComm )
	2.未結算, 佣差 = 本月Rolling算出來的佣差(批額, IOU,公U的Rolling) +  上月的HOLD_COMM(已經還款&未過期)
*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pYearMth		VARCHAR(6) = ''--@pYearMth不輸入即返回全部月份的"M特批佣金"
)
AS
BEGIN
	SET NOCOUNT ON;
	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
		wIOUType_TT				VARCHAR(50),						-- wIOUType Translate Type
    	wIOUType				VARCHAR(1),							-- I: 普通借貸, F:海外, O:營運
		wCurDateTime			DATETIME2(7),						-- 借貸日期
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(30),						-- 戶口姓名
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
		wCurrCode				VARCHAR(3),							-- 貨幣
		wAmt					NUMERIC(18,4) default 0,			-- 金額
		wDiffAmount   NUMERIC(18, 4) DEFAULT 0,          --  OP#21412 UI加上M特批佣差
		wTranType_TT			VARCHAR(50),						-- wTranType Translate Type
		wTranType				VARCHAR(5) not null,				-- S:股本 I:IOU CI:公司 IOU
		wRefNo					VARCHAR(15) not null,
		wCreditDay				INT not null,
		wDayPassed				INT not null,
		wBorrower				NVARCHAR(30) not null,
		wOutstanding			NUMERIC(18,4) not null,
		wCompNo_TT				VARCHAR(50),						--	wCompNo Translate Type
		wCompNo					INT not null,
		wCompCName				NVARCHAR(20) not null,
		wUpdByCName				NVARCHAR(20) not null,
		wIsExpired				CHAR(1) not null,		
		wPenalty				NUMERIC(18,4) not null,						-- 罰息
		wRemark					VARCHAR(500)
	);
	select * from @sRtnLst
	return
	--*/

	CREATE TABLE #sRefNoLst (
	   wRefNo VARCHAR(15)

	);

	CREATE TABLE #sRtnLst (
		wIOUType_TT				VARCHAR(50),						-- wIOUType Translate Type
    	wIOUType				VARCHAR(1),							-- I: 普通借貸, F:海外, O:營運
		wCurDateTime			DATETIME2(7),						-- 借貸日期
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(30),						-- 戶口姓名
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
		wCurrCode				VARCHAR(3),							-- 貨幣
		wAmt					NUMERIC(18,4) default 0,			-- 金額
		wDiffAmount				NUMERIC(18, 4) DEFAULT 0,          --  OP#21412 UI加上M特批佣差
		wTranType_TT			VARCHAR(50),						-- wTranType Translate Type
		wTranType				VARCHAR(5)  ,				-- S:股本 I:IOU CI:公司 IOU
		wRefNo					VARCHAR(15)  ,
		wCreditDay				INT ,
		wDayPassed				INT ,
		wBorrower				NVARCHAR(30),
		wOutstanding			NUMERIC(18,4) ,
		wCompNo_TT				VARCHAR(50),						--	wCompNo Translate Type
		wCompNo					INT,
		wCompCName				NVARCHAR(20)  ,
		wUpdByCName				NVARCHAR(20)  ,
		wIsExpired				CHAR(1)  ,		
		wPenalty				NUMERIC(18,4)  ,						-- 罰息
		wRemark					NVARCHAR(500)
	);

	--2018-10-25 未月結的, 改为 从[spq].[GetCommRateV2_Settlement] 取佣金
	CREATE table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
		wCageCodeIn VARCHAR(14), 
    	wRollTypeCode varchar(10) ,
		wPlayType varchar (10) ,
		wChipCode varchar (10) ,
		wCurrCode varchar (3) ,
		wAgentCodeIn varchar(14) ,
		wLvlAgentCodeIn varchar(14) ,
		wCommRate NUMERIC(18,6) default 0,
		wCommRate_IOUSpecial NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1),
		wType varchar(1)  default ''  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );

	SET @pYearMth = ISNULL(@pYearMth,'');

    DECLARE
    	@sAgentCodeIn varchar(14)
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate DATETIME --用于計算Marker 單是否過期
	Declare @pYear varchar(4),@pMonth varchar(2);

	DECLARE --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	        @sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
		    @sBase INT = 10000,
	        @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
			@sCurDate DATE = CONVERT(date, GETDATE()) --2018-09-05 加上Rolling過濾,只顯示本月的
	
	DECLARE
		@sIsSettled VARCHAR(1) = 'N',--Y/N   Y: dbo.eSettleTranIOUSpecialComm 取本月;N:則按Rolling算本月, 			
	    @sLastMonDay DATE,--
		@sLastMonYearMth VARCHAR(6);---上月

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end    

	 --2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
    SELECT @sYearMth = msp.wYear + msp.wMonth, @pYear = msp.wYear, @pMonth = msp.wMonth
    FROM dbo.mSettlePeriod msp WITH(NOLOCK)
    WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

	/*
	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	*/
	--######Testing purpose
	--SET @sYearMth = '201405';
	--set @pYear = '2014'
	--set @pMonth = '05'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	--SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')

	/*SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	*/

	SELECT wAgentCodeIn INTO #subAgentCodeIn FROM dbo.mAgentLevel ca WHERE ca.wLvlAgentCodeIn = @sAgentCodeIn AND ca.wExpireYearMth = ''
    --------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)



    /*2018-09-30
	 API 根據pYearMth分兩個情況?
		1.已經結算, 佣差 = 本月 +  上月的HOLD_COMM (FROM dbo.eSettleTranIOUSpecialComm )
		2.未結算, 佣差 = 本月Rolling算出來的佣差(批額, IOU,公U的Rolling) +  上月的HOLD_COMM(已經還款&未過期)
	*/
	--計算佣金差額
	

	--取得上月的月份
	SET @sLastMonDay = DATEADD( DAY,-1,@sYearMth + '01');
	SET @sLastMonYearMth = CONVERT(VARCHAR(6),DATEPART(YEAR,@sLastMonDay)) + RIGHT('0'+CONVERT(VARCHAR(2),DATEPART(MONTH,@sLastMonDay)),2);



	--Check是否月結
	IF EXISTS(SELECT 1 FROM dbo.eSettleTran AS s WHERE s.wAgentCodeIn = @pAgentCodeIn AND s.wYearMth = @sYearMth)
	BEGIN
	    SET @sIsSettled = 'Y';
	END

	SELECT @sIsDisableCheckStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
	SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';


	IF @sIsSettled = 'Y'
	BEGIN
		--已經月結,從dbo.eSettleTranIOUSpecialComm  取本月
		--1.已經結算, 佣差 = 本月 +  上月的HOLD_COMM (FROM dbo.eSettleTranIOUSpecialComm )		

		;WITH cteIOUSpecialComm AS (
		    --2018-10-30 跟Report API 去掉上月的
			/*
			--取得上月保留HOLD_COMM
			SELECT 	 esti.wIOURefNo,
						esti.wCurrCode,
						 SUM(esti.wSpecialComm) AS wSpecialComm
					FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
					WHERE 
						esti.wAgentCodeIn = @pAgentCodeIn
					AND 
						esti.wYearMth = @sLastMonYearMth
					AND 
						esti.wRecType = 'HOLD_COMM'
					GROUP BY esti.wIOURefNo, esti.wCurrCode	
		  UNION ALL
		  */
		  --本月
		  SELECT esti.wIOURefNo,
					 esti.wCurrCode,
					 SUM(esti.wSpecialComm) AS wSpecialComm
				FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
				WHERE 	
					esti.wAgentCodeIn = @pAgentCodeIn
				AND 
					esti.wYearMth = @sYearMth
				GROUP BY esti.wIOURefNo, esti.wCurrCode	

		),cteIOUSpecialCommSum AS (
			SELECT isc.wIOURefNo, isc.wCurrCode, SUM(wSpecialComm) AS wSpecialComm
				FROM cteIOUSpecialComm isc
				GROUP BY  isc.wIOURefNo,isc.wCurrCode
		)
		SELECT irda.wIOURefNo, irda.wCurrCode, irda.wSpecialComm
			INTO #sIOUSpecialCommSum
			FROM cteIOUSpecialCommSum AS irda


		--2018-11-05 為了跟API [apiGet].[SUN_GetAgentSpecDiffCommission Total的一致, dbo.eSettleTranIOUSpecialComm 取出的wIOURefNo都在#sRtnLst
		INSERT INTO #sRtnLst ( wIOUType_TT,
							   wIOUType,
							   wCurDateTime,
							   wAgentCodeIn,
							   wAgentCode,
							   wAgentCName,
							   wCurrCode_TT,
							   wCurrCode,
							   wAmt,
							   wTranType_TT,
							   wTranType,
							   wRefNo,
							   wCreditDay,
							   wDayPassed,
							   wBorrower,
							   wOutstanding,
							   wCompNo_TT,
							   wCompNo,
							   wIsExpired,
							   wPenalty,
							   wRemark,
								wCompCName,
							   wUpdByCName )

		SELECT rn.wIOUType_TT,
			   rn.wIOUType,
			   rn.wCurDateTime,
			   rn.wAgentCodeIn,
			   rn.wAgentCode,
			   rn.wAgentCName,
			   rn.wCurrCode_TT,
			   rn.wCurrCode,
			   rn.wAmt,
			   rn.wTranType_TT,
			   rn.wTranType,
			   rn.wRefNo,
			   rn.wCreditDay,
			   rn.wDayPassed,
			   rn.wBorrower,
			   rn.wOutstanding,
			   rn.wCompNo_TT,
			   rn.wCompNo,
			   rn.wIsExpired,
			   rn.wPenalty,
			   rn.wRemark,   
			   c.wCName as wCompCName, 
			   upd.wCName as wUpdByCName
		FROM
		(
			SELECT 
				'TT_IOU_TYPE' as wIOUType_TT,
				'I' AS wIOUType,
				e.wCurDateTime AS wCurDateTime,
				e.wAgentCodeIn AS wAgentCodeIn,
				ag.wAgentCode as wAgentCode,
				ag.wCName	as wAgentCName, 
				'TT_CURRENCY' AS wCurrCode_TT,
        		e.wCurrCode AS wCurrCode,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wAmt,
				'TT_TRAN_TYPE' as wTranType_TT,
				e.wTranType,
				e.wRefNo AS wRefNo,
				e.wCreditDay AS wCreditDay,
				DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
				isnull(mc.wCustCName,'') AS wBorrower,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
				'TT_COMPANY' as wCompNo_TT,
				e.wCompNo AS wCompNo,
				wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
				e.wUpdBy AS wUpdBy,
				e.wRemark AS wRemark,
				isnull(ioup.wPenalty,0) as wPenalty		
			FROM
        		eIOUTran e WITH (NOLOCK)
			INNER JOIN (SELECT wIOURefNo FROM  #sIOUSpecialCommSum r GROUP BY wIOURefNo) AS r ON e.wRefNo = r.wIOURefNo
			--為了跟API Total一致, 去掉了下面兩個Join
			-- INNER JOIN #sRefNoLst r ON e.wRefNo = r.wRefNo
			--INNER JOIN
    		--	#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN 
				mAgent ag with (nolock) on ag.wAgentCodeIn=e.wAgentCodeIn
			LEFT JOIN 
				mCustomer mc on e.wCustomerRid=mc.RowID
			LEFT JOIN 
				(select ip.wAgentCodeIn, 
					wRefNo, 
					sum(wCurPenalty - wTotSettleAmt) as wPenalty				
					from  
					eIOUPenalty ip
					INNER JOIN
    				#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
					where ip.wMType ='IOU'
						  and isnull(ip.wRefNo,'') !=''
						  and ip.wActionType = ''
				 		  and ip.wDisable_Current != 1 
						  and ip.wDisable_Permanent != 1 
						  and ip.wStatus = 'O'
					group by ip.wAgentCodeIn, wRefNo 
				) ioup on ioup.wRefNo =e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn  
			WHERE 
        		wTranType IN ('SO','IO','CIO','PO')
			--AND
			--	e.wStatus = 'O'
			AND
				(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
			/*為了保持跟Total的一致 
			AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
			AND (
				(
					e.wStatus = 'O'
					OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
					)			
				)
				*/
		) rn
		INNER JOIN
			mCompany c ON rn.wCompNo = c.wCompNo
		LEFT JOIN
			mUsr upd ON rn.wUpdBy = upd.RowID	
		ORDER BY 
			wIOUType, wCurDateTime DESC;


		UPDATE s
		SET s.wDiffAmount = irda.wSpecialComm
			FROM #sRtnLst s 
			INNER JOIN #sIOUSpecialCommSum AS irda ON s.wRefNo = irda.wIOURefNo AND s.wCurrCode = irda.wCurrCode;

	END
	ELSE
		BEGIN
		--2.未結算, 佣差 = 本月Rolling算出來的佣差(批額, IOU,公U的Rolling) +  上月的HOLD_COMM(已經還款&未過期)
		--取得上月保留HOLD_COMM(已經還款&未過期)
		---已還款是指eIOUTran.wStatus = 'C'

		    --2018-10-30 跟Report API 去掉上月的
			/*上月的
				;WITH cteLastMonHold AS (
					SELECT 
							esti.wIOURefNo,
							 esti.wCurrCode,
							 SUM(esti.wSpecialComm) AS wSpecialComm
						FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
						INNER JOIN dbo.eIOUTran iou ON esti.wIOURefNo = iou.wRefNo
						WHERE 	
							esti.wAgentCodeIn = @pAgentCodeIn
						AND 
							esti.wYearMth = @sLastMonYearMth
						AND 
							esti.wRecType = 'HOLD_COMM'
						AND iou.wTranType IN ('SO', 'IO', 'CIO')
						AND iou.wStatus = 'C' --已經還款
						AND  DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) >= @sCutOffDate --未過期
						GROUP BY esti.wIOURefNo,esti.wCurrCode	
				)
				 UPDATE s
						SET s.wDiffAmount = irda.wSpecialComm
						 FROM #sRtnLst s 
							INNER JOIN cteLastMonHold AS irda ON s.wRefNo = irda.wIOURefNo AND s.wCurrCode = irda.wCurrCode;
				*/

		--為了提高效率, 先取得RefNO

		 ;WITH cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran WITH(NOLOCK)  
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran WITH(NOLOCK) 
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, iou.wRefNo,
						iou.wCurDateTime,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
				WHERE  iou.wTranType IN ('SO', 'IO', 'CIO','PO')
				AND iou.wRollSource IN('CREDIT','CIO','IOU') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')
		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM dbo.mSettlePeriod WHERE (@sYearMth = '' OR wYear + wMonth = @sYearMth) --2018-10-31 Fix跟Main不一致
		),
		cteAllRollTranDtl AS(
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM dbo.eRollTranDtl WITH(NOLOCK) 
				WHERE  (@sYearMth = '' OR wYear + wMonth = @sYearMth)
				UNION ALL
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM arch.vwRollTranDtl WITH(NOLOCK) 
				WHERE (@sYearMth = '' OR wYear + wMonth = @sYearMth)
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode,iou.wCurDateTime,iou.wIsIOUOverdue
			FROM dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN 			
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				 cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
				 cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
		    WHERE rtdi.wRollTypeCode IN ('I','CI') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		)
		INSERT INTO #sRefNoLst ( wRefNo )	
		SELECT  r.wIOURefNo
			FROM cteRollTranDtlIOURatio AS r
			GROUP BY r.wIOURefNo;


		INSERT INTO #sRtnLst ( wIOUType_TT,
							   wIOUType,
							   wCurDateTime,
							   wAgentCodeIn,
							   wAgentCode,
							   wAgentCName,
							   wCurrCode_TT,
							   wCurrCode,
							   wAmt,
							   wTranType_TT,
							   wTranType,
							   wRefNo,
							   wCreditDay,
							   wDayPassed,
							   wBorrower,
							   wOutstanding,
							   wCompNo_TT,
							   wCompNo,
							   wIsExpired,
							   wPenalty,
							   wRemark,
								wCompCName,
							   wUpdByCName )

		SELECT rn.wIOUType_TT,
			   rn.wIOUType,
			   rn.wCurDateTime,
			   rn.wAgentCodeIn,
			   rn.wAgentCode,
			   rn.wAgentCName,
			   rn.wCurrCode_TT,
			   rn.wCurrCode,
			   rn.wAmt,
			   rn.wTranType_TT,
			   rn.wTranType,
			   rn.wRefNo,
			   rn.wCreditDay,
			   rn.wDayPassed,
			   rn.wBorrower,
			   rn.wOutstanding,
			   rn.wCompNo_TT,
			   rn.wCompNo,
			   rn.wIsExpired,
			   rn.wPenalty,
			   rn.wRemark,   
			   c.wCName as wCompCName, 
			   upd.wCName as wUpdByCName
		FROM
		(
			SELECT 
				'TT_IOU_TYPE' as wIOUType_TT,
				'I' AS wIOUType,
				e.wCurDateTime AS wCurDateTime,
				e.wAgentCodeIn AS wAgentCodeIn,
				ag.wAgentCode as wAgentCode,
				ag.wCName	as wAgentCName, 
				'TT_CURRENCY' AS wCurrCode_TT,
        		e.wCurrCode AS wCurrCode,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wAmt,
				'TT_TRAN_TYPE' as wTranType_TT,
				e.wTranType,
				e.wRefNo AS wRefNo,
				e.wCreditDay AS wCreditDay,
				DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
				isnull(mc.wCustCName,'') AS wBorrower,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
				'TT_COMPANY' as wCompNo_TT,
				e.wCompNo AS wCompNo,
				wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
				e.wUpdBy AS wUpdBy,
				e.wRemark AS wRemark,
				isnull(ioup.wPenalty,0) as wPenalty		
			FROM
        		eIOUTran e WITH (NOLOCK)
			INNER JOIN #sRefNoLst r ON e.wRefNo = r.wRefNo
			INNER JOIN
    			#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN 
				mAgent ag with (nolock) on ag.wAgentCodeIn=e.wAgentCodeIn
			LEFT JOIN 
				mCustomer mc on e.wCustomerRid=mc.RowID
			LEFT JOIN 
				(select ip.wAgentCodeIn, 
					wRefNo, 
					sum(wCurPenalty - wTotSettleAmt) as wPenalty				
					from  
					eIOUPenalty ip
					INNER JOIN
    				#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
					where ip.wMType ='IOU'
						  and isnull(ip.wRefNo,'') !=''
						  and ip.wActionType = ''
				 		  and ip.wDisable_Current != 1 
						  and ip.wDisable_Permanent != 1 
						  and ip.wStatus = 'O'
					group by ip.wAgentCodeIn, wRefNo 
				) ioup on ioup.wRefNo =e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn  
			WHERE 
        		wTranType IN ('SO','IO','CIO','PO')
			--AND
			--	e.wStatus = 'O'
			AND
				(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
			AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
			AND (
				(
					e.wStatus = 'O'
					OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
					)			
				)
			--and isnull(e.wBadDebt, 'N') = 'N'
			-- Special IOU
			--2018-09-19 16:39 因為Specail IOU沒有M特批佣金差,所以下面Code去掉
			/*
			UNION ALL
			SELECT 
				'TT_IOU_TYPE' as wIOUType_TT,
				(CASE WHEN e.wType = 'Y' THEN 'O' WHEN e.wType = 'F' THEN 'F' ELSE '' END) AS wIOUType,
				e.wCurDateTime AS wCurDateTime,
				e.wAgentCodeIn as wAgentCodeIn,
				ag.wAgentCode as wAgentCode,
				ag.wCName	as wAgentCName, 
				'TT_CURRENCY' as wCurrCode_TT,
				e.wCurrCode as wCurrCode,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wAmt,
				 'TT_TRAN_TYPE' as wTranType_TT,
				e.wTranType,
		 		e.wRefNo AS wRefNo,
				e.wCreditDay AS wCreditDay,
				DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
				isnull(mc.wCustCName,'') AS wBorrower,
				(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
				'TT_COMPANY' as wCompNo_TT,
				e.wCompNo AS wCompNo,
				wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
				e.wUpdBy AS wUpdBy,
				e.wRemark AS wRemark,
				isnull(ioup.wPenalty,0) as wPenalty		
			FROM
        		eSpecialIOUTran e WITH (NOLOCK)
			INNER JOIN
    			#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN 
				mAgent ag with (nolock) on ag.wAgentCodeIn=e.wAgentCodeIn 
			LEFT JOIN 
				mCustomer mc on e.wCustomerRid=mc.RowID
			LEFT JOIN 
				(select ip.wAgentCodeIn, 
					wRefNo, 
					sum(wCurPenalty - wTotSettleAmt) as wPenalty				
					from  
					eIOUPenalty ip
					INNER JOIN
    				#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
					where ip.wMType in ('Y', 'F')
						  and isnull(ip.wRefNo,'') !=''
						  and ip.wActionType = ''
						  and ip.wDisable_Current != 1 
						  and ip.wDisable_Permanent != 1 
						  and ip.wStatus = 'O'
					group by ip.wAgentCodeIn, wRefNo 
				) ioup on ioup.wRefNo =e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn
			WHERE
			
        		wTranType IN ('SO','IO','CIO') 
			AND 
				e.wType IN ('Y','F')
		   -- AND
		   -- 	wCheckOutDateTime IS NOT NULL
			--AND
		   -- 	e.wStatus = 'O'
			AND
				(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
			AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
			AND (
				(
					e.wStatus = 'O'
					OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
					)			
				)
			--and isnull(e.wBadDebt, 'N') = 'N'
			*/
		) rn
		INNER JOIN
			mCompany c ON rn.wCompNo = c.wCompNo
		LEFT JOIN
			mUsr upd ON rn.wUpdBy = upd.RowID	
		ORDER BY 
			wIOUType, wCurDateTime DESC;




		DECLARE @sTable VARCHAR(50),
					@sDateTime VARCHAR(20),
					@sUseArcheRollTran VARCHAR(1);

			SET @sTable = 'eRollTran';
			SET @sDateTime = @sYearMth + '01' ;
			EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
								@pDateTime = @sDateTime,
								@pUseArch = @sUseArcheRollTran OUTPUT;  -- varchar(20)
 
    --2018-10-04 用于Check Agent 是否是股東, 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM dbo.mSettlePeriod 
		 WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wYear + wMonth = @sYearMth

	--GET Commission Rate of Rolling
	--2018-10-25 未月結的, 改为 从[spq].[GetCommRateV2_Settlement] 取佣金
	Insert into #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wCommRate_IOUSpecial, wDrinkRate, wIsRewards)
	EXEC [spq].[GetCommRateV2_Settlement] 0, '', @sYearMth, @pAgentCodeIn, '', '', 'N', 'Y'; --有轉碼(@pGetAll=N),并且wStatus='C'的Commission Rate(	@pShowConfirmed=Y)

	;WITH cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran WITH(NOLOCK)  
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran WITH(NOLOCK) 
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, iou.wRefNo,
						iou.wCurDateTime,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
					INNER JOIN #sRtnLst rtn ON iou.wRefNo = rtn.wRefNo
				WHERE  
					iou.wTranType IN ('SO', 'IO', 'CIO','PO') 
				AND iou.wRollSource IN('CREDIT','CIO','IOU') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')				

		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM dbo.mSettlePeriod WHERE (@sYearMth = '' OR wYear + wMonth = @sYearMth) --2018-10-31 Fix跟Main不一致
		),
		cteAllRollTranDtl AS(
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM arch.vwRollTranDtl WITH(NOLOCK) 
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode,iou.wCurDateTime,iou.wIsIOUOverdue
			FROM dbo.eRollTranDtlIOURatio rtdi
			     INNER JOIN	cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID
				 INNER JOIN cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo 			
				 INNER JOIN	cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo
				 INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
				 cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
			WHERE rtdi.wRollTypeCode IN ('I','CI') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),
		cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType,MAX(aird.wCommRate) AS wBasicRate,MAX(aird.wCommRate_IOUSpecial) AS wIOURateDiff
				FROM #sRateList aird--2018-10-25 从[spq].[GetCommRateV2_Settlement] 取佣金
				WHERE aird.wAgentCodeIn = aird.wLvlAgentCodeIn AND aird.wIsRewards = 'N' 
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
				),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
				esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType 
			),
		   cteIOURateDiffAmt AS(
				SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
						ird.wIOURefNo,
						ird.wCurrCode
					FROM cteIOURateDiffList ird
					GROUP BY 	ird.wIOURefNo,ird.wCurrCode
			 )
			 UPDATE s
				SET s.wDiffAmount = s.wDiffAmount + irda.wTotIOURateDiffAmount
				 FROM #sRtnLst s 
					INNER JOIN cteIOURateDiffAmt AS irda ON s.wRefNo = irda.wIOURefNo AND s.wCurrCode = irda.wCurrCode;

	/*
	 ;WITH cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran WITH(NOLOCK)  
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran WITH(NOLOCK) 
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, iou.wRefNo,
						iou.wCurDateTime,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
					INNER JOIN #sRtnLst rtn ON iou.wRefNo = rtn.wRefNo
				WHERE  
					iou.wTranType IN ('SO', 'IO', 'CIO') 
				AND iou.wRollSource IN('CREDIT','CIO','IOU') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')				

		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM dbo.mSettlePeriod WHERE @sCurDate BETWEEN wStartDate AND wEndDate
		),
		cteAllRollTranDtl AS(
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM arch.vwRollTranDtl WITH(NOLOCK) 
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode,iou.wCurDateTime,iou.wIsIOUOverdue
			FROM dbo.eRollTranDtlIOURatio rtdi INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				 cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
				 cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
			WHERE rtdi.wRollTypeCode IN ('I','CI') --2018-09-30 佣差修改 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),
		cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
		),
		cteSettleItemSet 
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate, --2018-10-04 股東compare佣差時用這個
				esis.wCommRate10    --2018-10-04 不是股東compare時佣差用這個
			FROM dbo.eSettleItemSet esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY 	esis.wCompNo,  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,
				esis.wCommRate10
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
                    --dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
                    --dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff

					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN dbo.eSettleItemSet esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					-- esis.wExpireYearMth = ''
					 --2018-10-04 參照[spq].[GetCommRate_Settlement] 月結數據不一致,所以eSettleItemSet加上 wEffectYearMth Filter
                    esis.wEffectYearMth <= @sYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @sYearMth)
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'
			),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
				FROM cteAllIOURateDiff aird
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
				),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
				esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType 
			),
		   cteIOURateDiffAmt AS(
				SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
						ird.wIOURefNo,
						ird.wCurrCode
					FROM cteIOURateDiffList ird
					GROUP BY 	ird.wIOURefNo,ird.wCurrCode
			 )
			 UPDATE s
				SET s.wDiffAmount = s.wDiffAmount + irda.wTotIOURateDiffAmount
				 FROM #sRtnLst s 
					INNER JOIN cteIOURateDiffAmt AS irda ON s.wRefNo = irda.wIOURefNo AND s.wCurrCode = irda.wCurrCode;
		*/
		/*End 2018-08-29 OP#21412*/
	END	
	SELECT rtn.*
		FROM #sRtnLst rtn
		WHERE wDiffAmount <> 0; --2018-11-01 "diff_amount": 0 不用Show

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst;
	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn;
	IF OBJECT_ID('tempdb..#sRefNoLst') IS NOT NULL
		DROP TABLE #sRefNoLst;
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList;
	IF OBJECT_ID('tempdb..#sIOUSpecialCommSum') IS NOT NULL
		DROP TABLE #sIOUSpecialCommSum;
END

GO
