SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetUoAgentSummary_IOUStatus]
(
	-- exec spqGetAgentSummary_IOUStatus '1000010016', 'N'	-- A
	-- exec spqGetAgentSummary_IOUStatus '1000010053', 'N'	-- AA
	-- exec spqGetAgentSummary_IOUStatus '1000010180', 'N'	-- AA1
	@pAgentCode AS VARCHAR(20),
	@pShow2ndShareIOU as varchar(1),
	@pCutOffDate as datetime
)
AS
BEGIN
	SET NOCOUNT ON
    
    -- Clone for VS get DataStructure ------
    DECLARE @sRtnLst TABLE
    (
    	RowID			BIGINT,
        wAgentCodeIn varchar(14),
        wTranType varchar(5),
		wTranTypeDesc nvarchar(10),
		wIOUAmount_Lv	NUMERIC(18,4) DEFAULT 0,
        wIOUNonExpireAmount_Lv NUMERIC(18,4) DEFAULT 0,
        wIOUExpireAmount_Lv NUMERIC(18,4) DEFAULT 0,
        wIOUAmount		NUMERIC(18,4) DEFAULT 0,
        wIOUNonExpireAmount NUMERIC(18,4) DEFAULT 0,
        wIOUExpireAmount NUMERIC(18,4) DEFAULT 0,
		wIOUPenalty NUMERIC(18,4) DEFAULT 0
	);
    -- End ---------------------------------------
    
	 DECLARE @RtnList TABLE
     (
    	RowID			BIGINT,
        wAgentCodeIn varchar(14),
        wTranType varchar(5),
        wTranTypeDesc nvarchar(10),
        wIOUAmount_Lv	NUMERIC(18,4) DEFAULT 0,
        wIOUNonExpireAmount_Lv NUMERIC(18,4) DEFAULT 0,
        wIOUExpireAmount_Lv NUMERIC(18,4) DEFAULT 0,
        wIOUAmount		NUMERIC(18,4) DEFAULT 0,
        wIOUNonExpireAmount NUMERIC(18,4) DEFAULT 0,
        wIOUExpireAmount NUMERIC(18,4) DEFAULT 0,
		wIOUPenalty NUMERIC(18,4) DEFAULT 0
        --wIOUAmount_LvSO NUMERIC(18,4) DEFAULT 0    
	);	
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Declare @pAgentCodeIn varchar(14)
		
	set  @pAgentCodeIn = (select   top 1 wAgentCodeIn from mAgent where wAgentCode = @pAgentCode)
	Set @sCutOffDate = CONVERT(date,@pCutOffDate)
	Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
		From eIOUPenalty ip 
		Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
			  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	INSERT INTO
    	@RtnList
	SELECT ROW_NUMBER() OVER (ORDER BY  e.wTranType) AS RowID,
			va.wLvlAgentCodeIn, e.wTranType, (CASE e.wTranType WHEN 'IO' THEN 'IOU' WHEN 'CIO' THEN N'公司U' 
								WHEN 'SO' THEN N'股本' END) as wTranTypeDesc, 
			--
			SUM((CASE WHEN e.wTranType IN ('SO') And va.wShareLevel is not null And @pShow2ndShareIOU = 'N' THEN 
					(CASE WHEN va.wShareLevel = m.wShareLevel THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)
				 ELSE isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) END)) as wAmount_Lv, 
			0 as wIOUNonExpireAmount_Lv,
    		SUM((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN
    				(CASE WHEN e.wTranType IN ('SO') And va.wShareLevel is not null And @pShow2ndShareIOU = 'N' THEN 
    					(CASE WHEN va.wShareLevel = m.wShareLevel THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)
    				ELSE isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) END)
    			 ELSE 0 END)) as wIOUExpireAmount_Lv,
    		--
			SUM((CASE WHEN e.wAgentCodeIn = @pAgentCodeIn THEN 
				isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wAmount, 0 as wIOUNonExpireAmount,
    		SUM((CASE WHEN e.wAgentCodeIn = @pAgentCodeIn And
    			DateAdd(d, e.wCreditDay-1, CONVERT(date, e.wCurDateTime)) < @sCutOffDate 
    			THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount, 
			isnull(@sIOUPenalty, 0) as wIOUPenalty
    		--
    		--SUM((CASE WHEN e.wTranType IN ('SO') And va.wShareLevel is not null THEN 
					--(CASE WHEN vl.wShareLevel != m.wShareLevel THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)
				 --ELSE 0 END)) as wIOUAmount_LvSO 
    		--SUM((CASE WHEN DateAdd(d, e.wCreditDay-1, e.wDate) < @sCutOffDate 
    		--	THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount
        FROM
        	eIOUTran e
        	inner join 
        		(Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth='') va	
        		on va.wAgentCodeIn = e.wAgentCodeIn
			inner join mAgent m on m.wAgentCodeIn =va.wAgentCodeIn
        WHERE
        	e.wTranType IN ('SO','IO','CIO','PO')
        AND
        	e.wStatus = 'O'
        GROUP BY
        	va.wLvlAgentCodeIn, e.wTranType
        Order by 
			e.wTranType
	--------------------------------------------------------------------------------------------------------------	
	Update @RtnList Set wIOUNonExpireAmount_Lv = wIOUAmount_Lv  - isnull(wIOUExpireAmount_Lv ,0),
						wIOUNonExpireAmount = wIOUAmount - isnull(wIOUExpireAmount,0)						
    --------------------------------------------------------------------------------------------------------------    
	INSERT INTO
    	@RtnList	
    SELECT
    	isnull(MAX(RowID),0)+1, 
        @pAgentCodeIn AS wAgentCodeIn, '' as wTranType, N'總計' as wTranTypeDesc,
        SUM(wIOUAmount_Lv) AS wIOUAmount_Lv,
        SUM(wIOUAmount_Lv)-SUM(wIOUExpireAmount_Lv) as wIOUNonExpireAmount_Lv,
        SUM(wIOUExpireAmount_Lv) AS wIOUExpireAmount_Lv,
        SUM(wIOUAmount) AS wIOUAmount,
        SUM(wIOUAmount)-SUM(wIOUExpireAmount) as wIOUNonExpireAmount,
        SUM(wIOUExpireAmount) AS wIOUExpireAmount,
		isnull(@sIOUPenalty, 0) as wIOUPenalty
        --SUM(wIOUAmount_LvSO) AS wIOUAmount_LvSO
    FROM @RtnList r
    --------------------------------------------------------------------------------------------------------------
    SELECT * FROM @RtnList ORDER BY RowId
    
    --SELECT * FROM @sRtnLst
END




GO
