SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranList]
    (
	  /*
		版面:查數易-->最近輸贏數
		exec [spq].[GetCustWinLossTranList] '1000010180','',NULL,'20191106','','',N'SuetWa','',200,1,''

		***** [spq].[GetCreditControlCustWinLossTranList] 係差唔多嫁 ... 記得改埋果邊 .... by nick 2019-04-26 *****

		--2019-06-25,OP#29496,OP#30647,查數易電投數沒有內容, 上下數改為從PitTranRoll裡面拿，因為好E投沒PitTranCapital
		--2020-05-15 OP#38401,[查數易] 查數易最近輸贏數介面新增內容,加入 ATA 編號,y數編號,被偷食 字段
		--2020-05-21 OP#38401,營運單從eOPTranDtlSection取 
	  */
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp AS VARCHAR(2) ,
      @pStartDate AS DATETIME ,
      @pEndDate AS DATETIME ,
      @pPlayType AS VARCHAR(10) ,
      @pChipType AS VARCHAR(1) ,
	  @pCustName AS NVARCHAR(50),
	  @pLocation AS VARCHAR(50),
	  @pCompNo AS INT,
	  @pCurrCode AS VARCHAR(3),
	  @pStartDT AS DATETIME,
	  @pEndDT AS DATETIME,
      @pSort AS VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg AS NVARCHAR(100) OUTPUT,
      @pWithHiddenPlay AS CHAR(1) = 'N'
	)
AS

    BEGIN TRY
        SET NOCOUNT ON;
		--for dbml
		/*
		DECLARE @rtn TABLE(
    	RowID	BIGINT NOT NULL ,
		wCompLocation	varchar(50),
		wCompLocationGrp varchar(15),
		wCompNo	INT NOT NULL,
		wCageCodeIn	varchar(14)	NOT NULL,
		wRollTranNo	varchar(14)	,
		wDate	DATE NOT NULL,
		wCustName	NVARCHAR(30) NOT NULL,
		wCapitalAmt	 numeric(18,4),
		wCapitalRemark	NVARCHAR(1000),
		wLeaveRemark	NVARCHAR(200),
		wCustRemark	nvarchar(200),
		wLikeRemark	nvarchar(200),
		wStartTime	datetime2(7),
		wEndTime	datetime2(7),
		wWinLoss	numeric(18, 4) ,
		wWinLossHKD	numeric(31,10),
		wTableCodeIn	bigint,
		wRealStartTime	datetime2(7) ,
		wCurrCode	varchar(3),
		wFxRate	numeric(12, 6),
		wOperateType	varchar(5),
		wPlayType	varchar(10)	,
		wRealEndTime	datetime2(7),
		wStatus	char(1)	,
		wRemark	nvarchar(200),
		wUpdBy	bigint,
		wUpdDt	datetime2(7),
		wAgentCodeIn	varchar(14)	,
		wAgentCode	nvarchar(20),
		wCardCode	nvarchar(5)	,
		wLineGrp	nvarchar(10),
		wViewGrp	nvarchar(10),
		wAgentCName	nvarchar(50),
		wAgentEName	nvarchar(40),
		wCreateDate	datetime2(7),
		wAccountType	varchar(10),
		wSort1	nvarchar(20),
		wSort2	nvarchar(20),
		wSort3	nvarchar(20),
		wMthInterestAmt	numeric(38, 6),
		wStoreCashChip	numeric(38, 6),
		wCustomerRid	bigint,
		wAgentStaffName	nvarchar(50),
		wUpdByCName	nvarchar(30),
		wCompCName	nvarchar(30),
		wRollingAmt	numeric(18, 4),
		wBatchNo	VARCHAR(14),
		wAgentCode_Display	nvarchar(30),
		wTableName	nvarchar(30),
		wRoomCName	nvarchar(50),
		wEliteCodeIn	nvarchar(14),
		wIsOperateTran	char(1),
		wOperateTranDtlRID bigint,
		wOpStatusOperate	VARCHAR(5),
		wOpStatusPlace	VARCHAR(5),
		wOpAmount	NUMERIC (18, 4)	,
		wOpRolling	NUMERIC (18, 4) ,
		wOpWinLoss	NUMERIC (18, 4)	,
		wRouteUsrID	varchar(50)	,
		wRouteSessionID	VARCHAR(50)	,
		wRefNoBPlay	varchar(200),
		wBPlaySeqNo	int	,
		wAgentType	varchar(15)	,
		wHaveEditLog CHAR(1),
		wRefNoATA varchar(200),  
		wBatchGuid VARCHAR(30), 
		wSecretPlay varchar(1),
		wIsHiddenPlay	char(1),
		wOperateTranNo varchar(20),
		wCnt	int,
		wTtlWinLossHKD	NUMERIC(22,4),
		wIsOneToOneProgram CHAR(1)
		)
		SELECT * FROM @rtn sr;
		RETURN;
		-- */

		DECLARE @sOpNewDbFlow  VARCHAR(1),
		@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
		@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

		SET @sOpNewDbFlow =  RollsMary.[dbo].[fnGetIsOpNewDbFlow]();
		

        SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wStartTime_DESC|'
                          ELSE @pSort
                     END
        SET @pPlayType = ISNULL(@pPlayType, '');

		SET @pCustName = ISNULL(@pCustName, '');
		
		SET @pLocation  = ISNULL(@pLocation , '');
		SET @pCompNo = ISNULL(@pCompNo, 0);
		SET @pCurrCode = ISNULL(@pCurrCode, '');

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pStartDate, '1900-01-01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheBPlayTran VARCHAR(1),
				@sUseArcheCustWinLossTran VARCHAR(1),
				@sUseArcheRollTran VARCHAR(1);

		CREATE TABLE #sTempPitTran (
			PItTranRID			BIGINT
		)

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

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = ISNULL(@pStartDate, '1900-01-01') ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheBPlayTran OUTPUT;

		SET @sTable = 'PitTran';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

		SET @sTable = 'eRollTran';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;		


		INSERT INTO #sTempPitTran
		(
		    PItTranRID
		)
		SELECT pt.RowID 
		FROM dbo.PitTran pt
		WHERE 
			pt.RecStatus <> 'D'
			AND (
					(@pStartDT IS NULL
						AND ( pt.PitDate >= ISNULL(@pStartDate, '1900-01-01') )
						AND ( pt.PitDate <= ISNULL(@pEndDate, '2099-12-31') ) )
				OR 
					(@pStartDT IS NOT NULL 
						AND ( pt.CheckInDT >= ISNULL(@pStartDT, '1900-01-01') )
						AND ( pt.CheckInDT <= ISNULL(@pEndDT, '2099-12-31') ) )
			)
			AND pt.AgentCodeIn = @pAgentCodeIn
			AND ( @pPlayType = '' OR (@pPlayType = 'LIVE_RM' AND pt.OperateType IN('OP','EXOP')) OR (@pPlayType = 'LIVE' AND pt.PlayType IN ('LIVE', '') OR pt.PlayType = @pPlayType))
			AND ( @pCurrCode = '' OR @pCurrCode = pt.CurrCode )
                               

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
						ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay,--OP44927,保密玩
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
						UNION ALL
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay,--OP44927,保密玩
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
					FROM dbo.PitTran pt
					INNER JOIN #sTempPitTran stpt
						ON pt.RowID = stpt.PitTranRID
					INNER JOIN dbo.PitTranCapital ptc 
						ON ptc.PitTranRID=pt.RowID 
					WHERE 
						pt.CheckOutDT < ptc.UpdDT
						AND ptc.RecType='Leave'
						AND ptc.RecStatus = 'A'
					    AND pt.RecStatus <> 'D'
				 ),
				ctePitTranCapitalAmt AS (
					SELECT 
						ptc.PitTranRID,
						SUM(CASE WHEN ptc.RecType = 'Capital' THEN ptc.amt ELSE 0 END) AS CapitalAmt,
						SUM(CASE WHEN ptc.RecType = 'Leave' THEN ptc.amt ELSE 0 END) AS LeaveAmt
					FROM dbo.PitTranCapital ptc 
					INNER JOIN #sTempPitTran stpt
						ON stpt.PItTranRID = ptc.PitTranRID
					WHERE 
						ptc.RecStatus='A'
					GROUP BY ptc.PitTranRID
				 ),
				 ctePitTranRoll AS(
					SELECT 
						ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
						ptr.PitTranRID, 
						ptr.PitDate,
						ptr.WinLoss 
					FROM dbo.PitTranRoll ptr
					INNER JOIN dbo.PitTran pt
						ON pt.RowID = ptr.PitTranRID
					INNER JOIN #sTempPitTran stpt
						ON pt.RowID = stpt.PItTranRID
					INNER JOIN dbo.PitShift ps
						ON ps.CompNo = pt.CompNo
						AND ps.CageCodeIn = pt.CageCodeIn
					WHERE 
						ptr.PitDate = ps.PitDate
						AND (
							(pt.RecStatus = 'A' AND pt.CheckInDT <= ps.EndDT AND pt.PitDate <= ps.PitDate) -- 個更完結前入場 * 有唔同要留意
							OR (pt.RecStatus = 'T' AND 
								((pt.CheckOutDT >= ps.StartDT AND pt.CheckOutDT <= ps.EndDT) -- 當日離場
								OR (pt.CheckInDT <= ps.StartDT AND pt.CheckOutDT > ps.EndDT AND pt.PitDate <= ps.PitDate) -- 已離場 + 當日在場 * 有唔同要留意
								OR (pt.CheckInDT >= ps.StartDT AND pt.CheckInDT <= ps.EndDT AND pt.PitDate <= ps.PitDate) -- 已離場 + 當日入場 * 有唔同要留意
								OR (pt.CheckOutDT < ps.StartDT AND pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate >= ps.PitDate) -- 已離場 + 跨更離場 * 有唔同要留意
								)
							)
						)
						AND pt.RecStatus <> 'D'
						--AND  --這段暫時不需要，因為原先的logic是拿整個PitTranRID的
						--((   ISNULL(@pStartDate, '') = ''
						--		   OR ptr.PitDate >= @pStartDate
						--		)
						--		AND (	  ISNULL(@pEndDate, '') = ''
						--			  OR ptr.PitDate <= @pEndDate
						--		)
						--	   )
				 ),
				 ctePitTranWinLoss AS(
					SELECT 
						pr.PitTranRID,
						SUM(pr.WinLoss) AS WinLoss
					FROM ctePitTranRoll pr 
					WHERE pr.RowNum = 1
					GROUP BY pr.PitTranRID
				 ),
				ctePitTranSummary AS (
					SELECT  pt.RowID, 
							--(ISNULL(ptc.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss,--2019-06-25,OP#29496,OP#30647,查數易電投數沒有內容, 上下數改為從PitTranRoll裡面拿，因為好E投沒PitTranCapital
							--ISNULL(ptwl.WinLoss,0) AS WinLoss, --OP#21676 修改輸贏數的顯示
							CASE WHEN wlhel.haveEditLog='Y' 
								THEN (ISNULL(ptc.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) 
								ELSE ISNULL(ptwl.WinLoss,0) END AS WinLoss,
							ptr.Rolling, 
							ptc.CapitalAmt,
							CASE WHEN wlhel.haveEditLog='Y' THEN  'Y' ELSE   'N' END AS whaveEditLog
					FROM dbo.PitTran pt WITH (NOLOCK)
					INNER JOIN #sTempPitTran stpt
						ON pt.RowID = stpt.PItTranRID
					LEFT JOIN ctePitTranWinLoss ptwl 
						ON ptwl.PitTranRID = pt.RowID
					LEFT JOIN dbo.PitTranRoll ptr 
						ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
					LEFT JOIN ctePitTranCapitalAmt ptc 
						ON ptc.PitTranRID = pt.RowID
					LEFT JOIN cteWinLosshaveEditLog wlhel 
						ON wlhel.RowID=pt.RowID	
					WHERE pt.RecStatus <> 'D'				
				)
					INSERT INTO #sCustWinLossTran	
					SELECT pt.RowID, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn,pt.RollTranNo as wRollTranNo,pt.PitDate AS  wDate, ptsy.CapitalAmt AS wCapitalAmt,'' as wCapitalRemark,'' as wLeaveRemark,
					 ct.CustRemark AS wCustRemark,'' AS wLikeRemark, pt.CheckInDT AS wStartTime,pt.CheckOutDT AS wEndTime,ptsy.WinLoss wWinLoss, pt.FxRate AS wFxRate,ISNULL(pts.TableRID, 0) AS  wTableCodeIn, pt.CheckInDT AS wRealStartTime,pt.CheckOutDT AS  wRealEndTime,
					pt.CurrCode AS wCurrCode, pt.AgentType AS wAgentType,pt.OperateType AS wOperateType,pt.PlayType AS wPlayType, pt.RecStatus AS wStatus,pt.Remark AS  wRemark, pt.UpdBy AS wUpdBy,pt.UpdDT AS  wUpdDt, ptc.ReferRID AS wCustomerRid,ptsy.Rolling AS wRollingAmt,
					'' AS  wBatchNo,pt.RouteUsrID  AS  wRouteUsrID, '' AS wRouteSessionID,ptsy.whaveEditLog AS  whaveEditLog
					FROM dbo.PitTran AS pt WITH (nolock)
					INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID
					INNER JOIN dbo.PitTranCust AS ptc WITH (nolock) 
						ON ptc.PitTranRID = ptsy.RowID
						AND ptc.IsCust = 'Y'
							--AND ((pt.AgentType = 'AGENT' AND ptc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
							--OR pt.AgentType = 'GAMBLERS' AND ptc.CustType IN ('OWNER', 'BOSS', 'TELBCUST'))
						--(ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
					LEFT JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
					LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
				    WHERE pt.RecStatus <> 'D'
					--AND ( pt.PitDate >= ISNULL(@pStartDate,
     --                                           '1900-01-01') )
     --               AND ( pt.PitDate <= ISNULL(@pEndDate,
     --                                           '2099-12-31') )
					--AND pt.AgentCodeIn = @pAgentCodeIn

				 
				;with cteAllOperateTranDtl AS (
					 SELECT eotd.RowID,eotd.wOperateTranRID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM RollsMary.dbo.eOperateTranDtl AS eotd
					--  UNION ALL
					--  SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
				 ),
				 cteOPTranDtlSection AS (
					 SELECT RowID,wRefNo,wRollTranNo FROM RollsMary.opt.eOPTranDtlSection
				 )
				 ,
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
						ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay,--OP44927,保密玩
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
						UNION ALL
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay,--OP44927,保密玩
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
				cteCapitalRemark AS (
					SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM #sCustWinLossTran FOR XML PATH('XML'))AS XML) )
				),
                cteData
                  AS ( SELECT   
								DISTINCT
								cwt.RowID ,
                                c.wLocation AS wCompLocation ,
                                c.wLocationGrp AS wCompLocationGrp ,
                                cwt.wCompNo ,
                                cwt.wCageCodeIn ,
                                cwt.wRollTranNo ,
                                cwt.wDate ,                            
								ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS  wCustName ,
                                cwt.wCapitalAmt ,
                                CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cwt.wCapitalRemark END AS wCapitalRemark,
								CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cwt.wLeaveRemark END AS wLeaveRemark,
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
                                CASE WHEN ISNULL(cwt.wPlayType,'')='' THEN 'LIVE' ELSE cwt.wPlayType END AS wPlayType ,
                                rt.wIsHiddenPlay,--OP44927,保密玩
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
                                cwt.wAgentType,
								cwt.whaveEditLog  AS wHaveEditLog,
								--2020-05-15 OP#38401,[查數易] 查數易最近輸贏數介面新增內容
								wRefNoATA = rc.wRefNo,   
								wBatchGuid = rc.wBatchGuid,
								rc.wIsOneToOneProgram,
								wSecretPlay = CASE WHEN ISNULL(rt.wShowType,'') = 'BX' THEN 'Y' ELSE 'N' END,
								wOperateTranNo = ot.wRefNo 
                       FROM     #sCustWinLossTran AS cwt
								inner JOIN pittran pt ON pt.RowID=cwt.RowID
								--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')		
								LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ( ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y')
								LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID = cwt.RowID
								LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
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
								LEFT JOIN cteOPTranDtlSection ot ON ot.wRollTranNo = rt.wTranNo
								LEFT JOIN RollsMary.dbo.eRollingCentreDtl rcd ON rcd.wType = 'ROLLING' AND rcd.wRefNo = rt.wTranNo --關聯參考RollsMary.[spq].[GetRollingCentreInfo] 
								LEFT JOIN RollsMary.dbo.eRollingCentre rc ON rc.wBatchGuid = rcd.wBatchGuid
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
								AND pt.RecStatus <> 'D'
                                AND ( @pLineGrp = ''
                                      OR a.wLineGrp = @pLineGrp
                                      OR a.wViewGrp = @pLineGrp
                                    )
								--AND ( cwt.wDate >= ISNULL(@pStartDate, '1900-01-01') )
								--AND ( cwt.wDate <= ISNULL(@pEndDate, '2099-12-31') ) )
                                AND ( @pPlayType = '' OR (@pPlayType = 'LIVE' AND cwt.wPlayType IN ('LIVE', '')) OR cwt.wPlayType = @pPlayType)
                                AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44927, 保密玩 default hidden
								--AND ( @pPlayType = ''
        --                              OR cwt.wPlayType = @pPlayType
        --                            )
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
								AND 
									(@pCustName = '' 
									OR 
									ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) = @pCustName)				
								AND ( @pLocation = '' OR @pLocation = c.wLocation )
								AND ( @pCompNo = 0 OR @pCompNo = c.wCompNo )
			),
	         cteCnt
				 AS ( 
				 SELECT   
				 COUNT(cd.RowID) AS wCnt,
				 SUM(ISNULL(cd.wWinLossHKD,0)) AS wTtlWinLossHKD
                 FROM     cteData cd
              )	
            SELECT  RowID	,
					wCompLocation	,
					wCompLocationGrp	,
					wCompNo	,
					wCageCodeIn	,
					wRollTranNo	,
					wDate	,
					ISNULL(wCustName, 0) AS wCustName,
					ISNULL(wCapitalAmt, 0) AS wCapitalAmt,
					cd.wCapitalRemark,
					cd.wLeaveRemark,
					ISNULL(wCustRemark, '') AS wCustRemark,
					ISNULL(wLikeRemark, '') AS wLikeRemark,
					wStartTime	,
					wEndTime	,
					wWinLoss	,
					wWinLossHKD	,
					wTableCodeIn	,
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
					ISNULL(wViewGrp, '') AS wViewGrp,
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
					ISNULL(wAgentStaffName, '') AS wAgentStaffName,
					ISNULL(wUpdByCName	, '') AS wUpdByCName,
					wCompCName	,
					ISNULL(wRollingAmt, 0) AS wRollingAmt,
					wBatchNo	,
					wAgentCode_Display	,
					ISNULL(wTableName, '') AS wTableName,
					ISNULL(wRoomCName, '') AS wRoomCName,
					wEliteCodeIn	,
					wIsOperateTran	,
					ISNULL(wOperateTranDtlRID, 0) AS wOperateTranDtlRID	,
					ISNULL(wOpStatusOperate, '') AS wOpStatusOperate	,
					ISNULL(wOpStatusPlace, '') AS wOpStatusPlace	,
					ISNULL(wOpAmount, 0) AS wOpAmount,
					ISNULL(wOpRolling, 0) AS wOpRolling	,
					ISNULL(cd.wOpWinLoss, 0) AS wOpWinLoss	,
					cd.wRouteUsrID	,
					wRouteSessionID	,
					ISNULL(cd.wRefNoBPlay, 0) AS wRefNoBPlay,	
					ISNULL(cd.wBPlaySeqNo, 0) AS wBPlaySeqNo	,
					cd.wAgentType	,
					cd.wHaveEditLog	,
					cd.wRefNoATA,   
					cd.wBatchGuid,
					cd.wSecretPlay,
					cd.wOperateTranNo,
					cc.wCnt,
					cc.wTtlWinLossHKD,
					wIsOneToOneProgram = ISNULL(cd.wIsOneToOneProgram, 'N'),
					cd.wIsHiddenPlay--OP44927,保密玩
            FROM    cteData cd,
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
                    CASE WHEN CHARINDEX('|wIsHiddenPlay_DESC|', @pSort) = 1 
						THEN cd.wIsHiddenPlay
                    END DESC,
                    CASE WHEN CHARINDEX('|wIsHiddenPlay|', @pSort) = 1 
						THEN cd.wIsHiddenPlay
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
                    END	,
                    CASE WHEN CHARINDEX('|wIsHiddenPlay_DESC|', @pSort) > 1 
						THEN cd.wIsHiddenPlay
                    END DESC,
                    CASE WHEN CHARINDEX('|wIsHiddenPlay|', @pSort) > 1 
						THEN cd.wIsHiddenPlay
                    END 												
			--cd.wStartTime DESC
                    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS					
	FETCH NEXT @sPageSize ROWS ONLY
        OPTION  ( RECOMPILE )

        SET @pMsg = ''

	IF OBJECT_ID('tempdb..#sCustWinLossTran')  IS NOT NULL
		DROP TABLE  #sCustWinLossTran

	IF OBJECT_ID('tempdb..#sTempPitTran')  IS NOT NULL
		DROP TABLE  #sTempPitTran

    END TRY

    BEGIN CATCH
        SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
        DECLARE @ErrMsg AS NVARCHAR(4000) ,
            @ErrSeverity AS INT ,
            @dRtnCode AS INT;

        SELECT  @ErrMsg = ERROR_MESSAGE() ,
                @ErrSeverity = ERROR_SEVERITY();

        EXEC [spa].[WriteErrorLog]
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












GO
