SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetFreezePenaltySummary]
    (
      /*	
		4.6 凍結罰息明細  WebAPI.UO
		exec ApiGet.SUN_GetFreezePenaltySummary '1000044632', 'HKD', 'A'
	*/@pAgentCodeIn VARCHAR(14) ,
      @pCurrCode VARCHAR(3) = '' ,
      @pShowType VARCHAR(1) = ''		-- 'A'= All, 'P'=Personal, 'S'=Sub-Agent
    )
AS
    BEGIN
        SET NOCOUNT ON;

	--dbml
	
 --       DECLARE @sRtnLst AS TABLE
 --           (
 --             wAgentCode NVARCHAR(40) ,
 --             wAgentCodeIn VARCHAR(14) ,
 --             wCName NVARCHAR(60) ,
 --             wIOUAgentCode NVARCHAR(40) ,
 --             wIOUAgentCodeIn VARCHAR(14) ,
 --             wIOUCName NVARCHAR(60) ,
 --             wRefNo VARCHAR(30) ,
	--		  wCurrCode_TT VARCHAR(50),
 --             wCurrCode VARCHAR(3) ,
 --             wNetFreezeAmt NUMERIC(18, 4) ,
 --             wNetFreezePenaltyAmt NUMERIC(18, 4)
 --           );
	--select * from  @sRtnLst
	--RETURN;
	
	CREATE TABLE #subAgentCodeIn (
		wAgentCodeIn	varchar(14), 
		wLvlAgentCodeIn VARCHAR(14)
	)

	DECLARE @sYearMth varchar(6), @sCutOffDate datetime
	Set @sCutOffDate = CONVERT(date, Getdate())
	SET @sYearMth = convert(varchar(6),@sCutOffDate, 112)

	--SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
	INSERT INTO #subAgentCodeIn ( wAgentCodeIn, wLvlAgentCodeIn )
	SELECT wAgentCodeIn, wLvlAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @pAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')

	CREATE TABLE #sFreezePenaltyAmt (
		wAgentCodeIn	VARCHAR(14),
		wIOUAgentCodeIn	VARCHAR(14),
		wRefNo			VARCHAR(15),
		wCurrCode		VARCHAR(3),
		wNetFreezeAmt	NUMERIC(18,4)
	)
	CREATE NONCLUSTERED INDEX IDX_FreezePenaltyAmt ON #sFreezePenaltyAmt (wAgentCodeIn)

	CREATE TABLE #sIOUTran
	(
		RowID			BIGINT,
		wMType			VARCHAR(50),
		wAgentCodeIn	VARCHAR(14),	
		wCurrCode 		VARCHAR(3),
		wRefNo			VARCHAR(15)
	)
	CREATE NONCLUSTERED INDEX IDX_IOUTran ON #sIOUTran (wAgentCodeIn)

	CREATE TABLE #sFreezePenaltyDtl
	(
		RowID				BIGINT, 
		wAgentCodeIn		VARCHAR(14),
		wPenaltyRID			BIGINT, 
		wPenaltySettleRID	BIGINT,
		wIOURid				BIGINT, 			
		wDate				DATE, 
		wMType				VARCHAR(10),
		wType				VARCHAR(3),
		wCurDateTime		DATETIME2(7),		
		wFreezeDtlRID		NUMERIC(18,4),
		wAmount_ADJ			NUMERIC(18,4),
		wAmount_NonADJ		NUMERIC(18,4)
	)
	CREATE NONCLUSTERED INDEX IDX_FreezePenaltyDtl ON #sFreezePenaltyDtl (RowID, wAgentCodeIn)


	INSERT INTO #sFreezePenaltyAmt ( wAgentCodeIn, wIOUAgentCodeIn, wRefNo, wCurrCode, wNetFreezeAmt )
	SELECT   
		ectfd.wAgentCodeIn ,
        ectfd.wIOUAgentCodeIn ,
        ectfd.wIOURefNo AS wRefNo ,
        ectfd.wCurrCode ,
        SUM(ISNULL(ectfd.wFreezeAmt, 0)
            - ISNULL(ectfd.wSettleAmt, 0)) AS wNetFreezeAmt
    FROM dbo.eCapitalTranFreezeDtl AS ectfd
    WHERE  
		( @pCurrCode = '' OR ectfd.wCurrCode = @pCurrCode)
    GROUP BY ectfd.wIOUAgentCodeIn ,
            ectfd.wAgentCodeIn ,
            ectfd.wIOURefNo ,
            ectfd.wCurrCode


	INSERT INTO #sIOUTran ( RowID, wMType, wAgentCodeIn, wCurrCode, wRefNo )
	SELECT 
		DISTINCT
		ei.RowID 
		,'IOU' as wMType		
		,ei.wAgentCodeIn		
		,ei.wCurrCode
		,ei.wRefNo 		
	FROM dbo.eIOUTran ei with (nolock)
	INNER JOIN dbo.eIOUPenalty eip with (index(PI_eIOUPenalty01) nolock) 
		ON eip.wIOURid = ei.RowID
	WHERE ei.wTranType in ('IO','CIO','SIO','SO')						
		and eip.wMType = 'IOU'
		and (@pCurrCode='' or ei.wCurrCode=@pCurrCode)
	UNION ALL 
	SELECT 
		DISTINCT
		ei.RowID 
		,ei.wType as wMType
		,ei.wAgentCodeIn
		,ei.wCurrCode		
		,ei.wRefNo
	FROM dbo.eSpecialIOUTran ei with (index(PK__eSpeicalIOUTran) nolock)
	INNER JOIN dbo.eIOUPenalty eip with (index(PI_eIOUPenalty01) nolock) 
		ON eip.wIOURid = ei.RowID
	WHERE wTranType in ('CIO','CWO','IO','SO','TSO')
		and eip.wMType in ('F', 'Y')
		and (@pCurrCode='' or ei.wCurrCode=@pCurrCode)



	INSERT INTO #sFreezePenaltyDtl ( RowID, wAgentCodeIn, wPenaltyRID, wPenaltySettleRID, wIOURid, wDate, wMType, wType, wCurDateTime, wFreezeDtlRID, wAmount_ADJ, wAmount_NonADJ )
	
	SELECT 
		eid.RowID, 
		eiadt.wAgentCodeIn,
		eid.wPenaltyRID, 
		eiadt.wPenaltySettleRID,
		eid.wIOURid, 			
		eid.wDate, 
		eid.wMType,
		eiadt.wType,
		eiadt.wCurDateTime,
		ISNULL(eiadt.wFreezeDtlRID,0) AS wFreezeDtlRID,
		CASE WHEN eiadt.wType = 'ADJ' THEN eiadt.wAmount ELSE 0 END,
		CASE WHEN eiadt.wType <> 'ADJ' THEN eiadt.wAmount ELSE 0 END
	FROM 
		dbo.eIOUPenaltyDtl eid with (index(PI_eIOUPenaltyDtl02) nolock)
	INNER JOIN 
		dbo.eIOUPenaltyAgentDtlTran eiadt with (index(PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID	
	INNER JOIN 
		#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn
	

	;WITH cteFreezeAgentPenalty AS (
		 SELECT 
			eid.wAgentCodeIn
			,eid.wPenaltyRID 
			,eid.wIOURid		 
			,SUM(eid.wAmount_NonADJ) AS wTotPenaltyAmount
			,eid.wMType
		 FROM 
			#sFreezePenaltyDtl eid 		 	 
		 WHERE 		 
			eid.wDate <= @sCutOffDate		 
		 GROUP BY 
			eid.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType
	), cteFreezeAgentPenaltyRtn AS (
		SELECT 
			eid.wAgentCodeIn 
			,eid.wPenaltyRID 
			,eid.wIOURid 
			,eid.wMType 		
			,SUM(eid.wAmount_ADJ) AS wSettleAmount 		
		 FROM 
			#sFreezePenaltyDtl eid		
		 INNER JOIN 
			dbo.eIOUPenalty ei with (index(PK_eIOUPenalty) nolock) ON ei.RowID = eid.wPenaltySettleRID		 	 
		 WHERE 
			(eid.wCurDateTime <=@sCutOffDate)		 
		 GROUP BY 
			eid.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType
	)
	
	SELECT 
			max(iouag.wAgentCode) as wIOUAgentCode,
			max(ei.wAgentCodeIn) as wIOUAgentCodeIn,
			max(iouag.wCName) as wIOUCName,
			max(ag.wAgentCode) as wAgentCode,
			max(ag.wAgentCodeIn) as wAgentCodeIn,
			max(ag.wCName) as wCName,
			ei.wRefNo,
			'TT_CURRENCY' as wCurrCode_TT,
			ei.wCurrCode,
			max(isnull(efp.wNetFreezeAmt,0)) as wNetFreezeAmt,
			(case when @pShowType='P' then
					sum((case when efap.wAgentCodeIn = ei.wAgentCodeIn and efap.wAgentCodeIn=@pAgentCodeIn then (efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0) ) else 0 end))
				  when @pShowType='S' then
					sum((case when ei.wAgentCodeIn != @pAgentCodeIn  then (efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0) ) else 0 end))
				  else
					sum((efap.wTotPenaltyAmount -  ISNULL(efaprt.wSettleAmount,0)))
					end) as wNetFreezePenaltyAmt
		FROM 
			cteFreezeAgentPenalty efap
		INNER JOIN 
			#sIOUTran ei ON ei.RowID = efap.wIOURid and ei.wMType=efap.wMType
		
		LEFT JOIN 	
			cteFreezeAgentPenaltyRtn efaprt ON efap.wPenaltyRID = efaprt.wPenaltyRID AND efap.wIOURid = efaprt.wIOURid and efap.wMType=efaprt.wMType  AND efap.wAgentCodeIn = efaprt.wAgentCodeIn	
		Left join 
			#sFreezePenaltyAmt efp on efp.wRefNo =ei.wRefNo and ei.wCurrCode=efp.wCurrCode
		inner join 
			dbo.mAgent iouag on iouag.wAgentCodeIn=ei.wAgentCodeIn
		inner join 
			dbo.mAgent ag on ag.wAgentCodeIn=efap.wAgentCodeIn
		WHERE 		
			efap.wTotPenaltyAmount <> ISNULL(efaprt.wSettleAmount,0)
			and ((@pShowType='P' and iouag.wAgentCodeIn=@pAgentCodeIn) or 
				 @pShowType in ('A','S') 		
				 )				  
		group by
			ei.wRefNo, ei.wCurrCode
		order by
			max(iouag.wAgentCode), ei.wRefNo, ei.wCurrCode	

		IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
			DROP TABLE #subAgentCodeIn
		IF OBJECT_ID('tempdb..#sFreezePenaltyAmt') IS NOT NULL
			DROP TABLE #sFreezePenaltyAmt
		IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
			DROP TABLE #sIOUTran
		IF OBJECT_ID('tempdb..#sFreezePenaltyDtl') IS NOT NULL
			DROP TABLE #sFreezePenaltyDtl
   END;
GO
