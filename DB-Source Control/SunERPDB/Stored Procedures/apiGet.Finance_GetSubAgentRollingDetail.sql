SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentRollingDetail]
(
    @pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3) = '',
	@pType			VARCHAR(3) = 'ALL',   -- 轉碼類型(A(A數)/B(B數)/ALL(A數+B數) 
	@pIncludeDown	VARCHAR(3) = 'S',   -- 包下線類型(S(自己)/D(只是下線)
	@pAppType VARCHAR(20)=''
	/*
		Finance App
		4.2 Get Sub Agent Rolling 下線管理-下線轉碼

	   EXEC [apiGet].[Finance_GetSubAgentRollingDetail]  '3300010001','HKD','A','S'

	   EXEC [apiGet].[Finance_GetSubAgentRollingDetail]  '7000034177','HKD','A','S'

	   EXEC [apiGet].[Finance_GetSubAgentRollingDetail]  '1000010180','HKD','A','S'

	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE @sTotalRolling NUMERIC(22,4)

	--FOR DBML 
	
	--DECLARE @sRtnLst AS TABLE
	-- ( 
	--	CustCName  NVARCHAR(20),
	--	TotalRolling NUMERIC(18,4) NOT NULL, -- 下線轉碼
	--	Type VARCHAR(3),                 -- 轉碼類型(A(A數)/B(B數)
	--	AgentCodeIn VARCHAR(14),         -- 代理
	--	AgentCode_Display NVARCHAR(20),  -- 戶口
	--    AgentCName  NVARCHAR(20) ,       -- 戶口名稱
	--	CheckInDateTime  DATETIME2(7),   -- 入場時間
	--	CheckOutDateTime DATETIME2(7),   -- 離場時間
	--	CurrCode VARCHAR(3),             -- 貨幣
	--	Rolling  NUMERIC(18,4) NOT NULL, -- 轉碼數
	--	WinLoss  NUMERIC(18,4) NOT NULL  -- 輸贏數
	--);
	--Select * from @sRtnLst
	--RETURN
	

    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #TelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

	CREATE TABLE #sRtnLst 
	 ( 
		CustCName  NVARCHAR(20),
		TotalRolling NUMERIC(18,4) NOT NULL, -- 下線轉碼
		Type VARCHAR(3),                 -- 轉碼類型(A(A數)/B(B數)
		AgentCodeIn VARCHAR(14),         -- 代理
		AgentCode_Display NVARCHAR(20),  -- 戶口
	    AgentCName  NVARCHAR(20) ,       -- 戶口名稱
		CheckInDateTime  DATETIME2(7),   -- 入場時間
		CheckOutDateTime DATETIME2(7),   -- 離場時間
		CurrCode VARCHAR(3),             -- 貨幣
		Rolling  NUMERIC(18,4) NOT NULL, -- 轉碼數
		WinLoss  NUMERIC(18,4) NOT NULL  -- 輸贏數
	);

	----------CREATE TABLE END --------------
    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	-----------------------------------------------------------------------------------------------

	SELECT  @sAgentCode =  ma.wAgentCode, 
	     @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    --下線戶口 ------------------	
	SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel v WITH (NOLOCK)
	WHERE v.wLvlAgentCodeIn = @sAgentCodeIn
	      AND v.wEffectYearMth <= @sYearMth 
	      AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= @sYearMth)
	      AND (   
		         (@pIncludeDown='S' AND v.wAgentCodeIn = @sAgentCodeIn)  OR 
				 (@pIncludeDown='D' AND v.wAgentCodeIn <> @sAgentCodeIn)
			  )

	-----------------------------------------------------------------------------------------------

	INSERT INTO #TelebetTranAPlayBEX( AdmissionID )
	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM dbo.TelebetTran tt
	INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti WITH (NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN Rollsmary.dbo.eBPlayTran ebpt WITH (NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta WITH (NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
		AND (
			@sAgentCodeIn = ''
			OR tt.AgentCodeIn = @sAgentCodeIn
			)
					
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchTelebetTranInfo_EasyBet VARCHAR(1),
			@sUseArchTelebetTran VARCHAR(1),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eTelebetTranInfo_EasyBet';
	SET @sDateTime = @sYearMth + '01';
	EXEC Rollsmary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
								  @pDateTime = @sDateTime, -- varchar(20)
								  @pUseArch = @sUseArchTelebetTranInfo_EasyBet OUTPUT;	--varchar(1)

	SET @sTable = 'eTelebetTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC Rollsmary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                          @pDateTime = @sDateTime, -- varchar(20)
								  @pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		SELECT vrt.wAgentCodeIn, vrt.wCompNo, vrt.wCageCodeIn, vrt.wTranNo, vrt.wCurrCode, vrt.wInDateTime, vrt.wOutDateTime, vrt.wShowType, vrt.wTelbSessionID 
		FROM  Rollsmary.arch.vwRollTran AS vrt WITH (NOLOCK) 
		WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT ert.wAgentCodeIn, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wCurrCode, ert.wInDateTime, ert.wOutDateTime, CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, ert.wTelbSessionID
		FROM Rollsmary.dbo.eRollTran AS ert WITH (NOLOCK)
		LEFT JOIN #TelebetTranAPlayBEX ttapb ON ttapb.AdmissionID = ert.wTelbSessionID
	), cteAllRollTranDtl AS
	(
		SELECT RowID,wRolling, wYear, wMonth , wTranNo, wCurrCode 
		FROM Rollsmary.arch.vwRollTranDtl WITH (NOLOCK) 
		WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT RowID,wRolling, wYear, wMonth , wTranNo, wCurrCode 
		FROM Rollsmary.dbo.eRollTranDtl WITH (NOLOCK)
	)
	SELECT
	   rt.wAgentCodeIn,
	   rt.wCompNo,
	   rt.wCageCodeIn,
	   rt.wTranNo,
	   (CASE WHEN ISNULL(rt.wShowType,'') IN ('', 'BX', 'BEX', 'E') THEN rd.wRolling ELSE 0 END) AS wRollingAPlay,    	
	   (CASE WHEN ISNULL(rt.wShowType,'') IN ('B', 'BG', 'BE') THEN rd.wRolling ELSE 0 END) AS wRollingBPlay,	
	   rd.wRolling,
	   rt.wCurrCode,
	   rt.wInDateTime,
	   rt.wOutDateTime,
	   rt.wTelbSessionID,
	   wType = CASE WHEN ISNULL(rt.wShowType,'') IN ('', 'BX', 'BEX', 'E') THEN 'A' WHEN ISNULL(rt.wShowType,'') IN ('B', 'BG', 'BE') THEN 'B' END
    INTO #sAllRoll
	FROM cteAllRollTranDtl rd WITH (NOLOCK)
    INNER JOIN cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
	INNER JOIN #sSubAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn

    WHERE ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E', 'B', 'BG', 'BE')
	   AND rd.wCurrCode = @pCurrCode 

	;WITH cteRoll AS
	(
		SELECT
				rt.wAgentCodeIn,
				rt.wCompNo,
				rt.wCageCodeIn,
				rt.wTranNo,	  
				SUM(rt.wRollingAPlay) AS wRollingAPlay,		
				SUM(rt.wRollingBPlay) AS wRollingBPlay,		
				SUM(rt.wRolling) AS wRolling,
				rt.wCurrCode,
				rt.wInDateTime,
				rt.wOutDateTime,
				rt.wTelbSessionID,
				rt.wType
		FROM #sAllRoll rt
		INNER JOIN #sSubAgentCodeIn al ON rt.wAgentCodeIn = al.wAgentCodeIn
		GROUP BY rt.wAgentCodeIn,rt.wCompNo,rt.wCageCodeIn,rt.wTranNo,rt.wCurrCode,rt.wInDateTime,rt.wOutDateTime,rt.wTelbSessionID,rt.wType
	),cteTelebetTranInfo_EasyBet AS(
		SELECT vttieb.wSessionID, vttieb.wType, vttieb.wWinLoss 
		FROM Rollsmary.arch.vwTelebetTranInfo_EasyBet vttieb WITH(NOLOCK) 
		WHERE @sUseArchTelebetTranInfo_EasyBet = 'Y'
		UNION ALL
		SELECT ettieb.wSessionID, ettieb.wType, ettieb.wWinLoss 
		FROM Rollsmary.dbo.eTelebetTranInfo_EasyBet ettieb WITH(NOLOCK)
	),cteTelebetTran AS(
		SELECT vtt.wSessionID, vtt.wCustomerRid 
		FROM Rollsmary.arch.vwTelebetTran vtt WITH(NOLOCK) 
		WHERE @sUseArchTelebetTran = 'Y'
		UNION ALL
		SELECT ett.wSessionID, ett.wCustomerRid 
		FROM Rollsmary.dbo.eTelebetTran ett WITH(NOLOCK)
	), cteWinloss AS
	(
		SELECT pt.RollTranNo AS wRollTranNo, MAX(pt.CheckOutDT) as wRealEndTime, MAX(pt.UpdDT) as wUpdDt
		FROM dbo.PitTran pt WITH (nolock)
		WHERE pt.RollTranNo in (Select wTranNo from cteRoll)
		GROUP BY pt.RollTranNo
	),cteAllRollTran AS				
	(
		SELECT vrt.wTranNo, vrt.wShowType, vrt.wTelbSessionID 
		FROM Rollsmary.arch.vwRollTran vrt WITH (NOLOCK) 
		WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT ert.wTranNo, CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, ert.wTelbSessionID 
		FROM Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
		LEFT JOIN #TelebetTranAPlayBEX ttapb ON ttapb.AdmissionID = ert.wTelbSessionID
	), cteWinlossR_Cust AS
	(
		SELECT pt.RollTranNo AS wRollTranNo,
			   ptc.ReferRID AS wCustomerRid,
			   pt.CheckInDT AS wRealStartTime,
			   pt.CheckOutDT AS wRealEndTime,
			   ptr.WinLoss AS wWinloss,
			  (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN ptr.WinLoss ELSE 0 END) AS wWinlossAPlay,			 
			  (CASE WHEN ISNULL(ert.wShowType, '') IN ('B', 'BG', 'BE') THEN ptr.WinLoss ELSE 0 END) AS wWinlossBPlay			 
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN dbo.PitTranRoll ptr WITH (NOLOCK) ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		INNER JOIN dbo.PitTranCust ptc WITH (NOLOCK) ON ptc.PitTranRID=pt.RowID
		INNER JOIN cteWinloss d ON d.wRollTranNo = pt.RollTranNo AND d.wRealEndTime = pt.CheckOutDT AND d.wUpdDt = pt.UpdDT
		INNER JOIN cteAllRollTran ert ON pt.RollTranNo = ert.wTranNo	
	),cteWinlossR_EasyBet AS(
		SELECT r.wTranNo AS wRollTranNo, 
			   tt.wCustomerRid, 
			   NULL AS wRealStartTime, 
			   NULL AS wRealEndTime, 
			   SUM(ttieb.wWinLoss) AS wWinLoss,
			   ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(tt.wSessionID IS NULL, 0,ttieb.wWinLoss) ELSE 0 END), 0) AS wWinLossAPlay,
			   ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' AND ISNULL(ert.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(tt.wSessionID IS NULL, 0,ttieb.wWinLoss) ELSE 0 END), 0) AS wWinLossBPlay	
		FROM cteRoll r
		INNER JOIN cteTelebetTran tt ON tt.wSessionID = r.wTelbSessionID
		INNER JOIN cteTelebetTranInfo_EasyBet ttieb ON ttieb.wSessionID = r.wTelbSessionID
		INNER JOIN cteAllRollTran AS ert ON r.wTranNo = ert.wTranNo							
		WHERE ttieb.wType = 'DAY_END_SETTLE'
		GROUP BY r.wTranNo, tt.wCustomerRid
	),cteWinlossR AS ( 
		SELECT wrc.wRollTranNo,wrc.wCustomerRid,wrc.wRealStartTime,wrc.wRealEndTime,wrc.wWinLoss,wrc.wWinlossAPlay,wrc.wWinlossBPlay 
		FROM cteWinlossR_Cust wrc 
		UNION ALL
		SELECT wreb.wRollTranNo,wreb.wCustomerRid,wreb.wRealStartTime,wreb.wRealEndTime,wreb.wWinLoss,wreb.wWinLossAPlay,wreb.wWinLossBPlay  
		FROM cteWinlossR_EasyBet wreb
	),ctePitTranCustType AS (
		SELECT pt.RowID,pt.RollTranNo,ptc.CustType,ptc.CustName FROM dbo.PitTran pt INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID=pt.RowID
	),cte AS ( 
		SELECT ISNULL(cust.wCustCName, ISNULL(ptct.CustName,a.wCName))  AS wCustCName,
			   rt.wAgentCodeIn AS wAgentCodeIn,
			   a.wAgentCode_Display AS wAgentCode_Display,
			   a.wCName AS wAgentCName,
			   rt.wType,
			   ISNULL(winloss.wRealStartTime,rt.wInDateTime) AS wCheckInDateTime,
			   ISNULL(winloss.wRealEndTime,rt.wOutDateTime) AS wCheckOutDateTime,
			   rt.wCurrCode AS wCurrCode,
			   rt.wRollingAPlay,					
			   rt.wRollingBPlay,				
			   rt.wRolling AS wRoll,
			   ISNULL(winloss.wWinloss,0) AS wWinLoss,
			   ISNULL(winloss.wWinlossAPlay,0) AS wWinlossAPlay,					
			   ISNULL(winloss.wWinlossBPlay,0) AS wWinLossBPlay					 
		FROM cteRoll rt
		INNER JOIN Rollsmary.dbo.mCompany AS com with (NOLOCK) ON rt.wCompNo = com.wCompNo
		INNER JOIN Rollsmary.dbo.mAgent a with (NOLOCK) ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN cteWinLossR AS winloss ON winloss.wRollTranNo=rt.wTranNo
		LEFT JOIN ctePitTranCustType ptct ON rt.wTranNo=ptct.RollTranNo 			
		LEFT JOIN Rollsmary.dbo.mCustomer AS cust with (nolock) on cust.RowID=winloss.wCustomerRid AND ptct.CustType IN ('OWNER','AUTH','BOSS') 
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON winloss.wCustomerRid = ma.RowID AND ptct.CustType IN ('OWNER','AUTH','BOSS')
		INNER JOIN Rollsmary.dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = rt.wCageCodeIn	
	),cteResult AS (
		SELECT wCustCName, wAgentCodeIn, wAgentCode_Display, wAgentCName, wType, wCheckInDateTime, wCheckOutDateTime,wCurrCode,
		     wRollingAPlay AS  wRoll,wWinlossAPlay AS  wWinLoss
		FROM cte
		WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND wType = 'A' 
		UNION ALL
		SELECT wCustCName, wAgentCodeIn, wAgentCode_Display, wAgentCName, wType, wCheckInDateTime, wCheckOutDateTime,wCurrCode,
		     wRollingBPlay AS wRoll,wWinLossBPlay AS  wWinLoss
		FROM cte
		WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = ''))  AND wType = 'B' 
		UNION ALL
		SELECT	wCustCName, wAgentCodeIn, wAgentCode_Display, wAgentCName, wType, wCheckInDateTime, wCheckOutDateTime,wCurrCode,
		     wRoll,wWinLoss
		FROM cte
		WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''
	)
	INSERT INTO #sRtnLst (
		CustCName,
		TotalRolling,       -- 下線轉碼
		Type ,            -- 轉碼類型(A(A數)/B(B數) 
		AgentCodeIn ,		-- 代理
		AgentCode_Display , -- 戶口
	    AgentCName,		-- 戶口名稱
		CheckInDateTime,	-- 入場時間
		CheckOutDateTime,	-- 離場時間
		CurrCode,			-- 貨幣
		Rolling,			-- 轉碼數
		WinLoss			    -- 輸贏數
	)
	SELECT cr.wCustCName,
		0,
		cr.wType ,
		cr.wAgentCodeIn ,
		cr.wAgentCode_Display,
		cr.wAgentCName ,
		cr.wCheckInDateTime ,
		cr.wCheckOutDateTime ,
		cr.wCurrCode ,
		ISNULL(cr.wRoll,0) ,
		ISNULL(cr.wWinLoss,0) 
	FROM cteResult cr

	SELECT @sTotalRolling = SUM(ISNULL(srl.Rolling,0)) 
	FROM #sRtnLst srl 

	SELECT srl.CustCName,
           @sTotalRolling AS TotalRolling,
           srl.Type,
           srl.AgentCodeIn,
           srl.AgentCode_Display,
           srl.AgentCName,
           srl.CheckInDateTime,
           srl.CheckOutDateTime,
           srl.CurrCode,
           srl.Rolling,
           srl.WinLoss 
	FROM #sRtnLst srl
	ORDER BY srl.CheckOutDateTime DESC

	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX
	IF OBJECT_ID('tempdb..#sAllRoll') IS NOT NULL
		DROP TABLE #sAllRoll
		
END




GO
