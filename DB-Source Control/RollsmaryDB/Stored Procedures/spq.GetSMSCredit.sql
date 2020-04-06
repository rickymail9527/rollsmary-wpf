SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSCredit]
(
	/*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec dbo.spqGetSMSCredit '1000010180', 'HKD'
		exec dbo.spqGetSMSCredit '1000010181', 'HKD'
		exec dbo.spqGetSMSCredit '1000064162', 'HKD'
		exec dbo.spqGetSMSCredit '1000064162', 'CNY'
		exec dbo.spqGetSMSCredit '1000048649', 'CNY'
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)
)
AS
BEGIN
--/*
	SET NOCOUNT ON

	/* For edmx 
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT NOT NULL,
		wAgentCodeIn varchar(14) NOT NULL,
		wAgentCode			NVARCHAR(20) NOT NULL,
		wAgentCode_Display	NVARCHAR(30) NOT NULL,
		wCName  			NVARCHAR(30) NOT NULL,
		wEName  			NVARCHAR(30) NOT NULL,
		wCageCName			NVARCHAR(30) NOT NULL,
		wCreditAmt			NUMERIC(18, 4) DEFAULT 0,
		wCreditAmtYellow	NUMERIC(18, 4) DEFAULT 0,
		wCreditAmtForeign	NUMERIC(18, 4) DEFAULT 0,
		wCashLoanAmt		NUMERIC(18, 4) DEFAULT 0,
		wCreditCapitalAmt	NUMERIC(18, 4) DEFAULT 0,
		wCapitalAmt			NUMERIC(18, 4) DEFAULT 0,
		wMthInterestAmt		NUMERIC(18, 4) DEFAULT 0,
		wMasterCasinoCreditAmt		NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmt				NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmtYellow		NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmtForeign		NUMERIC(18, 4) DEFAULT 0,
		wPrevCashLoanAmt			NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditCapitalAmt		NUMERIC(18, 4) DEFAULT 0,
		wPrevCapitalAmt				NUMERIC(18, 4) DEFAULT 0,
		wPrevMthInterestAmt			NUMERIC(18, 4) DEFAULT 0,
		wPrevMasterCasinoCreditAmt	NUMERIC(18, 4) DEFAULT 0,
		wType				VARCHAR(10) NOT NULL,
		wCreditDay			INT DEFAULT 0,
		wRemark				NVARCHAR(500),
		wStatus				VARCHAR(5) NOT NULL,
		wUpdDt				DATETIME,
		wUpdByCName			NVARCHAR(30) NOT NULL,
		wUsrID				VARCHAR(15),
		wCreditForeign_Type			NVARCHAR(2) NOT NULL,
		wCreditYellow_Type			NVARCHAR(2) NOT NULL,
		wPrevCreditForeign_Type			NVARCHAR(2) NOT NULL,
		wPrevCreditYellow_Type			NVARCHAR(2) NOT NULL,
		wIsShare			VARCHAR(1) NOT NULL,
		wCurrCodeCName      nvarchar(10),
		wCurrCode varchar(3),
		wAuthByUsrId varchar(15),
		wAuthByCName nvarchar(30)
    );
	SELECT * from @sRtnLst; RETURN
--*/ 

    CREATE TABLE #RtnLst
    (
    	RowID				BIGINT NOT NULL,
		wAgentCodeIn varchar(14) NOT NULL,
		wAgentCode			NVARCHAR(20) NOT NULL,
		wAgentCode_Display	NVARCHAR(30) NOT NULL,
		wCName  			NVARCHAR(30) NOT NULL,
		wEName  			NVARCHAR(30) NOT NULL,
		wCageCName			NVARCHAR(30) NOT NULL,
		wCreditAmt			NUMERIC(18, 4) DEFAULT 0,
		wCreditAmtYellow	NUMERIC(18, 4) DEFAULT 0,
		wCreditAmtForeign	NUMERIC(18, 4) DEFAULT 0,
		wCashLoanAmt		NUMERIC(18, 4) DEFAULT 0,
		wCreditCapitalAmt	NUMERIC(18, 4) DEFAULT 0,
		wCapitalAmt			NUMERIC(18, 4) DEFAULT 0,
		wMthInterestAmt		NUMERIC(18, 4) DEFAULT 0,
		wMasterCasinoCreditAmt		NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmt				NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmtYellow		NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditAmtForeign		NUMERIC(18, 4) DEFAULT 0,
		wPrevCashLoanAmt			NUMERIC(18, 4) DEFAULT 0,
		wPrevCreditCapitalAmt		NUMERIC(18, 4) DEFAULT 0,
		wPrevCapitalAmt				NUMERIC(18, 4) DEFAULT 0,
		wPrevMthInterestAmt			NUMERIC(18, 4) DEFAULT 0,
		wPrevMasterCasinoCreditAmt	NUMERIC(18, 4) DEFAULT 0,
		wType				VARCHAR(10) NOT NULL,
		wCreditDay			INT DEFAULT 0,
		wRemark				NVARCHAR(500),
		wStatus				VARCHAR(5) NOT NULL,
		wUpdDt				DATETIME,
		wUpdByCName			NVARCHAR(30) NOT NULL,
		wUsrID				VARCHAR(15),
		wCreditForeign_Type			NVARCHAR(2) NOT NULL,
		wCreditYellow_Type			NVARCHAR(2) NOT NULL,
		wPrevCreditForeign_Type			NVARCHAR(2) NOT NULL,
		wPrevCreditYellow_Type			NVARCHAR(2) NOT NULL,
		wIsShare			VARCHAR(1) NOT NULL,
		wCurrCodeCName      nvarchar(10),
		wCurrCode varchar(3),
		wAuthByUsrId varchar(15),
		wAuthByCName nvarchar(30)
    )

	-----------------------------
	--2015/06/25 RL: 本金根據貨幣 出 wCapitalAmt or wForeignCapitalAmt
	
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCageCodeIn, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCashLoanAmt, wCreditCapitalAmt,
		wCreditForeign_Type, wCreditYellow_Type , wCapitalAmt, wForeignCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt,
		wType, wCreditDay, wRemark, wStatus, wUpdDt, wUpdBy, wCurrCode, wAuthBy
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCageCodeIn, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCashLoanAmt, wCreditCapitalAmt,
		wCreditForeign_Type, wCreditYellow_Type , wCapitalAmt, wForeignCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt,
		wType, wCreditDay, wRemark, wStatus, wUpdDt, wUpdBy, wCurrCode, wAuthBy 
		FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	INSERT INTO #RtnLst
		SELECT Top 1
			ct.RowID,
			a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display,a.wCName,a.wEName,
			c.wCName AS wCageCName,
			ct.wCreditAmt, ct.wCreditAmtYellow, ct.wCreditAmtForeign, ct.wCashLoanAmt, ct.wCreditCapitalAmt, 
			(CASE WHEN @pCurrcode = 'HKD' THEN ct.wCapitalAmt ELSE ct.wForeignCapitalAmt END) AS wCapitalAmt, 
			ct.wMthInterestAmt, ct.wMasterCasinoCreditAmt, 
			ctPrev.wCreditAmt AS wPrevCreditAmt, ctPrev.wCreditAmtYellow AS wPrevCreditAmtYellow, ctPrev.wCreditAmtForeign AS wPrevCreditAmtForeign, ctPrev.wCashLoanAmt AS wPrevCashLoanAmt, 
			ctPrev.wCreditCapitalAmt AS wPrevCreditCapitalAmt, ctPrev.wCapitalAmt AS wPrevCapitalAmt, ctPrev.wMthInterestAmt AS wPrevMthInterestAmt, ctPrev.wMasterCasinoCreditAmt AS wPrevMasterCasinoCreditAmt,
			ct.wType, ct.wCreditDay, ct.wRemark, ct.wStatus, ct.wUpdDt,
			isnull(u.wCName,'') AS wUpdByCName,isnull(u.wUsrId,'') AS wUsrId,
			(CASE WHEN ct.wCreditForeign_Type is null THEN '' ELSE ct.wCreditForeign_Type END) as wCreditForeign_Type, 
			(CASE WHEN ct.wCreditYellow_Type is null THEN '' ELSE ct.wCreditYellow_Type END) as wCreditYellow_Type,
			(CASE WHEN ctPrev.wCreditForeign_Type is null THEN '' ELSE ctPrev.wCreditForeign_Type END) as wPrevCreditForeign_Type, 
			(CASE WHEN ctPrev.wCreditYellow_Type is null THEN '' ELSE ctPrev.wCreditYellow_Type END) as wPrevCreditYellow_Type,
			(CASE WHEN isnull(aup.wIsShareGrp,'N') = 'Y' THEN 'Y' ELSE 'N' END) as wIsShare, mc.wCName AS wCurrCodeCName, mc.wCurrCode AS wCurrCode,
			uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName
		FROM cteAllCreditTran ct
		LEFT JOIN mCage AS c ON ct.wCageCodeIn = c.wCageCodeIn
		INNER JOIN mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mAgent aup ON aup.wAgentCodeIn = a.wUpLvlAgentCodeIn
		LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
		LEFT JOIN (SELECT TOP 1 wAgentCodeIn, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCashLoanAmt, wCreditCapitalAmt, 
					(CASE WHEN @pCurrCode = 'HKD' THEN wCapitalAmt ELSE wForeignCapitalAmt END) AS wCapitalAmt, 
					wMthInterestAmt, wMasterCasinoCreditAmt, wCreditForeign_Type, wCreditYellow_Type
					FROM cteAllCreditTran		
					WHERE wAgentCodeIn = @pAgentCodeIn
						AND wStatus = 'C'
						AND wCurrCode = @pCurrCode
					ORDER By wUpdDt DESC) as ctPrev ON ctPrev.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN dbo.mCurrency mc ON ct.wCurrCode = mc.wCurrCode
		LEFT JOIN
    		mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
		WHERE
			ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wStatus = 'O'
			AND ct.wCurrCode = @pCurrCode
		ORDER By ct.wUpdDt DESC;

		/* marco, add at 2015/04/08, request by luis */
		/* if wIsShare = 'N', then 批額 + U可簽額 */
		Update r Set 
				wCreditAmt = wCreditAmt + wCreditCapitalAmt,				
				wCreditCapitalAmt = 0,
				wPrevCreditAmt = wPrevCreditAmt + wPrevCreditCapitalAmt,				
				wPrevCreditCapitalAmt = 0
			From #RtnLst r
			Where wIsShare = 'N'
----------------------------
		SELECT * from #RtnLst;
----------------------------
--*/
   
	IF OBJECT_ID('tempdb..#RtnLst') IS NOT NULL
		DROP TABLE #RtnLst

END










GO
