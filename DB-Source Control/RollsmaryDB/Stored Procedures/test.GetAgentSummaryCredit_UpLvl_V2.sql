SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentSummaryCredit_UpLvl_V2] (

    --EXEC [test].[GetAgentSummaryCredit_UpLvl_V2] '1000010180','Y'
    /*
		版面: 查數易,綜合借貸,信貸監控,SMS
	*/

    @pAgentCodeIn VARCHAR(14),
    @pIsUpAgent   CHAR(1) = 'N',
    @pCreditType  CHAR(1) = 'A' -- A = ALL | I = IOU | Y = Operate + IOU | F = Foreign + IOU 
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    /*
	唱M基本原理

	1.計算下線總借貸(自己凍M不計算..扣減後先推上線) *******直接授信不用再推上線,只推上第一層
	2.下線 先以 月息(如有) 扣除自己借貸
	3.餘額推上上一層
	4.上一層同樣以月息(如有) 扣除借貸
	5.如股東級別,則以股本及月息 扣除

	6.本人則以CREDIT 額對扣所有借貸
	次序為 股本(+娛樂場額)>>批額>>月息>>IOU

	** 所以金額兌換成HKD 對扣
	*** 借貨類型以IOUSOURCE 為準
	**** 股本月息以mAgentBal 為準
	
	/*  消費信用額
		1. 當沒有Marker的時候：股本ｘ５％ ＋ 當月未提取月息利息ｘ１００％ + 批額ｘ２％
        2. 當有Marker [已用月息轉碼]但沒有過期M的時候：股本ｘ５％＋批額ｘ２％+當月未提取月息利息ｘ１００％
        3. 當有過期M的時候: (批額＋股本＋月息存款－過期M-U可簽M)ｘ２％
        註明：批額包括Ｕ額＋營運額
    */

	***** Load 上線至Lv 2

	*/

    ----For DBML
    --DECLARE @ResultData TABLE
    --(
    --	wAgentCodeIn VARCHAR(14)
    --	,wAgentCode NVARCHAR(40)
    --	,wAgentCode_Display NVARCHAR(60)
    --	,wCName NVARCHAR(60)
    --	,wAgentLevel INT
    --	,wIsDirectCreditAcc CHAR(1)

    --	,wUpLvlAgentCodeIn VARCHAR(14)
    --	,wUpLvlAgentCode_Display NVARCHAR(60)
    --	,wUpLvlCName NVARCHAR(60)

    --	,wURemark VARCHAR(20)

    --	,wCreditAmt NUMERIC(18,4)					NOT NULL
    --	,wCapitalAmt NUMERIC(18,4)					NOT NULL
    --	,wMthInterestAmt NUMERIC(18,4)				NOT NULL
    --	,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
    --	,wCashLoanAmt NUMERIC(18,4)					NOT NULL
    --	,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
    --	,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
    --	,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
    --	,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
    --	,wCreditAmtForeign NUMERIC(18,4)			NOT NULL

    --	,wFreezeAmt NUMERIC(18,4)					NOT NULL
    --	,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

    --	--凍M(自己)
    --	,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
    --	,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL

    --	--凍M(下線)
    --	,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
    --	,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

    --	--個人 未扣凍M 借貸
    --	,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_CH NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_Y NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_F NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL

    --	--個人 未扣凍M 借貸 -- 未過期
    --	,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
    --	,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL

    --	--個人 未扣凍M 借貸 -- 已過期
    --	,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
    --	,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
    --	,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL

    ----------------------------------------------	--------------------------

    --	--連下線 總 借貸
    --	,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
    --	,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL

    --	--連下線 總 借貸 -- 未過期
    --	,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL

    --	--連下線 總 借貸 -- 已過期
    --	,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
    --	,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
    --	,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
    --	,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
    --	,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
    --	,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL

    ------------------------------------------------------------------------

    --	--連下線 已扣凍M 借貸
    --	,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_F NUMERIC(18,4)			NOT NULL

    --	--連下線 已扣凍M 借貸 -- 未過期
    --	,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
    --	,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
    --	,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
    --	,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL

    --	--連下線 已扣凍M 借貸 -- 已過期
    --	,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
    --	,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
    --	,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
    --	,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL

    ----------------------------------------------------------------------

    --	--罰息
    --	,wIOUPenalty NUMERIC(18,4)					NOT NULL
    --	,wIOUPenalty_Y NUMERIC(18,4)				NOT NULL
    --	,wIOUPenalty_F NUMERIC(18,4)				NOT NULL

    --	,wTTLIOUPenalty NUMERIC(18,4)				NOT NULL
    --	,wTTLIOUPenalty_Y NUMERIC(18,4)				NOT NULL
    --	,wTTLIOUPenalty_F NUMERIC(18,4)				NOT NULL

    --	,wDnLvlAgentCodeIn VARCHAR(14)

    --)

    --SELECT * FROM @ResultData
    --RETURN

    --Result Set------------------------------------------------------------
    CREATE TABLE #GetAgentSummaryCredit_UpLvl_V2_ResultData (
	   wAgentCodeIn			VARCHAR(14),
	   wAgentCode				NVARCHAR(40),
	   wAgentCode_Display		NVARCHAR(60),
	   wCName					NVARCHAR(60),
	   wAgentLevel				INT,
	   wIsDirectCreditAcc		CHAR(1),
	   wUpLvlAgentCodeIn		VARCHAR(14),
	   wUpLvlAgentCode_Display	NVARCHAR(60),
	   wUpLvlCName				NVARCHAR(60),
	   wURemark				VARCHAR(20),
	   wCreditAmt				NUMERIC(18, 4),
	   wCapitalAmt				NUMERIC(18, 4),
	   wMthInterestAmt			NUMERIC(18, 4),
	   wCreditCapitalAmt		NUMERIC(18, 4),
	   wCashLoanAmt			NUMERIC(18, 4),
	   wMasterCasinoCreditAmt	NUMERIC(18, 4),
	   wEXPCreditAmt			NUMERIC(18, 4),
	   wTTLEXPCreditAmt			NUMERIC(18, 4),
	   wCreditAmtYellow			NUMERIC(18, 4),
	   wCreditAmtForeign		NUMERIC(18, 4),
	   wFreezeAmt				NUMERIC(18, 4),
	   wTTLFreezeAmt			NUMERIC(18, 4),
	   --凍M(自己)
	   wIOUFreezeAmt			NUMERIC(18, 4),
	   wIOUFreezeAmt_OD			NUMERIC(18, 4),
	   --凍M(下線)
	   wTTLIOUFreezeAmt			NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_OD		NUMERIC(18, 4),
	   --個人 未扣凍M 借貸
	   wOutstanding_CAP			NUMERIC(18, 4),
	   wOutstanding_MTH			NUMERIC(18, 4),
	   wOutstanding_MASTER		NUMERIC(18, 4),
	   wOutstanding_CREDIT		NUMERIC(18, 4),
	   wOutstanding_IOU			NUMERIC(18, 4),
	   wOutstanding_CIO			NUMERIC(18, 4),
	   wOutstanding_CH			NUMERIC(18, 4),
	   wOutstanding_Y			NUMERIC(18, 4),
	   wOutstanding_Y_loan		NUMERIC(18, 4),
	   wOutstanding_Y_Store		NUMERIC(18, 4),
	   wOutstanding_Y_NSettle	NUMERIC(18, 4),
	   wOutstanding_F			NUMERIC(18, 4),
	   wOutstanding_F_loan		NUMERIC(18, 4),
	   wOutstanding_F_Store		NUMERIC(18, 4),
	   wOutstanding_F_NSettle	NUMERIC(18, 4),
	   --個人 未扣凍M 借貸 -- 未過期
	   wOutstanding_CAP_N		NUMERIC(18, 4),
	   wOutstanding_MTH_N		NUMERIC(18, 4),
	   wOutstanding_MASTER_N		NUMERIC(18, 4),
	   wOutstanding_CREDIT_N		NUMERIC(18, 4),
	   wOutstanding_IOU_N		NUMERIC(18, 4),
	   wOutstanding_CIO_N		NUMERIC(18, 4),
	   wOutstanding_CH_N		NUMERIC(18, 4),
	   wOutstanding_Y_N			NUMERIC(18, 4),
	   wOutstanding_Y_N_loan		NUMERIC(18, 4),
	   wOutstanding_F_N			NUMERIC(18, 4),
	   wOutstanding_F_N_loan		NUMERIC(18, 4),
	   --個人 未扣凍M 借貸 -- 已過期
	   wOutstanding_CAP_OD		NUMERIC(18, 4),
	   wOutstanding_MTH_OD		NUMERIC(18, 4),
	   wOutstanding_MASTER_OD	NUMERIC(18, 4),
	   wOutstanding_CREDIT_OD	NUMERIC(18, 4),
	   wOutstanding_IOU_OD		NUMERIC(18, 4),
	   wOutstanding_CIO_OD		NUMERIC(18, 4),
	   wOutstanding_CH_OD		NUMERIC(18, 4),
	   wOutstanding_Y_OD		NUMERIC(18, 4),
	   wOutstanding_Y_OD_loan	NUMERIC(18, 4),
	   wOutstanding_F_OD		NUMERIC(18, 4),
	   wOutstanding_F_OD_loan	NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --連下線 總 借貸
	   wTTLOutstanding_CAP		NUMERIC(18, 4),
	   wTTLOutstanding_MTH		NUMERIC(18, 4),
	   wTTLOutstanding_MASTER	NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT	NUMERIC(18, 4),
	   wTTLOutstanding_IOU		NUMERIC(18, 4),
	   wTTLOutstanding_CIO		NUMERIC(18, 4),
	   wTTLOutstanding_CH		NUMERIC(18, 4),
	   wTTLOutstanding_Y		NUMERIC(18, 4),
	   wTTLOutstanding_Y_loan	NUMERIC(18, 4),
	   wTTLOutstanding_Y_Store	NUMERIC(18, 4),
	   wTTLOutstanding_Y_NSettle	NUMERIC(18, 4),
	   wTTLOutstanding_F		NUMERIC(18, 4),
	   wTTLOutstanding_F_loan	NUMERIC(18, 4),
	   wTTLOutstanding_F_Store	NUMERIC(18, 4),
	   wTTLOutstanding_F_NSettle	NUMERIC(18, 4),
	   --連下線 總 借貸 -- 未過期
	   wTTLOutstanding_CAP_N		NUMERIC(18, 4),
	   wTTLOutstanding_MTH_N		NUMERIC(18, 4),
	   wTTLOutstanding_MASTER_N	NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT_N	NUMERIC(18, 4),
	   wTTLOutstanding_IOU_N		NUMERIC(18, 4),
	   wTTLOutstanding_CIO_N		NUMERIC(18, 4),
	   wTTLOutstanding_CH_N		NUMERIC(18, 4),
	   wTTLOutstanding_Y_N		NUMERIC(18, 4),
	   wTTLOutstanding_Y_N_loan	NUMERIC(18, 4),
	   wTTLOutstanding_F_N		NUMERIC(18, 4),
	   wTTLOutstanding_F_N_loan	NUMERIC(18, 4),
	   --連下線 總 借貸 -- 已過期
	   wTTLOutstanding_CAP_OD	NUMERIC(18, 4),
	   wTTLOutstanding_MTH_OD	NUMERIC(18, 4),
	   wTTLOutstanding_MASTER_OD	NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT_OD	NUMERIC(18, 4),
	   wTTLOutstanding_IOU_OD	NUMERIC(18, 4),
	   wTTLOutstanding_CIO_OD	NUMERIC(18, 4),
	   wTTLOutstanding_CH_OD		NUMERIC(18, 4),
	   wTTLOutstanding_Y_OD		NUMERIC(18, 4),
	   wTTLOutstanding_Y_OD_loan	NUMERIC(18, 4),
	   wTTLOutstanding_F_OD		NUMERIC(18, 4),
	   wTTLOutstanding_F_OD_loan	NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --連下線 已扣凍M 借貸
	   wRealOutstanding_CAP		NUMERIC(18, 4),
	   wRealOutstanding_MTH		NUMERIC(18, 4),
	   wRealOutstanding_MASTER	NUMERIC(18, 4),
	   wRealOutstanding_CREDIT	NUMERIC(18, 4),
	   wRealOutstanding_IOU		NUMERIC(18, 4),
	   wRealOutstanding_CIO		NUMERIC(18, 4),
	   wRealOutstanding_CH		NUMERIC(18, 4),
	   wRealOutstanding_Y		NUMERIC(18, 4),
	   wRealOutstanding_F		NUMERIC(18, 4),
	   --連下線 已扣凍M 借貸 -- 未過期
	   wRealOutstanding_CAP_N	NUMERIC(18, 4),
	   wRealOutstanding_MTH_N	NUMERIC(18, 4),
	   wRealOutstanding_MASTER_N	NUMERIC(18, 4),
	   wRealOutstanding_CREDIT_N	NUMERIC(18, 4),
	   wRealOutstanding_IOU_N	NUMERIC(18, 4),
	   wRealOutstanding_CIO_N	NUMERIC(18, 4),
	   wRealOutstanding_CH_N		NUMERIC(18, 4),
	   wRealOutstanding_Y_N		NUMERIC(18, 4),
	   wRealOutstanding_F_N		NUMERIC(18, 4),
	   --連下線 已扣凍M 借貸 -- 已過期
	   wRealOutstanding_CAP_OD	NUMERIC(18, 4),
	   wRealOutstanding_MTH_OD	NUMERIC(18, 4),
	   wRealOutstanding_MASTER_OD NUMERIC(18, 4),
	   wRealOutstanding_CREDIT_OD NUMERIC(18, 4),
	   wRealOutstanding_IOU_OD	NUMERIC(18, 4),
	   wRealOutstanding_CIO_OD	NUMERIC(18, 4),
	   wRealOutstanding_CH_OD	NUMERIC(18, 4),
	   wRealOutstanding_Y_OD		NUMERIC(18, 4),
	   wRealOutstanding_F_OD		NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --罰息
	   wIOUPenalty				NUMERIC(18, 4),
	   wIOUPenalty_Y			NUMERIC(18, 4),
	   wIOUPenalty_F			NUMERIC(18, 4),
	   wTTLIOUPenalty			NUMERIC(18, 4),
	   wTTLIOUPenalty_Y			NUMERIC(18, 4),
	   wTTLIOUPenalty_F			NUMERIC(18, 4)
    );
    CREATE INDEX ResultData_idx
    ON #GetAgentSummaryCredit_UpLvl_V2_ResultData
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC
    );

    -------------------------------------------------------------------------------------------------------------------

    --Get Currency Rate------------------------------------------------------
    CREATE TABLE #tmpCurrRate (
	   wCurrCode		  VARCHAR(3),
	   wCName			  NVARCHAR(30),
	   wEName			  VARCHAR(30),
	   wFxRate		  DECIMAL(18, 6),
	   wFxRateDivide	  DECIMAL(18, 6),
	   wFxRate_Mth		  DECIMAL(18, 6),
	   wFxRateDivide_Mth  DECIMAL(18, 6),
	   wToCurrCode		  VARCHAR(3),
	   wCurrCodeAvailable CHAR(1)
    );

    INSERT INTO #tmpCurrRate
    --exec [spq].[GetCurrList] '', 'HKD', '', ''
    SELECT * FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

    ---------------------------------------------------------------------------------------------------------------------
    --Get Agent 
    CREATE TABLE #tmpAgentLvl_ASCV2 (
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentLevel		  INT,
	   wUpLvlAgentCodeIn  VARCHAR(14),
	   wIsDirectCreditAcc CHAR(1)
    );
    CREATE INDEX tmpAgentLvl_idx
    ON #tmpAgentLvl_ASCV2
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC
    );

    DECLARE
	   @sUpAgentCodeIn VARCHAR(18),
	   @sTopAgentLevel INT = 1;


    --SELECT @sTopAgentLevel = 2 FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentLevel != 1

    -- From First DirectCreditAcc Level
    SELECT TOP 1
	   @sTopAgentLevel = mal.wAgentLevel
    FROM dbo.mAgentLevel mal
    INNER JOIN dbo.mAgent ma ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
						  AND ISNULL(mal.wExpireYearMth, '') = ''
    WHERE mal.wAgentCodeIn = @pAgentCodeIn
		AND (   ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
			   OR ma.wAgentLevel = 1
		    )
    ORDER BY mal.wAgentLevel DESC;
    ------------------------------------------------------------------------------

    SELECT TOP 1
	   @sUpAgentCodeIn = wLvlAgentCodeIn
    FROM dbo.mAgentLevel
    WHERE wAgentCodeIn = @pAgentCodeIn
		AND wAgentLevel = @sTopAgentLevel
		AND ISNULL(wExpireYearMth, '') = '';

    INSERT INTO #tmpAgentLvl_ASCV2
    SELECT
	   lv.wAgentCodeIn,
	   ag.wAgentLevel,
	   ag.wUpLvlAgentCodeIn,
	   ISNULL(ag.wIsDirectCreditAcc, 'N')
    FROM dbo.mAgentLevel lv
    INNER JOIN dbo.mAgent ag ON lv.wAgentCodeIn = ag.wAgentCodeIn
    WHERE lv.wLvlAgentCodeIn = CASE WHEN @pIsUpAgent = 'Y' THEN @sUpAgentCodeIn ELSE @pAgentCodeIn END
		AND lv.wExpireYearMth = '';

    --SELECT N'Agent',* FROM #tmpAgentLvl_ASCV2 ORDER BY wAgentLevel desc

    ---------------------------------------------------------------------------------------------------------------------
    --Get Agent 
    CREATE TABLE #tmpAgentUPLvl (
	   wAgentCodeIn	 VARCHAR(14),
	   wAgentLevel		 INT,
	   wUpLvlAgentCodeIn VARCHAR(14)
    );
    CREATE INDEX tmpAgentUPLvl_idx
    ON #tmpAgentUPLvl
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC
    );

    INSERT INTO #tmpAgentUPLvl
    SELECT
	   lv.wAgentCodeIn,
	   lv.wAgentLevel,
	   lv.wLvlAgentCodeIn
    FROM dbo.mAgentLevel lv
    WHERE lv.wAgentCodeIn = @pAgentCodeIn
		AND lv.wExpireYearMth = '';

    --SELECT N'Agent',* FROM #tmpAgentUPLvl ORDER BY wAgentLevel desc

    ---------------------------------------------------------------------------------------------------------------------
    --直接授信Agent的下線,排除其他直接授信或其下線...

    CREATE TABLE #tmpDownLineAgent_ASCV2 (
	   wlvlAgentCodeIn VARCHAR(14),
	   wAgentCodeIn    VARCHAR(14),
	   wlvlAgentLevel  INT
    );

    CREATE INDEX #tmpDownLineAgent_ASCV2_idx
    ON #tmpDownLineAgent_ASCV2
    (
	   wlvlAgentCodeIn ASC,
	   wAgentCodeIn ASC
    );
    WITH cteDirectLevel AS
    (
	   SELECT
		  mal.wAgentCodeIn,
		  MAX(mal2.wAgentLevel) AS wDirectLevel
	   FROM dbo.mAgentLevel mal
	   INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn
								   AND ISNULL(mal2.wExpireYearMth, '') = ''
	   INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn
							  AND (	ISNULL(ma2.wIsDirectCreditAcc, 'N') = 'Y'
									OR ma2.wAgentLevel = 1
								 )
	   WHERE mal.wLvlAgentCodeIn = @sUpAgentCodeIn
	   GROUP BY mal.wAgentCodeIn
    )
    INSERT INTO #tmpDownLineAgent_ASCV2
    SELECT
	   mal.wLvlAgentCodeIn,
	   dl.wAgentCodeIn,
	   mal.wAgentLevel
    FROM cteDirectLevel dl
    INNER JOIN dbo.mAgentLevel mal ON dl.wAgentCodeIn = mal.wAgentCodeIn
							   AND dl.wDirectLevel = mal.wAgentLevel
							   AND ISNULL(mal.wExpireYearMth, '') = '';

    --SELECT * FROM #tmpDownLineAgent_ASCV2	

    ---------------------------------------------------------------------------------------------------------------------	
    --Get Agent Freeze Amt with Convert to HKD (自己凍自己下線Ｍ)

    CREATE TABLE #tmpAgentFreeze_Source (
	   wAgentCodeIn    VARCHAR(14),
	   wAgentLevel	    INT,
	   wIOUAgentCodeIn VARCHAR(14),
	   wIOUAgentLevel  INT,
	   wIOURid	    BIGINT,
	   wIOURefNo	    VARCHAR(15),
	   wFreezeAmt	    NUMERIC(18, 4),
	   wSettleAmt	    NUMERIC(18, 4),
	   wCurrCode	    VARCHAR(3),
	   wFxRate	    NUMERIC(18, 6),
	   wIsDirect	    CHAR(1)
    );

    CREATE INDEX tmpAgentFreeze_Source_idx
    ON #tmpAgentFreeze_Source
    (
	   wAgentCodeIn ASC,
	   wIOUAgentCodeIn ASC
    );

    CREATE TABLE #tmpAgentFreeze (
	   wAgentCodeIn		  VARCHAR(14),
	   wAgentLevel			  INT,
	   wMType				  VARCHAR(5),
	   wRollSource			  VARCHAR(15),
	   wIOUFreezeAmt		  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_Direct	  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD_Direct NUMERIC(18, 4)
    );

    CREATE INDEX tmpAgentFreeze_idx
    ON #tmpAgentFreeze (wAgentCodeIn ASC);

    CREATE TABLE #tmpAgentFreeze_Other (
	   wAgentCodeIn		  VARCHAR(14),
	   wAgentLevel			  INT,
	   wMType				  VARCHAR(5),
	   wRollSource			  VARCHAR(15),
	   wIOUFreezeAmt		  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_Direct	  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD_Direct NUMERIC(18, 4)
    );

    CREATE INDEX tmpAgentFreeze_Other_idx
    ON #tmpAgentFreeze_Other (wAgentCodeIn ASC);


    INSERT INTO #tmpAgentFreeze_Source
    SELECT
	   ctf.wAgentCodeIn,
	   al.wAgentLevel,
	   ctf.wIOUAgentCodeIn,
	   ald.wAgentLevel AS wIOUAgentLevel,
	   ctf.wIOURid,
	   ctf.wIOURefNo,
	   ctf.wFreezeAmt,
	   ctf.wSettleAmt,
	   ctf.wCurrCode,
	   ctf.wFxRate,
	   CASE WHEN al.wAgentLevel >= dla.wlvlAgentLevel THEN 'Y' ELSE 'N' END AS wIsDirect
    FROM dbo.eCapitalTranFreezeDtl ctf
    INNER JOIN #tmpAgentLvl_ASCV2 al ON al.wAgentCodeIn = ctf.wAgentCodeIn
								AND ctf.wEndDate IS NULL
    INNER JOIN #tmpAgentLvl_ASCV2 ald ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn
								 AND ctf.wEndDate IS NULL
    INNER JOIN #tmpDownLineAgent_ASCV2 dla ON ctf.wIOUAgentCodeIn = dla.wAgentCodeIn
    WHERE @pCreditType = 'A'
		OR (	  @pCreditType = 'I'
			  AND ctf.wIOUType IN ('IOU', 'CH')
		   )
		OR (	  @pCreditType = 'Y'
			  AND ctf.wIOUType IN ('IOU', 'Y', 'CH')
		   )
		OR (	  @pCreditType = 'F'
			  AND ctf.wIOUType IN ('IOU', 'F', 'CH')
		   )

    --SELECT * FROM #tmpAgentFreeze_Source
    ----------------------------------------------------------------------------------------------------------------------------------------

    ;
    WITH cteAgentFreeze AS
    (
	   SELECT
		  ctf.wAgentCodeIn,
		  ctf.wAgentLevel,
		  ISNULL(iou.wIOUType, spiou.wType) AS wMType,
		  CASE
			  WHEN ISNULL(ISNULL(iou.wRollSource, spiou.wRollSource), '') = '' THEN CASE
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'SO' THEN 'CAPITAL'
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'IO' THEN 'IOU'
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'CIO' THEN 'CIO'
																	  END
			  WHEN ISNULL(iou.wRollSource, spiou.wRollSource) IN ('CAPITAL', 'CAPITAL_M', 'HOLD_COMM', 'HOLD_STORE') THEN 'CAPITAL'
			  WHEN ISNULL(iou.wRollSource, spiou.wRollSource) IN ('MTHINT', 'MTHINT_M') THEN 'MTHINT'
			  ELSE ISNULL(iou.wRollSource, spiou.wRollSource)
		  END AS wRollSource,
		  SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END) AS wIOUFreezeAmt,
		  SUM(   (ctf.wFreezeAmt-ctf.wSettleAmt) * CASE WHEN ISNULL(  iou.wRateType,spiou.wRateType)= 'D' THEN curr.wFxRate ELSE ctf.wFxRate END
			    * CASE
					 WHEN DATEADD(DAY, ISNULL(iou.wCreditDay, spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime, spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1
					 ELSE 0
				 END
			) AS wIOUFreezeAmt_OD,
		  ctf.wIsDirect
	   FROM #tmpAgentFreeze_Source ctf
	   INNER JOIN #tmpCurrRate curr ON ctf.wCurrCode = curr.wCurrCode
								AND curr.wToCurrCode = 'HKD'
	   INNER JOIN dbo.mAgentLevel lv ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
								 AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
								 AND lv.wExpireYearMth = ''
	   LEFT JOIN dbo.eIOUTran iou ON ctf.wIOURid = iou.RowID
							   AND ctf.wIOURefNo = iou.wRefNo
	   LEFT JOIN dbo.eSpecialIOUTran spiou ON ctf.wIOURid = spiou.RowID
									  AND ctf.wIOURefNo = spiou.wRefNo
	   WHERE ctf.wSettleAmt < ctf.wFreezeAmt
	   GROUP BY ctf.wAgentCodeIn,
			  ctf.wAgentLevel,
			  iou.wRollSource,
			  spiou.wRollSource,
			  iou.wTranType,
			  spiou.wTranType,
			  iou.wIOUType,
			  spiou.wType,
			  ctf.wIsDirect
    )
    INSERT INTO #tmpAgentFreeze
    SELECT
	   af.wAgentCodeIn,
	   af.wAgentLevel,
	   af.wMType,
	   af.wRollSource,
	   SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt,
	   SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD,
	   SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt ELSE 0 END) AS wIOUFreezeAmt_Direct,
	   SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt_OD ELSE 0 END) AS wIOUFreezeAmt_OD_Direct
    FROM cteAgentFreeze af
    GROUP BY af.wAgentCodeIn,
		   af.wAgentLevel,
		   af.wMType,
		   af.wRollSource

    --SELECT * FROM #tmpAgentFreeze
    ---------------------------------------------------------------------------------------------------------------------
    --同線同層凍結 
    --即....下線..凍結同線但非自己下線戶口
    --解凍額向上推

    ;
    WITH cteAgentFreeze AS
    (
	   SELECT
		  ctf.wAgentCodeIn,
		  ctf.wAgentLevel,
		  ISNULL(iou.wIOUType, spiou.wType) AS wMType,
		  CASE
			  WHEN ISNULL(ISNULL(iou.wRollSource, spiou.wRollSource), '') = '' THEN CASE
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'SO' THEN 'CAPITAL'
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'IO' THEN 'IOU'
																		  WHEN ISNULL(iou.wTranType, spiou.wTranType) = 'CIO' THEN 'CIO'
																	  END
			  WHEN ISNULL(iou.wRollSource, spiou.wRollSource) IN ('CAPITAL', 'CAPITAL_M', 'HOLD_COMM', 'HOLD_STORE') THEN 'CAPITAL'
			  WHEN ISNULL(iou.wRollSource, spiou.wRollSource) IN ('MTHINT', 'MTHINT_M') THEN 'MTHINT'
			  ELSE ISNULL(iou.wRollSource, spiou.wRollSource)
		  END AS wRollSource,
		  SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END) AS wIOUFreezeAmt,
		  SUM(   (ctf.wFreezeAmt-ctf.wSettleAmt) * CASE WHEN ISNULL(  iou.wRateType,spiou.wRateType)= 'D' THEN curr.wFxRate ELSE ctf.wFxRate END
			    * CASE
					 WHEN DATEADD(DAY, ISNULL(iou.wCreditDay, spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime, spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1
					 ELSE 0
				 END
			) AS wIOUFreezeAmt_OD,
		  ctf.wIsDirect
	   FROM #tmpAgentFreeze_Source ctf
	   INNER JOIN #tmpCurrRate curr ON ctf.wCurrCode = curr.wCurrCode
								AND curr.wToCurrCode = 'HKD'
	   LEFT JOIN dbo.mAgentLevel lv ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
								AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
								AND lv.wExpireYearMth = ''
	   LEFT JOIN dbo.eIOUTran iou ON ctf.wIOURid = iou.RowID
							   AND ctf.wIOURefNo = iou.wRefNo
	   LEFT JOIN dbo.eSpecialIOUTran spiou ON ctf.wIOURid = spiou.RowID
									  AND ctf.wIOURefNo = spiou.wRefNo
	   WHERE ctf.wSettleAmt < ctf.wFreezeAmt
		    AND lv.wAgentCodeIn IS NULL
	   GROUP BY ctf.wAgentCodeIn,
			  ctf.wAgentLevel,
			  iou.wRollSource,
			  spiou.wRollSource,
			  iou.wTranType,
			  spiou.wTranType,
			  iou.wIOUType,
			  spiou.wType,
			  ctf.wIsDirect
    ),
	    cteAgentFreeze_Grp AS
    (
	   SELECT
		  af.wAgentCodeIn,
		  af.wAgentLevel,
		  af.wMType,
		  af.wRollSource,
		  SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt,
		  SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD,
		  af.wIsDirect
	   FROM cteAgentFreeze af
	   GROUP BY af.wAgentCodeIn,
			  af.wAgentLevel,
			  af.wMType,
			  af.wRollSource,
			  af.wIsDirect
    ),
	    cteAgentFreeze_UpAgent AS
    (
	   SELECT
		  lv.wLvlAgentCodeIn AS wAgentCodeIn,
		  grp.wAgentLevel - 1 AS wAgentLevel,
		  grp.wMType,
		  grp.wRollSource,
		  grp.wIOUFreezeAmt,
		  grp.wIOUFreezeAmt_OD,
		  grp.wIsDirect
	   FROM cteAgentFreeze_Grp grp
	   INNER JOIN dbo.mAgentLevel lv ON grp.wAgentCodeIn = lv.wAgentCodeIn
								 AND lv.wAgentLevel = grp.wAgentLevel - 1
								 AND ISNULL(lv.wExpireYearMth, '') = ''
    ),
	    cteAgentFreeze_UpAgentGrp AS
    (
	   SELECT
		  af.wAgentCodeIn,
		  af.wAgentLevel,
		  af.wMType,
		  af.wRollSource,
		  SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt,
		  SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD,
		  SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt ELSE 0 END) AS wIOUFreezeAmt_Direct,
		  SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt_OD ELSE 0 END) AS wIOUFreezeAmt_OD_Direct
	   FROM cteAgentFreeze_UpAgent af
	   GROUP BY af.wAgentCodeIn,
			  af.wAgentLevel,
			  af.wMType,
			  af.wRollSource
    )
    INSERT INTO #tmpAgentFreeze_Other SELECT * FROM cteAgentFreeze_UpAgentGrp;

    --SELECT * FROM #tmpAgentFreeze_Other	

    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    --Get AgentIOU with Convert to HKD
    CREATE TABLE #tmpAgentIOU (
	   wAgentCodeIn			  VARCHAR(14),
	   wAgentLevel				  INT,
	   wMType					  VARCHAR(5),
	   wRollSource				  VARCHAR(15),
	   wIOUFreezeAmt			  NUMERIC(18, 4),
	   wIOUFreezeAmt_N			  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD			  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt			  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_N		  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_OD		  NUMERIC(18, 4),
	   --凍隔離
	   wOtherIOUFreezeAmt		  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_N		  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_OD		  NUMERIC(18, 4),
	   ------------------------------------------
	   wIOUFreezeAmt_Direct		  NUMERIC(18, 4),
	   wIOUFreezeAmt_N_Direct	  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD_Direct	  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_Direct	  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_N_Direct	  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_OD_Direct	  NUMERIC(18, 4),
	   --凍隔離
	   wOtherIOUFreezeAmt_Direct	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_N_Direct  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_OD_Direct NUMERIC(18, 4),
	   ------------------------------------------
	   wOutstanding			  NUMERIC(18, 4),
	   wRealOutstanding			  NUMERIC(18, 4),
	   wOutstanding_N			  NUMERIC(18, 4),
	   wRealOutstanding_N		  NUMERIC(18, 4),
	   wOutstanding_OD			  NUMERIC(18, 4),
	   wRealOutstanding_OD		  NUMERIC(18, 4),
	   wOutStanding_loan		  NUMERIC(18, 4),
	   wOutStanding_N_loan		  NUMERIC(18, 4),
	   wOutStanding_OD_loan		  NUMERIC(18, 4),
	   wOutStanding_Store		  NUMERIC(18, 4),
	   wOutStanding_NSettle		  NUMERIC(18, 4)
    );
    CREATE INDEX tmpAgentIOU_idx
    ON #tmpAgentIOU
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC,
	   wMType ASC,
	   wRollSource ASC
    );

    CREATE TABLE #tmpmAgentIOU (
	   wAgentCodeIn	 VARCHAR(14),
	   wRefNo			 VARCHAR(15),
	   wCompNo		 INT,
	   wCurDateTime	 DATETIME2(7),
	   wCheckOutDateTime DATETIME2(7),
	   wCurrCode		 CHAR(3),
	   wFxRate		 NUMERIC(12, 6),
	   wAmount		 NUMERIC(18, 4),
	   wAmountHKD		 NUMERIC(18, 4),
	   wTotSetAmt		 NUMERIC(18, 4),
	   wTotSetAmtHKD	 NUMERIC(18, 4),
	   wOutstanding	 NUMERIC(18, 4),
	   wOutstandingHKD	 NUMERIC(18, 4),
	   wMType			 VARCHAR(5),
	   wTranType		 VARCHAR(5),
	   wOverdue		 CHAR(1),
	   wBadDebt		 CHAR(1),
	   wRefRID		 BIGINT,
	   wLastSettleDt	 DATETIME2(7),
	   wCreditDay		 INT,
	   wPenaltyRate	 NUMERIC(12, 6),
	   wFreezeAmt		 NUMERIC(18, 4),
	   wFreezeAmtHKD	 NUMERIC(18, 4),
	   wRollSource		 VARCHAR(15),
	   wRateType		 CHAR(1),
	   wMaxIOUHoldAmt	 NUMERIC(18, 4),
	   wSourceCurrCode	 CHAR(3),
	   wSourceFxRate	 NUMERIC(12, 6),
    );

    CREATE INDEX tmpmAgentIOU_idx
    ON #tmpmAgentIOU
    (
	   wAgentCodeIn ASC,
	   wRollSource ASC
    );

    INSERT INTO #tmpmAgentIOU
    SELECT
	   iou.wAgentCodeIn,
	   iou.wRefNo,
	   iou.wCompNo,
	   iou.wCurDateTime,
	   iou.wCheckOutDateTime,
	   iou.wCurrCode,
	   iou.wFxRate,
	   iou.wAmount,
	   iou.wAmountHKD,
	   iou.wTotSetAmt,
	   iou.wTotSetAmtHKD,
	   iou.wOutstanding,
	   iou.wOutstandingHKD,
	   iou.wMType,
	   iou.wTranType,
	   iou.wOverdue,
	   iou.wBadDebt,
	   iou.wRefRID,
	   iou.wLastSettleDt,
	   iou.wCreditDay,
	   iou.wPenaltyRate,
	   iou.wFreezeAmt,
	   iou.wFreezeAmtHKD,
	   iou.wRollSource,
	   iou.wRateType,
	   iou.wMaxIOUHoldAmt,
	   'HKD' AS wSourceCurrCode,
	   1 AS wSourceFxRate
    FROM #tmpAgentLvl_ASCV2 al
    INNER JOIN dbo.mAgentIOU iou ON al.wAgentCodeIn = iou.wAgentCodeIn
    WHERE @pCreditType = 'A'
		OR (	  @pCreditType = 'I'
			  AND iou.wMType IN ('IOU', 'CH')
		   )
		OR (	  @pCreditType = 'Y'
			  AND iou.wMType IN ('IOU', 'Y', 'CH')
		   )
		OR (	  @pCreditType = 'F'
			  AND iou.wMType IN ('IOU', 'F', 'CH')
		   )

    --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    --Cal 凍柴

    ;
    WITH cteMaxIOUHold_u AS
    (
	   SELECT
		  ROW_NUMBER() OVER (ORDER BY u.wGuid) AS tmpID,
		  al.wAgentCodeIn,
		  u.wGuid AS wGuid,
		  SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt,
		  SUM(u.wAmount) AS wTTLAmount,
		  SUM(u.wTotSetAmt) AS wTTLTotSetAmt,
		  CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount - u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt)ELSE SUM(u.wAmount - u.wTotSetAmt)END AS wOutStandingHoldAmt
	   FROM #tmpAgentLvl_ASCV2 al
	   LEFT JOIN dbo.eIOUTran u ON al.wAgentCodeIn = u.wAgentCodeIn
							 AND RIGHT(u.wTranType, 1) = 'O'
	   GROUP BY al.wAgentCodeIn,
			  u.wGuid
	   HAVING SUM(u.wMaxIOUHoldAmt) > 0
			AND SUM(u.wAmount - u.wTotSetAmt) > 0
    ),
	    cteMaxIOUHold AS
    (
	   SELECT * FROM cteMaxIOUHold_u
	   UNION
	   SELECT
		  ROW_NUMBER() OVER (ORDER BY u.wGuid) + (SELECT COUNT(*)FROM cteMaxIOUHold_u) AS tmpID,
		  al.wAgentCodeIn,
		  u.wGuid AS wGuid,
		  SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt,
		  SUM(u.wAmount) AS wTTLAmount,
		  SUM(u.wTotSetAmt) AS wTTLTotSetAmt,
		  CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount - u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt)ELSE SUM(u.wAmount - u.wTotSetAmt)END AS wOutStandingHoldAmt
	   FROM #tmpAgentLvl_ASCV2 al
	   LEFT JOIN dbo.eSpecialIOUTran u ON al.wAgentCodeIn = u.wAgentCodeIn
								   AND RIGHT(u.wTranType, 1) = 'O'
	   GROUP BY al.wAgentCodeIn,
			  u.wGuid
	   HAVING SUM(u.wMaxIOUHoldAmt) > 0
			AND SUM(u.wAmount - u.wTotSetAmt) > 0
    )
    SELECT
	   mih.*,
	   ISNULL(u.wRefNo, spu.wRefNo) AS wRefNo,
	   ISNULL(u.RowID, spu.RowID) AS RowID,
	   ISNULL(u.wAmount, spu.wAmount) AS wAmount,
	   ISNULL(u.wTotSetAmt, u.wTotSetAmt) AS wTotSetAmt,
	   ISNULL(u.wMaxIOUHoldAmt, spu.wMaxIOUHoldAmt) AS wIOUHoldAmt,
	   0 AS wRealMaxIOUHoldAmt
    INTO #tmpMaxIOUHold
    FROM cteMaxIOUHold mih
    LEFT JOIN dbo.eIOUTran u ON mih.wAgentCodeIn = u.wAgentCodeIn
						  AND mih.wGuid = u.wGuid
						  AND u.wStatus = 'O'
    LEFT JOIN dbo.eSpecialIOUTran spu ON mih.wAgentCodeIn = spu.wAgentCodeIn
								 AND mih.wGuid = spu.wGuid
								 AND spu.wStatus = 'O';

    DECLARE
	   @smhLoopIndex			 INT = 1,
	   @smhLoopCount			 INT = (SELECT ISNULL(MAX(tmpID), 0)FROM #tmpMaxIOUHold),
	   @stmpOutStandingHoldAmt	 DECIMAL(18, 6),
	   @stmpOutStandingHoldAmt_Org DECIMAL(18, 6);

    WHILE @smhLoopIndex <= @smhLoopCount
    BEGIN
	   SELECT TOP 1
		  @stmpOutStandingHoldAmt = tmih.wOutStandingHoldAmt,
		  @stmpOutStandingHoldAmt_Org = tmih.wOutStandingHoldAmt
	   FROM #tmpMaxIOUHold tmih
	   WHERE tmih.tmpID = @smhLoopIndex;
	   WITH cteOrder AS
	   (
		  SELECT TOP 10000 * FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex ORDER BY tmih.wTotSetAmt
	   )
	   UPDATE tmih
	   SET
		  tmih.wRealMaxIOUHoldAmt = @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt,
		  @stmpOutStandingHoldAmt_Org = CASE WHEN @stmpOutStandingHoldAmt_Org != @stmpOutStandingHoldAmt THEN @stmpOutStandingHoldAmt ELSE @stmpOutStandingHoldAmt_Org END,
		  @stmpOutStandingHoldAmt = CASE WHEN @stmpOutStandingHoldAmt - tmih.wIOUHoldAmt < 0 THEN 0 ELSE @stmpOutStandingHoldAmt - tmih.wIOUHoldAmt END
	   FROM cteOrder tmih;

	   IF (@stmpOutStandingHoldAmt > 0)
	   BEGIN
		  ;WITH cteOrder AS
		   (
			  SELECT TOP 1 * FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex ORDER BY tmih.wRefNo DESC
		   )
		  UPDATE tmih SET tmih.wRealMaxIOUHoldAmt = tmih.wRealMaxIOUHoldAmt + @stmpOutStandingHoldAmt FROM cteOrder tmih;
	   END;

	   SET @smhLoopIndex = @smhLoopIndex + 1;
    END

    --SELECT * FROM #tmpMaxIOUHold

    --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    --Convert TranType to IOUSource when IOUSource is null or empty
    ;
    WITH cte_AgentIOU AS
    (
	   SELECT
		  iou.wAgentCodeIn,
		  iou.wRefNo,
		  iou.wCurDateTime,
		  iou.wCheckOutDateTime,
		  iou.wCurrCode,
		  iou.wFxRate,
		  iou.wAmount,
		  iou.wAmountHKD,
		  iou.wTotSetAmt,
		  iou.wTotSetAmtHKD,
		  iou.wOutstanding,
		  iou.wOutstandingHKD,
		  iou.wMType,
		  iou.wTranType,
		  iou.wOverdue,
		  iou.wBadDebt,
		  iou.wRefRID,
		  iou.wLastSettleDt,
		  iou.wCreditDay,
		  iou.wPenaltyRate,
		  iou.wCompNo,
		  iou.wFreezeAmt,
		  iou.wFreezeAmtHKD,
		  CASE
			  WHEN ISNULL(iou.wRollSource, '') = '' THEN CASE WHEN iou.wTranType = 'SO' THEN 'CAPITAL' WHEN iou.wTranType = 'IO' THEN 'IOU' WHEN iou.wTranType = 'CIO' THEN 'CIO' END
			  WHEN iou.wRollSource IN ('CAPITAL', 'CAPITAL_M', 'HOLD_COMM', 'HOLD_STORE') THEN 'CAPITAL'
			  WHEN iou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'MTHINT'
			  ELSE iou.wRollSource
		  END AS wRollSource,
		  iou.wRateType,
		  CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle,
		  iou.wSourceCurrCode,
		  iou.wSourceFxRate
	   FROM #tmpmAgentIOU iou
	   WHERE iou.wRollSource NOT IN ('HOLD_COMM', 'HOLD_STORE')
		    AND iou.wMaxIOUHoldAmt = 0
	   UNION
	   SELECT
		  iou.wAgentCodeIn,
		  iou.wRefNo,
		  iou.wCurDateTime,
		  iou.wCheckOutDateTime,
		  iou.wCurrCode,
		  iou.wFxRate,
		  iou.wAmount,
		  iou.wAmountHKD,
		  iou.wTotSetAmt,
		  iou.wTotSetAmtHKD,
		  mh.wRealMaxIOUHoldAmt AS wOutstanding,
		  mh.wRealMaxIOUHoldAmt * iou.wFxRate AS wOutstandingHKD,
		  --,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= iou.wMaxIOUHoldAmt THEN iou.wMaxIOUHoldAmt 
		  --	WHEN iou.wAmount > 0 THEN (iou.wAmount - iou.wTotSetAmt) ELSE 0 END  AS wOutstanding
		  --,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= iou.wMaxIOUHoldAmt THEN iou.wMaxIOUHoldAmt * iou.wFxRate
		  --	WHEN iou.wAmount > 0 THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE 0 END  AS wOutstandingHKD

		  --,CASE WHEN iou.wAmount > 0 THEN iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount) ELSE 0 END  AS wOutstanding
		  --,CASE WHEN iou.wAmount > 0 THEN iou.wMaxIOUHoldAmt * ((iou.wAmountHKD - iou.wTotSetAmtHKD) / iou.wAmountHKD) ELSE 0 END  AS wOutstandingHKD
		  iou.wMType,
		  iou.wTranType,
		  iou.wOverdue,
		  iou.wBadDebt,
		  iou.wRefRID,
		  iou.wLastSettleDt,
		  iou.wCreditDay,
		  iou.wPenaltyRate,
		  iou.wCompNo,
		  iou.wFreezeAmt,
		  iou.wFreezeAmtHKD,
		  CASE
			  WHEN ISNULL(iou.wRollSource, '') = '' THEN CASE WHEN iou.wTranType = 'SO' THEN 'CAPITAL' WHEN iou.wTranType = 'IO' THEN 'IOU' WHEN iou.wTranType = 'CIO' THEN 'CIO' END
			  WHEN iou.wRollSource IN ('CAPITAL', 'CAPITAL_M', 'HOLD_COMM', 'HOLD_STORE') THEN 'CAPITAL'
			  WHEN iou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'MTHINT'
			  ELSE iou.wRollSource
		  END AS wRollSource,
		  iou.wRateType,
		  CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle,
		  iou.wSourceCurrCode,
		  iou.wSourceFxRate
	   FROM #tmpmAgentIOU iou
	   INNER JOIN #tmpMaxIOUHold mh ON iou.wRefNo = mh.wRefNo
								AND iou.wRefRID = mh.RowID
								AND iou.wAgentCodeIn = mh.wAgentCodeIn
	   WHERE iou.wMaxIOUHoldAmt > 0
	   UNION
	   SELECT
		  al.wAgentCodeIn,
		  iou.wRefNo,
		  iou.wCurDateTime,
		  iou.wCheckOutDateTime,
		  iou.wCurrCode,
		  iou.wFxRate,
		  iou.wAmount,
		  iou.wAmountHKD,
		  iou.wTotSetAmt,
		  iou.wTotSetAmtHKD,
		  iou.wAmount AS wOutstanding,
		  iou.wAmountHKD AS wOutstandingHKD,
		  iou.wType AS wMType,
		  iou.wTranType,
		  'N' AS wOverdue,
		  iou.wBadDebt,
		  iou.RowID AS wRefRID,
		  iou.wLastSettleDate AS wLastSettleDt,
		  iou.wCreditDay,
		  iou.wPenaltyRate,
		  iou.wCompNo,
		  0 AS wFreezeAmt,
		  0 AS wFreezeAmtHKD,
		  CASE
			  WHEN ISNULL(iou.wRollSource, '') = '' THEN CASE WHEN iou.wTranType = 'SO' THEN 'CAPITAL' WHEN iou.wTranType = 'IO' THEN 'IOU' WHEN iou.wTranType = 'CIO' THEN 'CIO' END
			  WHEN iou.wRollSource IN ('CAPITAL', 'CAPITAL_M', 'HOLD_COMM', 'HOLD_STORE') THEN 'CAPITAL'
			  WHEN iou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'MTHINT'
			  ELSE iou.wRollSource
		  END AS wRollSource,
		  iou.wRateType,
		  CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle,
		  iou.wSourceCurrCode,
		  iou.wSourceFxRate
	   FROM dbo.eSpecialIOUTran iou
	   INNER JOIN #tmpAgentLvl_ASCV2 al ON iou.wAgentCodeIn = al.wAgentCodeIn
	   WHERE iou.wStatus = 'O'
		    AND iou.wTranType IN ('CWO', 'TSO')
    )
    INSERT INTO #tmpAgentIOU
    SELECT
	   al.wAgentCodeIn,
	   al.wAgentLevel,
	   iou.wMType,
	   iou.wRollSource,
	   0 AS wIOUFreezeAmt,
	   0 AS wIOUFreezeAmt_N,
	   0 AS wIOUFreezeAmt_OD,
	   0 AS wTTLIOUFreezeAmt,
	   0 AS wTTLIOUFreezeAmt_N,
	   0 AS wTTLIOUFreezeAmt_OD,
	   0 AS wOtherIOUFreezeAmt,
	   0 AS wOtherIOUFreezeAmt_N,
	   0 AS wOtherIOUFreezeAmt_OD,
	   0 AS wIOUFreezeAmt_Direct,
	   0 AS wIOUFreezeAmt_N_Direct,
	   0 AS wIOUFreezeAmt_OD_Direct,
	   0 AS wTTLIOUFreezeAmt_Direct,
	   0 AS wTTLIOUFreezeAmt_N_Direct,
	   0 AS wTTLIOUFreezeAmt_OD_Direct,
	   0 AS wOtherIOUFreezeAmt_Direct,
	   0 AS wOtherIOUFreezeAmt_N_Direct,
	   0 AS wOtherIOUFreezeAmt_OD_Direct,
	   SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END) AS wOutstanding,
	   SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END * CASE WHEN iou.wIsSettle = 'Y' OR iou.wMType = 'F' THEN 1 ELSE 0 END
		  * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wRealOutstanding,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END) AS wOutstanding_N,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END
		  * CASE WHEN iou.wIsSettle = 'Y' OR iou.wMType = 'F' THEN 1 ELSE 0 END * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wRealOutstanding_N,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END) AS wOutstanding_OD,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END
		  * CASE WHEN iou.wIsSettle = 'Y' OR iou.wMType = 'F' THEN 1 ELSE 0 END * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wRealOutstanding_OD,
	   SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END * CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
		  * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wOutstanding_loan,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END * CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
		  * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wOutStanding_N_loan,
	   SUM(iou.wOutstanding * CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END
		  * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wOutstanding_OD_loan,
	   SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END * CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
		  * CASE WHEN iou.wTranType IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wOutstanding_Store,
	   SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wSourceFxRate * curr2.wFxRate END * CASE WHEN iou.wIsSettle = 'N' THEN 1 ELSE 0 END
		  * CASE WHEN iou.wTranType NOT IN ('CWO', 'TSO') THEN 1 ELSE 0 END
		 ) AS wOutStanding_NSettle
    FROM #tmpAgentLvl_ASCV2 al
    INNER JOIN cte_AgentIOU iou ON al.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN #tmpCurrRate curr ON iou.wCurrCode = curr.wCurrCode
							AND curr.wToCurrCode = 'HKD'
    LEFT JOIN #tmpCurrRate curr2 ON iou.wSourceCurrCode = curr.wCurrCode
							AND curr.wToCurrCode = 'HKD'
    GROUP BY al.wAgentCodeIn,
		   al.wAgentLevel,
		   iou.wMType,
		   iou.wRollSource;

    -- Update Freeze Amt Data.
    UPDATE iou
    SET
	   iou.wIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt, 0),
	   iou.wIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   iou.wIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   iou.wTTLIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt, 0),
	   iou.wTTLIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   iou.wTTLIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   -----------------------------------------------
	   iou.wIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0),
	   iou.wIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0),
	   iou.wIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0),
	   iou.wTTLIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0),
	   iou.wTTLIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0),
	   iou.wTTLIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0)
    FROM #tmpAgentIOU iou
    LEFT JOIN #tmpAgentFreeze Freeze ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
								AND iou.wMType = Freeze.wMType
								AND iou.wRollSource = Freeze.wRollSource;

    -- INSERT MISSING FREEZE IOU
    INSERT INTO #tmpAgentIOU
    SELECT
	   Freeze.wAgentCodeIn,
	   Freeze.wAgentLevel,
	   Freeze.wMType,
	   Freeze.wRollSource,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) AS wIOUFreezeAmt,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wIOUFreezeAmt_N,
	   ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wIOUFreezeAmt_OD,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) AS wTTLIOUFreezeAmt,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wTTLIOUFreezeAmt_N,
	   ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wTTLIOUFreezeAmt_OD,
	   0 AS wOtherIOUFreezeAmt,
	   0 AS wOtherIOUFreezeAmt_N,
	   0 AS wOtherIOUFreezeAmt_OD,
	   -----------------------------------------------
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) AS wIOUFreezeAmt_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wIOUFreezeAmt_N_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wIOUFreezeAmt_OD_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) AS wTTLIOUFreezeAmt_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wTTLIOUFreezeAmt_N_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wTTLIOUFreezeAmt_OD_Direct,
	   0 AS wOtherIOUFreezeAmt_Direct,
	   0 AS wOtherIOUFreezeAmt_N_Direct,
	   0 AS wOtherIOUFreezeAmt_OD_Direct,
	   -----------------------------------------------
	   0 AS wOutstanding,
	   0 AS wRealOutstanding,
	   0 AS wOutstanding_N,
	   0 AS wRealOutstanding_N,
	   0 AS wOutstanding_OD,
	   0 AS wRealOutstanding_OD,
	   0 AS wOutstanding_loan,
	   0 AS wOutStanding_N_loan,
	   0 AS wOutstanding_OD_loan,
	   0 AS wOutstanding_Store,
	   0 AS wOutStanding_NSettle
    FROM #tmpAgentIOU iou
    RIGHT JOIN #tmpAgentFreeze Freeze ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
								 AND iou.wMType = Freeze.wMType
								 AND iou.wRollSource = Freeze.wRollSource
    WHERE iou.wAgentCodeIn IS NULL;

    -----------------------------------------------------------------------------------------

    -- Update Other Freeze Amt Data.
    UPDATE iou
    SET
	   iou.wOtherIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt, 0),
	   iou.wOtherIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   iou.wOtherIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD, 0),
	   iou.wOtherIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0),
	   iou.wOtherIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0),
	   iou.wOtherIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0)
    FROM #tmpAgentIOU iou
    LEFT JOIN #tmpAgentFreeze_Other Freeze ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
									 AND iou.wMType = Freeze.wMType
									 AND iou.wRollSource = Freeze.wRollSource;

    -- INSERT MISSING FREEZE IOU
    INSERT INTO #tmpAgentIOU
    SELECT
	   Freeze.wAgentCodeIn,
	   Freeze.wAgentLevel,
	   Freeze.wMType,
	   Freeze.wRollSource,
	   0 AS wIOUFreezeAmt,
	   0 AS wIOUFreezeAmt_N,
	   0 AS wIOUFreezeAmt_OD,
	   0 AS wTTLIOUFreezeAmt,
	   0 AS wTTLIOUFreezeAmt_N,
	   0 AS wTTLIOUFreezeAmt_OD,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) AS wOtherIOUFreezeAmt,
	   ISNULL(Freeze.wIOUFreezeAmt, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wOtherIOUFreezeAmt_N,
	   ISNULL(Freeze.wIOUFreezeAmt_OD, 0) AS wOtherIOUFreezeAmt_OD,
	   -----------------------------------------------
	   0 AS wIOUFreezeAmt_Direct,
	   0 AS wIOUFreezeAmt_N_Direct,
	   0 AS wIOUFreezeAmt_OD_Direct,
	   0 AS wTTLIOUFreezeAmt_Direct,
	   0 AS wTTLIOUFreezeAmt_N_Direct,
	   0 AS wTTLIOUFreezeAmt_OD_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) AS wOtherIOUFreezeAmt_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_Direct, 0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wOtherIOUFreezeAmt_N_Direct,
	   ISNULL(Freeze.wIOUFreezeAmt_OD_Direct, 0) AS wOtherIOUFreezeAmt_OD_Direct,
	   0 AS wOutstanding,
	   0 AS wRealOutstanding,
	   0 AS wOutstanding_N,
	   0 AS wRealOutstanding_N,
	   0 AS wOutstanding_OD,
	   0 AS wRealOutstanding_OD,
	   0 AS wOutstanding_loan,
	   0 AS wOutStanding_N_loan,
	   0 AS wOutstanding_OD_loan,
	   0 AS wOutstanding_Store,
	   0 AS wOutStanding_NSettle
    FROM #tmpAgentIOU iou
    RIGHT JOIN #tmpAgentFreeze_Other Freeze ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
									  AND iou.wMType = Freeze.wMType
									  AND iou.wRollSource = Freeze.wRollSource
    WHERE iou.wAgentCodeIn IS NULL;

    --SELECT N'IOU',* FROM #tmpAgentIOU
    --SELECT N'IOU',* FROM #tmpAgentIOU WHERE wAgentCodeIn = '2900020005' ORDER BY wAgentLevel desc--WHERE wMType = 'F'
    --SELECT DISTINCT wMType,wRollSource FROM #tmpAgentIOU 

    ---------------------------------------------------------------------------------------------------------------------
    --Get Credit Tran with Convert to HKD

    CREATE TABLE #tmpAgentCredit (
	   wAgentCodeIn		 VARCHAR(14),
	   wAgentLevel			 INT,
	   wCreditAmt			 NUMERIC(18, 4),
	   wCapitalAmt			 NUMERIC(18, 4),
	   wMthInterestAmt		 NUMERIC(18, 4),
	   wCreditCapitalAmt	 NUMERIC(18, 4),
	   wCashLoanAmt		 NUMERIC(18, 4),
	   wMasterCasinoCreditAmt NUMERIC(18, 4),
	   wEXPCreditAmt		 NUMERIC(18, 4),
	   wTTLEXPCreditAmt		 NUMERIC(18, 4),
	   wCreditAmtYellow		 NUMERIC(18, 4),
	   wCreditYellow_Type	 VARCHAR(2),
	   wCreditAmtForeign	 NUMERIC(18, 4),
	   wFreezeAmt			 NUMERIC(18, 4),
	   wURemark			 VARCHAR(20)
    );
    CREATE INDEX tmpAgentCredit_idx
    ON #tmpAgentCredit
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC
    );
    WITH cte_AgentBal AS
    (
	   SELECT
		  al.wAgentCodeIn,
		  ISNULL(SUM(ab.wCapitalAmt * curr.wFxRate + ab.wForeignCapitalAmt * curr.wFxRate), 0) AS wCapitalAmt,
		  ISNULL(SUM(ab.wMthInterestAmt * curr.wFxRate), 0) AS wMthInterestAmt,
		  ISNULL(SUM(ab.wFreezeAmt * curr.wFxRate), 0) AS wFreezeAmt
	   FROM #tmpAgentLvl_ASCV2 al
	   LEFT JOIN dbo.mAgentBal ab ON al.wAgentCodeIn = ab.wAgentCodeIn
	   LEFT JOIN #tmpCurrRate curr ON ab.wCurrCode = curr.wCurrCode
							    AND curr.wToCurrCode = 'HKD'
	   GROUP BY al.wAgentCodeIn
    ),
	    cte_AgentCreditFilter AS
    (
	   SELECT ct.*
	   FROM dbo.eCreditTran ct
	   INNER JOIN #tmpAgentUPLvl uplv ON uplv.wUpLvlAgentCodeIn = ct.wAgentCodeIn
	   WHERE ct.wStatus = 'O'
    ),
	    cte_AgentCredit AS
    (
	   SELECT
		  al.wAgentCodeIn,
		  al.wAgentLevel,
		  ISNULL(SUM(ct.wCreditAmt * curr.wFxRate), 0) AS wCreditAmt,
		  ISNULL(SUM(ct.wCapitalAmt * curr.wFxRate), 0) AS wCapitalAmt,
		  ISNULL(SUM(ct.wMthInterestAmt * curr.wFxRate), 0) AS wMthInterestAmt,
		  ISNULL(SUM(ct.wCreditCapitalAmt * curr.wFxRate), 0) AS wCreditCapitalAmt,
		  ISNULL(SUM(ct.wCashLoanAmt * curr.wFxRate), 0) AS wCashLoanAmt,
		  ISNULL(SUM(ct.wMasterCasinoCreditAmt * curr.wFxRate), 0) AS wMasterCasinoCreditAmt,
		  ISNULL(SUM(ct.wCreditAmtYellow * curr.wFxRate), 0) AS wCreditAmtYellow,
		  CASE WHEN ISNULL(ct.wCreditYellow_Type, '') = '' THEN 1 ELSE ISNULL(ct.wCreditYellow_Type, '')END AS wCreditYellow_Type,
		  ISNULL(SUM(ct.wCreditAmtForeign * curr.wFxRate), 0) AS wCreditAmtForeign,
		  MAX(ct.wURemark) AS wURemark
	   FROM #tmpAgentLvl_ASCV2 al
	   LEFT JOIN cte_AgentCreditFilter ct ON al.wAgentCodeIn = ct.wAgentCodeIn
	   LEFT JOIN #tmpCurrRate curr ON ct.wCurrCode = curr.wCurrCode
							    AND curr.wToCurrCode = 'HKD'
	   GROUP BY al.wAgentCodeIn,
			  al.wAgentLevel,
			  CASE WHEN ISNULL(ct.wCreditYellow_Type, '') = '' THEN 1 ELSE ISNULL(ct.wCreditYellow_Type, '')END
    ),
	    cte_AgentEXPCredit AS
    (
	   SELECT
		  emi.wAgentCodeIn,
		  SUM(emi.wConfrimInterestAmount + emi.wConfrimPoint) AS wEXPCreditAmt
	   FROM dbo.eMonthlyInterest emi
	   INNER JOIN #tmpAgentUPLvl uplv ON uplv.wUpLvlAgentCodeIn = emi.wAgentCodeIn
	   WHERE emi.wStatus = 'A'
	   GROUP BY emi.wAgentCodeIn
    ),
	    cte_AgentIOU AS
    (
	   SELECT wAgentCodeIn, SUM(wOutstanding_OD) AS wOutstanding_OD FROM #tmpAgentIOU GROUP BY wAgentCodeIn
    )
    INSERT INTO #tmpAgentCredit
    SELECT
	   ac.wAgentCodeIn,
	   ac.wAgentLevel,
	   ac.wCreditAmt,
	   ISNULL(ab.wCapitalAmt, 0) AS wCapitalAmt,
	   ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
	   ac.wCreditCapitalAmt,
	   ac.wCashLoanAmt,
	   ac.wMasterCasinoCreditAmt,
	   EXPC.wEXPCreditAmt,
	   CASE
		   WHEN iou.wOutstanding_OD = 0 THEN (ISNULL(ab.wCapitalAmt, 0) * 0.05) + EXPC.wEXPCreditAmt + ((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) * 0.05)
		   ELSE (((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) + ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wMthInterestAmt, 0)) - iou.wOutstanding_OD) * 0.02
	   END AS wTTLEXPCreditAmt,
	   ac.wCreditAmtYellow,
	   ac.wCreditYellow_Type,
	   ac.wCreditAmtForeign,
	   ISNULL(ab.wFreezeAmt, 0) AS wFreezeAmt,
	   ac.wURemark
    FROM cte_AgentCredit ac
    LEFT JOIN cte_AgentBal ab ON ac.wAgentCodeIn = ab.wAgentCodeIn
    LEFT JOIN cte_AgentIOU iou ON ac.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN cte_AgentEXPCredit EXPC ON EXPC.wAgentCodeIn = ac.wAgentCodeIn;

    --SELECT N'股本,批額,月息,etc',* FROM #tmpAgentCredit ORDER BY wAgentLevel desc

    ---------------------------------------------------------------------------------------------------------------------
    --Get IOU Penalty with Convert to HKD

    CREATE TABLE #tmpAgentIOUPenalty (
	   wAgentCodeIn  VARCHAR(14),
	   wIOUPenalty	  NUMERIC(18, 4),
	   wIOUPenalty_Y NUMERIC(18, 4),
	   wIOUPenalty_F NUMERIC(18, 4)
    );

    CREATE INDEX tmpAgentIOUPenalty_idx
    ON #tmpAgentIOUPenalty (wAgentCodeIn ASC);
    WITH cte_AgentIOUPenalty AS
    (
	   SELECT
		  al.wAgentCodeIn,
		  ISNULL(SUM((eip.wInAmt - eip.wTotSettleAmt) * curr.wFxRate), 0) AS wIOUPenalty,
		  ISNULL(eip.wMType, 'IOU') AS wMType
	   FROM #tmpAgentLvl_ASCV2 al
	   INNER JOIN dbo.eIOUPenalty eip ON al.wAgentCodeIn = eip.wAgentCodeIn
								  AND ISNULL(eip.wActionType, '') = ''
								  AND eip.wStatus = 'O'
								  AND eip.wDisable_Permanent != 1
								  AND eip.wDisable_Current != 1
	   LEFT JOIN #tmpCurrRate curr ON eip.wCurrCode = curr.wCurrCode
							    AND curr.wToCurrCode = 'HKD'
	   GROUP BY al.wAgentCodeIn,
			  ISNULL(eip.wMType, 'IOU')
    )
    INSERT INTO #tmpAgentIOUPenalty
    SELECT
	   ioup.wAgentCodeIn,
	   SUM(CASE WHEN ioup.wMType = 'IOU' THEN ioup.wIOUPenalty ELSE 0 END) AS wIOUPenalty,
	   SUM(CASE WHEN ioup.wMType = 'Y' THEN ioup.wIOUPenalty ELSE 0 END) AS wIOUPenalty_Y,
	   SUM(CASE WHEN ioup.wMType = 'F' THEN ioup.wIOUPenalty ELSE 0 END) AS wIOUPenalty_F
    FROM cte_AgentIOUPenalty ioup
    GROUP BY ioup.wAgentCodeIn;

    --SELECT * FROM #tmpAgentIOUPenalty
    ---------------------------------------------------------------------------------------------------------------------

    CREATE TABLE #tmpAgentCredit_Dtl (
	   wAgentCodeIn			  VARCHAR(14),
	   wAgentLevel				  INT,
	   wURemark				  VARCHAR(20),
	   wCreditAmt				  NUMERIC(18, 4),
	   wCapitalAmt				  NUMERIC(18, 4),
	   wMthInterestAmt			  NUMERIC(18, 4),
	   wCreditCapitalAmt		  NUMERIC(18, 4),
	   wCashLoanAmt			  NUMERIC(18, 4),
	   wMasterCasinoCreditAmt	  NUMERIC(18, 4),
	   wEXPCreditAmt			  NUMERIC(18, 4),
	   wTTLEXPCreditAmt			  NUMERIC(18, 4),
	   wCreditAmtYellow			  NUMERIC(18, 4),
	   wCreditYellow_Type		  VARCHAR(2),
	   wCreditAmtForeign		  NUMERIC(18, 4),
	   wFreezeAmt				  NUMERIC(18, 4),
	   wTTLFreezeAmt			  NUMERIC(18, 4),
	   ---------------------------------------------
	   wIOUFreezeAmt			  NUMERIC(18, 4),
	   wIOUFreezeAmt_OD			  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt			  NUMERIC(18, 4),
	   wTTLIOUFreezeAmt_OD		  NUMERIC(18, 4),
	   ---------------------------------------------
	   wIOUFreezeAmt_CAP		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MTH		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MASTER		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CREDIT		  NUMERIC(18, 4),
	   wIOUFreezeAmt_IOU		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CIO		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CH			  NUMERIC(18, 4),
	   wIOUFreezeAmt_Y			  NUMERIC(18, 4),
	   wIOUFreezeAmt_F			  NUMERIC(18, 4),
	   --未過期
	   wIOUFreezeAmt_CAP_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MTH_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MASTER_N	  NUMERIC(18, 4),
	   wIOUFreezeAmt_CREDIT_N	  NUMERIC(18, 4),
	   wIOUFreezeAmt_IOU_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CIO_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CH_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_Y_N		  NUMERIC(18, 4),
	   wIOUFreezeAmt_F_N		  NUMERIC(18, 4),
	   --已過期
	   wIOUFreezeAmt_CAP_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MTH_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_MASTER_OD	  NUMERIC(18, 4),
	   wIOUFreezeAmt_CREDIT_OD	  NUMERIC(18, 4),
	   wIOUFreezeAmt_IOU_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CIO_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_CH_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_Y_OD		  NUMERIC(18, 4),
	   wIOUFreezeAmt_F_OD		  NUMERIC(18, 4),
	   ---------------------------------------------
	   --Freeze Other
	   wOtherIOUFreezeAmt_CAP	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MTH	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MASTER	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CREDIT	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_IOU	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CIO	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CH		  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_Y		  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_F		  NUMERIC(18, 4),
	   --未過期
	   wOtherIOUFreezeAmt_CAP_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MTH_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MASTER_N  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CREDIT_N  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_IOU_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CIO_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CH_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_Y_N	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_F_N	  NUMERIC(18, 4),
	   --已過期
	   wOtherIOUFreezeAmt_CAP_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MTH_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_MASTER_OD NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CREDIT_OD NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_IOU_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CIO_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_CH_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_Y_OD	  NUMERIC(18, 4),
	   wOtherIOUFreezeAmt_F_OD	  NUMERIC(18, 4),
	   ---------------------------------------------

	   --個人 未扣凍M 借貸
	   wOutstanding_CAP			  NUMERIC(18, 4),
	   wOutstanding_MTH			  NUMERIC(18, 4),
	   wOutstanding_MASTER		  NUMERIC(18, 4),
	   wOutstanding_CREDIT		  NUMERIC(18, 4),
	   wOutstanding_IOU			  NUMERIC(18, 4),
	   wOutstanding_CIO			  NUMERIC(18, 4),
	   wOutstanding_CH			  NUMERIC(18, 4),
	   wOutstanding_Y			  NUMERIC(18, 4),
	   wOutstanding_Y_loan		  NUMERIC(18, 4),
	   wOutstanding_Y_Store		  NUMERIC(18, 4),
	   wOutstanding_Y_NSettle	  NUMERIC(18, 4),
	   wOutstanding_F			  NUMERIC(18, 4),
	   wOutstanding_F_loan		  NUMERIC(18, 4),
	   wOutstanding_F_Store		  NUMERIC(18, 4),
	   wOutstanding_F_NSettle	  NUMERIC(18, 4),
	   --個人 未扣凍M 借貸 -- 未過期
	   wOutstanding_CAP_N		  NUMERIC(18, 4),
	   wOutstanding_MTH_N		  NUMERIC(18, 4),
	   wOutstanding_MASTER_N		  NUMERIC(18, 4),
	   wOutstanding_CREDIT_N		  NUMERIC(18, 4),
	   wOutstanding_IOU_N		  NUMERIC(18, 4),
	   wOutstanding_CIO_N		  NUMERIC(18, 4),
	   wOutstanding_CH_N		  NUMERIC(18, 4),
	   wOutstanding_Y_N			  NUMERIC(18, 4),
	   wOutstanding_Y_N_loan		  NUMERIC(18, 4),
	   wOutstanding_F_N			  NUMERIC(18, 4),
	   wOutstanding_F_N_loan		  NUMERIC(18, 4),
	   --個人 未扣凍M 借貸 -- 已過期
	   wOutstanding_CAP_OD		  NUMERIC(18, 4),
	   wOutstanding_MTH_OD		  NUMERIC(18, 4),
	   wOutstanding_MASTER_OD	  NUMERIC(18, 4),
	   wOutstanding_CREDIT_OD	  NUMERIC(18, 4),
	   wOutstanding_IOU_OD		  NUMERIC(18, 4),
	   wOutstanding_CIO_OD		  NUMERIC(18, 4),
	   wOutstanding_CH_OD		  NUMERIC(18, 4),
	   wOutstanding_Y_OD		  NUMERIC(18, 4),
	   wOutstanding_Y_OD_loan	  NUMERIC(18, 4),
	   wOutstanding_F_OD		  NUMERIC(18, 4),
	   wOutstanding_F_OD_loan	  NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --連下線 總 借貸
	   wTTLOutstanding_CAP		  NUMERIC(18, 4),
	   wTTLOutstanding_MTH		  NUMERIC(18, 4),
	   wTTLOutstanding_MASTER	  NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT	  NUMERIC(18, 4),
	   wTTLOutstanding_IOU		  NUMERIC(18, 4),
	   wTTLOutstanding_CIO		  NUMERIC(18, 4),
	   wTTLOutstanding_CH		  NUMERIC(18, 4),
	   wTTLOutstanding_Y		  NUMERIC(18, 4),
	   wTTLOutstanding_Y_loan	  NUMERIC(18, 4),
	   wTTLOutstanding_Y_Store	  NUMERIC(18, 4),
	   wTTLOutstanding_Y_NSettle	  NUMERIC(18, 4),
	   wTTLOutstanding_F		  NUMERIC(18, 4),
	   wTTLOutstanding_F_loan	  NUMERIC(18, 4),
	   wTTLOutstanding_F_Store	  NUMERIC(18, 4),
	   wTTLOutstanding_F_NSettle	  NUMERIC(18, 4),
	   --連下線 總 借貸 -- 未過期
	   wTTLOutstanding_CAP_N		  NUMERIC(18, 4),
	   wTTLOutstanding_MTH_N		  NUMERIC(18, 4),
	   wTTLOutstanding_MASTER_N	  NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT_N	  NUMERIC(18, 4),
	   wTTLOutstanding_IOU_N		  NUMERIC(18, 4),
	   wTTLOutstanding_CIO_N		  NUMERIC(18, 4),
	   wTTLOutstanding_CH_N		  NUMERIC(18, 4),
	   wTTLOutstanding_Y_N		  NUMERIC(18, 4),
	   wTTLOutstanding_Y_N_loan	  NUMERIC(18, 4),
	   wTTLOutstanding_F_N		  NUMERIC(18, 4),
	   wTTLOutstanding_F_N_loan	  NUMERIC(18, 4),
	   --連下線 總 借貸 -- 已過期
	   wTTLOutstanding_CAP_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_MTH_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_MASTER_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_CREDIT_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_IOU_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_CIO_OD	  NUMERIC(18, 4),
	   wTTLOutstanding_CH_OD		  NUMERIC(18, 4),
	   wTTLOutstanding_Y_OD		  NUMERIC(18, 4),
	   wTTLOutstanding_Y_OD_loan	  NUMERIC(18, 4),
	   wTTLOutstanding_F_OD		  NUMERIC(18, 4),
	   wTTLOutstanding_F_OD_loan	  NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --連下線 已扣凍M 借貸
	   wRealOutstanding_CAP		  NUMERIC(18, 4),
	   wRealOutstanding_MTH		  NUMERIC(18, 4),
	   wRealOutstanding_MASTER	  NUMERIC(18, 4),
	   wRealOutstanding_CREDIT	  NUMERIC(18, 4),
	   wRealOutstanding_IOU		  NUMERIC(18, 4),
	   wRealOutstanding_CIO		  NUMERIC(18, 4),
	   wRealOutstanding_CH		  NUMERIC(18, 4),
	   wRealOutstanding_Y		  NUMERIC(18, 4),
	   wRealOutstanding_F		  NUMERIC(18, 4),
	   --連下線 已扣凍M 借貸 -- 未過期
	   wRealOutstanding_CAP_N	  NUMERIC(18, 4),
	   wRealOutstanding_MTH_N	  NUMERIC(18, 4),
	   wRealOutstanding_MASTER_N	  NUMERIC(18, 4),
	   wRealOutstanding_CREDIT_N	  NUMERIC(18, 4),
	   wRealOutstanding_IOU_N	  NUMERIC(18, 4),
	   wRealOutstanding_CIO_N	  NUMERIC(18, 4),
	   wRealOutstanding_CH_N		  NUMERIC(18, 4),
	   wRealOutstanding_Y_N		  NUMERIC(18, 4),
	   wRealOutstanding_F_N		  NUMERIC(18, 4),
	   --連下線 已扣凍M 借貸 -- 已過期
	   wRealOutstanding_CAP_OD	  NUMERIC(18, 4),
	   wRealOutstanding_MTH_OD	  NUMERIC(18, 4),
	   wRealOutstanding_MASTER_OD	  NUMERIC(18, 4),
	   wRealOutstanding_CREDIT_OD	  NUMERIC(18, 4),
	   wRealOutstanding_IOU_OD	  NUMERIC(18, 4),
	   wRealOutstanding_CIO_OD	  NUMERIC(18, 4),
	   wRealOutstanding_CH_OD	  NUMERIC(18, 4),
	   wRealOutstanding_Y_OD		  NUMERIC(18, 4),
	   wRealOutstanding_F_OD		  NUMERIC(18, 4),
	   ----------------------------------------------------------------------

	   --罰息
	   wIOUPenalty				  NUMERIC(18, 4),
	   wIOUPenalty_Y			  NUMERIC(18, 4),
	   wIOUPenalty_F			  NUMERIC(18, 4),
	   wTTLIOUPenalty			  NUMERIC(18, 4),
	   wTTLIOUPenalty_Y			  NUMERIC(18, 4),
	   wTTLIOUPenalty_F			  NUMERIC(18, 4)
    );
    CREATE INDEX tmpAgentCredit_Dtl_idx
    ON #tmpAgentCredit_Dtl
    (
	   wAgentCodeIn ASC,
	   wAgentLevel ASC
    );
    WITH cte_AgentCredit AS
    (
	   SELECT
		  ac.wAgentCodeIn,
		  ac.wAgentLevel,
		  ac.wURemark,
		  ac.wCreditAmt,
		  ac.wCapitalAmt,
		  ac.wMthInterestAmt,
		  ac.wCreditCapitalAmt,
		  ac.wCashLoanAmt,
		  ac.wMasterCasinoCreditAmt,
		  ac.wEXPCreditAmt,
		  CASE WHEN ac.wTTLEXPCreditAmt < 0 THEN 0 ELSE ac.wTTLEXPCreditAmt END AS wTTLEXPCreditAmt,
		  ac.wCreditAmtYellow,
		  ac.wCreditYellow_Type,
		  ac.wCreditAmtForeign,
		  ac.wFreezeAmt,
		  ac.wFreezeAmt AS wTTLFreezeAmt,
		  ISNULL(iou.wIOUFreezeAmt, 0) AS wIOUFreezeAmt,
		  ISNULL(iou.wIOUFreezeAmt_OD, 0) AS wIOUFreezeAmt_OD,
		  ISNULL(iou.wTTLIOUFreezeAmt, 0) AS wTTLIOUFreezeAmt,
		  ISNULL(iou.wTTLIOUFreezeAmt_OD, 0) AS wTTLIOUFreezeAmt_OD,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CAP,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_MTH,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CIO,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CH,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_Y,
		  CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_F,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_IOU,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CAP_N,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_MTH_N,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER_N,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT_N,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CIO_N,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CH_N,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_Y_N,
		  CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_F_N,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_IOU_N,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CAP_OD,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_MTH_OD,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER_OD,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT_OD,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CIO_OD,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CH_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_Y_OD,
		  CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_F_OD,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_IOU_OD,
		  ------------------------------------------------------------------------------------
		  --Freeze Other
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP_N,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH_N,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER_N,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT_N,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO_N,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH_N,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y_N,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F_N,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU_N,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP_OD,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH_OD,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER_OD,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT_OD,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO_OD,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y_OD,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F_OD,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU_OD,
		  ------------------------------------------------------------------------------------
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CAP,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_MTH,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_MASTER,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CREDIT,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CIO,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CH,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_Y,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_F,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding ELSE 0 END AS wOutstanding_IOU,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CAP_N,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_MTH_N,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_MASTER_N,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CREDIT_N,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CIO_N,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CH_N,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_Y_N,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_F_N,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_IOU_N,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CAP_OD,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_MTH_OD,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_MASTER_OD,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CREDIT_OD,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CIO_OD,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CH_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_Y_OD,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_F_OD,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_IOU_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_loan ELSE 0 END AS wOutstanding_Y_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_N_loan ELSE 0 END AS wOutstanding_Y_N_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_OD_loan ELSE 0 END AS wOutstanding_Y_OD_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_Store ELSE 0 END AS wOutstanding_Y_Store,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_NSettle ELSE 0 END AS wOutstanding_Y_NSettle,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_loan ELSE 0 END AS wOutstanding_F_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_N_loan ELSE 0 END AS wOutstanding_F_N_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_OD_loan ELSE 0 END AS wOutstanding_F_OD_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_Store ELSE 0 END AS wOutstanding_F_Store,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_NSettle ELSE 0 END AS wOutstanding_F_NSettle,
		  ------------------------------------------------------------------------------
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CAP,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_MTH,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_MASTER,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CREDIT,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CIO,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CH,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_Y,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_F,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_IOU,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CAP_N,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_MTH_N,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_MASTER_N,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CREDIT_N,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CIO_N,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CH_N,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_Y_N,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_F_N,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_IOU_N,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CAP_OD,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_MTH_OD,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_MASTER_OD,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CREDIT_OD,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CIO_OD,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CH_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_Y_OD,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_F_OD,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_IOU_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_loan ELSE 0 END AS wTTLOutstanding_Y_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_N_loan ELSE 0 END AS wTTLOutstanding_Y_N_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_OD_loan ELSE 0 END AS wTTLOutstanding_Y_OD_loan,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_Store ELSE 0 END AS wTTLOutstanding_Y_Store,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wOutStanding_NSettle ELSE 0 END AS wTTLOutstanding_Y_NSettle,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_loan ELSE 0 END AS wTTLOutstanding_F_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_N_loan ELSE 0 END AS wTTLOutstanding_F_N_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_OD_loan ELSE 0 END AS wTTLOutstanding_F_OD_loan,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_Store ELSE 0 END AS wTTLOutstanding_F_Store,
		  CASE WHEN iou.wMType = 'F' THEN iou.wOutStanding_NSettle ELSE 0 END AS wTTLOutstanding_F_NSettle,
		  ------------------------------------------------------------------------------
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CAP,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_MTH,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_MASTER,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CREDIT,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CIO,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CH,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_Y,
		  CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_F,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_IOU,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CAP_N,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_MTH_N,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_MASTER_N,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CREDIT_N,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CIO_N,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CH_N,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_Y_N,
		  CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_F_N,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_IOU_N,
		  CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CAP_OD,
		  CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_MTH_OD,
		  CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_MASTER_OD,
		  CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CREDIT_OD,
		  CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CIO_OD,
		  CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CH_OD,
		  CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_Y_OD,
		  CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_F_OD,
		  CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL', 'MTHINT', 'MASTER', 'CREDIT', 'CIO') THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_IOU_OD
	   FROM #tmpAgentCredit ac
	   LEFT JOIN #tmpAgentIOU iou ON ac.wAgentCodeIn = iou.wAgentCodeIn
    )
    INSERT INTO #tmpAgentCredit_Dtl
    SELECT
	   ac.wAgentCodeIn,
	   ac.wAgentLevel,
	   ISNULL(ac.wURemark, '') AS wURemark,
	   ISNULL(ac.wCreditAmt, 0) AS wCreditAmt,
	   ISNULL(ac.wCapitalAmt, 0) AS wCapitalAmt,
	   ISNULL(ac.wMthInterestAmt, 0) AS wMthInterestAmt,
	   ISNULL(ac.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
	   ISNULL(ac.wCashLoanAmt, 0) AS wCashLoanAmt,
	   ISNULL(ac.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
	   ISNULL(ac.wEXPCreditAmt, 0) AS wEXPCreditAmt,
	   ISNULL(ac.wTTLEXPCreditAmt, 0) AS wTTLEXPCreditAmt,
	   ISNULL(ac.wCreditAmtYellow, 0) AS wCreditAmtYellow,
	   ISNULL(ac.wCreditYellow_Type, 1) AS wCreditYellow_Type,
	   ISNULL(ac.wCreditAmtForeign, 0) AS wCreditAmtForeign,
	   ISNULL(ac.wFreezeAmt, 0) AS wFreezeAmt,
	   ISNULL(ac.wFreezeAmt, 0) AS wTTLFreezeAmt,
	   -----------------------------------------------------------------
	   SUM(ac.wIOUFreezeAmt) AS wIOUFreezeAmt,
	   SUM(ac.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD,
	   SUM(ac.wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt,
	   SUM(ac.wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD,
	   -----------------------------------------------------------------
	   SUM(ac.wIOUFreezeAmt_CAP) AS wIOUFreezeAmt_CAP,
	   SUM(ac.wIOUFreezeAmt_MTH) AS wIOUFreezeAmt_MTH,
	   SUM(ac.wIOUFreezeAmt_MASTER) AS wIOUFreezeAmt_MASTER,
	   SUM(ac.wIOUFreezeAmt_CREDIT) AS wIOUFreezeAmt_CREDIT,
	   SUM(ac.wIOUFreezeAmt_IOU) AS wIOUFreezeAmt_IOU,
	   SUM(ac.wIOUFreezeAmt_CIO) AS wIOUFreezeAmt_CIO,
	   SUM(ac.wIOUFreezeAmt_CH) AS wIOUFreezeAmt_CH,
	   SUM(ac.wIOUFreezeAmt_Y) AS wIOUFreezeAmt_Y,
	   SUM(ac.wIOUFreezeAmt_F) AS wIOUFreezeAmt_F,
	   SUM(ac.wIOUFreezeAmt_CAP_N) AS wIOUFreezeAmt_CAP_N,
	   SUM(ac.wIOUFreezeAmt_MTH_N) AS wIOUFreezeAmt_MTH_N,
	   SUM(ac.wIOUFreezeAmt_MASTER_N) AS wIOUFreezeAmt_MASTER_N,
	   SUM(ac.wIOUFreezeAmt_CREDIT_N) AS wIOUFreezeAmt_CREDIT_N,
	   SUM(ac.wIOUFreezeAmt_IOU_N) AS wIOUFreezeAmt_IOU_N,
	   SUM(ac.wIOUFreezeAmt_CIO_N) AS wIOUFreezeAmt_CIO_N,
	   SUM(ac.wIOUFreezeAmt_CH_N) AS wIOUFreezeAmt_CH_N,
	   SUM(ac.wIOUFreezeAmt_Y_N) AS wIOUFreezeAmt_Y_N,
	   SUM(ac.wIOUFreezeAmt_F_N) AS wIOUFreezeAmt_F_N,
	   SUM(ac.wIOUFreezeAmt_CAP_OD) AS wIOUFreezeAmt_CAP_OD,
	   SUM(ac.wIOUFreezeAmt_MTH_OD) AS wIOUFreezeAmt_MTH_OD,
	   SUM(ac.wIOUFreezeAmt_MASTER_OD) AS wIOUFreezeAmt_MASTER_OD,
	   SUM(ac.wIOUFreezeAmt_CREDIT_OD) AS wIOUFreezeAmt_CREDIT_OD,
	   SUM(ac.wIOUFreezeAmt_IOU_OD) AS wIOUFreezeAmt_IOU_OD,
	   SUM(ac.wIOUFreezeAmt_CIO_OD) AS wIOUFreezeAmt_CIO_OD,
	   SUM(ac.wIOUFreezeAmt_CH_OD) AS wIOUFreezeAmt_CH_OD,
	   SUM(ac.wIOUFreezeAmt_Y_OD) AS wIOUFreezeAmt_Y_OD,
	   SUM(ac.wIOUFreezeAmt_F_OD) AS wIOUFreezeAmt_F_OD,
	   -------------------------------------------------------------------
	   -- Freeze Other
	   SUM(ac.wOtherIOUFreezeAmt_CAP) AS wOtherIOUFreezeAmt_CAP,
	   SUM(ac.wOtherIOUFreezeAmt_MTH) AS wOtherIOUFreezeAmt_MTH,
	   SUM(ac.wOtherIOUFreezeAmt_MASTER) AS wOtherIOUFreezeAmt_MASTER,
	   SUM(ac.wOtherIOUFreezeAmt_CREDIT) AS wOtherIOUFreezeAmt_CREDIT,
	   SUM(ac.wOtherIOUFreezeAmt_IOU) AS wOtherIOUFreezeAmt_IOU,
	   SUM(ac.wOtherIOUFreezeAmt_CIO) AS wOtherIOUFreezeAmt_CIO,
	   SUM(ac.wOtherIOUFreezeAmt_CH) AS wOtherIOUFreezeAmt_CH,
	   SUM(ac.wOtherIOUFreezeAmt_Y) AS wOtherIOUFreezeAmt_Y,
	   SUM(ac.wOtherIOUFreezeAmt_F) AS wOtherIOUFreezeAmt_F,
	   SUM(ac.wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CAP_N,
	   SUM(ac.wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_MTH_N,
	   SUM(ac.wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_MASTER_N,
	   SUM(ac.wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CREDIT_N,
	   SUM(ac.wOtherIOUFreezeAmt_IOU_N) AS wOtherIOUFreezeAmt_IOU_N,
	   SUM(ac.wOtherIOUFreezeAmt_CIO_N) AS wOtherIOUFreezeAmt_CIO_N,
	   SUM(ac.wOtherIOUFreezeAmt_CH_N) AS wOtherIOUFreezeAmt_CH_N,
	   SUM(ac.wOtherIOUFreezeAmt_Y_N) AS wOtherIOUFreezeAmt_Y_N,
	   SUM(ac.wOtherIOUFreezeAmt_F_N) AS wOtherIOUFreezeAmt_F_N,
	   SUM(ac.wOtherIOUFreezeAmt_CAP_OD) AS wOtherIOUFreezeAmt_CAP_OD,
	   SUM(ac.wOtherIOUFreezeAmt_MTH_OD) AS wOtherIOUFreezeAmt_MTH_OD,
	   SUM(ac.wOtherIOUFreezeAmt_MASTER_OD) AS wOtherIOUFreezeAmt_MASTER_OD,
	   SUM(ac.wOtherIOUFreezeAmt_CREDIT_OD) AS wOtherIOUFreezeAmt_CREDIT_OD,
	   SUM(ac.wOtherIOUFreezeAmt_IOU_OD) AS wOtherIOUFreezeAmt_IOU_OD,
	   SUM(ac.wOtherIOUFreezeAmt_CIO_OD) AS wOtherIOUFreezeAmt_CIO_OD,
	   SUM(ac.wOtherIOUFreezeAmt_CH_OD) AS wOtherIOUFreezeAmt_CH_OD,
	   SUM(ac.wOtherIOUFreezeAmt_Y_OD) AS wOtherIOUFreezeAmt_Y_OD,
	   SUM(ac.wOtherIOUFreezeAmt_F_OD) AS wOtherIOUFreezeAmt_F_OD,
	   -------------------------------------------------------------------
	   SUM(ac.wOutstanding_CAP) AS wOutstanding_CAP,
	   SUM(ac.wOutstanding_MTH) AS wOutstanding_MTH,
	   SUM(ac.wOutstanding_MASTER) AS wOutstanding_MASTER,
	   SUM(ac.wOutstanding_CREDIT) AS wOutstanding_CREDIT,
	   SUM(ac.wOutstanding_IOU) AS wOutstanding_IOU,
	   SUM(ac.wOutstanding_CIO) AS wOutstanding_CIO,
	   SUM(ac.wOutstanding_CH) AS wOutstanding_CH,
	   SUM(ac.wOutstanding_Y) AS wOutstanding_Y,
	   SUM(ac.wOutstanding_Y_loan) AS wOutstanding_Y_loan,
	   SUM(ac.wOutstanding_Y_Store) AS wOutstanding_Y_Store,
	   SUM(ac.wOutstanding_Y_NSettle) AS wOutstanding_Y_NSettle,
	   SUM(ac.wOutstanding_F) AS wOutstanding_F,
	   SUM(ac.wOutstanding_F_loan) AS wOutstanding_F_loan,
	   SUM(ac.wOutstanding_F_Store) AS wOutstanding_F_Store,
	   SUM(ac.wOutstanding_F_NSettle) AS wOutstanding_F_NSettle,
	   SUM(ac.wOutstanding_CAP_N) AS wOutstanding_CAP_N,
	   SUM(ac.wOutstanding_MTH_N) AS wOutstanding_MTH_N,
	   SUM(ac.wOutstanding_MASTER_N) AS wOutstanding_MASTER_N,
	   SUM(ac.wOutstanding_CREDIT_N) AS wOutstanding_CREDIT_N,
	   SUM(ac.wOutstanding_IOU_N) AS wOutstanding_IOU_N,
	   SUM(ac.wOutstanding_CIO_N) AS wOutstanding_CIO_N,
	   SUM(ac.wOutstanding_CH_N) AS wOutstanding_CH_N,
	   SUM(ac.wOutstanding_Y_N) AS wOutstanding_Y_N,
	   SUM(ac.wOutstanding_Y_N_loan) AS wOutstanding_Y_N_loan,
	   SUM(ac.wOutstanding_F_N) AS wOutstanding_F_N,
	   SUM(ac.wOutstanding_F_N_loan) AS wOutstanding_F_N_loan,
	   SUM(ac.wOutstanding_CAP_OD) AS wOutstanding_CAP_OD,
	   SUM(ac.wOutstanding_MTH_OD) AS wOutstanding_MTH_OD,
	   SUM(ac.wOutstanding_MASTER_OD) AS wOutstanding_MASTER_OD,
	   SUM(ac.wOutstanding_CREDIT_OD) AS wOutstanding_CREDIT_OD,
	   SUM(ac.wOutstanding_IOU_OD) AS wOutstanding_IOU_OD,
	   SUM(ac.wOutstanding_CIO_OD) AS wOutstanding_CIO_OD,
	   SUM(ac.wOutstanding_CH_OD) AS wOutstanding_CH_OD,
	   SUM(ac.wOutstanding_Y_OD) AS wOutstanding_Y_OD,
	   SUM(ac.wOutstanding_Y_OD_loan) AS wOutstanding_Y_OD_loan,
	   SUM(ac.wOutstanding_F_OD) AS wOutstanding_F_OD,
	   SUM(ac.wOutstanding_F_OD_loan) AS wOutstanding_F_OD_loan,
	   --------------------------------------------------------------------------------------
	   SUM(ac.wTTLOutstanding_CAP) AS wTTLOutstanding_CAP,
	   SUM(ac.wTTLOutstanding_MTH) AS wTTLOutstanding_MTH,
	   SUM(ac.wTTLOutstanding_MASTER) AS wTTLOutstanding_MASTER,
	   SUM(ac.wTTLOutstanding_CREDIT) AS wTTLOutstanding_CREDIT,
	   SUM(ac.wTTLOutstanding_IOU) AS wTTLOutstanding_IOU,
	   SUM(ac.wTTLOutstanding_CIO) AS wTTLOutstanding_CIO,
	   SUM(ac.wTTLOutstanding_CH) AS wTTLOutstanding_CH,
	   SUM(ac.wTTLOutstanding_Y) AS wTTLOutstanding_Y,
	   SUM(ac.wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan,
	   SUM(ac.wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store,
	   SUM(ac.wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle,
	   SUM(ac.wTTLOutstanding_F) AS wTTLOutstanding_F,
	   SUM(ac.wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan,
	   SUM(ac.wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store,
	   SUM(ac.wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle,
	   SUM(ac.wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N,
	   SUM(ac.wTTLOutstanding_MTH_N) AS wTTLOutstanding_MTH_N,
	   SUM(ac.wTTLOutstanding_MASTER_N) AS wTTLOutstanding_MASTER_N,
	   SUM(ac.wTTLOutstanding_CREDIT_N) AS wTTLOutstanding_CREDIT_N,
	   SUM(ac.wTTLOutstanding_IOU_N) AS wTTLOutstanding_IOU_N,
	   SUM(ac.wTTLOutstanding_CIO_N) AS wTTLOutstanding_CIO_N,
	   SUM(ac.wTTLOutstanding_CH_N) AS wTTLOutstanding_CH_N,
	   SUM(ac.wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N,
	   SUM(ac.wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan,
	   SUM(ac.wTTLOutstanding_F_N) AS wTTLOutstanding_F_N,
	   SUM(ac.wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan,
	   SUM(ac.wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD,
	   SUM(ac.wTTLOutstanding_MTH_OD) AS wTTLOutstanding_MTH_OD,
	   SUM(ac.wTTLOutstanding_MASTER_OD) AS wTTLOutstanding_MASTER_OD,
	   SUM(ac.wTTLOutstanding_CREDIT_OD) AS wTTLOutstanding_CREDIT_OD,
	   SUM(ac.wTTLOutstanding_IOU_OD) AS wTTLOutstanding_IOU_OD,
	   SUM(ac.wTTLOutstanding_CIO_OD) AS wTTLOutstanding_CIO_OD,
	   SUM(ac.wTTLOutstanding_CH_OD) AS wTTLOutstanding_CH_OD,
	   SUM(ac.wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD,
	   SUM(ac.wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan,
	   SUM(ac.wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD,
	   SUM(ac.wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan,
	   --------------------------------------------------------------------------------------
	   SUM(ac.wRealOutstanding_CAP) AS wRealOutstanding_CAP,
	   SUM(ac.wRealOutstanding_MTH) AS wRealOutstanding_MTH,
	   SUM(ac.wRealOutstanding_MASTER) AS wRealOutstanding_MASTER,
	   SUM(ac.wRealOutstanding_CREDIT) AS wRealOutstanding_CREDIT,
	   SUM(ac.wRealOutstanding_IOU) AS wRealOutstanding_IOU,
	   SUM(ac.wRealOutstanding_CIO) AS wRealOutstanding_CIO,
	   SUM(ac.wRealOutstanding_CH) AS wRealOutstanding_CH,
	   SUM(ac.wRealOutstanding_Y) AS wRealOutstanding_Y,
	   SUM(ac.wRealOutstanding_F) AS wOutstanding_F,
	   SUM(ac.wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N,
	   SUM(ac.wRealOutstanding_MTH_N) AS wRealOutstanding_MTH_N,
	   SUM(ac.wRealOutstanding_MASTER_N) AS wRealOutstanding_MASTER_N,
	   SUM(ac.wRealOutstanding_CREDIT_N) AS wRealOutstanding_CREDIT_N,
	   SUM(ac.wRealOutstanding_IOU_N) AS wRealOutstanding_IOU_N,
	   SUM(ac.wRealOutstanding_CIO_N) AS wRealOutstanding_CIO_N,
	   SUM(ac.wRealOutstanding_CH_N) AS wRealOutstanding_CH_N,
	   SUM(ac.wRealOutstanding_Y_N) AS wRealOutstanding_Y_N,
	   SUM(ac.wRealOutstanding_F_N) AS wOutstanding_F_N,
	   SUM(ac.wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD,
	   SUM(ac.wRealOutstanding_MTH_OD) AS wRealOutstanding_MTH_OD,
	   SUM(ac.wRealOutstanding_MASTER_OD) AS wRealOutstanding_MASTER_OD,
	   SUM(ac.wRealOutstanding_CREDIT_OD) AS wRealOutstanding_CREDIT_OD,
	   SUM(ac.wRealOutstanding_IOU_OD) AS wRealOutstanding_IOU_OD,
	   SUM(ac.wRealOutstanding_CIO_OD) AS wRealOutstanding_CIO_OD,
	   SUM(ac.wRealOutstanding_CH_OD) AS wRealOutstanding_CH_OD,
	   SUM(ac.wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD,
	   SUM(ac.wRealOutstanding_F_OD) AS wOutstanding_F_OD,
	   --罰息
	   ISNULL(taip.wIOUPenalty, 0) AS wIOUPenalty,
	   ISNULL(taip.wIOUPenalty_Y, 0) AS wIOUPenalty_Y,
	   ISNULL(taip.wIOUPenalty_F, 0) AS wIOUPenalty_F,
	   ISNULL(taip.wIOUPenalty, 0) AS wTTLIOUPenalty,
	   ISNULL(taip.wIOUPenalty_Y, 0) AS wTTLIOUPenalty_Y,
	   ISNULL(taip.wIOUPenalty_F, 0) AS wTTLIOUPenalty_F
    FROM cte_AgentCredit ac
    LEFT JOIN #tmpAgentIOUPenalty taip ON taip.wAgentCodeIn = ac.wAgentCodeIn
    GROUP BY ac.wAgentCodeIn,
		   ac.wAgentLevel,
		   ac.wCreditAmt,
		   ac.wCapitalAmt,
		   ac.wMthInterestAmt,
		   ac.wCreditCapitalAmt,
		   ac.wCashLoanAmt,
		   ac.wMasterCasinoCreditAmt,
		   ac.wEXPCreditAmt,
		   ac.wTTLEXPCreditAmt,
		   ac.wCreditAmtYellow,
		   ac.wCreditYellow_Type,
		   ac.wCreditAmtForeign,
		   ac.wFreezeAmt,
		   ac.wURemark,
		   taip.wIOUPenalty,
		   taip.wIOUPenalty_Y,
		   taip.wIOUPenalty_F;


    --SELECT * FROM #tmpAgentCredit_Dtl ORDER BY wAgentLevel desc

    --SELECT COUNT(*) FROM #tmpAgentLvl_ASCV2
    --SELECT COUNT(*) FROM #tmpAgentCredit_Dtl

    --Loop and Update Table
    DECLARE @sLoopCount INT = 12;

    WHILE (@sLoopCount >= 0)
    BEGIN

	   IF (SELECT COUNT(*)FROM #tmpAgentCredit_Dtl WHERE wAgentLevel = @sLoopCount OR wAgentLevel = @sLoopCount - 1) > 0
	   BEGIN

		  --SELECT N'原DATA',* FROM #tmpAgentCredit_Dtl cd 
		  --WHERE wAgentLevel = @sLoopCount
		  --AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IOU > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

		  --扣減凍M
		  --扣減過期凍M
		  UPDATE cd
		  SET
			 cd.wRealOutstanding_CAP = cd.wRealOutstanding_CAP - cd.wIOUFreezeAmt_CAP,
			 cd.wRealOutstanding_MTH = cd.wRealOutstanding_MTH - cd.wIOUFreezeAmt_MTH,
			 cd.wRealOutstanding_MASTER = cd.wRealOutstanding_MASTER - cd.wIOUFreezeAmt_MASTER,
			 cd.wRealOutstanding_CREDIT = cd.wRealOutstanding_CREDIT - cd.wIOUFreezeAmt_CREDIT,
			 cd.wRealOutstanding_IOU = cd.wRealOutstanding_IOU - cd.wIOUFreezeAmt_IOU,
			 cd.wRealOutstanding_CIO = cd.wRealOutstanding_CIO - cd.wIOUFreezeAmt_CIO,
			 cd.wRealOutstanding_F = cd.wRealOutstanding_F - cd.wIOUFreezeAmt_F,
			 cd.wRealOutstanding_Y = cd.wRealOutstanding_Y - cd.wIOUFreezeAmt_Y,
			 cd.wRealOutstanding_CH = cd.wRealOutstanding_CH - cd.wIOUFreezeAmt_CH,
			 cd.wRealOutstanding_CAP_OD = cd.wRealOutstanding_CAP_OD - cd.wIOUFreezeAmt_CAP_OD,
			 cd.wRealOutstanding_MTH_OD = cd.wRealOutstanding_MTH_OD - cd.wIOUFreezeAmt_MTH_OD,
			 cd.wRealOutstanding_MASTER_OD = cd.wRealOutstanding_MASTER_OD - cd.wIOUFreezeAmt_MASTER_OD,
			 cd.wRealOutstanding_CREDIT_OD = cd.wRealOutstanding_CREDIT_OD - cd.wIOUFreezeAmt_CREDIT_OD,
			 cd.wRealOutstanding_IOU_OD = cd.wRealOutstanding_IOU_OD - cd.wIOUFreezeAmt_IOU_OD,
			 cd.wRealOutstanding_CIO_OD = cd.wRealOutstanding_CIO_OD - cd.wIOUFreezeAmt_CIO_OD,
			 cd.wRealOutstanding_F_OD = cd.wRealOutstanding_F_OD - cd.wIOUFreezeAmt_F_OD,
			 cd.wRealOutstanding_Y_OD = cd.wRealOutstanding_Y_OD - cd.wIOUFreezeAmt_Y_OD,
			 cd.wRealOutstanding_CH_OD = cd.wRealOutstanding_CH_OD - cd.wIOUFreezeAmt_CH_OD
		  FROM #tmpAgentCredit_Dtl cd
		  WHERE cd.wAgentLevel = @sLoopCount
			   AND (	 cd.wRealOutstanding_CAP > 0
					 OR cd.wRealOutstanding_MTH > 0
					 OR cd.wRealOutstanding_MASTER > 0
					 OR cd.wRealOutstanding_CREDIT > 0
					 OR cd.wRealOutstanding_IOU > 0
					 OR cd.wRealOutstanding_CIO > 0
					 OR cd.wRealOutstanding_Y > 0
					 OR cd.wRealOutstanding_F > 0
					 OR cd.wRealOutstanding_CH > 0
					 OR cd.wRealOutstanding_CAP_OD > 0
					 OR cd.wRealOutstanding_MTH_OD > 0
					 OR cd.wRealOutstanding_MASTER_OD > 0
					 OR cd.wRealOutstanding_CREDIT_OD > 0
					 OR cd.wRealOutstanding_IOU_OD > 0
					 OR cd.wRealOutstanding_CIO_OD > 0
					 OR cd.wRealOutstanding_Y_OD > 0
					 OR cd.wRealOutstanding_F_OD > 0
					 OR cd.wRealOutstanding_CH_OD > 0
				  );

		  ------------------------------------------------------------------------------------------------------------------

		  --相同類Credit 對扣 (自己扣自己)
		  UPDATE cd
		  SET
			 --股本
			 cd.wCapitalAmt = CASE WHEN cd.wCapitalAmt >= cd.wRealOutstanding_CAP THEN cd.wCapitalAmt - cd.wRealOutstanding_CAP ELSE 0 END,
			 cd.wRealOutstanding_CAP = CASE WHEN cd.wCapitalAmt >= cd.wRealOutstanding_CAP THEN 0 ELSE cd.wRealOutstanding_CAP - cd.wCapitalAmt END,
			 --月息
			 cd.wMthInterestAmt = CASE WHEN cd.wMthInterestAmt >= cd.wRealOutstanding_MTH THEN cd.wMthInterestAmt - cd.wRealOutstanding_MTH ELSE 0 END,
			 cd.wRealOutstanding_MTH = CASE WHEN cd.wMthInterestAmt >= cd.wRealOutstanding_MTH THEN 0 ELSE cd.wRealOutstanding_MTH - cd.wMthInterestAmt END,
			 --娛樂場
			 --批額			
			 --IOU
			 --海外
			 cd.wCreditAmtForeign = CASE WHEN cd.wCreditAmtForeign >= cd.wRealOutstanding_F THEN cd.wCreditAmtForeign - cd.wRealOutstanding_F ELSE 0 END,
			 cd.wRealOutstanding_F = CASE WHEN cd.wCreditAmtForeign >= cd.wRealOutstanding_F THEN 0 ELSE cd.wRealOutstanding_F - cd.wCreditAmtForeign END,
			 --營運
			 cd.wCreditAmtYellow = CASE WHEN cd.wCreditAmtYellow >= cd.wRealOutstanding_Y THEN cd.wCreditAmtYellow - cd.wRealOutstanding_Y ELSE 0 END,
			 cd.wRealOutstanding_Y = CASE WHEN cd.wCreditAmtYellow >= cd.wRealOutstanding_Y THEN 0 ELSE cd.wRealOutstanding_Y - cd.wCreditAmtYellow END
		  FROM #tmpAgentCredit_Dtl cd
		  WHERE cd.wAgentLevel = @sLoopCount
			   AND (	 cd.wRealOutstanding_CAP > 0
					 OR cd.wRealOutstanding_MTH > 0
					 OR cd.wRealOutstanding_Y > 0
					 OR cd.wRealOutstanding_F > 0
				  );

		  --SELECT N'對扣相同CREDIT 類後',* FROM #tmpAgentCredit_Dtl cd 
		  --WHERE wAgentLevel = @sLoopCount
		  --AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IOU > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

		  ------------------------------------------------------------------------------------------------------------------
		  --不同類扣數 次序為 股本>批額>月息>IOU
		  DECLARE @tmpAmt NUMERIC(18, 4) = 0;

		  -- 股本
		  UPDATE
			 cd
		  SET
			 @tmpAmt = CASE
						 WHEN cd.wCapitalAmt >= (cd.wRealOutstanding_CAP + cd.wRealOutstanding_MTH + cd.wRealOutstanding_MASTER + cd.wRealOutstanding_CREDIT + cd.wRealOutstanding_IOU
											+ cd.wRealOutstanding_CIO + cd.wRealOutstanding_F + CASE WHEN cd.wCreditYellow_Type = 2 THEN 0 ELSE cd.wRealOutstanding_Y END
										    ) THEN
							cd.wCapitalAmt
							- (cd.wRealOutstanding_CAP + cd.wRealOutstanding_MTH + cd.wRealOutstanding_MASTER + cd.wRealOutstanding_CREDIT + cd.wRealOutstanding_IOU + cd.wRealOutstanding_CIO
							   + cd.wRealOutstanding_F + CASE WHEN cd.wCreditYellow_Type = 2 THEN 0 ELSE cd.wRealOutstanding_Y END
							  )
						 ELSE 0
					 END,
			 cd.wCapitalAmt = @tmpAmt,
			 --股本
			 cd.wRealOutstanding_CAP = CASE WHEN cd.wCapitalAmt >= cd.wRealOutstanding_CAP THEN 0 ELSE cd.wRealOutstanding_CAP - cd.wCapitalAmt END,
			 --月息
			 cd.wRealOutstanding_MTH = CASE
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP >= cd.wRealOutstanding_MTH THEN 0
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP < 0 THEN cd.wRealOutstanding_MTH
									  ELSE cd.wRealOutstanding_MTH - (cd.wCapitalAmt - cd.wRealOutstanding_CAP)
								  END,
			 --娛樂場
			 cd.wRealOutstanding_MASTER = CASE
										WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH >= cd.wRealOutstanding_MASTER THEN 0
										WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH < 0 THEN cd.wRealOutstanding_MASTER
										ELSE cd.wRealOutstanding_MASTER - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH)
									END,
			 --批額			
			 cd.wRealOutstanding_CREDIT = CASE
										WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER >= cd.wRealOutstanding_CREDIT THEN 0
										WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER < 0 THEN cd.wRealOutstanding_CREDIT
										ELSE cd.wRealOutstanding_CREDIT - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER)
									END,
			 --IOU
			 cd.wRealOutstanding_IOU = CASE
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT >= cd.wRealOutstanding_IOU THEN
										 0
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT < 0 THEN
										 cd.wRealOutstanding_IOU
									  ELSE
										 cd.wRealOutstanding_IOU
										 - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT)
								  END,
			 --CIOU
			 cd.wRealOutstanding_CIO = CASE
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU >= cd.wRealOutstanding_CIO THEN 0
									  WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU < 0 THEN cd.wRealOutstanding_CIO
									  ELSE
										 cd.wRealOutstanding_CIO
										 - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										    - cd.wRealOutstanding_IOU
										   )
								  END,
			 --海外
			 cd.wRealOutstanding_F = CASE
									WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO >= cd.wRealOutstanding_F THEN 0
									WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO < 0 THEN cd.wRealOutstanding_F
									ELSE
									    cd.wRealOutstanding_F
									    - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO
										 )
								END,
			 --營運
			 cd.wRealOutstanding_Y = CASE
									WHEN cd.wCreditYellow_Type = 2 THEN cd.wRealOutstanding_Y
									WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F >= cd.wRealOutstanding_Y THEN 0
									WHEN cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F < 0 THEN cd.wRealOutstanding_Y
									ELSE
									    cd.wRealOutstanding_Y
									    - (cd.wCapitalAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F
										 )
								END
		  FROM #tmpAgentCredit_Dtl cd
		  WHERE cd.wAgentLevel = @sLoopCount
			   AND (	 cd.wRealOutstanding_CAP > 0
					 OR cd.wRealOutstanding_MTH > 0
					 OR cd.wRealOutstanding_MASTER > 0
					 OR cd.wRealOutstanding_CREDIT > 0
					 OR cd.wRealOutstanding_IOU > 0
					 OR cd.wRealOutstanding_CIO > 0
					 OR cd.wRealOutstanding_F > 0
					 OR cd.wRealOutstanding_Y > 0
				  )
			   AND cd.wCapitalAmt > 0;

		  SET @tmpAmt = 0;


		  ------------------------------------------------------------------------------------------------------------------
		  -- 月息
		  UPDATE
			 cd
		  SET
			 @tmpAmt = CASE
						 WHEN cd.wMthInterestAmt >= (cd.wRealOutstanding_CAP + cd.wRealOutstanding_MTH + cd.wRealOutstanding_MASTER + cd.wRealOutstanding_CREDIT + cd.wRealOutstanding_IOU
											    + cd.wRealOutstanding_CIO + cd.wRealOutstanding_F + CASE WHEN cd.wCreditYellow_Type = 2 THEN 0 ELSE cd.wRealOutstanding_Y END
											   ) THEN
							cd.wMthInterestAmt
							- (cd.wRealOutstanding_CAP + cd.wRealOutstanding_MTH + cd.wRealOutstanding_MASTER + cd.wRealOutstanding_CREDIT + cd.wRealOutstanding_IOU + cd.wRealOutstanding_CIO
							   + cd.wRealOutstanding_F + CASE WHEN cd.wCreditYellow_Type = 2 THEN 0 ELSE cd.wRealOutstanding_Y END
							  )
						 ELSE 0
					 END,
			 cd.wMthInterestAmt = @tmpAmt,
			 --股本
			 cd.wRealOutstanding_CAP = CASE WHEN cd.wMthInterestAmt >= cd.wRealOutstanding_CAP THEN 0 ELSE cd.wRealOutstanding_CAP - cd.wMthInterestAmt END,
			 --月息
			 cd.wRealOutstanding_MTH = CASE
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP >= cd.wRealOutstanding_MTH THEN 0
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP < 0 THEN cd.wRealOutstanding_MTH
									  ELSE cd.wRealOutstanding_MTH - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP)
								  END,
			 --娛樂場
			 cd.wRealOutstanding_MASTER = CASE
										WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH >= cd.wRealOutstanding_MASTER THEN 0
										WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH < 0 THEN cd.wRealOutstanding_MASTER
										ELSE cd.wRealOutstanding_MASTER - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH)
									END,
			 --批額			
			 cd.wRealOutstanding_CREDIT = CASE
										WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER >= cd.wRealOutstanding_CREDIT THEN 0
										WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER < 0 THEN cd.wRealOutstanding_CREDIT
										ELSE cd.wRealOutstanding_CREDIT - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER)
									END,
			 --IOU
			 cd.wRealOutstanding_IOU = CASE
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT >= cd.wRealOutstanding_IOU THEN
										 0
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT < 0 THEN
										 cd.wRealOutstanding_IOU
									  ELSE
										 cd.wRealOutstanding_IOU
										 - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT)
								  END,
			 --CIOU
			 cd.wRealOutstanding_CIO = CASE
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU >= cd.wRealOutstanding_CIO THEN 0
									  WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU < 0 THEN cd.wRealOutstanding_CIO
									  ELSE
										 cd.wRealOutstanding_CIO
										 - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										    - cd.wRealOutstanding_IOU
										   )
								  END,
			 --海外
			 cd.wRealOutstanding_F = CASE
									WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO >= cd.wRealOutstanding_F THEN 0
									WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO < 0 THEN cd.wRealOutstanding_F
									ELSE
									    cd.wRealOutstanding_F
									    - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO
										 )
								END,
			 --營運
			 cd.wRealOutstanding_Y = CASE
									WHEN cd.wCreditYellow_Type = 2 THEN cd.wRealOutstanding_Y
									WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F >= cd.wRealOutstanding_Y THEN 0
									WHEN cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										- cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F < 0 THEN cd.wRealOutstanding_Y
									ELSE
									    cd.wRealOutstanding_Y
									    - (cd.wMthInterestAmt - cd.wRealOutstanding_CAP - cd.wRealOutstanding_MTH - cd.wRealOutstanding_MASTER - cd.wRealOutstanding_CREDIT
										  - cd.wRealOutstanding_IOU - cd.wRealOutstanding_CIO - cd.wRealOutstanding_F
										 )
								END
		  FROM #tmpAgentCredit_Dtl cd
		  WHERE cd.wAgentLevel = @sLoopCount
			   AND (	 cd.wRealOutstanding_CAP > 0
					 OR cd.wRealOutstanding_MTH > 0
					 OR cd.wRealOutstanding_MASTER > 0
					 OR cd.wRealOutstanding_CREDIT > 0
					 OR cd.wRealOutstanding_IOU > 0
					 OR cd.wRealOutstanding_CIO > 0
					 OR cd.wRealOutstanding_F > 0
					 OR cd.wRealOutstanding_Y > 0
				  )
			   AND cd.wMthInterestAmt > 0;

		  SET @tmpAmt = 0;

		  ------------------------------------------------------------------------------------------------------------------

		  --SELECT N'對扣不同類後',* FROM #tmpAgentCredit_Dtl cd 
		  --WHERE wAgentLevel = @sLoopCount
		  --AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IOU > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)


		  --UPDATE 未過期/過期數
		  UPDATE cd
		  SET

			 --cd.wRealOutstanding_CAP_N = CASE WHEN cd.wRealOutstanding_CAP >= cd.wRealOutstanding_CAP_N THEN cd.wRealOutstanding_CAP_N ELSE cd.wRealOutstanding_CAP END 
			 --,cd.wRealOutstanding_IOU_N = CASE WHEN cd.wRealOutstanding_IOU >= cd.wRealOutstanding_IOU_N THEN cd.wRealOutstanding_IOU_N ELSE cd.wRealOutstanding_IOU END
			 --,cd.wRealOutstanding_CH_N = CASE WHEN cd.wRealOutstanding_CH >= cd.wRealOutstanding_CH_N THEN cd.wRealOutstanding_CH_N ELSE cd.wRealOutstanding_CH END
			 --,cd.wRealOutstanding_Y_N = CASE WHEN cd.wRealOutstanding_Y >= cd.wRealOutstanding_Y_N THEN cd.wRealOutstanding_Y_N ELSE cd.wRealOutstanding_Y END
			 --,cd.wRealOutstanding_F_N = CASE WHEN cd.wRealOutstanding_F >= cd.wRealOutstanding_F_N THEN cd.wRealOutstanding_F_N ELSE cd.wRealOutstanding_F END

			 --,cd.wRealOutstanding_CAP_OD = CASE WHEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N > 0 THEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N ELSE 0 END
			 --,cd.wRealOutstanding_IOU_OD = CASE WHEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_N > 0 THEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_N ELSE 0 END
			 --,cd.wRealOutstanding_CH_OD = CASE WHEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N > 0 THEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N ELSE 0 END
			 --,cd.wRealOutstanding_Y_OD = CASE WHEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N > 0 THEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N ELSE 0 END
			 --,cd.wRealOutstanding_F_OD = CASE WHEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N > 0 THEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N ELSE 0 END

			 cd.wRealOutstanding_CAP_OD = CASE WHEN cd.wRealOutstanding_CAP >= cd.wRealOutstanding_CAP_OD THEN cd.wRealOutstanding_CAP_OD ELSE cd.wRealOutstanding_CAP END,
			 cd.wRealOutstanding_MTH_OD = CASE WHEN cd.wRealOutstanding_MTH >= cd.wRealOutstanding_MTH_OD THEN cd.wRealOutstanding_MTH_OD ELSE cd.wRealOutstanding_MTH END,
			 cd.wRealOutstanding_MASTER_OD = CASE WHEN cd.wRealOutstanding_MASTER >= cd.wRealOutstanding_MASTER_OD THEN cd.wRealOutstanding_MASTER_OD ELSE cd.wRealOutstanding_MASTER END,
			 cd.wRealOutstanding_CREDIT_OD = CASE WHEN cd.wRealOutstanding_CREDIT >= cd.wRealOutstanding_CREDIT_OD THEN cd.wRealOutstanding_CREDIT_OD ELSE cd.wRealOutstanding_CREDIT END,
			 cd.wRealOutstanding_IOU_OD = CASE WHEN cd.wRealOutstanding_IOU >= cd.wRealOutstanding_IOU_OD THEN cd.wRealOutstanding_IOU_OD ELSE cd.wRealOutstanding_IOU END,
			 cd.wRealOutstanding_CIO_OD = CASE WHEN cd.wRealOutstanding_CIO >= cd.wRealOutstanding_CIO_OD THEN cd.wRealOutstanding_CIO_OD ELSE cd.wRealOutstanding_CIO END,
			 cd.wRealOutstanding_CH_OD = CASE WHEN cd.wRealOutstanding_CH >= cd.wRealOutstanding_CH_OD THEN cd.wRealOutstanding_CH_OD ELSE cd.wRealOutstanding_CH END,
			 cd.wRealOutstanding_Y_OD = CASE WHEN cd.wRealOutstanding_Y >= cd.wRealOutstanding_Y_OD THEN cd.wRealOutstanding_Y_OD ELSE cd.wRealOutstanding_Y END,
			 cd.wRealOutstanding_F_OD = CASE WHEN cd.wRealOutstanding_F >= cd.wRealOutstanding_F_OD THEN cd.wRealOutstanding_F_OD ELSE cd.wRealOutstanding_F END,
			 cd.wRealOutstanding_CAP_N = CASE WHEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_OD > 0 THEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_OD ELSE 0 END,
			 cd.wRealOutstanding_MTH_N = CASE WHEN cd.wRealOutstanding_MTH - cd.wRealOutstanding_MTH_OD > 0 THEN cd.wRealOutstanding_MTH - cd.wRealOutstanding_MTH_OD ELSE 0 END,
			 cd.wRealOutstanding_MASTER_N = CASE WHEN cd.wRealOutstanding_MASTER - cd.wRealOutstanding_MASTER_OD > 0 THEN cd.wRealOutstanding_MASTER - cd.wRealOutstanding_MASTER_OD ELSE 0 END,
			 cd.wRealOutstanding_CREDIT_N = CASE WHEN cd.wRealOutstanding_CREDIT - cd.wRealOutstanding_CREDIT_OD > 0 THEN cd.wRealOutstanding_CREDIT - cd.wRealOutstanding_CREDIT_OD ELSE 0 END,
			 cd.wRealOutstanding_IOU_N = CASE WHEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_OD > 0 THEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_OD ELSE 0 END,
			 cd.wRealOutstanding_CIO_N = CASE WHEN cd.wRealOutstanding_CIO - cd.wRealOutstanding_CIO_OD > 0 THEN cd.wRealOutstanding_CIO - cd.wRealOutstanding_CIO_OD ELSE 0 END,
			 cd.wRealOutstanding_CH_N = CASE WHEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_OD > 0 THEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_OD ELSE 0 END,
			 cd.wRealOutstanding_Y_N = CASE WHEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_OD > 0 THEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_OD ELSE 0 END,
			 cd.wRealOutstanding_F_N = CASE WHEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_OD > 0 THEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_OD ELSE 0 END
		  FROM #tmpAgentCredit_Dtl cd
		  WHERE cd.wAgentLevel = @sLoopCount


		  ------------------------------------------------------------------------------------------------------------------
		  -- JOIN to up lv agent

		  ;
		  WITH cte_downAgent AS
		  (
			 SELECT
				lv.wUpLvlAgentCodeIn,
				cd.*
			 FROM #tmpAgentCredit_Dtl cd
			 INNER JOIN #tmpAgentLvl_ASCV2 lv ON cd.wAgentCodeIn = lv.wAgentCodeIn
			 WHERE cd.wAgentLevel = @sLoopCount
				  AND (	cd.wRealOutstanding_CAP > 0
						OR cd.wRealOutstanding_MTH > 0
						OR cd.wRealOutstanding_MASTER > 0
						OR cd.wRealOutstanding_CREDIT > 0
						OR cd.wRealOutstanding_IOU > 0
						OR cd.wRealOutstanding_CIO > 0
						OR cd.wRealOutstanding_Y > 0
						OR cd.wRealOutstanding_F > 0
						OR cd.wTTLOutstanding_CAP > 0
						OR cd.wTTLOutstanding_MTH > 0
						OR cd.wTTLOutstanding_MASTER > 0
						OR cd.wTTLOutstanding_CREDIT > 0
						OR cd.wTTLOutstanding_IOU > 0
						OR cd.wTTLOutstanding_CIO > 0
						OR cd.wTTLOutstanding_Y > 0
						OR cd.wTTLOutstanding_F > 0
						OR cd.wTTLFreezeAmt > 0
						OR cd.wTTLIOUFreezeAmt > 0
						OR cd.wTTLIOUFreezeAmt_OD > 0
						OR cd.wTTLIOUPenalty > 0
						OR cd.wTTLIOUPenalty_Y > 0
						OR cd.wTTLIOUPenalty_F > 0
					 )
				  AND (	lv.wIsDirectCreditAcc = 'N'
						OR @sTopAgentLevel = 1
					 )
		  ),
			  cte_downAgent_Sum AS
		  (
			 SELECT
				cte_downAgent.wUpLvlAgentCodeIn,
				SUM(cte_downAgent.wTTLFreezeAmt) AS wTTLFreezeAmt,
				SUM(cte_downAgent.wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt,
				SUM(cte_downAgent.wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD,
				------------------------------------------------------------
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CAP) AS wOtherIOUFreezeAmt_CAP,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MTH) AS wOtherIOUFreezeAmt_MTH,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MASTER) AS wOtherIOUFreezeAmt_MASTER,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CREDIT) AS wOtherIOUFreezeAmt_CREDIT,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_IOU) AS wOtherIOUFreezeAmt_IOU,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CIO) AS wOtherIOUFreezeAmt_CIO,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CH) AS wOtherIOUFreezeAmt_CH,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_Y) AS wOtherIOUFreezeAmt_Y,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_F) AS wOtherIOUFreezeAmt_F,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CAP_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MTH_N) AS wOtherIOUFreezeAmt_MTH_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MASTER_N) AS wOtherIOUFreezeAmt_MASTER_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CREDIT_N) AS wOtherIOUFreezeAmt_CREDIT_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_IOU_N) AS wOtherIOUFreezeAmt_IOU_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CIO_N) AS wOtherIOUFreezeAmt_CIO_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CH_N) AS wOtherIOUFreezeAmt_CH_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_Y_N) AS wOtherIOUFreezeAmt_Y_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_F_N) AS wOtherIOUFreezeAmt_F_N,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CAP_OD) AS wOtherIOUFreezeAmt_CAP_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MTH_OD) AS wOtherIOUFreezeAmt_MTH_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_MASTER_OD) AS wOtherIOUFreezeAmt_MASTER_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CREDIT_OD) AS wOtherIOUFreezeAmt_CREDIT_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_IOU_OD) AS wOtherIOUFreezeAmt_IOU_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CIO_OD) AS wOtherIOUFreezeAmt_CIO_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_CH_OD) AS wOtherIOUFreezeAmt_CH_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_Y_OD) AS wOtherIOUFreezeAmt_Y_OD,
				SUM(cte_downAgent.wOtherIOUFreezeAmt_F_OD) AS wOtherIOUFreezeAmt_F_OD,
				------------------------------------------------------------
				SUM(cte_downAgent.wTTLOutstanding_CAP) AS wTTLOutstanding_CAP,
				SUM(cte_downAgent.wTTLOutstanding_MTH) AS wTTLOutstanding_MTH,
				SUM(cte_downAgent.wTTLOutstanding_MASTER) AS wTTLOutstanding_MASTER,
				SUM(cte_downAgent.wTTLOutstanding_CREDIT) AS wTTLOutstanding_CREDIT,
				SUM(cte_downAgent.wTTLOutstanding_IOU) AS wTTLOutstanding_IOU,
				SUM(cte_downAgent.wTTLOutstanding_CIO) AS wTTLOutstanding_CIO,
				SUM(cte_downAgent.wTTLOutstanding_Y) AS wTTLOutstanding_Y,
				SUM(cte_downAgent.wTTLOutstanding_F) AS wTTLOutstanding_F,
				SUM(cte_downAgent.wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N,
				SUM(cte_downAgent.wTTLOutstanding_MTH_N) AS wTTLOutstanding_MTH_N,
				SUM(cte_downAgent.wTTLOutstanding_MASTER_N) AS wTTLOutstanding_MASTER_N,
				SUM(cte_downAgent.wTTLOutstanding_CREDIT_N) AS wTTLOutstanding_CREDIT_N,
				SUM(cte_downAgent.wTTLOutstanding_IOU_N) AS wTTLOutstanding_IOU_N,
				SUM(cte_downAgent.wTTLOutstanding_CIO_N) AS wTTLOutstanding_CIO_N,
				SUM(cte_downAgent.wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N,
				SUM(cte_downAgent.wTTLOutstanding_F_N) AS wTTLOutstanding_F_N,
				SUM(cte_downAgent.wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD,
				SUM(cte_downAgent.wTTLOutstanding_MTH_OD) AS wTTLOutstanding_MTH_OD,
				SUM(cte_downAgent.wTTLOutstanding_MASTER_OD) AS wTTLOutstanding_MASTER_OD,
				SUM(cte_downAgent.wTTLOutstanding_CREDIT_OD) AS wTTLOutstanding_CREDIT_OD,
				SUM(cte_downAgent.wTTLOutstanding_IOU_OD) AS wTTLOutstanding_IOU_OD,
				SUM(cte_downAgent.wTTLOutstanding_CIO_OD) AS wTTLOutstanding_CIO_OD,
				SUM(cte_downAgent.wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD,
				SUM(cte_downAgent.wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD,
				SUM(cte_downAgent.wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan,
				SUM(cte_downAgent.wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan,
				SUM(cte_downAgent.wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan,
				SUM(cte_downAgent.wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store,
				SUM(cte_downAgent.wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle,
				SUM(cte_downAgent.wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan,
				SUM(cte_downAgent.wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan,
				SUM(cte_downAgent.wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan,
				SUM(cte_downAgent.wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store,
				SUM(cte_downAgent.wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle,
				------------------------------------------------------------
				SUM(cte_downAgent.wRealOutstanding_CAP) AS wRealOutstanding_CAP,
				SUM(cte_downAgent.wRealOutstanding_MTH) AS wRealOutstanding_MTH,
				SUM(cte_downAgent.wRealOutstanding_MASTER) AS wRealOutstanding_MASTER,
				SUM(cte_downAgent.wRealOutstanding_CREDIT) AS wRealOutstanding_CREDIT,
				SUM(cte_downAgent.wRealOutstanding_IOU) AS wRealOutstanding_IOU,
				SUM(cte_downAgent.wRealOutstanding_CIO) AS wRealOutstanding_CIO,
				SUM(cte_downAgent.wRealOutstanding_Y) AS wRealOutstanding_Y,
				SUM(cte_downAgent.wRealOutstanding_F) AS wRealOutstanding_F,
				SUM(cte_downAgent.wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N,
				SUM(cte_downAgent.wRealOutstanding_MTH_N) AS wRealOutstanding_MTH_N,
				SUM(cte_downAgent.wRealOutstanding_MASTER_N) AS wRealOutstanding_MASTER_N,
				SUM(cte_downAgent.wRealOutstanding_CREDIT_N) AS wRealOutstanding_CREDIT_N,
				SUM(cte_downAgent.wRealOutstanding_IOU_N) AS wRealOutstanding_IOU_N,
				SUM(cte_downAgent.wRealOutstanding_CIO_N) AS wRealOutstanding_CIO_N,
				SUM(cte_downAgent.wRealOutstanding_Y_N) AS wRealOutstanding_Y_N,
				SUM(cte_downAgent.wRealOutstanding_F_N) AS wRealOutstanding_F_N,
				SUM(cte_downAgent.wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD,
				SUM(cte_downAgent.wRealOutstanding_MTH_OD) AS wRealOutstanding_MTH_OD,
				SUM(cte_downAgent.wRealOutstanding_MASTER_OD) AS wRealOutstanding_MASTER_OD,
				SUM(cte_downAgent.wRealOutstanding_CREDIT_OD) AS wRealOutstanding_CREDIT_OD,
				SUM(cte_downAgent.wRealOutstanding_IOU_OD) AS wRealOutstanding_IOU_OD,
				SUM(cte_downAgent.wRealOutstanding_CIO_OD) AS wRealOutstanding_CIO_OD,
				SUM(cte_downAgent.wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD,
				SUM(cte_downAgent.wRealOutstanding_F_OD) AS wRealOutstanding_F_OD,
				SUM(cte_downAgent.wTTLIOUPenalty) AS wTTLIOUPenalty,
				SUM(cte_downAgent.wTTLIOUPenalty_Y) AS wTTLIOUPenalty_Y,
				SUM(cte_downAgent.wTTLIOUPenalty_F) AS wTTLIOUPenalty_F
			 FROM cte_downAgent
			 GROUP BY cte_downAgent.wUpLvlAgentCodeIn
		  )
		  UPDATE cd
		  SET
			 cd.wTTLFreezeAmt = cd.wTTLFreezeAmt + da.wTTLFreezeAmt,
			 cd.wTTLIOUFreezeAmt = cd.wTTLIOUFreezeAmt + da.wTTLIOUFreezeAmt,
			 cd.wTTLIOUFreezeAmt_OD = cd.wTTLIOUFreezeAmt_OD + da.wTTLIOUFreezeAmt_OD,
			 cd.wOtherIOUFreezeAmt_CAP = cd.wOtherIOUFreezeAmt_CAP + da.wOtherIOUFreezeAmt_CAP,
			 cd.wOtherIOUFreezeAmt_MTH = cd.wOtherIOUFreezeAmt_MTH + da.wOtherIOUFreezeAmt_MTH,
			 cd.wOtherIOUFreezeAmt_MASTER = cd.wOtherIOUFreezeAmt_MASTER + da.wOtherIOUFreezeAmt_MASTER,
			 cd.wOtherIOUFreezeAmt_CREDIT = cd.wOtherIOUFreezeAmt_CREDIT + da.wOtherIOUFreezeAmt_CREDIT,
			 cd.wOtherIOUFreezeAmt_IOU = cd.wOtherIOUFreezeAmt_IOU + da.wOtherIOUFreezeAmt_IOU,
			 cd.wOtherIOUFreezeAmt_CIO = cd.wOtherIOUFreezeAmt_CIO + da.wOtherIOUFreezeAmt_CIO,
			 cd.wOtherIOUFreezeAmt_CH = cd.wOtherIOUFreezeAmt_CH + da.wOtherIOUFreezeAmt_CH,
			 cd.wOtherIOUFreezeAmt_Y = cd.wOtherIOUFreezeAmt_Y + da.wOtherIOUFreezeAmt_Y,
			 cd.wOtherIOUFreezeAmt_F = cd.wOtherIOUFreezeAmt_F + da.wOtherIOUFreezeAmt_F,
			 cd.wOtherIOUFreezeAmt_CAP_N = cd.wOtherIOUFreezeAmt_CAP_N + da.wOtherIOUFreezeAmt_CAP_N,
			 cd.wOtherIOUFreezeAmt_MTH_N = cd.wOtherIOUFreezeAmt_MTH_N + da.wOtherIOUFreezeAmt_MTH_N,
			 cd.wOtherIOUFreezeAmt_MASTER_N = cd.wOtherIOUFreezeAmt_MASTER_N + da.wOtherIOUFreezeAmt_MASTER_N,
			 cd.wOtherIOUFreezeAmt_CREDIT_N = cd.wOtherIOUFreezeAmt_CREDIT_N + da.wOtherIOUFreezeAmt_CREDIT_N,
			 cd.wOtherIOUFreezeAmt_IOU_N = cd.wOtherIOUFreezeAmt_IOU_N + da.wOtherIOUFreezeAmt_IOU_N,
			 cd.wOtherIOUFreezeAmt_CIO_N = cd.wOtherIOUFreezeAmt_CIO_N + da.wOtherIOUFreezeAmt_CIO_N,
			 cd.wOtherIOUFreezeAmt_CH_N = cd.wOtherIOUFreezeAmt_CH_N + da.wOtherIOUFreezeAmt_CH_N,
			 cd.wOtherIOUFreezeAmt_Y_N = cd.wOtherIOUFreezeAmt_Y_N + da.wOtherIOUFreezeAmt_Y_N,
			 cd.wOtherIOUFreezeAmt_F_N = cd.wOtherIOUFreezeAmt_F_N + da.wOtherIOUFreezeAmt_F_N,
			 cd.wOtherIOUFreezeAmt_CAP_OD = cd.wOtherIOUFreezeAmt_CAP_OD + da.wOtherIOUFreezeAmt_CAP_OD,
			 cd.wOtherIOUFreezeAmt_MTH_OD = cd.wOtherIOUFreezeAmt_MTH_OD + da.wOtherIOUFreezeAmt_MTH_OD,
			 cd.wOtherIOUFreezeAmt_MASTER_OD = cd.wOtherIOUFreezeAmt_MASTER_OD + da.wOtherIOUFreezeAmt_MASTER_OD,
			 cd.wOtherIOUFreezeAmt_CREDIT_OD = cd.wOtherIOUFreezeAmt_CREDIT_OD + da.wOtherIOUFreezeAmt_CREDIT_OD,
			 cd.wOtherIOUFreezeAmt_IOU_OD = cd.wOtherIOUFreezeAmt_IOU_OD + da.wOtherIOUFreezeAmt_IOU_OD,
			 cd.wOtherIOUFreezeAmt_CIO_OD = cd.wOtherIOUFreezeAmt_CIO_OD + da.wOtherIOUFreezeAmt_CIO_OD,
			 cd.wOtherIOUFreezeAmt_CH_OD = cd.wOtherIOUFreezeAmt_CH_OD + da.wOtherIOUFreezeAmt_CH_OD,
			 cd.wOtherIOUFreezeAmt_Y_OD = cd.wOtherIOUFreezeAmt_Y_OD + da.wOtherIOUFreezeAmt_Y_OD,
			 cd.wOtherIOUFreezeAmt_F_OD = cd.wOtherIOUFreezeAmt_F_OD + da.wOtherIOUFreezeAmt_F_OD,
			 ------------------------------------------------------------
			 cd.wTTLOutstanding_CAP = cd.wTTLOutstanding_CAP + da.wTTLOutstanding_CAP,
			 cd.wTTLOutstanding_MTH = cd.wTTLOutstanding_MTH + da.wTTLOutstanding_MTH,
			 cd.wTTLOutstanding_MASTER = cd.wTTLOutstanding_MASTER + da.wTTLOutstanding_MASTER,
			 cd.wTTLOutstanding_CREDIT = cd.wTTLOutstanding_CREDIT + da.wTTLOutstanding_CREDIT,
			 cd.wTTLOutstanding_IOU = cd.wTTLOutstanding_IOU + da.wTTLOutstanding_IOU,
			 cd.wTTLOutstanding_CIO = cd.wTTLOutstanding_CIO + da.wTTLOutstanding_CIO,
			 cd.wTTLOutstanding_Y = cd.wTTLOutstanding_Y + da.wTTLOutstanding_Y,
			 cd.wTTLOutstanding_F = cd.wTTLOutstanding_F + da.wTTLOutstanding_F,
			 cd.wTTLOutstanding_CAP_N = cd.wTTLOutstanding_CAP_N + da.wTTLOutstanding_CAP_N,
			 cd.wTTLOutstanding_MTH_N = cd.wTTLOutstanding_MTH_N + da.wTTLOutstanding_MTH_N,
			 cd.wTTLOutstanding_MASTER_N = cd.wTTLOutstanding_MASTER_N + da.wTTLOutstanding_MASTER_N,
			 cd.wTTLOutstanding_CREDIT_N = cd.wTTLOutstanding_CREDIT_N + da.wTTLOutstanding_CREDIT_N,
			 cd.wTTLOutstanding_IOU_N = cd.wTTLOutstanding_IOU_N + da.wTTLOutstanding_IOU_N,
			 cd.wTTLOutstanding_CIO_N = cd.wTTLOutstanding_CIO_N + da.wTTLOutstanding_CIO_N,
			 cd.wTTLOutstanding_Y_N = cd.wTTLOutstanding_Y_N + da.wTTLOutstanding_Y_N,
			 cd.wTTLOutstanding_F_N = cd.wTTLOutstanding_F_N + da.wTTLOutstanding_F_N,
			 cd.wTTLOutstanding_CAP_OD = cd.wTTLOutstanding_CAP_OD + da.wTTLOutstanding_CAP_OD,
			 cd.wTTLOutstanding_MTH_OD = cd.wTTLOutstanding_MTH_OD + da.wTTLOutstanding_MTH_OD,
			 cd.wTTLOutstanding_MASTER_OD = cd.wTTLOutstanding_MASTER_OD + da.wTTLOutstanding_MASTER_OD,
			 cd.wTTLOutstanding_CREDIT_OD = cd.wTTLOutstanding_CREDIT_OD + da.wTTLOutstanding_CREDIT_OD,
			 cd.wTTLOutstanding_IOU_OD = cd.wTTLOutstanding_IOU_OD + da.wTTLOutstanding_IOU_OD,
			 cd.wTTLOutstanding_CIO_OD = cd.wTTLOutstanding_CIO_OD + da.wTTLOutstanding_CIO_OD,
			 cd.wTTLOutstanding_Y_OD = cd.wTTLOutstanding_Y_OD + da.wTTLOutstanding_Y_OD,
			 cd.wTTLOutstanding_F_OD = cd.wTTLOutstanding_F_OD + da.wTTLOutstanding_F_OD,
			 cd.wTTLOutstanding_Y_loan = cd.wTTLOutstanding_Y_loan + da.wTTLOutstanding_Y_loan,
			 cd.wTTLOutstanding_Y_N_loan = cd.wTTLOutstanding_Y_N_loan + da.wTTLOutstanding_Y_N_loan,
			 cd.wTTLOutstanding_Y_OD_loan = cd.wTTLOutstanding_Y_OD_loan + da.wTTLOutstanding_Y_OD_loan,
			 cd.wTTLOutstanding_Y_Store = cd.wTTLOutstanding_Y_Store + da.wTTLOutstanding_Y_Store,
			 cd.wTTLOutstanding_Y_NSettle = cd.wTTLOutstanding_Y_NSettle + da.wTTLOutstanding_Y_NSettle,
			 cd.wTTLOutstanding_F_loan = cd.wTTLOutstanding_F_loan + da.wTTLOutstanding_F_loan,
			 cd.wTTLOutstanding_F_N_loan = cd.wTTLOutstanding_F_N_loan + da.wTTLOutstanding_F_N_loan,
			 cd.wTTLOutstanding_F_OD_loan = cd.wTTLOutstanding_F_OD_loan + da.wTTLOutstanding_F_OD_loan,
			 cd.wTTLOutstanding_F_Store = cd.wTTLOutstanding_F_Store + da.wTTLOutstanding_F_Store,
			 cd.wTTLOutstanding_F_NSettle = cd.wTTLOutstanding_F_NSettle + da.wTTLOutstanding_F_NSettle,
			 cd.wRealOutstanding_CAP = cd.wRealOutstanding_CAP + da.wRealOutstanding_CAP,
			 cd.wRealOutstanding_MTH = cd.wRealOutstanding_MTH + da.wRealOutstanding_MTH,
			 cd.wRealOutstanding_MASTER = cd.wRealOutstanding_MASTER + da.wRealOutstanding_MASTER,
			 cd.wRealOutstanding_CREDIT = cd.wRealOutstanding_CREDIT + da.wRealOutstanding_CREDIT,
			 cd.wRealOutstanding_IOU = cd.wRealOutstanding_IOU + da.wRealOutstanding_IOU,
			 cd.wRealOutstanding_CIO = cd.wRealOutstanding_CIO + da.wRealOutstanding_CIO,
			 cd.wRealOutstanding_Y = cd.wRealOutstanding_Y + da.wRealOutstanding_Y,
			 cd.wRealOutstanding_F = cd.wRealOutstanding_F + da.wRealOutstanding_F,
			 cd.wRealOutstanding_CAP_N = cd.wRealOutstanding_CAP_N + da.wRealOutstanding_CAP_N,
			 cd.wRealOutstanding_MTH_N = cd.wRealOutstanding_MTH_N + da.wRealOutstanding_MTH_N,
			 cd.wRealOutstanding_MASTER_N = cd.wRealOutstanding_MASTER_N + da.wRealOutstanding_MASTER_N,
			 cd.wRealOutstanding_CREDIT_N = cd.wRealOutstanding_CREDIT_N + da.wRealOutstanding_CREDIT_N,
			 cd.wRealOutstanding_IOU_N = cd.wRealOutstanding_IOU_N + da.wRealOutstanding_IOU_N,
			 cd.wRealOutstanding_CIO_N = cd.wRealOutstanding_CIO_N + da.wRealOutstanding_CIO_N,
			 cd.wRealOutstanding_Y_N = cd.wRealOutstanding_Y_N + da.wRealOutstanding_Y_N,
			 cd.wRealOutstanding_F_N = cd.wRealOutstanding_F_N + da.wRealOutstanding_F_N,
			 cd.wRealOutstanding_CAP_OD = cd.wRealOutstanding_CAP_OD + da.wRealOutstanding_CAP_OD,
			 cd.wRealOutstanding_MTH_OD = cd.wRealOutstanding_MTH_OD + da.wRealOutstanding_MTH_OD,
			 cd.wRealOutstanding_MASTER_OD = cd.wRealOutstanding_MASTER_OD + da.wRealOutstanding_MASTER_OD,
			 cd.wRealOutstanding_CREDIT_OD = cd.wRealOutstanding_CREDIT_OD + da.wRealOutstanding_CREDIT_OD,
			 cd.wRealOutstanding_IOU_OD = cd.wRealOutstanding_IOU_OD + da.wRealOutstanding_IOU_OD,
			 cd.wRealOutstanding_CIO_OD = cd.wRealOutstanding_CIO_OD + da.wRealOutstanding_CIO_OD,
			 cd.wRealOutstanding_Y_OD = cd.wRealOutstanding_Y_OD + da.wRealOutstanding_Y_OD,
			 cd.wRealOutstanding_F_OD = cd.wRealOutstanding_F_OD + da.wRealOutstanding_F_OD,
			 cd.wTTLIOUPenalty = cd.wTTLIOUPenalty + da.wTTLIOUPenalty,
			 cd.wTTLIOUPenalty_Y = cd.wTTLIOUPenalty_Y + da.wTTLIOUPenalty_Y,
			 cd.wTTLIOUPenalty_F = cd.wTTLIOUPenalty_F + da.wTTLIOUPenalty_F
		  FROM cte_downAgent_Sum da
		  INNER JOIN #tmpAgentCredit_Dtl cd ON da.wUpLvlAgentCodeIn = cd.wAgentCodeIn;

		  ------------------------------------------------------------------------------------------------------------------------

		  INSERT INTO #GetAgentSummaryCredit_UpLvl_V2_ResultData (	 wAgentCodeIn,
														 wAgentCode,
														 wAgentCode_Display,
														 wCName,
														 wAgentLevel,
														 wIsDirectCreditAcc,
														 wURemark,
														 wUpLvlAgentCodeIn,
														 wUpLvlAgentCode_Display,
														 wUpLvlCName,
														 wCreditAmt,
														 wCapitalAmt,
														 wMthInterestAmt,
														 wCreditCapitalAmt,
														 wCashLoanAmt,
														 wMasterCasinoCreditAmt,
														 wEXPCreditAmt,
														 wTTLEXPCreditAmt,
														 wCreditAmtYellow,
														 wCreditAmtForeign,
														 wFreezeAmt,
														 wTTLFreezeAmt,
														 wIOUFreezeAmt,
														 wIOUFreezeAmt_OD,
														 wTTLIOUFreezeAmt,
														 wTTLIOUFreezeAmt_OD,
														 wOutstanding_CAP,
														 wOutstanding_MTH,
														 wOutstanding_MASTER,
														 wOutstanding_CREDIT,
														 wOutstanding_IOU,
														 wOutstanding_CIO,
														 wOutstanding_CH,
														 wOutstanding_Y,
														 wOutstanding_Y_loan,
														 wOutstanding_Y_Store,
														 wOutstanding_Y_NSettle,
														 wOutstanding_F,
														 wOutstanding_F_loan,
														 wOutstanding_F_Store,
														 wOutstanding_F_NSettle,
														 wOutstanding_CAP_N,
														 wOutstanding_MTH_N,
														 wOutstanding_MASTER_N,
														 wOutstanding_CREDIT_N,
														 wOutstanding_IOU_N,
														 wOutstanding_CIO_N,
														 wOutstanding_CH_N,
														 wOutstanding_Y_N,
														 wOutstanding_Y_N_loan,
														 wOutstanding_F_N,
														 wOutstanding_F_N_loan,
														 wOutstanding_CAP_OD,
														 wOutstanding_MTH_OD,
														 wOutstanding_MASTER_OD,
														 wOutstanding_CREDIT_OD,
														 wOutstanding_IOU_OD,
														 wOutstanding_CIO_OD,
														 wOutstanding_CH_OD,
														 wOutstanding_Y_OD,
														 wOutstanding_Y_OD_loan,
														 wOutstanding_F_OD,
														 wOutstanding_F_OD_loan,

														 ----------------------------------

														 wTTLOutstanding_CAP,
														 wTTLOutstanding_MTH,
														 wTTLOutstanding_MASTER,
														 wTTLOutstanding_CREDIT,
														 wTTLOutstanding_IOU,
														 wTTLOutstanding_CIO,
														 wTTLOutstanding_CH,
														 wTTLOutstanding_Y,
														 wTTLOutstanding_Y_loan,
														 wTTLOutstanding_Y_Store,
														 wTTLOutstanding_Y_NSettle,
														 wTTLOutstanding_F,
														 wTTLOutstanding_F_loan,
														 wTTLOutstanding_F_Store,
														 wTTLOutstanding_F_NSettle,
														 wTTLOutstanding_CAP_N,
														 wTTLOutstanding_MTH_N,
														 wTTLOutstanding_MASTER_N,
														 wTTLOutstanding_CREDIT_N,
														 wTTLOutstanding_IOU_N,
														 wTTLOutstanding_CIO_N,
														 wTTLOutstanding_CH_N,
														 wTTLOutstanding_Y_N,
														 wTTLOutstanding_Y_N_loan,
														 wTTLOutstanding_F_N,
														 wTTLOutstanding_F_N_loan,
														 wTTLOutstanding_CAP_OD,
														 wTTLOutstanding_MTH_OD,
														 wTTLOutstanding_MASTER_OD,
														 wTTLOutstanding_CREDIT_OD,
														 wTTLOutstanding_IOU_OD,
														 wTTLOutstanding_CIO_OD,
														 wTTLOutstanding_CH_OD,
														 wTTLOutstanding_Y_OD,
														 wTTLOutstanding_Y_OD_loan,
														 wTTLOutstanding_F_OD,
														 wTTLOutstanding_F_OD_loan,

														 ----------------------------------

														 wRealOutstanding_CAP,
														 wRealOutstanding_MTH,
														 wRealOutstanding_MASTER,
														 wRealOutstanding_CREDIT,
														 wRealOutstanding_IOU,
														 wRealOutstanding_CIO,
														 wRealOutstanding_CH,
														 wRealOutstanding_Y,
														 wRealOutstanding_F,
														 wRealOutstanding_CAP_N,
														 wRealOutstanding_MTH_N,
														 wRealOutstanding_MASTER_N,
														 wRealOutstanding_CREDIT_N,
														 wRealOutstanding_IOU_N,
														 wRealOutstanding_CIO_N,
														 wRealOutstanding_CH_N,
														 wRealOutstanding_Y_N,
														 wRealOutstanding_F_N,
														 wRealOutstanding_CAP_OD,
														 wRealOutstanding_MTH_OD,
														 wRealOutstanding_MASTER_OD,
														 wRealOutstanding_CREDIT_OD,
														 wRealOutstanding_IOU_OD,
														 wRealOutstanding_CIO_OD,
														 wRealOutstanding_CH_OD,
														 wRealOutstanding_Y_OD,
														 wRealOutstanding_F_OD,
														 wIOUPenalty,
														 wIOUPenalty_Y,
														 wIOUPenalty_F,
														 wTTLIOUPenalty,
														 wTTLIOUPenalty_Y,
														 wTTLIOUPenalty_F
													  )
		  SELECT
			 cd.wAgentCodeIn,
			 ag.wAgentCode,
			 ag.wAgentCode_Display,
			 ag.wCName,
			 cd.wAgentLevel,
			 ISNULL(ag.wIsDirectCreditAcc, 'N'),
			 cd.wURemark,
			 ag.wUpLvlAgentCodeIn,
			 lvag.wAgentCode_Display AS wUpLvlAgentCode_Display,
			 lvag.wCName AS wUpLvlCName,
			 cd.wCreditAmt,
			 cd.wCapitalAmt,
			 cd.wMthInterestAmt,
			 cd.wCreditCapitalAmt,
			 cd.wCashLoanAmt,
			 cd.wMasterCasinoCreditAmt,
			 cd.wEXPCreditAmt,
			 cd.wTTLEXPCreditAmt,
			 cd.wCreditAmtYellow,
			 cd.wCreditAmtForeign,
			 cd.wFreezeAmt,
			 cd.wTTLFreezeAmt,
			 cd.wIOUFreezeAmt,
			 cd.wIOUFreezeAmt_OD,
			 cd.wTTLIOUFreezeAmt,
			 cd.wTTLIOUFreezeAmt_OD,
			 cd.wOutstanding_CAP,
			 cd.wOutstanding_MTH,
			 cd.wOutstanding_MASTER,
			 cd.wOutstanding_CREDIT,
			 cd.wOutstanding_IOU,
			 cd.wOutstanding_CIO,
			 cd.wOutstanding_CH,
			 cd.wOutstanding_Y,
			 cd.wOutstanding_Y_loan,
			 cd.wOutstanding_Y_Store,
			 cd.wOutstanding_Y_NSettle,
			 cd.wOutstanding_F,
			 cd.wOutstanding_F_loan,
			 cd.wOutstanding_F_Store,
			 cd.wOutstanding_F_NSettle,
			 cd.wOutstanding_CAP_N,
			 cd.wOutstanding_MTH_N,
			 cd.wOutstanding_MASTER_N,
			 cd.wOutstanding_CREDIT_N,
			 cd.wOutstanding_IOU_N,
			 cd.wOutstanding_CIO_N,
			 cd.wOutstanding_CH_N,
			 cd.wOutstanding_Y_N,
			 cd.wOutstanding_Y_N_loan,
			 cd.wOutstanding_F_N,
			 cd.wOutstanding_F_N_loan,
			 cd.wOutstanding_CAP_OD,
			 cd.wOutstanding_MTH_OD,
			 cd.wOutstanding_MASTER_OD,
			 cd.wOutstanding_CREDIT_OD,
			 cd.wOutstanding_IOU_OD,
			 cd.wOutstanding_CIO_OD,
			 cd.wOutstanding_CH_OD,
			 cd.wOutstanding_Y_OD,
			 cd.wOutstanding_Y_OD_loan,
			 cd.wOutstanding_F_OD,
			 cd.wOutstanding_F_OD_loan,
			 ------------------------------------
			 cd.wTTLOutstanding_CAP,
			 cd.wTTLOutstanding_MTH,
			 cd.wTTLOutstanding_MASTER,
			 cd.wTTLOutstanding_CREDIT,
			 cd.wTTLOutstanding_IOU,
			 cd.wTTLOutstanding_CIO,
			 cd.wTTLOutstanding_CH,
			 cd.wTTLOutstanding_Y,
			 cd.wTTLOutstanding_Y_loan,
			 cd.wTTLOutstanding_Y_Store,
			 cd.wTTLOutstanding_Y_NSettle,
			 cd.wTTLOutstanding_F,
			 cd.wTTLOutstanding_F_loan,
			 cd.wTTLOutstanding_F_Store,
			 cd.wTTLOutstanding_F_NSettle,
			 cd.wTTLOutstanding_CAP_N,
			 cd.wTTLOutstanding_MTH_N,
			 cd.wTTLOutstanding_MASTER_N,
			 cd.wTTLOutstanding_CREDIT_N,
			 cd.wTTLOutstanding_IOU_N,
			 cd.wTTLOutstanding_CIO_N,
			 cd.wTTLOutstanding_CH_N,
			 cd.wTTLOutstanding_Y_N,
			 cd.wTTLOutstanding_Y_N_loan,
			 cd.wTTLOutstanding_F_N,
			 cd.wTTLOutstanding_F_N_loan,
			 cd.wTTLOutstanding_CAP_OD,
			 cd.wTTLOutstanding_MTH_OD,
			 cd.wTTLOutstanding_MASTER_OD,
			 cd.wTTLOutstanding_CREDIT_OD,
			 cd.wTTLOutstanding_IOU_OD,
			 cd.wTTLOutstanding_CIO_OD,
			 cd.wTTLOutstanding_CH_OD,
			 cd.wTTLOutstanding_Y_OD,
			 cd.wTTLOutstanding_Y_OD_loan,
			 cd.wTTLOutstanding_F_OD,
			 cd.wTTLOutstanding_F_OD_loan,
			 ------------------------------------
			 -- 介面顯示已簽額為已扣減 本人凍M 數
			 -- 需要再扣下線互凍之凍M
			 cd.wRealOutstanding_CAP - cd.wIOUFreezeAmt_CAP - cd.wOtherIOUFreezeAmt_CAP,
			 cd.wRealOutstanding_MTH - cd.wIOUFreezeAmt_MTH - cd.wOtherIOUFreezeAmt_MTH,
			 cd.wRealOutstanding_MASTER - cd.wIOUFreezeAmt_MASTER - cd.wOtherIOUFreezeAmt_MASTER,
			 cd.wRealOutstanding_CREDIT - cd.wIOUFreezeAmt_CREDIT - cd.wOtherIOUFreezeAmt_CREDIT,
			 cd.wRealOutstanding_IOU - cd.wIOUFreezeAmt_IOU - cd.wOtherIOUFreezeAmt_IOU,
			 cd.wRealOutstanding_CIO - cd.wIOUFreezeAmt_CIO - cd.wOtherIOUFreezeAmt_CIO,
			 cd.wRealOutstanding_CH - cd.wIOUFreezeAmt_CH - cd.wOtherIOUFreezeAmt_CH,
			 cd.wRealOutstanding_Y - cd.wIOUFreezeAmt_Y - cd.wOtherIOUFreezeAmt_Y,
			 cd.wRealOutstanding_F - cd.wIOUFreezeAmt_F - cd.wOtherIOUFreezeAmt_F,
			 cd.wRealOutstanding_CAP_N - cd.wIOUFreezeAmt_CAP_N - cd.wOtherIOUFreezeAmt_CAP_N,
			 cd.wRealOutstanding_MTH_N - cd.wIOUFreezeAmt_MTH_N - cd.wOtherIOUFreezeAmt_MTH_N,
			 cd.wRealOutstanding_MASTER_N - cd.wIOUFreezeAmt_MASTER_N - cd.wOtherIOUFreezeAmt_MASTER_N,
			 cd.wRealOutstanding_CREDIT_N - cd.wIOUFreezeAmt_CREDIT_N - cd.wOtherIOUFreezeAmt_CREDIT_N,
			 cd.wRealOutstanding_IOU_N - cd.wIOUFreezeAmt_IOU_N - cd.wOtherIOUFreezeAmt_IOU_N,
			 cd.wRealOutstanding_CIO_N - cd.wIOUFreezeAmt_CIO_N - cd.wOtherIOUFreezeAmt_CIO_N,
			 cd.wRealOutstanding_CH_N - cd.wIOUFreezeAmt_CH_N - cd.wOtherIOUFreezeAmt_CH_N,
			 cd.wRealOutstanding_Y_N - cd.wIOUFreezeAmt_Y_N - cd.wOtherIOUFreezeAmt_Y_N,
			 cd.wRealOutstanding_F_N - cd.wIOUFreezeAmt_F_N - cd.wOtherIOUFreezeAmt_F_N,
			 cd.wRealOutstanding_CAP_OD - cd.wIOUFreezeAmt_CAP_OD - cd.wOtherIOUFreezeAmt_CAP_OD,
			 cd.wRealOutstanding_MTH_OD - cd.wIOUFreezeAmt_MTH_OD - cd.wOtherIOUFreezeAmt_MTH_OD,
			 cd.wRealOutstanding_MASTER_OD - cd.wIOUFreezeAmt_MASTER_OD - cd.wOtherIOUFreezeAmt_MASTER_OD,
			 cd.wRealOutstanding_CREDIT_OD - cd.wIOUFreezeAmt_CREDIT_OD - cd.wOtherIOUFreezeAmt_CREDIT_OD,
			 cd.wRealOutstanding_IOU_OD - cd.wIOUFreezeAmt_IOU_OD - cd.wOtherIOUFreezeAmt_IOU_OD,
			 cd.wRealOutstanding_CIO_OD - cd.wIOUFreezeAmt_CIO_OD - cd.wOtherIOUFreezeAmt_CIO_OD,
			 cd.wRealOutstanding_CH_OD - cd.wIOUFreezeAmt_CH_OD - cd.wOtherIOUFreezeAmt_CH_OD,
			 cd.wRealOutstanding_Y_OD - cd.wIOUFreezeAmt_Y_OD - cd.wOtherIOUFreezeAmt_Y_OD,
			 cd.wRealOutstanding_F_OD - cd.wIOUFreezeAmt_F_OD - cd.wOtherIOUFreezeAmt_F_OD,
			 cd.wIOUPenalty,
			 cd.wIOUPenalty_Y,
			 cd.wIOUPenalty_F,
			 cd.wTTLIOUPenalty,
			 cd.wTTLIOUPenalty_Y,
			 cd.wTTLIOUPenalty_F
		  FROM #tmpAgentCredit_Dtl cd
		  INNER JOIN dbo.mAgent ag ON cd.wAgentCodeIn = ag.wAgentCodeIn
		  LEFT JOIN dbo.mAgent lvag ON ag.wUpLvlAgentCodeIn = lvag.wAgentCodeIn
		  WHERE cd.wAgentLevel = @sLoopCount - 1;

	   ------------------------------------------------------------------------------------------------------------------------

	   --扣減自己CREDIT 前 Agent Only
	   --IF	(SELECT TOP 1 wAgentCodeIn FROM #tmpAgentCredit_Dtl cd WHERE wAgentLevel = @sLoopCount - 1) = @pAgentCodeIn
	   --BEGIN

	   --	SELECT N'扣減自己CREDIT 前',

	   --	wAgentCodeIn		 	
	   --	,wAgentLevel		 	

	   --	,wCreditAmt = wCreditAmt / 10000
	   --	,wCapitalAmt = wCapitalAmt / 10000
	   --	,wMthInterestAmt = wMthInterestAmt / 10000
	   --	,wCreditCapitalAmt = wCreditCapitalAmt / 10000
	   --	,wCashLoanAmt = wCashLoanAmt / 10000
	   --	,wMasterCasinoCreditAmt = wMasterCasinoCreditAmt / 10000
	   --	,wCreditAmtYellow = wCreditAmtYellow / 10000
	   --	,wCreditAmtForeign = wCreditAmtForeign / 10000 	

	   --	,(wRealOutstanding_CAP + wRealOutstanding_IOU) / 10000 AS wRealOutstanding
	   --	,wRealOutstanding_CAP = wRealOutstanding_CAP / 10000 		
	   --	,wRealOutstanding_IOU = wRealOutstanding_IOU / 10000		
	   --	,wRealOutstanding_Y = wRealOutstanding_Y / 10000 		
	   --	,wRealOutstanding_F = wRealOutstanding_F / 10000

	   --	FROM #tmpAgentCredit_Dtl cd 
	   --	WHERE wAgentLevel = @sLoopCount - 1		
	   --	AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IOU > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

	   --END

	   ------------------------------------------------------------------------------------------------------------------------

	   END;

	   SET @sLoopCount = @sLoopCount - 1;
    END;

    IF (@pIsUpAgent = 'Y')
    BEGIN

	   DECLARE @sAgentLv INT = (SELECT wAgentLevel FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn);
	   WITH cteLvAgent AS
	   (
		  SELECT wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wExpireYearMth, '') = ''
	   ),
		   cteDnLvAgent AS
	   (
		  SELECT
			 wAgentCodeIn,
			 wAgentLevel - 1 AS wDnAgentLevel,
			 wLvlAgentCodeIn
		  FROM dbo.mAgentLevel
		  WHERE wAgentCodeIn = @pAgentCodeIn
			   AND ISNULL(wExpireYearMth, '') = ''
	   )
	   SELECT
		  rd.*,
		  dn.wLvlAgentCodeIn AS wDnLvlAgentCodeIn
	   FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData rd
	   INNER JOIN cteLvAgent la ON rd.wAgentCodeIn = la.wLvlAgentCodeIn
	   LEFT JOIN cteDnLvAgent dn ON rd.wAgentLevel = dn.wDnAgentLevel
	   ORDER BY rd.wAgentLevel DESC;

    END;
    ELSE
    BEGIN
	   SELECT
		  *,
		  @pAgentCodeIn AS wDnLvlAgentCodeIn
	   FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData
	   WHERE wAgentCodeIn = @pAgentCodeIn;
    END;

    -----------------------------------------------------------------------------CHECKING --------------------------------------------------------------------------------

    DECLARE @base INT = 10000;

    --SELECT N'全線 凍結'	
    --,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
    --,FORMAT(wTTLFreezeAmt / @base,'0.##') AS wTTLFreezeAmt
    --,FORMAT(wIOUFreezeAmt / @base,'0.##') AS wIOUFreezeAmt
    --,FORMAT(wIOUFreezeAmt_OD / @base,'0.##') AS wIOUFreezeAmt_OD
    --,FORMAT(wTTLIOUFreezeAmt / @base,'0.##') AS wTTLIOUFreezeAmt
    --,FORMAT(wTTLIOUFreezeAmt_OD / @base,'0.##') AS wTTLIOUFreezeAmt_OD
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT N'全線Credit'	
    --,FORMAT(SUM(wFreezeAmt) / @base,'0.##') AS wFreezeAmt
    --,FORMAT(SUM(wOutstanding_CAP) / @base,'0.##') AS wOutstanding_CAP
    --,FORMAT(SUM(wOutstanding_MTH) / @base,'0.##') AS wOutstanding_MTH
    --,FORMAT(SUM(wOutstanding_MASTER) / @base,'0.##') AS wOutstanding_MASTER
    --,FORMAT(SUM(wOutstanding_CREDIT) / @base,'0.##') AS wOutstanding_CREDIT
    --,FORMAT(SUM(wOutstanding_IOU) / @base,'0.##') AS wOutstanding_IOU
    --,FORMAT(SUM(wOutstanding_CIO) / @base,'0.##') AS wOutstanding_CIO
    --,FORMAT(SUM(wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO) / @base,'0.##') AS wOutstanding_TTL
    --,FORMAT(SUM(wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO - wMthInterestAmt) / @base,'0.##') AS wOutstanding_TTL_Mth
    --,FORMAT(SUM(wOutstanding_CH) / @base,'0.##') AS wOutstanding_CH
    --,FORMAT(SUM(wOutstanding_Y) / @base,'0.##') AS wOutstanding_Y
    --,FORMAT(SUM(wOutstanding_F) / @base,'0.##') AS wOutstanding_F
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 

    --SELECT N'本人Credit'
    --,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
    --,FORMAT(wCapitalAmt / @base,'0.##') AS wCapitalAmt
    --,FORMAT(wMthInterestAmt / @base,'0.##') AS wMthInterestAmt
    --,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
    --,FORMAT(wMasterCasinoCreditAmt / @base,'0.##') AS wMasterCasinoCreditAmt
    --,FORMAT(wCreditAmt / @base,'0.##') AS wCreditAmt
    --,FORMAT(wCreditCapitalAmt / @base,'0.##') AS wCreditCapitalAmt
    --,FORMAT(wCashLoanAmt / @base,'0.##') AS wCashLoanAmt
    --,FORMAT(wCreditAmtYellow / @base,'0.##') AS wCreditAmtYellow
    --,FORMAT(wCreditAmtForeign / @base,'0.##') AS wCreditAmtForeign
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT N'本人M數'
    --,FORMAT(wOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
    --,FORMAT(wOutstanding_MTH / @base,'0.##') AS wOutstanding_MTH
    --,FORMAT(wOutstanding_MASTER / @base,'0.##') AS wOutstanding_MASTER
    --,FORMAT(wOutstanding_CREDIT / @base,'0.##') AS wOutstanding_CREDIT
    --,FORMAT(wOutstanding_IOU / @base,'0.##') AS wOutstanding_IOU
    --,FORMAT(wOutstanding_CIO / @base,'0.##') AS wOutstanding_CIO
    --,FORMAT(wOutstanding_CH / @base,'0.##') AS wOutstanding_CH
    --,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y
    --,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F

    --,FORMAT(wOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
    --,FORMAT(wOutstanding_MTH_N / @base,'0.##') AS wOutstanding_MTH_N
    --,FORMAT(wOutstanding_MASTER_N / @base,'0.##') AS wOutstanding_MASTER_N
    --,FORMAT(wOutstanding_CREDIT_N / @base,'0.##') AS wOutstanding_CREDIT_N
    --,FORMAT(wOutstanding_IOU_N / @base,'0.##') AS wOutstanding_IOU_N
    --,FORMAT(wOutstanding_CIO_N / @base,'0.##') AS wOutstanding_CIO_N
    --,FORMAT(wOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
    --,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
    --,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

    --,FORMAT(wOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
    --,FORMAT(wOutstanding_MTH_OD / @base,'0.##') AS wOutstanding_MTH_OD
    --,FORMAT(wOutstanding_MASTER_OD / @base,'0.##') AS wOutstanding_MASTER_OD
    --,FORMAT(wOutstanding_CREDIT_OD / @base,'0.##') AS wOutstanding_CREDIT_OD
    --,FORMAT(wOutstanding_IOU_OD / @base,'0.##') AS wOutstanding_IOU_OD
    --,FORMAT(wOutstanding_CIO_OD / @base,'0.##') AS wOutstanding_CIO_OD
    --,FORMAT(wOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
    --,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
    --,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT N'全線M數'
    --,FORMAT(wTTLOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
    --,FORMAT(wTTLOutstanding_MTH / @base,'0.##') AS wOutstanding_MTH
    --,FORMAT(wTTLOutstanding_MASTER / @base,'0.##') AS wOutstanding_MASTER
    --,FORMAT(wTTLOutstanding_CREDIT / @base,'0.##') AS wOutstanding_CREDIT
    --,FORMAT(wTTLOutstanding_IOU / @base,'0.##') AS wOutstanding_IOU
    --,FORMAT(wTTLOutstanding_CIO / @base,'0.##') AS wOutstanding_CIO
    --,FORMAT(wTTLOutstanding_CH / @base,'0.##') AS wOutstanding_CH
    --,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y
    --,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F

    --,FORMAT(wTTLOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
    --,FORMAT(wTTLOutstanding_MTH_N / @base,'0.##') AS wOutstanding_MTH_N
    --,FORMAT(wTTLOutstanding_MASTER_N / @base,'0.##') AS wOutstanding_MASTER_N
    --,FORMAT(wTTLOutstanding_CREDIT_N / @base,'0.##') AS wOutstanding_CREDIT_N
    --,FORMAT(wTTLOutstanding_IOU_N / @base,'0.##') AS wOutstanding_IOU_N
    --,FORMAT(wTTLOutstanding_CIO_N / @base,'0.##') AS wOutstanding_CIO_N
    --,FORMAT(wTTLOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
    --,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
    --,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

    --,FORMAT(wTTLOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
    --,FORMAT(wTTLOutstanding_MTH_OD / @base,'0.##') AS wOutstanding_MTH_OD
    --,FORMAT(wTTLOutstanding_MASTER_OD / @base,'0.##') AS wOutstanding_MASTER_OD
    --,FORMAT(wTTLOutstanding_CREDIT_OD / @base,'0.##') AS wOutstanding_CREDIT_OD
    --,FORMAT(wTTLOutstanding_IOU_OD / @base,'0.##') AS wOutstanding_IOU_OD
    --,FORMAT(wTTLOutstanding_CIO_OD / @base,'0.##') AS wOutstanding_CIO_OD
    --,FORMAT(wTTLOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
    --,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
    --,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT N'全線M數(已扣)'
    --,FORMAT(wRealOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
    --,FORMAT(wRealOutstanding_MTH / @base,'0.##') AS wOutstanding_MTH
    --,FORMAT(wRealOutstanding_MASTER / @base,'0.##') AS wOutstanding_MASTER
    --,FORMAT(wRealOutstanding_CREDIT / @base,'0.##') AS wOutstanding_CREDIT
    --,FORMAT(wRealOutstanding_IOU / @base,'0.##') AS wOutstanding_IOU
    --,FORMAT(wRealOutstanding_CIO / @base,'0.##') AS wOutstanding_CIO
    --,FORMAT(wRealOutstanding_CH / @base,'0.##') AS wOutstanding_CH
    --,FORMAT(wRealOutstanding_Y / @base,'0.##') AS wOutstanding_Y
    --,FORMAT(wRealOutstanding_F / @base,'0.##') AS wOutstanding_F

    --,FORMAT(wRealOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
    --,FORMAT(wRealOutstanding_MTH_N / @base,'0.##') AS wOutstanding_MTH_N
    --,FORMAT(wRealOutstanding_MASTER_N / @base,'0.##') AS wOutstanding_MASTER_N
    --,FORMAT(wRealOutstanding_CREDIT_N / @base,'0.##') AS wOutstanding_CREDIT_N
    --,FORMAT(wRealOutstanding_IOU_N / @base,'0.##') AS wOutstanding_IOU_N
    --,FORMAT(wRealOutstanding_CIO_N / @base,'0.##') AS wOutstanding_CIO_N
    --,FORMAT(wRealOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
    --,FORMAT(wRealOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
    --,FORMAT(wRealOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

    --,FORMAT(wRealOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
    --,FORMAT(wRealOutstanding_MTH_OD / @base,'0.##') AS wOutstanding_MTH_OD
    --,FORMAT(wRealOutstanding_MASTER_OD / @base,'0.##') AS wOutstanding_MASTER_OD
    --,FORMAT(wRealOutstanding_CREDIT_OD / @base,'0.##') AS wOutstanding_CREDIT_OD
    --,FORMAT(wRealOutstanding_IOU_OD / @base,'0.##') AS wOutstanding_IOU_OD
    --,FORMAT(wRealOutstanding_CIO_OD / @base,'0.##') AS wOutstanding_CIO_OD
    --,FORMAT(wRealOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
    --,FORMAT(wRealOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
    --,FORMAT(wRealOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT  N'個人 海外'
    --,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F 
    --,FORMAT(wOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
    --,FORMAT(wOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
    --,FORMAT(wOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

    --,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
    --,FORMAT(wOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

    --,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
    --,FORMAT(wOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT  N'全線 海外'
    --,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F 
    --,FORMAT(wTTLOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
    --,FORMAT(wTTLOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
    --,FORMAT(wTTLOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

    --,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
    --,FORMAT(wTTLOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

    --,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
    --,FORMAT(wTTLOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT  N'個人 營運'
    --,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
    --,FORMAT(wOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
    --,FORMAT(wOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
    --,FORMAT(wOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

    --,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
    --,FORMAT(wOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

    --,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
    --,FORMAT(wOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    --SELECT  N'全線 營運'
    --,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
    --,FORMAT(wTTLOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
    --,FORMAT(wTTLOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
    --,FORMAT(wTTLOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

    --,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
    --,FORMAT(wTTLOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

    --,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
    --,FORMAT(wTTLOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

    --FROM #GetAgentSummaryCredit_UpLvl_V2_ResultData 
    --WHERE wAgentCodeIn = @pAgentCodeIn

    -----------------------------------------------------------------------------End CHECKING --------------------------------------------------------------------------------

    IF OBJECT_ID('tempdb..#GetAgentSummaryCredit_UpLvl_V2_ResultData') IS NOT NULL
	   DROP TABLE #GetAgentSummaryCredit_UpLvl_V2_ResultData;

    IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	   DROP TABLE #tmpCurrRate;

    IF OBJECT_ID('tempdb..#tmpAgentLvl_ASCV2') IS NOT NULL
	   DROP TABLE #tmpAgentLvl_ASCV2;

    IF OBJECT_ID('tempdb..#tmpAgentUPLvl') IS NOT NULL
	   DROP TABLE #tmpAgentUPLvl;

    IF OBJECT_ID('tempdb..#tmpAgentIOU') IS NOT NULL
	   DROP TABLE #tmpAgentIOU;

    IF OBJECT_ID('tempdb..#tmpmAgentIOU') IS NOT NULL
	   DROP TABLE #tmpmAgentIOU;

    IF OBJECT_ID('tempdb..#tmpAgentCredit') IS NOT NULL
	   DROP TABLE #tmpAgentCredit;

    IF OBJECT_ID('tempdb..#tmpAgentCredit_Dtl') IS NOT NULL
	   DROP TABLE #tmpAgentCredit_Dtl;

    IF OBJECT_ID('tempdb..#tmpAgentFreeze_Source') IS NOT NULL
	   DROP TABLE #tmpAgentFreeze_Source;

    IF OBJECT_ID('tempdb..#tmpAgentFreeze') IS NOT NULL
	   DROP TABLE #tmpAgentFreeze;

    IF OBJECT_ID('tempdb..#tmpAgentFreeze_Other') IS NOT NULL
	   DROP TABLE #tmpAgentFreeze_Other;

    IF OBJECT_ID('tempdb..#tmpAgentIOUPenalty') IS NOT NULL
	   DROP TABLE #tmpAgentIOUPenalty;

    IF OBJECT_ID('tempdb..#tmpDownLineAgent_ASCV2') IS NOT NULL
	   DROP TABLE #tmpDownLineAgent_ASCV2;

    IF OBJECT_ID('tempdb..#tmpMaxIOUHold') IS NOT NULL
	   DROP TABLE #tmpMaxIOUHold;


END;

GO
