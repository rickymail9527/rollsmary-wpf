SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


--select wType, * from mAgent where wAgentCode_Old like N'%16666%'

CREATE PROCEDURE  [test].[SUN_GetAgentMarkerSummary]
(	
	/*
	一熊 SUN Apps 2015, 
	4.1   Get Agent Marker Summary
	列出戶口批額及借貸概況
	*/

	-- exec [apiGet].[SUN_GetAgentMarkerSummary] '9500020250'
	-- exec [apiGet].[SUN_GetAgentMarkerSummary] '4000029818'
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON

	PRINT '#Start:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn			VARCHAR(14),						-- 戶口
	--	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	wCreditTotal			NUMERIC(18,4) default 0,			-- 總批額([批+U可簽]+營運+海外+股本+月息+娛樂場額+個人)
	--	wCredit					NUMERIC(18,4) default 0,			-- 批額([批+U可簽])
	--	wCreditCapital			NUMERIC(18,4) default 0,			-- U可簽額
	--	wCapital				NUMERIC(18,4) default 0,			-- 股本
	--	wCapitalF				NUMERIC(18,4) default 0,			-- 海外股本
	--	wMthInterest			NUMERIC(18,4) default 0,			-- 月息
	--	wMasterCasinoCredit		NUMERIC(18,4) default 0,			-- 娛樂場
	--	wCreditC				NUMERIC(18,4) default 0,			-- 個人借貸	
	--	wCreditO				NUMERIC(18,4) default 0,			-- 營運借貸			
	--	wCreditF				NUMERIC(18,4) default 0,			-- 海外借貸		
		
 --       wIOU					NUMERIC(18,4) default 0,			-- IOU(自己)
	--	wIOUDnLvl				NUMERIC(18,4) default 0,			-- 下線IOU(不包括自己)
	--	wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU(自己)
	--	wIOUOverdueDnLvl		NUMERIC(18,4) default 0,			-- 下線過期IOU(不包括自己)
 --       wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息(自己)
	--	wIOUPenaltyDnLvl		NUMERIC(18,4) default 0,			-- 下線罰息(不包括自己)
	--	wFreezeAmtTotal			NUMERIC(18,4) default 0,			-- 凍結貸款(自己+下線)
	--	wFreezeAmt				NUMERIC(18,4) default 0,			-- 凍結貸款(自己)
	--	wFreezeAmtUnderLine		NUMERIC(18,4) default 0,				-- 凍結貸款(下線不包括自己)
	--	wFreezePenaltyTotal		NUMERIC(18,4) default 0,			--凍結罰息(自己+下線)
	--	wFreezePenalty			NUMERIC(18,4) default 0,			--凍結罰息(自己)
	--	wFreezePenaltyUnderLine	NUMERIC(18,4) default 0				--凍結罰息(下線)
	--);
	--select * from @sRtnLst
	--return
	

    
    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3)
	)
	
	DECLARE @sRtnList AS TABLE
	(
		wAgentCodeIn	VARCHAR(14), 
		wCurrCode		VARCHAR(3),
		wCreditTotal	NUMERIC(18,4),
		wCredit			NUMERIC(18,4),
		wCreditCapital  NUMERIC(18,4),
		wCapital		NUMERIC(18,4),
		wCapitalF		NUMERIC(18,4),
		wMthInterest	NUMERIC(18,4),
		wMasterCasinoCredit  NUMERIC(18,4),
		wCreditC		NUMERIC(18,4),
		wCreditO		NUMERIC(18,4),
		wCreditF		NUMERIC(18,4),		
		wIOU			NUMERIC(18,4),
		wIOUOverdue		NUMERIC(18,4),
		wIOUPenalty		NUMERIC(18,4),
		wIOUDnLvl		NUMERIC(18,4),
		wIOUOverdueDnLvl  NUMERIC(18,4),
		wIOUPenaltyDnLvl  NUMERIC(18,4)
	)
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- Check Agent Exists
	if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	begin
		Select * from @sRtnList 
		return 
	end 

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('AUD'), ('KRW'), ('PHP')
	
	update @sCurrLst set wAgentCodeIn =@sAgentCodeIn 

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)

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
	SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	
    --------------------------------------------------------------------------------------------------------------------------------
	
	PRINT '#1:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	CREATE TABLE #sFreezePenalty (
			wAgentCodeIn	varchar(14), 
			wCurrCode		varchar(3), 
			wFreezePenalty	numeric(18,4), 
			wFreezePenaltyUnderLine numeric(18,4), 
			wFreezePenaltyTotal numeric(18,4)
		)

	/*
		;WITH  cteFreezePenaltyDtl AS (
			SELECT 
				eid.RowID, eid.wPenaltyRID, eid.wIOURid, 			
				eid.wDate, eid.wMType
			FROM 
				dbo.eIOUPenaltyDtl eid with (nolock)
			INNER JOIN 
				dbo.eIOUPenaltyAgentDtlTran eiadt with (index(PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ' AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0		
			INNER JOIN 
				#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn
			WHERE 
				(eid.wDate <= @sCutOffDate)
				AND eiadt.wType <> 'ADJ'		 
				AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0
			 GROUP BY 
				eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wDate, eid.wMType
		)

		SELECT * INTO #sFreezePenaltyDtl FROM cteFreezePenaltyDtl	
	
		;WITH cteFreezeAgentPenalty AS (
			 SELECT 
				eiadt.wAgentCodeIn
				,eid.wPenaltyRID 
				,eid.wIOURid		 
				,SUM(eiadt.wAmount) AS wTotPenaltyAmount, 
				eid.wMType
			 FROM 
				#sFreezePenaltyDtl eid 
			 INNER JOIN 
				dbo.eIOUPenaltyAgentDtlTran eiadt with (nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ'		 
			 INNER JOIN 
				#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn		 
			 WHERE 		 
				eid.wDate <= @sCutOffDate
				AND eiadt.wType <> 'ADJ'		 
			 GROUP BY 
				eiadt.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType
		)
	
		SELECT * INTO #sFreezeAgentPenalty FROM cteFreezeAgentPenalty
	
		PRINT '#2:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			;WITH cteIOUTran AS (
				SELECT 
					ai.wRefRID RowId
					,'IOU' as wMType		
					,ai.wAgentCodeIn		
					,ai.wCurrCode 		
				FROM dbo.mAgentIOU ai with (nolock)		
				INNER JOIN #sFreezeAgentPenalty efap 
					ON ai.wRefRID = efap.wIOURid 
				INNER JOIN eIOUPenalty eioup
					ON ai.wRefRID = eioup.wIOURid
					AND eioup.wMType = 'IOU'
				WHERE ai.wTranType in ('IO','CIO','SIO','SO')						

			UNION ALL 
		
			SELECT 
				ai.wRefRID RowId
				,ai.wMType as wMType
				,ai.wAgentCodeIn
				,ai.wCurrCode		
			FROM dbo.mAgentIOU ai with (nolock)	
			INNER JOIN #sFreezeAgentPenalty efap 
				ON ai.wRefRID = efap.wIOURid 
			INNER JOIN eIOUPenalty eioup
				ON ai.wRefRID = eioup.wIOURid
				AND eioup.wMType in ('F', 'Y')
			WHERE wTranType in ('CIO','CWO','IO','SO','TSO')
		)

		SELECT * INTO #sFreezeIOUTran FROM cteIOUTran

		;WITH cteFreezeAgentPenaltyRtn AS (
			SELECT 
				eiadt.wAgentCodeIn 
				,eid.wPenaltyRID 
				,eid.wIOURid 
				,eid.wMType 		
				,SUM(eiadt.wAmount) AS wSettleAmount 		
			 FROM 
				#sFreezePenaltyDtl eid
			 INNER JOIN 
				dbo.eIOUPenaltyAgentDtlTran eiadt with (index(PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND ISNULL(eiadt.wType,'') = 'ADJ'		 
			 INNER JOIN 
				dbo.eIOUPenalty ei with (index(PK_eIOUPenalty) nolock) ON ei.RowID = eiadt.wPenaltySettleRID
			 INNER JOIN 
				#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn		 
			 WHERE 
				(eiadt.wCurDateTime <=@sCutOffDate)
				AND ISNULL(eiadt.wType, '') = 'ADJ'		 
			 GROUP BY 
				eiadt.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType		 
		)


		insert into #sFreezePenalty (wAgentCodeIn, wCurrCode, wFreezePenalty, wFreezePenaltyUnderLine, wFreezePenaltyTotal)	
			SELECT 
				wAgentCodeIn=@pAgentCodeIn, 
				ei.wCurrCode,
				--sum((case when efap.wAgentCodeIn= ei.wAgentCodeIn and ei.wAgentCodeIn =@pAgentCodeIn then (efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0) ) else 0 end)) AS wFreeze_self,
				sum((case when efap.wAgentCodeIn = ei.wAgentCodeIn and efap.wAgentCodeIn=@pAgentCodeIn then (efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0) ) else 0 end)),
				sum((case when ei.wAgentCodeIn != @pAgentCodeIn  then (efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0) ) else 0 end)),
				sum((efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0)))
			FROM 
				#sFreezeAgentPenalty efap
			INNER JOIN 
				#sFreezeIOUTran ei ON ei.RowID = efap.wIOURid and ei.wMType=efap.wMType
			LEFT JOIN 	
				cteFreezeAgentPenaltyRtn efaprt ON efap.wPenaltyRID = efaprt.wPenaltyRID AND efap.wIOURid = efaprt.wIOURid and efap.wMType=efaprt.wMType  AND efap.wAgentCodeIn = efaprt.wAgentCodeIn	
			WHERE 		
				ei.RowID = efap.wIOURid
				 and ei.wMType=efap.wMType
				AND efap.wTotPenaltyAmount <> ISNULL(efaprt.wSettleAmount,0)
			group by 
				ei.wCurrCode
	*/

	-- Get Current Freeze Penalty
	insert into #sFreezePenalty (wAgentCodeIn, wCurrCode, wFreezePenalty, wFreezePenaltyUnderLine, wFreezePenaltyTotal)	
	SELECT 
		wAgentCodeIn=@pAgentCodeIn
		,eid.wCurrCode
		,SUM((CASE WHEN (eid.wMType='IOU' AND i.wAgentCodeIn = @sAgentCode) OR (eid.wMType!='IOU' AND si.wAgentCodeIn = @sAgentCode)
				THEN (eiadt.wAmount - eiadt.wTotSettleAmt) ELSE 0 END)) AS wFreezePenalty
		,SUM((CASE WHEN (eid.wMType='IOU' AND i.wAgentCodeIn != @sAgentCode) OR (eid.wMType!='IOU' AND si.wAgentCodeIn != @sAgentCode)
				THEN (eiadt.wAmount - eiadt.wTotSettleAmt) ELSE 0 END)) AS wFreezePenaltyUnderLine
		,SUM(eiadt.wAmount - eiadt.wTotSettleAmt) AS wFreezePenaltyTotal 	
	FROM 
		dbo.eIOUPenaltyAgentDtlTran eiadt WITH (NOLOCK) 
		--INNER JOIN #subAgentCodeIn s ON s.wAgentCodeIn =eiadt.wAgentCodeIn		 
		INNER JOIN dbo.eIOUPenaltyDtl eid WITH (NOLOCK) ON eid.wPenaltyRID = eiadt.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID	
		LEFT JOIN eIOUTran i ON i.RowID=eid.wIOURid AND eid.wMType='IOU'
		LEFT JOIN eSpecialIOUTran si ON si.RowID=eid.wIOURid AND eid.wMType!='IOU'
	WHERE eiadt.wAgentCodeIn=@sAgentCodeIn
		AND eiadt.wType =''		 
		AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0
		AnD eiadt.wStatus='O'
	GROUP BY 
		eid.wCurrCode
	HAVING SUM(eiadt.wAmount - eiadt.wTotSettleAmt) >0


	PRINT '#3:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	

	--IOU -----------------------------------------------------------------------

	SELECT ai.wAgentCodeIn, ai.wCurrCode,
			SUM(wOutstanding) as wIOU, SUM(CASE WHEN wOverDue = 'Y' THEN wOutstanding ELSE 0 END) AS wIOUOverdue 
	INTO #sIOUTran
	FROM mAgentIOU ai
	INNER JOIN #subAgentCodeIn al ON ai.wAgentCodeIn = al.wAgentCodeIn
	GROUP BY ai.wAgentCodeIn, ai.wCurrCode

	-- IOU Penalty -------------------------------------------------------------------------

	SELECT 
		ioup.wAgentCodeIn,
		ioup.wCurrCode,
		SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
	INTO #sIOUPenalty
	FROM
    	eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN
    	#subAgentCodeIn al ON ioup.wAgentCodeIn = al.wAgentCodeIn
	WHERE
    	ioup.wStatus = 'O'
	AND
    	ioup.wDisable_Current = 0
	AND
    	ioup.wDisable_Permanent = 0
	AND
    	wActionType = ''

	GROUP BY
		ioup.wAgentCodeIn, ioup.wCurrCode
select * from #sIOUPenalty Order by wAgentCodeIn
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	;WITH cteCredit AS (
		SELECT 
			wAgentCodeIn,
			wCurrCode,
			isnull(wCreditAmt,0)+isnull(wCreditCapitalAmt,0) AS wCredit,	--批額(批+U可簽)			
			isnull(wCreditCapitalAmt,0) AS wCreditCapital,			--批額(U可簽額)
			isnull(wCapitalAmt,0) AS wCapital,						--批額(股本)
			isnull(wForeignCapitalAmt,0) AS wCapitalF,				--批額(海外)
			isnull(wMthInterestAmt,0) AS wMthInterest,				--批額(月息)
			isnull(wMasterCasinoCreditAmt,0) AS wMasterCasinoCredit,--批額(娛樂場額)
			isnull(wCashLoanAmt,0) AS wCreditC,						--批額(個人)
			isnull(wCreditAmtYellow,0) AS wCreditO,					--批額(營運)
			isnull(wCreditAmtForeign,0) AS wCreditF					--海外股本
		FROM 
			eCreditTran ct 
		WHERE
			wAgentCodeIn = @sAgentCodeIn 
		AND
			wStatus = 'O'
	),
	--------------------------------------------------------------------------------------------------------------------------------

	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	cteIOU AS
	(
    	SELECT wAgentCodeIn, wCurrCode, wIOU, wIOUOverdue 
		FROM #sIOUTran WHERE wAgentCodeIn = @sAgentCodeIn		
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	cteIOUDnLvl AS
	(
    	SELECT wAgentCodeIn, wCurrCode, wIOU, wIOUOverdue 
		FROM #sIOUTran WHERE wAgentCodeIn <> @sAgentCodeIn	
	),
	-- Header
	cteIOUDnLvlHdr as 
	( 
		SELECT @sAgentCodeIn AS wAgentCodeIn,
			wCurrCode,
			SUM(wIOU) AS wIOU,
			SUM(wIOUOverdue) AS wIOUOverdue
		FROM cteIOUDnLvl
		GROUP BY wCurrCode
 
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty
    cteIOUPenalty AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			ioup.wIOUPenalty
		FROM
    		#sIOUPenalty ioup
		WHERE
    		wAgentCodeIn = @sAgentCodeIn	
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty Under
    cteIOUPenaltyDnLvl AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			ioup.wIOUPenalty
		FROM
    		#sIOUPenalty ioup
		WHERE
    		wAgentCodeIn <> @sAgentCodeIn	
	),
	cteIOUPenaltyDnLvlHdr AS
	(
		SELECT  @sAgentCodeIn as wAgentCodeIn, 
				wCurrCode,
				SUM(wIOUPenalty) as wIOUPenalty
		from cteIOUPenaltyDnLvl
		group by wCurrCode 
	),
	-- Get Freeze IOU
	/*
		cteFreezeIOU AS (
	
			SELECT
				wAgentCodeIn=@sAgentCodeIn, 
				cap.wCurrCode,
				wFreezeAmtTotal=SUM(CASE WHEN cap.wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
				wFreezeAmt = SUM(CASE WHEN cap.wType = 'F' and cap.wAgentCodeIn =@sAgentCodeIn THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
				wFreezeAmtUnderLine = SUM(CASE WHEN cap.wType = 'F'  and cap.wAgentCodeIn<>@sAgentCodeIn THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)
			FROM
				dbo.eCapitalTran cap WITH (NOLOCK)
			inner join 
				dbo.mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn=cap.wPeriodCodeIn
			inner join
    			#subAgentCodeIn al ON cap.wAgentCodeIn = al.wAgentCodeIn
			where 
				p.wYear+p.wMonth<= @sYearMth 
				--and cap.wAgentCodeIn =@sAgentCodeIn
			GROUP BY
				cap.wCurrCode
		)
	*/
	cteFreezeIOU AS (
		SELECT --(CASE WHEN fd.wIOUType='IOU' THEN i.wAgentCodeIn ELSE si.wAgentCodeIn END) as wAgentCodeIn, 
				--(CASE WHEN fd.wIOUType='IOU' THEN i.wCurrCode ELSE si.wCurrCode END) as wCurrCode, 		
				wAgentCodeIn=@sAgentCodeIn, 
				fd.wCurrCode AS wCurrCode,				
				wFreezeAmtTotal=SUM(fd.wFreezeAmt-fd.wSettleAmt),
				wFreezeAmt = SUM((CASE WHEN fd.wIOUAgentCodeIn = @sAgentCodeIn THEN (fd.wFreezeAmt-fd.wSettleAmt) END)),
				wFreezeAmtUnderLine =  SUM((CASE WHEN fd.wIOUAgentCodeIn != @sAgentCodeIn THEN (fd.wFreezeAmt-fd.wSettleAmt) END))
			FROM eCapitalTranFreezeDtl fd		
			INNER JOIN #subAgentCodeIn s ON s.wAgentCodeIn =fd.wIOUAgentCodeIn	
			--LEFT JOIN eIOUTran i ON i.RowID=fd.wIOURid AND fd.wIOUType='IOU'
			--LEFT JOIN eSpecialIOUTran si ON si.RowID=fd.wIOURid AND fd.wIOUType!='IOU'
		WHERE 
			fd.wAgentCodeIn = @sAgentCodeIn
			AND (fd.wFreezeAmt-fd.wSettleAmt) <>0
		GROUP BY fd.wCurrCode
	)
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT	
		ISNULL(i.wAgentCodeIn,@sAgentCodeIn) as wAgentCodeIn, 
		'TT_CURRENCY' as wCurrCode_TT,
		cl.wCurrCode,
		--i.wCurrCode, 
		ISNULL(c.wCredit+ c.wCapital+ c.wCapitalF+c.wMthInterest+c.wMasterCasinoCredit+ c.wCreditC+ c.wCreditO ,0) as wCreditTotal,
		ISNULL(c.wCredit,0) as wCredit, 
		ISNULL(c.wCreditCapital,0) as wCreditCapital, 
		ISNULL(c.wCapital, 0)+ISNULL(c.wCapitalF,0) AS wCapital, 
		ISNULL(c.wCapitalF,0) as wCapitalF, 
		ISNULL(c.wMthInterest,0) as wMthInterest, 
		ISNULL(c.wMasterCasinoCredit, 0) AS wMasterCasinoCredit,
		ISNULL(c.wCreditC, 0) AS wCreditC,
		ISNULL(c.wCreditO, 0) AS wCreditO,
		ISNULL(c.wCreditF, 0) AS wCreditF, 		
		ISNULL(i.wIOU, 0) AS wIOU, 
		ISNULL(id.wIOU,0) AS wIOUDnLvl, 
		ISNULL(i.wIOUOverdue, 0) AS wIOUOverdue, 
		ISNULL(id.wIOUOverdue,0) AS wIOUOverdueDnLvl, 
		ISNULL(ip.wIOUPenalty,0) as wIOUPenalty, 
		ISNULL(ipd.wIOUPenalty,0) AS wIOUPenaltyDnLvl,
		ISNULL(freeze.wFreezeAmtTotal,0) as wFreezeAmtTotal, 
		ISNULL(freeze.wFreezeAmt,0) as wFreezeAmt, 
		ISNULL(freeze.wFreezeAmtUnderLine,0) as wFreezeAmtUnderLine,
		ISNULL(freezepenalty.wFreezePenaltyTotal,0) as wFreezePenaltyTotal,
		ISNULL(freezepenalty.wFreezePenalty,0) as wFreezePenalty,
		ISNULL(freezepenalty.wFreezePenaltyUnderLine,0) as wFreezePenaltyUnderLine
	FROM @sCurrLst cl 
		left join cteCredit AS c on c.wCurrCode =cl.wCurrCode and c.wAgentCodeIn =cl.wAgentCodeIn 
		LEFT JOIN cteIOU AS i ON cl.wAgentCodeIn = i.wAgentCodeIn AND cl.wCurrCode = i.wCurrCode 
		LEFT JOIN cteIOUDnLvlHdr AS id ON cl.wAgentCodeIn = id.wAgentCodeIn AND cl.wCurrCode = id.wCurrCode
		LEFT JOIN cteIOUPenalty AS ip ON cl.wAgentCodeIn = ip.wAgentCodeIn and cl.wCurrCode = ip.wCurrCode
		LEFT JOIN cteIOUPenaltyDnLvlHdr as ipd ON cl.wAgentCodeIn = ipd.wAgentCodeIn and cl.wCurrCode = ipd.wCurrCode
		LEFT JOIN cteFreezeIOU as freeze ON cl.wAgentCodeIn = freeze.wAgentCodeIn and cl.wCurrCode = freeze.wCurrCode
		LEFT JOIN #sFreezePenalty AS freezepenalty ON freezepenalty.wAgentCodeIn = cl.wAgentCodeIn AND freezepenalty.wCurrCode = cl.wCurrCode

	--RIGHT JOIN
	--	@sCurrLst cl ON rn.wCurrCode = cl.wCurrCode

	PRINT '#END:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))


	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn

	IF OBJECT_ID('tempdb..#sFreezePenalty') IS NOT NULL
		DROP TABLE #sFreezePenalty
		
	IF OBJECT_ID('tempdb..#sFreezePenaltyDtl') IS NOT NULL
		DROP TABLE #sFreezePenaltyDtl

	IF OBJECT_ID('tempdb..#sFreezeAgentPenalty') IS NOT NULL
		DROP TABLE #sFreezeAgentPenalty
	
	IF OBJECT_ID('tempdb..#sFreezeIOUTran') IS NOT NULL
		DROP TABLE #sFreezeIOUTran

	IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran

	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE #sIOUPenalty
END

GO
