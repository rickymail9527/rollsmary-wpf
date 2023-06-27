SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentIOUStatusForRoll]
(
	/*
		exec dbo.spqGetAgentIOUStatusForRoll '1000031235'	
		exec dbo.spqGetAgentIOUStatusForRoll '1000010180'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
   /*
	-- edmx
    DECLARE @sRtnLst TABLE
    (
    	RowID			BIGINT,
        wAgentCodeIn	VARCHAR(14),
        wTranType		VARCHAR(5),
		wCurrCode		VARCHAR(3),
   		wOSAmount		NUMERIC(18,4) DEFAULT 0      
	);
 
	Select * from @sRtnLst 
	return 
	*/


    
    CREATE TABLE #RtnList 
    (
    	RowID				BIGINT,
        wAgentCodeIn		VARCHAR(14),
        wTranType			VARCHAR(5),
		wCurrCode			VARCHAR(3),       
        wOSAmount			NUMERIC(18,4) DEFAULT 0
	);	
		   
	;With TmpAllIOUTran as (
		Select e.wTranType, e.wCurrCode, 
				e.wAmount, e.wTotSetAmt, ISNULL(e.wCheckOutDateTime, e.wCurDateTime) as wCurDateTime, e.wAgentCodeIn, 
				(case when f.RowID is not null then 'Y' else 'N' end) as wIsFreeze
		From eIOUTran e WITH (NOLOCK)
		left join eCapitalTranFreezeDtl f WITH (NOLOCK) on e.RowID =f.wIOURid and e.wRefNo =f.wIOURefNo        	
		WHERE
			e.wAgentCodeIn=@pAgentCodeIn
			And	e.wTranType IN ('SO','IO','CIO','PO') 
			And e.wStatus = 'O'
			and f.RowID is null 
		Union all
		Select (CASE WHEN e.wTranType In ('SO','TSO', 'CWO') THEN 'SO' ELSE e.wTranType END), e.wCurrCode, 
				e.wAmountHKD as wAmount, e.wTotSetAmt, e.wCurDateTime, e.wAgentCodeIn, 'N' as wIsFreeze				
		From eSpecialIOUTran e WITH (NOLOCK)       	
		WHERE
			e.wAgentCodeIn=@pAgentCodeIn			
			And e.wType In ('F','Y')
        	And e.wTranType IN ('SO','IO','CIO','TSO','CWO') 
			And e.wStatus = 'O'			
	)
	INSERT INTO #RtnList(RowID, wAgentCodeIn, wTranType, wCurrCode, wOSAmount)
		SELECT ROW_NUMBER() OVER (ORDER BY  e.wTranType) AS RowID,
				e.wAgentCodeIn, e.wTranType, e.wCurrCode,
    			SUM(e.wAmount) as wOSAmount    	
			FROM
				TmpAllIOUTran e	
			WHERE wIsFreeze ='N'	       
			GROUP BY
        		e.wAgentCodeIn, e.wTranType, e.wCurrCode
			Order by 
				e.wTranType

	
	--Return 
    --------------------------------------------------------------------------------------------------------------
    SELECT * FROM #RtnList where wOSAmount>0 ORDER BY RowId
    
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList	

END

GO
