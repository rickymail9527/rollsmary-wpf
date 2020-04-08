SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptOperateExternalPeriod]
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDateFrom)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				--@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		--SET @sTable = 'eCustWinLossTran';
		--SET @sDateTime = @pDateFrom;
		--EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		--                    @pDateTime = @sDateTime,	 -- varchar(20)
		--					@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDateFrom;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wCustWinLoss, wShowType, wRolling, wRollingKey, wCompNo, wOutDateTime 
		from arch.vwRollTran vwrt WITH (nolock) 
		WHERE @sUseArchRollTran = 'Y'
		AND 
		@pDateFrom <= vwrt.wOutDateTime AND ISNULL(vwrt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
		AND ISNULL(vwrt.wShowType,'') in ('','BX', 'E')
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wCustWinLoss, wShowType, wRolling, wRollingKey, wCompNo, wOutDateTime 
		from dbo.eRollTran ert WITH (nolock)
		WHERE
		@pDateFrom <= ert.wOutDateTime AND ISNULL(ert.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
			AND ISNULL(ert.wShowType,'') in ('','BX', 'E')
	), cteAllCustWinLossTran AS (
		-- New logic added on 24/06/2019
		SELECT 
		RowID,
		RollTranNo AS wRollTranNo,
		OperateType AS wOperateType
		FROM
		SUNERP.dbo.PitTran pt
		WHERE
		pt.OperateType = 'EXOP'
		AND
		pt.RecStatus <> 'D'	
		-- SELECT RowID, wRollTranNo, wOperateType FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		--UNION ALL
		--SELECT RowID, wRollTranNo, wOperateType FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	), cteCustWinLossSummary AS (
    	SELECT
	        rt.wAgentCodeIn,
        	rt.wTranNo,        
            RowID = MAX(cwt.RowID),
            wIsEXOP = SUM(CASE WHEN cwt.wOperateType = 'EXOP' THEN 1 ELSE 0 END)
        FROM
        	cteAllCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN
        	cteAllRollTran rt WITH (NOLOCK) ON cwt.wRollTranNo = rt.wTranNo
   --     WHERE
   --     	@pDateFrom <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
			--AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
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
        	cteAllRollTran rt WITH (NOLOCK)
        INNER JOIN
        	(SELECT DISTINCT wTranNo FROM cteCustWinLossSummary) AS fil ON rt.wTranNo = fil.wTranNo
		-- WHERE ISNULL(rt.wShowType,'') in ('','BX', 'E')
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
        	cteAllRollTran rt WITH (NOLOCK)
        INNER JOIN
        	(SELECT DISTINCT wAgentCodeIn FROM cteCustWinLossSummary) fil ON rt.wAgentCodeIn = fil.wAgentCodeIn
   --     WHERE
   --     	@pDateFrom <= rt.wOutDateTime AND ISNULL(rt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
			--AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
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
