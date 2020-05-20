SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetSettleTranComplexLst]
    (
      /*	 
	  2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口,R線唔顯示2019-09或之前既記錄, 外OW線唔顯示2020-01或之前既記錄

		  EXEC spq.GetSettleTranComplexLst
			  @pYearMth = '201608', -- varchar(6)
			  @pUserLineGrp = N'', -- nvarchar(10)
			  @pAgentCodeIn = '', -- varchar(14)
			  @pAgentCName = N'', -- nvarchar(30)
			  @pPaidCompNo = 0, -- int
			  @pPaidCageCodeIn = '', -- varchar(14)
			  @pPaidDateFrom = '2017-03-31 09:18:59', -- datetimeg
			  @pPaidDateTo = '2017-03-31 09:18:59', -- datetime
			  @pStatus = '', -- varchar(3)
			  @pShowType = '', -- varchar(10)
			  @pIsTryRun = '', -- varchar(1)
			  @pSort = '', -- varchar(200)
			  @pPageSize = 0, -- int
			  @pPageNum = 0, -- int
			  @pMsg = '' -- varchar(100)
	  */
      @pYearMth VARCHAR(6) ,
      @pUserLineGrp NVARCHAR(10) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pAgentCName NVARCHAR(30) ,
      @pPaidCompNo INT ,
      @pPaidCageCodeIn VARCHAR(14) ,
      @pPaidDateFrom DATETIME ,
      @pPaidDateTo DATETIME ,
      @pStatus VARCHAR(3) ,
      @pShowType VARCHAR(10) , --BFExp, NoComm, HaveComm
      @pIsTryRun VARCHAR(1) ,
      @pSort VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg VARCHAR(100) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;-- READ UNCOMMITTED;
		
	/*
		版面：出糧管理、綜合出糧管理
	*/

	--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     dbo.mFunctionSort
                               WHERE    wFunctionCd = 'SETTLETRANCOMPLEXLST'
                             );
            END;

	/*
	--dbml
	DECLARE @sTmp TABLE (
		wYearMth VARCHAR(6),
		wShift CHAR(1),
		wAgentCodeIn VARCHAR(14),
		wStatus CHAR(1),
		wCompNo INT,
		wPaidCompNo INT,
		wCageCodeIn VARCHAR(14),
		wPaidCageCodeIn VARCHAR(14),
		wPaidDate DATE,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wSettleLineGrp NVARCHAR(10),
		wRecBy NVARCHAR(20),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wCustomerRid BIGINT,
		wGuid VARCHAR(30),
		wAgentCode NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wRealCommissionCutoffHKD numeric(18, 4),
		wRewardsHKD numeric(18, 4),
		wSalaryStr nvarchar(500),
		wRewardsStr nvarchar(500),
		wIOUAmt NUMERIC(18, 4),
		wIOUPenaltyAmt NUMERIC(18,4),
		wBFExpAmt NUMERIC(18, 4),
		wPaidByCName nvarchar(30) ,
		wPaidByEName nvarchar(40),
		wPaidCompCName nvarchar(30),
		wPaidCompEName nvarchar(40),
		wPaidCageCName nvarchar(30),
		wPaidCageEName nvarchar(40),
		wCompCName nvarchar(30),
		wCompEName nvarchar(40),
		wCageCName nvarchar(30),
		wCageEName nvarchar(40),
		wAgentEName nvarchar(40),
		wViewGrp nvarchar(10),
		wAgentCode_Display nvarchar(30),
		wCentralUpdbyCName nvarchar(30),
		wAuthByCName nvarchar(30),
		wIVRAuthByCName nvarchar(30),
		wRecByCName NVARCHAR(30),
		wCnt int,
		wIsExtraComm CHAR(1)
		)

	SELECT * FROM @sTmp

	RETURN;
	--*/
	
	----------------------------------------------------------
        CREATE TABLE #sSettleTranLst
            (
              wYearMth VARCHAR(6) ,
              wShift CHAR(1) ,
              wAgentCodeIn VARCHAR(14) ,
              wStatus CHAR(1) ,
              wPaidCompNo INT ,
              wPaidCageCodeIn VARCHAR(14) ,
              wPaidDate DATE ,
              wPaidShift VARCHAR(1) ,
              wPaidBy BIGINT ,
              wPaidDt DATETIME2(7) ,
              wUpdBy BIGINT ,
              wUpdDt DATETIME2(7) ,
              wSettleLineGrp NVARCHAR(10) ,
              wRecBy NVARCHAR(50) ,
              wRemark NVARCHAR(500) ,
              wRemarkCancel NVARCHAR(500) ,
              wCentralUpdBy BIGINT ,
              wAuthBy BIGINT ,
              wIVRAuthBy VARCHAR(14) ,
              wIVRAuthDt DATETIME2(7) ,
              wCustomerRid BIGINT ,
              wGuid VARCHAR(30) ,
              wAgentCode NVARCHAR(30) ,
              wAgentCName NVARCHAR(50) ,
              wRealCommissionCutoffHKD NUMERIC(18, 4) ,
              wRewardsHKD NUMERIC(18, 4)
            );

        CREATE INDEX sSettleTranLst_idx ON #sSettleTranLst (wAgentCodeIn ASC);

        CREATE TABLE #sTemp
            (
              wGuid VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wCommHKD NUMERIC(18, 4) ,
              wRewardsHKD NUMERIC(18, 4)
            );

        CREATE TABLE #sSettleTranAgentLst
            (
              wAgentCodeIn VARCHAR(14)
            );

        CREATE TABLE #sIOU
            (
              wAgentCodeIn VARCHAR(14) ,
              wIOUAmt NUMERIC(18, 4)
            );

        CREATE TABLE #sIOUPenalty
            (
              wAgentCodeIn VARCHAR(14) ,
              wIOUPenalty NUMERIC(18, 4)
            );

        CREATE TABLE #sBFTran
            (
              wAgentCodeIn VARCHAR(14) ,
              wBFExpAmt NUMERIC(18, 4)
            );


        DECLARE @sSettleExcludeLineGrp NVARCHAR(30) = '',
		        @sExcludeLineGrp VARCHAR(30) = '[F][Q][V][OJ]'; --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口

	----------------------------------------------------------
	
        DECLARE @sYearMth VARCHAR(6) = @pYearMth ,
            @sComplexYearMth VARCHAR(6) = '201512';
		
	-- Get Settle tran data
        IF ( @pYearMth = '' )
            BEGIN
                SELECT  @sYearMth = MAX(s.wYear + s.wMonth)
                FROM    dbo.eCompShift cs
                        INNER JOIN dbo.mSettlePeriod s ON s.wCompNo = cs.wCompNo
                                                          AND s.wCageCodeIn = cs.wCageCodeIn
                                                          AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
                WHERE   cs.wComplete = 0;


		--SELECT @pYearMth
                IF ( @pUserLineGrp = '' )
                    BEGIN
                        SELECT TOP 1
                                @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
                        FROM    dbo.mCompanyLineGrp mclg
                        WHERE   mclg.wLineGrp = @pUserLineGrp
                                AND mclg.wEffectYearMth <= @sYearMth
                                AND ( mclg.wExpireYearMth = ''
                                      OR mclg.wExpireYearMth >= @sYearMth
                                    );
		--SELECT @sSettleExcludeLineGrp
                    END;
            END;

        IF ( @pIsTryRun = 'N' )
            BEGIN
			 ;
                WITH    cteAllSettleTranDtlSum
                          AS ( SELECT   RowID ,
                                        wComm ,
                                        wGuid ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wTranType ,
                                        wSettleCurrCode
                               FROM     dbo.eSettleTranDtlSum AS estds WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wComm ,
                                        wGuid ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wTranType ,
                                        wSettleCurrCode
                               FROM     arch.vwSettleTranDtlSum AS vstds WITH ( NOLOCK )
                             ),
                        cteAllSettleTran
                          AS ( SELECT   wGuid ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wYearMth ,
                                        wStatus
                               FROM     dbo.eSettleTran AS est
                               UNION ALL
                               SELECT   wGuid ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wYearMth ,
                                        wStatus
                               FROM     arch.vwSettleTran AS vst
                             )
                    INSERT  INTO #sTemp
                            ( wGuid ,
                              wAgentCodeIn ,
                              wCommHKD ,
                              wRewardsHKD
				            )
                            SELECT  est.wGuid ,
                                    est.wAgentCodeIn ,
                                    SUM(CASE WHEN estds.wTranType = 'H_Paid' THEN estds.wComm * mcp.wFxRate
                                             ELSE 0
                                        END) AS wCommHKD ,
                                    SUM(CASE WHEN estds.wTranType = 'H_Paid_Rewards' THEN estds.wComm * mcp.wFxRate
                                             ELSE 0
                                        END) AS wRewardsHKD
                            FROM    cteAllSettleTran est
						           	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                    LEFT JOIN cteAllSettleTranDtlSum estds ON est.wGuid = estds.wGuid
                                                                              AND est.wAgentCodeIn = estds.wAgentCodeIn
                                                                              AND estds.wSettleTranNo = est.wSettleTranNo
                                                                              AND estds.wTranType IN ( 'H_Paid', 'H_Paid_Rewards' )
                                    LEFT JOIN ( SELECT  *
                                                FROM    dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
                                              ) mcp ON estds.wSettleCurrCode = mcp.wCurr
                            WHERE   ( est.wYearMth = @pYearMth
                                      OR @pYearMth = ''
                                    )
									AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
									AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
                                    AND ( est.wAgentCodeIn = @pAgentCodeIn
                                          OR @pAgentCodeIn = ''
                                        )
                                    AND est.wStatus <> 'X'
                            GROUP BY est.wGuid ,
                                    est.wAgentCodeIn;
                WITH    cteAllSettleTran
                          AS ( SELECT   est.wYearMth ,
                                        est.wShift ,
                                        est.wAgentCodeIn ,
                                        est.wStatus ,
                                        est.wPaidCompNo ,
                                        est.wPaidDate ,
                                        est.wPaidShift ,
                                        est.wPaidBy ,
                                        est.wPaidDt ,
                                        est.wUpdBy ,
                                        est.wUpdDt ,
                                        est.wSettleLineGrp ,
                                        est.wRecBy ,
                                        est.wRemark ,
                                        est.wRemarkCancel ,
                                        est.wCentralUpdBy ,
                                        est.wAuthBy ,
                                        est.wIVRAuthBy ,
                                        est.wIVRAuthDt ,
                                        est.wCustomerRid ,
                                        est.wGuid
                               FROM     dbo.eSettleTran AS est
                               UNION ALL
                               SELECT   vst.wYearMth ,
                                        vst.wShift ,
                                        vst.wAgentCodeIn ,
                                        vst.wStatus ,
                                        vst.wPaidCompNo ,
                                        vst.wPaidDate ,
                                        vst.wPaidShift ,
                                        vst.wPaidBy ,
                                        vst.wPaidDt ,
                                        vst.wUpdBy ,
                                        vst.wUpdDt ,
                                        vst.wSettleLineGrp ,
                                        vst.wRecBy ,
                                        vst.wRemark ,
                                        vst.wRemarkCancel ,
                                        vst.wCentralUpdBy ,
                                        vst.wAuthBy ,
                                        vst.wIVRAuthBy ,
                                        vst.wIVRAuthDt ,
                                        vst.wCustomerRid ,
                                        vst.wGuid
                               FROM     arch.vwSettleTran AS vst
                             )
                    INSERT  INTO #sSettleTranLst
                            ( wYearMth ,
                              wShift ,
                              wAgentCodeIn ,
                              wStatus ,
                              wPaidCompNo ,
						  --wPaidCageCodeIn,
                              wPaidDate ,
                              wPaidShift ,
                              wPaidBy ,
                              wPaidDt ,
                              wUpdBy ,
                              wUpdDt ,
                              wSettleLineGrp ,
                              wRecBy ,
                              wRemark ,
                              wRemarkCancel ,
                              wCentralUpdBy ,
                              wAuthBy ,
                              wIVRAuthBy ,
                              wIVRAuthDt ,
                              wCustomerRid ,
                              wGuid ,
                              wAgentCode ,
                              wAgentCName ,
                              wRealCommissionCutoffHKD ,
                              wRewardsHKD
			                )
                            SELECT  est.wYearMth ,
                                    est.wShift ,
                                    est.wAgentCodeIn ,
                                    est.wStatus ,
                                    est.wPaidCompNo ,
								--est.wPaidCageCodeIn,
                                    est.wPaidDate ,
                                    est.wPaidShift ,
                                    est.wPaidBy ,
                                    est.wPaidDt ,
                                    est.wUpdBy ,
                                    est.wUpdDt ,
                                    est.wSettleLineGrp ,
                                    est.wRecBy ,
                                    est.wRemark ,
                                    est.wRemarkCancel ,
                                    est.wCentralUpdBy ,
                                    est.wAuthBy ,
                                    est.wIVRAuthBy ,
                                    est.wIVRAuthDt ,
                                    est.wCustomerRid ,
                                    est.wGuid ,
                                    ma.wAgentCode ,
                                    ma.wCName AS wAgentCName ,
                                    cstds.wCommHKD AS wRealCommissionCutoffHKD ,
                                    cstds.wRewardsHKD AS wRewardsHKD
                            FROM    cteAllSettleTran est
                                    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                    INNER JOIN #sTemp cstds ON cstds.wGuid = est.wGuid
                                                               AND cstds.wAgentCodeIn = est.wAgentCodeIn
                            WHERE   ( est.wYearMth = @pYearMth
                                      OR @pYearMth = ''
                                    )
                                    AND est.wYearMth >= @sComplexYearMth
									AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
									AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
                                    AND est.wStatus <> 'X'
                                    AND est.wGuid IS NOT NULL
                                    AND ( ( ( est.wSettleLineGrp = @pUserLineGrp
                                              OR ma.wViewGrp = @pUserLineGrp
                                            )
                                            AND @pUserLineGrp <> ''
                                          )
                                          OR ( ( @sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
                                                 OR est.wSettleLineGrp = ''
                                               )
                                               AND @pUserLineGrp = '' AND est.wSettleLineGrp = ''
                                             )
										  OR ( --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口
											       (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wViewGrp,'') + ']%' OR ISNULL(ma.wViewGrp,'') = '')
											   AND (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wLineGrp,'') + ']%' OR ISNULL(ma.wLineGrp,'') = '')
                                               AND @pUserLineGrp = '' AND est.wSettleLineGrp = ''
										     )
                                        )
                                    AND ( est.wAgentCodeIn = @pAgentCodeIn
                                          OR @pAgentCodeIn = ''
                                        )
                                    AND ( ma.wCName = @pAgentCName
                                          OR @pAgentCName = ''
                                        )
                                    AND ( est.wPaidCompNo = @pPaidCompNo
                                          OR @pPaidCompNo = 0
                                        )
								--AND ( est.wPaidCageCodeIn = @pPaidCageCodeIn
        --                              OR @pPaidCageCodeIn = ''
        --                            )
                                    AND ( est.wPaidDt >= @pPaidDateFrom
                                          OR @pPaidDateFrom IS NULL
                                        )
                                    AND ( est.wPaidDt <= @pPaidDateTo
                                          OR @pPaidDateTo IS NULL
                                        )
                                    AND ( est.wStatus = @pStatus
                                          OR @pStatus = ''
                                        )
                                    AND ( ( ( @pShowType = 'BFExp'
                                              AND cstds.wCommHKD < 0
                                            )
                                            OR ( @pShowType = 'NoComm'
                                                 AND cstds.wCommHKD = 0
                                               )
                                            OR ( @pShowType = 'HaveComm'
                                                 AND cstds.wCommHKD > 0
                                               )
                                          )
                                          OR @pShowType = ''
                                        )
                            GROUP BY est.wYearMth ,
                                    est.wShift ,
                                    est.wAgentCodeIn ,
                                    est.wStatus ,
                                    est.wPaidCompNo ,
								--est.wPaidCageCodeIn,
                                    est.wPaidDate ,
                                    est.wPaidShift ,
                                    est.wPaidBy ,
                                    est.wPaidDt ,
                                    est.wUpdBy ,
                                    est.wUpdDt ,
                                    est.wSettleLineGrp ,
                                    est.wRecBy ,
                                    est.wRemark ,
                                    est.wRemarkCancel ,
                                    est.wCentralUpdBy ,
                                    est.wAuthBy ,
                                    est.wIVRAuthBy ,
                                    est.wIVRAuthDt ,
                                    est.wCustomerRid ,
                                    est.wGuid ,
                                    ma.wAgentCode ,
                                    ma.wCName ,
                                    cstds.wCommHKD ,
                                    cstds.wRewardsHKD;
            END;
        ELSE
            IF ( @pIsTryRun = 'Y' )
                BEGIN
					;
                    WITH    cteAllSettleTranDtlSum_TryRun
                              AS ( SELECT   RowID ,
                                            wComm ,
                                            wGuid ,
                                            wAgentCodeIn ,
                                            wSettleTranNo ,
                                            wTranType ,
                                            wSettleCurrCode
                                   FROM     dbo.eSettleTranDtlSum_TryRun AS estds WITH ( NOLOCK )
                                   UNION ALL
                                   SELECT   RowID ,
                                            wComm ,
                                            wGuid ,
                                            wAgentCodeIn ,
                                            wSettleTranNo ,
                                            wTranType ,
                                            wSettleCurrCode
                                   FROM     arch.vwSettleTranDtlSum_TryRun AS vstds WITH ( NOLOCK )
                                 ),
                            cteAllSettleTran_TryRun
                              AS ( SELECT   wGuid ,
                                            wAgentCodeIn ,
                                            wSettleTranNo ,
                                            wYearMth ,
                                            wStatus
                                   FROM     dbo.eSettleTran_TryRun AS esttr
                                   UNION ALL
                                   SELECT   wGuid ,
                                            wAgentCodeIn ,
                                            wSettleTranNo ,
                                            wYearMth ,
                                            wStatus
                                   FROM     arch.vwSettleTran_TryRun AS vsttr
                                 )
                        INSERT  INTO #sTemp
                                ( wGuid ,
                                  wAgentCodeIn ,
                                  wCommHKD ,
                                  wRewardsHKD
			                    )
                                SELECT  est.wGuid ,
                                        est.wAgentCodeIn ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid' THEN estds.wComm * mcp.wFxRate
                                                 ELSE 0
                                            END) AS wCommHKD ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid_Rewards' THEN estds.wComm * mcp.wFxRate
                                                 ELSE 0
                                            END) AS wRewardsHKD
                                FROM    cteAllSettleTran_TryRun est
								        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                        LEFT JOIN cteAllSettleTranDtlSum_TryRun estds ON est.wGuid = estds.wGuid
                                                                                         AND est.wAgentCodeIn = estds.wAgentCodeIn
                                                                                         AND estds.wSettleTranNo = est.wSettleTranNo
                                                                                         AND estds.wTranType IN ( 'H_Paid', 'H_Paid_Rewards' )
                                        LEFT JOIN ( SELECT  *
                                                    FROM    dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
                                                  ) mcp ON estds.wSettleCurrCode = mcp.wCurr
                                WHERE   ( est.wYearMth = @pYearMth
                                          OR @pYearMth = ''
                                        )
										AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
									    AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
                                        AND est.wStatus <> 'X'
                                GROUP BY est.wGuid ,
                                        est.wAgentCodeIn;
                    WITH    cteAllSettleTran_TryRun
                              AS ( SELECT   esttr.wYearMth ,
                                            esttr.wShift ,
                                            esttr.wAgentCodeIn ,
                                            esttr.wStatus ,
                                            esttr.wPaidCompNo ,
                                            esttr.wPaidDate ,
                                            esttr.wPaidShift ,
                                            esttr.wPaidBy ,
                                            esttr.wPaidDt ,
                                            esttr.wUpdBy ,
                                            esttr.wUpdDt ,
                                            esttr.wSettleLineGrp ,
                                            esttr.wRecBy ,
                                            esttr.wRemark ,
                                            esttr.wRemarkCancel ,
                                            esttr.wCentralUpdBy ,
                                            esttr.wAuthBy ,
                                            esttr.wIVRAuthBy ,
                                            esttr.wIVRAuthDt ,
                                            esttr.wCustomerRid ,
                                            esttr.wGuid
                                   FROM     dbo.eSettleTran_TryRun AS esttr
                                   UNION ALL
                                   SELECT   vsttr.wYearMth ,
                                            vsttr.wShift ,
                                            vsttr.wAgentCodeIn ,
                                            vsttr.wStatus ,
                                            vsttr.wPaidCompNo ,
                                            vsttr.wPaidDate ,
                                            vsttr.wPaidShift ,
                                            vsttr.wPaidBy ,
                                            vsttr.wPaidDt ,
                                            vsttr.wUpdBy ,
                                            vsttr.wUpdDt ,
                                            vsttr.wSettleLineGrp ,
                                            vsttr.wRecBy ,
                                            vsttr.wRemark ,
                                            vsttr.wRemarkCancel ,
                                            vsttr.wCentralUpdBy ,
                                            vsttr.wAuthBy ,
                                            vsttr.wIVRAuthBy ,
                                            vsttr.wIVRAuthDt ,
                                            vsttr.wCustomerRid ,
                                            vsttr.wGuid
                                   FROM     arch.vwSettleTran_TryRun AS vsttr
                                 )
                        INSERT  INTO #sSettleTranLst
                                ( wYearMth ,
                                  wShift ,
                                  wAgentCodeIn ,
                                  wStatus ,
                                  wPaidCompNo ,
							  --wPaidCageCodeIn,
                                  wPaidDate ,
                                  wPaidShift ,
                                  wPaidBy ,
                                  wPaidDt ,
                                  wUpdBy ,
                                  wUpdDt ,
                                  wSettleLineGrp ,
                                  wRecBy ,
                                  wRemark ,
                                  wRemarkCancel ,
                                  wCentralUpdBy ,
                                  wAuthBy ,
                                  wIVRAuthBy ,
                                  wIVRAuthDt ,
                                  wCustomerRid ,
                                  wGuid ,
                                  wAgentCode ,
                                  wAgentCName ,
                                  wRealCommissionCutoffHKD ,
                                  wRewardsHKD
			                    )
                                SELECT  est.wYearMth ,
                                        est.wShift ,
                                        est.wAgentCodeIn ,
                                        est.wStatus ,
                                        est.wPaidCompNo ,
									--est.wPaidCageCodeIn,
                                        est.wPaidDate ,
                                        est.wPaidShift ,
                                        est.wPaidBy ,
                                        est.wPaidDt ,
                                        est.wUpdBy ,
                                        est.wUpdDt ,
                                        est.wSettleLineGrp ,
                                        est.wRecBy ,
                                        est.wRemark ,
                                        est.wRemarkCancel ,
                                        est.wCentralUpdBy ,
                                        est.wAuthBy ,
                                        est.wIVRAuthBy ,
                                        est.wIVRAuthDt ,
                                        est.wCustomerRid ,
                                        est.wGuid ,
                                        ma.wAgentCode ,
                                        ma.wCName AS wAgentCName ,
                                        cstds.wCommHKD AS wRealCommissionCutoffHKD ,
                                        cstds.wRewardsHKD
                                FROM    cteAllSettleTran_TryRun est
                                        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                        INNER JOIN #sTemp cstds ON cstds.wGuid = est.wGuid
                                                                   AND cstds.wAgentCodeIn = est.wAgentCodeIn
                                WHERE   ( est.wYearMth = @pYearMth
                                          OR @pYearMth = ''
                                        )
                                        AND est.wYearMth >= @sComplexYearMth
										AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
									    AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
                                        AND est.wStatus <> 'X'
                                        AND est.wGuid IS NOT NULL
                                        AND ( ( ( est.wSettleLineGrp = @pUserLineGrp
                                                  OR ma.wViewGrp = @pUserLineGrp
                                                )
                                                AND @pUserLineGrp <> ''
                                              )
                                              OR ( ( @sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
                                                     OR est.wSettleLineGrp = '' AND est.wSettleLineGrp = ''
                                                   )
                                                   AND @pUserLineGrp = ''
                                                 )
											  OR ( --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口
													   (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wViewGrp,'') + ']%' OR ISNULL(ma.wViewGrp,'') = '')
												   AND (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wLineGrp,'') + ']%' OR ISNULL(ma.wLineGrp,'') = '')
												   AND @pUserLineGrp = '' AND est.wSettleLineGrp = ''
										       )
                                            )
                                        AND ( est.wAgentCodeIn = @pAgentCodeIn
                                              OR @pAgentCodeIn = ''
                                            )
                                        AND ( ma.wCName = @pAgentCName
                                              OR @pAgentCName = ''
                                            )
                                        AND ( est.wPaidCompNo = @pPaidCompNo
                                              OR @pPaidCompNo = 0
                                            )
									--AND ( est.wPaidCageCodeIn = @pPaidCageCodeIn
									--	  OR @pPaidCageCodeIn = ''
									--	)			
                                        AND ( est.wPaidDt >= @pPaidDateFrom
                                              OR @pPaidDateFrom IS NULL
                                            )
                                        AND ( est.wPaidDt <= @pPaidDateTo
                                              OR @pPaidDateTo IS NULL
                                            )
                                        AND ( est.wStatus = @pStatus
                                              OR @pStatus = ''
                                            )
                                        AND ( ( ( @pShowType = 'BFExp'
                                                  AND cstds.wCommHKD < 0
                                                )
                                                OR ( @pShowType = 'NoComm'
                                                     AND cstds.wCommHKD = 0
                                                   )
                                                OR ( @pShowType = 'HaveComm'
                                                     AND cstds.wCommHKD > 0
                                                   )
                                              )
                                              OR @pShowType = ''
                                            )
                                GROUP BY est.wYearMth ,
                                        est.wShift ,
                                        est.wAgentCodeIn ,
                                        est.wStatus ,
                                        est.wPaidCompNo ,
									--est.wPaidCageCodeIn,
                                        est.wPaidDate ,
                                        est.wPaidShift ,
                                        est.wPaidBy ,
                                        est.wPaidDt ,
                                        est.wUpdBy ,
                                        est.wUpdDt ,
                                        est.wSettleLineGrp ,
                                        est.wRecBy ,
                                        est.wRemark ,
                                        est.wRemarkCancel ,
                                        est.wCentralUpdBy ,
                                        est.wAuthBy ,
                                        est.wIVRAuthBy ,
                                        est.wIVRAuthDt ,
                                        est.wCustomerRid ,
                                        est.wGuid ,
                                        ma.wAgentCode ,
                                        ma.wCName ,
                                        cstds.wCommHKD ,
                                        cstds.wRewardsHKD;
                END;

        INSERT  INTO #sSettleTranAgentLst
                ( wAgentCodeIn
                )
                SELECT  s.wAgentCodeIn
                FROM    #sSettleTranLst s
                GROUP BY s.wAgentCodeIn;

        INSERT  INTO #sIOU
                ( wAgentCodeIn ,
                  wIOUAmt
                )
                SELECT  iou.wAgentCodeIn ,
                        SUM(iou.wAmountHKD - iou.wTotSetAmtHKD) AS wIOUAmt
                FROM    dbo.eIOUTran iou
                        INNER JOIN #sSettleTranAgentLst estl ON iou.wAgentCodeIn = estl.wAgentCodeIn
                WHERE   iou.wTranType IN ( 'IO', 'SO', 'CIO' )--'PO' 暫時不上， 因爲只是上OP#37398
                        AND iou.wStatus = 'O'
                GROUP BY iou.wAgentCodeIn;

        WITH    cteAllIOUPenalty
                  AS ( SELECT   wInAmtHKD ,
                                wTotSettleAmtHKD ,
                                wAgentCodeIn ,
                                wActionType ,
                                wStatus ,
                                wDisable_Permanent ,
                                wDisable_Current ,
                                wMType
                       FROM     dbo.eIOUPenalty AS eip
                       UNION ALL
                       SELECT   wInAmtHKD ,
                                wTotSettleAmtHKD ,
                                wAgentCodeIn ,
                                wActionType ,
                                wStatus ,
                                wDisable_Permanent ,
                                wDisable_Current ,
                                wMType
                       FROM     arch.vwIOUPenalty AS vip
                     )
            INSERT  INTO #sIOUPenalty
                    ( wAgentCodeIn ,
                      wIOUPenalty
                    )
                    SELECT  estl.wAgentCodeIn ,
                            ISNULL(SUM(( eip.wInAmtHKD - eip.wTotSettleAmtHKD )), 0) AS wIOUPenalty
                    FROM    #sSettleTranAgentLst estl
                            INNER JOIN cteAllIOUPenalty eip ON estl.wAgentCodeIn = eip.wAgentCodeIn
                                                               AND ISNULL(eip.wActionType, '') = ''
                                                               AND eip.wStatus = 'O'
                                                               AND eip.wDisable_Permanent != 1
                                                               AND eip.wDisable_Current != 1
                                                               AND ISNULL(eip.wMType, 'IOU') = 'IOU'
                    GROUP BY estl.wAgentCodeIn;

        WITH    cteAllBFTran
                  AS ( SELECT   ebt.wAgentCodeIn ,
                                ebt.wInAmtHKD ,
                                ebt.wTotSetAmtHKD ,
                                ebt.wItemGrp ,
                                ebt.wStatus
                       FROM     dbo.eBFTran AS ebt
                       UNION ALL
                       SELECT   vbt.wAgentCodeIn ,
                                vbt.wInAmtHKD ,
                                vbt.wTotSetAmtHKD ,
                                vbt.wItemGrp ,
                                vbt.wStatus
                       FROM     arch.vwBFTran AS vbt
                     )
            INSERT  INTO #sBFTran
                    ( wAgentCodeIn ,
                      wBFExpAmt
                    )
                    SELECT  bft.wAgentCodeIn ,
                            SUM(bft.wInAmtHKD - bft.wTotSetAmtHKD) AS wBFExpAmt
                    FROM    cteAllBFTran bft
                            INNER JOIN #sSettleTranAgentLst estl ON bft.wAgentCodeIn = estl.wAgentCodeIn
                    WHERE   bft.wItemGrp = 'BFEXP'
                            AND bft.wStatus = 'O'
                    GROUP BY bft.wAgentCodeIn;

	-- M特批佣金 's Flag
	---------------------------------------------------------------------------------------
	/*WITH    cteSettleItemSet
          AS ( SELECT   esis.wCompNo ,
                        esis.wCageCodeIn ,
                        esis.wCurrCode ,
                        esis.wRollTypeCode ,				        
                        esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,				
                        esis.wCommRate10
               FROM     dbo.eSettleItemSet esis WITH ( NOLOCK )
			   --INNER JOIN dbo.mSettlePeriod msp WITH ( NOLOCK ) ON msp.wPeriodCodeIn =esis.wPeriodCodeIn AND msp.wYear + msp.wMonth = @pYearMth		
               WHERE    esis.wType = 'D'
                        AND (esis.wExpireYearMth = '' OR esis.wExpireYearMth>=@pYearMth)
                        AND esis.wLineGrp = ''
                        AND esis.wRollTypeCode <> 'C'
						AND esis.wEffectYearMth<=@pYearMth					
             ),
        cteAllIOURateDiff
          AS ( SELECT   esis.wCompNo ,
                        esis.wCageCodeIn ,
                        esis.wCurrCode ,
                        esis.wRollTypeCode ,
                        esis.wPlayType ,
                        esis.wAgentCodeIn ,
                        --dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn, esis.wAgentCodeIn02, esis.wAgentCodeIn10, esis.wCommRate02, esis.wCommRate10, csis.wShareCommRate, csis.wCommRate10) AS wBasicRate ,
                       -- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn, esis.wAgentCodeIn02, esis.wAgentCodeIn10, esis.wCommRate02, esis.wCommRate10, csis.wShareCommRate, csis.wCommRate10) AS wIOURateDiff
					   --2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
						dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn, esis.wAgentCodeIn02, esis.wAgentCodeIn10, esis.wCommRate02, esis.wCommRate10, csis.wShareCommRate, csis.wCommRate10) AS wBasicRate ,
                        dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn, esis.wAgentCodeIn02, esis.wAgentCodeIn10, esis.wCommRate02, esis.wCommRate10, csis.wShareCommRate, csis.wCommRate10) AS wIOURateDiff
               FROM     cteSettleItemSet csis WITH ( NOLOCK )
                        INNER JOIN dbo.eSettleItemSet esis WITH ( NOLOCK ) ON esis.wCompNo = csis.wCompNo
                                                                              AND esis.wCageCodeIn = csis.wCageCodeIn
                                                                              AND esis.wRollTypeCode = csis.wRollTypeCode
                                                                              AND esis.wCurrCode = csis.wCurrCode
						--INNER JOIN dbo.mSettlePeriod msp WITH ( NOLOCK ) ON msp.wPeriodCodeIn =esis.wPeriodCodeIn AND msp.wYear + msp.wMonth = @pYearMth
						INNER JOIN #sSettleTranAgentLst ag ON ag.wAgentCodeIn=esis.wAgentCodeIn
               WHERE   
                        esis.wExpireYearMth = ''
                        AND esis.wRollTypeCode <> 'C'
                        AND esis.wType = 'I'
                        AND esis.wStatus = 'C'
             ),
        cteAllIOURateDiffGroup
          AS ( SELECT   aird.wAgentCodeIn
               FROM     cteAllIOURateDiff aird
               WHERE    aird.wIOURateDiff > 0
               GROUP BY aird.wAgentCodeIn
             )
    SELECT  a.wAgentCodeIn 
	INTO #sExtraCommByAgent
    FROM    cteAllIOURateDiffGroup AS t
            INNER JOIN dbo.mAgent a WITH ( NOLOCK ) ON t.wAgentCodeIn = a.wAgentCodeIn
    ORDER BY a.wAgentCode_Display;*/

        WITH    cteSettltranDtl
                  AS ( SELECT   estdtr.wAgentCodeIn
                       FROM     dbo.eSettleTranDtl_TryRun estdtr WITH ( NOLOCK )
                       WHERE    @pIsTryRun = 'Y'
                                AND estdtr.wYearMth = @pYearMth
                                AND ( @pAgentCodeIn = ''
                                      OR estdtr.wAgentCodeIn = @pAgentCodeIn
                                    )
                                AND estdtr.wSettleLineGrp = ''
                                AND ( estdtr.wI_CommRateIOUSpecial > 0
                                      OR estdtr.wCI_CommRateIOUSpecial > 0
                                      OR estdtr.wS_CommRateIOUSpecial > 0
                                    )
                       UNION
                       SELECT   estdtr.wAgentCodeIn
                       FROM     dbo.eSettleTranDtl estdtr WITH ( NOLOCK )
                       WHERE    @pIsTryRun = 'N'
                                AND estdtr.wYearMth = @pYearMth
                                AND ( @pAgentCodeIn = ''
                                      OR estdtr.wAgentCodeIn = @pAgentCodeIn
                                    )
                                AND estdtr.wSettleLineGrp = ''
                                AND ( estdtr.wI_CommRateIOUSpecial > 0
                                      OR estdtr.wCI_CommRateIOUSpecial > 0
                                      OR estdtr.wS_CommRateIOUSpecial > 0
                                    )
                     )
            SELECT  d.wAgentCodeIn
            INTO    #sExtraCommByAgent
            FROM    cteSettltranDtl d
            GROUP BY d.wAgentCodeIn;


	-------------------------
	----------------------------------------------------------
	--SELECT * FROM dbo.#sSettleTranLst sstl RETURN;
	-- Response
        IF ( @pIsTryRun = 'N' )
            BEGIN
		
                ;
                WITH    cteAllSettleTranDtlSum
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wSettleCurrCode ,
                                        wComm ,
                                        wSettleTranNo ,
                                        wTranType
                               FROM     dbo.eSettleTranDtlSum AS estds WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wSettleCurrCode ,
                                        wComm ,
                                        wSettleTranNo ,
                                        wTranType
                               FROM     arch.vwSettleTranDtlSum AS vstds WITH ( NOLOCK )
                             ),
                        cteAllSettleTran
                          AS ( SELECT   wYearMth ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wStatus
                               FROM     dbo.eSettleTran AS est
                               UNION ALL
                               SELECT   wYearMth ,
                                        wAgentCodeIn ,
                                        wSettleTranNo ,
                                        wStatus
                               FROM     arch.vwSettleTran AS vst
                             ),
                        cte_SettleTran
                          AS ( SELECT   estds.wAgentCodeIn ,
                                        sstl.wYearMth ,
                                        estds.wSettleCurrCode AS wCurrCode ,
                                        mc.wCName AS wCurrCName ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid' THEN estds.wComm
                                                 ELSE 0
                                            END) AS wComm ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid_Rewards' THEN estds.wComm
                                                 ELSE 0
                                            END) AS wRewards
                               FROM     cteAllSettleTran sstl
                                        INNER JOIN #sSettleTranLst estl ON sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                           AND sstl.wYearMth = estl.wYearMth
                                        INNER JOIN cteAllSettleTranDtlSum estds ON sstl.wAgentCodeIn = estds.wAgentCodeIn
                                                                                   AND estds.wSettleTranNo = sstl.wSettleTranNo
                                                                                   AND estds.wTranType IN ( 'H_Paid', 'H_Paid_Rewards' )
                                        INNER JOIN dbo.mCurrency mc ON mc.wCurrCode = estds.wSettleCurrCode
                               WHERE    sstl.wStatus <> 'X'
                               GROUP BY estds.wAgentCodeIn ,
                                        sstl.wYearMth ,
                                        estds.wSettleCurrCode ,
                                        mc.wCName
                             ),
                        tResult
                          AS ( SELECT   estl.wYearMth ,
                                        estl.wShift ,
                                        estl.wAgentCodeIn ,
                                        estl.wStatus ,
                                        estl.wPaidCompNo ,
                                        estl.wPaidCageCodeIn ,
                                        estl.wPaidDate ,
                                        estl.wPaidShift ,
                                        estl.wPaidBy ,
                                        estl.wPaidDt ,
                                        estl.wUpdBy ,
                                        estl.wUpdDt ,
                                        estl.wSettleLineGrp ,
                                        estl.wRecBy ,
                                        estl.wRemark ,
                                        estl.wRemarkCancel ,
                                        estl.wCentralUpdBy ,
                                        estl.wAuthBy ,
                                        estl.wIVRAuthBy ,
                                        estl.wIVRAuthDt ,
                                        estl.wCustomerRid ,
                                        estl.wGuid ,
                                        estl.wAgentCode ,
                                        estl.wAgentCName ,
                                        estl.wRealCommissionCutoffHKD ,
                                        estl.wRewardsHKD ,
                                        ( SELECT    CAST(dSum.wCurrCName AS NVARCHAR) + ':' + CAST(CAST(dSum.wComm / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
                                          FROM      ( SELECT    sstl.wCurrCName ,
                                                                sstl.wComm
                                                      FROM      cte_SettleTran sstl
                                                      WHERE     sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wSalaryStr ,
                                        ( SELECT    CAST(dSum.wCurrCName AS NVARCHAR) + ':' + CAST(CAST(dSum.wRewards / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
                                          FROM      ( SELECT    sstl.wCurrCName ,
                                                                sstl.wRewards
                                                      FROM      cte_SettleTran sstl
                                                      WHERE     sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wRewardsStr ,
                                        ISNULL(iou.wIOUAmt, 0) AS wIOUAmt ,
                                        ISNULL(ioup.wIOUPenalty, 0) AS wIOUPenaltyAmt ,
                                        ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt ,
                                        u.wCName AS wPaidByCName ,
                                        u.wName AS wPaidByEName ,
                                        c.wCName AS wPaidCompCName ,
                                        c.wEName AS wPaidCompEName ,
                                        cg.wCName AS wPaidCageCName ,
                                        cg.wEName AS wPaidCageEName ,
                                        a.wEName AS wAgentEName ,
                                        a.wViewGrp ,
                                        a.wAgentCode_Display ,
                                        cent.wCName AS wCentralUpdbyCName ,
                                        auth.wCName AS wAuthByCName ,
                                        ivr.wCName AS wIVRAuthByCName ,
                                        ( CASE WHEN estl.wCustomerRid IS NULL THEN estl.wRecBy
                                               ELSE cust.wCustCName
                                          END ) AS wRecByCName ,
                                        ( CASE WHEN secba.wAgentCodeIn IS NOT NULL THEN 'Y'
                                               ELSE 'N'
                                          END ) AS wIsExtraComm
                               FROM     #sSettleTranLst estl
                                        LEFT JOIN dbo.mAgent a ON estl.wAgentCodeIn = a.wAgentCodeIn
                                        LEFT JOIN dbo.mUsr u ON estl.wPaidBy = u.RowID
                                        LEFT JOIN #sIOU iou ON iou.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c ON estl.wPaidCompNo = c.wCompNo
                                        LEFT JOIN dbo.mCage cg ON estl.wPaidCageCodeIn = cg.wCageCodeIn
                                        LEFT JOIN dbo.mUsr cent ON estl.wCentralUpdBy = cent.RowID
                                        LEFT JOIN dbo.mUsr auth ON estl.wAuthBy = auth.RowID
                                        LEFT JOIN dbo.mAgent ivr ON estl.wIVRAuthBy = ivr.wAgentCodeIn
                                        LEFT JOIN dbo.mCustomer cust ON estl.wCustomerRid = cust.RowID
                                        LEFT JOIN #sBFTran bfexp ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN #sIOUPenalty ioup ON ioup.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN #sExtraCommByAgent secba ON secba.wAgentCodeIn = estl.wAgentCodeIn
                             ),
                        tCount
                          AS ( SELECT   wCnt = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  t.* ,
                            tCount.wCnt
                    FROM    tResult t ,
                            tCount
                    ORDER BY CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) > 0 THEN t.wAgentCode
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) > 0 THEN t.wAgentCode
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) > 0 THEN t.wAgentCode_Display
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) > 0 THEN t.wAgentCode_Display
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) > 0 THEN t.wAgentCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) > 0 THEN t.wAgentCName
                            END ,
                            CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) > 0 THEN t.wYearMth
                            END DESC ,
                            CASE WHEN CHARINDEX('|wYearMth|', @pSort) > 0 THEN t.wYearMth
                            END ,
                            CASE WHEN CHARINDEX('|wSalaryStr_DESC|', @pSort) > 0 THEN t.wSalaryStr
                            END DESC ,
                            CASE WHEN CHARINDEX('|wSalaryStr|', @pSort) > 0 THEN t.wSalaryStr
                            END ,
                            CASE WHEN CHARINDEX('|wIOUAmt_DESC|', @pSort) > 0 THEN t.wIOUAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUAmt|', @pSort) > 0 THEN t.wIOUAmt
                            END ,
                            CASE WHEN CHARINDEX('|wIOUPenaltyAmt|', @pSort) > 0 THEN t.wIOUAmt
                            END ,
                            CASE WHEN CHARINDEX('|wBFExpAmt_DESC|', @pSort) > 0 THEN t.wBFExpAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wBFExpAmt|', @pSort) > 0 THEN t.wBFExpAmt
                            END ,
                            CASE WHEN CHARINDEX('|wPaidByCName_DESC|', @pSort) > 0 THEN t.wPaidByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidByCName|', @pSort) > 0 THEN t.wPaidByCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidCompCName_DESC|', @pSort) > 0 THEN t.wPaidCompCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCompCName|', @pSort) > 0 THEN t.wPaidCompCName
                            END ,

							--
                            CASE WHEN CHARINDEX('|wPaidCageCName_DESC|', @pSort) > 0 THEN t.wPaidCageCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCageCName|', @pSort) > 0 THEN t.wPaidCageCName
                            END ,
							--
                            CASE WHEN CHARINDEX('|wPaidShift_DESC|', @pSort) > 0 THEN t.wPaidShift
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidShift|', @pSort) > 0 THEN t.wPaidShift
                            END ,
                            CASE WHEN CHARINDEX('|wPaidDt_DESC|', @pSort) > 0 THEN t.wPaidDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidDt|', @pSort) > 0 THEN t.wPaidDt
                            END ,
                            CASE WHEN CHARINDEX('|wRecByCName_DESC|', @pSort) > 0 THEN t.wRecByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wRecByCName|', @pSort) > 0 THEN t.wRecByCName
                            END ,
                            CASE WHEN CHARINDEX('|wAuthByCName_DESC|', @pSort) > 0 THEN t.wAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAuthByCName|', @pSort) > 0 THEN t.wAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName_DESC|', @pSort) > 0 THEN t.wIVRAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName|', @pSort) > 0 THEN t.wIVRAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt_DESC|', @pSort) > 0 THEN t.wIVRAuthDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt|', @pSort) > 0 THEN t.wIVRAuthDt
                            END
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
                OPTION  ( RECOMPILE );
            END;
        ELSE
            BEGIN
		;
                ;
                WITH    cteAllSettleTranDtlSum_TryRun
                          AS ( SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wSettleCurrCode ,
                                        wComm ,
                                        wSettleTranNo ,
                                        wTranType
                               FROM     dbo.eSettleTranDtlSum_TryRun AS estds WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wAgentCodeIn ,
                                        wSettleCurrCode ,
                                        wComm ,
                                        wSettleTranNo ,
                                        wTranType
                               FROM     arch.vwSettleTranDtlSum_TryRun AS vstds WITH ( NOLOCK )
                             ),
                        cte_SettleTran
                          AS ( SELECT   estds.wAgentCodeIn ,
                                        sstl.wYearMth ,
                                        estds.wSettleCurrCode AS wCurrCode ,
                                        mc.wCName AS wCurrCName ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid' THEN estds.wComm
                                                 ELSE 0
                                            END) AS wComm ,
                                        SUM(CASE WHEN estds.wTranType = 'H_Paid_Rewards' THEN estds.wComm
                                                 ELSE 0
                                            END) AS wRewards
                               FROM     dbo.eSettleTran_TryRun sstl
                                        INNER JOIN #sSettleTranLst estl ON sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                           AND sstl.wYearMth = estl.wYearMth
                                        INNER JOIN cteAllSettleTranDtlSum_TryRun estds ON sstl.wAgentCodeIn = estds.wAgentCodeIn
                                                                                          AND estds.wSettleTranNo = sstl.wSettleTranNo
                                                                                          AND estds.wTranType IN ( 'H_Paid', 'H_Paid_Rewards' )
                                        INNER JOIN dbo.mCurrency mc ON mc.wCurrCode = estds.wSettleCurrCode
                               WHERE    sstl.wStatus <> 'X'
                               GROUP BY estds.wAgentCodeIn ,
                                        sstl.wYearMth ,
                                        estds.wSettleCurrCode ,
                                        mc.wCName
                             ),
                        tResult
                          AS ( SELECT   estl.wYearMth ,
                                        estl.wShift ,
                                        estl.wAgentCodeIn ,
                                        estl.wStatus ,
                                        estl.wPaidCompNo ,
                                        estl.wPaidCageCodeIn ,
                                        estl.wPaidDate ,
                                        estl.wPaidShift ,
                                        estl.wPaidBy ,
                                        estl.wPaidDt ,
                                        estl.wUpdBy ,
                                        estl.wUpdDt ,
                                        estl.wSettleLineGrp ,
                                        estl.wRecBy ,
                                        estl.wRemark ,
                                        estl.wRemarkCancel ,
                                        estl.wCentralUpdBy ,
                                        estl.wAuthBy ,
                                        estl.wIVRAuthBy ,
                                        estl.wIVRAuthDt ,
                                        estl.wCustomerRid ,
                                        estl.wGuid ,
                                        estl.wAgentCode ,
                                        estl.wAgentCName ,
                                        estl.wRealCommissionCutoffHKD ,
                                        estl.wRewardsHKD ,
                                        ( SELECT    CAST(dSum.wCurrCName AS NVARCHAR) + ':' + CAST(CAST(dSum.wComm / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
                                          FROM      ( SELECT    *
                                                      FROM      cte_SettleTran sstl
                                                      WHERE     sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wSalaryStr ,
                                        ( SELECT    CAST(dSum.wCurrCName AS NVARCHAR) + ':' + CAST(CAST(dSum.wRewards / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
                                          FROM      ( SELECT    sstl.wCurrCName ,
                                                                sstl.wRewards
                                                      FROM      cte_SettleTran sstl
                                                      WHERE     sstl.wAgentCodeIn = estl.wAgentCodeIn
                                                                AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wRewardsStr ,
                                        ISNULL(iou.wIOUAmt, 0) AS wIOUAmt ,
                                        ISNULL(ioup.wIOUPenalty, 0) AS wIOUPenaltyAmt ,
                                        ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt ,
                                        u.wCName AS wPaidByCName ,
                                        u.wName AS wPaidByEName ,
                                        c.wCName AS wPaidCompCName ,
                                        c.wEName AS wPaidCompEName ,
                                        cg.wCName AS wPaidCageCName ,
                                        cg.wEName AS wPaidCageEName ,
                                        a.wEName AS wAgentEName ,
                                        a.wViewGrp ,
                                        a.wAgentCode_Display ,
                                        cent.wCName AS wCentralUpdbyCName ,
                                        auth.wCName AS wAuthByCName ,
                                        ivr.wCName AS wIVRAuthByCName ,
                                        ( CASE WHEN estl.wCustomerRid IS NULL THEN estl.wRecBy
                                               ELSE cust.wCustCName
                                          END ) AS wRecByCName ,
                                        ( CASE WHEN secba.wAgentCodeIn IS NOT NULL THEN 'Y'
                                               ELSE 'N'
                                          END ) AS wIsExtraComm
                               FROM     #sSettleTranLst estl
                                        LEFT JOIN dbo.mAgent a ON estl.wAgentCodeIn = a.wAgentCodeIn
                                        LEFT JOIN dbo.mUsr u ON estl.wPaidBy = u.RowID
                                        LEFT JOIN #sIOU iou ON iou.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN dbo.mCompany c ON estl.wPaidCompNo = c.wCompNo
                                        LEFT JOIN dbo.mCage cg ON estl.wPaidCageCodeIn = cg.wCageCodeIn
                                        LEFT JOIN dbo.mUsr cent ON estl.wCentralUpdBy = cent.RowID
                                        LEFT JOIN dbo.mUsr auth ON estl.wAuthBy = auth.RowID
                                        LEFT JOIN dbo.mAgent ivr ON estl.wIVRAuthBy = ivr.wAgentCodeIn
                                        LEFT JOIN dbo.mCustomer cust ON estl.wCustomerRid = cust.RowID
                                        LEFT JOIN #sBFTran bfexp ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN #sIOUPenalty ioup ON ioup.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN #sExtraCommByAgent secba ON secba.wAgentCodeIn = estl.wAgentCodeIn
                             ),
                        tCount
                          AS ( SELECT   wCnt = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  t.* ,
                            tCount.wCnt
                    FROM    tResult t ,
                            tCount
                    ORDER BY CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) = 1 THEN t.wAgentCode
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) = 1 THEN t.wAgentCode
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) = 1 THEN t.wAgentCode_Display
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) = 1 THEN t.wAgentCode_Display
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) = 1 THEN t.wAgentCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) = 1 THEN t.wAgentCName
                            END ,
                            CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) = 1 THEN t.wYearMth
                            END DESC ,
                            CASE WHEN CHARINDEX('|wYearMth|', @pSort) = 1 THEN t.wYearMth
                            END ,
                            CASE WHEN CHARINDEX('|wSalaryStr_DESC|', @pSort) = 1 THEN t.wSalaryStr
                            END DESC ,
                            CASE WHEN CHARINDEX('|wSalaryStr|', @pSort) = 1 THEN t.wSalaryStr
                            END ,
                            CASE WHEN CHARINDEX('|wIOUAmt_DESC|', @pSort) = 1 THEN t.wIOUAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUAmt|', @pSort) = 1 THEN t.wIOUAmt
                            END ,
                            CASE WHEN CHARINDEX('|wIOUPenaltyAmt|', @pSort) > 0 THEN t.wIOUAmt
                            END ,
                            CASE WHEN CHARINDEX('|wBFExpAmt_DESC|', @pSort) = 1 THEN t.wBFExpAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wBFExpAmt|', @pSort) = 1 THEN t.wBFExpAmt
                            END ,
                            CASE WHEN CHARINDEX('|wPaidByCName_DESC|', @pSort) = 1 THEN t.wPaidByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidByCName|', @pSort) = 1 THEN t.wPaidByCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidCompCName_DESC|', @pSort) > 1 THEN t.wPaidCompCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCompCName|', @pSort) > 1 THEN t.wPaidCompCName
                            END ,
							--
                            CASE WHEN CHARINDEX('|wPaidCageCName_DESC|', @pSort) > 1 THEN t.wPaidCageCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCageCName|', @pSort) > 1 THEN t.wPaidCageCName
                            END ,
							--
                            CASE WHEN CHARINDEX('|wPaidShift_DESC|', @pSort) > 1 THEN t.wPaidShift
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidShift|', @pSort) > 1 THEN t.wPaidShift
                            END ,
                            CASE WHEN CHARINDEX('|wPaidDt_DESC|', @pSort) > 1 THEN t.wPaidDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidDt|', @pSort) > 1 THEN t.wPaidDt
                            END ,
                            CASE WHEN CHARINDEX('|wRecByCName_DESC|', @pSort) > 1 THEN t.wRecByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wRecByCName|', @pSort) > 1 THEN t.wRecByCName
                            END ,
                            CASE WHEN CHARINDEX('|wAuthByCName_DESC|', @pSort) > 1 THEN t.wAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAuthByCName|', @pSort) > 1 THEN t.wAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName_DESC|', @pSort) > 1 THEN t.wIVRAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName|', @pSort) > 1 THEN t.wIVRAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt_DESC|', @pSort) > 1 THEN t.wIVRAuthDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt|', @pSort) > 1 THEN t.wIVRAuthDt
                            END
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
                OPTION  ( RECOMPILE );
            END;

	----------------------------------------------------------
        IF OBJECT_ID('tempdb..#sSettleTranLst') IS NOT NULL
            DROP TABLE #sSettleTranLst;
        IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
            DROP TABLE #sTemp;
        IF OBJECT_ID('tempdb..#sSettleTranAgentLst') IS NOT NULL
            DROP TABLE #sSettleTranAgentLst;
        IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
            DROP TABLE #sIOU;
        IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
            DROP TABLE #sIOUPenalty;
        IF OBJECT_ID('tempdb..#sBFTran') IS NOT NULL
            DROP TABLE #sBFTran;
        IF OBJECT_ID('tempdb..#sExtraCommByAgent') IS NOT NULL
            DROP TABLE #sExtraCommByAgent;
    END;

GO
