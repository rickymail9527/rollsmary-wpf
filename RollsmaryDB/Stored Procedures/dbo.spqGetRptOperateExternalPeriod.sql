SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRptOperateExternalPeriod]
(
	-- 私營月報表
	-- Didn't consider SHR mode as SHR is not suppose to read operate data
	@pLineGrp nvarchar(10),
    @pDateFrom		DATETIME2 = '1990-01-01',
    @pDateTo		DATETIME2 = NULL
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT @pDateFrom = ISNULL(@pDateFrom, '1990-01-01'), @pDateTo = ISNULL(@pDateTo, GETDATE());

	;WITH cteCustWinLossSummary AS (
    	SELECT
	        rt.wAgentCodeIn,
        	rt.wTranNo,        
            RowID = MAX(cwt.RowID),
            wIsEXOP = SUM(CASE WHEN cwt.wOperateType = 'EXOP' THEN 1 ELSE 0 END)
        FROM
        	eCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN
        	eRollTran rt WITH (NOLOCK) ON cwt.wRollTranNo = rt.wTranNo
        WHERE
        	@pDateFrom <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
        GROUP BY
        	rt.wAgentCodeIn, rt.wTranNo
        HAVING 
        	SUM(CASE WHEN cwt.wOperateType = 'EXOP' THEN 1 ELSE 0 END) > 0
    ), cteEXOPRollTranSummary AS (
    	SELECT
        	rt.wAgentCodeIn, 
            rt.wCurrCode,
            wOpExtCustWinLoss = SUM(ISNULL(rt.wCustWinLoss, 0)),
            wOpExtRolling = SUM(ISNULL(rt.wrolling, 0)),
            wOpExtRollCnt = COUNT(*)
        FROM
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN
        	(SELECT DISTINCT wTranNo FROM cteCustWinLossSummary) AS fil ON rt.wTranNo = fil.wTranNo
		WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
        GROUP BY
        	rt.wAgentCodeIn, rt.wCurrCode
    ), cteRollTranSummary AS (
    	SELECT
        	rt.wAgentCodeIn, 
            rt.wCurrCode,
            wCustWinLoss = SUM(ISNULL(rt.wCustWinLoss, 0)),
            wRolling = SUM(ISNULL(rt.wrolling, 0)),
            wRollCnt = COUNT(*)
        FROM
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN
        	(SELECT DISTINCT wAgentCodeIn FROM cteCustWinLossSummary) fil ON rt.wAgentCodeIn = fil.wAgentCodeIn
        WHERE
        	@pDateFrom <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
        GROUP BY
        	rt.wAgentCodeIn, rt.wCurrCode
    ), cteOtherLineGrp AS (
    	SELECT distinct wLineGrp FROM mCompanyLineGrp WHERE wLineGrp != '' and wExpireYearMth = ''
    )

	SELECT
    	RowID = ROW_NUMBER() OVER(ORDER BY a.wAgentCode_Display),
        a.wAgentCode_Display, wAgentCName = a.wCName,
        rts.wAgentCodeIn, 
        wCustWinLoss = (rts.wCustWinLoss / 10000.0), wRolling = (rts.wRolling / 10000.0), rts.wRollCnt,
        wOpExtCustWinLoss = (rtsEXOP.wOpExtCustWinLoss / 10000.0), wOpExtRolling = (rtsEXOP.wOpExtRolling / 10000.0), rtsEXOP.wOpExtRollCnt,
        cur.wCurrCode, wCurrCName = cur.wCName
    FROM
    	cteRollTranSummary rts
    INNER JOIN
    	cteEXOPRollTranSummary rtsEXOP ON rts.wAgentCodeIn = rtsEXOP.wAgentCodeIn
    INNER JOIN
    	mAgent a WITH (NOLOCK) ON rts.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	cteOtherLineGrp lg ON a.wLineGrp = lg.wLineGrp
    LEFT JOIN
    	mCurrency cur ON cur.wCurrCode = rts.wCurrCode
    WHERE
    	lg.wLineGrp IS NULL
    -- 2014-08-08 16:17:00 Vivi來電郵, 名稱有貴賓會的戶口不顯示
    AND
    	wAgentCode_Display NOT LIKE '%貴賓會%'
    ORDER BY 
    	a.wAgentCode_Display
    
END



GO
