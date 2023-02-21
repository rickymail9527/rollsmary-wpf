SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUCreditSummary]
(
	/*
	-- exec spqGetIOUCreditSummary '1000010180', '1000000001'	-- AA1 (Share)
	-- exec spqGetIOUCreditSummary '1000010249', '1000000001'	-- AAB122 (DownLine)
	-- exec spqGetIOUCreditSummary '4000019399', '1000000001'	-- AA18 (Individual)
	
	exec spqGetIOUCreditSummary '2100010364', '2100000001', 'macau', 'mac01'	-- FA1
	exec spqGetIOUCreditSummary '2100010364', '1000000001', 'macau', 'mac01'
	exec spqGetIOUCreditSummary '2100010364', '3100000001', 'australia', 'aust01'
	*/

	@pAgentCodeIn AS			varchar(14),
    @pCageCodeIn AS				VARCHAR(14),
	@pLocation AS				VARCHAR(50)='macau',
	@pLocationGrp AS			VARCHAR(15)='mac01',
	@pCurrCode AS				VARCHAR(3)='',
	@pType AS					VARCHAR(50)=''	-- 未用, marker type
)
AS
BEGIN
	SET NOCOUNT ON;

	Declare @sCreditDay int, @sPenaltyRate NUMERIC(18,4)
	--------------------------------------------------------------------------------------	
	Declare @sCurrCode varchar(3)
	SELECT TOP 1 @sCurrCode = wCurrCode  FROM mCompany WHERE wLocation = @pLocation
    -- Find Individual Setting for Agent First
	Select @sCreditDay = s.wCreditDay, @sPenaltyRate = s.wPenaltyRate From eIOUPenaltySet s 
		INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
		Where s.wType='I' And s.wAgentCodeIn=@pAgentCodeIn	

	-- Find Default Setting of Share base on agentlevel seq (change search method at 20150619 marco)
	IF (@sCreditDay is null or @sPenaltyRate is null)	
		Select @sCreditDay = (CASE WHEN ps.wAgentCodeIn_Share=@pAgentCodeIn THEN ps.wCreditDay_Share ELSE ps.wCreditDay END), 
			   @sPenaltyRate = (CASE WHEN ps.wAgentCodeIn_Share=@pAgentCodeIn THEN ps.wPenaltyRate_Share  ELSE wPenaltyRate END) 
			From mAgentLevel v
				inner join magent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
				inner join eIOUPenaltySet ps on ps.wType='D' and ps.wAgentCodeIn_Share=v.wLvlAgentCodeIn
				inner join mCompany mc ON ps.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
			where v.wAgentCodeIn=@pAgentCodeIn and v.wExpireYearMth=''
			Order by v.wAgentlevel

	-- Find Default Setting of Share Group (change search method at 20150619 marco)
	IF (@sCreditDay is null or @sPenaltyRate is null)	
		Select @sCreditDay = (CASE WHEN ps.wAgentCodeIn_Share=@pAgentCodeIn THEN ps.wCreditDay_Share ELSE ps.wCreditDay END), 
			   @sPenaltyRate = (CASE WHEN ps.wAgentCodeIn_Share=@pAgentCodeIn THEN ps.wPenaltyRate_Share  ELSE wPenaltyRate END) 
			From mAgentLevel v
				inner join magent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
				inner join eIOUPenaltySet ps on ps.wType='D' and ps.wAgentCodeIn_Group=v.wLvlAgentCodeIn and ps.wAgentCodeIn_Share=a.wRelateAgentCodeIn
				inner join mCompany mc ON ps.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
			where v.wAgentCodeIn=@pAgentCodeIn and v.wExpireYearMth=''
				and v.wIsShareGrp='Y' and v.wShareLevel=(Select wShareLevel From mAgent Where wAgentCodeIn=@pAgentCodeIn)			
			Order by v.wAgentlevel

	-- IF CNY, default CreditDay to 20, start at 09/30/2015 8:00
	IF (@pCurrCode = 'CNY') BEGIN
		SET @sCreditDay = 20
	END

	/* -- Check setting more than one
		select s.wcompno, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, a.wAgentCode, a1.wAgentCode , a.wAgentCode_Old, count(*)
			from eIOUPenaltySet s
			left join magent a on a.wAgentCodeIn=s.wAgentCodeIn_Group
			left join magent a1 on a1.wAgentCodeIn=s.wAgentCodeIn_Share
			Where s.wType='D'
			Group by s.wcompno, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, a.wAgentCode, a1.wAgentCode  , a.wAgentCode_Old
			having count(*) > 1
	*/

	/* Old Search Method
		-- Find Default Setting For Share
		IF (@sCreditDay is null or @sPenaltyRate is null)	
			Select @sCreditDay = s.wCreditDay_Share, @sPenaltyRate = s.wPenaltyRate_Share From eIOUPenaltySet s 
			INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where s.wType='D' And s.wAgentCodeIn_Share=@pAgentCodeIn
		-- Find Default Setting For Share Group
		IF (@sCreditDay is null or @sPenaltyRate is null)	
			Select Top 1 @sCreditDay = s.wCreditDay, @sPenaltyRate = s.wPenaltyRate From eIOUPenaltySet s
				inner Join 
					(Select wLvlAgentCodeIn From mAgentLevel v Where wAgentCodeIn=@pAgentCodeIn And wIsShareGrp='Y' 
						And wShareLevel=(Select wShareLevel From mAgent Where wAgentCodeIn=@pAgentCodeIn) And wExpireYearMth='') v
				on v.wLvlAgentCodeIn=s.wAgentCodeIn_Group
				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = @pLocationGrp
				Where wType='D'
	*/
	--------------------------------------------------------------------------------------	
    
    ;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip) AS wStoreCashChip, 
            SUM(wMthInterestAmt) AS wMthInterestAmt,
			SUM(wCapitalAmt) AS wCapitalAmt,
            SUM(wYellowAmt) AS wYellowAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
		INNER JOIN mCompany mc ON mab.wCompNo = mc.wCompNo
		WHERE 
			mab.wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
		AND
			mc.wLocationGrp = @pLocationGrp
        GROUP BY 
        	wAgentCodeIn
    )    
    
	SELECT
		credit.wCreditDay, CONVERT(NUMERIC(18,4),credit.wPercent) as wPercent,
		isnull(creditSum.total + ISNULL(ab.wMthInterestAmt, 0), 0) AS wCreditAll,
		isnull(creditSum.cageTotal,0) AS wCreditCage,
		CONVERT(NUMERIC(18,4),isnull(iou.total,0)) AS wIOUAll,
		CONVERT(NUMERIC(18,4),isnull(iou.cageTotal,0)) AS wIOUCage
	FROM
		(Select @pAgentCodeIn as wAgentCodeIn, isnull(@sCreditDay,0) as wCreditDay, isnull(@sPenaltyRate,0) as wPercent) AS credit
	LEFT JOIN
		(SELECT 
    		wAgentCodeIn, 
			SUM(wCreditAmt + wCapitalAmt) AS total,
			SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wCreditAmt + wCapitalAmt + wMthInterestAmt ELSE 0 END) AS cageTotal
		FROM 
    		eCreditTran ec
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ec.wCurrCode = cp.wCurr 
		WHERE 
    		wAgentCodeIn = @pAgentCodeIn And wStatus ='O'
		GROUP BY 
    		wAgentCodeIn
		) AS creditSum ON credit.wAgentCodeIn=creditSum.wAgentCodeIn
    LEFT JOIN
    	cteAgentBal ab ON ab.wAgentCodeIn = credit.wAgentCodeIn
	LEFT JOIN
		(SELECT 
    		wAgentCodeIn, 
			SUM(wAmountHKD - wTotSetAmtHKD) AS total,
			SUM(CASE WHEN wCageCodeIn = @pCageCodeIn THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) AS cageTotal
		FROM 
    		eIOUTran 
		WHERE
    		RIGHT(wTranType, 1) = 'O'
        AND
        	wStatus = 'O'
		AND
    		wAgentCodeIn = @pAgentCodeIn 
		AND
			wCurrCode = @sCurrCode
		GROUP BY 
    		wAgentCodeIn
		) AS iou ON credit.wAgentCodeIn=iou.wAgentCodeIn 
	END



GO
