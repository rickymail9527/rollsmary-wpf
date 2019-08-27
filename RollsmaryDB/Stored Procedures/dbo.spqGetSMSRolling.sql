SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetSMSRolling]
(
	@pRollTranID AS		BIGINT
)
AS
BEGIN
	SET NOCOUNT ON
    
    DECLARE 
    	@sCNT AS				INT,
		@sCapitalAmt AS			NUMERIC(18,4),
		@sCapitalRemark AS		NVARCHAR(200),
		@sLeaveRemark AS		NVARCHAR(200),
        @sAgentLine AS			NVARCHAR(100) = ''
    
	SET @sCapitalAmt = NULL;
    SET @sCapitalRemark = '';
    SET @sLeaveRemark = '';
    SELECT @sCNT = COUNT(DISTINCT wBatchNo) FROM eCustWinLossTran cwt WHERE wRollTranNo = @pRollTranID GROUP BY cwt.wBatchNo;
    
	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
    	eRollTran rt
	INNER JOIN
		mAgentLevel al ON rt.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		rt.rowid = @pRollTranID
    AND
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC

    IF @sCNT = 1 BEGIN
    	SELECT
        	@sCapitalAmt = wCapitalAmt,
            @sCapitalRemark = wCapitalRemark,
            @sLeaveRemark = wLeaveRemark
        FROM eCustWinLossTran cwt WHERE wRollTranNo = @pRollTranID
        ORDER BY
        	cwt.wStartTime
    END
    ELSE BEGIN
    	-- 臨時用
    	SELECT @sCapitalRemark = CASE wOperateType WHEN 'OP' THEN N'營運' WHEN 'EXOP' THEN N'私營' ELSE '' END
        FROM eCustWinLossTran WHERE wRollTranNo = @pRollTranID
    END

	SELECT
    	rt.RowID, rt.wAgentCodeIn, rt.wCustWinLoss, rt.wRolling, rt.wOutDateTime,
        rt.wCapitalCash, rt.wCapitalShare, rt.wCapitalIOU, rt.wCapitalCIOU,rt.wCurrCode,
        @sCNT AS wCustWinLossCnt, @sCapitalAmt AS wCapitalAmt, @sCapitalRemark AS wCapitalRemark, @sLeaveRemark AS wLeaveRemark,
    	--cwt.wCapitalAmt, cwt.wLeaveRemark,
        c.wCName AS wCageCName,
        a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentNo,
        aUp.wAgentCode AS wUpLvlAgentCode,
        rtd.wCapital, rtd.wIOUCnt,
        u.wUsrId, u.wCName AS wUpdByCName, CASE WHEN mc.RowID IS NULL THEN  '' ELSE mc.wTelbCustomerID + ' ' + mc.wCustCName END AS wTelbCName,
        @sAgentLine AS wAgentLine
    FROM
    	vwRollTranWithCapitalDetail rt
    LEFT JOIN
    	mCage c ON c.wCageCodeIn = rt.wCageCodeIn
    LEFT JOIN
    	mAgent a ON a.wAgentCodeIn = rt.wAgentCodeIn
    LEFT JOIN
    	mAgent aUp ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
    LEFT JOIN
    	mUsr u ON u.RowID = rt.wUpdBy
    LEFT JOIN
    	(SELECT 
        	rtd.wTranNo, SUM(rtd.wRolling) AS wCapital, SUM(CASE WHEN ertdi.wIOURefNo IS NOT NULL THEN 1 ELSE 0 END) AS wIOUCnt
        FROM
			 eRollTranDtl rtd  
	    left JOIN dbo.eRollTranDtlIOU ertdi ON rtd.RowID = ertdi.wReferRID
        WHERE
        	rtd.wSetType = 'KEY'
        GROUP BY
        	rtd.wTranNo
        ) AS rtd ON rt.wTranNo = rtd.wTranNo
	LEFT JOIN 
		mCustomerTelebetLog mctl ON mctl.wType = 'CUSTLOG' AND rt.wTelbSessionID = mctl.wSessionID
	LEFT JOIN 
		mCustomer mc ON mc.RowID = mctl.wCustomerRID

    WHERE
		rt.RowID = @pRollTranID
    
END





GO
