SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSCreditPreset]
(
	@pRowID bigint,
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
		wCreditCapitalAmt	NUMERIC(18, 4) DEFAULT 0,
		wCreditCapitalAmt_Org	NUMERIC(18, 4) DEFAULT 0,
		wRemark				NVARCHAR(500),
		wStatus				VARCHAR(5) NOT NULL,
		wUpdDt				DATETIME,
		wUpdByCName			NVARCHAR(30) NOT NULL,
		wUsrID				VARCHAR(15),
		wAuthByUsrId		varchar(15),
		wAuthByCName		nvarchar(30),
		wCurrCodeCName      nvarchar(10),
		wCurrCode			varchar(3),
		wCreditStartDate	date,
		wCreditEndDate		date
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
		wCreditCapitalAmt	NUMERIC(18, 4) DEFAULT 0,
		wCreditCapitalAmt_Org	NUMERIC(18, 4) DEFAULT 0,
		wRemark				NVARCHAR(500),
		wStatus				VARCHAR(5) NOT NULL,
		wUpdDt				DATETIME,
		wUpdByCName			NVARCHAR(30) NOT NULL,
		wUsrID				VARCHAR(15),
		wAuthByUsrId		varchar(15),
		wAuthByCName		nvarchar(30),
		wCurrCodeCName      nvarchar(10),
		wCurrCode			varchar(3),
		wCreditStartDate	date,
		wCreditEndDate		date
    )

	-----------------------------
	--2015/06/25 RL: 本金根據貨幣 出 wCapitalAmt or wForeignCapitalAmt
	
	;WITH cteAllCreditTranPreset AS (
		SELECT RowID, wCreditCapitalAmt, wCreditCapitalAmt_Org, wRemark, wStatus, wUpdDt, wCreditStartDate, wCreditEndDate,
		wAgentCodeIn, wUpdBy, wCurrCode, wAuthBy 
		FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wCreditCapitalAmt, wCreditCapitalAmt_Org, wRemark, wStatus, wUpdDt, wCreditStartDate, wCreditEndDate,
		wAgentCodeIn, wUpdBy, wCurrCode, wAuthBy  
		FROM arch.vwCreditTranPreset AS vctp WITH (nolock)
	)
	INSERT INTO #RtnLst
		SELECT Top 1
			ct.RowID,
			a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display,a.wCName,a.wEName,
			ct.wCreditCapitalAmt, ct.wCreditCapitalAmt_Org,
			ct.wRemark, ct.wStatus, ct.wUpdDt,
			isnull(u.wCName,'') AS wUpdByCName,isnull(u.wUsrId,'') AS wUsrId,
			uA.wUsrId AS wAuthByUsrId, uA.wCName AS wAuthByCName,
			mc.wCName AS wCurrCodeCName, mc.wCurrCode AS wCurrCode,
			ct.wCreditStartDate, ct.wCreditEndDate
		FROM cteAllCreditTranPreset ct
		INNER JOIN mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mUsr u ON u.RowID = ct.wUpdBy
		LEFT JOIN dbo.mCurrency mc ON ct.wCurrCode = mc.wCurrCode
		LEFT JOIN mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy
		WHERE
			ct.wAgentCodeIn = @pAgentCodeIn
			AND ct.wCurrCode = @pCurrCode
			AND ct.RowID = @pRowID
		ORDER By ct.wUpdDt DESC;

----------------------------
		SELECT * from #RtnLst;
----------------------------
--*/
   
	IF OBJECT_ID('tempdb..#RtnLst') IS NOT NULL
		DROP TABLE #RtnLst

END









GO
