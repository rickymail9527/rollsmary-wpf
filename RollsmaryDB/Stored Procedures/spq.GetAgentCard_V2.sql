SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCard_V2]
	@pRowId			BIGINT = 0,
	@pAgentCodeIn	VARCHAR(14) = '',
	@pCardNo		VARCHAR(50) = '',	
	@pCardType		VARCHAR(5) = '',
	@pStatus		VARCHAR(1) = ''	
AS
BEGIN
	/*
	SELECT TOP 1000 [RowID],[wCompNo],[wAgentCodeIn],[wMainCardCodeIn],[wCardCodeIn],[wCardNo],[wCName_First],[wCName_Last],[wEName_First]
		  ,[wEName_Last],[wBirthDay],[wIdNo],[wTelCountryCode],[wTelNo],[wShowIOU],[wShowIOU_DnLv],[wShowDeposit],[wShowDepositCard]
		  ,[wShowRoll],[wShowRoll_DnLv],[wShowExp],[wShowComm],[wShowDrink],[wCardPass],[wCreditType],[wCreditAmt],[wRemark],[wType]
		  ,[wStatus],[wExpireDate],[wUpdBy],[wUpdDt],[wIsReceive],[wAgentCode],[wAgentCName],[wAgentNickName],[wAgentCodeOld],[wLineGrp]
		  ,[wMainAgentCode],[wMainAgentCName],[wMainAgentNickName],[wMainCardNo],[wCashBal],[wCardType],[wUpdByCName],[wAgentCode_Display]
	  FROM [dbo].[vwAgentCard] 
	  WHERE (RowID = @pRowId OR @pRowId = 0) AND
			(wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND
			(wCardNo = @pCardNo OR @pCardNo = '') AND
			(wType = @pCardType OR @pCardType = '') AND
			(wStatus = @pStatus OR @pStatus = '')
	*/
	;WITH cteAllACCT AS (
	--    SELECT vacct.wBal, vacct.wCardCodeIn, vacct.wCurDateTime FROM arch.vwAgentCardCashTran AS vacct
	--    UNION ALL
	   SELECT eacct.wBal, eacct.wCardCodeIn, eacct.wCurDateTime FROM dbo.eAgentCardCashTran AS eacct
	)
	SELECT	TOP 100 ac.RowID, ac.wCompNo, ac.wAgentCodeIn, ac.wMainCardCodeIn, ac.wCardCodeIn, ac.wCardNo, ac.wCName_First, ac.wCName_Last, 
			ac.wEName_First, ac.wEName_Last, ac.wBirthDay, ac.wIdNo, ac.wTelCountryCode, ac.wTelNo, ac.wShowIOU, ac.wShowIOU_DnLv, 
			ac.wShowDeposit, ac.wShowDepositCard, ac.wShowRoll, ac.wShowRoll_DnLv, ac.wShowExp, ac.wShowComm, ac.wShowDrink, 
			ac.wCardPass, ac.wCreditType, ac.wCreditAmt, ac.wRemark, ac.wType, ac.wStatus, ac.wExpireDate, ac.wUpdBy, ac.wUpdDt,ac.wIsReceive, 
			a.wAgentCode, a.wCName AS wAgentCName, a.wNickName AS wAgentNickName, a.wAgentCode_Old AS wAgentCodeOld, a.wLineGrp,
			aMain.wAgentCode AS wMainAgentCode, aMain.wCName AS wMainAgentCName, aMain.wNickName AS wMainAgentNickName,
			acMain.wCardNo AS wMainCardNo,
			(SELECT TOP 1 wBal FROM cteAllACCT WHERE wCardCodeIn = ac.wCardCodeIn ORDER BY wCurDateTime DESC) AS wCashBal,
			lu.wTitle as wCardType,
			u.wCName AS wUpdByCName, a.wAgentCode_Display, ac.wCardGroup
	FROM
		mAgentCard ac
	LEFT JOIN
		mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN
		mAgentCard acMain ON acMain.wCardCodeIn = ac.wMainCardCodeIn
	LEFT JOIN
		mAgent aMain ON aMain.wAgentCodeIn = acMain.wAgentCodeIn
	LEFT JOIN
		mLookup lu WITH (NOLOCK) ON lu.wType = 'CardType' AND lu.wCode = ac.wType
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID
	WHERE (ac.RowID = @pRowId OR @pRowId = 0) AND
		  (ac.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND
		  (ac.wCardNo = @pCardNo OR @pCardNo = '') AND
		  (ac.wType = @pCardType OR @pCardType = '') AND
		  (ac.wStatus = @pStatus OR @pStatus = '')	

	/*
	------------------------------------------------------------------------
	-- Trace Log
	DECLARE 	        		        	            
	    @sSPName VARCHAR(100),
	    @sRtnCode INT,
	    @sLogData NVARCHAR(4000),
		@sErrMsgLog NVARCHAR(4000)	    
	SELECT 
	    @sSPName = OBJECT_NAME(@@PROCID)
			
	SET @sLogData = 'pRowId=' + cast(isnull(@pRowId,0) as varchar)  
					+',pAgentCodeIn='+ cast(isnull(@pAgentCodeIn,'') as varchar)
					+',pCardNo='+ cast(isnull(@pCardNo,'') as varchar)
					+',pCardType='+cast(isnull(@pCardType,'') as varchar)
					+',pStatus='+cast(isnull(@pStatus,'') as varchar)
	
	if isnull(@pCardNo,'')<>'' 
	begin
		if isnull((Select count(*) from mAgentCard where wCardNo =@pCardNo), 0)>0		
			set @sLogData =@sLogData +', Card Found'		
		else
			set @sLogData =@sLogData +', Card Not Found'
	end
	-- Write Log
	EXEC spa.WriteErrorLog -1, -1, @sSPName, @sLogData, @sRtnCode OUTPUT, @sErrMsgLog OUTPUT
	-------------------------------------------------------------------------------------------------------------------------
	*/
END
GO
