SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--上/下數 > 場面管理 
CREATE PROCEDURE [spq].[GetRptCustWinLossTranDisplay]
    @pCompNo			 INT,
    @pLineGrp			 NVARCHAR(10),
    @pPlaceExcludeLineGrp NVARCHAR(20),
    @pLocation			 VARCHAR(50),
    @pLocationGrp		 VARCHAR(15),
    @pDate			 DATETIME
AS
BEGIN
    SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

			DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchBPlayTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)
									
		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    ;WITH cteAllRollTran AS
    (
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wTranNo,
		  wIsOperateTran,
		  wTelbSessionID,
		  wRefNoBPlay,
		  wChipCode,
		  wCurrCode,
		  wCardCode,
		  wAgentStaffName
	   FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   SELECT
		  RowID,
		  wAgentCodeIn,
		  wTranNo,
		  wIsOperateTran,
		  wTelbSessionID,
		  wRefNoBPlay,
		  wChipCode,
		  wCurrCode,
		  wCardCode,
		  wAgentStaffName
	   FROM dbo.eRollTran WITH (NOLOCK)
    ),
	    cteAgentBal AS
    (
	   SELECT
		  mab.wAgentCodeIn,
		  mab.wCurrCode,
		  SUM(mab.wStoreCashChip) AS wStoreCashChip,
		  SUM(mab.wMthInterestAmt) AS wMthInterestAmt
	   FROM dbo.mAgentBal mab
	   INNER JOIN dbo.mCompany mc ON mab.wCompNo = mc.wCompNo
	   GROUP BY mab.wAgentCodeIn,
			  mab.wCurrCode
    ),
	    cteAllBPlayTran AS
    (
	   SELECT wCapLimitAmt, wRefNo, RowID, wAgentCodeIn FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT wCapLimitAmt, wRefNo, RowID, wAgentCodeIn FROM arch.vwBPlayTran AS vbpt WHERE @sUseArchBPlayTran = 'Y'
    ),
	    cteAllBPlayTranDtl AS
    (
	   SELECT wSeqNo, RowID FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wSeqNo, RowID FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArchBPlayTran = 'Y'
    ),
	    cteAllBPlayTranAgent AS
    (
	   SELECT wBPlayTranRID, wAgentCodeIn, wRatio FROM dbo.eBPlayTranAgent AS ebpta
	   UNION ALL
	   SELECT wBPlayTranRID, wAgentCodeIn, wRatio FROM arch.vwBPlayTranAgent AS vbpta WHERE @sUseArchBPlayTran = 'Y'
    ),
		cteAllCreditTran AS 
	(
		SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
		cteAllCustWinLossTran AS 
	(
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wCurrCode, wOperateType,
		wPlayType, wRealEndTime, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRouteSessionID, wRouteUsrID, wRollingAmt,
		wBatchNo, wAgentType
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wCurrCode, wOperateType,
		wPlayType, wRealEndTime, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRouteSessionID, wRouteUsrID, wRollingAmt,
		wBatchNo, wAgentType 
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	),
	cteAllRollTranDtlBPlay AS (
		SELECT wTranNo, wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT wTranNo, wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp WHERE @sUseArchRollTran = 'Y'
     ),
	    cteView AS
    (
	   SELECT
		  cwt.RowID,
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
		  CASE WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN CAST(rt.wTelbSessionID AS VARCHAR(35))ELSE cwt.wRouteSessionID END AS wRouteSessionID,
		  rt.wRefNoBPlay,
		  bpd.wSeqNo AS wBPlaySeqNo,
		  bpa.wRatio AS wBPlayRatio,
		  bp.wCapLimitAmt AS wBPlayCapLimitAmt,
		  cwt.wAgentType,
		  rt.wChipCode
	   FROM cteAllCustWinLossTran AS cwt
	   LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON cwt.wRollTranNo = rt.wTranNo
	   LEFT OUTER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
	   LEFT OUTER JOIN
		   (	  SELECT
				 wAgentCodeIn,
				 SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
			  FROM cteAllCreditTran WITH (NOLOCK)
			  WHERE wStatus = 'O'
			  GROUP BY wAgentCodeIn
		   ) AS ct ON rt.wAgentCodeIn = ct.wAgentCodeIn
	   LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = cwt.wUpdBy
	   LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = cwt.wCompNo
	   LEFT OUTER JOIN dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
	   LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK) ON d.wTableCodeIn = cwt.wTableCodeIn
	   LEFT OUTER JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
									AND rt.wCurrCode = ab.wCurrCode
	   --LEFT OUTER JOIN [dbo].[eOperateTranDtl] AS otd
	   LEFT OUTER JOIN opt.eOPTranDtlSection AS otd --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
		  ON otd.wRollTranNo = rt.wTranNo
	   LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp ON rbp.wTranNo = rt.wTranNo
	   LEFT OUTER JOIN cteAllBPlayTranDtl AS bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
	   LEFT OUTER JOIN cteAllBPlayTran AS bp ON bp.wRefNo = rt.wRefNoBPlay
	   LEFT OUTER JOIN cteAllBPlayTranAgent AS bpa ON bpa.wBPlayTranRID = bp.RowID
										    AND bpa.wAgentCodeIn = bp.wAgentCodeIn
    )
    SELECT
	   cteView.RowID,
	   cteView.wCompNo,
	   cteView.wLineGrp,
	   cteView.wViewGrp,
	   cteView.wRollTranNo,
	   cteView.wCompLocation,
	   cteView.wCompLocationGrp,
	   cteView.wDate,
	   cteView.wStatus,
	   cteView.wStartTime,
	   cteView.wSort1,
	   cteView.wSort2,
	   cteView.wSort3,
	   cteView.wEndTime,
	   cteView.wRoomCName,
	   cteView.wAgentCode_Display,
	   cteView.wAgentCName,
	   cteView.wCapitalRemark,
	   cteView.wLeaveRemark,
	   cteView.wWinLoss,
	   cteView.wRefNoBPlay,
	   cteView.wUpdByCName
    FROM cteView
    WHERE ((	ISNULL(@pCompNo, 0) <> 0
			AND cteView.wCompNo = @pCompNo
		 )
		 OR ISNULL(@pCompNo, 0) = 0
		)
		AND ((   ISNULL(@pLineGrp, '') = ''
			    OR cteView.wLineGrp = @pLineGrp
			    OR cteView.wViewGrp = @pLineGrp
			)
			OR (	  cteView.wRollTranNo = ''
				  OR cteView.wRollTranNo IS NULL
			)
		    )
		AND (   ISNULL(cteView.wLineGrp, '') = ''
			   OR ISNULL(cteView.wLineGrp, '')NOT IN (SELECT item FROM dbo.fnSplit(@pPlaceExcludeLineGrp, ',') )
		    )
		AND (   ISNULL(@pLocation, '') = ''
			   OR cteView.wCompLocation = @pLocation
		    )
		AND (   ISNULL(@pLocationGrp, '') = ''
			   OR cteView.wCompLocationGrp = @pLocationGrp
		    )
		AND (   @pDate IS NULL
			   OR cteView.wDate = @pDate
		    );
END;


GO
