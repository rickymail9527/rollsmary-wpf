SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	前身vwCustWinLossTranDisplay
*/
 CREATE PROCEDURE [dbo].[spqCustWinLossTranDisplay]
 AS
 BEGIN

 
--DECLARE @sResult TABLE (
--RowID  bigint                    ,
--wCompLocation  varchar(50)		 ,
--wCompLocationGrp  varchar(15)	 ,
--wCompNo  int					 ,
--wCageCodeIn  varchar(14)		 ,
--wRollTranNo  varchar(14)		 ,
--wDate  date						 ,
--wCustName  nvarchar(30)			 ,
--wCapitalAmt  numeric(18, 4)		 ,
--wCapitalRemark  nvarchar(1000)	 ,
--wLeaveRemark  nvarchar(200)		 ,
--wCustRemark  nvarchar(200)		 ,
--wLikeRemark  nvarchar(200)		 ,
--wStartTime  datetime2(7)		 ,
--wEndTime  datetime2(7)			 ,
--wWinLoss  numeric(18, 4)		 ,
--wWinLossHKD  numeric(31, 10)	 ,
--wTableCodeIn  varchar(14)		 ,
--wRealStartTime  datetime2(7)	 ,
--wCurrCode  varchar(3)			 ,
--wFxRate  numeric(12, 6)			 ,
--wOperateType  varchar(5)		 ,
--wPlayType  varchar(10)			 ,
--wRealEndTime  datetime2(7)		 ,
--wStatus  char(1)			     ,
--wRemark  nvarchar(500)			 ,
--wUpdBy  bigint				 ,	 
--wUpdDt  datetime2(7)			 ,
--wAgentCodeIn  varchar(14)		 ,
--wAgentCode  nvarchar(20)		 ,
--wAgentCode_Old  nvarchar(20)	 ,
--wCardCode  nvarchar(5)			 ,
--wLineGrp  nvarchar(10)			 ,
--wViewGrp  nvarchar(10)			 ,
--wAgentCName  nvarchar(50)		 ,
--wAgentEName  nvarchar(40)		 ,
--wCreateDate  datetime2(7)		 ,
--wAccountType  varchar(10)		 ,
--wSort1  nvarchar(20)			 ,
--wSort2  nvarchar(20)			 ,
--wSort3  nvarchar(20)			 ,
--wMthInterestAmt  numeric(38, 6)	 ,
--wShareAmt  numeric(38, 4)		 ,
--wStoreCashChip  numeric(38, 6)	 ,
--wCustomerRid  bigint			 ,
--wAgentStaffName  nvarchar(50)	 ,
--wUpdByCName  nvarchar(30)		 ,
--wCompCName  nvarchar(30)		 ,
--wRollingAmt  numeric(18, 4)		 ,
--wBatchNo  varchar(14)			 ,
--wAgentCode_Display  nvarchar(30) ,
--wTableName  nvarchar(30)		 ,
--wRoomCName  nvarchar(50)		 ,
--wEliteCodeIn  varchar(14)		 ,
--wIsOperateTran  char(1)			 ,
--wOperateTranDtlRID  bigint		 ,
--wOpStatusOperate  varchar(5)	 ,
--wOpStatusPlace  varchar(5)		 ,
--wOpAmount  numeric(18, 4)		 ,
--wOpRolling  numeric(18, 4)		 ,
--wOpWinLoss  numeric(18, 4)		 ,
--wRouteUsrID  varchar(50)		 ,
--wRouteSessionID  varchar(50)	 ,
--wRefNoBPlay  varchar(200)		 ,
--wBPlaySeqNo  int				 ,
--wBPlayRatio  numeric(18, 4)		 ,
--wBPlayCapLimitAmt  numeric(18, 4),
--wAgentType  varchar(15)			 ,
--wChipCode  varchar(10)			 ,
--wIsShareGame  char(1)			 ,
--wIsGambleTableUp  char(1)		 ,
--wGambleTableUpAmt  numeric(18, 4),
--wPotentialSMS  char(1)			 ,
--wSMSRemark  nvarchar(200)		 ,
--wShowSMSRemark  char(1)			 ,
--wCageCName  nvarchar(30)
--)
--SELECT * FROM @sResult
--RETURN;

  
CREATE TABLE #sPitCapital (
	PitTranRID				BIGINT,
	TotalCapitalAmt			NUMERIC(18,4),
	CapitalDisplay			NVARCHAR(1000)
)

CREATE TABLE #sPitLeave(
    PitTranRID BIGINT,
    LeaveDisplay NVARCHAR(2000)
);

CREATE TABLE #sPitWinLoss(
    PitTranRID BIGINT,
    WinLoss NUMERIC(18, 4),
	Rolling NUMERIC(18, 4),
    IsShiftSum CHAR(1)
);

CREATE TABLE #sPitTranRID(
	RowID BIGINT,
	AgentCodeIn VARCHAR(14)
)


INSERT INTO #sPitTranRID
(
    RowID,
    AgentCodeIn
)
SELECT RowID, AgentCodeIn FROM SUNERP.dbo.PitTran
WHERE RecStatus IN ('A', 'T')


	;WITH cteCapitalRemark AS (		
		SELECT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sPitTranRID sptr
			ON sptr.RowID = ptc.PitTranRID
		LEFT JOIN SUNERP.dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
	)			
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		TotalCapitalAmt,
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		SUM(clr.Amt),
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteCapitalRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID
	
	UPDATE srll SET srll.CapitalDisplay = LEFT(srll.CapitalDisplay, LEN(srll.CapitalDisplay)-1)
	FROM #sPitCapital srll
	WHERE LEN(srll.CapitalDisplay) > 2


	;WITH cteLeaveRemark AS (
		SELECT
			ptc.PitTranRID,
			ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sPitTranRID srl
			ON srl.RowID = ptc.PitTranRID
		LEFT JOIN SUNERP.dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN SUNERP.dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'
	)
	INSERT INTO #sPitLeave
	(
	    PitTranRID,
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteLeaveRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteLeaveRemark clr
	GROUP BY clr.PitTranRID


	UPDATE srll SET srll.LeaveDisplay = LEFT(srll.LeaveDisplay, LEN(srll.LeaveDisplay)-1)
	FROM #sPitLeave srll
	WHERE LEN(srll.LeaveDisplay) > 2

		-- 拎最新既PitTranRoll Record			
	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.WinLoss,
			ptr.Rolling,
			ptr.IsShiftSum
		FROM sunerp.dbo.PitTranRoll ptr	
		INNER JOIN #sPitTranRID sptr
			ON sptr.RowID = ptr.PitTranRID
		WHERE ptr.RecStatus = 'A'
	)
	INSERT INTO #sPitWinLoss
	(
	    PitTranRID,
	    WinLoss,
	    Rolling,
	    IsShiftSum
	)
	SELECT 
		ptr.PitTranRID,
		ptr.WinLoss,
		ptr.Rolling,
		ptr.IsShiftSum
	FROM cteTmpPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1 

	;WITH AgentList
	AS (
	SELECT DISTINCT AgentCodeIn FROM #sPitTranRID)
	,cteAgentBal
	AS (
	SELECT mab.wAgentCodeIn,
		mab.wCurrCode,
		SUM(mab.wStoreCashChip) AS wStoreCashChip,
		SUM(mab.wMthInterestAmt) AS wMthInterestAmt
	FROM dbo.mAgentBal AS mab
	INNER JOIN dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
	INNER JOIN AgentList al ON al.AgentCodeIn = mab.wAgentCodeIn	
	GROUP BY mab.wAgentCodeIn, mab.wCurrCode)

	
		SELECT pt.RowID,
			   c.wLocation AS wCompLocation,
               c.wLocationGrp AS wCompLocationGrp,
               pt.CompNo AS wCompNo,
               pt.CageCodeIn AS wCageCodeIn,
			   pt.RollTranNo AS wRollTranNo,
               pt.PitDate AS wDate,
			   ISNULL(ptc.CustName, N'') AS wCustName,
			   ISNULL(spc.TotalCapitalAmt, 0) AS wCapitalAmt,
			   ISNULL(spc.CapitalDisplay, '') AS wCapitalRemark,
			   ISNULL(spl.LeaveDisplay, '') AS wLeaveRemark,
			   ptc.CustRemark AS wCustRemark,
			   NULL AS wLikeRemark,
               pt.CheckInDT AS wStartTime,
               pt.CheckOutDT AS wEndTime,
			   spwl.WinLoss AS wWinLoss, 
			   spwl.WinLoss * ISNULL(pt.FxRate, 1) AS wWinLossHKD,
			   CAST(pts.TableRID AS varchar(14)) AS wTableCodeIn,
			   pt.CheckInDT AS wRealStartTime,
			   pt.CurrCode AS wCurrCode,
			   pt.FxRate AS wFxRate,
			   pt.OperateType AS wOperateType,
			   pt.PlayType AS wPlayType,
			   pt.CheckOutDT AS wRealEndTime,
			   pt.RecStatus AS wStatus,
			   pt.Remark AS wRemark,
			   pt.UpdBy AS wUpdBy,
			   pt.UpdDT AS wUpdDt,
			   a.wAgentCodeIn,
			   a.wAgentCode,
			   a.wAgentCode_Old,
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
			   ptc.ReferRID AS wCustomerRid,
			   rt.wAgentStaffName,
			   u.wCName AS wUpdByCName,
			   c.wCName AS wCompCName,
			   spwl.Rolling AS wRollingAmt,
			   pt.RowID AS wBatchNo,
			   a.wAgentCode_Display,
			   d.wTableCName AS wTableName,
			   d.wRoomCName,
			   NULL AS wEliteCodeIn,
			   rt.wIsOperateTran,
			   otd.RowID AS wOperateTranDtlRID,
			   otd.wStatusOperate AS wOpStatusOperate,
			   otd.wStatusPlace AS wOpStatusPlace,
			   otd.wAmount AS wOpAmount,
			   otd.wRolling AS wOpRolling,
			   otd.wWinLoss AS wOpWinLoss,
			   NULL AS wRouteUsrID,
			   CASE WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN CAST(rt.wTelbSessionID AS VARCHAR(35)) ELSE NULL END AS wRouteSessionID,
			   rt.wRefNoBPlay,
			   bpd.wSeqNo AS wBPlaySeqNo,
			   bpa.wRatio AS wBPlayRatio,
			   bp.wCapLimitAmt AS wBPlayCapLimitAmt,
			   pt.AgentType AS wAgentType, 
			   rt.wChipCode,
			   CASE WHEN pt.AgentType = 'AGENT' THEN 'Y' ELSE 'N' END AS wIsShareGame,
			   pts.IsTableUp AS wIsGambleTableUp,
			   pts.TableUpAmt AS wGambleTableUpAmt,
			   ptsms.PotentialSMS AS wPotentialSMS,
			   pt.SMSRemark AS wSMSRemark,
			   ' ' AS wShowSMSRemark,
			   mcg.wCName AS wCageCName
			   FROM sunerp.dbo.PitTran pt
			   INNER JOIN #sPitTranRID sptr ON sptr.RowID = pt.RowID
			   INNER JOIN sunerp.dbo.PitTranSMS ptsms ON ptsms.PitTranRID = sptr.RowID AND ptsms.RecStatus = 'A'
			   LEFT OUTER JOIN dbo.eRollTran AS rt
				ON pt.RollTranNo = rt.wTranNo
			   LEFT OUTER JOIN dbo.mAgent AS a
					ON rt.wAgentCodeIn = a.wAgentCodeIn
			    LEFT OUTER JOIN
			(
				SELECT wAgentCodeIn,
				SUM( CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
				FROM dbo.eCreditTran WITH (NOLOCK)
				WHERE (wStatus = 'O')
				GROUP BY wAgentCodeIn
			) AS ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
			LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
				ON u.RowID = pt.UpdBy
			LEFT OUTER JOIN sunerp.dbo.PitTranSeat pts 
				ON pts.PitTranRID = sptr.RowID  AND pts.RecStatus = 'A'
			LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK)
				ON c.wCompNo = pt.CompNo
			LEFT OUTER JOIN SUNERP.dbo.PitTranCust AS ptc
				ON pt.RowID = ptc.PitTranRID AND ptc.CustType = 'CUST'
			LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
				ON d.wTableCodeIn = pts.TableRID
			LEFT OUTER JOIN cteAgentBal AS ab
				ON rt.wAgentCodeIn = ab.wAgentCodeIn
				   AND rt.wCurrCode = ab.wCurrCode
			LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
				ON otd.wRollTranNo = rt.wTranNo
			LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
				ON rbp.wTranNo = rt.wTranNo
			LEFT OUTER JOIN dbo.eBPlayTranDtl AS bpd
				ON bpd.RowID = rbp.wBPlayTranDtlRID
			LEFT OUTER JOIN dbo.eBPlayTran AS bp
				ON bp.wRefNo = rt.wRefNoBPlay
			LEFT OUTER JOIN dbo.eBPlayTranAgent AS bpa
				ON bpa.wBPlayTranRID = bp.RowID
				   AND bpa.wAgentCodeIn = bp.wAgentCodeIn
			LEFT OUTER JOIN dbo.mCage AS mcg WITH (NOLOCK)
				ON mcg.wCageCodeIn = pt.CageCodeIn
			LEFT OUTER JOIN #sPitWinLoss spwl 
				ON spwl.PitTranRID = sptr.RowID
			LEFT OUTER JOIN #sPitCapital spc 
				ON spc.PitTranRID = sptr.RowID
			LEFT OUTER JOIN #sPitLeave spl 
				ON spl.PitTranRID = sptr.RowID


	
		IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital	

		IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL 
		DROP TABLE #sPitLeave	
		
		IF OBJECT_ID('tempdb..#sPitTranRID') IS NOT NULL 
		DROP TABLE #sPitTranRID	

		IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss	
	

		
 END


GO
