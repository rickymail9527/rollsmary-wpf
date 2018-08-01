SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [test].[spqGetSMSRolling]
(
	/*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec test.spqGetSMSRolling '1600078309'
		exec test.spqGetSMSRolling '1000135167'
		
		exec test.spqGetSMSRolling '1000010181'
		*/
	@pRowID AS		BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE	
    	@sCustWinLossBatchNo	VARCHAR(14),
		@sRollTranNo			BIGINT,
		@sAgentCodeIn			BIGINT,
		@sAgentCode				NVARCHAR(20),
		@sAgentCode_Display		NVARCHAR(30),
		@sAgentCName			NVARCHAR(30),
		@sAgentEName			NVARCHAR(30),
		@sStartTime				DATETIME,
		@sEndTime				DATETIME,
		@sDate					DATETIME,
		@sStatus				VARCHAR(5),
		@sWinLoss				DECIMAL(18,4),
		@sRolling				DECIMAL(18,4),
		@sCompNo				INT,
		@sYearMth				NVARCHAR(6),
        @sAgentLineGrp			NVARCHAR(10),
		@sUpdtBy				BIGINT,
		@sUpdCName				NVARCHAR(30),
		@sUsrID					VARCHAR(15),
		@sAgentLine 			NVARCHAR(100) = ''
    
  
	-----------------------------
		SELECT	
			@sRollTranNo = cwt.wRollTranNo,
			@sStartTime	 = cwt.wStartTime,
			@sEndTime	 = cwt.wEndTime,
			@sStatus	 = cwt.wStatus,
			@sRolling	 = cwt.wRollingAmt,
			@sCompNo	 = cwt.wCompNo,
            @sCustWinLossBatchNo = cwt.wBatchNo,
			@sUpdtBy	= cwt.wUpdBy
		FROM 
			eCustWinLossTran cwt WITH (NOLOCK)
        LEFT JOIN
        	mCompany c ON cwt.wCompNo = c.wCompNo
		LEFT JOIN 
			mCustomer mc on mc.RowID = cwt.wCustomerRid
		WHERE	
			cwt.RowID = @pRowID
        
        -- 要加埋轉更前的上下數
        SELECT 
        	@sWinLoss = SUM(wWinLoss)
        FROM
        	eCustWinLossTran cwt WITH (NOLOCK)
        WHERE
        	wRollTranNo = @sRollTranNo
        -- If need this customer winloss
        -- wBatchNo = @sCustWinLossBatchNo
        
        
        SELECT @sDate = wDate FROM ePlaceShift WHERE wCompNo = @sCompNo AND wComplete = 0
		SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod WHERE wCompNo = @sCompNo and (CONVERT(DATE,@sDate) BETWEEN wStartDate and wEndDate)


		-- 集團首次, 本館首次, 本金, 轉碼
		SELECT 
			@sAgentCodeIn = wAgentCodeIn, 
            @sRolling = wRolling
		FROM 
			eRollTran WITH (NOLOCK)
		WHERE 
			RowID = @sRollTranNo

		SELECT 
			@sAgentCode			= wAgentCode,
			@sAgentCode_Display = CASE WHEN ISNULL(wAgentCode_Old, '') = '' THEN wAgentCode ELSE wAgentCode_Old END,
			@sAgentCName			= wCName,
			@sAgentEName			= wEName
		FROM 
			mAgent ma WITH (NOLOCK)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn

		SELECT 
			TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
		FROM 	
    		eRollTran rt
		INNER JOIN
			mAgentLevel al ON rt.wAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn = al.wLvlAgentCodeIn AND al.wExpireYearMth = ''
		INNER JOIN
			mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
		INNER JOIN
			mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
		WHERE
			rt.rowid = @pRowID
		AND
    		al.wExpireYearMth = ''
		AND
    		alGrp.wExpireYearMth = ''
		ORDER BY
			alGrp.wAgentLevel DESC
            
		SELECT @sUpdCName = wCName , @sUsrID = wUsrId FROM mUsr WHERE RowID = @sUpdtBy
		;WITH cteOverShiftFilter AS (
        	SELECT wBatchNo, RowID = MAX(RowID) FROM eCustWinLossTran WHERE wRollTranNo = @sRollTranNo GROUP BY wBatchNo            	
        )

		
		SELECT 
			RowID				=   ROW_NUMBER() OVER (ORDER BY cwt.RowID),
			wAgentCode			=	@sAgentCode,
			wAgentCode_Display	=	@sAgentCode_Display,
			wAgentEName			=	@sAgentEName,
			wAgentCName			=	@sAgentCName,
			wUpLvlAgentCode		=	aUp.wAgentCode,
            wAgentLine			=   @sAgentLine ,
			wCapitalRemark		=	wCapitalRemark,
			wLeaveRemark		=	wLeaveRemark,
			wCustWinLoss		=	wWinLoss,
			wStatus				=	@sStatus,
			wUpdDt				=	cwt.wUpdDt,
			wStartTime			=	@sStartTime,
			wEndTime			=	@sEndTime,
			wWinLoss			=	@sWinLoss,
			wRolling			=	@sRolling,
			wUpdBy				=	@sUpdCName,
			wUsrID				=	@sUsrID
		FROM 
			eCustWinLossTran cwt WITH (NOLOCK)
        INNER JOIN
        	cteOverShiftFilter fil ON cwt.RowID = fil.RowID
		LEFT JOIN
    		mAgent a ON a.wAgentCodeIn = @sAgentCodeIn
		LEFT JOIN
	    	mAgent aUp ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
END



GO
