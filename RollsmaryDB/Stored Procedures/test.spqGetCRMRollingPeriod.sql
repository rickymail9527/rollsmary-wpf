SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetCRMRollingPeriod]
(
	/*		
		exec test.spqGetCRMRollingPeriod '1000010016','201401','201407'
		exec test.spqGetCRMRollingPeriod '1000015893','201301','201407'
		exec test.spqGetCRMRollingPeriod '1000029859','201309','201410'
		exec test.spqGetCRMRollingPeriod '1600010270','201301','201407'
		;
	*/
	@pAgentCodeIn AS NVARCHAR(20),
	@pFYearMth AS NVARCHAR(6),
	@pTYearMth AS NVARCHAR(6)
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
				wMarkerRolling		=		CAST(0  AS NUMERIC(22,4))    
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
       		wCashRolling = SUM(ISNULL(rtdr.wRollRatio, 0))
		FROM 
			eRollTran er 
		INNER JOIN 
			eRollTranDtl erd on er.RowID = erd.wTranNo
        LEFT JOIN
            eROllTranDtlRatio rtdr ON erd.RowID = rtdr.wReferRID AND rtdr.wRollTypeCode = 'C'
		WHERE 
			erd.wAgentCodeIn = @pAgentCodeIn 
		And 
			(wYear + wMonth >= @pFYearMth AND wYear + wMonth <= @pTYearMth) 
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
        	wSoleRolling = SUM(CASE WHEN rtd.wAgentCodeIn = al.wAgentCodeIn THEN rtd.wRolling * rtd.wFxRate ELSE 0 END)
        FROM
        	eRollTranDtl rtd WITH (NOLOCK)
        INNER JOIN
        	cteAgentLevel al ON rtd.wAgentCodeIn = al.wLvlAgentCodeIn AND rtd.wYear + rtd.wMonth BETWEEN al.wEffectYearMth AND al.wExpireYearMth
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
            wSubRolling			=		lr.wLineRolling - lr.wSoleRolling,
            wCashRolling		=		rs.wCashRolling,
            wMarkerRolling		=		rs.wPeriodRolling - rs.wCashRolling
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
		DECLARE @sTtlRatio AS NUMERIC(18,4)
		DECLARE @sTtlCashRatio AS NUMERIC(18,4)
        
		IF ((SELECT COUNT(*) FROM #tmpRoll) > 0) BEGIN 
			SELECT 
				@sTtlRatio = SUM(erdr.wRollRatio),
				@sTtlCashRatio = SUM(CASE WHEN erdr.wRollTypeCode = 'C' THEN erdr.wRollRatio ELSE 0 END)
			FROM 
				eRollTran er  
			INNER JOIN 
				eRollTranDtl erd on er.RowID = erd.wTranNo
			INNER JOIN 
				eRollTranDtlRatio erdr on erd.RowID = erdr.wReferRID
			WHERE 
				erd.wAgentCodeIn = @pAgentCodeIn 
			And 
				(wYear + wMonth <= @pTYearMth and wYear + wMonth >= @pFYearMth) 
			GROUP BY erd.wAgentCodeIn 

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
			
			),
			cteOperateCount AS (
				SELECT 
					wNOR		= CASE WHEN ISNULL(wOperateType,'') = '' THEN COUNT(*) ELSE 0 END   ,
					wEXOP		= CASE WHEN ISNULL(wOperateType,'') = 'EXOP' THEN COUNT(*) ELSE 0 END ,
					wOP			= CASE WHEN ISNULL(wOperateType,'') = 'OP' THEN COUNT(*) ELSE 0 END 
				FROM 
					cteOperate 
				GROUP BY 
					wOperateType
			),
			cteOperateCountSum AS (
				SELECT 
					wNOR = SUM(wNOR),
					wEXOP = SUM(wEXOP),
					wOP = SUM(wOP) 
				FROM cteOperateCount 
			)

			SELECT 
				@sNor = wNOR,
				@sExop = wEXOP,
				@sOp = wOP
			FROM cteOperateCountSum
			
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
				wSubRolling			=		SUM(wRolling * ISNULL(wFxRate,1)),
				wCashRolling		=		CAST(0  AS NUMERIC(22,4)),
				wMarkerRolling		=		CAST(0  AS NUMERIC(22,4))
			FROM
				eRollTranDtl erd
			INNER JOIN
				mAgentLevel ml on erd.wAgentCodeIn = ml.wAgentCodeIn
			WHERE 
				erd.wAgentCodeIn != @pAgentCodeIn 
			And 
				(wYear + wMonth <= @pTYearMth and wYear + wMonth >= @pFYearMth)
			And
				ml.wLvlAgentCodeIn = @pAgentCodeIn and wExpireYearMth = ''
			GROUP BY
				ml.wLvlAgentCodeIn
		
		END 
END



GO
