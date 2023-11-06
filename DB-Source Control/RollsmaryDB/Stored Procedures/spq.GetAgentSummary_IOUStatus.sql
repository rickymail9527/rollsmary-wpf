SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_IOUStatus]
(
	/*
		exec spqGetAgentSummary_IOUStatus '1000010016', 'N'	-- A
		exec spqGetAgentSummary_IOUStatus '1000010039', 'N'	-- Z		
		exec spqGetAgentSummary_IOUStatus '1000010053', 'N'	-- AA
		exec spqGetAgentSummary_IOUStatus '1000010180', 'N'	-- AA1
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pShow2ndShareIOU as varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON
    
    -- Clone for VS get DataStructure ------
    DECLARE @sRtnLst TABLE
    (
    	RowID			BIGINT,
        wAgentCodeIn	VARCHAR(14),
        wTranType	VARCHAR(5),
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
    
    CREATE TABLE #RtnList 
    (
    	RowID			BIGINT,
        wAgentCodeIn	VARCHAR(14),
        wTranType	VARCHAR(5),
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

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sDefaultMainCageCodeIn varchar(14)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wShareLevel int
    )
        

	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode = '001'
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo And s.wCageCodeIn = @sDefaultMainCageCodeIn
	--	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where v.wLvlAgentCodeIn = @pAgentCodeIn	And v.wExpireYearMth=''
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;
    ----------------------------------------------------------------------------
    
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sCutOffDate Datetime, @sIOUPenalty NUMERIC(18,4) 
	Set @sCutOffDate = CONVERT(date, Getdate())
	IF @sSHRInterfaceOn ='Y' BEGIN
		WITH cteAllIOUPenalty AS (
				    SELECT RowID, wCurPenalty, wTotSettleAmt, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus 
					FROM dbo.eIOUPenalty AS eip
				    -- UNION ALL
				    -- SELECT RowID, wCurPenalty, wTotSettleAmt, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus  
					-- FROM arch.vwIOUPenalty AS vip
			     )
		Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
			From cteAllIOUPenalty ip
				inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O'
	END
	ELSE BEGIN
		WITH cteAllIOUPenalty AS (
				    SELECT RowID, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn 
					FROM dbo.eIOUPenalty AS eip
				    -- UNION ALL
				    -- SELECT RowID, wCurPenalty, wTotSettleAmt, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn  
					-- FROM arch.vwIOUPenalty AS vip
			     )
		Select @sIOUPenalty = sum(isnull(ip.wCurPenalty,0)- isnull(ip.wTotSettleAmt,0))
			From cteAllIOUPenalty ip 
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				  And ip.wStatus = 'O' And ip.wAgentCodeIn = @pAgentCodeIn
	END
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	;With cteAllIOUTran AS (
		SELECT RowID, wTranType, wAmount, wTotSetAmt, wCreditDay, wCurDateTime, wAgentCodeIn, wCheckOutDateTime, wStatus
		FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wTranType, wAmount, wTotSetAmt, wCreditDay, wCurDateTime, wAgentCodeIn, wCheckOutDateTime, wStatus 
		FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wAmountHKD, wTotSetAmt, wCreditDay, wCurDateTime, wAgentCodeIn, wType, wStatus
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wAmountHKD, wTotSetAmt, wCreditDay, wCurDateTime, wAgentCodeIn, wType, wStatus
		FROM arch.vwSpecialIOUTran AS vsit
	),
	TmpAllIOUTran as (
		Select e.wTranType, e.wAmount, e.wTotSetAmt, e.wCreditDay, ISNULL(e.wCheckOutDateTime, e.wCurDateTime) as wCurDateTime, e.wAgentCodeIn, va.wLvlAgentCodeIn, va.wShareLevel
			From cteAllIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
		WHERE
        	e.wTranType IN ('SO','IO','CIO','PO') 
			And e.wStatus = 'O'
		Union all
		Select (CASE WHEN e.wTranType In ('SO','TSO', 'CWO') THEN 'SO' ELSE e.wTranType END), e.wAmountHKD as wAmount, e.wTotSetAmt, e.wCreditDay, e.wCurDateTime, e.wAgentCodeIn, 
				va.wLvlAgentCodeIn, va.wShareLevel
			From cteAllSpecialIOUTran e
        	inner join (Select * from #sTmpLevelList) va on va.wAgentCodeIn = e.wAgentCodeIn
		WHERE
			@sSHRInterfaceOn = 'Y'
			And e.wType In ('F','Y')
        	And e.wTranType IN ('SO','IO','CIO','TSO','CWO') 
			And e.wStatus = 'O'			
	)
	INSERT INTO
    	#RtnList
	SELECT ROW_NUMBER() OVER (ORDER BY  e.wTranType) AS RowID,
			e.wLvlAgentCodeIn, e.wTranType, (CASE e.wTranType WHEN 'IO' THEN 'IOU' WHEN 'CIO' THEN N'公司U' 
								WHEN 'SO' THEN N'股本' END) as wTranTypeDesc, 
			--
			SUM((CASE WHEN e.wTranType IN ('SO') And e.wShareLevel is not null And @pShow2ndShareIOU = 'N' THEN 
					(CASE WHEN e.wShareLevel = m.wShareLevel THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)
				 ELSE isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) END)) as wAmount_Lv, 
			0 as wIOUNonExpireAmount_Lv,
    		SUM((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN
    				(CASE WHEN e.wTranType IN ('SO') And e.wShareLevel is not null And @pShow2ndShareIOU = 'N' THEN 
    					(CASE WHEN e.wShareLevel = m.wShareLevel THEN isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)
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
			TmpAllIOUTran e
			inner join mAgent m on m.wAgentCodeIn =e.wAgentCodeIn        
        GROUP BY
        	e.wLvlAgentCodeIn, e.wTranType
        Order by 
			e.wTranType
	--------------------------------------------------------------------------------------------------------------	
	Update #RtnList Set wIOUNonExpireAmount_Lv = wIOUAmount_Lv  - isnull(wIOUExpireAmount_Lv ,0),
						wIOUNonExpireAmount = wIOUAmount - isnull(wIOUExpireAmount,0)						
    --------------------------------------------------------------------------------------------------------------    
	INSERT INTO
    	#RtnList	
    SELECT
    	isnull(MAX(RowID),0)+1, 
        @pAgentCodeIn AS wAgentCodeIn, '' as wTranType, '' as wTranTypeDesc,
        SUM(wIOUAmount_Lv) AS wIOUAmount_Lv,
        SUM(wIOUAmount_Lv)-SUM(wIOUExpireAmount_Lv) as wIOUNonExpireAmount_Lv,
        SUM(wIOUExpireAmount_Lv) AS wIOUExpireAmount_Lv,
        SUM(wIOUAmount) AS wIOUAmount,
        SUM(wIOUAmount)-SUM(wIOUExpireAmount) as wIOUNonExpireAmount,
        SUM(wIOUExpireAmount) AS wIOUExpireAmount,
		isnull(@sIOUPenalty, 0) as wIOUPenalty
        --SUM(wIOUAmount_LvSO) AS wIOUAmount_LvSO
    FROM #RtnList r
    --------------------------------------------------------------------------------------------------------------
    SELECT * FROM #RtnList ORDER BY RowId
    
    --SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END




GO
