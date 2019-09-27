SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetCounterRollingRollTran 10 ,'', '-1'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetCounterRollingRollTran]
(
	@pCompNo			INT,
    @pLineGrp			NVARCHAR(10),
	@pTranNo			VARCHAR(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sRtn TABLE(
		RowID				bigint,   
		wCompNo				int, 
		wCageCodeIn			varchar(14),     	     
		wTranNo				varchar(14),     	     
		wDate				date,
		wShift				char(1),     
		wInDateTime			datetime2(7),  
		wOutDateTime		datetime2(7),    
		wCounter			varchar(2),     	     
		wRollCount			varchar(2),     	     
		wChipCode			varchar(10),     	     
		wAgentCodeIn		varchar(14),     	     
		wCurrCode			varchar(3),	     	     
		wCardCode			nvarchar(5),	     	     
		wRolling			numeric(22,4), 
		wRollingKey			numeric(22,4), 
		wCustWinLoss		numeric(22,4), 
		wStatus				char(1),	     
		wStatus_Place		char(1),	     
		wStatus_SMS			char(1),	     
		wPeriodCodeIn		varchar(14),	     	     
		wUpdBy				bigint,
		wUpdDt				datetime2(7),  
		wAgentCode			nvarchar(20),     	     
		wCName				nvarchar(50),     	     
		wAgentCode_Display	nvarchar(30),     	     
		wLineGrp			nvarchar(10),     	     
		wAgentType			varchar(50),     	     
		wSort1				nvarchar(20),    	     
		wSort2				nvarchar(20),    	     
		wSort3				nvarchar(20),    	     
		wRefNo				varchar(602),     	     
		wOperateRefNo		varchar(200),     	     
		wForeignRefNo		varchar(200),    	     
		wBPlayRefNo			varchar(200),     	     
		wTableType			varchar(10),    	     
		wShowType			varchar(3),
		wPlayType     	    varchar(10),
		wTelbSessionID      bigint,
		wTelebetCustID      varchar(35),
		wIsOtherLineGrpAcc	VARCHAR(1),
		wIsSCGunner			Char(1),
        wIsLocalCapital		CHAR(1),
		wTableCheckOutAmt	numeric(18,4),
		wTips				numeric(18,4),
		wWinLoss			numeric(18,4),
		wIsSkipNation		CHAR(1),
		wSettleCurrCode		VARCHAR(3),
		wBatchGuid			VARCHAR(30),
		wATARefNo			VARCHAR(30),
		wIsSuspend			char(1),
		TelbTranVer         int

	)
	SELECT * FROM @sRtn sr RETURN
	--*/
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	
	CREATE TABLE #sExAgentList (
		wAgentCodeIn	VARCHAR(14)
        PRIMARY KEY (wAgentCodeIn)
	)
	INSERT INTO #sExAgentList(wAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);
    
	---------------------------------------------------------------------
	--CREATE TABLE #sOtherLineGrpAccLst (
	--	wAgentCodeIn VARCHAR(14)
	--)
	--------------------------------------------------------------------------------------
	-- All Roll Tran Data
	--;With cteAllRollTran AS
	--(
	--	Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
	--		wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
	--		wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
	--		wIsSkipNation, wSettleCurrCode
	--	from arch.vwRollTran WITH (nolock)
	--	WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O')) 
	--	AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
	--	UNION ALL
	--	Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
	--		wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
	--		wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
	--		wIsSkipNation, wSettleCurrCode
	--	from dbo.eRollTran WITH (nolock)
	--	WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O')) 
	--	AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
	--)
	--Select rt.* Into #sAllRollTran
	--From cteAllRollTran rt WITH (NOLOCK)

	--;With cteAllRollTranDtl AS
	--(
	--	SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wIsLocalCapital 
	--	FROM arch.vwRollTranDtl vrtd WITH (nolock)
	--		INNER JOIN #sAllRollTran rt ON vrtd.wTranNo = rt.wTranNo
	--	WHERE vrtd.wSeqNo = 1

	--	UNION ALL
		
	--	SELECT ertd.RowID, ertd.wTranNo, ertd.wSeqNo, ertd.wIsLocalCapital 
	--	FROM dbo.eRollTranDtl ertd WITH (nolock)
	--		INNER JOIN #sAllRollTran rt ON ertd.wTranNo = rt.wTranNo
	--	WHERE ertd.wSeqNo = 1
	--)
	--Select rtd.* Into #sAllRollTranDtl
	--From cteAllRollTranDtl rtd
	
	--------------------------------------------------------------------------------------------------------------------------------

	--Add Other line group account list in temp table.
	--INSERT INTO #sOtherLineGrpAccLst (wAgentCodeIn)
	--SELECT mac.wValue
	--FROM dbo.mAgentCategory mac
	--WHERE mac.wType = 'OTHER_LINEGRP_ACC'

 --   SELECT wTranNo INTO #sFilterTranNo FROM eRollTran WITH (NOLOCK) 
	--WHERE wCompNo = @pCompNo 
	--GROUP BY wTranNo
	
	IF (ISNULL(@pTranNo, '-1') = '-1')
	BEGIN
		--;WITH cteAllTelebetTran AS (
		--	SELECT RowID, wSessionID, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wSessionID, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock)
		--), cteRollingDtl AS (
		--	SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'ROLLING' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		--), cteRollingDtl_Suspend AS (
		--	SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'R_SUSPEND' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		--)

		SELECT
			rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
			rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
			a.wAgentCode, 
			--(CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
			a.wCName, 
			a.wAgentCode_Display,
			--(CASE WHEN a.wLineGrp = 'V' THEN '('+a.wAgentCode_Old+')'+a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
			a.wLineGrp, a.wType AS wAgentType, a.wSort1, a.wSort2, a.wSort3,
			--wRefNo= ISNULL(mRefNo.wRefNo, ''),
			wRefNo = CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN '' ELSE rt.wRefNoOperate + ',' END + 
        			 CASE WHEN ISNULL(rt.wRefNoForeign, '') = '' THEN '' ELSE rt.wRefNoForeign + ',' END + 
					 CASE WHEN ISNULL(rt.wRefNoBPlay, '') = '' THEN '' ELSE rt.wRefNoBPlay + ',' END + 
					 (CASE WHEN ((ISNULL(rt.wTelbSessionID,0) = 0 OR rt.wTelbSessionID = 9999999999) OR (mc.wCustCName IS NOT NULL)) THEN '' ELSE CONVERT(VARCHAR,rt.wTelbSessionID) END),  -- 2019-03-22 加 wTelbSessionID
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			/*
			wOperateRefNo = ISNULL(opRefNo.wOperateRefNo, ''), 
			wForeignRefNo = ISNULL(foRefNo.wForeignRefNo, ''),
			wBPlayRefNo = ISNULL(wBPlayRefNo,''),
			*/
			rt.wTableType, 
			rt.wShowType,
			rt.wPlayType,
			(CASE WHEN ((rt.wTelbSessionID = 0 OR rt.wTelbSessionID = 9999999999) OR (mc.wCustCName IS NOT NULL)) THEN -1 ELSE rt.wTelbSessionID END) AS wTelbSessionID,
			(CASE WHEN (mctl.wCustomerID IS NOT NULL) THEN mctl.wCustomerID WHEN (mc.wCustCName IS NOT NULL) THEN mc.wTelbCustomerID ELSE '' END) AS wTelebetCustID,
			(CASE WHEN (olgal.wValue IS NOT NULL) THEN 'Y' ELSE 'N' END) AS wIsOtherLineGrpAcc,
			(CASE WHEN (mctl.wCustomerID IS null) THEN ' ' ELSE rt.wIsSCGunner END) AS wIsSCGunner,
            wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'),
			rt.wTableCheckOutAmt,rt.wTips,rt.wWinLoss, rt.wIsSkipNation, rt.wSettleCurrCode,
			ISNULL(ercd.wBatchGuid, '') AS wBatchGuid,
			ISNULL(erc.wRefNo, '') AS wATARefNo,
			CASE WHEN ISNULL(ercs.wBatchGuid,'') = '' THEN 'N' ELSE 'Y' END AS wIsSuspend,
			tt.TelbTranVer 
		FROM (
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
				wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
				wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
				wIsSkipNation, wSettleCurrCode
			from arch.vwRollTran WITH (nolock)
			WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O'
			)) 
			AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
				wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
				wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
				wIsSkipNation, wSettleCurrCode
			from dbo.eRollTran WITH (nolock)
			WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O'
			)) 
			AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		) rt
		INNER JOIN
    		mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
		LEFT JOIN 
			dbo.mCustomerTelebetLog mctl WITH (NOLOCK) ON rt.wAgentCodeIn = mctl.wAgentCodeIn AND rt.RowID = mctl.wRollTranID AND rt.wTelbSessionID = mctl.wSessionID AND mctl.wSessionID <> -1 AND mctl.wRollTranID <> -1 AND mctl.wType = 'CUSTLOG'
		LEFT JOIN 
			dbo.mAgentCategory olgal ON olgal.wType = 'OTHER_LINEGRP_ACC' AND olgal.wValue = rt.wAgentCodeIn
		LEFT JOIN
			(SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wIsLocalCapital 
			FROM arch.vwRollTranDtl vrtd WITH (nolock)
			WHERE vrtd.wSeqNo = 1

			UNION ALL
		
			SELECT ertd.RowID, ertd.wTranNo, ertd.wSeqNo, ertd.wIsLocalCapital 
			FROM dbo.eRollTranDtl ertd WITH (nolock)
			WHERE ertd.wSeqNo = 1) rtd ON rt.wTranNo = rtd.wTranNo
		LEFT JOIN 
			(SELECT RowID, wSessionID, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
			WHERE ett.wSessionID <> 0
			UNION ALL
			SELECT RowID, wSessionID, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock)
			WHERE vtt.wSessionID <> 0) ett ON ett.wSessionID = rt.wTelbSessionID AND ett.wSessionID <> 0
		LEFT JOIN 
			dbo.mCustomer mc ON ett.wCustomerRid = mc.RowID
		LEFT JOIN 
			(SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'ROLLING' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0))
			AS ercd ON rt.wTranNo = ercd.wRefNo 
		LEFT JOIN
			dbo.eRollingCentre erc ON erc.wBatchGuid = ercd.wBatchGuid
		LEFT JOIN 
			(SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'R_SUSPEND' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0))
			AS ercs ON rt.wTranNo = ercs.wRefNo 
	/*
		LEFT JOIN
			cteTempOperateRefNo opRefNo ON rt.wTranNo = opRefNo.wTranNo
		LEFT JOIN
			cteTempForeignRefNo foRefNo ON rt.wTranNo = foRefNo.wTranNo
		LEFT JOIN
			cteTempBPlayRefNo bpRefNo ON rt.wTranNo = bpRefNo.wTranNo
		LEFT JOIN
			cteTempMergerRefNo mRefNo ON rt.wTranNo = mRefNo.wTranNo
	*/
	   LEFT JOIN 
	        [SUNERP].dbo.TelebetTran tt ON tt.[AdmissionID] = rt.wTelbSessionID
	   LEFT JOIN
			#sExAgentList exAgnt ON exAgnt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		WHERE
    		rt.wCompNo = @pCompNo
		AND
			((@pLineGrp = '' AND exAgnt.wAgentCodeIn IS NULL) OR aLineGrp.wLineGrp = @pLineGrp  OR aLineGrp.wViewGrp = @pLineGrp)
		AND
    		rt.wStatus = 'O'
		ORDER BY (CASE WHEN ISNULL(ercs.wBatchGuid,'') = '' THEN 'N' ELSE 'Y' END),
		(CASE WHEN (olgal.wValue IS NOT NULL) THEN 'Y' ELSE 'N' END), rt.wStatus DESC, wCustWinLoss, wSort1, wSort2

	END
	ELSE -- get by tranNo
	BEGIN
		--;WITH cteAllTelebetTran AS (
		--	SELECT RowID, wSessionID, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wSessionID, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock)
		--), cteRollingDtl AS (
		--	SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wType = 'ROLLING' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		--), cteRollingDtl_Suspend AS (
		--	SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'R_SUSPEND' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		--)

		SELECT
			rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
			rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
			a.wAgentCode, 
			--(CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
			a.wCName, 
			a.wAgentCode_Display,
			--(CASE WHEN a.wLineGrp = 'V' THEN '('+a.wAgentCode_Old+')'+a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
			a.wLineGrp, a.wType AS wAgentType, a.wSort1, a.wSort2, a.wSort3,
			wRefNo = CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN '' ELSE rt.wRefNoOperate + ',' END + 
        			 CASE WHEN ISNULL(rt.wRefNoForeign, '') = '' THEN '' ELSE rt.wRefNoForeign + ',' END + 
					 CASE WHEN ISNULL(rt.wRefNoBPlay, '') = '' THEN '' ELSE rt.wRefNoBPlay + ',' END + 
					 (CASE WHEN ((ISNULL(rt.wTelbSessionID,0) = 0 OR rt.wTelbSessionID = 9999999999) OR (mc.wCustCName IS NOT NULL)) THEN '' ELSE CONVERT(VARCHAR,rt.wTelbSessionID) END),
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			rt.wTableType, 
			rt.wShowType,
			rt.wPlayType,
			(CASE WHEN ((rt.wTelbSessionID = 0 OR rt.wTelbSessionID = 9999999999) OR (mc.wCustCName IS NOT NULL)) THEN -1 ELSE rt.wTelbSessionID END) AS wTelbSessionID,
			(CASE WHEN (mctl.wCustomerID IS NOT NULL) THEN mctl.wCustomerID WHEN (mc.wCustCName IS NOT NULL) THEN mc.wTelbCustomerID ELSE '' END) AS wTelebetCustID,
			(CASE WHEN (olgal.wValue IS NOT NULL) THEN 'Y' ELSE 'N' END) AS wIsOtherLineGrpAcc,
			(CASE WHEN (mctl.wCustomerID IS null) THEN ' ' ELSE rt.wIsSCGunner END) AS wIsSCGunner,
            wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'),
			rt.wTableCheckOutAmt,rt.wTips,rt.wWinLoss, rt.wIsSkipNation, rt.wSettleCurrCode,
			ISNULL(ercd.wBatchGuid, '') AS wBatchGuid,
			ISNULL(erc.wRefNo, '') AS wATARefNo,
			CASE WHEN ISNULL(ercs.wBatchGuid,'') = '' THEN 'N' ELSE 'Y' END AS wIsSuspend,
		    tt.TelbTranVer
		FROM (
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
				wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
				wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
				wIsSkipNation, wSettleCurrCode
			from arch.vwRollTran WITH (nolock)
			WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O'
			)) 
			AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
				wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
				wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
				wIsSkipNation, wSettleCurrCode
			from dbo.eRollTran WITH (nolock)
			WHERE (wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O'
			)) 
			AND (wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		) rt 
		INNER JOIN
    		mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
		LEFT JOIN 
			dbo.mCustomerTelebetLog mctl WITH (NOLOCK) ON rt.wAgentCodeIn = mctl.wAgentCodeIn AND rt.RowID = mctl.wRollTranID AND rt.wTelbSessionID = mctl.wSessionID AND mctl.wSessionID <> -1 AND mctl.wRollTranID <> -1 AND mctl.wType = 'CUSTLOG'
		LEFT JOIN 
			dbo.mAgentCategory olgal ON olgal.wType = 'OTHER_LINEGRP_ACC' AND olgal.wValue = rt.wAgentCodeIn
		LEFT JOIN
        	(SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wIsLocalCapital 
			FROM arch.vwRollTranDtl vrtd WITH (nolock)
			WHERE vrtd.wSeqNo = 1

			UNION ALL
		
			SELECT ertd.RowID, ertd.wTranNo, ertd.wSeqNo, ertd.wIsLocalCapital 
			FROM dbo.eRollTranDtl ertd WITH (nolock)
			WHERE ertd.wSeqNo = 1) rtd ON rt.wTranNo = rtd.wTranNo
		LEFT JOIN 
			(SELECT RowID, wSessionID, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock)) ett ON ett.wSessionID = rt.wTelbSessionID AND ett.wSessionID <> 0
		LEFT JOIN 
			dbo.mCustomer mc ON ett.wCustomerRid = mc.RowID
		LEFT JOIN 
			(SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wType = 'ROLLING' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0))
			AS ercd ON rt.wTranNo = ercd.wRefNo 
		LEFT JOIN
			dbo.eRollingCentre erc ON erc.wBatchGuid = ercd.wBatchGuid
		LEFT JOIN 
			(SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'R_SUSPEND' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0))
			AS ercs ON rt.wTranNo = ercs.wRefNo 
		LEFT JOIN 
		    [SUNERP].dbo.TelebetTran tt ON tt.[AdmissionID] = rt.wTelbSessionID 
		WHERE
    		rt.wTranNo = @pTranNo
		ORDER BY (CASE WHEN ISNULL(ercs.wBatchGuid,'') = '' THEN 'N' ELSE 'Y' END),
		(CASE WHEN (olgal.wValue IS NOT NULL) THEN 'Y' ELSE 'N' END), wCustWinLoss, wSort1,wSort2
	END

	IF OBJECT_ID('tempdb..#sExAgentList') IS NOT NULL
		DROP TABLE #sExAgentList
	--IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
	--	DROP TABLE #sAllRollTranDtl
	--IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
	--	DROP TABLE #sAllRollTran
END







GO
