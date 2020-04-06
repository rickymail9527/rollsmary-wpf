SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetCounterRollingRollTran 10 ,'', '-1'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetCounterRollingRollTran_Offline]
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
		wCName				nvarchar(30),     	     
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
		wIsOfflineData		CHAR(1)
	)
	SELECT * FROM @sRtn sr RETURN
	*/
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM RollsMary.dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	
	CREATE TABLE #sExAgentList (
		wAgentCodeIn	VARCHAR(14)
        PRIMARY KEY (wAgentCodeIn)
	)
	INSERT INTO #sExAgentList(wAgentCodeIn)	SELECT rAgentCodeIn FROM RollsMary.dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);
    
	---------------------------------------------------------------------
	CREATE TABLE #sOtherLineGrpAccLst (
		wAgentCodeIn VARCHAR(14)
	)
	--------------------------------------------------------------------------------------
	-- All Roll Tran Data
	;With cteAllWriteRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
			wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
			wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
			wIsSkipNation, wSettleCurrCode, 'Y' AS wIsOfflineData
		from RollsMary_Offline.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
			wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
			wRefNoOperate, wRefNoForeign, wRefNoBPlay , wTableType, wShowType, wPlayType, wTelbSessionID, wIsSCGunner, wTableCheckOutAmt, wTips, wWinLoss,
			wIsSkipNation, wSettleCurrCode, 'Y' AS wIsOfflineData
		from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS 
	(
		Select vrt.RowID, vrt.wCompNo, vrt.wCageCodeIn, vrt.wTranNo, vrt.wDate, vrt.wShift, vrt.wInDateTime, vrt.wOutDateTime, vrt.wCounter, vrt.wRollCount, vrt.wChipCode, vrt.wAgentCodeIn, 
			vrt.wCurrCode, vrt.wCardCode, vrt.wRolling, vrt.wRollingKey, vrt.wCustWinLoss, vrt.wStatus, vrt.wStatus_Place, vrt.wStatus_SMS, vrt.wPeriodCodeIn, vrt.wUpdBy, vrt.wUpdDt,
			vrt.wRefNoOperate, vrt.wRefNoForeign, vrt.wRefNoBPlay , vrt.wTableType, vrt.wShowType, vrt.wPlayType, vrt.wTelbSessionID, vrt.wIsSCGunner, vrt.wTableCheckOutAmt, vrt.wTips, vrt.wWinLoss,
			vrt.wIsSkipNation, vrt.wSettleCurrCode, 'N' AS wIsOfflineData
		from RollsMary.arch.vwRollTran vrt WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON vrt.wTranNo = wrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		UNION ALL
		Select ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode, ert.wAgentCodeIn, 
			ert.wCurrCode, ert.wCardCode, ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn, ert.wUpdBy, ert.wUpdDt,
			ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay , ert.wTableType, ert.wShowType, ert.wPlayType, ert.wTelbSessionID, ert.wIsSCGunner, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss,
			ert.wIsSkipNation, ert.wSettleCurrCode, 'N' AS wIsOfflineData
		from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON ert.wTranNo = wrt.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS (
		SELECT *
		FROM cteAllWriteRollTran
		UNION ALL
		SELECT *
		FROM cteAllReadRollTran
	)
	Select rt.* Into #sAllRollTran
	From cteAllRollTran rt WITH (NOLOCK)
	WHERE (rt.wTranNo = @pTranNo OR (ISNULL(@pTranNo, '-1') = '-1' AND wStatus = 'O')) 
	AND (rt.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)

	;With cteAllRollTranDtl AS
	(
		SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wIsLocalCapital 
		FROM RollsMary_Offline.arch.vwRollTranDtl vrtd WITH (nolock)
			INNER JOIN #sAllRollTran rt ON vrtd.wTranNo = rt.wTranNo
		WHERE vrtd.wSeqNo = 1

		UNION ALL
		
		SELECT ertd.RowID, ertd.wTranNo, ertd.wSeqNo, ertd.wIsLocalCapital 
		FROM RollsMary_Offline.dbo.eRollTranDtl ertd WITH (nolock)
			INNER JOIN #sAllRollTran rt ON ertd.wTranNo = rt.wTranNo
		WHERE ertd.wSeqNo = 1

		UNION ALL

		SELECT vrtd.RowID, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wIsLocalCapital 
		FROM RollsMary.arch.vwRollTranDtl vrtd WITH (nolock)
			INNER JOIN #sAllRollTran rt ON vrtd.wTranNo = rt.wTranNo
		WHERE vrtd.wSeqNo = 1

		UNION ALL

		SELECT ertd.RowID, ertd.wTranNo, ertd.wSeqNo, ertd.wIsLocalCapital 
		FROM RollsMary.dbo.eRollTranDtl ertd WITH (nolock)
			INNER JOIN #sAllRollTran rt ON ertd.wTranNo = rt.wTranNo
		WHERE ertd.wSeqNo = 1
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	
	--------------------------------------------------------------------------------------------------------------------------------

	--Add Other line group account list in temp table.
	INSERT INTO #sOtherLineGrpAccLst (wAgentCodeIn)
	SELECT mac.wValue
	FROM RollsMary.dbo.mAgentCategory mac
	WHERE mac.wType = 'OTHER_LINEGRP_ACC'

 --   SELECT wTranNo INTO #sFilterTranNo FROM eRollTran WITH (NOLOCK) 
	--WHERE wCompNo = @pCompNo 
	--GROUP BY wTranNo
	
	IF (ISNULL(@pTranNo, '-1') = '-1')
	BEGIN
		;WITH cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCustomerRid FROM RollsMary.dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCustomerRid FROM RollsMary.arch.vwTelebetTran AS vtt WITH (nolock)
		), cteRollingDtl AS (
			SELECT DISTINCT wBatchGuid, wRefNo FROM dbo.eRollingCentreDtl ercd WHERE ercd.wStatus = 'O' AND ercd.wType = 'ROLLING' AND (ercd.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		)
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
					 ISNULL(rt.wRefNoBPlay, ''),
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
			(CASE WHEN (olgal.wAgentCodeIn IS NOT NULL) THEN 'Y' ELSE 'N' END) AS wIsOtherLineGrpAcc,
			(CASE WHEN (mctl.wCustomerID IS null) THEN ' ' ELSE rt.wIsSCGunner END) AS wIsSCGunner,
            wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'),
			rt.wTableCheckOutAmt,rt.wTips,rt.wWinLoss, rt.wIsSkipNation, rt.wSettleCurrCode,
			ISNULL(ercd.wBatchGuid, '') AS wBatchGuid,
			ISNULL(erc.wRefNo, '') AS wATARefNo, 
			rt.wIsOfflineData
		FROM
			#sAllRollTran rt (nolock)
		INNER JOIN
    		RollsMary.dbo.mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
		LEFT JOIN 
			RollsMary.dbo.mCustomerTelebetLog mctl WITH (NOLOCK) ON rt.wAgentCodeIn = mctl.wAgentCodeIn AND rt.RowID = mctl.wRollTranID AND rt.wTelbSessionID = mctl.wSessionID AND mctl.wSessionID <> -1 AND mctl.wRollTranID <> -1 AND mctl.wType = 'CUSTLOG'
		LEFT JOIN 
			#sOtherLineGrpAccLst olgal ON olgal.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN
        	#sAllRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo AND rtd.wSeqNo = 1
		LEFT JOIN 
			cteAllTelebetTran ett ON ett.wSessionID = rt.wTelbSessionID AND ett.wSessionID <> 0
		LEFT JOIN 
			RollsMary.dbo.mCustomer mc ON ett.wCustomerRid = mc.RowID
		LEFT JOIN 
			cteRollingDtl AS ercd ON rt.wTranNo = ercd.wRefNo 
		LEFT JOIN
			RollsMary.dbo.eRollingCentre erc ON erc.wBatchGuid = ercd.wBatchGuid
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
		WHERE
    		rt.wCompNo = @pCompNo
		AND
			((@pLineGrp = '' AND NOT EXISTS (SELECT 1 FROM #sExAgentList WHERE wAgentCodeIn=aLineGrp.wAgentCodeIn)) OR aLineGrp.wLineGrp = @pLineGrp  OR aLineGrp.wViewGrp = @pLineGrp)
		AND
    		rt.wStatus = 'O'
		ORDER BY (CASE WHEN (olgal.wAgentCodeIn IS NOT NULL) THEN 'Y' ELSE 'N' END), rt.wStatus DESC, wCustWinLoss, wSort1, wSort2

	END
	ELSE -- get by tranNo
	BEGIN
		;WITH cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCustomerRid FROM RollsMary.dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCustomerRid FROM RollsMary.arch.vwTelebetTran AS vtt WITH (nolock)
		)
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
					 ISNULL(rt.wRefNoBPlay, ''),
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			rt.wTableType, 
			rt.wShowType,
			rt.wPlayType,
			(CASE WHEN ((rt.wTelbSessionID = 0 OR rt.wTelbSessionID = 9999999999) OR (mc.wCustCName IS NOT NULL)) THEN -1 ELSE rt.wTelbSessionID END) AS wTelbSessionID,
			(CASE WHEN (mctl.wCustomerID IS NOT NULL) THEN mctl.wCustomerID WHEN (mc.wCustCName IS NOT NULL) THEN mc.wTelbCustomerID ELSE '' END) AS wTelebetCustID,
			(CASE WHEN (olgal.wAgentCodeIn IS NOT NULL) THEN 'Y' ELSE 'N' END) AS wIsOtherLineGrpAcc,
			(CASE WHEN (mctl.wCustomerID IS null) THEN ' ' ELSE rt.wIsSCGunner END) AS wIsSCGunner,
            wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'),
			rt.wTableCheckOutAmt,rt.wTips,rt.wWinLoss, rt.wIsSkipNation, rt.wSettleCurrCode,
			IIF(ISNULL(ercd.wBatchGuid, '') = '' AND ISNULL(rt.wShowType, '') IN ('', 'BX'), '', ercd.wBatchGuid) AS wBatchGuid,
			IIF(ISNULL(erc.wRefNo, '') = '' AND ISNULL(rt.wShowType, '') IN ('', 'BX'), '', erc.wRefNo) AS wATARefNo, 
			rt.wIsOfflineData
		FROM
			#sAllRollTran rt (nolock)
		INNER JOIN
    		RollsMary.dbo.mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
		LEFT JOIN 
			RollsMary.dbo.mCustomerTelebetLog mctl WITH (NOLOCK) ON rt.wAgentCodeIn = mctl.wAgentCodeIn AND rt.RowID = mctl.wRollTranID AND rt.wTelbSessionID = mctl.wSessionID AND mctl.wSessionID <> -1 AND mctl.wRollTranID <> -1 AND mctl.wType = 'CUSTLOG'
		LEFT JOIN 
			#sOtherLineGrpAccLst olgal ON olgal.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN
        	#sAllRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo AND rtd.wSeqNo = 1
		LEFT JOIN 
			cteAllTelebetTran ett ON ett.wSessionID = rt.wTelbSessionID AND ett.wSessionID <> 0
		LEFT JOIN 
			RollsMary.dbo.mCustomer mc ON ett.wCustomerRid = mc.RowID
		  LEFT JOIN RollsMary.dbo.eRollingCentreDtl AS ercd ON rt.wTranNo = ercd.wRefNo AND ercd.wType = 'ROLLING'
		  LEFT JOIN RollsMary.dbo.eRollingCentre erc ON erc.wBatchGuid = ercd.wBatchGuid
		WHERE
    		rt.wTranNo = @pTranNo
		ORDER BY (CASE WHEN (olgal.wAgentCodeIn IS NOT NULL) THEN 'Y' ELSE 'N' END), wCustWinLoss, wSort1,wSort2
	END

	IF OBJECT_ID('tempdb..#sExAgentList') IS NOT NULL
		DROP TABLE #sExAgentList
END

GO
