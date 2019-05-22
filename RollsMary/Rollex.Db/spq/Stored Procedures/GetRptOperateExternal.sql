/*
	私營報表
*/

CREATE PROCEDURE [spq].[GetRptOperateExternal]
(
	-- 私營日, 週報表
	-- Didn't consider SHR mode as SHR is not suppose to read operate data
	@pLineGrp NVARCHAR(10),
    @pDateFrom		DATETIME2 = '1990-01-01',
    @pDateTo		DATETIME2 = NULL
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT @pDateFrom = ISNULL(@pDateFrom, '1990-01-01'), @pDateTo = ISNULL(@pDateTo, GETDATE());

	;WITH cteEXOPTranNo AS (
    	SELECT wRollTranNo, RowID = MAX(RowID) FROM eCustWinLossTran cwt WITH (NOLOCK) WHERE cwt.wOperateType = 'EXOP' GROUP BY wRollTranNo
    ), cteOtherLineGrp AS (
    	SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wLineGrp != '' AND wExpireYearMth = ''
    ), cteTotalWinLoss AS (
    	SELECT 
        	wAgentCodeIn, wCurrCode, wSumCustWinLoss = SUM(ISNULL(wCustWinLoss, 0) / 10000.0) 
        FROM 
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN 
        	cteEXOPTranNo fil ON rt.wTranNo = fil.wRollTranNo 
		WHERE ISNULL(rt.wShowType,'') IN ('','BX')
        GROUP BY
        	wAgentCodeIn, wCurrCode
    )

   	SELECT
    	RowID = ROW_NUMBER() OVER(ORDER BY a.wAgentCode_Display),
       	rt.wAgentCodeIn,
        rt.wCurrCode, wCurrCName = cur.wCName,
		a.wAgentCode_Display, wAgentCName = a.wCName,
        wCompCName = c.wCName,
		wCustWinLoss = ISNULL(rt.wCustWinLoss / 10000.0, 0),
		wRolling = ISNULL(rt.wRolling / 10000.0, 0),
        wRollingKey = (rt.wRollingKey / 10000.0),
        cwt.wCapitalRemark,
        grpWinLoss.wSumCustWinLoss
	FROM
		eRollTran rt WITH (NOLOCK)
    INNER JOIN
    	cteEXOPTranNo fil ON fil.wRollTranNo = rt.wTranNo
    INNER JOIN
    	mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
    INNER JOIN
    	mCompany c ON rt.wCompNo = c.wCompNo
    LEFT JOIN
    	cteTotalWinLoss grpWinLoss ON grpWinLoss.wAgentCodeIn = rt.wAgentCodeIn AND grpWinLoss.wCurrCode = rt.wCurrCode
    LEFT JOIN
    	eCustWinLossTran cwt WITH (NOLOCK) ON cwt.RowID = fil.RowID
    LEFT JOIN
    	mCurrency cur ON rt.wCurrCode = cur.wCurrCode
    LEFT JOIN
    	cteOtherLineGrp lg ON a.wLineGrp = lg.wLineGrp
	WHERE
		@pDateFrom <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
    AND
    	lg.wLineGrp IS NULL
    -- 2014-08-08 16:17:00 Vivi來電郵, 名稱有貴賓會的戶口不顯示
    AND
    	wAgentCode_Display NOT LIKE '%貴賓會%'
	AND 
		ISNULL(rt.wShowType,'') IN ('','BX')   	
	AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
    ORDER BY
    	a.wAgentCode_Display
END