SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetPenaltySummary]
(
	/*	
	"
		exec ApiGet.UO_GetPenaltySummary '1000044632', 'HKD', 'A'
	*/
	@pAgentCodeIn	varchar(14),
	@pCurrCode		varchar(3)='',
	@pShowType	varchar(1)=''		-- 'A'= All, 'P'=Personal, 'S'=Sub-Agent
)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml
	
	--declare @sRtnLst as TABLE
	--( 
	--	wType_TT		VARCHAR(50),
	--	wType			varchar(15),
	--	wCurDateTime	datetime2(7),
	--	wAgentCodeIn	varchar(14),
	--	wBorrowerCName	nvarchar(30),
	--	wRefNo			varchar(30),
	--	wCurrCode_TT	VARCHAR(50),
	--	wCurrCode		varchar(3),
	--	wAmount			numeric(18,4),
	--	wPenaltyAmt		numeric(18,4)
	-- );
	--select * from  @sRtnLst
	--return
	
	
	CREATE table #sTranLst 
	(
		wType			varchar(15),
		wCurDateTime	datetime2(7),
		wAgentCodeIn	varchar(14),
		wBorrowerCName	nvarchar(30),
		wRefNo			varchar(30),
		wCurrCode		varchar(3),
		wAmount			numeric(18,4),
		wPenaltyAmt		numeric(18,4)
	)
	create table #subAgentCodeIn_Cur
	(
		wAgentCodeIn varchar(14),			-- Agent
		wLvlAgentCodeIn varchar(14),		-- upper agent
		wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
		wIsShare int,						-- wAgentCodeIn is share or not
		wShareLevel int,					-- Share level of wAgentCodeIn
		wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
		wLvlShareLevel int,					-- upper share Level of wAgentCodeIn
        wGroupHasCapital BIT				-- does this shareGrp has capital
		UNIQUE Clustered (wAgentCodeIn)
    )
	create table #subAgentCodeIn_Prev
	(
		wAgentCodeIn varchar(14),			-- Agent
		wLvlAgentCodeIn varchar(14),		-- upper agent
		wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
		wIsShare int,						-- wAgentCodeIn is share or not
		wShareLevel int,					-- Share level of wAgentCodeIn
		wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
		wLvlShareLevel int,					-- upper share Level of wAgentCodeIn
        wGroupHasCapital BIT				-- does this shareGrp has capital
		UNIQUE Clustered (wAgentCodeIn)
    )
	declare @sYearMth varchar(6)
	DECLARE @sAgentCode nvarchar(20) 
	declare @sType VARCHAR(10)
	
	Declare	@sStartDateTime datetime2(7)
	Declare	@sEndDateTime datetime2(7)
	
	declare @sPrevYearMth varchar(6)
	declare @sPrevDateTime datetime2(7)


	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYearMth = '201406';
	END
	ELSE
	BEGIN
		SET @sYearMth =convert(varchar(6), getdate(), 112)
		 --Select @sYearMth=max(m.wYear+m.wMonth) from mSettlePeriod m with (nolock) 
			--inner join mCompany c with (nolock) on c.wCompNo= m.wCompNo
			--where  c.wMain =1
	END
	
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	 
	 Select @sStartDateTime =wStartDateTime, @sEndDateTime = wEndDateTime  
	 from mSettlePeriod m with (nolock) 
	 inner join mCompany c with (nolock) on c.wCompNo= m.wCompNo
	 where  m.wYear +m.wMonth =@sYearMth and c.wMain =1
	 
	 set @sPrevYearMth=convert(varchar(6), DATEADD (month, -1, CONVERT(datetime,  @sYearMth+'01', 112)),112)

	 Select @sPrevDateTime = wEndDateTime  from mSettlePeriod m with (nolock) 
	 inner join mCompany c with (nolock) on c.wCompNo= m.wCompNo
	 where  m.wYear +m.wMonth =@sPrevYearMth and c.wMain =1

	 if @pShowType in ('A', 'S')
	 begin
		-- 本月
		insert into #subAgentCodeIn_Cur (wAgentCodeIn, wLvlAgentCodeIn,	wLevel,	wIsShare,	wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital)
			Select wAgentCodeIn, wLvlAgentCodeIn,	wLevel,	wIsShare,	wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital
					FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
		-- 本月前
		insert into #subAgentCodeIn_Prev (wAgentCodeIn, wLvlAgentCodeIn,	wLevel,	wIsShare,	wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital)
			Select wAgentCodeIn, wLvlAgentCodeIn,	wLevel,	wIsShare,	wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital
				   --FROM dbo.fnGetLevelListWithFilter(NULL, @sPrevYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
				   FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
	 end
	 if @pShowType ='P'		-- Agent Only
	 begin
		insert into #subAgentCodeIn_Cur (wAgentCodeIn)
			Select @pAgentCodeIn as wAgentCodeIn
		insert into #subAgentCodeIn_Prev (wAgentCodeIn)
			Select @pAgentCodeIn as wAgentCodeIn		
	 end
	 else if @pShowType ='S'	-- Sub-Agent Only
	 begin
		delete from #subAgentCodeIn_Cur where wAgentCodeIn  = @pAgentCodeIn -- OR wAgentCodeIn!='6100020824'
		delete from #subAgentCodeIn_Prev where wAgentCodeIn = @pAgentCodeIn -- OR wAgentCodeIn!='6100020824'
	 end

	
	 -- B/F Months
		;WITH cteBackDayOutstanding AS (
        	SELECT 
            	iou.wRefNo
            FROM 
            	eIOUTran iou  with (nolock)
			INNER JOIN
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iou.wAgentCodeIn 
            WHERE 
    			--iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
       --     AND
    	     	iou.wTranType IN ('SO','IO','CIO')
            AND
            	iou.wCurDateTime<=@sPrevDateTime
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @sPrevDateTime)
                )
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)
            GROUP BY 
            	iou.wRefNo
			UNION ALL
			SELECT 
            	iou.wRefNo
            FROM 
            	dbo.eSpecialIOUTran iou  with (nolock)
			INNER JOIN
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iou.wAgentCodeIn 
            WHERE 
    			--iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
       --     AND
    	     	iou.wTranType IN ('SO','IO','CIO')
            AND
            	iou.wCurDateTime<=@sPrevDateTime
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @sPrevDateTime)
                )
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)
            GROUP BY 
            	iou.wRefNo          
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wRefNo, SUM(wAmount) AS wAmount
		    FROM
    			eIOUTran iou  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iou.wAgentCodeIn
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            --AND
            --	iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
            AND
	         	wCurDateTime <=@sPrevDateTime	
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY
            	iou.wRefNo 
			union all
			SELECT
				iou.wRefNo, SUM(wAmount) AS wAmount
		    FROM
    			eSpecialIOUTran iou  with (nolock) 
			inner join 
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iou.wAgentCodeIn
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            --AND
            --	iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
            AND
	         	wCurDateTime <=@sPrevDateTime	
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY
            	iou.wRefNo 
       ), cteBackDayPenalty AS (
			SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND(iouPD.wCurPenalty, 4)) AS wPenaltyAmt 
            FROM 
            	eIOUPenalty iouP  with (nolock) 
            INNER JOIN
            	eIOUPenaltyDtl iouPD  with (nolock) ON iouPD.wStatus='A' AND iouP.RowID = iouPD.wPenaltyRID
			INNER JOIN
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iouP.wAgentCodeIn
            WHERE
    	    --	iouP.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
	        --AND
            	iouP.wActionType = ''
			AND 
				iouP.wMType IN ('IOU','Y','F')
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            --AND
            --	iouPD.wDate<=@sPrevDateTime
			AND
				iouPD.wYearMth<=@sPrevYearMth  
            AND
            	(iouP.wStatus = 'O' 
				--OR (iouP.wStatus = 'C' AND ISNULL(iouP.wLastSettleDate,GETDATE()) >= @sPrevDateTime)
				)		
			AND 
				(@pCurrCode='' or iouP.wCurrCode =@pCurrCode)	
            GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND(iouPS.wAmount, 4)) AS wPenaltySettleAmt
            FROM 
            	eIOUPenalty iouP  with (nolock) 
			INNER JOIN 
				dbo.mSettlePeriod m with (nolock) ON m.wPeriodCodeIn =iouP.wPeriodCodeIn
			INNER JOIN 
            	eioupenaltysettle iouPS  with (nolock) ON iouPS.wPenaltyRID=iouP.Rowid 
			INNER JOIN
				#subAgentCodeIn_Prev sap with (nolock) on sap.wAgentCodeIn = iouP.wAgentCodeIn
	    	WHERE 
            --	iouP.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Prev)
            --AND
            	iouPS.wType IN ('ADJ' ,'ME')
			AND 
				iouPS.wMType IN ('IOU','Y','F')
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
			AND
				iouP.wStatus='O'          
            --AND 
            --	iouP.wCurDateTime<=@sPrevDateTime	  
			AND 
				m.wYear+m.wMonth<@sYearMth
			AND 
				(@pCurrCode='' or iouP.wCurrCode =@pCurrCode)	
            GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
        ), cteRelatedRefNo AS (
        	SELECT wRefNo FROM cteBackDayOutstanding
            UNION
            SELECT wRefNo FROM cteBackDayPenalty
        )
    
		Insert into #sTranLst (wType, wAgentCodeIn, wCurDateTime, 
								wBorrowerCName,	wRefNo,	wCurrCode,	wAmount,	wPenaltyAmt)
		SELECT	'BF' as wType,
			iou.wAgentCodeIn,		 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,
			iou.wRefNo,
			iou.wCurrCode,
			( iou.wAmount  - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
		FROM
        	eIOUTran iou  with (nolock) 
		INNER JOIN 
			cteRelatedRefNo crn with (nolock) ON CRN.wRefNo = iou.wRefNo
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        --AND
        --	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0	
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0	
		AND 
			(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
		UNION ALL
		SELECT	'BF' as wType,
			iou.wAgentCodeIn,		 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,
			iou.wRefNo,
			iou.wCurrCode,
			( iou.wAmount  - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
		FROM
        	dbo.eSpecialIOUTran iou  with (nolock) 
		INNER JOIN 
			cteRelatedRefNo crn with (nolock) ON CRN.wRefNo = iou.wRefNo
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        --AND
        --	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0	
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0	
		AND 
			(@pCurrCode='' or iou.wCurrCode =@pCurrCode)


	 -- Current Month 
		;WITH cteBackDayOutstanding AS (
        	SELECT 
            	iou.wRefNo
            FROM 
            	eIOUTran iou  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iou.wAgentCodeIn
            WHERE 
    			--iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
       --     AND
    	     	iou.wTranType IN ('SO','IO','CIO')
            AND
            	iou.wCurDateTime between @sStartDateTime and  @sEndDateTime
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @sEndDateTime)
                )
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY 
            	iou.wRefNo
			UNION ALL
			SELECT 
            	iou.wRefNo
            FROM 
            	dbo.eSpecialIOUTran iou  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iou.wAgentCodeIn
            WHERE 
    			--iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
       --     AND
    	     	iou.wTranType IN ('SO','IO','CIO')
            AND
            	iou.wCurDateTime between @sStartDateTime and  @sEndDateTime
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @sEndDateTime)
                )
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY 
            	iou.wRefNo          
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wRefNo, SUM(wAmount) AS wAmount
		    FROM
    			eIOUTran iou  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iou.wAgentCodeIn
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            --AND
            --	iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
            AND
	         --	wCurDateTime between @sStartDateTime and  @sEndDateTime
			 	wCurDateTime between '1900-01-01' and  @sEndDateTime
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY
            	iou.wRefNo 
			union all
			SELECT
				iou.wRefNo, SUM(wAmount) AS wAmount
		    FROM
    			eSpecialIOUTran iou  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iou.wAgentCodeIn
		    WHERE
            	iou.wTranType IN ('SR','IR','CIR')
            --AND
            --	iou.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
            AND
	         --	wCurDateTime between @sStartDateTime and  @sEndDateTime
			 	wCurDateTime between '1900-01-01' and  @sEndDateTime
			AND 
				(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
            GROUP BY
            	iou.wRefNo 
       ), cteBackDayPenalty AS (
			SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND(iouPD.wCurPenalty, 4)) AS wPenaltyAmt 
            FROM 
            	eIOUPenalty iouP  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iouP.wAgentCodeIn
            INNER JOIN
            	eIOUPenaltyDtl iouPD  with (nolock) ON iouPD.wStatus='A' AND iouP.RowID = iouPD.wPenaltyRID
            WHERE
    	    --	iouP.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
	        --AND
            	iouP.wActionType = ''
			AND 
				iouP.wMType IN ('IOU', 'Y', 'F')
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            --AND
            --	iouPD.wDate between @sStartDateTime and  @sEndDateTime 
			AND
				iouPD.wYearMth = @sYearMth 
            AND
            	(iouP.wStatus = 'O' 
				--OR (iouP.wStatus = 'C' AND ISNULL(iouP.wLastSettleDate,GETDATE()) >= @sEndDateTime)
				)
			AND 
				(@pCurrCode='' or iouP.wCurrCode =@pCurrCode)	
	        GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	iouP.wIOURid, iouP.wRefNo, SUM(ROUND(iouPS.wAmount,4)) AS wPenaltySettleAmt
            FROM 
            	eIOUPenalty iouP  with (nolock) 
			INNER JOIN
				#subAgentCodeIn_Cur sac with (nolock) on sac.wAgentCodeIn = iouP.wAgentCodeIn
			INNER JOIN 
				dbo.mSettlePeriod m ON m.wPeriodCodeIn=iouP.wPeriodCodeIn
			INNER JOIN 
            	eioupenaltysettle iouPS  with (nolock) ON iouPS.wPenaltyRID=iouP.Rowid 
	    	WHERE 
            --	iouP.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeIn_Cur)
            --AND
            	iouPS.wType IN ('ADJ' ,'ME') 
			AND 
				iouPS.wMType IN ('IOU', 'Y', 'F')
			AND
				iouP.wStatus='O'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            AND 
				m.wYear+m.wMonth=@sYearMth
			--AND 
            --	iouP.wCurDateTime between @sStartDateTime and  @sEndDateTime	
			AND 
				(@pCurrCode='' or iouP.wCurrCode =@pCurrCode)	
            GROUP BY 
            	iouP.wIOURid, iouP.wRefNo
        ), cteRelatedRefNo AS (
        	SELECT wRefNo FROM cteBackDayOutstanding
            UNION
            SELECT wRefNo FROM cteBackDayPenalty
        )
    
		Insert into #sTranLst (wType, wAgentCodeIn, wCurDateTime, 
								wBorrowerCName,	wRefNo,	wCurrCode,	wAmount,	wPenaltyAmt)
		SELECT	'CURRENT' as wType,
			iou.wAgentCodeIn,		 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,
			iou.wRefNo,
			iou.wCurrCode,
			( iou.wAmount  - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
		FROM
        	eIOUTran iou  with (nolock) 
		INNER JOIN
			cteRelatedRefNo crn with (nolock) ON iou.wRefNo = crn.wRefNo
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        --AND
        --	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
		AND 
			(@pCurrCode='' or iou.wCurrCode =@pCurrCode)
		UNION ALL
		SELECT	'CURRENT' as wType,
			iou.wAgentCodeIn,		 
			iou.wCurDateTime,					
            cust.wCustCName as wBorrowerCName,
			iou.wRefNo,
			iou.wCurrCode,
			( iou.wAmount  - ISNULL(bdIOU.wAmount,0)) AS wAmount,  -- 未歸還本金
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) AS wPenaltyAmt -- 罰息
		FROM
        	dbo.eSpecialIOUTran iou  with (nolock) 
		INNER JOIN
			cteRelatedRefNo crn with (nolock) ON iou.wRefNo = crn.wRefNo
        LEFT JOIN 
			cteBackDayPenalty iouP  with (nolock) ON iou.wRefNo = iouP.wRefNo
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPR  with (nolock) ON iouP.wIOURid = iouPR.wIOURid
        LEFT JOIN
        	cteBackDayTotSetAmt bdIOU  with (nolock) ON iou.wRefNo = bdIOU.wRefNo
        LEFT JOIN
        	mCompany c  with (nolock) ON iou.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer cust  with (nolock) on cust.RowID =iou.wCustomerRid 
        WHERE
        	iou.wTranType IN ('SO','IO','CIO')
        --AND
        --	iou.wRefNo IN (SELECT wRefNo FROM cteRelatedRefNo)
        AND
            --(iouP.wPenaltyAmt - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
			(ISNULL(iouP.wPenaltyAmt, 0) - ISNULL(iouPR.wPenaltySettleAmt,0)) > 0
		AND 
			(@pCurrCode='' or iou.wCurrCode =@pCurrCode)	
	/*
	-- Sub-Total by B/F and Current Month
	Insert into #sTranLst (wType, wAgentCodeIn, wCurDateTime, 
								wBorrowerCName,	wRefNo,	wCurrCode,	wAmount,	wPenaltyAmt)
	Select 
		'TT_BFAgent' as wType, '' as wAgentCodeIn, null as wCurDateTime, '' as wBorrowerCName, '' as wRefNo,	wCurrCode,	sum(wAmount) as wAmount, sum(wPenaltyAmt) as wPenaltyAmt
	from #sTranLst 
	where wAgentCodeIn =@pAgentCodeIn 
		 and wType='BF'
	group by wCurrCode 
	union all
	Select 
		'TT_BFSubAgent' as wType, '' as wAgentCodeIn, null as wCurDateTime, '' as wBorrowerCName, '' as wRefNo,	wCurrCode,	sum(wAmount) as wAmount, sum(wPenaltyAmt) as wPenaltyAmt
	from #sTranLst 
	where wAgentCodeIn != @pAgentCodeIn 
		 and wType='BF'
	group by wCurrCode 
	union all
	Select 
		'TT_CurAgent' as wType, '' as wAgentCodeIn, null as wCurDateTime, '' as wBorrowerCName,	'' as wRefNo,	wCurrCode,	sum(wAmount) as wAmount, sum(wPenaltyAmt) as wPenaltyAmt
	from #sTranLst 
	where wAgentCodeIn =@pAgentCodeIn 
		 and wType='CURRENT'
	group by wCurrCode 
	union all
	Select 
		'TT_CurSubAgent' as wType, '' as wAgentCodeIn, null as wCurDateTime, '' as wBorrowerCName, '' as wRefNo,	wCurrCode,	sum(wAmount) as wAmount, sum(wPenaltyAmt) as wPenaltyAmt
	from #sTranLst 
	where wAgentCodeIn != @pAgentCodeIn 
		 and wType='CURRENT'
	group by wCurrCode 

	-- Grand Total (B/F and Current Month)
	Insert into #sTranLst (wType, wAgentCodeIn, wCurDateTime, 
								wBorrowerCName,	wRefNo,	wCurrCode,	wAmount,	wPenaltyAmt)
	Select 
		'TT_Grand' as wType, '' as wAgentCodeIn, null as wCurDateTime, '' as wBorrowerCName, '' as wRefNo,	wCurrCode,	sum(wAmount) as wAmount, sum(wPenaltyAmt) as wPenaltyAmt
	from #sTranLst 
	where wType in ('TT_BFAgent','TT_BFSubAgent','TT_CurAgent','TT_CurSubAgent')
	group by wCurrCode 
	*/
	-- return
	-- select * from  #sTranLst order by  wType,  wCurDateTime desc, wAgentCodeIn
	 select *,'TT_MARKER_TYPE' as wType_TT,'TT_CURRENCY' as wCurrCode_TT  from  #sTranLst order by  wCurDateTime desc, wType, wAgentCodeIn
	--select * from  #sTranLst order by   wRefNo, wType, wCurDateTime desc, wAgentCodeIn
	--select wRefNo, SUM(wPenaltyAmt) from  #sTranLst 
	--GROUP BY wRefNo
	--order by  wRefNo  -- wType,  wCurDateTime desc, wAgentCodeIn
	--SELECT wAgentCodeIn, wCurrCode, SUM(wPenaltyAmt)
	--from  #sTranLst 
	--GROUP BY wAgentcodeIn, wCurrCode
	--ORDER BY wAgentcodeIn



	IF OBJECT_ID('tempdb..#subAgentCodeIn_Cur') IS NOT NULL
		DROP TABLE #subAgentCodeIn_Cur
	IF OBJECT_ID('tempdb..#subAgentCodeIn_Prev') IS NOT NULL
		DROP TABLE #subAgentCodeIn_Prev 
	IF OBJECT_ID('tempdb..#sTranLst') IS NOT NULL
		DROP TABLE #sTranLst
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetPenaltySummary] TO [ITUserSU]
GO
