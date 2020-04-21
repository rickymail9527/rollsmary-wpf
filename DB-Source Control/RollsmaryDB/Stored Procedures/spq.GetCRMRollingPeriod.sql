SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMRollingPeriod]
(
	/*		
		exec spqGetCRMRollingPeriod '1000010016','201401','201407'
		exec spq.GetCRMRollingPeriod '1000010180','201402','201402'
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFYearMth + '01')
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pFYearMth + '01' ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;
													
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
	
	;WITH cteAllCreditTran AS (
		SELECT ect.RowID, ect.wMasterCasinoCreditAmt, ect.wCreditAmt, ect.wCreditCapitalAmt, ect.wCapitalAmt, ect.wAgentCodeIn, ect.wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT vct.RowID, vct.wMasterCasinoCreditAmt, vct.wCreditAmt, vct.wCreditCapitalAmt, vct.wCapitalAmt, vct.wAgentCodeIn, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT @sCredit =  ISNULL(cteAllCreditTran.wMasterCasinoCreditAmt,0)  + ISNULL(cteAllCreditTran.wCreditAmt,0) + ISNULL(cteAllCreditTran.wCreditCapitalAmt,0) + ISNULL(cteAllCreditTran.wCapitalAmt,0)  FROM cteAllCreditTran WHERE cteAllCreditTran.wAgentCodeIn = @pAgentCodeIn and cteAllCreditTran.wStatus = 'O'
	SELECT @sCountMonth =  DATEDIFF(MONTH,CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE), CAST (LEFT(@pTYearMth,4) + '-' + RIGHT(@pTYearMth,2) + '-1' AS DATE))  + 1
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate, wYear, wMonth
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate, wYear, wMonth
		from dbo.eRollTranDtl WITH (nolock)
	),  cteAllRollTran AS
	(
		Select RowID, wCompNo, wTranNo, wShowType, wIsOperateTran from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wTranNo, wShowType, wIsOperateTran  from dbo.eRollTran WITH (nolock)
	),  cteAllRollTranDtlForeign AS (
		  SELECT ertdf.wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
		  UNION ALL
		  SELECT vrtdf.wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArcheRollTran = 'Y'
	),  cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
	),  cteRollSum AS(
		SELECT 
			wPeriodRolling  = SUM(erd.wRolling * ISNULL(erd.wFxRate,1)) ,	
			--轉碼比例 轉碼/海外營運
			wNormalRolling	= SUM(CASE WHEN ISNULL(er.wIsOperateTran,'N') != 'Y' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),  
			wOperateRolling = SUM(CASE WHEN ISNULL(er.wIsOperateTran,'N') = 'Y' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wForeignRolling = CAST(0  AS NUMERIC(22,4)),
       		wCashRolling = SUM(ISNULL(rtdr.wRollRatio, 0)),
			wForeignCageRolling = SUM(CASE WHEN c.wLocationGrp != 'mac01' THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wLiveRolling = SUM(CASE WHEN wl.wPlayType IN ('LIVE','LIVE_RM') THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END),
			wTelRolling = SUM(CASE WHEN wl.wPlayType IN ('TEL','TEL_RM') THEN erd.wRolling * ISNULL(erd.wFxRate,1) ELSE 0 END)
		FROM 
			cteAllRollTran er WITH (NOLOCK)
		INNER JOIN 
			cteAllRollTranDtl erd WITH (NOLOCK) on er.RowID = erd.wTranNo
          LEFT JOIN
			cteAllRollTranDtlRatio rtdr ON erd.RowID = rtdr.wReferRID AND rtdr.wRollTypeCode = 'C'
		LEFT JOIN
			dbo.mCompany c ON er.wCompNo = c.wCompNo
		LEFT JOIN 
			dbo.eCustWinLossTran wl WITH (NOLOCK) ON wl.wRollTranNo = er.wTranNo AND wl.wStatus = 'O'
		WHERE 
			erd.wAgentCodeIn = @pAgentCodeIn 
		And 
			(erd.wYear + erd.wMonth >= @pFYearMth AND erd.wYear + erd.wMonth <= @pTYearMth) 
		AND ISNULL(er.wShowType,'') in ('','BX','E')
		GROUP BY 
        	erd.wAgentCodeIn
	), cteAgentLevel AS ( -- 唔考慮SHR Mode
		SELECT 
			wAgentCodeIn, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth = CASE WHEN wExpireYearMth = '' THEN '999999' ELSE '000000' END
		FROM 
			dbo.mAgentLevel
		WHERE
			wLvlAgentCodeIn = @pAgentCodeIn
		AND
			(
				(@pFYearMth >= wEffectYearMth AND @pFYearMth <= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    OR
	    		(@pTYearMth >= wEffectYearMth AND @pTYearMth<= CASE WHEN wExpireYearMth = '' THEN '999999' ELSE wExpireYearMth END)
		    )
    ), 
    cteAllRollTranDtlOperate AS (
	 SELECT wTranNo FROM dbo.eRollTranDtlOperate AS ertdo
	 UNION ALL
	 SELECT wTranNo FROM arch.vwRollTranDtlOperate AS vrtdo
    ),
    cteLineRolling AS ( -- 全線ROlling, 個人Rolling
    	SELECT
        	wLineRolling = SUM(rtd.wRolling * rtd.wFxRate),
        	wSoleRolling = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
			wSoleRollingOp = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn AND ertdo.wTranNo IS NOT NULL THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
			wSoleRollingF = SUM(CASE WHEN rtd.wAgentCodeIn = @pAgentCodeIn AND ertdf.wTranNo IS NOT NULL THEN rtd.wRolling * rtd.wFxRate ELSE 0 END)
        FROM
        	cteAllRollTranDtl rtd WITH (NOLOCK)
        INNER JOIN
        	cteAgentLevel al ON rtd.wAgentCodeIn = al.wAgentCodeIn AND rtd.wYear + rtd.wMonth BETWEEN al.wEffectYearMth AND al.wExpireYearMth
		LEFT JOIN 
			(SELECT wTranNo FROM cteAllRollTranDtlOperate GROUP BY wTranNo) ertdo ON rtd.wTranNo = ertdo.wTranNo
		LEFT JOIN 
			(SELECT cteAllRollTranDtlForeign.wTranNo FROM cteAllRollTranDtlForeign  GROUP BY cteAllRollTranDtlForeign.wTranNo) ertdf ON rtd.wTranNo = ertdf.wTranNo
        WHERE
			(rtd.wYear + rtd.wMonth >= @pFYearMth AND rtd.wYear + rtd.wMonth <= @pTYearMth) 
    )
	
		SELECT 
			wPeriodAveRolling	=		ISNULL(lr.wSoleRolling,0) / @sCountMonth,
			wNormalRolling		=		ISNULL(rs.wNormalRolling,0),
			wOperateRolling		=		ISNULL(rs.wOperateRolling,0),
			wForeignRolling		=		ISNULL(rs.wForeignRolling,0),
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
			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wShowType, wPeriodCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wShowType, wPeriodCodeIn from dbo.eRollTran WITH (nolock)
			), cteAllCustWinLossTran AS (
				SELECT ecwlt.RowID, ecwlt.wOperateType, ecwlt.wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
				UNION ALL
				SELECT vcwlt.RowID, vcwlt.wOperateType, vcwlt.wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
			), cteOperate AS (
				SELECT 
					ec.wOperateType 
				FROM 
					cteAllRollTran er 
				INNER JOIN 
					(SELECT  cteAllCustWinLossTran.wRollTranNo,cteAllCustWinLossTran.wOperateType FROM cteAllCustWinLossTran  GROUP BY cteAllCustWinLossTran.wRollTranNo,cteAllCustWinLossTran.wOperateType) ec on er.RowID = ec.wRollTranNo  
				INNER JOIN 
					dbo.mSettlePeriod ms ON er.wPeriodCodeIn = ms.wPeriodCodeIn
				WHERE 
					er.wAgentCodeIn = @pAgentCodeIn 
				And 
					(ms.wYear + ms.wMonth <= @pTYearMth and ms.wYear + ms.wMonth >= @pFYearMth) 
				AND ISNULL(er.wShowType,'') in ('','BX','E')
			
			)
			
			SELECT 
				@sNor		= SUM(CASE WHEN ISNULL(cteOperate.wOperateType,'') = '' THEN 1 ELSE 0 END),
				@sExop		= SUM(CASE WHEN ISNULL(cteOperate.wOperateType,'') = 'EXOP' THEN 1 ELSE 0 END) ,
				@sOp		= SUM(CASE WHEN ISNULL(cteOperate.wOperateType,'') = 'OP' THEN 1 ELSE 0 END) 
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
			;WITH cteAllRollTranDtl AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate
				from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wRolling, wFxRate
				from dbo.eRollTranDtl WITH (nolock)
			), cteAllRollTran AS
			(
				Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
				UNION ALL
				Select RowID, wTranNo, wShowType  from dbo.eRollTran WITH (nolock)
			)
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
				cteAllRollTranDtl erd
			INNER JOIN
				dbo.mAgentLevel ml on erd.wAgentCodeIn = ml.wAgentCodeIn
			INNER JOIN
				cteAllRollTran ert ON ert.wTranNo = erd.wTranNo
			WHERE 
				erd.wAgentCodeIn != @pAgentCodeIn 
			And
				ml.wLvlAgentCodeIn = @pAgentCodeIn 
			AND
			(
				(@pFYearMth >= ml.wEffectYearMth AND @pFYearMth <= CASE WHEN ml.wExpireYearMth = '' THEN '999999' ELSE ml.wExpireYearMth END)
		    OR
	    		(@pTYearMth >= ml.wEffectYearMth AND @pTYearMth<= CASE WHEN ml.wExpireYearMth = '' THEN '999999' ELSE ml.wExpireYearMth END)
		    )
			AND ISNULL(ert.wShowType,'') in ('','BX','E')
			GROUP BY
				ml.wLvlAgentCodeIn
		
		END 
END



GO
