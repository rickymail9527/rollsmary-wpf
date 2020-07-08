SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Description:	上次聯絡記錄
-- =============================================

CREATE PROCEDURE [spq].[GetCreditControlContact_ByAgentCodeIn]
(
	@pAgentCodeIn			VARCHAR(14)
	/*
	EXEC [spq].[GetCreditControlContact_ByAgentCodeIn] '1000010182'
	EXEC [spq].[GetCreditControlContact_ByAgentCodeIn] '1000048722'
	*/
)
	--desc : 聯絡記錄
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT ,
		AgentCodeIn		VARCHAR(14),
		ContactType		varchar(10)	,--聯絡方式
		ContactDate		DATE, --聯絡日期
		Response		nvarchar(1000), --回應
		Solution		nvarchar(1000), --方案
		Remark			nvarchar(1000), --傭註
		CannotContactDate	DATE, --開始聯絡不上
		AppointmentContactDate	DATE, --開始通知約見
		SolutionStatus	VARCHAR(15), --方案達標情況
		AppointmentCount	INT, --約見次數
		NextFollowDate  DATE, --下次跟進日期
		LastNoticeDate DATE, --上次通報日期
		RecStatus		char(1),
		IsNotice		char(1), --提示
		AppointmentStatus varchar(10), --約見狀態
		AppointmentDate DATE, --約見日期
		SolutionExpDate DATE, --方案到期日 
		ResponseStatus varchar(30), --接聽狀態
		LitigateDate	DATE, --訴訟日期
		AssetDate		DATE, --資產日期
		LitigateRemark  nvarchar(3000), --訴訟情況
		AssetRemark		nvarchar(2000), --資產情況
		LabelTitle		nvarchar(200),--標籤
		SolutionRID		BIGINT, 
		ActualSolutionExpDate  DATE, --實際到期日 
		StartDate			DATE, -- 方案日期：FROM
		EndDate				DATE, -- 方案日期：TO
		Postpone        INT, -- 方案延期天數：
		TargetRtnAmt		NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- 方案回息金額
		OverdueAmt			NUMERIC(18, 4), -- 方案定立時總借貸
		RealRtnAmt			NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- 已回息金額
		HaveSolution		CHAR(1),		-- 有冇方案
		PresidentAppointment CHAR(1),       -- 總裁約見
		ContactRecordCount INT

	)
	--*/

	;WITH cteCreditControlNotice AS 
	(
		SELECT eccn.AgentCodeIn, MAX(eccn.NoticeDate) AS LastNoticeDate
		FROM dbo.CreditControlNotice AS eccn 
		WHERE eccn.AgentCodeIn =@sAgentCodeIn
		AND eccn.RecType = 'CREDITCONTROL'
		GROUP BY eccn.AgentCodeIn
	), cteCreditControlContact AS (
		SELECT eccc.RowID ,
               eccc.AgentCodeIn ,
               eccc.ContactType ,
               eccc.ContactDate ,
               eccc.Response ,
               ISNULL(ccs.Solution, N'') AS Solution,
               eccc.Remark ,
			   eccc.CannotContactDate,
			   eccc.AppointmentContactDate,
			   ISNULL(ccs.SolutionStatus, '') AS SolutionStatus,
			   eccc.AppointmentCount,
			   eccc.IsNotice,
               eccc.NextFollowDate ,
               eccc.RecStatus ,
               eccc.AppointmentStatus ,
               eccc.AppointmentDate ,
               ccs.EndDate AS SolutionExpDate,
               eccc.ResponseStatus ,
			   eccc.SolutionRID,
			   ccs.SolutionExpDate AS ActualSolutionExpDate, -- null
			   ccs.StartDate,
			   ccs.EndDate,
			   ISNULL(ccs.Postpone, 0) AS Postpone,
			   ISNULL(ccs.TargetRtnAmt, 0 ) AS TargetRtnAmt,
			   ISNULL(ccs.TargetPenaltyRtnAmt , 0 ) AS TargetPenaltyRtnAmt,
			   ISNULL(ccs.OverdueAmt, 0 ) AS OverdueAmt,
			   ISNULL(ccs.RealRtnAmt, 0 ) AS RealRtnAmt,
			   ISNULL(ccs.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt,
			   eccc.HaveSolution,
			   eccc.PresidentAppointment
		FROM dbo.CreditControlContact AS eccc WITH (nolock)		
		LEFT JOIN dbo.CreditControlSolution ccs
			ON eccc.SolutionRID = ccs.RowID AND ccs.RecStatus = 'A'
		WHERE eccc.AgentCodeIn = @sAgentCodeIn AND  eccc.RecStatus = 'A'
	), 
	cteCreditControlContactLabelCode AS (
		SELECT cccl.ContactRID ,
               STRING_AGG(cccl.LabelCode, ',') AS LabelCode 
		FROM cteCreditControlContact eccc
			   INNER JOIN dbo.CreditControlContactLabel cccl ON eccc.RowID = cccl.ContactRID	
		GROUP BY cccl.ContactRID
	)
	,cteContactReocrdCount AS (
		SELECT 
		cccr.ContactRID,
		count (*) AS ContactRecordCount
		FROM dbo.CreditControlContactRecord cccr
		INNER JOIN cteCreditControlContact cccc
		ON cccc.RowID = cccr.ContactRID
		WHERE cccr.RecStatus = 'A'
		GROUP BY cccr.ContactRID
	)	
	, cteCreditLitigateDtl AS (
		SELECT ROW_NUMBER() OVER ( PARTITION BY ccld.CreditLitigateRID 
							   ORDER BY ccld.CrtTimestamp desc, ccld.RecDate  DESC ) AS RowNum ,
		ccl.RowID, ccld.RecDate, ccld.RecRemark , ccl.CaseRefNo, ccl.LitigateStartDate, ccl.AgentCodeIn
		FROM dbo.CreditControlLitigate AS ccl	
		LEFT JOIN dbo.CreditControlLitigateDtl AS ccld
		ON ccl.RowID = ccld.CreditLitigateRID
		AND ccld.RecStatus = 'A'	
		WHERE  ccl.AgentCodeIn = @sAgentCodeIn
		AND ccl.RecStatus = 'A'		
	)
	, cteLitigateRemark AS (
		SELECT ccld.CaseRefNo + ' (' +CAST(ccld.LitigateStartDate AS VARCHAR(10)) + ') ' + CASE WHEN ccld.RecDate IS NULL THEN '' ELSE N'更新日期:' + CAST(ccld.RecDate AS VARCHAR(10)) END + CASE WHEN ccld.RecRemark IS NULL THEN '' ELSE  N' 內容:' + ccld.RecRemark END AS LitigateRemark , 
		AgentCodeIn
		FROM cteCreditLitigateDtl ccld
		WHERE ccld.RowNum = 1
	)
	,cteStringAggLitigateRemark AS (
		SELECT STRING_AGG(clr.LitigateRemark, '\n') AS LitigateRemark,
		clr.AgentCodeIn
		FROM cteLitigateRemark clr
		GROUP BY clr.AgentCodeIn
	),
	cteLitigate AS ( --出最早果個開始訴訟日期 (個條有結束日期就吾睇) --OP38413
	SELECT TOP 1
	ccl.AgentCodeIn,
	ccl.LitigateStartDate
	FROM dbo.CreditControlLitigate AS ccl
	WHERE 
	 ccl.AgentCodeIn = @sAgentCodeIn
	 AND ccl.LitigateEndDate IS NULL
	 AND ccl.RecStatus = 'A'
	 ORDER BY ccl.LitigateStartDate
	)

	SELECT		 eccc.RowID ,
                 eccc.AgentCodeIn ,
                 eccc.ContactType ,--聯絡方式
                 eccc.ContactDate , --聯絡日期
                 eccc.Response , --回應
                 eccc.Solution , --方案
                 eccc.Remark , --傭註
				 cccn.LastNoticeDate, --上次通報日期
				 eccc.CannotContactDate, --開始聯絡不上
				 eccc.AppointmentContactDate, --開始通知約見
				 eccc.SolutionStatus, --方案達標情況
				 eccc.AppointmentCount, --約見次數
				 eccc.IsNotice, --提示
                 eccc.NextFollowDate , --下次跟進日期
                 eccc.RecStatus ,
                 eccc.AppointmentStatus , --約見狀態
                 eccc.AppointmentDate , --約見日期
                 eccc.SolutionExpDate , --方案到期日 
                 eccc.ResponseStatus , --接聽狀態
				 cl.LitigateStartDate AS LitigateDate, --訴訟日期
				 cccd2.RecStartDate AS AssetDate, --資產日期
				 ISNULL(csalr.LitigateRemark, '') AS LitigateRemark, --訴訟情況
				 ISNULL(cccd2.RecRemark, '') AS AssetRemark, --資產情況
				 ISNULL(ecccl.LabelCode, '') AS LabelTitle, --標籤
				 eccc.SolutionRID,
				 eccc.ActualSolutionExpDate,
				 eccc.StartDate,
				 eccc.EndDate,
				 eccc.Postpone,
				 eccc.TargetRtnAmt,
				 eccc.TargetPenaltyRtnAmt,
				 eccc.OverdueAmt,
				 eccc.RealRtnAmt,
				 eccc.RealPenaltyRtnAmt,
				 eccc.HaveSolution,
				 eccc.PresidentAppointment,
				 ISNULL(ccrc.ContactRecordCount, 0) AS ContactRecordCount -- added on 31/10/2019
	FROM cteCreditControlContact eccc
	Left JOIN cteContactReocrdCount ccrc ON ccrc.ContactRID = eccc.RowID 
	LEFT JOIN cteCreditControlNotice AS cccn ON cccn.AgentCodeIn = eccc.AgentCodeIn
	LEFT JOIN  dbo.CreditControlContactDtl cccd2 ON cccd2.ContactRID = eccc.RowID AND cccd2.RecType = 'ASSET'
	LEFT JOIN cteCreditControlContactLabelCode ecccl ON ecccl.ContactRID = eccc.RowID
	LEFT JOIN cteStringAggLitigateRemark csalr ON csalr.AgentCodeIn = eccc.AgentCodeIn
	LEFT JOIN cteLitigate cl ON cl.AgentCodeIn = eccc.AgentCodeIn
	
END








GO
