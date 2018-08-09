SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec [spqGetCounterRollingRollTran] 10 ,'', '1000280357'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [dbo].[spqGetCounterRollingRollTran]
(
	@pCompNo			INT,
    @pLineGrp			NVARCHAR(10),
	@pTranNo			VARCHAR(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;

	--- for edmx
	/*
	SELECT
		rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
		rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
	    a.wAgentCode, a.wCName, a.wAgentCode_Display,
		a.wLineGrp, a.wType AS wAgentType, a.wSort1, a.wSort2, a.wSort3,
	    CAST('' AS NVARCHAR) AS wRefNo ,CAST('' AS NVARCHAR) AS wOperateRefNo,CAST('' AS NVARCHAR) AS wForeignRefNo,CAST('' AS NVARCHAR) AS wBPlayRefNo,
		rt.wTableType, rt.wShowType, rt.wPlayType,rt.wTelbSessionID
	FROM
		eRollTran rt (nolock)
    INNER JOIN
    	mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
	RETURN
	--*/
	
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------


	CREATE TABLE #sExAgentList (
		wAgentCodeIn	VARCHAR(14)
        PRIMARY KEY (wAgentCodeIn)
	)
	INSERT INTO #sExAgentList(wAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);
    
    SELECT wTranNo INTO #sFilterTranNo FROM eRollTran WITH (NOLOCK) 
	WHERE wCompNo = @pCompNo 
	GROUP BY wTranNo
/*
	;WITH cteTempOperateRefNo AS (
		Select Main.wTranNo,
			Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1) As [wOperateRefNo]
		From(Select distinct ST2.wTranNo, 
           (Select ST1.wOperateTranRefNo + ',' AS [text()]
            From dbo.eRollTranDtlOperate ST1
            Where ST1.wTranNo = ST2.wTranNo
            ORDER BY ST1.wTranNo
            For XML PATH ('')) [wOperateRefNo]
	     From dbo.eRollTranDtlOperate ST2 INNER JOIN #sFilterTranNo fil ON ST2.wTranNo = fil.wTranNo) [Main]
	),
	cteTempForeignRefNo AS (
		Select Main.wTranNo,
			Left(Main.[wForeignRefNo],Len(Main.[wForeignRefNo])-1) As [wForeignRefNo]
		From(Select distinct ST2.wTranNo, 
           (Select ST1.wForeignTranRefNo + ',' AS [text()]
            From dbo.eRollTranDtlForeign ST1
            Where ST1.wTranNo = ST2.wTranNo
            ORDER BY ST1.wTranNo
            For XML PATH ('')) [wForeignRefNo]
	     From dbo.eRollTranDtlForeign ST2 INNER JOIN #sFilterTranNo fil ON ST2.wTranNo = fil.wTranNo) [Main]
	),
	cteTempBPlayRefNo AS (
		Select Main.wTranNo,
			Left(Main.[wBPlayRefNo],Len(Main.[wBPlayRefNo])-1) As [wBPlayRefNo]
		From(Select distinct ST2.wTranNo, 
           (Select ST1.wBPlayTranRefNo + ',' AS [text()]
            From dbo.eRollTranDtlBPlay ST1
            Where ST1.wTranNo = ST2.wTranNo
            ORDER BY ST1.wTranNo
            For XML PATH ('')) [wBPlayRefNo]
	     From dbo.eRollTranDtlBPlay ST2 INNER JOIN #sFilterTranNo fil ON ST2.wTranNo = fil.wTranNo) [Main]
	),
	cteTempMergerRefNo AS (
		Select  
			ISNULL(ISNULL(ctefor.wTranNo,cteopr.wTranNo),ctebpr.wTranNo) AS wTranNo, 
			CASE WHEN 
				cteopr.wTranNo IS NULL  
			THEN '' 
			ELSE  
				cteopr.wOperateRefNo  + 
					CASE WHEN 
						ctefor.wTranNo IS NULL 
					THEN '' 
					ELSE  ',' 
					END 
			END   + 
			CASE WHEN ctefor.wTranNo IS NULL  
			THEN '' 
			ELSE  ctefor.wForeignRefNo   
			END
			+ 
			CASE WHEN ctebpr.wTranNo IS NULL  
			THEN '' 
			ELSE  ctebpr.wBPlayRefNo   
			END as wRefNo     
		From 
			cteTempForeignRefNo ctefor  
		Full outer JOIN 
		cteTempOperateRefNo cteopr 
			on ctefor.wTranNo = cteopr.wTranNo
		Full outer JOIN
		cteTempBPlayRefNo ctebpr
			on ctebpr.wTranNo = ctefor.wTranNo
	)
*/
	
	IF (ISNULL(@pTranNo, '-1') = '-1')
	BEGIN
		SELECT
			rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
			rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
			a.wAgentCode, a.wCName, a.wAgentCode_Display,
			a.wLineGrp, a.wType AS wAgentType, a.wSort1, a.wSort2, a.wSort3,
			--wRefNo= ISNULL(mRefNo.wRefNo, ''),
			wRefNo = CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN '' ELSE rt.wRefNoOperate + ',' END + 
        			 CASE WHEN ISNULL(rt.wRefNoForeign, '') = '' THEN '' ELSE rt.wRefNoForeign + ',' END + 
					 ISNULL(rt.wRefNoBPlay, ''),
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			/*
			wOperateRefNo = ISNULL(opRefNo.wOperateRefNo, ''), 
			wForeignRefNo = ISNULL(foRefNo.wForeignRefNo, ''),
			wBPlayRefNo = ISNULL(wBPlayRefNo,''),
			*/
			rt.wTableType, 
			rt.wShowType,
			rt.wPlayType,
			rt.wTelbSessionID
		FROM
			eRollTran rt (nolock)
		INNER JOIN
    		mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
	/*
		LEFT JOIN
			cteTempOperateRefNo opRefNo ON rt.wTranNo = opRefNo.wTranNo
		LEFT JOIN
			cteTempForeignRefNo foRefNo ON rt.wTranNo = foRefNo.wTranNo
		LEFT JOIN
			cteTempBPlayRefNo bpRefNo ON rt.wTranNo = bpRefNo.wTranNo
		LEFT JOIN
			cteTempMergerRefNo mRefNo ON rt.wTranNo = mRefNo.wTranNo
	*/
		WHERE
    		rt.wCompNo = @pCompNo
		AND
			((@pLineGrp = '' AND NOT EXISTS (SELECT 1 FROM #sExAgentList WHERE wAgentCodeIn=aLineGrp.wAgentCodeIn)) OR aLineGrp.wLineGrp = @pLineGrp  OR aLineGrp.wViewGrp = @pLineGrp)
		AND
    		rt.wStatus = 'O'

	END
	ELSE -- get by tranNo
	BEGIN
		SELECT
			rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
			rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
			a.wAgentCode, a.wCName, a.wAgentCode_Display,
			a.wLineGrp, a.wType AS wAgentType, a.wSort1, a.wSort2, a.wSort3,
			wRefNo = CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN '' ELSE rt.wRefNoOperate + ',' END + 
        			 CASE WHEN ISNULL(rt.wRefNoForeign, '') = '' THEN '' ELSE rt.wRefNoForeign + ',' END + 
					 ISNULL(rt.wRefNoBPlay, ''),
			wOperateRefNo = rt.wRefNoOperate,
			wForeignRefNo = rt.wRefNoForeign,
			wBPlayRefNo = rt.wRefNoBPlay,
			rt.wTableType, 
			rt.wShowType,
			rt.wPlayType,
			rt.wTelbSessionID
		FROM
			eRollTran rt (nolock)
		INNER JOIN
    		mAgent aLineGrp WITH (NOLOCK) ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		LEFT JOIN
			mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn-- AND a.wStatus='A'
		WHERE
    		rt.wTranNo = @pTranNo
	END
	IF OBJECT_ID('tempdb..#sExAgentList') IS NOT NULL
		DROP TABLE #sExAgentList
END



GO
