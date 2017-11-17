

CREATE PROCEDURE [spq].[GetRptCounterLog] 			
			 @pCounterRid VARCHAR(MAX) ,
			 @pFromDt DATETIME2(7),
			 @pToDt DATETIME2(7),
			 @pType VARCHAR(1000),
			 @pLangCd VARCHAR(10) = 'zh-tw'
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

		SET @pFromDt = FORMAT(@pFromDt, 'yyyy-MM-dd 00:00:00');
		SET @pToDt = FORMAT(@pToDt, 'yyyy-MM-dd 23:59:59');
		SET @pLangCd = ISNULL(@pLangCd, 'zh-tw');
		SET @pCounterRid= ISNULL(@pCounterRid, '');
		SET @pType= ISNULL(@pType, '');		

		-- 場館
	    DECLARE @tmpFilterpCounter AS TABLE ( wCounterRid  BIGINT );
	    IF @pCounterRid != '' BEGIN
		  INSERT INTO @tmpFilterpCounter(wCounterRid) SELECT CAST(item AS BIGINT) FROM dbo.fnSplit(@pCounterRid, ',');		
	    END;

	    DECLARE @tmpFilterType AS TABLE ( wType VARCHAR(1000) );
	    IF @pType != '' BEGIN
		  INSERT INTO @tmpFilterType(wType) SELECT item FROM dbo.fnSplit(@pType, ',');
	    END;
	    IF @pType IS NULL OR @pType='' OR (CHARINDEX('001',@pType)>0 AND CHARINDEX('002',@pType)>0) BEGIN --1.勾选了不达标和车务不达标 2.全选或者全不选
           WITH tCounterResult AS (   
	         SELECT		
					Rank() OVER (PARTITION BY eLog.wType ORDER BY eLog.RowId) AS RowId,
					eLog.wTitle,
					eLog.wIsProcessed AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eLog.wContent,
					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eLog.wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					( CASE WHEN @pLangCd = 'en-GB' THEN mP.wEName
                                       ELSE mP.wCName
                                  END )  AS wRelatePersonName,--wRelatePersonRid
					mR.wTitle AS wRoleName,
					eLog.wType
                       FROM     [dbo].[eCounterLog] eLog
                                LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eLog.wRelateAgentCodeIn
                                LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eLog.wCounterRid
                                LEFT JOIN  [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eLog.wCrtBy
                                LEFT JOIN [CRM].[dbo].mPerson mP ON mP.RowID = eLog.wRelatePersonRid 
								LEFT JOIN [dbo].[mLookUp] mDep ON eLog.wDeptCd=mDep.wCode and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
								LEFT JOIN [dbo].[mLookUp] mR ON mR.wType = 'PERSON_ROLE' AND mR.wCode=mp.wRole  and mR.wLangCd=@pLangCd 
								LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eLog.wCounterRid,0) 
								LEFT JOIN @tmpFilterType AS regfil ON regfil.wType = eLog.wType              
                       WHERE    eLog.wStatus = 'A' and
									(
										@pCounterRid IS NULL OR @pCounterRid='' OR
										dcfil.wCounterRid IS NOT NULL
									)                             
                                AND (								      
										(@pFromDt IS NULL AND @pToDt IS NULL) OR (eLog.wDateTime BETWEEN @pFromDt AND @pToDt)
								     )
								AND (
										@pType IS NULL OR @pType='' OR
										regfil.wType IS NOT NULL
									)
								AND eLog.wType IN('17','15', '13', '14', '16','20','21','25','30','29','31')								   
			UNION ALL
			SELECT	
					row_number() OVER (ORDER BY eUnq.rowid) AS RowId,
					ml.wTitle+'-'+mlp.wTitle AS wTitle,
					eUnq.wUnqualifiedStatus AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eUnq.wDetails+eUnq.wFollowUpDetails  AS wContent,

					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eUnq.wCrtDt AS wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					'' AS wRelatePersonName,--wRelatePersonRid
					'' AS wRoleName,
					eUnq.wUnqualifiedType AS wType
                       FROM   [dbo].[eUnqualified] eUnq
							  LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eUnq.wCounterRid
							  LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eUnq.wAgentCodeIn
							  LEFT JOIN [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eUnq.wCrtBy
							  LEFT JOIN [CRM].[dbo].[mLookUp] mDep ON mDep.wCode=eUnq.wDeptCd and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
							  LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eUnq.wCounterRid,0)
							  LEFT JOIN mLookup ml ON ml.wCode=eUnq.wUnqualifiedType AND ml.wLangCd=@pLangCd AND ml.wType='UNQUALIFIED_TYPE'   
							  LEFT JOIN mLookup mlp ON mlp.wCode=eUnq.wReason AND mlp.wLangCd=@pLangCd AND mlp.wType='UNQUALIFIED_REASON'
							  WHERE eUnq.wStatus = 'A' 
									AND	(	@pCounterRid IS NULL OR @pCounterRid='' OR
											dcfil.wCounterRid IS NOT NULL 
											)								
									AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (eUnq.wCrtDt BETWEEN @pFromDt AND @pToDt))
									AND eUnq.wUnqualifiedType in ('08')  
									
									                                                   
	),tmpMACAUCOMPLETED AS ( 
				select Count(1) AS MACAUCOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt)) 
			 ),
			 tmpMACAUFAILED AS (
				select Count(1) AS MACAUFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tmpMACOMPLETED AS(
				select Count(1)AS MACOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			  tmpMAFAILED AS (
				select count(1) AS MAFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tVeUnResult AS(
				SELECT 
				 '1' AS RowId,
				 ''  AS wTitle,
				 '' AS wLogStatus,
				 '' AS wDeptName,
				 '' AS wCounterName,--eLog.wCounterRid,
				 convert(varchar(10),TP3.MACOMPLETED)+','+convert(varchar(10),TP4.MAFAILED)+ ','+convert(varchar(10),TP1.MACAUCOMPLETED)+','+convert(varchar(10),TP2.MACAUFAILED)AS wContent,
				 '' AS wUsrName,--eLog.wUserRid,
				 '' AS wDateTime,
				 ''  AS wRelateAgentName,--wRelateAgentCodeIn
				 '' AS wRelatePersonName,--wRelatePersonRid
				 '' AS wRoleName,
				 '002' AS wType
				FROM tmpMACAUCOMPLETED TP1,tmpMACAUFAILED TP2,tmpMACOMPLETED TP3,tmpMAFAILED TP4
			 ),
	    tResult AS(
			SELECT * FROM 
			tCounterResult UNION ALL 
			SELECT * FROM tVeUnResult
		)							
		SELECT  tResult.*         
            FROM    tResult order by wType	
	    END;
	    ELSE IF CHARINDEX('001',@pType)<=0 AND CHARINDEX('002',@pType)>0 BEGIN --勾选了车务不达标
	       WITH tCounterResult AS (   
	          SELECT		
					Rank() OVER (PARTITION BY eLog.wType ORDER BY eLog.RowId) AS RowId,
					eLog.wTitle,
					eLog.wIsProcessed AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eLog.wContent,
					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eLog.wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					( CASE WHEN @pLangCd = 'en-GB' THEN mP.wEName
                                       ELSE mP.wCName
                                  END )  AS wRelatePersonName,--wRelatePersonRid
					mR.wTitle AS wRoleName,
					eLog.wType
                       FROM     [dbo].[eCounterLog] eLog
                                LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eLog.wRelateAgentCodeIn
                                LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eLog.wCounterRid
                                LEFT JOIN  [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eLog.wCrtBy
                                LEFT JOIN [CRM].[dbo].mPerson mP ON mP.RowID = eLog.wRelatePersonRid 
								LEFT JOIN [dbo].[mLookUp] mDep ON eLog.wDeptCd=mDep.wCode and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
								LEFT JOIN [dbo].[mLookUp] mR ON mR.wType = 'PERSON_ROLE' AND mR.wCode=mp.wRole  and mR.wLangCd=@pLangCd 
								LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eLog.wCounterRid,0) 
								LEFT JOIN @tmpFilterType AS regfil ON regfil.wType = eLog.wType              
                       WHERE    eLog.wStatus = 'A' and
									(
										@pCounterRid IS NULL OR @pCounterRid='' OR
										dcfil.wCounterRid IS NOT NULL
									)                             
                                AND (								      
										(@pFromDt IS NULL AND @pToDt IS NULL) OR (eLog.wDateTime BETWEEN @pFromDt AND @pToDt)
								     )
								AND (
										@pType IS NULL OR @pType='' OR
										regfil.wType IS NOT NULL
									)
								AND eLog.wType IN('17','15', '13', '14', '16','20','21','25','30','29','31')								   		                                 
	          ),tmpMACAUCOMPLETED AS ( 
				select Count(1) AS MACAUCOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt)) 
			 ),
			 tmpMACAUFAILED AS (
				select Count(1) AS MACAUFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MACAU' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tmpMACOMPLETED AS(
				select Count(1)AS MACOMPLETED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='COMPLETED' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			  tmpMAFAILED AS (
				select count(1) AS MAFAILED  
				from [RollsMary].[dbo].[eLimoOrder] 
				where wDomainCd='MANILA' and wStatus='FAILED ' AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (wStartDate BETWEEN @pFromDt AND @pToDt))
			 ),
			 tVeUnResult AS(
				SELECT 
				 '1' AS RowId,
				 ''  AS wTitle,
				 '' AS wLogStatus,
				 '' AS wDeptName,
				 '' AS wCounterName,--eLog.wCounterRid,
				 convert(varchar(10),TP3.MACOMPLETED)+','+convert(varchar(10),TP4.MAFAILED)+ ','+convert(varchar(10),TP1.MACAUCOMPLETED)+','+convert(varchar(10),TP2.MACAUFAILED)AS wContent,
				 '' AS wUsrName,--eLog.wUserRid,			 
				 '' AS wDateTime,
				 ''  AS wRelateAgentName,--wRelateAgentCodeIn
				 '' AS wRelatePersonName,--wRelatePersonRid
				 '' AS wRoleName,
				 '002' AS wType
				FROM tmpMACAUCOMPLETED TP1,tmpMACAUFAILED TP2,tmpMACOMPLETED TP3,tmpMAFAILED TP4
			 ),
	         tResult AS(
			    SELECT * FROM 
			    tCounterResult UNION ALL 
			    SELECT * FROM tVeUnResult
		     )							
		    SELECT  tResult.*         
               FROM    tResult order by wType
	    END;
	    ELSE IF CHARINDEX('001',@pType)>0 AND CHARINDEX('002',@pType)<=0 BEGIN --勾选了不达标
	       WITH tCounterResult AS (   
	          SELECT		
					Rank() OVER (PARTITION BY eLog.wType ORDER BY eLog.RowId) AS RowId,
					eLog.wTitle,
					eLog.wIsProcessed AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eLog.wContent,
					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eLog.wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					( CASE WHEN @pLangCd = 'en-GB' THEN mP.wEName
                                       ELSE mP.wCName
                                  END )  AS wRelatePersonName,--wRelatePersonRid
					mR.wTitle AS wRoleName,
					eLog.wType
                       FROM     [dbo].[eCounterLog] eLog
                                LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eLog.wRelateAgentCodeIn
                                LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eLog.wCounterRid
                                LEFT JOIN  [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eLog.wCrtBy
                                LEFT JOIN [CRM].[dbo].mPerson mP ON mP.RowID = eLog.wRelatePersonRid 
								LEFT JOIN [dbo].[mLookUp] mDep ON eLog.wDeptCd=mDep.wCode and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
								LEFT JOIN [dbo].[mLookUp] mR ON mR.wType = 'PERSON_ROLE' AND mR.wCode=mp.wRole  and mR.wLangCd=@pLangCd 
								LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eLog.wCounterRid,0) 
								LEFT JOIN @tmpFilterType AS regfil ON regfil.wType = eLog.wType              
                       WHERE    eLog.wStatus = 'A' and
									(
										@pCounterRid IS NULL OR @pCounterRid='' OR
										dcfil.wCounterRid IS NOT NULL
									)                             
                                AND (								      
										(@pFromDt IS NULL AND @pToDt IS NULL) OR (eLog.wDateTime BETWEEN @pFromDt AND @pToDt)
								     )
								AND (
										@pType IS NULL OR @pType='' OR
										regfil.wType IS NOT NULL
									)
								AND eLog.wType IN('17','15', '13', '14', '16','20','21','25','30','29','31')								   
			UNION ALL
			SELECT	
					row_number() OVER (ORDER BY eUnq.rowid) AS RowId,
					ml.wTitle+'-'+mlp.wTitle AS wTitle,
					eUnq.wUnqualifiedStatus AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eUnq.wDetails+eUnq.wFollowUpDetails  AS wContent,

					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eUnq.wCrtDt AS wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					'' AS wRelatePersonName,--wRelatePersonRid
					'' AS wRoleName,
					eUnq.wUnqualifiedType AS wType
                       FROM   [dbo].[eUnqualified] eUnq
							  LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eUnq.wCounterRid
							  LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eUnq.wAgentCodeIn
							  LEFT JOIN [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eUnq.wCrtBy
							  LEFT JOIN [CRM].[dbo].[mLookUp] mDep ON mDep.wCode=eUnq.wDeptCd and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
							  LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eUnq.wCounterRid,0)
							  LEFT JOIN mLookup ml ON ml.wCode=eUnq.wUnqualifiedType AND ml.wLangCd=@pLangCd AND ml.wType='UNQUALIFIED_TYPE'   
							  LEFT JOIN mLookup mlp ON mlp.wCode=eUnq.wReason AND mlp.wLangCd=@pLangCd AND mlp.wType='UNQUALIFIED_REASON'
							  WHERE eUnq.wStatus = 'A' 
									AND	(	@pCounterRid IS NULL OR @pCounterRid='' OR
											dcfil.wCounterRid IS NOT NULL 
											)								
									AND((@pFromDt IS NULL AND @pToDt IS NULL) OR (eUnq.wCrtDt BETWEEN @pFromDt AND @pToDt))
									AND eUnq.wUnqualifiedType in ('08')  								                                                   
	       )
		    SELECT  tCounterResult.*         
               FROM    tCounterResult order by wType	
	    END;
	    ELSE BEGIN
		   WITH tResult AS (   
	        SELECT		
					Rank() OVER (PARTITION BY eLog.wType ORDER BY eLog.RowId) AS RowId,
					eLog.wTitle,
					eLog.wIsProcessed AS wLogStatus,
					mDep.wTitle AS wDeptName,
					tCounter.wName AS wCounterName,--eLog.wCounterRid,
					eLog.wContent,
					( CASE WHEN @pLangCd = 'en-GB' THEN mcUsr.wName
                                       ELSE mcUsr.wCName
                                  END ) AS wUsrName,--eLog.wUserRid,
					eLog.wDateTime,
					( CASE WHEN @pLangCd = 'en-GB' THEN tAgent.wAgentCode_Display+'('+ tAgent.wEName +')'
                                       ELSE tAgent.wAgentCode_Display+'('+ tAgent.wCName +')'
                                  END )  AS wRelateAgentName,--wRelateAgentCodeIn
					( CASE WHEN @pLangCd = 'en-GB' THEN mP.wEName
                                       ELSE mP.wCName
                                  END )  AS wRelatePersonName,--wRelatePersonRid
					mR.wTitle AS wRoleName,
					eLog.wType
                       FROM     [dbo].[eCounterLog] eLog
                                LEFT JOIN [RollsMary].[dbo].[mAgent] tAgent ON tAgent.wAgentCodeIn = eLog.wRelateAgentCodeIn
                                LEFT JOIN [CRM].[dbo].mServiceCounter tCounter ON tCounter.RowID = eLog.wCounterRid
                                LEFT JOIN  [RollsMary].[dbo].[mUsr] mcUsr ON mcUsr.RowID = eLog.wCrtBy
                                LEFT JOIN [CRM].[dbo].mPerson mP ON mP.RowID = eLog.wRelatePersonRid 
								LEFT JOIN [dbo].[mLookUp] mDep ON eLog.wDeptCd=mDep.wCode and mDep.wLangCd=@pLangCd and mDep.wType = 'DEPARTMENT'
								LEFT JOIN [dbo].[mLookUp] mR ON mR.wType = 'PERSON_ROLE' AND mR.wCode=mp.wRole  and mR.wLangCd=@pLangCd 
								LEFT JOIN @tmpFilterpCounter AS dcfil ON dcfil.wCounterRid =ISNULL(eLog.wCounterRid,0) 
								LEFT JOIN @tmpFilterType AS regfil ON regfil.wType = eLog.wType              
                       WHERE    eLog.wStatus = 'A' and
									(
										@pCounterRid IS NULL OR @pCounterRid='' OR
										dcfil.wCounterRid IS NOT NULL
									)                             
                                AND (								      
										(@pFromDt IS NULL AND @pToDt IS NULL) OR (eLog.wDateTime BETWEEN @pFromDt AND @pToDt)
								     )
								AND (
										@pType IS NULL OR @pType='' OR
										regfil.wType IS NOT NULL
									)
	      )							
		   SELECT  tResult.*         
              FROM    tResult order by wType		
	    END;
  END;