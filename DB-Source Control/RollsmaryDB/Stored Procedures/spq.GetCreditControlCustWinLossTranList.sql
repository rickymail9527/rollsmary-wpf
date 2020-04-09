SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- exec [spq].[GetCreditControlCustWinLossTranList] '','','20140101','20160101','','','','',20,1,''
CREATE PROCEDURE [spq].[GetCreditControlCustWinLossTranList]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp AS VARCHAR(2) ,
      @pStartDate AS DATETIME ,
      @pEndDate AS DATETIME ,
      @pPlayType AS VARCHAR(10) ,
      @pChipType AS VARCHAR(1) ,
	  @pIncludeDownLine CHAR(1),
      @pSort AS VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg AS NVARCHAR(100) OUTPUT
	)
AS
    BEGIN TRY
	--begin
	--Declare @Result table
	--(
	--	RowID bigInt,
	--	wCompLocation nvarchar(30),
	--	wCompLocationGrp varchar(15),
	--	wCompNo	int,
	--	wCageCodeIn varchar(14),
	--	wRollTranNo varchar(14),
	--	wDate date,
	--	wCustName nvarchar(30),
	--	wCapitalAmt numeric(18,4),
	--	wCapitalRemark nvarchar(1000),
	--	wLeaveRemark nvarchar(200),
	--	wCustRemark nvarchar(200),
	--	wLikeRemark nvarchar(200),
	--	wStartTime datetime,
	--	wEndTime	datetime,
	--	wWinLoss numeric(18,4),
	--	wWinLossHKD numeric(18,4),
	--	wTableCodeIn varchar(14),
	--	wRealStartTime datetime,
	--	wCurrCode varchar(3),
	--	wFxRate numeric(12,6),
	--	wOperateType varchar(5),
	--	wPlayType varchar(10),
	--	wRealEndTime datetime,
	--	wStatus char(1),
	--	wRemark nvarchar(200),
	--	wUpdBy bigint,
	--	wUpdDt datetime,
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCardCode nvarchar(5),
	--	wLineGrp nvarchar(10),
	--	wViewGrp nvarchar(10),
	--	wAgentCName nvarchar(50),
	--	wAgentEName nvarchar(40),
	--	wCreateDate date,
	--	wAccountType varchar(10),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20),
	--	wMthInterestAmt numeric(18,6),
	--	wStoreCashChip numeric(18,6),
	--	wCustomerRid bigint,
	--	wAgentStaffName nvarchar(50),
	--	wUpdByCName nvarchar(30),
	--	wCompCName nvarchar(30),
	--	wCageCName nvarchar(30),
	--	wRollingAmt numeric(18,6),
	--	wBatchNo varchar(14),
	--	wAgentCode_Display nvarchar(30),
	--	wTableName nvarchar(30),
	--	wRoomCName nvarchar(50),
	--	wEliteCodeIn varchar(14),
	--	wIsOperateTran char(1),
	--	wOperateTranDtlRID bigint,
	--	wOpStatusOperate varchar(5),
	--	wOpStatusPlace varchar(5),
	--	wOPAmount numeric(18,4),
	--	wOpRolling numeric(18,4),
	--	wOpWinLoss numeric(18,4),
	--	wRouteUsrID varchar(50),
	--	wRouteSessionID varchar(50),
	--	wRefNoBPlay varchar(200),
	--	wBPlaySeqNo int,
	--	wAgentType varchar(15),
	--	wCnt int
	--)
	-- Select * from @Result

        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pStartDate)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheBPlayTran VARCHAR(1),
				--@sUseArcheCustWinLossTran VARCHAR(1),
				@sUseArcheRollTran VARCHAR(1);

		--SET @sTable = 'eCustWinLossTran';
		--SET @sDateTime = @pStartDate ;
		--EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
		--					@pDateTime = @sDateTime,  -- varchar(20)
		--					@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = ISNULL(@pStartDate, '1900-01-01') ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheBPlayTran OUTPUT;

		SET @sTable = 'eRollTran';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;		
						        
		DECLARE @sOpNewDbFlow  VARCHAR(1);
		SET @sOpNewDbFlow =  RollsMary.[dbo].[fnGetIsOpNewDbFlow]();

        SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wStartTime_DESC|'
                          ELSE @pSort
                     END
        SET @pPlayType = ISNULL(@pPlayType, '')
		
		CREATE TABLE #sAgentLvl(
			wAgentCodeIn  VARCHAR(14)
		)
		
		DECLARE @sDefaultMainCompNo AS INT
		Declare @sYearMth AS VARCHAR(6)

		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(0, '')
		
		SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo);
	

	IF (@pIncludeDownLine = 'Y') BEGIN
		INSERT INTO #sAgentLvl
		SELECT mal.wAgentCodeIn
		 FROM  dbo.mAgentLevel mal
		WHERE    mal.wLvlAgentCodeIn = @pAgentCodeIn
				
                AND ( mal.wEffectYearMth <= @sYearMth
                AND ( mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth))
	END
	ELSE BEGIN
		INSERT INTO #sAgentLvl
		SELECT @pAgentCodeIn
	END

	create table #sCustWinLossTran
	(
		RowID	bigint,
		wCompNo	int	,
		wCageCodeIn	varchar(14),
		wRollTranNo	varchar(14)	,
		wDate	date,
		wCapitalAmt	NUMERIC(18,4),
		wCapitalRemark	NVARCHAR(1000),
		wLeaveRemark	NVARCHAR(200),
		wCustRemark	nvarchar(500) ,
		wLikeRemark	NVARCHAR(200),
		wStartTime	datetime2(7),
		wEndTime	datetime2(7),
		wWinLoss	NUMERIC(18,4),
		wFxRate	numeric(12, 6),
		wTableCodeIn	bigint,
		wRealStartTime	datetime2(7),
		wRealEndTime	datetime2(7),
		wCurrCode	varchar(3),
		wAgentType	varchar(15)	,
		wOperateType	varchar(5)	,
		wPlayType	varchar(10)	,
		wStatus	char(1)	,
		wRemark	nvarchar(500),
		wUpdBy	bigint,
		wUpdDt	datetime2(7),
		wCustomerRid	bigint,
		wRollingAmt	numeric(18, 4),
		wBatchNo	VARCHAR(14),
		wRouteUsrID	varchar(50)	,
		wRouteSessionID	VARCHAR(50)	,
		whaveEditLog	CHAR(1)	,
	)

		;WITH    cteAgentBal
                  AS ( SELECT   mab.wAgentCodeIn ,
                                mab.wCurrCode ,
                                SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                                SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                       FROM     RollsMary.dbo.mAgentBal AS mab
                                INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
                       GROUP BY mab.wAgentCodeIn ,
                                mab.wCurrCode
                     ),
				cteAllRollTran AS
					(
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
						UNION ALL
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.dbo.eRollTran WITH (nolock)
					),
				 cteAllBplayTranDtl AS
				 (
					SELECT RowID, wSeqNo FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
					UNION ALL
					SELECT RowID, wSeqNo FROM RollsMary.arch.vwBPlayTranDtl AS vbptd WHERE @sUseArcheBPlayTran = 'Y'
				 ),cteWinLosshaveEditLog AS(
					 SELECT 
						DISTINCT pt.RowID ,
						'Y' AS haveEditLog
					FROM SUNERP.dbo.PitTran pt
					INNER JOIN SUNERP.dbo.PitTranCapital ptc ON ptc.PitTranRID=pt.RowID AND ptc.RecType='Leave'
					WHERE pt.CheckOutDT<ptc.UpdDT
				 ),
				ctePitTranCapitalAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
					FROM  SUNERP.dbo.PitTranCapital  ptc 
					WHERE ptc.RecType='Capital'AND ptc.RecStatus='A'
					GROUP BY ptc.PitTranRID
				 ),
				ctePitTranLevelAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
					FROM  SUNERP.dbo.PitTranCapital  ptc 
					WHERE ptc.RecType='Leave' AND ptc.RecStatus='A'
					GROUP BY ptc.PitTranRID
				 ),
				ctePitTranSummary AS (
						SELECT  pt.RowID, 
								(ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss,
								ptr.Rolling, 
								ptc.CapitalAmt,
								CASE WHEN wlhel.haveEditLog='Y' THEN  'Y' ELSE   'N' END AS whaveEditLog
						FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
						LEFT JOIN  SUNERP.dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
						LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
						 LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
						LEFT JOIN 	cteWinLosshaveEditLog wlhel ON wlhel.RowID=pt.RowID
						WHERE pt.RecStatus <> 'D'
				)
					INSERT INTO #sCustWinLossTran	
					SELECT pt.RowID, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn,pt.RollTranNo as wRollTranNo,pt.PitDate AS  wDate, ptsy.CapitalAmt AS wCapitalAmt,'' as wCapitalRemark,'' as wLeaveRemark,
					 ct.CustRemark AS wCustRemark,'' AS wLikeRemark, pt.CheckInDT AS wStartTime,pt.CheckOutDT AS wEndTime,ptsy.WinLoss wWinLoss, pt.FxRate AS wFxRate,pts.TableRID AS  wTableCodeIn, pt.CheckInDT AS wRealStartTime,pt.CheckOutDT AS  wRealEndTime,
					pt.CurrCode AS wCurrCode, pt.AgentType AS wAgentType,pt.OperateType AS wOperateType,pt.PlayType AS wPlayType, pt.RecStatus AS wStatus,pt.Remark AS  wRemark, pt.UpdBy AS wUpdBy,pt.UpdDT AS  wUpdDt, ptc.ReferRID AS wCustomerRid,ptsy.Rolling AS wRollingAmt,
					'' AS  wBatchNo,pt.RouteUsrID  AS  wRouteUsrID, '' AS wRouteSessionID,ptsy.whaveEditLog AS  whaveEditLog
					FROM SUNERP.dbo.PitTran AS pt WITH (nolock)
					INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID
					LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
					inner JOIN SUNERP.dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
					LEFT JOIN SUNERP.dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
					WHERE pt.RecStatus <> 'D'
				 
				;with cteAllOperateTranDtl AS (
					 SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM RollsMary.dbo.eOperateTranDtl AS eotd
					--  UNION ALL
					--  SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
				 ),
				 cteAllRollTranDtlBPlay AS (
					 SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM RollsMary.dbo.eRollTranDtlBPlay AS ertdbp
					 UNION ALL
					 SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM RollsMary.arch.vwRollTranDtlBPlay AS vrtdbp WHERE @sUseArcheBPlayTran = 'Y'
				 ), cteAllBplayTranDtl AS
				 (
					SELECT RowID, wSeqNo FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
					UNION ALL
					SELECT RowID, wSeqNo FROM RollsMary.arch.vwBPlayTranDtl AS vbptd WHERE @sUseArcheBPlayTran = 'Y'
				 ),	cteAllRollTran AS
					(
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
						UNION ALL
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.dbo.eRollTran WITH (nolock)
					),	  cteAgentBal
                  AS ( SELECT   mab.wAgentCodeIn ,
                                mab.wCurrCode ,
                                SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                                SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                       FROM     RollsMary.dbo.mAgentBal AS mab
                                INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
                       GROUP BY mab.wAgentCodeIn ,
                                mab.wCurrCode
                     ),
                cteData
                  AS ( SELECT   cwt.RowID ,
                                c.wLocation AS wCompLocation ,
                                c.wLocationGrp AS wCompLocationGrp ,
                                cwt.wCompNo ,
                                cwt.wCageCodeIn ,
                                cwt.wRollTranNo ,
                                cwt.wDate ,                            
								ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS  wCustName ,
                                cwt.wCapitalAmt ,
                                cwt.wCapitalRemark ,
                                cwt.wLeaveRemark ,
                                cwt.wCustRemark ,
                                cwt.wLikeRemark ,
                                cwt.wStartTime ,
                                cwt.wEndTime ,
                                cwt.wWinLoss ,
                                cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD ,
                                cwt.wTableCodeIn ,
                                cwt.wRealStartTime ,
                                cwt.wCurrCode ,
                                cwt.wFxRate ,
                                cwt.wOperateType ,
                                cwt.wPlayType ,
                                cwt.wRealEndTime ,
                                cwt.wStatus ,
                                cwt.wRemark ,
                                cwt.wUpdBy ,
                                cwt.wUpdDt ,
                                a.wAgentCodeIn ,
                                a.wAgentCode ,
                                rt.wCardCode ,
                                a.wLineGrp ,
                                a.wViewGrp ,
                                a.wCName AS wAgentCName ,
                                a.wEName AS wAgentEName ,
                                a.wCreateDate ,
                                a.wAccountType ,
                                a.wSort1 ,
                                a.wSort2 ,
                                a.wSort3 ,
                                ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt ,
			--,ISNULL(ct.wCapitalAmt, 0) AS wShareAmt		
                                ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip ,
                                cwt.wCustomerRid ,
                                rt.wAgentStaffName ,
                                u.wCName AS wUpdByCName ,
                                c.wCName AS wCompCName ,
								cg.wCName AS wCageCName,
                                cwt.wRollingAmt ,
                                cwt.wBatchNo ,
                                a.wAgentCode_Display ,
                                d.wTableCName AS wTableName ,
                                d.wRoomCName ,
								'' AS wEliteCodeIn ,
                                rt.wIsOperateTran ,								
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS BIGINT) ELSE otd.RowID END) AS wOperateTranDtlRID,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusOperate END) AS wOpStatusOperate,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusPlace END) AS wOpStatusPlace,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wAmount END) AS wOpAmount,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wRolling END) AS wOpRolling,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wWinLoss END) AS wOpWinLoss,
                                cwt.wRouteUsrID ,
                                cwt.wRouteSessionID ,
                                rt.wRefNoBPlay ,
                                bpd.wSeqNo AS wBPlaySeqNo ,
                                cwt.wAgentType
								--,cwt.whaveEditLog  AS wHaveEditLog
                       FROM     #sCustWinLossTran AS cwt
								inner JOIN SUNERP.dbo.pittran pt ON pt.RowID=cwt.RowID
								LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')		
								LEFT JOIN SUNERP.dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
							    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
                                LEFT OUTER JOIN cteAllRollTran AS rt WITH (nolock) ON cwt.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp ON rbp.wTranNo = rt.wTranNo
                                LEFT OUTER JOIN RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
		--LEFT OUTER JOIN dbo.eCreditTran AS ct
		--	ON rt.wAgentCodeIn = ct.wAgentCodeIn
		--		AND ct.wStatus = 'O'
                                LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH ( NOLOCK ) ON u.RowID = cwt.wUpdBy
                                LEFT OUTER JOIN RollsMary.dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = cwt.wCompNo
                            --    LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
                                LEFT OUTER JOIN RollsMary.dbo.mTable AS d WITH ( NOLOCK ) ON d.wTableCodeIn = cwt.wTableCodeIn
                                LEFT OUTER JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
                                                              AND rt.wCurrCode = ab.wCurrCode
                                LEFT OUTER JOIN cteAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteAllBplayTranDtl AS bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
								LEFT OUTER JOIN dbo.mCage AS cg WITH ( NOLOCK ) ON cg.wCageCodeIn = cwt.wCageCodeIn
								INNER JOIN #sAgentLvl ml ON a.wAgentCodeIn  = ml.wAgentCodeIn
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
								AND pt.RecStatus <> 'D'
                                AND ( @pLineGrp = ''
                                      OR a.wLineGrp = @pLineGrp
                                      OR a.wViewGrp = @pLineGrp
                                    )
                                AND ( cwt.wDate >= ISNULL(@pStartDate,
                                                          '1900-01-01') )
                                AND ( cwt.wDate <= ISNULL(@pEndDate,
                                                          '2099-12-31') )
                                AND ( @pPlayType = ''
                                      OR cwt.wPlayType = @pPlayType
                                    )
                                AND ( @pChipType = ''
                                      OR ( @pChipType = 'A'
                                           AND ISNULL(rt.wShowType, '') IN (
                                           '', 'BX', 'E' )
                                         )
                                      OR ( @pChipType = 'B'
                                           AND ISNULL(rt.wShowType, '') IN (
                                           'B','BG', 'BE' )
                                         )
                                    )
            ),cteCapitalRemark AS (
				SELECT * FROM SUNERP.dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
			),
	         cteCnt
				 AS ( SELECT   COUNT(cd.RowID) AS wCnt
                       FROM     cteData cd
              )	
            SELECT  RowID	,
					wCompLocation	,
					wCompLocationGrp	,
					wCompNo	,
					wCageCodeIn	,
					wRollTranNo	,
					wDate	,
					wCustName	,
					wCapitalAmt	,
					CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cd.wCapitalRemark END AS wCapitalRemark,
					CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cd.wLeaveRemark END AS wLeaveRemark, 	
					wCustRemark	,
					wLikeRemark	,
					wStartTime	,
					wEndTime	,
					wWinLoss	,
					wWinLossHKD	,
					CAST(wTableCodeIn AS VARCHAR(14)) AS wTableCodeIn	,
					wRealStartTime	,
					wCurrCode	,
					wFxRate	,
					wOperateType	,
					wPlayType	,
					wRealEndTime	,
					wStatus	,
					wRemark	,
					wUpdBy	,
					wUpdDt	,
					wAgentCodeIn	,
					wAgentCode	,
					wCardCode	,
					wLineGrp	,
					wViewGrp	,
					wAgentCName	,
					wAgentEName	,
					wCreateDate	,
					wAccountType	,
					wSort1	,
					wSort2	,
					wSort3	,
					wMthInterestAmt	,
					wStoreCashChip	,
					wCustomerRid	,
					wAgentStaffName	,
					wUpdByCName	,
					wCompCName	,
					wCageCName,
					wRollingAmt	,
					wBatchNo	,
					wAgentCode_Display	,
					wTableName	,
					wRoomCName	,
					wEliteCodeIn	,
					wIsOperateTran	,
					wOperateTranDtlRID	,
					wOpStatusOperate	,
					wOpStatusPlace	,
					wOpAmount	,
					wOpRolling	,
					cd.wOpWinLoss	,
					cd.wRouteUsrID	,
					wRouteSessionID	,
					cd.wRefNoBPlay	,
					cd.wBPlaySeqNo	,
					cd.wAgentType	,
					--cd.wHaveEditLog	,
					cc.wCnt
            FROM    cteData cd 
					LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=cd.RowID ,
                    cteCnt cc
            ORDER BY  CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) = 1
                          THEN wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) = 1
                         THEN wStartTime
                    END ,
                    CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) = 1
                         THEN cd.wCompCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCompCName|', @pSort) = 1
                         THEN cd.wCompCName
                    END ,
                    CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) = 1
                         THEN cd.wCustName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCustName|', @pSort) = 1
                         THEN cd.wCustName
                    END ,
                    CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) = 1
                         THEN cd.wEndTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wEndTime|', @pSort) = 1
                         THEN cd.wEndTime
                    END ,
                    CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) = 1
                         THEN cd.wWinLossHKD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) = 1
                         THEN cd.wWinLossHKD
                    END ,
                    CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) = 1
                         THEN cd.wPlayType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlayType|', @pSort) = 1
                         THEN cd.wPlayType
                    END ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) = 1
                         THEN cd.wRefNoBPlay
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) = 1
                         THEN cd.wRefNoBPlay
                    END ,
                    CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) = 1
                         THEN cd.wCurrCode
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrCode|', @pSort) = 1 
						THEN cd.wCurrCode
					END ,
                    CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) = 1
                         THEN cd.wWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLoss|', @pSort) = 1 
						THEN cd.wWinLoss
                    END , 
					 CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) > 1
                          THEN wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) > 1
                         THEN wStartTime
                    END ,
                    CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) > 1
                         THEN cd.wCompCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCompCName|', @pSort) > 1
                         THEN cd.wCompCName
                    END ,
                    CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) > 1
                         THEN cd.wCustName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCustName|', @pSort) > 1
                         THEN cd.wCustName
                    END ,
                    CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) > 1
                         THEN cd.wEndTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wEndTime|', @pSort) > 1
                         THEN cd.wEndTime
                    END ,
                    CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) > 1
                         THEN cd.wWinLossHKD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) > 1
                         THEN cd.wWinLossHKD
                    END ,
                    CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) > 1
                         THEN cd.wPlayType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlayType|', @pSort) > 1
                         THEN cd.wPlayType
                    END ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) > 1
                         THEN cd.wRefNoBPlay
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) > 1
                         THEN cd.wRefNoBPlay
                    END ,
                    CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) > 1
                         THEN cd.wCurrCode
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrCode|', @pSort) > 1 
						THEN cd.wCurrCode
					END ,
                    CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) > 1
                         THEN cd.wWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLoss|', @pSort) > 1 
						THEN cd.wWinLoss
                    END	
																			
			--cd.wStartTime DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS					
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )

        SET @pMsg = ''

	IF OBJECT_ID('tempdb..#sCustWinLossTran')  IS NOT NULL
		DROP TABLE  #sCustWinLossTran
    END TRY

    BEGIN CATCH
        SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
        DECLARE @ErrMsg AS NVARCHAR(4000) ,
            @ErrSeverity AS INT ,
            @dRtnCode AS INT;

        SELECT  @ErrMsg = ERROR_MESSAGE() ,
                @ErrSeverity = ERROR_SEVERITY();

        EXEC spa.WriteErrorLog
		--(
            @pMainCompNo = NULL, @pCompNo = NULL,
            @pLogCode = '[spq].[GetCustWinLossTranList]' -- Name of stored procedure or predined event code
            , @pLogInfo = @ErrMsg -- User define log message
            , @pRtnCode = @dRtnCode OUTPUT, @pErrMsg = @ErrMsg OUTPUT;

	--)
        RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
    END CATCH
--end
GO
