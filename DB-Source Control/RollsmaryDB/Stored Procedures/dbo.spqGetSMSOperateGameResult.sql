SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSOperateGameResult]
(
	--exec [dbo].[spqGetSMSOperateGameResult] 29
	@pRowID AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	Create Table #OperateCompPortion(
	   rowID bigint,
	   wOperateCompRID bigint,
	   wCompCName nvarchar(50),
	   wRatio numeric(18,4)
	)


	Create Table #OperateSmsAmount(
	    wOperateTranRID bigint,
		wSmsWinLossDtlTotal numeric(18,4) default 0,
		wSmsWinLossTotalHKD numeric(18,4) default 0
	)

	Create Table #OperateGameOutput(
		 wOperateTranRID bigint,
		 wCustRealWinLoss  numeric(18,4) default 0,
		 wCompRealWinLoss  numeric(18,4) default 0,
	)
	
	declare @pOperateTranRID bigint
	declare @pCompPortionStr nvarchar(300)
	declare @pOperateStatus nvarchar(5)
	declare @pSeqNo int

	select @pOperateStatus = wStatusOperate,@pSeqNo = wSeqNo from eOperateTranDtl where RowId = @pRowID
	select @pOperateTranRID = wOperateTranRID from eOperateTranDtl where RowId = @pRowID

	print @pOperateTranRID 
	print @pSeqNo

	;with OperateCompIncluded as (
			select wOperateCompRID,sum(wRatio) as wRatio from eOperateTranComp where wOperateTranRID = @pOperateTranRID group by wOperateCompRID
	)

	--select * from OperateCompIncluded
	insert into #OperateCompPortion
	select ROW_NUMBER() OVER (ORDER BY o.wRatio) AS RowID,o.wOperateCompRID, mc.wCName,o.wRatio from OperateCompIncluded o 
	   LEFT JOIN mOperateComp mc on mc.RowID = o.wOperateCompRID
	       WHERE mc.wStatus = 'O' order by o.wRatio

	---select * from #OperateCompPortion
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @pTempRId bigint
    declare @pCompRId bigint
    declare @pCompName nvarchar(100)
	declare @pRatio numeric(18,4)
	declare @ratioTemp numeric(18,4)
	declare @previousRatio numeric(18,4)
	declare @sameRatioCount int
	declare @count int
	declare @totalRecord int
	--set @pCompPortionStr = (select top 1 wCompCName + ', ' FROM #OperateCompPortion order by wRatio) 
	--set @ratioTemp = (select top 1 wRatio  FROM #OperateCompPortion order by wRatio) 
	set @totalRecord = (select max(RowID) from #OperateCompPortion)
	--print @totalRecord
	set @sameRatioCount = 0
	set @previousRatio = -1
	set @pCompPortionStr = ''
	DECLARE cuCompPortion CURSOR local static read_only		
		FOR 
			SELECT rowID,wOperateCompRID,wCompCName,wRatio FROM #OperateCompPortion order by wRatio 
		OPEN cuCompPortion
		FETCH NEXT FROM cuCompPortion INTO @pTempRId,@pCompRId,@pCompName, @pRatio
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			if @pTempRId < @totalRecord
			BEGIN
			--current rowid is not the  last record rowId
				if @previousRatio != @pRatio  
				BEGIN
				    if @sameRatioCount >= 1
					BEGIN
					 --print '@previousRatio1 ' + Cast(Convert(decimal,@previousRatio) as nvarchar(5))
				          if @sameRatioCount >= 2
						  BEGIN
							set @pCompPortionStr =  substring (@pCompPortionStr, 0 , len(@pCompPortionStr)) + N'各' + Cast(Convert(decimal,@previousRatio) as varchar(8))  + '%, ' + @pCompName 
						  END
						  ELSE
						  BEGIN
								set @pCompPortionStr =  substring (@pCompPortionStr, 1 , len(@pCompPortionStr)) + ' ' +  Cast(Convert(decimal,@previousRatio) as varchar(8))  + '%, ' + @pCompName 
						  END
						  ------------------------------------
						  --set for the current record	
						  set @sameRatioCount = 1
						  set @previousRatio = @pRatio  
						  ------------------------------------
					END
					ELSE
					BEGIN
						-- First record should fall in the condition firstly
					    --print '@previousRatio2 ' 
						set @pCompPortionStr = @pCompPortionStr + @pCompName + ', '
						if @pTempRId = 1
						BEGIN
						set @sameRatioCount =  1
						END
						set @previousRatio = @pRatio  
					END
				END
				ELSE 
				BEGIN
				-- the current @pRatio == @previousRatio 
					--print '@previousRatio3 ' 
					 if @pTempRId > 1 
					BEGIN
					set @sameRatioCount = @sameRatioCount + 1
					END 
					
					set @pCompPortionStr = @pCompPortionStr + @pCompName + ', '
					set @previousRatio = @pRatio  
				END
			END
			ELSE
			BEGIN
			--current rowid == last record rowId
				  if (@totalRecord = 1)
				  BEGIN
				    set @pCompPortionStr =  @pCompName + ' ' + Cast(Convert(decimal,@pRatio) as varchar(8)) + '%'
				  END 

			      if @previousRatio = @pRatio  
				  BEGIN
				    set @sameRatioCount = @sameRatioCount + 1
	    			if @sameRatioCount >= 2
					BEGIN
						--print '@previousRatio Last 1 ' 
						set @pCompPortionStr = @pCompPortionStr + ',' + @pCompName 
						set @pCompPortionStr = @pCompPortionStr + N'各 ' + Cast(Convert(decimal,@previousRatio) as varchar(8)) + '%'
						set @previousRatio = @pRatio  
					END
				  END
				  ELSE
				  BEGIN
				    if (@totalRecord > 1)
					BEGIN
						if @sameRatioCount > = 2
						BEGIN
							--print '@previousRatio Last 2 ' 
							set @pCompPortionStr = substring (@pCompPortionStr, 1 , len(@pCompPortionStr)) + N'各' + Cast(Convert(decimal,@previousRatio) as varchar(8)) + '%' + ',' + @pCompName 
							set @pCompPortionStr =  substring (@pCompPortionStr, 1 , len(@pCompPortionStr)) + ' ' + Cast(Convert(decimal,@pRatio) as varchar(8)) + '%'
						END
						ELSE
						BEGIN
							set @pCompPortionStr = substring (@pCompPortionStr, 0 , len(@pCompPortionStr)) + ' ' +  + Cast(Convert(decimal,@previousRatio) as varchar(8)) + '%' + ',' + @pCompName 
							set @pCompPortionStr =  substring (@pCompPortionStr, 1 , len(@pCompPortionStr)) + ' ' + Cast(Convert(decimal,@pRatio) as varchar(8)) + '%'
						END
					END
				END
			END
			FETCH NEXT FROM cuCompPortion INTO @pTempRId,@pCompRId,@pCompName, @pRatio
		END
	CLOSE cuCompPortion
    DEALLOCATE cuCompPortion

	print @pCompPortionStr
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------

    insert into #OperateSmsAmount
	     select eDtl.wOperateTranRID,sum(eDtl.wWinLoss),sum((eDtl.wWinLoss * eDtl.wCapitalFxRate * eDtl.wCustFxRate))
    	   from 
		        eOperateTranDtl eDtl 
		  WHERE
		        eDtl.wOperateTranRID = isnull(@pOperateTranRID,0) and eDtl.wSeqNo <= isnull(@pSeqNo,0) 
	   GROUP BY
	            eDtl.wOperateTranRID

	--select * from #OperateSmsAmount
	insert into #OperateGameOutput
	   select cust.wOperateTranRID,custRealWinlossHKD,compRealWinlossHKD from (select wOperateTranRID ,sum(isnull(wRealWinLossHKD,0)) as custRealWinlossHKD from eOperateTranSettle where wOperateTranRID = @pOperateTranRID and wType = 'CUST' group by wOperateTranRID) as cust
	      inner join (select wOperateTranRID,sum(isnull(wRealWinLossHKD,0)) as compRealWinlossHKD from eOperateTranSettle where wOperateTranRID = @pOperateTranRID and wType = 'COMP' group by wOperateTranRID) as comp
		        on cust.wOperateTranRID = comp.wOperateTranRID
	
	----select * from #OperateGameOutput
	
	--@pOperateStatus 1 已確認, 5 已離場計數
	SELECT ( (CASE WHEN  @pOperateStatus = '1' and @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pOperateStatus = '5' and @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pOperateStatus = '1' and @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' end ) end) end )) as wOperateStatus,
		   eDtl.wOperateTranRID,eDtl.wStatusOperate,eDtl.wSeqNo,
		   mg.wAgentCode_Display,mg.wCName as wAgentCName,
		   e.wAgentCodeIn,isnull(e.wCustomerRID,'') as wCustomerRID,
		   eDtl.wGameSite,mlup.wTitle as wGameSiteName,eDtl.wTableName, isnull(e.wRefNo,'') as wRefNo,cust.wCustCName,
		   wCapital,eDtl.wCapitalCurrCode,m.wCName as wCapitalCodeCName,(eDtl.wCapital * eDtl.wCapitalFxRate * eDtl.wCustFxRate) as wCompCapital ,eDtl.wCustCurrCode as wCustCurrCode,
		   m2.wCName as wCustCodeCName,eDtl.wCustFxRate as wExchangeRate,eDtl.wRolling,e.wRollingHKD,eDtl.wWinLoss,(eDtl.wWinLoss * eDtl.wCapitalFxRate * eDtl.wCustFxRate) as wWinLossDtlHKD,
		   convert(numeric(18,4),(t.wSmsWinLossDtlTotal)) as wWinLossDtlTotal,e.wWinLossHKD,
		   convert(numeric(18,4),o.wCustRealWinLoss) as wCustRealWinLossHKD ,convert(numeric(18,4),o.wCompRealWinLoss) as wCompRealWinLossHKD,
		   eDtl.wAmount,@pCompPortionStr as wCompPortion,e.wCompCommRate,
		   eDtl.wMutiplyPercentage,eDtl.wCommRate,eDtl.wPlayType,mlup2.wTitle as wType,(u.wCName + N'跟') as wUpdBy,
		   eDtl.wCapitalTempSMSStr
	  FROM 
	
	       eOperateTranDtl eDtl 
INNER JOIN 
           eOperateTran e on eDtl.wOperateTranRID =  e.RowId    
LEFT  JOIN
           mCurrency m on eDtl.wCapitalCurrCode = m.wCurrCode
RIGHT  JOIN
           mCurrency m2 on eDtl.wCustCurrCode = m2.wCurrCode
LEFT  JOIN
           mCustomer cust on e.wCustomerRID = cust.RowID
LEFT JOIN
		   mUsr u on eDtl.wUpdBy = u.RowID
LEFT JOIN
		   #OperateSmsAmount t on t.wOperateTranRID = eDtl.wOperateTranRID
LEFT JOIN
           mLookup mlup on mlup.wType = 'OPERATESITE' AND mlup.wCode = eDtl.wGameSite
LEFT JOIN
           mLookup mlup2 on mlup2.wType = 'PLAYTYPE' and mlup2.wCode = eDtl.wPlayType
INNER JOIN
           #OperateGameOutput o on e.RowID = o.wOperateTranRID
LEFT JOIN
		   mAgent mg on eDtl.wAgentCodeIn = mg.wAgentCodeIn
WHERE
	eDtl.RowID = @pRowID

	IF OBJECT_ID('tempdb..#OperateCompPortion') IS NOT NULL
		DROP TABLE #OperateCompPortion
	IF OBJECT_ID('tempdb..#OperateSmsAmount') IS NOT NULL
		DROP TABLE #OperateSmsAmount
	IF OBJECT_ID('tempdb..#OperateGameOutput') IS NOT NULL
		DROP TABLE #OperateGameOutput
	
END




GO
