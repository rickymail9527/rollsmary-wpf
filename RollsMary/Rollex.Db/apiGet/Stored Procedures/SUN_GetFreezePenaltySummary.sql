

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
	
	declare @sYearMth varchar(6), @sCutOffDate datetime
	Set @sCutOffDate = CONVERT(date, Getdate())
	SET @sYearMth = convert(varchar(6),@sCutOffDate, 112)

	SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
	

	;with cteFreezePenaltyAmt AS 
		( SELECT   ectfd.wAgentCodeIn ,
                    ectfd.wIOUAgentCodeIn ,
                    ectfd.wIOURefNo AS wRefNo ,
                    ectfd.wCurrCode ,
                    SUM(ISNULL(ectfd.wFreezeAmt, 0)
                        - ISNULL(ectfd.wSettleAmt, 0)) AS wNetFreezeAmt
            FROM     dbo.eCapitalTranFreezeDtl AS ectfd
            WHERE    
				--( ( @pShowType = 'P'
    --                    AND ectfd.wAgentCodeIn = @pAgentCodeIn
    --                    AND ectfd.wIOUAgentCodeIn = @pAgentCodeIn
    --                    )
    --                    OR ( @pShowType = 'S'
    --                        AND ectfd.wAgentCodeIn = @pAgentCodeIn
    --                        AND ectfd.wIOUAgentCodeIn != @pAgentCodeIn
    --                        )
    --                    OR ( @pShowType = 'A'
    --                        AND ectfd.wAgentCodeIn = @pAgentCodeIn
    --                        )
    --                )
    --                AND 
					( @pCurrCode = ''
                            OR ectfd.wCurrCode = @pCurrCode
                        )
            GROUP BY ectfd.wIOUAgentCodeIn ,
                    ectfd.wAgentCodeIn ,
                    ectfd.wIOURefNo ,
                    ectfd.wCurrCode
            )
	,cteIOUTran AS (
		SELECT 
			ei.RowID 
			,'IOU' as wMType		
			,ei.wAgentCodeIn		
			,ei.wCurrCode
			,ei.wRefNo 		
		FROM dbo.eIOUTran ei with (index(PI_IOUTran03) nolock)		
		WHERE ei.wTranType in ('IO','CIO','SIO','SO')						
			and ei.RowID in (Select wIOURid from dbo.eIOUPenalty with (index(PI_eIOUPenalty01) nolock) where wMType='IOU')
			and (@pCurrCode='' or ei.wCurrCode=@pCurrCode)
			
		UNION ALL 
		SELECT 
			ei.RowID 
			,ei.wType as wMType
			,ei.wAgentCodeIn
			,ei.wCurrCode		
			,ei.wRefNo
		FROM dbo.eSpecialIOUTran ei with (index(PI_eSpecialIOUTran03) nolock)				
		WHERE wTranType in ('CIO','CWO','IO','SO','TSO')
			and ei.RowID in (Select wIOURid from dbo.eIOUPenalty with (index(PI_eIOUPenalty01) nolock) where wMType in ('F', 'Y'))
			and (@pCurrCode='' or ei.wCurrCode=@pCurrCode)
		

	), cteFreezePenaltyDtl AS (
		SELECT 
			eid.RowID, eid.wPenaltyRID, eid.wIOURid, 			
			eid.wDate, eid.wMType
		FROM 
			dbo.eIOUPenaltyDtl eid with (index(PI_eIOUPenaltyDtl02) nolock)
		INNER JOIN 
			dbo.eIOUPenaltyAgentDtlTran eiadt with (index(PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ' AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0		
		INNER JOIN 
			#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn
		WHERE 
			(eid.wDate <= @sCutOffDate)
			AND eiadt.wType <> 'ADJ'		 
			AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0			
		 GROUP BY 
			eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wDate, eid.wMType
	),cteFreezeAgentPenalty AS (
		 SELECT 
			eiadt.wAgentCodeIn
			,eid.wPenaltyRID 
			,eid.wIOURid		 
			,SUM(eiadt.wAmount) AS wTotPenaltyAmount
			,eid.wMType			
		 FROM 
			cteFreezePenaltyDtl eid 
		 INNER JOIN 
			dbo.eIOUPenaltyAgentDtlTran eiadt with (index (PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ'		 
		 INNER JOIN 
			#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn		 
		 WHERE 		 
			eid.wDate <= @sCutOffDate
			AND eiadt.wType <> 'ADJ'		 
		 GROUP BY 
			eiadt.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType
	), cteFreezeAgentPenaltyRtn AS (
		SELECT 
			eiadt.wAgentCodeIn 
			,eid.wPenaltyRID 
			,eid.wIOURid 
			,eid.wMType 		
			,SUM(eiadt.wAmount) AS wSettleAmount 		
		 FROM 
			cteFreezePenaltyDtl eid
		 INNER JOIN 
			dbo.eIOUPenaltyAgentDtlTran eiadt with (index(PI_eIOUPenaltyAgentDtlTran01) nolock) ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND ISNULL(eiadt.wType,'') = 'ADJ'		 
		 INNER JOIN 
			dbo.eIOUPenalty ei with (index(PK_eIOUPenalty) nolock) ON ei.RowID = eiadt.wPenaltySettleRID
		 INNER JOIN 
			#subAgentCodeIn s on s.wAgentCodeIn =eiadt.wAgentCodeIn		 
		 WHERE 
			(eiadt.wCurDateTime <=@sCutOffDate)
			AND ISNULL(eiadt.wType, '') = 'ADJ'		 
		 GROUP BY 
			eiadt.wAgentCodeIn, eid.wPenaltyRID, eid.wIOURid, eid.wMType		 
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
			cteIOUTran ei ON ei.RowID = efap.wIOURid and ei.wMType=efap.wMType
		inner join 
			dbo.mAgent iouag on iouag.wAgentCodeIn=ei.wAgentCodeIn
		inner join 
			dbo.mAgent ag on ag.wAgentCodeIn=efap.wAgentCodeIn
		LEFT JOIN 	
			cteFreezeAgentPenaltyRtn efaprt ON efap.wPenaltyRID = efaprt.wPenaltyRID AND efap.wIOURid = efaprt.wIOURid and efap.wMType=efaprt.wMType  AND efap.wAgentCodeIn = efaprt.wAgentCodeIn	
		Left join 
			cteFreezePenaltyAmt efp on efp.wRefNo =ei.wRefNo and ei.wCurrCode=efp.wCurrCode
		WHERE 		
			ei.RowID = efap.wIOURid
			 and ei.wMType=efap.wMType
			AND efap.wTotPenaltyAmount <> ISNULL(efaprt.wSettleAmount,0)
			and ((@pShowType='P' and iouag.wAgentCodeIn=@pAgentCodeIn) or 
				 @pShowType in ('A','S') 		
				 )				  
		group by
			ei.wRefNo, ei.wCurrCode
		order by
			max(iouag.wAgentCode), ei.wRefNo, ei.wCurrCode

		/*
        ;WITH    cteFreezePenaltyAmt
                  AS ( SELECT   ectfd.wAgentCodeIn ,
                                ectfd.wIOUAgentCodeIn ,
                                ectfd.wIOURefNo AS wRefNo ,
                                ectfd.wCurrCode ,
                                SUM(ISNULL(ectfd.wFreezeAmt, 0)
                                    - ISNULL(ectfd.wSettleAmt, 0)) AS wNetFreezeAmt
                       FROM     dbo.eCapitalTranFreezeDtl AS ectfd
                       WHERE    ( ( @pShowType = 'P'
                                    AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                    AND ectfd.wIOUAgentCodeIn = @pAgentCodeIn
                                  )
                                  OR ( @pShowType = 'S'
                                       AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                       AND ectfd.wIOUAgentCodeIn != @pAgentCodeIn
                                     )
                                  OR ( @pShowType = 'A'
                                       AND ectfd.wAgentCodeIn = @pAgentCodeIn
                                     )
                                )
                                AND ( @pCurrCode = ''
                                      OR ectfd.wCurrCode = @pCurrCode
                                    )
                       GROUP BY ectfd.wIOUAgentCodeIn ,
                                ectfd.wAgentCodeIn ,
                                ectfd.wIOURefNo ,
                                ectfd.wCurrCode
                     ),
                cteFreezePenaltyInterestAmt
                  AS ( SELECT   eipadt.wAgentCodeIn ,
                                eip.wRefNo ,
                                eipadt.wCurrCode ,
                                SUM(ISNULL(eipadt.wAmount, 0)
                                    - ISNULL(eipadt.wTotSettleAmt, 0)) AS wNetFreezePenaltyAmt
                       FROM     dbo.eIOUPenaltyAgentDtlTran AS eipadt
                                LEFT JOIN dbo.eIOUPenalty AS eip ON eip.RowID = eipadt.wPenaltyRID
                       WHERE    eip.wStatus = 'O'
                                AND eip.wActionType != 'ADJ'
                                AND eipadt.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pCurrCode = ''
                                      OR eipadt.wCurrCode = @pCurrCode
                                    )
                       GROUP BY eipadt.wAgentCodeIn ,
                                eip.wRefNo ,
                                eipadt.wCurrCode
                     )
            SELECT  ma.wAgentCode AS wIOUAgentCode ,
                    ma.wAgentCodeIn AS wIOUAgentCodeIn ,
                    ma.wCName AS wIOUCName ,
                    ma2.wAgentCode ,
                    ma2.wAgentCodeIn ,
                    ma2.wCName ,
                    cfpa.wRefNo ,
					'TT_CURRENCY' as wCurrCode_TT,
                    cfpa.wCurrCode ,
                    ISNULL(cfpa.wNetFreezeAmt, 0) AS wNetFreezeAmt ,
                    ISNULL(cfpia.wNetFreezePenaltyAmt, 0) AS wNetFreezePenaltyAmt
            FROM    cteFreezePenaltyAmt cfpa
                    LEFT JOIN cteFreezePenaltyInterestAmt cfpia ON cfpia.wAgentCodeIn = cfpa.wAgentCodeIn
                                                              AND cfpia.wCurrCode = cfpa.wCurrCode
                                                              AND cfpia.wRefNo = cfpa.wRefNo
                    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = cfpa.wIOUAgentCodeIn
                    LEFT JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = cfpa.wAgentCodeIn					
            WHERE   cfpia.wNetFreezePenaltyAmt != 0;
                    
		*/

		IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
			DROP TABLE #subAgentCodeIn
   END;