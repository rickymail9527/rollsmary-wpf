
--上/下數 > 場面管理 
CREATE PROCEDURE [spq].[GetRptCustWinLossTranDisplay] @pCompNo INT,
	@pLineGrp NVARCHAR(10),
	@pPlaceExcludeLineGrp NVARCHAR(20),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pDate DATETIME
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAgentBal
	AS (
		SELECT mab.wAgentCodeIn,
			mab.wCurrCode,
			SUM(mab.wStoreCashChip) AS wStoreCashChip,
			SUM(mab.wMthInterestAmt) AS wMthInterestAmt
		FROM [dbo].[mAgentBal] mab
		INNER JOIN [dbo].[mCompany] mc
			ON mab.wCompNo = mc.wCompNo
		GROUP BY mab.wAgentCodeIn,
			mab.wCurrCode
		),
	cteView
	AS (
		SELECT cwt.RowID,
			c.wLocation AS wCompLocation,
			c.wLocationGrp AS wCompLocationGrp,
			cwt.wCompNo,
			cwt.wCageCodeIn,
			cwt.wRollTranNo,
			cwt.wDate,
			ISNULL(mc.wCustCName, N'') AS wCustName,
			cwt.wCapitalAmt,
			cwt.wCapitalRemark,
			cwt.wLeaveRemark,
			cwt.wCustRemark,
			cwt.wLikeRemark,
			cwt.wStartTime,
			cwt.wEndTime,
			cwt.wWinLoss,
			cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD,
			cwt.wTableCodeIn,
			cwt.wRealStartTime,
			cwt.wCurrCode,
			cwt.wFxRate,
			cwt.wOperateType,
			cwt.wPlayType,
			cwt.wRealEndTime,
			cwt.wStatus,
			cwt.wRemark,
			cwt.wUpdBy,
			cwt.wUpdDt,
			a.wAgentCodeIn,
			a.wAgentCode,
			rt.wCardCode,
			a.wLineGrp,
			a.wViewGrp,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wCreateDate,
			a.wAccountType,
			a.wSort1,
			a.wSort2,
			a.wSort3,
			ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(ct.wCapitalAmt, 0) AS wShareAmt,
			ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
			cwt.wCustomerRid,
			rt.wAgentStaffName,
			u.wCName AS wUpdByCName,
			c.wCName AS wCompCName,
			cwt.wRollingAmt,
			cwt.wBatchNo,
			a.wAgentCode_Display,
			d.wTableCName AS wTableName,
			d.wRoomCName,
			mc.wEliteCodeIn,
			rt.wIsOperateTran,
			otd.RowID AS wOperateTranDtlRID,
			otd.wStatusOperate AS wOpStatusOperate,
			otd.wStatusPlace AS wOpStatusPlace,
			otd.wAmount AS wOpAmount,
			otd.wRolling AS wOpRolling,
			otd.wWinLoss AS wOpWinLoss,
			cwt.wRouteUsrID,
			CASE WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN CAST(rt.wTelbSessionID AS VARCHAR(35)) ELSE cwt.wRouteSessionID 
				END AS wRouteSessionID,
			rt.wRefNoBPlay,
			bpd.wSeqNo AS wBPlaySeqNo,
			bpa.wRatio AS wBPlayRatio,
			bp.wCapLimitAmt AS wBPlayCapLimitAmt,
			cwt.wAgentType,
			rt.wChipCode
		FROM [dbo].[eCustWinLossTran] AS cwt
		LEFT OUTER JOIN [dbo].[eRollTran] AS rt
			ON cwt.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN [dbo].[mAgent] AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN (
			SELECT wAgentCodeIn,
				SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
								wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
			FROM [dbo].[eCreditTran] WITH (NOLOCK)
			WHERE wStatus = 'O'
			GROUP BY wAgentCodeIn
			) AS ct
			ON rt.wAgentCodeIn = ct.wAgentCodeIn
		LEFT OUTER JOIN [dbo].[mUsr] AS u WITH (NOLOCK)
			ON u.RowID = cwt.wUpdBy
		LEFT OUTER JOIN [dbo].[mCompany] AS c WITH (NOLOCK)
			ON c.wCompNo = cwt.wCompNo
		LEFT OUTER JOIN [dbo].[mCustomer] AS mc
			ON cwt.wCustomerRid = mc.RowID
		LEFT OUTER JOIN [dbo].[mTable] AS d WITH (NOLOCK)
			ON d.wTableCodeIn = cwt.wTableCodeIn
		LEFT OUTER JOIN cteAgentBal AS ab
			ON rt.wAgentCodeIn = ab.wAgentCodeIn
				AND rt.wCurrCode = ab.wCurrCode
		LEFT OUTER JOIN [dbo].[eOperateTranDtl] AS otd
			ON otd.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN [dbo].[eRollTranDtlBPlay] AS rbp
			ON rbp.wTranNo = rt.wTranNo
		LEFT OUTER JOIN [dbo].[eBPlayTranDtl] AS bpd
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		LEFT OUTER JOIN [dbo].[eBPlayTran] AS bp
			ON bp.wRefNo = rt.wRefNoBPlay
		LEFT OUTER JOIN [dbo].[eBPlayTranAgent] AS bpa
			ON bpa.wBPlayTranRID = bp.RowID
				AND bpa.wAgentCodeIn = bp.wAgentCodeIn
		)
	SELECT RowID,
		wCompNo,
		wLineGrp,
		wViewGrp,
		wRollTranNo,
		wCompLocation,
		wCompLocationGrp,
		wDate,
		wStatus,
		wStartTime,
		wSort1,
		wSort2,
		wSort3,
		wEndTime,
		wRoomCName,
		wAgentCode_Display,
		wAgentCName,
		wCapitalRemark,
		wLeaveRemark,
		wWinLoss,
		wRefNoBPlay,
		wUpdByCName
	FROM cteview
	WHERE (
			(
				ISNULL(@pCompNo, 0) <> 0
				AND wCompNo = @pCompNo
				)
			OR ISNULL(@pCompNo, 0) = 0
			)
		AND (
			(
				ISNULL(@pLineGrp, '') = ''
				OR wLineGrp = @pLineGrp
				OR wViewGrp = @pLineGrp
				)
			OR (
				wRollTranNo = ''
				OR wRollTranNo IS NULL
				)
			)
		AND (
			ISNULL(wLineGrp, '') = ''
			OR ISNULL(wLineGrp, '') NOT IN (
				SELECT item
				FROM [dbo].[fnSplit](@pPlaceExcludeLineGrp, ',')
				)
			)
		AND (
			ISNULL(@pLocation, '') = ''
			OR wCompLocation = @pLocation
			)
		AND (
			ISNULL(@pLocationGrp, '') = ''
			OR wCompLocationGrp = @pLocationGrp
			)
		AND (
			@pDate IS NULL
			OR wDate = @pDate
			)
END
