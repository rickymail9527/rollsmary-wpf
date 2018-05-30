SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetMthEndAdjustRptForMembership] (
	/*
	exec  [dbo].[spqGetMthEndAdjustRptForMembership] '201212', '1,2,3'
*/
	@pYearMth varchar(6)
	,@pParams NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON
	/* For edmx 
	DECLARE @sMthEndAdjustRptForMembership Table
	(
		-- Show Expense Which is not Agent Type (不是戶口卡而消費存在)
		wAgentCode NVARCHAR(20)
		,wAgentCodeIn varchar(14)
		,wCName NVARCHAR(30)
		,wType NVARCHAR(10)
		,wStatus NVARCHAR(2)
		-- Show Expense Which is not Card B Type (卡消費用左錯誤戶口 (eg. AA1A))
		,wDate DATETIME
		,wCurDateTime DATETIME
		,wAmount NUMERIC(18, 4)
		,wExpGroup NVARCHAR(10)
		,
		-- Show Card Expense not match with agent Code (卡消費戶口 與卡主戶口不同)
		wCardAgentCode NVARCHAR(20)
		,CardCodeIn NVARCHAR(10)
		,wCardNo NVARCHAR(20)
		,RowID BIGINT
		,wCompNo INT
		,wCageCodeIn varchar(14)
		,wTranNo varchar(14)
		,wShift NVARCHAR(1)
		,wCardCodeIn NVARCHAR(10)
		,wCustName NVARCHAR(30)
		,wShopName NVARCHAR(30)
		,wExpTypeCode NVARCHAR(30)
		,wExpTargetCode VARCHAR(30)
		,wExpCode NVARCHAR(30)
		,wExpSubCode1 NVARCHAR(30)
		,wCurCode NVARCHAR(5)
		,wRoomNo NVARCHAR(20)
		,wRoomCfmCode NVARCHAR(20)
		,wRoomBookDt DATETIME
		,wRoomCheckInDt DATETIME
		,wRoomDeptDt DATETIME
		,wNight INT
		,wUnit INT
		,wPrice NUMERIC(18, 4)
		,wRoomExpAmt NUMERIC(18, 4)
		,wExpLocation NVARCHAR(2)
		,wVoucherNo NVARCHAR(400)
		,wVoucherDt DATETIME
		,wRemark NVARCHAR(500)
		,wPeriodCodeIn varchar(14)
		,wExpType NVARCHAR(2)
		,wDeductType NVARCHAR(2)
		,wPrtPage INT
		,wPrtRow INT
		,wTotSetAmt NUMERIC(18, 4)
		,wUpdBy BIGINT
		,wUpdDt DATETIME
		,wRefRid BIGINT
		,wReferId VARCHAR(40)
		,wExpSite VARCHAR(10)
		,wReferUpdBy NVARCHAR(30)
		,wSettleInstantTranNo varchar(14)
		,wEliteCodeIn NVARCHAR(18)
		,wIsAdj NVARCHAR(1)
		,wReportType NVARCHAR(50)
		);	   
	Select * from @sMthEndAdjustRptForMembership;return;
*/
	Create Table #sMthEndAdjustRptForMembership  (
		-- Show Expense Which is not Agent Type (不是戶口卡而消費存在)
		wAgentCode NVARCHAR(20)
		,wAgentCodeIn varchar(14)
		,wCName NVARCHAR(30)
		,wType NVARCHAR(10)
		,wStatus NVARCHAR(2)
		-- Show Expense Which is not Card B Type (卡消費用左錯誤戶口 (eg. AA1A))
		,wDate DATETIME
		,wCurDateTime DATETIME
		,wAmount NUMERIC(18, 4)
		,wExpGroup NVARCHAR(10)
		,
		-- Show Card Expense not match with agent Code (卡消費戶口 與卡主戶口不同)
		wCardAgentCode NVARCHAR(20)
		,CardCodeIn VARCHAR(14)
		,wCardNo VARCHAR(50)
		,RowID BIGINT
		,wCompNo INT
		,wCageCodeIn varchar(14)
		,wTranNo varchar(14)
		,wShift VARCHAR(1)
		,wCardCodeIn VARCHAR(14)
		,wCustName NVARCHAR(30)
		,wShopName NVARCHAR(30)
		,wExpTypeCode NVARCHAR(30)
		,wExpTargetCode VARCHAR(30)
		,wExpCode NVARCHAR(30)
		,wExpSubCode1 NVARCHAR(30)
		,wCurCode VARCHAR(3)
		,wRoomNo NVARCHAR(20)
		,wRoomCfmCode NVARCHAR(20)
		,wRoomBookDt DATETIME
		,wRoomCheckInDt DATETIME
		,wRoomDeptDt DATETIME
		,wNight INT
		,wUnit INT
		,wPrice NUMERIC(18, 4)
		,wRoomExpAmt NUMERIC(18, 4)
		,wExpLocation NVARCHAR(2)
		,wVoucherNo NVARCHAR(400)
		,wVoucherDt DATETIME
		,wRemark NVARCHAR(500)
		,wPeriodCodeIn varchar(14)
		,wExpType VARCHAR(2)
		,wDeductType VARCHAR(2)
		,wPrtPage INT
		,wPrtRow INT
		,wTotSetAmt NUMERIC(18, 4)
		,wUpdBy BIGINT
		,wUpdDt DATETIME
		,wRefRid BIGINT
		,wReferId VARCHAR(40)
		,wExpSite VARCHAR(10)
		,wReferUpdBy NVARCHAR(30)
		,wSettleInstantTranNo varchar(14)
		,wEliteCodeIn VARCHAR(14)
		,wIsAdj VARCHAR(1)
		,wReportType NVARCHAR(50)
		)

	DECLARE @srNotAgentExpense VARCHAR(1) = ''
		,@srNotCardBExpense VARCHAR(1) = ''
		,@srDiffExpenseWithAgentCode VARCHAR(1) = ''

	-------------------------------------------------------------------------------------------------------------
	SELECT @srNotAgentExpense = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '1'
		) t

	SELECT @srNotCardBExpense = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '2'
		) t

	SELECT @srDiffExpenseWithAgentCode = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '3'
		) t

	IF (@srNotAgentExpense = '1')
	BEGIN
		-- Show Expense Which is not Agent Type (不是戶口卡而消費存在)
		INSERT INTO #sMthEndAdjustRptForMembership (
			wAgentCode
			,wAgentCodeIn
			,wCName
			,wType
			,wStatus
			,wReportType
			)
		SELECT m.wAgentCode
			,m.wAgentCodeIn
			,m.wCName
			,m.wType
			,m.wStatus
			,'rNotAgentExpense'
		FROM mSettlePeriod s
		INNER JOIN eExpTran e
			ON e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = e.wAgentCodeIn
		WHERE s.wYear + s.wMonth = @pYearMth
			AND (
				m.wType != 'AGENT'
				OR e.wAgentCodeIn IS NULL
				OR e.wAgentCodeIn = ''
				)
			AND m.wAgentCodeIn NOT IN ('2100018644', '9000028912') -- 調整卡
			AND e.wAmount <> 0
		GROUP BY wAgentCode
			,m.wAgentCodeIn
			,m.wCName
			,m.wType
			,m.wStatus
	END

	IF (@srNotCardBExpense = '2')
	BEGIN
		-- Show Expense Which is not Card B Type (卡消費用左錯誤戶口 (eg. AA1A))
		INSERT INTO #sMthEndAdjustRptForMembership (
			wAgentCode
			,wCName
			,wDate
			,wCurDateTime
			,wAmount
			,wExpGroup
			,wReportType
			)
		SELECT m.wAgentCode
			,c.wCName
			,e.wDate
			,e.wCurDateTime
			,e.wAmount
			,e.wExpGroup
			,'rNotCardBExpense'
		FROM mSettlePeriod s
		INNER JOIN eExpTran e
			ON e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = e.wAgentCodeIn
		INNER JOIN mCompany c
			ON c.wCompNo = e.wCompNo
		WHERE s.wYear + s.wMonth = @pYearMth
			AND m.wType = 'AGENT'
			AND upper(RIGHT(m.wAgentCode, 1)) BETWEEN 'a' AND 'z'
		ORDER BY wAgentCode
	END

	IF (@srDiffExpenseWithAgentCode = '3')
	BEGIN
		-- Show Card Expense not match with agent Code (卡消費戶口 與卡主戶口不同)
		INSERT INTO #sMthEndAdjustRptForMembership (
			wCardAgentCode
			,CardCodeIn
			,wCardNo
			,wAgentCode
			,RowID
			,wCompNo
			,wCageCodeIn
			,wTranNo
			,wDate
			,wCurDateTime
			,wShift
			,wAgentCodeIn
			,wCardCodeIn
			,wCustName
			,wShopName
			,wExpTypeCode
			,wExpTargetCode
			,wExpCode
			,wExpSubCode1
			,wCurCode
			,wRoomNo
			,wRoomCfmCode
			,wRoomBookDt
			,wRoomCheckInDt
			,wRoomDeptDt
			,wNight
			,wUnit
			,wPrice
			,wRoomExpAmt
			,wAmount
			,wExpLocation
			,wVoucherNo
			,wVoucherDt
			,wRemark
			,wPeriodCodeIn
			,wExpType
			,wExpGroup
			,wDeductType
			,wPrtPage
			,wPrtRow
			,wTotSetAmt
			,wUpdBy
			,wUpdDt
			,wRefRid
			,wReferId
			,wExpSite
			,wReferUpdBy
			,wSettleInstantTranNo
			,wEliteCodeIn
			,wIsAdj
			,wReportType
			)
		SELECT a1.wAgentCode AS wCardAgentCode
			,ac.wCardCodeIn
			,ac.wCardNo
			,a.wAgentCode
			,e.RowID
			,e.wCompNo
			,e.wCageCodeIn
			,e.wTranNo
			,e.wDate
			,e.wCurDateTime
			,e.wShift
			,e.wAgentCodeIn
			,e.wCardCodeIn
			,e.wCustName
			,e.wShopName
			,e.wExpTypeCode
			,e.wExpTargetCode
			,e.wExpCode
			,e.wExpSubCode1
			,e.wCurCode
			,e.wRoomNo
			,e.wRoomCfmCode
			,e.wRoomBookDt
			,e.wRoomCheckInDt
			,e.wRoomDeptDt
			,e.wNight
			,e.wUnit
			,e.wPrice
			,e.wRoomExpAmt
			,e.wAmount
			,e.wExpLocation
			,e.wVoucherNo
			,e.wVoucherDt
			,e.wRemark
			,e.wPeriodCodeIn
			,e.wExpType
			,e.wExpGroup
			,e.wDeductType
			,e.wPrtPage
			,e.wPrtRow
			,e.wTotSetAmt
			,e.wUpdBy
			,e.wUpdDt
			,e.wRefRid
			,e.wReferId
			,e.wExpSite
			,e.wReferUpdBy
			,e.wSettleInstantTranNo
			,e.wEliteCodeIn
			,e.wIsAdj
			,'rDiffExpenseWithAgentCode'
		FROM mSettlePeriod s
		INNER JOIN eExpTran e
			ON e.wCompNo = s.wCompNo
				AND e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN mCompany m
			ON m.wCompNo = e.wCompNo
		INNER JOIN mAgent a
			ON a.wAgentCodeIn = e.wAgentCodeIn
		INNER JOIN mAgentCard ac
			ON ac.wCardCodeIn = e.wCardCodeIn
		INNER JOIN mAgent a1
			ON a1.wAgentCodeIn = ac.wAgentCodeIn
		WHERE s.wYear + s.wMonth = @pYearMth
			AND e.wDeductType != 'X'
			AND ac.wAgentCodeIn <> e.wAgentCodeIn
	END

	SELECT *
	FROM #sMthEndAdjustRptForMembership

	IF OBJECT_ID('tempdb..#sMthEndAdjustRptForMembership') IS NOT NULL
		DROP TABLE #sMthEndAdjustRptForMembership
END




GO
