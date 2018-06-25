/*
	借貸批額報表
*/
CREATE PROCEDURE [spq].[GetRptCreditTran] (
	-- exec [dbo].[spqCreditTranReport] @pAgentCodeIn=N'1000048544',@pIncludeAll=N'',@pUcredit=0,@pUcreditShare=0,@pShareCredit=0,@pMthInt=0,@pCompNo=0,@pType=N'A',@pLineGrp=N'',@pCashLoan=0,@pYellowCredit=0,@pForeignCredit=0,@pIncludeDownLine=N'N',@pDirectCreditAcc='',@pSearchType=N'',@pFDate='1911-01-01 00:00:00',@pTDate='2014-09-25 10:00:10'
	--exec spqCreditTranReport N'1000010209',N'Y',0,0,0,0,0,N'A','',0,0,0,'N','','','2012-01-01','2014-08-09'
	--exec spq.GetRptCreditTran N'',N'',0,0,0,0,0, N'A','',0,0,0,'N', '','','2015-10-01','2016-11-16', 0
	@pAgentCodeIn VARCHAR(14) = '',
	@pIncludeAll VARCHAR(1), --Y for 所有記錄,O for 有效
	@pUcredit NUMERIC(18, 4),
	@pUcreditShare NUMERIC(18, 4),
	@pShareCredit NUMERIC(18, 4),
	@pMthInt NUMERIC(18, 4),
	@pCompNo INT,
	@pType VARCHAR(1), --A for all ,C for 可簽額,U for U可簽額, S for 股本, P for 海外股本, M for 月息 , L for 現金貸款,Y for 營運貸款,F for 海外貸款
	@pLineGrp NVARCHAR(10),
	@pCashLoan NUMERIC(18, 4),
	@pYellowCredit NUMERIC(18, 4),
	@pForeignCredit NUMERIC(18, 4),
	@pIncludeDownLine VARCHAR(1), --Y = 包所以下線 N= 之顯示自己
	@pDirectCreditAcc VARCHAR(1), --Y = 只顯示公司授信戶口
	@pIsLvl2Credit VARCHAR(1), -- Y = 只顯示二級授信
	@pSearchType VARCHAR(15), -- '' for All, 'IncreaseAmt' for 加額,'DecreaseAmt' for 減額,'StopM' for 停M,'CancelStopM' for 取消停M
	@pFDate DATETIME2,
	@pTDate DATETIME2,
	@pForeignCapital NUMERIC(18, 4)
	)
AS
BEGIN
	SET NOCOUNT ON

	--dbml
	/*
	declare @rtn table  (
		wAgentCode				nvarchar(40)
		,wAgentCode_Display		nvarchar(60)
		,wCName					nvarchar(60)
		,wTel					nvarchar(300)
		,wIDNo					varchar(50)
		,CompanyName			nvarchar(60)
		,wType					varchar(10)
		,wCreditDay				int not null
		,wCreditAmt				numeric(18,4)
		,wCreditAmtDiff			numeric(18,4)
		,wCapitalAmt			numeric(18,4)
		,wCapitalAmtDiff		numeric(18,4)
		,wCashLoanAmt			numeric(18,4)
		,wCashLoanAmtDiff		numeric(18,4)
		,wCreditCapitalAmt		numeric(18,4)
		,wCreditCapitalAmtDiff	numeric(18,4)
		,wCreditAmtYellow		numeric(18,4)
		,wCreditAmtYellowDiff	numeric(18,4)
		,wCreditAmtForeign		numeric(18,4)
		,wCreditAmtForeignDiff	numeric(18,4)
		,wRemark				nvarchar(1000)		
		,wURemark				varchar(20)
		,wPercent				numeric(18,4)
		,CreateDate				varchar(10)
		,wStatus				nvarchar(10)
		,wLineGrp				nvarchar(10)
		,wMasterCasinoCreditAmt	numeric(18,4)
		,wMasterCasinoCreditAmtDiff	numeric(18,4)
        ,wMthInterestAmt		numeric(18,6)
		,wUpdDt					datetime2(7)
		,wUpdateUser			nvarchar(60)
		,wUsrId					varchar(15)
		,wCurrCode				varchar(3)
		,wForeignCapitalAmt		numeric(18,4)
		,wForeignCapitalAmtDiff	numeric(18,4)
		,wRealOutstanding_Sum	numeric(18,4)
	)
	Select * from @rtn
	return
	*/
	DECLARE @rate DECIMAL;

	SET @rate = 10000;;

	WITH cteAgentBal
	AS (
		--SELECT
		--   	wAgentCodeIn, SUM(ab.wMthInterestAmt) AS wMthInterestAmt
		--   FROM
		--   	mAgentBal ab
		--   GROUP BY
		--   	wAgentCodeIn
		-- Since Agent balance has no currency rate
		SELECT wAgentCodeIn,
			wCurrCode,
			SUM(wAmountHKD * CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END) AS wMthInterestAmt
		FROM eCapitalTran
		WHERE wType = 'M'
			AND
			--(ISNULL(@pAgentCodeIn, '') !='' AND wAgentCodeIn = @pAgentCodeIn)	-- 20160919, marco, 臨時checking, 必需輸入AgentCodeIn
			(
				ISNULL(@pAgentCodeIn, '') = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
		GROUP BY wAgentCodeIn,
			wCurrCode
		),
	ctePenaltySetShare AS (
		SELECT wAgentCodeIn_Share, MAX(s.wCurDateTime) AS wLastCurDateTime
		FROM eIOUPenaltySet s
		INNER JOIN dbo.mCompany mc WITH (NOLOCK)
			ON s.wCompNo = mc.wCompNo
				AND mc.wLocationGrp = 'mac01'
		WHERE s.wType = 'D'
			AND s.wStatus = 'O'
			AND s.wAgentCodeIn_Share != ''
		GROUP BY wAgentCodeIn_Share
	),
	cteAgentCredit
	AS (
		SELECT
			--ct.RowID, 
			ct.wCompNo,
			ct.wAgentCodeIn,
			ct.wType,
			wCreditDay = ISNULL(ps.wCreditDay, 0),
			ct.wCreditAmt,
			wCashLoanAmt = ISNULL(ct.wCashLoanAmt, 0),
			ct.wCapitalAmt,
			ISNULL(ct.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
			--ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,
			--ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
			ISNULL(ct.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
			ISNULL(ps.wPenaltyRate, 0) AS wPercent,
			--ct.wGuarantorCodeIn, 
			ct.wCreateDate,
			ct.wRemark,
			ct.wStatus,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wURemark,
			ct.wCreditAmtYellow,
			ct.wCreditAmtForeign,
			--a.wAgentCode, 
			--a.wCName, a.wEName, 
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wViewGrp, 
			--a.wIsDirectCreditAcc,
			--u.wCName AS wUserCName, a.wAgentCode_Display,
			--ct.wCreditForeign_Type, ct.wCreditYellow_Type,
			ct.wCreditAmtDiff,
			ct.wCapitalAmtDiff,
			--ct.wMthInterestAmtDiff, 
			ct.wCreditCapitalAmtDiff,
			ct.wMasterCasinoCreditAmtDiff,
			ct.wCashLoanAmtDiff,
			ct.wCreditAmtYellowDiff,
			ct.wCreditAmtForeignDiff,
			ct.wURemarkDiff,
			ct.wCreditYellow_TypeDiff,
			ct.wCreditForeign_TypeDiff,
			--ct.wIOUContractNo, ct.wAuthBy,
			--ct.wLocationGrp, 
			ct.wCurrCode,
			--ct.wFxRate, 
			--ct.wExpiryDateTime, 
			ISNULL(ct.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
			ISNULL(ct.wForeignCapitalAmtDiff, 0) AS wForeignCapitalAmtDiff
		FROM dbo.eCreditTran ct WITH (NOLOCK)
		INNER JOIN dbo.mAgent a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN (
			SELECT DISTINCT v.wAgentCodeIn,
				(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wCreditDay WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wCreditDay_Share WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wCreditDay ELSE 0 END) AS wCreditDay,
				(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wPenaltyRate WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wPenaltyRate_Share WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wPenaltyRate ELSE 0 END) AS wPenaltyRate
			FROM dbo.mAgentLevel v WITH (NOLOCK)
			LEFT JOIN (
				SELECT wAgentCodeIn_Group,
					wCreditDay,
					wPenaltyRate
				FROM eIOUPenaltySet s
				INNER JOIN dbo.mCompany mc WITH (NOLOCK)
					ON s.wCompNo = mc.wCompNo
						AND mc.wLocationGrp = 'mac01'
				WHERE s.wType = 'D'
					AND s.wStatus = 'O'
					AND s.wAgentCodeIn_Share = ''
				) g
				ON g.wAgentCodeIn_Group = v.wLvlAgentCodeIn
			LEFT JOIN (
				SELECT wAgentCodeIn,
					wCreditDay,
					wPenaltyRate
				FROM eIOUPenaltySet s
				INNER JOIN dbo.mCompany mc WITH (NOLOCK)
					ON s.wCompNo = mc.wCompNo
						AND mc.wLocationGrp = 'mac01'
				WHERE s.wType = 'I'
					AND s.wStatus = 'O'
				) i
				ON i.wAgentCodeIn = v.wAgentCodeIn
			LEFT JOIN (
				SELECT s.wAgentCodeIn_Share,
					wCreditDay_Share,
					wPenaltyRate_Share
				FROM eIOUPenaltySet s
				INNER JOIN ctePenaltySetShare cpss
					ON cpss.wAgentCodeIn_Share = s.wAgentCodeIn_Share
						AND cpss.wLastCurDateTime = s.wCurDateTime
				) s
				ON s.wAgentCodeIn_Share = v.wAgentCodeIn
			WHERE v.wExpireYearMth = ''
				AND (
					g.wAgentCodeIn_Group IS NOT NULL
					OR i.wAgentCodeIn IS NOT NULL
					OR s.wAgentCodeIn_Share IS NOT NULL
					)
			) ps
			ON ps.wAgentCodeIn = ct.wAgentCodeIn
		WHERE (
				@pDirectCreditAcc = ''
				OR a.wIsDirectCreditAcc = @pDirectCreditAcc
				)
			AND (
				@pAgentCodeIn = ''
				OR (
					(
						@pIncludeDownLine = 'N'
						AND a.wAgentCodeIn = @pAgentCodeIn
						)
					OR (
						@pIncludeDownLine = 'Y'
						AND a.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%'
						)
					)
				)
			/*
		LEFT JOIN 
			  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
			  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
			  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
			  FROM mAgentBal ma
			  LEFT JOIN (
					SELECT *
					FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
					) mcp
					ON ma.wCurrCode = mcp.wCurr

			   GROUP BY wAgentCodeIn)
			   agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn
			   */
		),
	cteCreditInfo
	AS (
		SELECT wAgentCodeIn,
			(wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y) AS wRealOutstanding_Sum
		FROM dbo.mAgentCredit WITH (NOLOCK)
		WHERE wType = 'LIVE'
			AND (
				isnull(@pAgentCodeIn, '') = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
		)
	SELECT ma.wAgentCode,
		ma.wAgentCode_Display,
		ma.wCName,
		ma.wTel,
		ma.wIDNo,
		mc.wCName AS CompanyName,
		ec.wType,
		ec.wCreditDay,
		ec.wCreditAmt,
		ec.wCreditAmtDiff,
		ec.wCapitalAmt,
		ec.wCapitalAmtDiff,
		ec.wCashLoanAmt,
		ec.wCashLoanAmtDiff,
		isnull(ec.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
		ISNULL(ec.wCreditCapitalAmtDiff, 0) AS wCreditCapitalAmtDiff,
		isnull(ec.wCreditAmtYellow, 0) AS wCreditAmtYellow,
		isnull(ec.wCreditAmtYellowDiff, 0) AS wCreditAmtYellowDiff,
		isnull(ec.wCreditAmtForeign, 0) AS wCreditAmtForeign,
		isnull(ec.wCreditAmtForeignDiff, 0) AS wCreditAmtForeignDiff,
		ec.wRemark,
		ec.wURemark,
		ec.wPercent,
		convert(VARCHAR(10), ec.wCreateDate, 101) AS CreateDate,
		(CASE WHEN ec.wStatus = 'O' THEN N'有效' ELSE N'終止' END) AS wStatus,
		ec.wLineGrp,
		ec.wMasterCasinoCreditAmt,
		ec.wMasterCasinoCreditAmtDiff,
		CASE WHEN ISNULL(ec.wStatus, 'O') = 'O' THEN isnull(ab.wMthInterestAmt, 0) ELSE 0 END AS wMthInterestAmt,
		ec.wUpdDt,
		mu.wCName AS wUpdateUser,
		mu.wUsrId,
		isnull(ec.wCurrCode,'HKD') as wCurrCode,
		isnull(ec.wForeignCapitalAmt, 0) AS wForeignCapitalAmt,
		isnull(ec.wForeignCapitalAmtDiff, 0) AS wForeignCapitalAmtDiff,
		--全線總簽額
		isnull(crInfo.wRealOutstanding_Sum, 0) AS wRealOutstanding_Sum
	FROM dbo.mAgent AS ma WITH (NOLOCK)
	LEFT JOIN cteAgentCredit AS ec
		ON ma.wAgentCodeIn = ec.wAgentCodeIn
	LEFT JOIN dbo.mCompany AS mc WITH (NOLOCK)
		ON ec.wCompNo = mc.wCompNo
	LEFT JOIN cteAgentBal ab
		ON ma.wAgentCodeIn = ab.wAgentCodeIn
			AND ec.wCurrCode = ab.wCurrCode
	LEFT JOIN cteCreditInfo crInfo
		ON crInfo.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu WITH (NOLOCK)
		ON ec.wUpdBy = mu.RowID
	WHERE (
			@pLineGrp = ''
			OR ec.wLineGrp = @pLineGrp
			OR ec.wViewGrp = @pLineGrp --20170504  R#30577 加上wLineGrp處理
			)
		AND ma.wStatus = 'A'
		--AND
		--	(@pAgentCode = '' OR ma.wAgentCode = @pAgentCode ) 
		AND
		-- 20160919, marco, 臨時checking, 必需輸入AgentCodeIn
		--(ISNULL(@pAgentCodeIn, '') !='' AND 
		--	((@pIncludeDownLine = 'N' AND ec.wAgentCodeIn = @pAgentCodeIn) OR (@pIncludeDownLine = 'Y' AND ec.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%' ))
		--)
		--/*
		(
			@pAgentCodeIn = ''
			OR (
				(
					@pIncludeDownLine = 'N'
					AND ec.wAgentCodeIn = @pAgentCodeIn
					)
				OR (
					@pIncludeDownLine = 'Y'
					AND ec.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%'
					)
				)
			)
		--*/
		AND (
			@pCompNo = 0
			OR ec.wCompNo = @pCompNo
			)
		AND (
			@pDirectCreditAcc = ''
			OR ma.wIsDirectCreditAcc = @pDirectCreditAcc
			)
		AND (
			(
				@pType = 'A'
				AND (
					ISNULL(ec.wCreditAmt, 0) >= (@pUcredit * @rate)
					OR ISNULL(ec.wCreditCapitalAmt, 0) >= (@pUcreditShare * @rate)
					OR ISNULL(ec.wCapitalAmt, 0) >= (@pShareCredit * @rate)
					OR ISNULL(ec.wForeignCapitalAmt, 0) >= (@pForeignCapital * @rate)
					OR ISNULL(ab.wMthInterestAmt, 0) >= (@pMthInt * @rate)
					OR ISNULL(ec.wCashLoanAmt, 0) >= (@pCashLoan * @rate)
					OR ISNULL(ec.wCreditAmtYellow, 0) >= (@pShareCredit * @rate)
					OR ISNULL(ec.wCreditAmtForeign, 0) >= (@pYellowCredit * @rate)
					)
				)
			OR (
				@pType = 'C'
				AND (ISNULL(ec.wCreditAmt, 0) >= (@pUcredit * @rate))
				)
			OR (
				@pType = 'U'
				AND (ISNULL(ec.wCreditCapitalAmt, 0) >= (@pUcreditShare * @rate))
				)
			OR (
				@pType = 'S'
				AND (ISNULL(ec.wCapitalAmt, 0) >= (@pShareCredit * @rate))
				)
			OR (
				@pType = 'P'
				AND (ISNULL(ec.wForeignCapitalAmt, 0) >= (@pForeignCapital * @rate))
				)
			OR (
				@pType = 'M'
				AND (ISNULL(ab.wMthInterestAmt, 0) >= (@pMthInt * @rate))
				)
			OR (
				@pType = 'L'
				AND (ISNULL(ec.wCashLoanAmt, 0) >= (@pCashLoan * @rate))
				)
			OR (
				@pType = 'Y'
				AND (ISNULL(ec.wCreditAmtYellow, 0) >= (@pYellowCredit * @rate))
				)
			OR (
				@pType = 'F'
				AND (ISNULL(ec.wCreditAmtForeign, 0) >= (@pForeignCredit * @rate))
				)
			)
		AND (
			(@pSearchType = '')
			OR (
				@pSearchType = 'StopM'
				AND ec.wURemarkDiff LIKE '%PAUSE%'
				)
			OR (
				@pSearchType = 'CancelStopM'
				AND ec.wURemarkDiff NOT LIKE '%PAUSE%'
				)
			OR (
				@pSearchType = 'IncreaseAmt'
				AND (ISNULL(ec.wCreditAmtDiff, 0) + ISNULL(ec.wCapitalAmtDiff, 0) + ISNULL(ec.wCreditCapitalAmtDiff, 0) + ISNULL(ec.wMasterCasinoCreditAmtDiff, 0) + ISNULL(ec.wCashLoanAmtDiff, 0) + ISNULL(ec.wCreditAmtYellowDiff, 0) + ISNULL(ec.wCreditAmtForeignDiff, 0)) > 0
				)
			OR (
				@pSearchType = 'DecreaseAmt'
				AND (ISNULL(ec.wCreditAmtDiff, 0) + ISNULL(ec.wCapitalAmtDiff, 0) + ISNULL(ec.wCreditCapitalAmtDiff, 0) + ISNULL(ec.wMasterCasinoCreditAmtDiff, 0) + ISNULL(ec.wCashLoanAmtDiff, 0) + ISNULL(ec.wCreditAmtYellowDiff, 0) + ISNULL(ec.wCreditAmtForeignDiff, 0)) < 0
				)
			)
		AND (
			(@pIsLvl2Credit = 'Y'
			AND (
				ma.wType = 'AGENT'
				AND isnull(ma.wLvl2CreditContractNo, '') <> ''
				)				
			AND (
				@pIncludeAll = 'Y'
				OR ISNULL(ec.wStatus,'O') = 'O'
				)
				)
			OR (
				@pIsLvl2Credit = 'N'
				AND (
					ec.wAgentCodeIn IS NOT NULL
					OR ab.wAgentCodeIn IS NOT NULL
					)
				AND (
					CONVERT(DATE, ec.wUpdDt) >= @pFDate
					AND CONVERT(DATE, ec.wUpdDt) <= @pTDate
					)
				)
				AND (
					@pIncludeAll = 'Y'
					OR ec.wStatus = 'O'
					)
			)
END