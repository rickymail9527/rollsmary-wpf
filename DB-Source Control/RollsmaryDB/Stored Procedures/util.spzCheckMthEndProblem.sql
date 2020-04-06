SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckMthEndProblem]
(
	/*		
		-- Preview
		exec util.spzCheckMthEndProblem '201602', 'N'
		
		-- Process
		exec util.spzCheckMthEndProblem '201602', 'Y'
		CheckLst

		1.  Check eRollTran 無阻 BPlayRefNo 但eRollTranDtlBplay 有 and Update 番
		2.  Check eRollTran 有 BPlayRefNo 但eRollTranDtlBplay 無 and Insert 番
		3.  Check BPlay誇月 結萛不是最後一個月問題
		4.  eRollingFxRateProblem
		5.  eRollTranDtlRato Rato Not Match eRollTranDtl
		6.  rolling join commission setting missing
		7.  佣金設定轉碼類型不符五種
		8.  agentlevel, settleitemset, settleitemlevel effectyearmth current period not found
		9.  正/負 rolling group by type , see if any have 負, but no 正 or 負 >正
		10. 澳洲, 韓國 本地現金, 找出同一張轉碼卡會否有兩種的設定
		11. B數單Missing MTHCOMM Record
		12. B單 currency 同 Rolling Not Match (韓人一定唔match)
		13. mAgentLevel 同 eSettleItemSetLevel Not Match
		14. BX BPlay hasn't eBPlayTranSettle.wType = 'MTHCOMM'
		15. B Commission Rate not as expected
		16. Month end excluded account, normally has rolling
		17. Data Check - 佣金設定表GroupBy count>1 And wExpireYearMth <wEffectYearMth

		2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
	*/
	@pYearMth AS VARCHAR(6),
	@pUpdate AS VARCHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT OFF;
	SET XACT_ABORT ON;  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    
    DECLARE
    	@sNextYearMth AS VARCHAR(6),
        @sNumberOfCommissionType AS INT = 5,
        @sNow AS DATETIME2
    
	SET @sNextYearMth = dbo.fnAddYearMth(@pYearMth, 1);
    SET @sNow = dbo.fnUTC8Now();

	--

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1),
				@sUseArchSettleItemSetLevel VARCHAR(1);

		SET @sTable = 'eSettleItemSet';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleItemSetLevel';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSetLevel OUTPUT;	--varchar(1)

	--SELECT * FROM dbo.mRollCombo
	----------------------------------------------------------------------------
    -- 1, Data Consistancy Check - eRollTran.wRefNoBPlay & eRollTranDtlBplay, eRollTran.wRefNoBPlay empty, eRollTranDtlBplay something
    ----------------------------------------------------------------------------
	SELECT 
    	[1, eRollTran.wBPlayRefNo inconsist with eRollTranDtlBPlay] = '',er.wTranNo,erdb.wBPlayTranRefNo 
	FROM 
		dbo.eRollTran er 
	LEFT JOIN 
    	dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo
	WHERE 
    	ISNULL(er.wShowType,'') != '' AND ISNULL(er.wSettleInstantTranNo,'') ='' 
    AND 
    	er.wRefNoBPlay != ISNULL(erdb.wBPlayTranRefNo, '') AND er.wPeriodCodeIn LIKE '%' + @pYearMth +'%'
    AND
    	er.wRefNoBPlay = ''
    
	IF @@ROWCOUNT > 0 AND @pUpdate  = 'Y' BEGIN
		UPDATE 
        	er 
        SET 
        	er.wRefNoBPlay = erdb.wBPlayTranRefNo 
        FROM 
        	dbo.eRollTran er 
		LEFT JOIN 
        	dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo
		WHERE 
        	ISNULL(er.wShowType,'') != '' 
        AND 
        	er.wRefNoBPlay != ISNULL(erdb.wBPlayTranRefNo, '') 
        AND
        	er.wRefNoBPlay = ''
        AND 
        	ISNULL(er.wSettleInstantTranNo,'') ='' 
        AND 
        	er.wPeriodCodeIn LIKE '%' + @pYearMth +'%'
	END 
	----------------------------------------------------------------------------
    -- END 1, Data Consistancy Check - eRollTran.wRefNoBPlay & eRollTranDtlBplay, eRollTran.wRefNoBPlay empty, eRollTranDtlBplay something
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 2, Data Consistancy Check - eRollTran.wRefNoBPlay & eRollTranDtlBplay, eRollTran.wRefNoBPlay something, eRollTranDtlBplay missing
	----------------------------------------------------------------------------
	SELECT 
    	er.wTranNo, er.wRefNoBPlay
    INTO
    	#sRollTranDtlBPlayMissingRec
	FROM 
    	dbo.eRollTran er 
	LEFT JOIN 
    	dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo
	WHERE 
		ISNULL(er.wShowType,'') != '' AND erdb.RowID IS NULL
    AND 
    	er.wRefNoBPlay !='' AND ISNULL(er.wSettleInstantTranNo,'') = ''
    AND 
    	er.wPeriodCodeIn LIKE '%' + @pYearMth +'%'

	SELECT [2, eRollTranDtlBplay Missing Record] = '', * FROM #sRollTranDtlBPlayMissingRec
    
	IF @@ROWCOUNT > 0 AND @pUpdate = 'Y' BEGIN
		INSERT INTO dbo.eRollTranDtlBPlay
			 ( wTranNo ,
			   wReferRID ,
			   wBPlayTranRefNo ,
			   wBPlayTranDtlRID ,
			   wUpdBy ,
			   wUpdDt
			 )
		SELECT 
        	er.wTranNo, erd.RowID AS wReferRID, er.wRefNoBPlay AS wBPlayTranRefNo, ebpd.RowID AS wBPlayTranDtlRID,
            erd.wUpdBy, erd.wUpdDt 
		FROM 
			dbo.eRollTran er 
        INNER JOIN 
        	dbo.eRollTranDtl erd ON er.wTranNo = erd.wTranNo 
		INNER JOIN 
			dbo.eBPlayTran ebp ON ebp.wRefNo = er.wRefNoBPlay
		INNER JOIN 
			dbo.eBPlayTranDtl ebpd ON ebp.RowID = ebpd.wBPlayTranRID
        INNER JOIN
        	#sRollTranDtlBPlayMissingRec tmp ON ebp.wRefNo = tmp.wRefNoBPlay
		WHERE   
			erd.wSeqNo = 1 AND ebpd.wSeqNo = 1
            
	 END
     DROP TABLE #sRollTranDtlBPlayMissingRec
	----------------------------------------------------------------------------
	-- END 2, Data Consistancy Check - eRollTran.wRefNoBPlay & eRollTranDtlBplay, eRollTran.wRefNoBPlay something, eRollTranDtlBplay missing
	----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 3, Data Consistancy Check - BPlay跨月 結萛不是最後一個月問題
	----------------------------------------------------------------------------
		SELECT [3, BPlay跨月 結萛不是最後一個月問題] = '',bps.wRefNo,bps.wRollTranYearMth,rdd.wYearMth
		From 
			dbo.eBPlayTranSettle bps
		inner join 
			dbo.eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
		inner join 
			dbo.eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
		inner join 
			dbo.eRollTran rt on rt.wTranNo = rd.wTranNo
		INNER JOIN 
			(SELECT wTranNo,MAX(wYear+wMonth) AS wYearMth FROM dbo.eRollTranDtl  GROUP BY wTranNo)rdd ON rt.wTranNo = rdd.wTranNo
		Where 
			(bps.wRollTranYearMth =@pYearMth OR bps.wRollTranYearMth = @sNextYearMth)
		AND 
			ISNULL(bps.wSettleInstantTranNo,'') =''
		AND 
			bps.wType='MTHCOMM'
		And 
			((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
		AND 
			bps.wRollTranYearMth != rdd.wYearMth
		GROUP by bps.wRefNo,bps.wRollTranYearMth,rdd.wYearMth
	----------------------------------------------------------------------------
	-- END 3, Data Consistancy Check - BPlay跨月 結萛不是最後一個月問題
	----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 4, Data Consistancy Check - eRollTranDtl FxRate
	----------------------------------------------------------------------------
	SELECT [4, eRollTranDtl.wFxRate Problem] = '',rd.wTranNo,rd.wFxRate,cur.wFxRate 
	FROM 
		dbo.eRollTranDtl rd 
	INNER JOIN 
		dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') cur ON rd.wCurrCode = cur.wCurr
	WHERE rd.wFxRate != cur.wFxRate AND rd.wYear + rd.wMonth = @pYearMth

	IF @@ROWCOUNT > 0 AND @pUpdate = 'Y' BEGIN
		DECLARE @sContext_info varbinary(128)
		set @sContext_info = cast(N'skipTableLog' as varbinary(128))
		set Context_info @sContext_info

		UPDATE 
        	rd 
        SET 
        	rd.wFxRate = cur.wFxRate,
            rd.wRollingHKD = rd.wRolling * cur.wFxRate * rd.wFxRateChip 
		FROM 
        	dbo.eRollTranDtl rd 
        INNER JOIN 
			dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') cur ON rd.wCurrCode = cur.wCurr
		WHERE 
        	rd.wFxRate != cur.wFxRate AND rd.wYear + rd.wMonth = @pYearMth
        
		SET @sContext_info = cast(N'' as varbinary(128))
		SET Context_info @sContext_info
	END
	----------------------------------------------------------------------------
	-- END 4, Data Consistancy Check - eRollTranDtl FxRate
	----------------------------------------------------------------------------
    
	----------------------------------------------------------------------------
	-- 5, Data Consistancy Check - eRollTranDtl vs eRollTranDtlRatio
	----------------------------------------------------------------------------
		SELECT [5, eRollTranDtlRato Rato Not Match eRollTranDtl] = '',rd.RowID,rd.wTranNo, rd.wRolling, erdr.wRolling AS wRollRatioSum 
		FROM 
			dbo.eRollTranDtl rd 
		INNER JOIN 
			(SELECT wReferRID,SUM(wRollRatio) AS wRolling FROM dbo.eRollTranDtlRatio GROUP BY wReferRID) erdr
		ON rd.RowID = erdr.wReferRID
		WHERE  
			rd.wYear + rd.wMonth = @pYearMth AND erdr.wRolling != rd.wRolling
	----------------------------------------------------------------------------
	-- END 5, Data Consistancy Check - eRollTranDtl vs eRollTranDtlRatio
	----------------------------------------------------------------------------
    

	----------------------------------------------------------------------------
	-- 6, Data Consistancy Check - rolling join commission setting missing
	----------------------------------------------------------------------------
		;WITH cteRollTranData AS (
			SELECT rt.wAgentCodeIn, rt.wCompNo, rt.wChipCode, rt.wCurrCode, ISNULL(rt.wPlayType,'') AS wPlayType
			FROM dbo.eRollTran rt
			INNER JOIN dbo.eRollTranDtl rtd
				ON rtd.wTranNo = rt.wTranNo
			WHERE
				rtd.wYear+rtd.wMonth = @pYearMth
			GROUP BY 
				rt.wAgentCodeIn, rt.wCompNo, rt.wChipCode, rt.wCurrCode, ISNULL(rt.wPlayType,'')
		), 
		cteSettleItemSetData AS (
			SELECT  
        		v.wAgentCodeIn, v.wCompNo, v.wChipCode, v.wCurrCode, ISNULL(v.wPlayType,'')AS wPlayType
			FROM 
				dbo.eSettleItemSet v
			Where 
				(v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
			AND 
				v.wType = 'I'
			GROUP BY 
        		v.wAgentCodeIn, v.wCompNo, v.wChipCode, v.wCurrCode, ISNULL(v.wPlayType,'')
		)
		SELECT 
			[6, Data Consistancy Check - Commission setting missing] = '',
			crtd.wAgentCodeIn, crtd.wCompNo, crtd.wChipCode, crtd.wCurrCode, crtd.wPlayType,
			[Desc] = '<- RollTran | SettleItemSet ->',
			csid.wAgentCodeIn, csid.wCompNo, csid.wChipCode, csid.wCurrCode, csid.wPlayType
		FROM cteRollTranData crtd
		LEFT JOIN cteSettleItemSetData csid 
			ON csid.wAgentCodeIn = crtd.wAgentCodeIn
			AND csid.wChipCode = crtd.wChipCode
			AND csid.wCurrCode = crtd.wCurrCode
			AND csid.wPlayType = crtd.wPlayType
			AND csid.wCompNo = crtd.wCompNo
		WHERE 
			crtd.wAgentCodeIn IS NULL
	----------------------------------------------------------------------------
	-- END 6, Data Consistancy Check - rolling join commission setting missing
	----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 7, Data Consistancy Check - eSettleItemSet have all 5 types
	----------------------------------------------------------------------------
		;WITH cteAllSettleItemSet AS (
		  SELECT wCompNo, wAgentCodeIn, wRollTypeCode, wPlayType, wCageCodeIn,
		  wChipCode, wType, wCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp 
		  FROM dbo.eSettleItemSet AS esis
		  UNION ALL
		  SELECT wCompNo, wAgentCodeIn, wRollTypeCode, wPlayType, wCageCodeIn,
		  wChipCode, wType, wCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp
		  FROM arch.vwSettleItemSet AS vsis WHERE @sUseArchSettleItemSet = 'Y'
	     )
		SELECT  
        	[7, 佣金設定轉碼類型不符五種] = '',v.wCompNo,v.wCageCodeIn,v.wChipCode,v.wCurrCode,ISNULL(v.wPlayType,''),v.wAgentCodeIn,COUNT(*) 
		FROM 
			cteAllSettleItemSet v
		Where 
			(v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
		AND 
			v.wType = 'I'
		GROUP BY 
        	v.wCompNo,v.wCageCodeIn,v.wChipCode,v.wCurrCode,ISNULL(v.wPlayType,''),v.wAgentCodeIn
		HAVING 
        	COUNT(*) != @sNumberOfCommissionType
	----------------------------------------------------------------------------
	-- END 7, Data Consistancy Check - eSettleItemSet have all 5 types
	----------------------------------------------------------------------------


	----------------------------------------------------------------------------
	-- 8, Data Consistancy Check - agentlevel, settleitemset, settleitemlevel effectyearmth current period not found
	----------------------------------------------------------------------------
		;WITH cteAgentLevel AS (
			SELECT al.wAgentCodeIn, al.wEffectYearMth, al.wExpireYearMth FROM dbo.mAgentLevel al
			WHERE 
				al.wEffectYearMth > @pYearMth
				OR al.wExpireYearMth > @pYearMth
			GROUP BY al.wAgentCodeIn, al.wEffectYearMth, al.wExpireYearMth)
		,
		cteSettleItemSetLevel AS (
			SELECT sisl.wAgentCodeIn, sisl.wEffectYearMth, sisl.wExpireYearMth FROM dbo.eSettleItemSetLevel sisl
			WHERE 
				sisl.wEffectYearMth > @pYearMth
				OR sisl.wExpireYearMth > @pYearMth
			GROUP BY sisl.wAgentCodeIn, sisl.wEffectYearMth, sisl.wExpireYearMth)
		,
		cteSettleItemSet AS (
			SELECT sis.wAgentCodeIn, sis.wEffectYearMth, sis.wExpireYearMth FROM dbo.eSettleItemSet sis
			WHERE 
				sis.wEffectYearMth > @pYearMth
				OR sis.wExpireYearMth > @pYearMth
			GROUP BY sis.wAgentCodeIn, sis.wEffectYearMth, sis.wExpireYearMth)
		SELECT 
			[8, Data Consistancy Check - Period problem] = '',
			ISNULL(cal.wAgentCodeIn, ISNULL(csil.wAgentCodeIn, csis.wAgentCodeIn)) AS wAgentCodeIn,
			'mAgentLevel --> ',
			cal.wEffectYearMth,
			cal.wExpireYearMth,
			'eSettleItemSetLevel --> ',
			csil.wEffectYearMth,
			csil.wExpireYearMth,
			'eSettleItemSet --> ',
			csis.wEffectYearMth,
			csis.wExpireYearMth
		FROM cteAgentLevel cal
		FULL OUTER JOIN cteSettleItemSetLevel csil
			ON csil.wAgentCodeIn = cal.wAgentCodeIn
		FULL OUTER JOIN cteSettleItemSet csis
			ON csis.wAgentCodeIn = cal.wAgentCodeIn
	----------------------------------------------------------------------------
	-- END 8, Data Consistancy Check - agentlevel, settleitemset, settleitemlevel effectyearmth current period not found
	----------------------------------------------------------------------------
    

	----------------------------------------------------------------------------
	-- 9, Data Consistancy Check - 正/負 rolling Problem
	----------------------------------------------------------------------------
		SELECT 
			[9, 正/負 rolling Problem] = '',
			rtd.wCompNo, 
			rtd.wAgentCodeIn, 
			rtdr.wRollTypeCode, 
			SUM(CASE WHEN ISNULL(rtd.wIsLocalCapital, 'N') = 'N' then rtdr.wRollRatio ELSE 0 END) AS wRolling_N,
			SUM(CASE WHEN ISNULL(rtd.wIsLocalCapital, 'N') = 'Y' then rtdr.wRollRatio ELSE 0 END) AS wRolling_Y
		FROM dbo.eRollTranDtl rtd
		INNER JOIN dbo.eRollTranDtlRatio rtdr
			ON rtdr.wReferRID = rtd.RowID
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = rtd.wTranNo
		WHERE 
			rtd.wYear + rtd.wMonth = @pYearMth
		GROUP BY 
			rtd.wCompNo, 
			rtd.wAgentCodeIn, 
			rtdr.wRollTypeCode,
			ISNULL(ert.wTableType, ''),
			ISNULL(ert.wPlayType, ''),
			ert.wChipCode,
			ert.wCurrCode,
			ISNULL(ert.wCustType, 'N'),
			ISNULL(ert.wShowType, '')			
		HAVING 
			(SUM(CASE WHEN ISNULL(rtd.wIsLocalCapital, 'N') = 'N' then rtdr.wRollRatio ELSE 0 END) < 0
			or SUM(CASE WHEN ISNULL(rtd.wIsLocalCapital, 'N') = 'Y' then rtdr.wRollRatio ELSE 0 END) < 0)
		ORDER BY rtd.wAgentCodeIn
	----------------------------------------------------------------------------
	-- END 9, Data Consistancy Check - 正/負 rolling Problem
	----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 10, Data Consistancy Check - 一張轉碼卡有多於一個 wIsLocalCapital 數值
	----------------------------------------------------------------------------
		;WITH cteTranNo AS (
			SELECT
				rtd.wTranNo
        	FROM
        		dbo.eRollTranDtl rtd (NOLOCK)
	        WHERE
		        rtd.wYear + rtd.wMonth = @pYearMth
        	GROUP BY
        		rtd.wTranNo
			HAVING
				COUNT(DISTINCT rtd.wIsLocalCapital) > 1
        )
        
		SELECT 
        	[10, Data Consistancy Check - 一張轉碼卡有多於一個 wIsLocalCapital 數值] = '', * 
		FROM 
			dbo.eRollTranDtl rtd
        INNER JOIN
        	cteTranNo fil ON rtd.wTranNo = fil.wTranNo
	----------------------------------------------------------------------------
	-- END 10, Data Consistancy Check - 一張轉碼卡有多於一個 wIsLocalCapital 數值
	----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	-- 11, Data Consistancy Check - B單 Missing MTHCOMM Record
	---------------------------------------------------------------------------- 
    	;WITH cteRefNo AS (
        	SELECT wRefNo FROM dbo.eBPlayTranSettle WHERE wRollTranYearMth = @pYearMth GROUP BY wRefNo
        ), cteCustType AS (
        	SELECT wCustType, wBPlayTranRID FROM dbo.eBPlayTranDtl GROUP BY wCustType, wBPlayTranRID
        )
		SELECT 
        	[11, Data Consistancy Check - B單 Missing MTHCOMM Record] = '' , ebplay.wRefNo,ebplay.wCompNo 
		FROM 
			dbo.eBPlayTran ebplay 
        INNER JOIN
        	cteRefNo fil ON ebplay.wRefNo = fil.wRefNo 
		INNER JOIN 
			cteCustType bd ON ebplay.RowID = bd.wBPlayTranRID
		LEFT JOIN 
			dbo.eBPlayTranAgent bplaya ON ebplay.RowID = bplaya.wBPlayTranRID AND bplaya.wParticipantName = '' AND bplaya.wAgentCodeIn = ebplay.wAgentCodeIn
		LEFT JOIN 
			dbo.eBPlayTranSettle bplaySettle ON bplaySettle.wRefNo = ebplay.wRefNo AND bplaySettle.wType = 'MTHCOMM'
		WHERE 
			(ebplay.wCompNo IN  ('30','33','34','36','37') OR (bplaya.wRatio + bplaya.wShareRatio = 0) OR (ISNULL(ebplay.wForeignType,'N') = 'Y' AND bd.wCustType = 'N')   )
		AND  
			ebplay.wCompCommRate > 0
		AND 
			bplaySettle.wRefNo IS NULL
	----------------------------------------------------------------------------
	-- END 11, Data Consistancy Check - B單 Missing MTHCOMM Record
	---------------------------------------------------------------------------- 

	----------------------------------------------------------------------------
	-- 12, Data Consistancy Check - B單貨幣跟eRollTranDtl不一樣
	---------------------------------------------------------------------------- 
		SELECT 
        	[12, B單 currency 同 Rolling Not Match (韓人一定唔match)] = '' ,es.wBPlayAgentCodeIn, es.wRefNo
		FROM
			dbo.eBPlayTranSettle es 
		INNER JOIN 
        	dbo.eRollTran er ON es.wRefNo = er.wRefNoBPlay
		INNER JOIN 
        	dbo.eRollTranDtl erd ON er.wTranNo = erd.wTranNo 
		WHERE 
			es.wRollTranYearMth = @pYearMth
		AND 
			es.wType = 'MTHCOMM'
		AND 
			es.wSettleCurrCode != erd.wCurrCode
	----------------------------------------------------------------------------
	-- END 12, Data Consistancy Check - B單貨幣跟eRollTranDtl不一樣
	---------------------------------------------------------------------------- 
    
	----------------------------------------------------------------------------
	-- 13, Data Consistancy Check - mAgentLevel & eSettleItemSetLevel Not Match
	----------------------------------------------------------------------------
    ;WITH cteAllSettleItemSetLevel AS (
	   SELECT wAgentCodeIn, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth, wAgentLevel FROM dbo.eSettleItemSetLevel AS esisl
	   UNION ALL
	   SELECT wAgentCodeIn, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth, wAgentLevel FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArchSettleItemSetLevel = 'Y'
    ), cteAgentLevel AS (
		SELECT 
        	v.wAgentCodeIn, v.wLvlAgentCodeIn 
        FROM 
        	dbo.mAgentLevel v 
        WHERE 
			v.wEffectYearMth <= @pYearMth 
        AND 
        	(v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		AND 
        	v.wAgentLevel >= 3
        GROUP BY
        	v.wAgentCodeIn, v.wLvlAgentCodeIn 
    ), cteSettleAgentLevel AS (
		SELECT 
        	v.wAgentCodeIn, v.wLvlAgentCodeIn 
        FROM 
        	cteAllSettleItemSetLevel v 
        WHERE 
			v.wEffectYearMth <= @pYearMth 
        AND 
        	(v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
        AND 
        	v.wAgentLevel BETWEEN 3 AND 98
        GROUP BY
        	v.wAgentCodeIn, v.wLvlAgentCodeIn 
    )
    
	SELECT 
		[13, Data Consistancy Check - mAgentLevel & eSettleItemSetLevel Not Match] = '',
		al.*, a.wAgentCode_Display, a.wCName, a.wType, a.wStatus, 
		[Desc] = '<- mAgentLevel ||| eSettleItemSetLevel ->',
		sal.*, sa.wAgentCode_Display, sa.wCName, sa.wType, sa.wStatus
	FROM
		cteAgentLevel AS al
	FULL OUTER JOIN
		cteSettleAgentLevel AS sal ON al.wAgentCodeIn = sal.wAgentCodeIn AND al.wLvlAgentCodeIn = sal.wLvlAgentCodeIn
	LEFT JOIN
		dbo.mAgent a ON al.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.mCompanyLineGrp clg ON clg.wLineGrp = a.wLineGrp AND clg.wExpireYearMth = ''
	LEFT JOIN
		dbo.mAgent sa ON sal.wAgentCodeIn = sa.wAgentCodeIn
	LEFT JOIN
		dbo.mCompanyLineGrp sclg ON sclg.wLineGrp = sa.wLineGrp AND sclg.wExpireYearMth = ''
	WHERE
		(al.wAgentCodeIn is null OR sal.wAgentCodeIn IS NULL)
	AND
		(
			(al.wAgentCodeIn IS NOT NULL AND clg.wLineGrp IS NULL)
		OR
			(sal.wAgentCodeIn IS NOT NULL AND sclg.wLineGrp IS NULL)
		)
	ORDER BY
		sal.wAgentCodeIn, sal.wLvlAgentCodeIn, al.wAgentCodeIn, al.wLvlAgentCodeIn
        
	----------------------------------------------------------------------------
	-- END 13, Data Consistancy Check - mAgentLevel & eSettleItemSetLevel Not Match
	----------------------------------------------------------------------------  
    
	----------------------------------------------------------------------------
	-- 14, Data Consistancy Check - BX BPlay hasn't eBPlayTranSettle.wType = 'MTHCOMM'
	----------------------------------------------------------------------------
	;WITH cteBPlayRefNo AS (
		SELECT 
			rt.wRefNoBPlay, wRolling = SUM(rtd.wRolling)
		FROM
			dbo.eRollTran rt
		INNER JOIN
			dbo.eRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
		WHERE
			rtd.wYear + rtd.wMonth = @pYearMth
		AND
			ISNULL(rt.wShowType, '') = 'BX'
		GROUP BY
			rt.wRefNoBPlay
		HAVING
			SUM(rtd.wRolling) > 0
	)
	
	SELECT
		[14, Data Consistancy Check - BX BPlay hasn't eBPlayTranSettle.wType = 'MTHCOMM'] = '',
		ebp.wRefNo, wRolling = SUM(fil.wRolling), wCount = COUNT(*), wHasMTHCOMM = SUM(CASE WHEN ebp.wType = 'MTHCOMM' THEN 1 ELSE 0 END)
	FROM 
		dbo.eBPlayTranSettle ebp 
	INNER JOIN
		cteBPlayRefNo fil ON ebp.wRefNo = fil.wRefNoBPlay
	WHERE 
		ebp.wCommRate > 0
	GROUP BY
		ebp.wRefNo
	HAVING
		COUNT(*) > 0
	AND
		SUM(CASE WHEN ebp.wType = 'MTHCOMM' THEN 1 ELSE 0 END) = 0
	----------------------------------------------------------------------------
	-- END 14, Data Consistancy Check - BX BPlay hasn't eBPlayTranSettle.wType = 'MTHCOMM'
	----------------------------------------------------------------------------
            
	----------------------------------------------------------------------------
	-- 15, Data Check - B Commission Rate not as expected
	----------------------------------------------------------------------------
    SELECT
    	[15, Data Check - B Commission Rate not as expected] = '',
    	bt.wRefNo, bt.wIsSecretPlay,bt.wCompCommRate, dtl.wDrinkRate
		,' >> '
		,(bs.wCommRate + CASE WHEN bt.wIsSecretPlay = 'Y' THEN bs.wConsumeRate ELSE 0 END) AS wRealCommRate
		,' >> '
		,bs.wCommRate ,bs.wConsumeRate
	FROM 
    	dbo.eBPlayTran bt
    INNER JOIN 
    	dbo.eBPlayTranDtl dtl ON bt.RowID = dtl.wBPlayTranRID AND dtl.wSeqNo = bt.wLastSeqNo
    INNER JOIN 
    	dbo.eBPlayTranAgent ag ON bt.RowID = ag.wBPlayTranRID AND bt.wAgentCodeIn = ag.wAgentCodeIn
    LEFT JOIN 
    	dbo.mBPlaySet bs ON bt.wCompNo = bs.wCompNo
		    AND dtl.wCapitalType = bs.wCapitalType
		    AND dtl.wCustType = bs.wCustType
		    AND ag.wRatio = bs.wAgentRatio
		    AND dtl.wPlayType = bs.wPlayType
		    AND bt.wCurrCode = bs.wCurrCode
		    AND bt.wCurDateTime > bs.wEffectDate AND bt.wCurDateTime < ISNULL(bs.wExpireDate, @sNow)
			AND bs.wYearMth = @pYearMth
    WHERE 
    	bt.wDate >= CONCAT(@pYearMth, '01')
    AND 
    	bs.RowID IS NOT NULL
    AND 
    	(bs.wCommRate + CASE WHEN bt.wIsSecretPlay = 'Y' THEN bs.wConsumeRate ELSE 0 END) != bt.wCompCommRate
	----------------------------------------------------------------------------
	-- END 15, Data Check - B Commission Rate not as expected
	----------------------------------------------------------------------------
    
	----------------------------------------------------------------------------
	-- 16, Data Check - Month end excluded account, normally has rolling
	----------------------------------------------------------------------------
    	;WITH cteAgent AS (
			select 
            	wAgentCodeIn
            from 
            	dbo.mAgent 
            Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
				)
				And wType='AGENT'
        ), cteRollingSum AS (
        	SELECT
            	rtd.wAgentCodeIn, wRollingHKDSum = SUM(rtd.wRollingHKD)
            FROM
            	dbo.eRollTranDtl rtd
            INNER JOIN
            	cteAgent a ON rtd.wAgentCodeIn = a.wAgentCodeIn
            WHERE
            	rtd.wYear + rtd.wMonth = @pYearMth
			GROUP BY
				rtd.wAgentCodeIn          
        )
		SELECT 
        	[16, Data Check - Month end excluded account, normally has rolling] = '',
	        a.wAgentCodeIn, a.wAgentCode_Display, a.wCName, rtdSum.wRollingHKDSum
		FROM 
			cteRollingSum rtdSum
        INNER JOIN
        	dbo.mAgent a ON rtdSum.wAgentCodeIn = a.wAgentCodeIn
	----------------------------------------------------------------------------
	-- END 16, Data Check - Month end excluded account, normally has rolling
	----------------------------------------------------------------------------

	----------------------------------
	 -- 17, Data Check - 佣金設定表GroupBy count>1 And wExpireYearMth <wEffectYearMth
	 ----------------------------------------------------------------------------
    ;WITH cteAllSettleItemSet AS (
	   SELECT wCompNo, wAgentCodeIn, wRollTypeCode, wPlayType, wCageCodeIn,
        wChipCode, wType, wCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp 
	   FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT wCompNo, wAgentCodeIn, wRollTypeCode, wPlayType, wCageCodeIn,
        wChipCode, wType, wCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp
	   FROM arch.vwSettleItemSet AS vsis WHERE @sUseArchSettleItemSet = 'Y'
    )
    SELECT  
		[17. 佣金設定表 GroupBy count > 1] = '', 
		s.wCompNo, s.wAgentCodeIn, s.wRollTypeCode, s.wPlayType,
        s.wChipCode, s.wType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth, s.wLineGrp
    FROM cteAllSettleItemSet s
	WHERE s.wEffectYearMth <= @pYearMth
		AND 
			(s.wExpireYearMth >= @pYearMth 
			OR s.wExpireYearMth = '')
    GROUP BY s.wCompNo ,
			s.wCageCodeIn,
            s.wAgentCodeIn ,
            s.wRollTypeCode ,
            s.wPlayType ,
            s.wChipCode ,
            s.wType ,
            s.wCurrCode ,
            s.wEffectYearMth ,
            s.wExpireYearMth ,
            s.wLineGrp
    HAVING  COUNT(*) > 1;


    SELECT  
		[17. 佣金設定表 wExpireYearMth < wEffectYearMth] = '', 
		s.wCompNo, s.wAgentCodeIn, s.wRollTypeCode, s.wPlayType, s.wChipCode,
        s.wType, s.wCurrCode, s.wEffectYearMth, s.wExpireYearMth, s.wLineGrp
    FROM dbo.eSettleItemSet s
    WHERE s.wExpireYearMth != ''
          AND s.wExpireYearMth < s.wEffectYearMth
    ORDER BY s.wAgentCodeIn;
	 ----------------------------------------------------------------------------
	 -- END 17, Data Check - Month end excluded account, normally has rolling
	 ----------------------------------------------------------------------------
END
GO
