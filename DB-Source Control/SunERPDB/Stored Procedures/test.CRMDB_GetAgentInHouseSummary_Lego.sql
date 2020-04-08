SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE  [test].[CRMDB_GetAgentInHouseSummary_Lego]
(	
	/*
	CRMDB
		9.0 Get Last x Trans of Agent In House Summary 	對上x次的入場記錄 
		戶口動態 (一日場面狀況）
	*/
	-- exec [test].[CRMDB_GetAgentInHouseSummary_Lego] '1000010053', 3	
	
	@pAgentCodeIn		VARCHAR(14),				
	@pLastCheckInTran	INT = 3
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	DECLARE @sRtnLst AS TABLE (
		RowID           BIGINT,
		wCustomer_In    INT,
		wCustomer_Out   INT,
		wCustomer_Total INT,
		wCompNo_TT      VARCHAR(50),                       -- wCompNo Translate type
		wCompNo         INT,                               -- 公司編號
		wCompCName      NVARCHAR(20),                      -- 公司名稱
		wCageCodeIn_TT  VARCHAR(50),                       -- wCageCodeIn Translate type
		wCageCodeIn     VARCHAR(14),
		wCageCName      NVARCHAR(30),
		wAgentCodeIn    VARCHAR(14),                       -- AgentCodeIn
		wAgentCode      NVARCHAR(20),                      -- 戶口號碼
		wAgentCName     NVARCHAR(50),                      -- 戶口姓名
		wCustCName      NVARCHAR(30),                      -- 客人姓名
		wDate           DATE,                              -- 轉碼日期
		wCurrCode_TT    VARCHAR(50),                       -- wCurrCode Translate Type
		wCurrCode       VARCHAR(3),                        -- 貨幣碼
		wCurrCName      NVARCHAR(20),                      -- 貨幣名稱
		wRoll           NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 轉碼
		wWinLoss        NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 上下數
		wInDateTime     DATETIME2(7),                      -- 進場時間
		wOutDateTime    DATETIME2(7),                      -- 離場時間
		wIsBPlay        VARCHAR(1)     DEFAULT 'N',        -- Y: 是B數
		wIsTelebet      VARCHAR(1)     DEFAULT 'N',        -- Y: 是電投
		wIsOperate      VARCHAR(1)     DEFAULT 'N',        -- Y: 是營運
		--wCapitalRemark  NVARCHAR(2000),                    -- 本金備註 in JSON format
		wStatus         CHAR(1),
		wCustomerCount  INT,
		wRollTranNo     VARCHAR(14),
		wTranType       VARCHAR(10)    DEFAULT (''),
		wDateTime       DATETIME2(7),
		wActionType_TT  VARCHAR(50),
		wActionType     VARCHAR(3),
		wRemark         NVARCHAR(50)
	);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;

	CREATE TABLE #sRtn
	(
		RowID					BIGINT,
		wCustomer_In			INT,
		wCustomer_Out			INT,
		wCustomer_Total			INT, 
		wCompNo					INT,								-- 公司編號
		wCompCName				NVARCHAR(20),						-- 公司名稱
		wCageCodeIn				VARCHAR(14),
		wCageCName				NVARCHAR(30),
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(50),						-- 戶口姓名
		wCustCName				NVARCHAR(30),						-- 客人姓名
		wDate					DATE,								-- 轉碼日期
		wCurrCode				VARCHAR(3),							-- 貨幣碼
		wCurrCName				NVARCHAR(20),						-- 貨幣名稱
		wRoll					NUMERIC(18,4) default 0,			-- 轉碼
		wWinLoss				NUMERIC(18,4) default 0,			-- 上下數
		wInDateTime				DATETIME2(7),						-- 進場時間
		wOutDateTime			DATETIME2(7),						-- 離場時間
		wIsBPlay				VARCHAR(1) default 'N',				-- Y: 是B數
		wIsTelebet				VARCHAR(1) default 'N',				-- Y: 是電投
		wIsOperate				VARCHAR(1) default 'N',				-- Y: 是營運
		--wCapitalRemark			NVARCHAR(2000),						-- 本金備註 in JSON format
		wStatus					CHAR(1),
		wCustomerCount			INT,
		wRollTranNo				varchar(14),
		wTranType				varchar(10) default(''),
		wDateTime				DATETIME2(7),
		wActionType				varchar(3),
		wRemark					nvarchar(50)		
	)

	DECLARE @sTranDate Date,
			@sCompNo INT=0, 
			@sStartDate DATE,
			@sEndDate DATE, 
			@sYearMth VARCHAR(6),
			@sDefaultMainCompNo INT,
			@sDate DATE = GETDATE()  -- 按貴賓廳排序


	------- ecCustWinLossTran to SUNERP.PitTran



	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sDate = '2014-05-26';
		SET @sTranDate = @sDate
	END
	ELSE
	BEGIN
		SELECT TOP 1 @sTranDate=wDate FROM RollsMary.dbo.eCompShift WHERE wCompNo=10 AND wComplete=0	
	END

	SELECT @sStartDate = wStartDate, @sEndDate = wEndDate, @sYearMth = wYear + wMonth from RollsMary.dbo.mSettlePeriod 
		Where wCompNo = (CASE WHEN @sCompNo = 0 THEN 10 ELSE @sCompNo END) And @sDate between wStartDate And wEndDate 	
	
	SELECT @sTranDate	    
	
	----------------------------------------------
	 -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    --SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')
	
	CREATE TABLE #subAgentCodeInRolling (
		wAgentCodeIn varchar(14)
	)

	insert into #subAgentCodeInRolling 
		Select @pAgentCodeIn

SELECT rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wRolling, rt.wShowType, rt.wTelbSessionID, rt.wRefNoOperate 
	FROM RollsMary.dbo.eRollTran  rt WITH (nolock)
	INNER JOIN dbo.PitTran pt with (nolock)  ON pt.RollTranNo=rt.wTranNo
	--INNER JOIN #subAgentCodeInRolling a WITH (nolock) ON rt.wAgentCodeIn = a.wAgentCodeIn
	Where
		 (rt.wCompNo =10 AND rt.wDate=@sTranDate)

	SELECT rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wRolling, rt.wShowType, rt.wTelbSessionID, rt.wRefNoOperate INTO #sAllRollTran
	FROM RollsMary.dbo.eRollTran  rt WITH (nolock)
	INNER JOIN #subAgentCodeInRolling a WITH (nolock) ON rt.wAgentCodeIn = a.wAgentCodeIn
	Where
		 (rt.wCompNo =@sCompNo or @sCompNo =0)
	UNION ALL
	SELECT art.RowID, art.wAgentCodeIn, art.wTranNo, art.wRolling, art.wShowType, art.wTelbSessionID, art.wRefNoOperate 
	FROM RollsMary.arch.vwRollTran art WITH (nolock)
	INNER JOIN #subAgentCodeInRolling a WITH (nolock) ON art.wAgentCodeIn = a.wAgentCodeIn
	Where
		 (art.wCompNo =@sCompNo or @sCompNo =0)

	SELECT rd.RowID, rd.wAgentCodeIn, rd.wCurrCode, wRolling, wCompNo, wYear, wMonth INTO #sAllRollTranDtl
	FROM RollsMary.dbo.eRollTranDtl rd WITH (nolock)
	INNER JOIN #subAgentCodeInRolling sa
	ON rd.wAgentCodeIn = sa.wAgentCodeIn
	Where rd.wYear+rd.wMonth=@sYearMth 
				and (rd.wCompNo =@sCompNo or @sCompNo =0)
	UNION ALL
	Select ard.RowID, ard.wAgentCodeIn, ard.wCurrCode, ard.wRolling, ard.wCompNo, ard.wYear, ard.wMonth
	FROM RollsMary.arch.vwRollTranDtl ard WITH (nolock)
	INNER JOIN #subAgentCodeInRolling sa
	ON ard.wAgentCodeIn = sa.wAgentCodeIn
	Where ard.wYear+ard.wMonth=@sYearMth 
				and (ard.wCompNo =@sCompNo or @sCompNo =0)

	--delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn
	

	SELECT * FROM #subAgentCodeInRolling

	create table #sCustWinLossTran
	(
		RowID					bigint,
		wWinLoss				numeric(18,4), 
		wRollTranNo				varchar(14), 
		wRelateCustWLTranRID	bigint, 
		wAgentCodeIn			varchar(14), 
		wRolling				numeric(18,4), 
		wShowType				varchar(3), 
		wTelbSessionID		    bigint, 
		wRefNoOperate			varchar(200)
	)
	CREATE NONCLUSTERED INDEX IDX_CustWinLossTran ON #sCustWinLossTran (RowID) 

	
	SELECT pt.RollTranNo AS wRollTranNo
				from dbo.PitTran pt with (nolock)
				inner join #sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE 1=1 
					  and (pt.PitDate = @sTranDate or (@sTranDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo =@sCompNo or @sCompNo =0)
					  AND pt.RecStatus<>'D'

 ;with cteChkContinueByRollTranNo as (
		SELECT pt.RollTranNo AS wRollTranNo
				from dbo.PitTran pt with (nolock)
				inner join #sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (pt.PitDate = @sTranDate or (@sTranDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo =@sCompNo or @sCompNo =0)
					  AND pt.RecStatus<>'D'
				--	   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0					
	),
	ctePitTranCapitalAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Capital'
						AND ptc.RecStatus ='A'
						GROUP BY ptc.PitTranRID
    ),
    ctePitTranLevelAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Leave'
						AND ptc.RecStatus ='A'
						GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus<>'D'
	)

		SELECT 'test', pt.RowID AS RowID , ptsy.WinLoss AS wWinLoss, pt.RollTranNo AS wRollTranNo, 0 AS wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate 
					from 
					dbo.PitTran pt with (nolock)
					inner join 
						#sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
					INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
					WHERE 1=1
						  and (pt.PitDate = @sTranDate 
								or (@sTranDate is null And pt.PitDate between @sStartDate and @sEndDate)
								or pt.RollTranNo in (Select wRollTranNo from cteChkContinueByRollTranNo ) 
						  )
						  and (pt.CompNo =@sCompNo or @sCompNo =0)	
						  AND pt.RecStatus<>'D'




	;with cteChkContinueByRollTranNo as (
		SELECT pt.RollTranNo AS wRollTranNo
				from dbo.PitTran pt with (nolock)
				inner join #sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (pt.PitDate = @sTranDate or (@sTranDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo =@sCompNo or @sCompNo =0)
					  AND pt.RecStatus<>'D'
				--	   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0					
	),
	ctePitTranCapitalAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Capital'
						AND ptc.RecStatus ='A'
						GROUP BY ptc.PitTranRID
    ),
    ctePitTranLevelAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Leave'
						AND ptc.RecStatus ='A'
						GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus<>'D'
	)

	insert into #sCustWinLossTran (RowID , wWinLoss, wRollTranNo, wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate)
		SELECT pt.RowID AS RowID , ptsy.WinLoss AS wWinLoss, pt.RollTranNo AS wRollTranNo, 0 AS wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate 
					from 
					dbo.PitTran pt with (nolock)
					inner join 
						#sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
					INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
					WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
						  and (pt.PitDate = @sTranDate 
								or (@sTranDate is null And pt.PitDate between @sStartDate and @sEndDate)
								or pt.RollTranNo in (Select wRollTranNo from cteChkContinueByRollTranNo ) 
						  )
						  and (pt.CompNo =@sCompNo or @sCompNo =0)	
						  AND pt.RecStatus<>'D'
	;With cteChkContinue as (
		Select  
			cast(cwt.wRelateCustWLTranRID as bigint ) as RowID
		from 
			#sCustWinLossTran  cwt
		where 
			isnull(cwt.wRelateCustWLTranRID ,'0')<>0
		group by
			cast(cwt.wRelateCustWLTranRID as bigint )				
		/*
		SELECT cast(cwt.wRelateCustWLTranRID as bigint ) as RowID
				from eCustWinLossTran cwt with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0		
		*/
			
	),
	ctePitTranCapitalAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Capital'
						AND ptc.RecStatus = 'A'
						GROUP BY ptc.PitTranRID
    ),
    ctePitTranLevelAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Leave'
						AND ptc.RecStatus = 'A'
						GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
	    LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <>'D'
	),
	cteWinLossDtlWithContinue AS 
	(
		Select  
			cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
		from 
			#sCustWinLossTran  cwt
		where 
			cwt.RowID not in (Select RowID from cteChkContinue )

		/*SELECT cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @sTranDate or  @sTranDate is null)
					  --and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)

					  --and isnull(cwt.wBatchNo ,'')=''
					  and cwt.RowID not in (Select RowID from cteChkContinue )
		*/
		union all
		Select 
			pt.RowID AS RowID, ptsy.WinLoss AS wWinLoss, pt.RollTranNo AS wRollTranNo
		from  
		dbo.PitTran pt with (nolock)
		--RollsMary.dbo.eCustWinLossTran cwt  with (index(PK_eCustWinLossTran) nolock) 
			--#sCustWinLossTran cwt  with (nolock) 
			INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		inner join 
			cteChkContinue c on c.RowID=pt.RowID
		WHERE pt.RecStatus <>'D'
		/*
		SELECT MAX(cwt.RowID) AS RowID
				--MAX(cwt.RowID) AS RowID
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @sTranDate or  @sTranDate is null)
					  --and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)
					  and isnull(cwt.wBatchNo ,'')<>''
					 -- and (m.wYear + m.wMonth =@sYearMth)
				GROUP BY wBatchNo, wRollTranNo
				*/
	
	), 
	cteWinLossDtl as (
		Select 
			wRollTranNo, max(RowID) as RowID, sum(wWinLoss) as wWinLoss
		from 
			cteWinLossDtlWithContinue 
		group by 
			wRollTranNo
	),
	cteRollingCount AS 
	(
		SELECT  pt.RollTranNo as wTranNo, COUNT(*) AS wCustomerCount
				from dbo.PitTran pt with (nolock)
				INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID and pt.RollTranNo=cwld.wRollTranNo
				--inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
	    WHERE pt.RecStatus <>'D'
		GROUP BY pt.RollTranNo
		
	
	),
	
	cteWinLoss AS (
		SELECT pt.RowID, pt.PitDate AS wDate, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, pt.CurrCode AS wCurrCode ,  ISNULL(ma.wAgentCodeIn,cr.AgentCodeIn)  AS wAgentCodeIn, 
		  (CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)  AS wCustName, 
			 pt.CheckInDT as wInDateTime , pt.CheckOutDT as wOutDateTime,
			 --cwt.wWinLoss as wCustWinLoss, 
			 cwld.wWinLoss as wCustWinLoss, 
			--(isnull(cwt.wCapitalAmt,0) +isnull(cwt.wRollingAmt,0)) as wRolling,
			rt.wRolling as wRolling,
			pt.RecStatus AS wStatus,
			rc.wCustomerCount,
			(CASE WHEN (rt.wAgentCodeIn!= @pAgentCodeIn and rt.wShowType ='BX') THEN 
					'Y'
				ELSE (
						CASE WHEN ISNULL(rt.wShowType, '') NOT IN ('B','BG', 'BE') THEN 
								'N' 
							ELSE 
								'Y' 
						END) 
					END) AS wIsBPlay,
			(CASE WHEN ISNULL(rt.wTelbSessionID, '') = '' THEN 'N' ELSE 'Y' END) AS wIsTelebet,
			(CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN 'N' ELSE 'Y' END) AS wIsOperate,
			pt.RollTranNo AS wRollTranNo
			from dbo.PitTran pt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
			LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS') 
			LEFT JOIN RollsMary.dbo.mCustomer mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
			LEFT JOIN dbo.CustomerRelate cr ON cr.CustomerRID=ct.RowID 
		--	inner join RollsMary.dbo.mCustomer c  with (nolock) on c.RowID =cwt.wCustomerRid 
			inner join #sAllRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
			INNER JOIN cteRollingCount rc ON rc.wTranNo = pt.RollTranNo
			WHERE pt.RecStatus <>'D'
			
			
				 -- and (m.wYear + m.wMonth =@sYearMth)

		--SELECT wRollTranNo, MAX(c.wCustCName) AS wCustName,
		--max(wCapitalRemark) as wCapitalRemark
		--from eCustWinLossTran cwt
		--INNER JOIN eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
		--LEFT JOIN mCustomer c on c.RowID =cwt.wCustomerRid 
		--WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
		--GROUP BY wRollTranNo
	)
	/*,	
	cteRoll AS (
		Select rd.wTranNo , 
			rd.wCurrCode,
			SUM(rd.wRolling) AS wRolling
    	From mSettlePeriod s WITH (NOLOCK) 
			inner Join eRollTranDtl rd WITH (NOLOCK) on rd.wPeriodCodeIn=s.wPeriodCodeIn
			inner Join eRollTran t WITH (NOLOCK) on t.wTranNo=rd.wTranNo
			inner join mCompany mc on mc.wCompNo = rd.wCompNo				
		Where t.wAgentCodeIn = @pAgentCodeIn  
				And s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') in ('','BX')
				AND (rd.wCompNo = @sCompNo OR @sCompNo = 0)
				--AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wTranNo, rd.wCurrCode
	)*/
	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount, wRollTranNo)
	SELECT TOP (@pLastCheckinTran)
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		mc.wCageCodeIn AS wCageCodeIn,
		mc.wCName AS wCageCName,
		cwt.wAgentCodeIn AS wAgentCodeIn,
		m.wAgentCode AS wAgentCode,
		m.wCName AS wAgentCName,
		cwt.wCustName AS wCustCName,
		cwt.wDate,
		cwt.wCurrCode AS wCurrCode,
		curr.wCName AS wCurrCName,
		cwt.wRolling AS wRoll,
		cwt.wCustWinLoss AS wWinLoss,
		cwt.wInDateTime AS wInDateTime,
		cwt.wOutDateTime AS wOutDateTime,
		cwt.wIsBPlay, 
		cwt.wIsTelebet,
		cwt.wIsOperate,
		--'' AS wCapitalRemark,
		cwt.wStatus,
		cwt.wCustomerCount,
		cwt.wRollTranNo 
	FROM cteWinLoss cwt
		INNER JOIN RollsMary.dbo.mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN RollsMary.dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	ORDER BY
		cwt.wInDateTime DESC
				
	/*
	WHERE
		(@pAgentCodeIn = '' OR @pAgentCodeIn = rt.wAgentCodeIn)
	AND
		(@sCompNo = 0 OR @sCompNo = rt.wCompNo)
	AND
		(
			(@sTranDate is null)-- AND rt.wDate BETWEEN @sStartDate AND @sEndDate) 
			OR 
			@sTranDate = rt.wDate
		)
	AND
		c.wStatus='A' 
	AND 
		c.wNotForRolling = 0
	*/

	
		

	declare @sCustomer_In int
	declare @sCustomer_Out int
	Select  @sCustomer_In=sum((case when wStatus='O' then 1 else 0 end)),
			@sCustomer_Out=sum((case when wStatus='C' then 1 else 0 end))
		from #sRtn 
	update e set e.wCustomer_In =@sCustomer_In,
				 e.wCustomer_Out =@sCustomer_Out,
				 e.wCustomer_Total =@sCustomer_In +@sCustomer_Out 
	from #sRtn e 


	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount)
			
	Select 0 as RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		'' AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		null as wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		sum(isnull(rd.wRolling,0))  AS wRoll,
		0  AS wWinLoss,
		null AS wInDateTime,
		null AS wOutDateTime,
		'N' as wIsBPlay, 
		'N' as wIsTelebet,
		'N' as wIsOperate,
		'' as wStatus,
		0 as wCustomerCount		
	from
		#sAllRollTranDtl rd WITH (NOLOCK) 				
	Where rd.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeInRolling)
				And rd.wYear+rd.wMonth=@sYearMth 
				and (rd.wCompNo =@sCompNo or @sCompNo =0)				
	Group by rd.wCurrCode 


	declare @sLastDate datetime
	Select @sLastDate=max(wDate) from #sRtn where wCompNo>0

	;WITH cteTranNoLst AS (
		SELECT 
			pt.RollTranNo AS wRollTranNo	 
		FROM 
			dbo.PitTran pt  WITH (NOLOCK) 
		INNER JOIN 
			#sRtn s ON s.RowID=pt.RowID
		WHERE 
			s.RowID>0
			AND pt.RecStatus <>'D'
		GROUP BY 
			pt.RollTranNo 
	 ), 
	 cteWinLoss AS (
		SELECT 
			RowID,
			pt.RollTranNo AS wRollTranNo
		FROM dbo.PitTran pt WITH (NOLOCK)
		WHERE RollTranNo  IN (SELECT wRollTranNo FROM cteTranNoLst)
			AND pt.PitDate <=@sLastDate
			AND pt.RecStatus <>'D'

	 ), 
	cteRemarkHist AS (
		SELECT			 
			 ptc.UpdDT AS wUpdDt, 
			 ptc.AmtType AS wAmtType,
			 ptc.Amt AS wAmt,
			 ptc.LeaveAction AS wAction,
			 ptc.RecType AS wRemarkType,
			 wl.wRollTranNo
		FROM 
			dbo.PitTranCapital ptc WITH (NOLOCK)
	--		RollsMary.dbo.eCustWinLossRemark e WITH (NOLOCK)
		INNER JOIN 
			cteWinLoss wl ON wl.RowID =ptc.PitTranRID 
		WHERE 
			--wCustWinLossTranRID in (select RowID from cteWinLoss)
			 ptc.PitDate IS NULL
	     AND ptc.RecStatus ='A'
			--AND e.wInputType = ''
	),cteTran AS
		(SELECT 			
			 e.wUpdDt AS wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  AS wAmtDesc,
			 e.wRollTranNo
		FROM cteRemarkHist e
		LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAmtType AND cap.wType='STAGE_CAP_TYPE'
		WHERE e.wRemarkType='CAPITAL' -- and e.wCustWinLossTranRID =@pRowID 
	)
	, cteTranLeave AS
		(SELECT 			
			 e.wUpdDt AS wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  AS wAmtDesc,
			 e.wAction,
			 e.wRollTranNo		
		FROM cteRemarkHist e
		LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAction AND cap.wType='STAGE_ACT_TYPE'
		WHERE e.wRemarkType='LEAVE'  -- and e.wCustWinLossTranRID =@pRowID 
	),
	cteActionType AS
	 (SELECT 'SM' AS wAmtType, CAST('OUT' AS VARCHAR(5)) AS wActionType		
	),
	cteActionLeave AS
	 (SELECT 'R' AS wAction, CAST('IN' AS VARCHAR(5)) AS wActionType		
	)
	INSERT INTO #sRtn (wTranType, wDateTime, wActionType , wRemark, wRollTranNo)
	SELECT 
		'D', wDateTime, ISNULL(a.wActionType,'OUT') , FORMAT(wAmt,'###,###.####')+ISNULL(wAmtDesc,'') AS wRemark,
		wRollTranNo 
	FROM 
		cteTran e
	LEFT JOIN 
		cteActionType a ON a.wAmtType =e.wAmtType 
	UNION ALL	
	SELECT 
		'D', wDateTime, ISNULL(a.wActionType,'IN') , ISNULL(wAmtDesc,'')+FORMAT(wAmt,'###,###.####') AS wRemark,
		wRollTranNo
	FROM 
		cteTranLeave e
	LEFT JOIN 
		cteActionLeave  a ON a.wAction =e.wAction  
	
	IF(@sTranDate IS NOT NULL)
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT, 
		* FROM #sRtn ORDER BY wTranType, wDate, wRollTranNo, wDateTime DESC
	END
	ELSE
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT,  
		* FROM #sRtn ORDER BY wTranType, wCompNo, wDate DESC, wRollTranNo, wDateTime DESC
	END
		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
		DROP TABLE #sCustWinLossTran
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl		
	
END










GO
