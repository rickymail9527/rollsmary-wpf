SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	戶口留擡時間報表
*/
CREATE PROCEDURE [spq].[GetRptCustStayInfo]
(
/*
	版面:  戶口留擡時間報表
	備註:   Exec [spq].[GetRptCustStayInfo] 10,'v','','2011-10-28 15:51:01','2017-10-28 15:51:01'
*/

	@pCompNo	INT,
	@pLineGrp nvarchar(10) = null,
	@pAgentCodeIn varchar(14) = null,
	@pFromDate	DATETIME = NULL,
	@pToDate	DATETIME = NULL	
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

 	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	---------------------------------
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wRolling from dbo.eRollTranDtl WITH (nolock)
	), cteAllCustWinLossTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCustName, wCapitalRemark, wLeaveRemark, wCustRemark, 
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wTableCodeIn, wRealStartTime, wRealEndTime, wStatus, wRemark, wUpdBy, 
		wUpdDt, wCapitalAmt, wCustomerRid, wRollingAmt, wBatchNo, wCurrCode, wFxRate, wOperateType, wPlayType, wRouteUsrID, 
		wRouteSessionID, wAgentType, wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS, 
		wSeatType, wOccupiedTable, wGunterLogin, wGunterPassword, wSMSRemark, wShowSMSRemark 
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCustName, wCapitalRemark, wLeaveRemark, wCustRemark, 
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wTableCodeIn, wRealStartTime, wRealEndTime, wStatus, wRemark, wUpdBy, 
		wUpdDt, wCapitalAmt, wCustomerRid, wRollingAmt, wBatchNo, wCurrCode, wFxRate, wOperateType, wPlayType, wRouteUsrID, 
		wRouteSessionID, wAgentType, wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS, 
		wSeatType, wOccupiedTable, wGunterLogin, wGunterPassword, wSMSRemark, wShowSMSRemark  
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	)
	SELECT a.wAgentCode, a.wAgentCode_Display, ISNULL(c.wCName, '') as wCompName, ISNULL(t.wTableCName, '') as wTableCName, tbl1.wNumOfPeople, wlt.*, tbl1.wTotRoll 
	FROM (	SELECT * FROM cteAllCustWinLossTran 
			WHERE wRealEndTime IS NOT NULL
			AND wRealEndTime >= @pFromDate
			AND @pToDate >= wRealStartTime
			AND (wCompNo = @pCompNo OR @pCompNo= 0)																																				
			AND wStatus = 'C') wlt
	INNER JOIN 
	(	SELECT rt.wAgentCodeIn, wlt2.wNumOfPeople, rt.wTranNo, SUM(rd.wRolling) AS wTotRoll 
		FROM cteAllRollTran rt WITH (NOLOCK)
		INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK)
		ON rt.wTranNo = rd.wTranNo 
		INNER JOIN (	SELECT wlt3.wRollTranNo, COUNT(*) as wNumOfPeople--, t.wTableCName
						FROM cteAllCustWinLossTran wlt3 						
						WHERE wlt3.wRealEndTime IS NOT NULL
							AND wlt3.wRealEndTime >= @pFromDate
							AND @pToDate >= wlt3.wRealStartTime
							AND (wlt3.wCompNo = @pCompNo OR @pCompNo= 0)
							AND wlt3.wStatus = 'C'
						GROUP BY wlt3.wRollTranNo
						) wlt2 
		ON wlt2.wRollTranNo = rt.wTranNo   
		AND rt.wAgentCodeIn= (CASE WHEN @pAgentCodeIn = '' THEN rt.wAgentCodeIn ELSE @pAgentCodeIn END)
		WHERE ISNULL(rt.wShowType,'') in ('','BX', 'E')
		GROUP BY rt.wTranNo, rt.wAgentCodeIn, wlt2.wNumOfPeople
	) tbl1 
	ON tbl1.wTranNo = wlt.wRollTranNo	
	LEFT JOIN mTable t
	ON t.wTableCodeIn = wlt.wTableCodeIn
	LEFT JOIN mCompany c 
	ON c.wCompNo = wlt.wCompNo
	INNER JOIN mAgent a 
	ON a.wAgentCodeIn = tbl1.wAgentCodeIn
	WHERE 
	((@pLineGrp = '' AND tbl1.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn)))
		OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp  --20170504  R#30577 加上wLineGrp處理
	) 
	ORDER BY wlt.wRealStartTime

END


GO
