SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoCompanyIouSummary]
(  
	-- account_A2
    -- exec [uoa].[spqGetUoCompanyIouSummary] '2013-04-09','1000010180', 'A',
	@pDate AS 		DATETIME2 = '0001-01-01 00:00:00',
	@pAgentCodeIn varchar(14),
	@pIouType as varchar(1), --A for All 個人及下線,P for Person 個人,S for Subordinate 下線
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	 SET NOCOUNT ON
	 DECLARE @sAgentCode nvarchar(20) ,
			@sType NVARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 CREATE TABLE #compIouTable
	 --declare @compIouTable Table
	 (
		compNo int,
		compCName nvarchar(10),
		iouAmt NUMERIC(18,4) DEFAULT 0,
        wPenaltyAmt NUMERIC (18,4) DEFAULT 0
	 )
	 
	 declare @sYearMth varchar(6)
	 declare @sStatus nvarchar(1)

	 if (@pDate is null or @pDate = '0001-01-01 00:00:00')
	 begin 
	   --Set @pDate = DATEADD(day,1,getdate())
	   Set @pDate = getdate()
	   set @sStatus = 'O'
	 end
	 else
	 begin
		 --Set @pDate = DATEADD(day,1,@pDate)
		 set @pDate = @pDate
		  set @sStatus = 'C'
	 end 
	 set @sYearMth = subString(convert(varchar(10),getDate(),112),1,6)

	-- 下線戶口 -------------------------------------------------------------------------------
	SELECT 
    	wAgentCodeIn
    INTO
    	#sDownAgentCodeIn
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @pAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	group by 
    	wAgentCodein
    -------------------------------------------------------------------------------------------

	 if (@pIouType = 'P') begin
     	DELETE #sDownAgentCodeIn WHERE wAGentCodeIn != @pAgentCodeIn
	 end
     ELSE IF (@pIOUType = 'S') BEGIN
     	DELETE #sDownAgentCodeIn WHERE wAGentCodeIn = @pAgentCodeIn
     END
 
	     if (@sStatus = 'O') begin
			INSERT INTO
            	#compIouTable(compNo,compCName,iouAmt)
	     	SELECT 
            	c.wCompNo, c.wCName as compName, iou.wAmount
			from 
            	(SELECT 
                	wCompNo, 
					isnull(SUM(
					case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
						isnull(e.wAmountHKD,0) - isnull(e.wTotSetAmtHKD,0)
					else
						isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0)
					end	),0) AS wAmount
              	FROM
			        eIOUTran e
				WHERE
					e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sDownAgentCodeIn)
				AND
        			e.wTranType IN ('SO','IO','CIO','PO')
				AND
        			e.wStatus = 'O' 
				AND
					(e.wCurrCode = @pCurrCode or @pCurrCode = '')
                GROUP BY 
                	wCompNo
                ) AS iou
		 	inner join 
				mCompany c on iou.wCompNo = c.wCompNo
				where c.wStatus = 'A' and c.wNotForRolling = 0 and (c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			order by 
				c.wSortSeq
		end   
		else begin 
			
		;WITH cteBackDayOutstanding AS
        (
        	SELECT 
            	wRefNo 
            FROM 
            	eIOUTran iou 
            WHERE 
               iou.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sDownAgentCodeIn)
			AND
    	     	wTranType IN ('SO','IO','CIO','PO')
            AND
            	(
            		wStatus = 'O'
                OR 
                	(wStatus='C' AND iou.wLastSettleDate >= @pDate)
                )
			 AND
	         	iou.wCurDateTime <= @pDate
            GROUP BY 
            	wRefNo
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wRefNo, SUM( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end) AS wTotSetAmt
		    FROM
    			eIOUTran iou
        	LEFT JOIN
	        	cteBackDayOutstanding bdo ON bdo.wRefNo = iou.wRefNo
		    WHERE
    		 	iou.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sDownAgentCodeIn)
            AND
            	wTranType IN ('SR','IR','CIR','PR')
        	AND
	         	iou.wCurDateTime <= @pDate
			AND
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wRefNo
        )

		--select * from cteBackDayTotSetAmt

		INSERT INTO
             #compIouTable(compNo,compCName,iouAmt)
		SELECT 
		   e.wCompNo,c.wCName, sum( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then e.wAmountHKD else e.wAmount end - isnull(bdo.wTotSetAmt,0)) 
		FROM 
		   eIOUTran e
		LEFT JOIN 
		   cteBackDayTotSetAmt bdo on e.wRefNo = bdo.wRefNo
		LEFT JOIN 
		   mCompany c on c.wCompNo = e.wCompNo  
		WHERE 
		    e.wTranType IN ('SO','IO','CIO','PO') 
	   
		AND  
		    c.wNotForRolling = 0  
		AND 
		    c.wStatus = 'A' 
		AND
		   	e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sDownAgentCodeIn)
		AND
	        e.wCurDateTime <= @pDate
		AND
			(e.wCurrCode = @pCurrCode or @pCurrCode = '')
		AND
			(c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
		GROUP BY
		  e.wCompNo,c.wCName
		

    END
	
--	insert into @compIouTable(compNo,compCName,iouAmt, wPenaltyAmt)
--	select '0','總計',sum(iouAmt), SUM(wPenaltyAmt) from @compIouTable 
	
	select compNo, compCName, iouAmt from #compIouTable  order by compNo


	IF OBJECT_ID('tempdb..#compIouTable') IS NOT NULL
		DROP TABLE #compIouTable
END




GO
