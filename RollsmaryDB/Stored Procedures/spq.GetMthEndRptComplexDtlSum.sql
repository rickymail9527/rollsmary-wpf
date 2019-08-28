SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMthEndRptComplexDtlSum]
(	
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pLocationGrp VARCHAR(15) = '', -- '' for all
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	SET NOCOUNT ON
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)


		SET @sTable = 'eSettleTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	/*
	DECLARE @Result AS TABLE(
		wTypeDesc nvarchar(30),
		wReportType varchar(20),		
		wSettleTranNo varchar(15),
		wRelateSettleTranNo varchar(15),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(9,6) default 0,

		wHKD NUMERIC(18,4) default 0,
		wCNY NUMERIC(18,4) default 0,
		wPHP NUMERIC(18,4) default 0,
		wAUD NUMERIC(18,4) default 0,
		wKRW NUMERIC(18,4) default 0,

		wExpHKD NUMERIC(18,4) default 0,
		wExpCNY NUMERIC(18,4) default 0,
		wExpPHP NUMERIC(18,4) default 0,
		wExpAUD NUMERIC(18,4) default 0,
		wExpKRW NUMERIC(18,4) default 0,

		wDrinkGrp char(1),
		wLocation nvarchar(30),
		wIncludeCard char(1)
	)
	SELECT * FROM  @Result	RETURN
	--*/

	CREATE TABLE #sTmpResult (		
		wSettleTranNo varchar(15),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wTranType varchar(20),
		wComm NUMERIC(18,4),
		wPoint NUMERIC(18,4),
		wExpense NUMERIC(18,4),
		wRelateSettleTranNo varchar(15),
		wSettleCurrCode varchar(3),
		wSettleTranType varchar(20),
		wSettleComm NUMERIC(18,4),
		wSettlePoint NUMERIC(18,4),
		wSettleExpense NUMERIC(18,4),		
		wFxRate NUMERIC(9,6),
		wDrinkGrp char(1),
		wProcessType varchar(20),
		wRelateKey varchar(30),
		wLocationGrp varchar(15),
		wLocationGrpName nvarchar(30)
	)

	CREATE TABLE #sResult (
		wTypeDesc nvarchar(30),
		wReportType varchar(20),		
		wSettleTranNo varchar(15),
		wRelateSettleTranNo varchar(15),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(9,6),

		wHKD NUMERIC(18,4) default 0,
		wCNY NUMERIC(18,4) default 0,
		wPHP NUMERIC(18,4) default 0,
		wAUD NUMERIC(18,4) default 0,
		wKRW NUMERIC(18,4) default 0,

		wExpHKD NUMERIC(18,4) default 0,
		wExpCNY NUMERIC(18,4) default 0,
		wExpPHP NUMERIC(18,4) default 0,
		wExpAUD NUMERIC(18,4) default 0,
		wExpKRW NUMERIC(18,4) default 0,

		wDrinkGrp char(1),
		wLocation nvarchar(30),
		wIncludeCard char(1)
	)

	DECLARE
		@sHKD_h NUMERIC(18,4) = 0,
		@sCNY_h NUMERIC(18,4) = 0,
		@sPHP_h NUMERIC(18,4) = 0,
		@sAUD_h NUMERIC(18,4) = 0,
		@sKRW_h NUMERIC(18,4) = 0,

		@sExpHKD_h NUMERIC(18,4) = 0,
		@sExpCNY_h NUMERIC(18,4) = 0,
		@sExpPHP_h NUMERIC(18,4) = 0,
		@sExpAUD_h NUMERIC(18,4) = 0,
		@sExpKRW_h NUMERIC(18,4) = 0;

	if @pTryRunMode = 'Y' begin
		
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	     )
		insert into #sTmpResult 
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			est.wPoint,
			est.wExpense,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			est2.wTranType as wSettleTranType,
			est2.wComm as wSettleComm,
			est2.wPoint as wSettlePoint,
			est2.wExpense as wSettleExpense,
			est.wFxRate,
			est2.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum_TryRun est
		inner join cteAllSettleTranDtlSum_TryRun est2
			on est.wRelateKey = est2.wRelateKey
			and est.wProcessType != est2.wProcessType
		inner join cteAllSettleTran_TryRun st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wRelateSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			and ISNULL(est2.wProcessType, '') <> 'FREE_POINT'
			and est.wRelateKey is not null
			and ISNULL(est.wRelateKey, '') <> ''
			and st.wStatus <> 'X'
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '')

		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	     )
		insert into #sTmpResult
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			est.wPoint,
			est.wExpense,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			est2.wTranType as wSettleTranType,
			est2.wComm as wSettleComm,
			est2.wPoint as wSettlePoint,
			est2.wExpense as wSettleExpense,
			est.wFxRate,
			est.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum_TryRun est
		inner join cteAllSettleTranDtlSum_TryRun est2
			on est.wRelateKey = est2.wRelateKey
			and est.wProcessType != est2.wProcessType
		inner join cteAllSettleTran_TryRun st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wRelateSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wProcessType = 'PENALTY'
			and ISNULL(est2.wProcessType, '') <> 'FREE_POINT'
			and ISNULL(est.wProcessType, '') <> ''
			and st.wStatus <> 'X'
			and est.wRelateKey is not null
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '')

		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wProcessType, wPoint, wExpense,
			wRelateSettleTranNo, wSettleCurrCode, wFxRate, wDrinkGrp, wRelateKey
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wProcessType, wPoint, wExpense,
			wRelateSettleTranNo, wSettleCurrCode, wFxRate, wDrinkGrp, wRelateKey
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wCompNo, wStatus, wYearMth, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	     )
		insert into #sTmpResult
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			case when (est.wProcessType = 'NEGPOINT_EXP') then 0 else est.wPoint end,
			case when (est.wProcessType = 'NEGPOINT_EXP') then est.wPoint * -1 else est.wExpense end,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			'' as wSettleTranType,
			0 as wSettleComm,
			0 as wSettlePoint,
			0 as wSettleExpense,
			est.wFxRate,
			est.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum_TryRun est		
		inner join cteAllSettleTran_TryRun st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wTranType in ( 'H_Comm', 'H_ExpRemain', 'H_Org', 'H_Paid', 'H_PointExpDtl', 'H_DrinkToCash' )
			and ISNULL(est.wProcessType, '') NOT IN ( 'FREE_POINT')
			and st.wStatus <> 'X'
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '')
	END
	ELSE
	BEGIN
		  
		WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		)
		insert into #sTmpResult 
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			est.wPoint,
			est.wExpense,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			est2.wTranType as wSettleTranType,
			est2.wComm as wSettleComm,
			est2.wPoint as wSettlePoint,
			est2.wExpense as wSettleExpense,
			est.wFxRate,
			est2.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum est
		inner join cteAllSettleTranDtlSum est2
			on est.wRelateKey = est2.wRelateKey
			and est.wProcessType != est2.wProcessType
		inner join cteAllSettleTran st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wRelateSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			and ISNULL(est2.wProcessType, '') <> 'FREE_POINT'
			and est.wRelateKey is not null
			and ISNULL(est.wRelateKey, '') <> ''
			and st.wStatus <> 'X'
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '');

		WITH cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, 
			wSettleCurrCode, wFxRate, wDrinkGrp, wProcessType, wRelateKey 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		), cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
		)
		insert into #sTmpResult
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			est.wPoint,
			est.wExpense,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			est2.wTranType as wSettleTranType,
			est2.wComm as wSettleComm,
			est2.wPoint as wSettlePoint,
			est2.wExpense as wSettleExpense,
			est.wFxRate,
			est.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum est
		inner join cteAllSettleTranDtlSum est2
			on est.wRelateKey = est2.wRelateKey
			and est.wProcessType != est2.wProcessType
		inner join cteAllSettleTran st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wRelateSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wProcessType = 'PENALTY'
			and ISNULL(est2.wProcessType, '') <> 'FREE_POINT'
			and ISNULL(est.wProcessType, '') <> ''
			and st.wStatus <> 'X'
			and est.wRelateKey is not null
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '');

		WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo, wStatus, wSettleLineGrp, wLocationGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wProcessType, wPoint, wExpense,
			wRelateSettleTranNo, wSettleCurrCode, wFxRate, wDrinkGrp, wRelateKey
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wProcessType, wPoint, wExpense,
			wRelateSettleTranNo, wSettleCurrCode, wFxRate, wDrinkGrp, wRelateKey
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		)
		insert into #sTmpResult
			(wSettleTranNo, wAgentCodeIn, wCurrCode, wTranType, wComm, wPoint, wExpense, wRelateSettleTranNo, wSettleCurrCode, wSettleTranType, wSettleComm, wSettlePoint, wSettleExpense, wFxRate, wDrinkGrp, wProcessType, wRelateKey, wLocationGrp)
		select 
			est.wSettleTranNo,
			est.wAgentCodeIn,
			est.wCurrCode,
			est.wTranType,
			est.wComm,
			case when (est.wProcessType = 'NEGPOINT_EXP') then 0 else est.wPoint end,
			case when (est.wProcessType = 'NEGPOINT_EXP') then est.wPoint * -1 else est.wExpense end,
			est.wRelateSettleTranNo,			
			est.wSettleCurrCode,
			'' as wSettleTranType,
			0 as wSettleComm,
			0 as wSettlePoint,
			0 as wSettleExpense,
			est.wFxRate,
			est.wDrinkGrp,
			est.wProcessType,
			est.wRelateKey,
			mc.wLocationGrp
		from cteAllSettleTranDtlSum est		
		inner join cteAllSettleTran st
			on st.wAgentCodeIn = est.wAgentCodeIn
			and st.wSettleTranNo = est.wSettleTranNo
		inner join mCompany mc
			on mc.wCompNo = st.wCompNo
		where 
			est.wTranType in ( 'H_Comm', 'H_ExpRemain', 'H_Org', 'H_Paid', 'H_PointExpDtl', 'H_DrinkToCash' )
			and ISNULL(est.wProcessType, '') NOT IN ( 'FREE_POINT')
			and st.wStatus <> 'X'
			and	wYearMth = @pYearMth
			and wSettleLineGrp = @pLineGrp
			and	(
				est.wAgentCodeIn = @pAgentCodeIn
				or @pAgentCodeIn = '')			
			and (
				st.wLocationGrp = @pLocationGrp
				or @pLocationGrp = '')

	END

	;with cteCountry as 
		(SELECT 
			mc.wCurrCode, wTitle = ISNULL(ml.wTitle,mc.wLocation), mc.wLocation , wLocationGrp = ISNULL(mc.wLocationGrp, ''),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN 'N' ELSE 'Y' END) as wIsOverseaLocation
			FROM 
				mCompany mc with (nolock)
			LEFT JOIN 
				mLookUp ml with (nolock) on mc.wLocation=ml.wCode 
			WHERE 
				ml.wType='COUNTRY' 
			and 
				ml.wActive='Y'
			and
				mc.wStatus= 'A'
			GROUP BY 
				mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp	
	)	
	update e set wLocationGrpName =isnull(m.wTitle, '')
	from #sTmpResult e
	left join cteCountry m on m.wLocationGrp=e.wLocationGrp 
	--select * from #sTmpResult return

	/*
		積分-消費
			H_PointExp
			D_PointExp
			F_CashPointExpSum
			F_PointSum

		佣金-消費
			H_CommExp
			D_CommExp

		佣金+折現-罰息
			H_CommPen
			H_ToCashSum
			D_CommPen
			H_Org
			H_Paid
	*/

-- 積分-消費 Header
	Insert into #sResult
	select 
		'', 
		'H_PointExp',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wSettleCurrCode = 'HKD' then wPoint else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' then wPoint else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' then wPoint else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' then wPoint else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' then wPoint else 0 end) as wKRW,

		SUM(case when wCurrCode = 'HKD' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' then wExpense else 0 end) as wExpKRW,

		wDrinkGrp,
		'',
		''
	from #sTmpResult
	where
		wTranType = 'H_PointExpDtl'
		and wProcessType <> 'FREE_POINT'
	group by			
		wAgentCodeIn,			
		wDrinkGrp
		
-- 積分-消費 Details
	Insert into #sResult
	select 
		'', 
		'D_PointExp',
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		'',
		wFxRate,

		SUM(case when wSettleCurrCode = 'HKD' then wSettlePoint else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' then wSettlePoint else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' then wSettlePoint else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' then wSettlePoint else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' then wSettlePoint else 0 end) as wKRW,

		SUM(case when wCurrCode = 'HKD' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' then wExpense else 0 end) as wExpKRW,

		0,
		wLocationGrpName,
		(CASE WHEN wProcessType in ( 'BF_EXP_CARD', 'CUR_EXP_CARD' ) THEN '*' ELSE '' END)
	from #sTmpResult
	where
		wTranType = 'H_PointDeExp'
	group by
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		wFxRate,
		wProcessType,
		wLocationGrpName

	update top(1) #sResult
	set 
		wTypeDesc = N'本地扣積分'
	where
		wReportType = 'D_PointExp'
		and wRelateSettleTranNo = wSettleTranNo

	update top(1) #sResult
	set 
		wTypeDesc = N'積分調配'
	where
		wReportType = 'D_PointExp'
		and wRelateSettleTranNo <> wSettleTranNo
	
	--update #sResult
	--set
	--	wIncludeCard = '*'
	--from #sResult r
	--inner join (select wSettleTranNo from #sTmpResult st where wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')) tr
	--	on r.wSettleTranNo = tr.wSettleTranNo
	--where
	--	wReportType = 'D_PointExp'

-- 積分-消費 Footer
	Insert into #sResult
	select 
		'', 
		'F_CashPointExpSum',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wCurrCode = 'HKD' and wTranType = 'H_DrinkToCash' then wPoint else 0 end) as wHKD,
		SUM(case when wCurrCode = 'CNY' and wTranType = 'H_DrinkToCash' then wPoint else 0 end) as wCNY,
		SUM(case when wCurrCode = 'PHP' and wTranType = 'H_DrinkToCash' then wPoint else 0 end) as wPHP,
		SUM(case when wCurrCode = 'AUD' and wTranType = 'H_DrinkToCash' then wPoint else 0 end) as wAUD,
		SUM(case when wCurrCode = 'KRW' and wTranType = 'H_DrinkToCash' then wPoint else 0 end) as wKRW,

		SUM(case when wCurrCode = 'HKD' and wTranType = 'H_PointExpDtl' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' and wTranType = 'H_PointExpDtl' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' and wTranType = 'H_PointExpDtl' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' and wTranType = 'H_PointExpDtl' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' and wTranType = 'H_PointExpDtl' then wExpense else 0 end) as wExpKRW,

		0,
		'',
		''
	from #sTmpResult
	where
		wTranType in ( 'H_PointExpDtl', 'H_DrinkToCash' )
		and wProcessType <> 'FREE_POINT'
	group by			
		wAgentCodeIn

		
	select 
		--@sHKD_h = SUM(wHKD),
		--@sCNY_h = SUM(wCNY),
		--@sPHP_h = SUM(wPHP),
		--@sAUD_h = SUM(wAUD),
		--@sKRW_h = SUM(wKRW),
			
		@sExpHKD_h = SUM(wExpHKD),
		@sExpCNY_h = SUM(wExpCNY),
		@sExpPHP_h = SUM(wExpPHP),
		@sExpAUD_h = SUM(wExpAUD),
		@sExpKRW_h = SUM(wExpKRW) 
	from #sResult where wReportType = 'D_PointExp'

	update #sResult
	set 
		wExpHKD = ISNULL(wExpHKD, 0) - ISNULL(@sExpHKD_h, 0), 
		wExpCNY = ISNULL(wExpCNY, 0) - ISNULL(@sExpCNY_h, 0), 
		wExpPHP = ISNULL(wExpPHP, 0) - ISNULL(@sExpPHP_h, 0), 
		wExpAUD = ISNULL(wExpAUD, 0) - ISNULL(@sExpAUD_h, 0), 
		wExpKRW = ISNULL(wExpKRW, 0) - ISNULL(@sExpKRW_h, 0)
	where
		wReportType = 'F_CashPointExpSum'


-- 超額消費/積分餘額
	Insert into #sResult
	select 
		'', 
		'F_PointSum',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wSettleCurrCode = 'HKD' then wPoint else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' then wPoint else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' then wPoint else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' then wPoint else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' then wPoint else 0 end) as wKRW,

		0,
		0,
		0,
		0,
		0,
		wDrinkGrp,
		'',
		''
	from #sTmpResult st
	where
		wTranType = 'H_PointExpDtl'
		and wProcessType <> 'FREE_POINT'
	group by			
		wAgentCodeIn,
		wDrinkGrp


-- Get & update 共用 超額消費/積分餘額
	-- Reset to 0
	Set @sHKD_h = 0;
	Set @sCNY_h = 0;
	Set @sPHP_h = 0;
	Set @sAUD_h = 0;
	Set @sKRW_h = 0;
	Set @sExpHKD_h = 0;
	Set @sExpCNY_h = 0;
	Set @sExpPHP_h = 0;
	Set @sExpAUD_h = 0;
	Set @sExpKRW_h = 0;

	select -- 積分數
		@sExpHKD_h = SUM(wHKD),
		@sExpCNY_h = SUM(wCNY),
		@sExpPHP_h = SUM(wPHP),
		@sExpAUD_h = SUM(wAUD),
		@sExpKRW_h = SUM(wKRW) 
	from #sResult 
	where 
		wReportType = 'F_CashPointExpSum'

	select 
		@sHKD_h = SUM(case when wSettleCurrCode = 'HKD' then wSettlePoint else 0 end),
		@sCNY_h = SUM(case when wSettleCurrCode = 'CNY' then wSettlePoint else 0 end),
		@sPHP_h = SUM(case when wSettleCurrCode = 'PHP' then wSettlePoint else 0 end),
		@sAUD_h = SUM(case when wSettleCurrCode = 'AUD' then wSettlePoint else 0 end),
		@sKRW_h = SUM(case when wSettleCurrCode = 'KRW' then wSettlePoint else 0 end)
	from #sTmpResult
	where
		wTranType = 'H_PointDeExp'
		and wDrinkGrp = '0'
	
	update #sResult
	set 
		wHKD = wHKD - ISNULL(@sHKD_h, 0) - ISNULL(@sExpHKD_h, 0), 
		wCNY = wCNY - ISNULL(@sCNY_h, 0) - ISNULL(@sExpCNY_h, 0), 
		wPHP = wPHP - ISNULL(@sPHP_h, 0) - ISNULL(@sExpPHP_h, 0), 
		wAUD = wAUD - ISNULL(@sAUD_h, 0) - ISNULL(@sExpAUD_h, 0), 
		wKRW = wKRW - ISNULL(@sKRW_h, 0) - ISNULL(@sExpKRW_h, 0)
	where
		wReportType = 'F_PointSum' 
		and wDrinkGrp = '0'


-- Get & update 不共用 超額消費/積分餘額
	-- Reset to 0
	Set @sHKD_h = 0;
	Set @sCNY_h = 0;
	Set @sPHP_h = 0;
	Set @sAUD_h = 0;
	Set @sKRW_h = 0;
	Set @sExpHKD_h = 0;
	Set @sExpCNY_h = 0;
	Set @sExpPHP_h = 0;
	Set @sExpAUD_h = 0;
	Set @sExpKRW_h = 0;

	select 
		@sHKD_h = SUM(case when wSettleCurrCode = 'HKD' then wSettlePoint else 0 end),
		@sCNY_h = SUM(case when wSettleCurrCode = 'CNY' then wSettlePoint else 0 end),
		@sPHP_h = SUM(case when wSettleCurrCode = 'PHP' then wSettlePoint else 0 end),
		@sAUD_h = SUM(case when wSettleCurrCode = 'AUD' then wSettlePoint else 0 end),
		@sKRW_h = SUM(case when wSettleCurrCode = 'KRW' then wSettlePoint else 0 end)
	from #sTmpResult
	where
		wTranType = 'H_PointDeExp'
		and wDrinkGrp = '1'

	update #sResult
	set 
		wHKD = wHKD - ISNULL(@sHKD_h, 0), 
		wCNY = wCNY - ISNULL(@sCNY_h, 0), 
		wPHP = wPHP - ISNULL(@sPHP_h, 0), 
		wAUD = wAUD - ISNULL(@sAUD_h, 0), 
		wKRW = wKRW - ISNULL(@sKRW_h, 0)
	where
		wReportType = 'F_PointSum' 
		and wDrinkGrp = '1'

-- CEILING Part 1 .... Change to Round
	-- H_PointExp, D_PointExp Round before output
	update #sResult
	set 
		wHKD = Round(wHKD, 0) * -1, 
		wCNY = Round(wCNY, 0) * -1, 
		wPHP = Round(wPHP, 0) * -1, 
		wAUD = Round(wAUD, 0) * -1, 
		wKRW = Round(wKRW, 0) * -1,

		wExpHKD = Round(wExpHKD, 0) * -1, 
		wExpCNY = Round(wExpCNY, 0) * -1, 
		wExpPHP = Round(wExpPHP, 0) * -1, 
		wExpAUD = Round(wExpAUD, 0) * -1, 
		wExpKRW = Round(wExpKRW, 0) * -1
	where
		wReportType = 'F_CashPointExpSum'

	update #sResult
	set 
		wHKD = Round(wHKD, 0), 
		wCNY = Round(wCNY, 0), 
		wPHP = Round(wPHP, 0), 
		wAUD = Round(wAUD, 0), 
		wKRW = Round(wKRW, 0)
	where
		wReportType = 'F_PointSum'


-- 佣金-消費 Header
	Insert into #sResult
	select 
		'', 
		'H_CommExp',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wSettleCurrCode = 'HKD' and wTranType = 'H_Comm' then wComm else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' and wTranType = 'H_Comm' then wComm else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' and wTranType = 'H_Comm' then wComm else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' and wTranType = 'H_Comm' then wComm else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' and wTranType = 'H_Comm' then wComm else 0 end) as wKRW,

		SUM(case when wCurrCode = 'HKD' and wTranType = 'H_ExpRemain' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' and wTranType = 'H_ExpRemain' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' and wTranType = 'H_ExpRemain' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' and wTranType = 'H_ExpRemain' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' and wTranType = 'H_ExpRemain' then wExpense else 0 end) as wExpKRW,

		0,
		'',
		''
	from #sTmpResult
	where
		wTranType in ( 'H_Comm', 'H_ExpRemain' )
	group by			
		wAgentCodeIn
	
-- 佣金-消費 Details
	Insert into #sResult
	select 
		'', 
		'D_CommExp',
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		wCurrCode,
		wFxRate,

		SUM(case when wSettleCurrCode = 'HKD' then wSettleComm else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' then wSettleComm else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' then wSettleComm else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' then wSettleComm else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' then wSettleComm else 0 end) as wKRW,

		SUM(case when wCurrCode = 'HKD' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' then wExpense else 0 end) as wExpKRW,

		0,
		wLocationGrpName,
		case when wCurrCode = wSettleCurrCode and wFxRate <> 1 then '#' else '' end
	from #sTmpResult
	where
		wTranType in ( 'H_CommDeExp' )
	group by
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		wCurrCode,
		wSettleCurrCode,
		wFxRate,
		wLocationGrpName

	update top(1) #sResult
	set 
		wTypeDesc = N'本地扣佣金'
	where
		wReportType = 'D_CommExp'
		and wRelateSettleTranNo = wSettleTranNo

	update top(1) #sResult
	set 
		wTypeDesc = N'佣金調配'
	where
		wReportType = 'D_CommExp'
		and wRelateSettleTranNo <> wSettleTranNo


-- 佣金+折現-罰息 header
-- 佣金-消費 Commission數
	-- Reset to 0
	Set @sHKD_h = 0;
	Set @sCNY_h = 0;
	Set @sPHP_h = 0;
	Set @sAUD_h = 0;
	Set @sKRW_h = 0;
	Set @sExpHKD_h = 0;
	Set @sExpCNY_h = 0;
	Set @sExpPHP_h = 0;
	Set @sExpAUD_h = 0;
	Set @sExpKRW_h = 0;

	select 
		@sExpHKD_h = wHKD,
		@sExpCNY_h = wCNY,
		@sExpPHP_h = wPHP,
		@sExpAUD_h = wAUD,
		@sExpKRW_h = wKRW
	from #sResult st
	where
		wReportType = 'H_CommExp'

-- 佣金-消費 Details SUM
	select 
		@sHKD_h = SUM(wHKD),
		@sCNY_h = SUM(wCNY),
		@sPHP_h = SUM(wPHP),
		@sAUD_h = SUM(wAUD),
		@sKRW_h = SUM(wKRW)
	from #sResult st
	where
		wReportType = 'D_CommExp'

	
	declare 
		@sDePenHKD NUMERIC(18,4) = 0,
		@sDePenCNY NUMERIC(18,4) = 0,
		@sDePenPHP NUMERIC(18,4) = 0,
		@sDePenAUD NUMERIC(18,4) = 0,
		@sDePenKRW NUMERIC(18,4) = 0;
	
	select 		
		@sDePenHKD = SUM(case when wCurrCode = 'HKD' then wExpense else 0 end),
		@sDePenCNY = SUM(case when wCurrCode = 'CNY' then wExpense else 0 end),
		@sDePenPHP = SUM(case when wCurrCode = 'PHP' then wExpense else 0 end),
		@sDePenAUD = SUM(case when wCurrCode = 'AUD' then wExpense else 0 end),
		@sDePenKRW = SUM(case when wCurrCode = 'KRW' then wExpense else 0 end)
	from #sTmpResult st
	where
		wTranType = 'H_CommDePen'
	group by
		wAgentCodeIn


	Insert into #sResult 
	values (
		'', 'H_CommPen', '', '', @pAgentCodeIn, '', 0,

		ISNULL(@sExpHKD_h, 0) - ISNULL(@sHKD_h, 0),
		ISNULL(@sExpCNY_h, 0) - ISNULL(@sCNY_h, 0),
		ISNULL(@sExpPHP_h, 0) - ISNULL(@sPHP_h, 0),
		ISNULL(@sExpAUD_h, 0) - ISNULL(@sAUD_h, 0),
		ISNULL(@sExpKRW_h, 0) - ISNULL(@sKRW_h, 0),

		@sDePenHKD,
		@sDePenCNY,
		@sDePenPHP,
		@sDePenAUD,
		@sDePenKRW,

		0, '', '')
	


-- 積分折現金
	Insert into #sResult
	select 
		'', 
		'H_ToCashSum',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wCurrCode = 'HKD' then wComm else 0 end) as wHKD,
		SUM(case when wCurrCode = 'CNY' then wComm else 0 end) as wCNY,
		SUM(case when wCurrCode = 'PHP' then wComm else 0 end) as wPHP,
		SUM(case when wCurrCode = 'AUD' then wComm else 0 end) as wAUD,
		SUM(case when wCurrCode = 'KRW' then wComm else 0 end) as wKRW,

		0 as wExpHKD,
		0 as wExpCNY,
		0 as wExpPHP,
		0 as wExpAUD,
		0 as wExpKRW,

		0,
		'',
		''
	from #sTmpResult
	where
		wTranType = 'H_DrinkToCash'
	group by			
		wAgentCodeIn

-- 佣金+折現-罰息 Details
	Insert into #sResult
	select 
		'', 
		'D_CommPen',
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		wCurrCode,
		wFxRate,

		SUM(case when wSettleCurrCode = 'HKD' then wSettleComm else 0 end * -1) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' then wSettleComm else 0 end * -1) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' then wSettleComm else 0 end * -1) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' then wSettleComm else 0 end * -1) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' then wSettleComm else 0 end * -1) as wKRW,

		SUM(case when wCurrCode = 'HKD' then wExpense else 0 end) as wExpHKD,
		SUM(case when wCurrCode = 'CNY' then wExpense else 0 end) as wExpCNY,
		SUM(case when wCurrCode = 'PHP' then wExpense else 0 end) as wExpPHP,
		SUM(case when wCurrCode = 'AUD' then wExpense else 0 end) as wExpAUD,
		SUM(case when wCurrCode = 'KRW' then wExpense else 0 end) as wExpKRW,

		0,
		wLocationGrpName,
		case when wCurrCode = wSettleCurrCode and wFxRate <> 1 then '#' else '' end
	from #sTmpResult
	where
		wTranType = 'H_CommDePen'
	group by			
		wSettleTranNo,
		wRelateSettleTranNo,
		wAgentCodeIn,
		wCurrCode,
		wSettleCurrCode,
		wFxRate,
		wLocationGrpName

-- H_Org
	Insert into #sResult
	select 
		'', 
		'H_Org',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wCurrCode = 'HKD' then wComm else 0 end) as wHKD,
		SUM(case when wCurrCode = 'CNY' then wComm else 0 end) as wCNY,
		SUM(case when wCurrCode = 'PHP' then wComm else 0 end) as wPHP,
		SUM(case when wCurrCode = 'AUD' then wComm else 0 end) as wAUD,
		SUM(case when wCurrCode = 'KRW' then wComm else 0 end) as wKRW,

		0 as wExpHKD,
		0 as wExpCNY,
		0 as wExpPHP,
		0 as wExpAUD,
		0 as wExpKRW,

		0,
		'',
		''
	from #sTmpResult
	where
		wTranType = 'H_Org'
	group by			
		wAgentCodeIn

-- H_Paid
	Insert into #sResult
	select 
		'', 
		'H_Paid',
		'',
		'',
		wAgentCodeIn,
		'',
		0,

		SUM(case when wSettleCurrCode = 'HKD' and wComm > 0 then wComm else 0 end) as wHKD,
		SUM(case when wSettleCurrCode = 'CNY' and wComm > 0 then wComm else 0 end) as wCNY,
		SUM(case when wSettleCurrCode = 'PHP' and wComm > 0 then wComm else 0 end) as wPHP,
		SUM(case when wSettleCurrCode = 'AUD' and wComm > 0 then wComm else 0 end) as wAUD,
		SUM(case when wSettleCurrCode = 'KRW' and wComm > 0 then wComm else 0 end) as wKRW,

		SUM(case when wSettleCurrCode = 'HKD' and wComm < 0 then wComm else 0 end) as wExpHKD,
		SUM(case when wSettleCurrCode = 'CNY' and wComm < 0 then wComm else 0 end) as wExpCNY,
		SUM(case when wSettleCurrCode = 'PHP' and wComm < 0 then wComm else 0 end) as wExpPHP,
		SUM(case when wSettleCurrCode = 'AUD' and wComm < 0 then wComm else 0 end) as wExpAUD,
		SUM(case when wSettleCurrCode = 'KRW' and wComm < 0 then wComm else 0 end) as wExpKRW,

		0,
		'',
		''
	from #sTmpResult
	where
		wTranType = 'H_Paid'
	group by			
		wAgentCodeIn


-- CEILING Part 2 .... Change To Round
	update #sResult
	set
		wHKD = Round(wHKD, 0), 
		wCNY = Round(wCNY, 0), 
		wPHP = Round(wPHP, 0), 
		wAUD = Round(wAUD, 0), 
		wKRW = Round(wKRW, 0),

		wExpHKD = Round(wExpHKD, 0) * -1, 
		wExpCNY = Round(wExpCNY, 0) * -1, 
		wExpPHP = Round(wExpPHP, 0) * -1, 
		wExpAUD = Round(wExpAUD, 0) * -1, 
		wExpKRW = Round(wExpKRW, 0) * -1
	where
		wReportType in ( 'H_PointExp', 'H_CommExp', 'H_CommPen' )

	update #sResult
	set 
		wHKD = Round(wHKD, 0) * -1, 
		wCNY = Round(wCNY, 0) * -1, 
		wPHP = Round(wPHP, 0) * -1, 
		wAUD = Round(wAUD, 0) * -1, 
		wKRW = Round(wKRW, 0) * -1,

		wExpHKD = Round(wExpHKD, 0), 
		wExpCNY = Round(wExpCNY, 0), 
		wExpPHP = Round(wExpPHP, 0), 
		wExpAUD = Round(wExpAUD, 0), 
		wExpKRW = Round(wExpKRW, 0)
	where
		wReportType in ( 'D_PointExp', 'D_CommExp', 'D_CommPen' )


-- Output
	--select * from #sTmpResult
	select * from #sResult

	IF object_id('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

	IF object_id('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult

	IF object_id('tempdb..#TypeList') IS NOT NULL
		DROP TABLE #TypeList

	IF object_id('tempdb..#IncludeCardList') IS NOT NULL
		DROP TABLE #IncludeCardList
END
GO
