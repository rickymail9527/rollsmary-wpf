SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPotentialAgent]
(
	/*
		exec [spq].[GetPotentialAgent] '1000010016', '2013', '02', '', 'Y'	-- A
		exec [spq].[GetPotentialAgent] '','2012', '06', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','A'
		exec [spq].[GetPotentialAgent] '','2012', '07', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','A'
		exec [spq].[GetPotentialAgent] '1000010053,1000010180','2013', '03', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','A'
		exec [spq].[GetPotentialAgent] '1000010053','2013', '03', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','A'
		exec [spq].[GetPotentialAgent] '','2012', '07', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','B'
		exec [spq].[GetPotentialAgent] '','2013', '02', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','B'
		exec [spq].[GetPotentialAgent] '','2013', '02', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','C'
		exec [spq].[GetPotentialAgent] '','2013', '02', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','C','Y'
		exec [spq].[GetPotentialAgent] '','2013', '02', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','D'
		exec [spq].[GetPotentialAgent] '','2013', '03', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','D'
		exec [spq].[GetPotentialAgent] '','2013', '02', '2013-02-01 00:00:00','2013-02-07 00:00:00','','','D','Y'
		exec [spq].[GetPotentialAgent] '','2015', '10', '2015-10-01 00:00:00','2015-11-01 00:00:00','','','D','Y'
	*/
@pAgentCodeIn varchar(MAX),
@pYear varchar(4)='', 
@pMonth varchar(2)='',
@pFmDate		DATETIME,
@pToDate		DATETIME,
@pLineGrp nvarchar(10),
@pAccountType	VARCHAR(10),
@pType			VARCHAR(10)='', -- 'A' = 上月轉碼過億今月不過名單, 'B' = 批額超過1千萬轉碼不過億名單, 'C' = 無批額本週轉碼過億名單, 'D' = 無批額本月轉碼過億名單
@pShowwDrink	VARCHAR(1)='N'	--Y = 顯示積分 N = 不顯示積分
)
AS
BEGIN

  DECLARE @sRtnLst TABLE
    (
		wShareGrp			NVARCHAR(10) , 
		wAgentCodeIn 		varchar(14) , 
		wAgentCode			NVARCHAR(20) , 
		wAgentCName			NVARCHAR(30) , 
		wAgentCode_Display	NVARCHAR(40) , 
		wAccountTypeName	NVARCHAR(20) , 
		wLastRollingAmt		NUMERIC(18,4)  DEFAULT 0, 
		wRollingAmt			NUMERIC(18,4)  DEFAULT 0, 
		wWeekRollingAmt		NUMERIC(18,4)  DEFAULT 0, 
		wCreditAmt			NUMERIC(18,4)  DEFAULT 0, 
		wMthInterestAmt		NUMERIC(18,4)  DEFAULT 0, 
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0
	);

	--SELECT * FROM @sRtnLst
	CREATE TABLE #CommList 
    (	
		wCompNo			int,    	
    	wAgentCode		nvarchar(20) ,
		wAgentCodeIn 	varchar(14) ,
    	wComm			NUMERIC (18,4) default 0,
    	wBFDrinkShare	NUMERIC (18,4) default 0,
    	wBFDrinkNonShare NUMERIC (18,4) default 0,
    	wDrinkShare		NUMERIC (18,4) default 0,
    	wDrinkNonShare	NUMERIC (18,4) default 0,
    	wExpense		NUMERIC (18,4) default 0,
    	wExpenseC		NUMERIC (18,4) default 0
    );

	

	CREATE TABLE #sAgentCodeIn (
		wAgentCodeIn varchar(14)
        --primary key (wAgentCodeIn)
	)

	INSERT INTO #sAgentCodeIn
	SELECT item FROM dbo.fnSplit(@pAgentCodeIn,',')

	DECLARE @sYearMth varchar(6)=@pYear+@pMonth
	DECLARE @pLastYearMth varchar(6)=@pYear+@pMonth
	DECLARE @pLastYear varchar(4) 
	DECLARE @pLastMonth varchar(2)
	IF (@pMonth=1) BEGIN
		SET @pLastYear=@pYear-1
		SET @pLastMonth='12'
	END
	ELSE BEGIN
		SET @pLastMonth=@pMonth-1
		SET @pLastYear=@pYear
	END
	SET @pLastMonth =RIGHT ('0'+convert(VARCHAR(2), @pLastMonth),2 )
	SET @pLastYearMth  =@pLastYear+@pLastMonth

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


------------------------------------------------------------------------

	IF @pType = 'A' BEGIN
	--上月轉碼過億今月不過名單

		;WITH cteAllRollTran AS (
		     Select RowID, wTranNo, wShowType
		     from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		     UNION ALL
		     Select RowID, wTranNo, wShowType
		     from dbo.eRollTran WITH (nolock)
	     ), cteAllRollTranDtl AS (
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from dbo.eRollTranDtl WITH (nolock)
	     ), cteAllCreditTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wCreditAmt, ect.wCreditCapitalAmt, ect.wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT vct.RowID, vct.wAgentCodeIn, vct.wCreditAmt, vct.wCreditCapitalAmt, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteCreditTran as(
			Select 
				 cteAllCreditTran.wAgentCodeIn ,SUM(cteAllCreditTran.wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) as wCreditAmt
			From 
				cteAllCreditTran
			WHERE 
				cteAllCreditTran.wStatus='O'
			GROUP BY 
				cteAllCreditTran.wAgentCodeIn
		), cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wType, ect.wStatus, ect.wTranType, ect.wAgentCodeIn, ect.wAmount FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wType, vct.wStatus, vct.wTranType, vct.wAgentCodeIn, vct.wAmount FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		--月息
		cteCapitalTran as (
			SELECT 
				cteAllCapitalTran.wAgentCodeIn,SUM(cteAllCapitalTran.wAmount) as wAmount
			FROM 
				cteAllCapitalTran
			WHERE
				cteAllCapitalTran.wType='M' 
			and 
				cteAllCapitalTran.wStatus='O' 
			and 
				cteAllCapitalTran.wTranType='CS' 
			GROUP BY cteAllCapitalTran.wAgentCodeIn
		),
		cteRollingSource as (
			SELECT 
				rd.wAgentCodeIn,rd.wCompNo,rd.wYear,rd.wMonth,SUM(rd.wRolling) as wRolling
			FROM 
				cteAllRollTranDtl rd
			INNER JOIN
				cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				((rd.wYear=@pYear And rd.wMonth=@pMonth ) or (rd.wYear=@pLastYear And rd.wMonth=@pLastMonth ))
				AND ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY 
				rd.wAgentCodeIn,rd.wCompNo,rd.wYear,rd.wMonth
		
		),
		--只顯示包含有轉碼的Agent
		cteAgentList as (
			SELECT 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn as wAgentCodeIn

			FROM 
				dbo.mAgentLevel mal
			inner join 
				cteRollingSource  cter on mal.wAgentCodeIn=cter.wAgentCodeIn
			WHERE 
				(mal.wEffectYearMth <= @sYearMth And (mal.wExpireYearMth ='' Or mal.wExpireYearMth >= @sYearMth))
			and
				(@pAgentCodeIn = '' or mal.wLvlAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))
			and 
				mal.wAgentLevel !=1
			--不顯示大股東
			GROUP BY 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn
		),
		cteRolling as(
			SELECT 
				 v.wAgentCodeIn as wAgentCodeIn ,rd.wYear,rd.wMonth,
				 CASE WHEN (rd.wYear=@pLastYear And rd.wMonth=@pLastMonth ) THEN SUM(rd.wRolling) ELSE 0 END  as wLastRollingAmt,
				 CASE WHEN (rd.wYear=@pYear And rd.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END as wRollingAmt
			FROM 
				cteAgentList v
			inner join 
				dbo.mAgentLevel ml on v.wAgentCodeIn=ml.wLvlAgentCodeIn and (ml.wEffectYearMth <= @sYearMth And (ml.wExpireYearMth ='' Or ml.wExpireYearMth >= @sYearMth))
			inner join 
				cteRollingSource rd on rd.wAgentCodeIn = ml.wAgentCodeIn
			left join 
				dbo.mCompany mcp on rd.wCompNo = mcp.wCompNo	
			inner join
				dbo.mCompanyLineGrp as mclg on mclg.wCompNo = rd.wCompNo and mclg.wLineGrp=@pLineGrp
			inner join
				dbo.mCompanyLineGrp as mclgt on mclgt.wCompNo = rd.wCompNo and mclgt.wLineGrp=''	
			inner join
				dbo.mAgent ag on ag.wAgentCodeIn = rd.wAgentCodeIn	
			WHERE 
				(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
			and 
				(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
			and 
				(
					(@pLineGrp =''
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
					)
				or
					(@pLineGrp !=''
					and 
						--Exclude Mix Counter LineGrp
						(ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
							Or ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%'
						)
					)
				)
			and 
				(@pLineGrp = '' or (ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp))
			Group by 
				v.wAgentCodeIn,rd.wYear,rd.wMonth
			
			)
			
		--SELECT * FROM cteRolling
		SELECT  
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName ,
			ml.wTitle as wAccountTypeName,
			SUM(cter.wLastRollingAmt) as wLastRollingAmt,
			SUM(cter.wRollingAmt) as wRollingAmt,
			Null as wWeekRollingAmt, 
			ISNULL(MAX(ctec.wCreditAmt),0) as wCreditAmt, 
			ISNULL(MAX(ctect.wAmount),0) as wMthInterestAmt, 
			Null as wDrinkShareAmount,
			Null as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			dbo.mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join 
			cteCreditTran ctec  on ctec.wAgentCodeIn=cter.wAgentCodeIn
		left join 
			cteCapitalTran ctect on ctect.wAgentCodeIn=cter.wAgentCodeIn
		left join
			dbo.mLookUp ml on ma.wAccountType=ml.wCode and ml.wType='AGENT_ACCT_TYPE'
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
		GROUP BY 
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName,
			ma.wSort1,
			ma.wSort2,
			ma.wSort3,
			ml.wTitle
		--	cter.wYear,
		--	cter.wMonth 
		HAVING
					SUM(wLastRollingAmt) >= 100000000
				and
					SUM(wRollingAmt) < 100000000
		ORDER BY 
			ma.wShareGrp,ma.wSort1,ma.wSort2,ma.wSort3
		
	END
	IF @pType = 'B' BEGIN 
		--批額超過1千萬轉碼不過億名單

		--批額過一千萬
		;WITH cteAllRollTran AS (
		     Select RowID, wTranNo, wShowType
		     from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		     UNION ALL
		     Select RowID, wTranNo, wShowType
		     from dbo.eRollTran WITH (nolock)
	     ), cteAllRollTranDtl AS (
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from dbo.eRollTranDtl WITH (nolock)
	     ), cteAllCreditTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wCreditAmt, ect.wCreditCapitalAmt, ect.wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT vct.RowID, vct.wAgentCodeIn, vct.wCreditAmt, vct.wCreditCapitalAmt, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		),  cteCreditTran as(
			Select 
				 cteAllCreditTran.wAgentCodeIn ,SUM(cteAllCreditTran.wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) as wCreditAmt
			From 
				cteAllCreditTran
			WHERE 
				cteAllCreditTran.wStatus='O'
			GROUP BY 
				cteAllCreditTran.wAgentCodeIn
			HAVING	
				SUM(wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) >=10000000
		),
		cteRollingSource as (
			SELECT 
				rd.wAgentCodeIn,rd.wCompNo,rd.wYear,rd.wMonth,SUM(rd.wRolling) as wRolling
			FROM 
				cteAllRollTranDtl rd
			INNER JOIN
				cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				((rd.wYear=@pYear And rd.wMonth=@pMonth ) or (rd.wYear=@pLastYear And rd.wMonth=@pLastMonth ))
				AND ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY
				rd.wAgentCodeIn,rd.wCompNo,rd.wYear,rd.wMonth
		
		),
		--只顯示包含有轉碼的Agent
		cteAgentList as (
			SELECT 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn as wAgentCodeIn
			FROM 
				dbo.mAgentLevel mal
			inner join 
				cteCreditTran  ctec on mal.wAgentCodeIn=ctec.wAgentCodeIn
			WHERE 
				(mal.wEffectYearMth <= @sYearMth And (mal.wExpireYearMth ='' Or mal.wExpireYearMth >= @sYearMth))
			and 
				(@pAgentCodeIn = '' or mal.wLvlAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))
			and 
				mal.wAgentLevel !=1
			--不顯示大股東
			GROUP BY 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn
		),
		cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wType, ect.wStatus, ect.wTranType, ect.wAgentCodeIn, ect.wAmount FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wType, vct.wStatus, vct.wTranType, vct.wAgentCodeIn, vct.wAmount FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		--月息
		cteCapitalTran as (
			SELECT 
				cteAllCapitalTran.wAgentCodeIn,SUM(cteAllCapitalTran.wAmount) as wAmount
			FROM 
				cteAllCapitalTran
			WHERE
				cteAllCapitalTran.wType='M' 
			and 
				cteAllCapitalTran.wStatus='O' 
			and 
				cteAllCapitalTran.wTranType='CS' 
			GROUP BY cteAllCapitalTran.wAgentCodeIn
		),
		--轉碼不過億
		cteRolling as (
			SELECT 
				v.wAgentCodeIn as wAgentCodeIn,
				MAX(ctec.wCreditAmt) as wCreditAmt,
				t.wYear,
				t.wMonth,
				CASE WHEN (t.wYear=@pLastYear And t.wMonth=@pLastMonth ) THEN SUM(t.wRolling) ELSE 0 END  as wLastRollingAmt,
				CASE WHEN (t.wYear=@pYear And t.wMonth=@pMonth ) THEN SUM(t.wRolling) ELSE 0 END as wRollingAmt
			FROM 
				cteAgentList v
			inner join 
				dbo.mAgentLevel ml on v.wAgentCodeIn=ml.wLvlAgentCodeIn and (ml.wEffectYearMth <= @sYearMth And (ml.wExpireYearMth ='' Or ml.wExpireYearMth >= @sYearMth))
			inner join 
				cteCreditTran ctec on ctec.wAgentCodeIn=ml.wAgentCodeIn
			inner Join 
				cteRollingSource t on t.wAgentCodeIn=ctec.wAgentCodeIn
			left join 
				dbo.mCompany mcp on t.wCompNo = mcp.wCompNo	
			inner join
				dbo.mCompanyLineGrp as mclg on mclg.wCompNo = t.wCompNo and mclg.wLineGrp=@pLineGrp
			inner join
				dbo.mCompanyLineGrp as mclgt on mclgt.wCompNo = t.wCompNo and mclgt.wLineGrp=''	
			inner join
				dbo.mAgent ag on ag.wAgentCodeIn = t.wAgentCodeIn	
			WHERE
			
				(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
			and 
				(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
			and 
				(
					(@pLineGrp =''
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
					and
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
					)
				or
					(@pLineGrp !=''
					and 
						--Exclude Mix Counter LineGrp
						(ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
							Or ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%')
					)
			)
			and 
				(@pLineGrp = '' or (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp))
			GROUP BY 
				v.wAgentCodeIn,t.wYear,t.wMonth
			
		)
		SELECT  
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName ,
			ml.wTitle as wAccountTypeName,
			SUM(cter.wLastRollingAmt) as wLastRollingAmt,
			SUM(cter.wRollingAmt) as wRollingAmt,
			Null as wWeekRollingAmt, 
			ISNULL(MAX(cter.wCreditAmt),0) as wCreditAmt, 
			ISNULL(MAX(ctect.wAmount),0) as wMthInterestAmt, 
			Null as wDrinkShareAmount,
			Null as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			dbo.mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join 
			cteCapitalTran ctect on ctect.wAgentCodeIn=cter.wAgentCodeIn
		left join
			dbo.mLookUp ml on ma.wAccountType=ml.wCode and ml.wType='AGENT_ACCT_TYPE'
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
		GROUP BY 
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName,
			ma.wSort1,
			ma.wSort2,
			ma.wSort3,
			ml.wTitle
		HAVING
			SUM(wRollingAmt)  < 100000000
		ORDER BY 
			ma.wShareGrp,ma.wSort1,ma.wSort2,ma.wSort3
		
	END

	IF @pType = 'C' BEGIN 
		--Get 津貼
		IF @pShowwDrink='Y' BEGIN
			Insert into #CommList
				EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, '', '', 'N', 'N', '', '';
		END

		;WITH cteAllRollTran AS (
		     Select RowID, wTranNo, wShowType
		     from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		     UNION ALL
		     Select RowID, wTranNo, wShowType
		     from dbo.eRollTran WITH (nolock)
	     ), cteAllRollTranDtl AS (
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from dbo.eRollTranDtl WITH (nolock)
	     ), cteAllCreditTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wCreditAmt, ect.wCreditCapitalAmt, ect.wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT vct.RowID, vct.wAgentCodeIn, vct.wCreditAmt, vct.wCreditCapitalAmt, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteCreditTran as(
			Select 
				 cteAllCreditTran.wAgentCodeIn ,SUM(cteAllCreditTran.wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) as wCreditAmt
			From 
				cteAllCreditTran
			WHERE 
				cteAllCreditTran.wStatus='O'
			GROUP BY 
				cteAllCreditTran.wAgentCodeIn
			HAVING	
				SUM(wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) > 0
		),
		cteRollingSource as (
		SELECT 
			rd.wAgentCodeIn,rd.wCompNo,rd.wDate,rd.wYear,rd.wMonth,SUM(rd.wRolling) as wRolling
		FROM 
			cteAllRollTranDtl rd
		INNER JOIN
			cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
		WHERE 
			CONVERT(DATE,rd.wDate)>= CONVERT(DATE,@pFmDate) 
			and CONVERT(DATE,rd.wDate)<=CONVERT(DATE,@pToDate)
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
		GROUP BY 
			rd.wAgentCodeIn,rd.wCompNo,rd.wDate,rd.wYear,rd.wMonth
		),
		--只顯示包含有轉碼的Agent
		cteAgentList as (
			SELECT 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn as  wAgentCodeIn
			FROM 
				dbo.mAgentLevel mal
			inner join 
				cteRollingSource  cter on mal.wAgentCodeIn=cter.wAgentCodeIn
			WHERE 
				(mal.wEffectYearMth <= @sYearMth And (mal.wExpireYearMth ='' Or mal.wExpireYearMth >= @sYearMth))
			and
				(@pAgentCodeIn = '' or mal.wLvlAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))
			and 
				mal.wAgentLevel !=1
			--不顯示大股東
		GROUP BY 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn
		),
		cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wType, ect.wStatus, ect.wTranType, ect.wAgentCodeIn, ect.wAmount FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wType, vct.wStatus, vct.wTranType, vct.wAgentCodeIn, vct.wAmount FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		--月息
		cteCapitalTran as (
			SELECT 
				cteAllCapitalTran.wAgentCodeIn,SUM(cteAllCapitalTran.wAmount) as wAmount
			FROM 
				cteAllCapitalTran
			WHERE
				cteAllCapitalTran.wType='M' 
			and 
				cteAllCapitalTran.wStatus='O' 
			and 
				cteAllCapitalTran.wTranType='CS' 
			GROUP BY cteAllCapitalTran.wAgentCodeIn
		),
		--Get 過億轉碼(一周)
		cteRolling as (
			SELECT 
				v.wAgentCodeIn as wAgentCodeIn,SUM(t.wRolling) as wRolling
			FROM 
				cteAgentList v
			inner join 
				dbo.mAgentLevel ml on v.wAgentCodeIn=ml.wLvlAgentCodeIn and (ml.wEffectYearMth <= @sYearMth And (ml.wExpireYearMth ='' Or ml.wExpireYearMth >= @sYearMth))
			inner join 
				cteRollingSource t on t.wAgentCodeIn=ml.wAgentCodeIn
			left join 
				dbo.mCompany mcp on t.wCompNo = mcp.wCompNo	
			inner join
				dbo.mCompanyLineGrp as mclg on mclg.wCompNo = t.wCompNo and mclg.wLineGrp=@pLineGrp
			inner join
				dbo.mCompanyLineGrp as mclgt on mclgt.wCompNo = t.wCompNo and mclgt.wLineGrp=''	
			inner join
				dbo.mAgent ag on ag.wAgentCodeIn = t.wAgentCodeIn	
			WHERE 
				--t.wAgentCodeIn not in (SELECT wAgentCodeIn FROM cteCreditTran)
				v.wAgentCodeIn not in (SELECT cteCreditTran.wAgentCodeIn FROM cteCreditTran)
			and
					(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
			and 
				(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
			and 
				(
					(@pLineGrp =''
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
					)
				or
					(@pLineGrp !=''
					and 
						--Exclude Mix Counter LineGrp
						(ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
							Or ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%')
					)
			)
			and 
				(@pLineGrp = '' or (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp))
			Group by 
				v.wAgentCodeIn
			HAVING 
				SUM(t.wRolling) >= 100000000
		),
		cteCommList as(
			SELECT 
				wAgentCodeIn as wAgentCodeIn,SUM(wDrinkShare) as wDrinkShare,SUM(wDrinkNonShare) as wDrinkNonShare
			FROM
				#CommList
			GROUP BY 
				wAgentCodeIn
		)


		SELECT  
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName ,
			ml.wTitle as wAccountTypeName,
			Null as wLastRollingAmt,
			Null as wRollingAmt,
			cter.wRolling as wWeekRollingAmt, 
			Null as wCreditAmt, 
			ISNULL(ctect.wAmount,0) as wMthInterestAmt, 
			ISNULL(ctec.wDrinkShare,0) as wDrinkShareAmount,
			ISNULL(ctec.wDrinkNonShare,0) as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			dbo.mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join
			cteCommList ctec on ctec.wAgentCodeIn=cter.wAgentCodeIn
		left join 
			cteCapitalTran ctect on ctect.wAgentCodeIn=cter.wAgentCodeIn
		left join
			dbo.mLookUp ml on ma.wAccountType=ml.wCode and ml.wType='AGENT_ACCT_TYPE'
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
		ORDER BY 
			ma.wShareGrp,ma.wSort1,ma.wSort2,ma.wSort3
		
	END

	IF @pType = 'D' BEGIN 
		--Get 津貼
		IF @pShowwDrink='Y' BEGIN
			Insert into #CommList
				EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, '', '', 'N', 'N', '', '';

		END

		;WITH cteAllRollTran AS (
		     Select RowID, wTranNo, wShowType
		     from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		     UNION ALL
		     Select RowID, wTranNo, wShowType
		     from dbo.eRollTran WITH (nolock)
	     ), cteAllRollTranDtl AS (
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wTranNo, wRolling, wYear, wMonth, wDate from dbo.eRollTranDtl WITH (nolock)
	     ), cteAllCreditTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wCreditAmt, ect.wCreditCapitalAmt, ect.wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT vct.RowID, vct.wAgentCodeIn, vct.wCreditAmt, vct.wCreditCapitalAmt, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteCreditTran as(
			Select 
				 cteAllCreditTran.wAgentCodeIn ,SUM(cteAllCreditTran.wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) as wCreditAmt
			From 
				cteAllCreditTran
			WHERE 
				cteAllCreditTran.wStatus='O'
			GROUP BY 
				cteAllCreditTran.wAgentCodeIn
			HAVING	
				SUM(wCreditAmt + cteAllCreditTran.wCreditCapitalAmt) > 0
			),
		cteRollingSource as (
			SELECT 
				rd.wAgentCodeIn,rd.wCompNo,rd.wDate,rd.wYear,rd.wMonth,SUM(rd.wRolling) as wRolling
			FROM 
				cteAllRollTranDtl rd
			INNER JOIN
				cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
			WHERE 
				((rd.wYear=@pYear And rd.wMonth=@pMonth ) or (rd.wYear=@pLastYear And rd.wMonth=@pLastMonth ))
				AND ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY 
				rd.wAgentCodeIn,rd.wCompNo,rd.wDate,rd.wYear,rd.wMonth
		
		),
		--只顯示包含有轉碼的Agent
		cteAgentList as (
			SELECT 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn as wAgentCodeIn
			FROM 
				dbo.mAgentLevel mal
			inner join 
				cteRollingSource  cter on mal.wAgentCodeIn=cter.wAgentCodeIn
			WHERE 
				(mal.wEffectYearMth <= @sYearMth And (mal.wExpireYearMth ='' Or mal.wExpireYearMth >= @sYearMth))
			and
				(@pAgentCodeIn = '' or mal.wLvlAgentCodeIn in (SELECT wAgentCodeIn FROM #sAgentCodeIn))
			and 
				mal.wAgentLevel !=1
			--不顯示大股東
			GROUP BY 
				--mal.wAgentCodeIn
				mal.wLvlAgentCodeIn
		),
		cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wType, ect.wStatus, ect.wTranType, ect.wAgentCodeIn, ect.wAmount FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wType, vct.wStatus, vct.wTranType, vct.wAgentCodeIn, vct.wAmount FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		--月息
		cteCapitalTran as (
			SELECT 
				cteAllCapitalTran.wAgentCodeIn,SUM(cteAllCapitalTran.wAmount) as wAmount
			FROM 
				cteAllCapitalTran
			WHERE
				cteAllCapitalTran.wType='M' 
			and 
				cteAllCapitalTran.wStatus='O' 
			and 
				cteAllCapitalTran.wTranType='CS' 
			GROUP BY cteAllCapitalTran.wAgentCodeIn
		),
			--Get 過億轉碼(一月)
		cteRolling as (
			SELECT 
				v.wAgentCodeIn as wAgentCodeIn,
				CASE WHEN (rd.wYear=@pLastYear And rd.wMonth=@pLastMonth ) THEN SUM(rd.wRolling) ELSE 0 END  as wLastRollingAmt,
				CASE WHEN (rd.wYear=@pYear And rd.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END as wRollingAmt
			FROM 
				cteAgentList v
			inner join 
				dbo.mAgentLevel ml on v.wAgentCodeIn=ml.wLvlAgentCodeIn and (ml.wEffectYearMth <= @sYearMth And (ml.wExpireYearMth ='' Or ml.wExpireYearMth >= @sYearMth))
			inner join 
				cteRollingSource rd on rd.wAgentCodeIn=ml.wAgentCodeIn
			left join 
				dbo.mCompany mcp on rd.wCompNo = mcp.wCompNo	
			inner join
				dbo.mCompanyLineGrp as mclg on mclg.wCompNo = rd.wCompNo and mclg.wLineGrp=@pLineGrp
			inner join
				dbo.mCompanyLineGrp as mclgt on mclgt.wCompNo = rd.wCompNo and mclgt.wLineGrp=''	
			inner join
				dbo.mAgent ag on ag.wAgentCodeIn = rd.wAgentCodeIn
			WHERE
				--rd.wAgentCodeIn not in (SELECT wAgentCodeIn FROM cteCreditTran)
				v.wAgentCodeIn not in (SELECT cteCreditTran.wAgentCodeIn FROM cteCreditTran)
			and
				(mclg.wEffectYearMth <= @sYearMth And (mclg.wExpireYearMth='' or mclg.wExpireYearMth>=@sYearMth) ) 
			and 
				(mclgt.wEffectYearMth <= @sYearMth And (mclgt.wExpireYearMth='' or mclgt.wExpireYearMth>=@sYearMth) ) 
			and 
				(
					(@pLineGrp =''
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wLineGrp, 'X') +'%'
					and 
						ISNULL(mclg.wCounterExcludeLineGrp, '') not like  '%' + ISNULL(ag.wViewGrp, 'X') +'%'
					)
				or
					(@pLineGrp !=''
					and 
						--Exclude Mix Counter LineGrp
						(ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wLineGrp, 'X') +'%'
							Or ISNULL(mclgt.wCounterExcludeLineGrp, '') like '%' + ISNULL(ag.wViewGrp, 'X') +'%')
					)
			)
			and 
				(@pLineGrp = '' or (ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp))
			Group by 
				v.wAgentCodeIn,rd.wYear,rd.wMonth
			
		),
		cteCommList as(
			SELECT 
				wAgentCodeIn as wAgentCodeIn,SUM(wDrinkShare) as wDrinkShare,SUM(wDrinkNonShare) as wDrinkNonShare
			FROM
				#CommList
			GROUP BY 
				wAgentCodeIn
		)


		SELECT  
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName ,
			ml.wTitle as wAccountTypeName,
			SUM(cter.wLastRollingAmt) as wLastRollingAmt,
			SUM(cter.wRollingAmt) as wRollingAmt,
			Null as wWeekRollingAmt, 
			Null as wCreditAmt, 
			ISNULL(MAX(ctect.wAmount),0) as wMthInterestAmt, 
			ISNULL(MAX(ctec.wDrinkShare) ,0) as wDrinkShareAmount,
			ISNULL(MAX(ctec.wDrinkNonShare),0) as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			dbo.mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join
			cteCommList ctec on ctec.wAgentCodeIn=cter.wAgentCodeIn
		left join 
			cteCapitalTran ctect on ctect.wAgentCodeIn=cter.wAgentCodeIn
		left join
			dbo.mLookUp ml on ma.wAccountType=ml.wCode and ml.wType='AGENT_ACCT_TYPE'
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
		GROUP BY 
			ma.wShareGrp,
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName,
			ma.wSort1,
			ma.wSort2,
			ma.wSort3,
			ml.wTitle
		HAVING 
			SUM(wRollingAmt)  >= 100000000
		ORDER BY 
			ma.wShareGrp,ma.wSort1,ma.wSort2,ma.wSort3
		
	END

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
END






GO
