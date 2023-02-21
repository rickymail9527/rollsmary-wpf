SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCRMRollingPeriod]
(
	/*		
		exec spqGetCRMRollingPeriod '1000010016','201401','201407'
		exec spqGetCRMRollingPeriod '1000010180','201402','201402'
		exec spqGetCRMRollingPeriod '1000015893','201301','201407'
		exec spqGetCRMRollingPeriod '1000029859','201309','201410'
		exec spqGetCRMRollingPeriod '1600010270','201301','201407'
		exec spqGetCRMRollingPeriod '1000048649','201301','201407'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON
    
/*
    -- EDMX
    SELECT
				wPeriodAveRolling	=		CAST(0  AS NUMERIC(22,4)),
				wNormalRolling		=		CAST(0  AS NUMERIC(22,4)),
				wOperateRolling		=		CAST(0  AS NUMERIC(22,4)),
				wForeignRolling		=		CAST(0  AS NUMERIC(22,4)),
				wBRolling			=		CAST(0  AS NUMERIC(22,4)),
				wOpNormalRolling	=		CAST(0  AS NUMERIC(22,4)),
				wOpOperateRolling	=		CAST(0  AS NUMERIC(22,4)),
				wOpExterenalRolling =		CAST(0  AS NUMERIC(22,4)),
				wCredit				=		CAST(0  AS NUMERIC(22,4)),
				wLineRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSubRolling			=		CAST(0  AS NUMERIC(22,4)),
				wCashRolling		=		CAST(0  AS NUMERIC(22,4)),
				wMarkerRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingOp		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingF		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingB		=		CAST(0  AS NUMERIC(22,4)),
				wForeignCageRolling =		CAST(0  AS NUMERIC(22,4)),
				wLiveRolling		=		CAST(0  AS NUMERIC(22,4)),
				wTelRolling			=		CAST(0  AS NUMERIC(22,4))				    
    RETURN;
*/  

	DECLARE @sCountMonth	AS INT
	DECLARE @sCredit		AS NUMERIC(18,4)
    
	SELECT @sCredit =  ISNULL(wMasterCasinoCreditAmt,0)  + ISNULL(wCreditAmt,0) + ISNULL(wCreditCapitalAmt,0) + ISNULL(wCapitalAmt,0)  FROM eCreditTran WHERE wAgentCodeIn = @pAgentCodeIn and wStatus = 'O'
	SELECT @sCountMonth =  DATEDIFF(MONTH,CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE), CAST (LEFT(@pTYearMth,4) + '-' + RIGHT(@pTYearMth,2) + '-1' AS DATE))  + 1
	;WITH cteRollSum AS(
		SELECT 
			wPeriodRolling  = SUM(erd.wRolling * ISNULL(erd.wFxRate,1)) ,	
			--轉碼比例 轉碼/海外營運
			wNormalRolling	= SUM(CASE WHEN ISNULL(wIsOperateTran,'N') != 'Y' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),  
			wOperateRolling = SUM(CASE WHEN ISNULL(wIsOperateTran,'N') = 'Y' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wForeignRolling = CAST(0  AS NUMERIC(22,4)),
       		wCashRolling = SUM(ISNULL(rtdr.wRollRatio, 0)),
			wForeignCageRolling = SUM(CASE WHEN c.wLocationGrp != 'mac01' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wLiveRolling = SUM(CASE WHEN wl.wPlayType IN ('LIVE','LIVE_RM') THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wTelRolling = SUM(CASE WHEN wl.wPlayType IN ('TEL','TEL_RM') THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END)
		FROM 
			eRollTran er WITH (NOLOCK)
		INNER JOIN 
			eRollTranDtl erd WITH (NOLOCK) on er.RowID = erd.wTranNo
        LEFT JOIN
            eROllTranDtlRatio rtdr WITH (NOLOCK) ON erd.RowID = rtdr.wReferRID AND rtdr.wRollTypeCode = 'C'
		LEFT JOIN
			mCompany c ON er.wCompNo = c.wCompNo
		LEFT JOIN 
			eCustWinLossTran wl WITH (NOLOCK) ON wl.wRollTranNo = er.wTranNo AND wl.wStatus = 'O'
		WHERE 
			erd.wAgentCodeIn = @pAgentCodeIn 
		And 
			(wYear + wMonth >= @pFYearMth AND wYear + wMonth <= @pTYearMth) 
		AND ISNULL(er.wShowType,'') in ('','BX','E')
		GROUP BY 
        	erd.wAgentCodeIn
	), cteAgentLevel AS ( -- 唔考慮SHR Mode
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth = CASE WHEN wExpireYearMth = '' THEN '999999' ELSE '000000' END
		FROM 
			mAgentLevel
		WHERE
			wLvlAgentCodeIn = @pAgentCodeIn
		AND
			(
				(@pFYearMth >= wEffectYearMth AND @pFYearMth <= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    OR
	    		(@pTYearMth >= wEffectYearMth AND @pTYearMth<= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    )
    ), cteLineRolling AS ( -- 全線ROlling, 個人Rolling
    	SELECT
        	wLineRolling = SUM(rtd.wRolling * rtd.wFxRate),
        	wSoleRolling = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
			wSoleRollingOp = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn AND ertdo.wTranNo IS NOT NULL THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
			wSoleRollingF = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn AND ertdF.wTranNo IS NOT NULL THEN rtd.wRolling * rtd.wFxRate ELSE 0 END)
        FROM
        	eRollTranDtl rtd WITH (NOLOCK)
        INNER JOIN
        	cteAgentLevel al ON rtd.wAgentCodeIn = al.wAgentCodeIn AND rtd.wYear + rtd.wMonth BETWEEN al.wEffectYearMth AND al.wExpireYearMth
		LEFT JOIN 
			(SELECT wTranNo FROM eRollTranDtlOperate GROUP BY wTranNo) ertdo ON rtd.wTranNo = ertdo.wTranNo
		LEFT JOIN 
			(SELECT wTranNo FROM eRollTranDtlForeign  GROUP BY wTranNo) ertdf ON rtd.wTranNo = ertdf.wTranNo
        WHERE
			(wYear + wMonth >= @pFYearMth AND wYear + wMonth <= @pTYearMth) 
    )
	
		SELECT 
			wPeriodAveRolling	=		ISNULL(wSoleRolling,0) / @sCountMonth,
			wNormalRolling		=		ISNULL(wNormalRolling,0),
			wOperateRolling		=		ISNULL(wOperateRolling,0),
			wForeignRolling		=		ISNULL(wForeignRolling,0),
			wBRolling			=		CAST(0  AS NUMERIC(22,4)),
			wOpNormalRolling	=		CAST(0  AS NUMERIC(22,4)),
			wOpOperateRolling	=		CAST(0  AS NUMERIC(22,4)),
			wOpExterenalRolling =		CAST(0  AS NUMERIC(22,4)),
            wCredit				=		@sCredit,
            wLineRolling		=		lr.wLineRolling,
            wSoleRolling		=		lr.wSoleRolling,
			wSoleRollingOp		=		lr.wSoleRollingOp,
			wSoleRollingF		=		lr.wSoleRollingF,
			wSoleRollingB		=		CAST(0  AS NUMERIC(22,4)),
            wSubRolling			=		lr.wLineRolling - lr.wSoleRolling,
            wCashRolling		=		rs.wCashRolling,
            wMarkerRolling		=		rs.wPeriodRolling - rs.wCashRolling,
			wForeignCageRolling =		rs.wForeignCageRolling,
			wLiveRolling		=		rs.wLiveRolling,
			wTelRolling			=		rs.wTelRolling
		INTO 
        	#tmpRoll
		FROM 
			cteRollSum rs
        FULL JOIN
        	cteLineRolling lr ON 1=1
        	
		DECLARE @sDlRolling AS NUMERIC(22,4)
		DECLARE @sNor AS NUMERIC(22,4)
		DECLARE @sExop AS NUMERIC(22,4)
		DECLARE @sOp AS NUMERIC(22,4)
        
		IF ((SELECT COUNT(*) FROM #tmpRoll) > 0) BEGIN 
			--營運比例 交公司,出貨,私營
			;WITH cteOperate AS (
				SELECT 
					ec.wOperateType 
				FROM 
					eRollTran er 
				INNER JOIN 
					(SELECT  wRollTranNo,wOperateType FROM eCustWinLossTran  GROUP BY wRollTranNo,wOperateType) ec on er.RowID = ec.wRollTranNo  
				INNER JOIN 
					mSettlePeriod ms ON er.wPeriodCodeIn = ms.wPeriodCodeIn
				WHERE 
					er.wAgentCodeIn = @pAgentCodeIn 
				And 
					(ms.wYear + ms.wMonth <= @pTYearMth and ms.wYear + ms.wMonth >= @pFYearMth) 
				AND ISNULL(er.wShowType,'') in ('','BX','E')
			
			)
			
			SELECT 
				@sNor		= SUM(CASE WHEN ISNULL(wOperateType,'') = '' THEN 1 ELSE 0 END),
				@sExop		= SUM(CASE WHEN ISNULL(wOperateType,'') = 'EXOP' THEN 1 ELSE 0 END) ,
				@sOp		= SUM(CASE WHEN ISNULL(wOperateType,'') = 'OP' THEN 1 ELSE 0 END) 
			FROM 
				cteOperate 
			
			UPDATE 
            	#tmpRoll 
            SET 
            	wOpNormalRolling = @sNor, wOpExterenalRolling = @sExop, wOpOperateRolling = @sOp
			
			SELECT * FROM #tmpRoll	
		END 
		ELSE BEGIN
			--Get 下線Rolling
			SELECT
				wPeriodAveRolling	=		CAST(0  AS NUMERIC(22,4)),
				wNormalRolling		=		CAST(0  AS NUMERIC(22,4)),
				wOperateRolling		=		CAST(0  AS NUMERIC(22,4)),
				wForeignRolling		=		CAST(0  AS NUMERIC(22,4)),
				wBRolling			=		CAST(0  AS NUMERIC(22,4)),
				wOpNormalRolling	=		CAST(0  AS NUMERIC(22,4)),
				wOpOperateRolling	=		CAST(0  AS NUMERIC(22,4)),
				wOpExterenalRolling =		CAST(0  AS NUMERIC(22,4)),
				wCredit				=		@sCredit,
				wLineRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSubRolling			=		SUM(erd.wRolling * ISNULL(erd.wFxRate,1)),
				wCashRolling		=		CAST(0  AS NUMERIC(22,4)),
				wMarkerRolling		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingOp		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingF		=		CAST(0  AS NUMERIC(22,4)),
				wSoleRollingB		=		CAST(0  AS NUMERIC(22,4)),
				wForeignCageRolling =		CAST(0  AS NUMERIC(22,4)),
				wLiveRolling		=		CAST(0  AS NUMERIC(22,4)),
				wTelRolling			=		CAST(0  AS NUMERIC(22,4))
			FROM
				eRollTranDtl erd
			INNER JOIN
				mAgentLevel ml on erd.wAgentCodeIn = ml.wAgentCodeIn
			INNER JOIN
				eRollTran ert ON ert.wTranNo = erd.wTranNo
			WHERE 
				erd.wAgentCodeIn != @pAgentCodeIn 
			And
				ml.wLvlAgentCodeIn = @pAgentCodeIn 
			AND
			(
				(@pFYearMth >= wEffectYearMth AND @pFYearMth <= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    OR
	    		(@pTYearMth >= wEffectYearMth AND @pTYearMth<= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    )
			AND ISNULL(ert.wShowType,'') in ('','BX','E')
			GROUP BY
				ml.wLvlAgentCodeIn
		
		END 
END




GO
