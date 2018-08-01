SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGePotentialAgent]
(
@pYear varchar(4), 
@pMonth varchar(2),
@pFmDate		DATETIME2(7),
@pToDate		DATETIME2(7),
@pLineGrp		NVARCHAR(10),
@pAccountType	VARCHAR(10),
@pType			VARCHAR(10)='' -- 'A' = 上月轉碼過億今月不過名單, 'B' = 批額超過1千萬轉碼不過億名單, 'C' = 無批額本週轉碼過億名單, 'D' = 無批額本月轉碼過億名單

)
AS
BEGIN

  DECLARE @sRtnLst TABLE
    (
		wAgentCodeIn		VARCHAR(14), 
		wAgentCode			NVARCHAR(20) , 
		wAgentCName			NVARCHAR(30) , 
		wAgentCode_Display	NVARCHAR(40) , 
		wLastRollingAmt		NUMERIC(18,4)  DEFAULT 0, 
		wRollingAmt			NUMERIC(18,4)  DEFAULT 0, 
		wWeekRollingAmt		NUMERIC(18,4)  DEFAULT 0, 
		wCreditAmt			NUMERIC(18,4)  DEFAULT 0, 
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0
	);

	CREATE TABLE #CommList 
    (	
		wCompNo int,    	
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC (18,4) default 0,
    	wBFDrinkShare NUMERIC (18,4) default 0,
    	wBFDrinkNonShare NUMERIC (18,4) default 0,
    	wDrinkShare NUMERIC (18,4) default 0,
    	wDrinkNonShare NUMERIC (18,4) default 0,
    	wExpense NUMERIC (18,4) default 0,
    	wExpenseC NUMERIC (18,4) default 0
    );
	DECLARE @sYearMth varchar(6)=@pYear+@pMonth
	DECLARE @pLastYearMth  varchar(6)=@pYear+@pMonth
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
	SET @pLastYearMth  =@pLastYear+@pLastMonth
	
	IF @pType = 'A' BEGIN 

	;WITH cteRolling as(
		Select 
			 t.wAgentCodeIn ,s.wYear,s.wMonth,SUM(rd.wRolling) as wRolling
		From 
			mSettlePeriod s 
		inner Join 
			eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn
		inner Join 
			eRollTran t on t.wTranNo=rd.wTranNo				
		Where 
			((s.wYear=@pYear And s.wMonth=@pMonth ) or (s.wYear=@pLastYear And s.wMonth=@pLastMonth ))
			AND ISNULL(t.wShowType,'') in ('','BX','E')
		Group by 
			t.wAgentCodeIn,s.wYear,s.wMonth
		HAVING
				CASE WHEN (s.wYear=@pLastYear And s.wMonth=@pLastMonth ) THEN SUM(rd.wRolling) ELSE 0 END >= 100000000
			and
				CASE WHEN (s.wYear=@pYear And s.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END < 100000000
		)
		
		SELECT  
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentName ,
			CASE WHEN (cter.wYear=@pLastYear And cter.wMonth=@pLastMonth ) THEN SUM(cter.wRolling) ELSE 0 END  as wLastRollingAmt,
			CASE WHEN (cter.wYear=@pYear And cter.wMonth=@pMonth ) THEN SUM(cter.wRolling) ELSE 0 END as wRollingAmt,
			0 as wWeekRollingAmt, 
			0 as wCreditAmt, 
			0 as wDrinkShareAmount,
			0 as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		GROUP BY 
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName,
			cter.wYear,
			cter.wMonth 
		
	END
	IF @pType = 'B' BEGIN 
		;WITH cteCreditTran as(
		Select 
			 wAgentCodeIn ,SUM(wCreditAmt) as wCreditAmt
		From 
			eCreditTran
		WHERE 
			YEAR(wCreateDate)=@pYear and MONTH(wCreateDate)=@pMonth
		GROUP BY 
			wAgentCodeIn
		HAVING	
			SUM(wCreditAmt)>=10000000
		),
		cteRolling as (
			SELECT 
				t.wAgentCodeIn,MAX(ctec.wCreditAmt) as wCreditAmt,SUM(rd.wRolling) as wRolling
			FROM 
				cteCreditTran ctec 
			inner join
				mSettlePeriod s on (s.wYear=@pYear And s.wMonth=@pMonth )
			inner Join 
				eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn and rd.wAgentCodeIn=ctec.wAgentCodeIn
			inner Join 
				eRollTran t on t.wTranNo=rd.wTranNo	
			WHERE ISNULL(t.wShowType,'') in ('','BX','E')
			Group by 
				t.wAgentCodeIn,s.wYear,s.wMonth
			HAVING
				CASE WHEN (s.wYear=@pYear And s.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END < 100000000
		)
		SELECT  
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentName ,
			0 as wLastRollingAmt,
			wRolling as wRollingAmt,
			0 as wWeekRollingAmt, 
			wCreditAmt as wCreditAmt, 
			0 as wDrinkShareAmount,
			0 as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
	END

	IF @pType = 'C' BEGIN 

		Insert into #CommList
			EXEC spqGetAgentCommDrink 0, @sYearMth, '', '', 'Y', 'N', 'N', '';

		;WITH cteCreditTran as(
		Select 
			 wAgentCodeIn ,SUM(wCreditAmt) as wCreditAmt
		From 
			eCreditTran
		WHERE 
			CONVERT(DATE,wCreateDate)>= CONVERT(DATE,@pFmDate) and CONVERT(DATE,wCreateDate)<=CONVERT(DATE,@pToDate)
		GROUP BY 
			wAgentCodeIn
		HAVING	
			SUM(wCreditAmt)=0
		),
		cteRolling as (
			SELECT 
				t.wAgentCodeIn,MAX(ctec.wCreditAmt) as wCreditAmt,SUM(rd.wRolling) as wRolling
			FROM 
				cteCreditTran ctec 
			inner join
				mSettlePeriod s on (s.wYear=@pYear And s.wMonth=@pMonth )
			inner Join 
				eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn and rd.wAgentCodeIn=ctec.wAgentCodeIn
			inner Join 
				eRollTran t on t.wTranNo=rd.wTranNo	
			WHERE 
				CONVERT(DATE,rd.wDate)>= CONVERT(DATE,@pFmDate) and CONVERT(DATE,rd.wDate)<=CONVERT(DATE,@pToDate)
				AND ISNULL(t.wShowType,'') in ('','BX','E')
			Group by 
				t.wAgentCodeIn,s.wYear,s.wMonth
			HAVING
				CASE WHEN (s.wYear=@pYear And s.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END > 100000000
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
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentName ,
			0 as wLastRollingAmt,
			0 as wRollingAmt,
			wRolling as wWeekRollingAmt, 
			0 as wCreditAmt, 
			ctec.wDrinkShare as wDrinkShareAmount,
			ctec.wDrinkNonShare as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join
			cteCommList ctec on ctec.wAgentCodeIn=cter.wAgentCodeIn
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
	END

	IF @pType = 'D' BEGIN 

		Insert into #CommList
			EXEC spqGetAgentCommDrink 0, @sYearMth, '', '', 'Y', 'N', 'N', '';

		;WITH cteCreditTran as(
		Select 
			 wAgentCodeIn ,SUM(wCreditAmt) as wCreditAmt
		From 
			eCreditTran
		WHERE 
			YEAR(wCreateDate)=@pYear and MONTH(wCreateDate)=@pMonth
		GROUP BY 
			wAgentCodeIn
		HAVING	
			SUM(wCreditAmt)=0
		),
		cteRolling as (
			SELECT 
				t.wAgentCodeIn,MAX(ctec.wCreditAmt) as wCreditAmt,SUM(rd.wRolling) as wRolling
			FROM 
				cteCreditTran ctec 
			inner join
				mSettlePeriod s on (s.wYear=@pYear And s.wMonth=@pMonth )
			inner Join 
				eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn and rd.wAgentCodeIn=ctec.wAgentCodeIn
			inner Join 
				eRollTran t on t.wTranNo=rd.wTranNo	
			WHERE ISNULL(t.wShowType,'') in ('','BX','E')
			Group by 
				t.wAgentCodeIn,s.wYear,s.wMonth
			HAVING
				CASE WHEN (s.wYear=@pYear And s.wMonth=@pMonth ) THEN SUM(rd.wRolling) ELSE 0 END > 100000000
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
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentName ,
			0 as wLastRollingAmt,
			0 as wRollingAmt,
			wRolling as wWeekRollingAmt, 
			0 as wCreditAmt, 
			ctec.wDrinkShare as wDrinkShareAmount,
			ctec.wDrinkNonShare as wDrinkNonShareAmount
		FROM 
			cteRolling as cter 
		inner join 
			mAgent ma on cter.wAgentCodeIn=ma.wAgentCodeIn
		left join
			cteCommList ctec on ctec.wAgentCodeIn=cter.wAgentCodeIn
		WHERE 
			(@pAccountType='' or ma.wAccountType =@pAccountType)
		
	END

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL 
		DROP TABLE #CommList

END







GO
