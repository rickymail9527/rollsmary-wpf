SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNVIP_GetTipsTranFilter] (
	@pTipsTranUsrID BIGINT,
	@pTranStartDateTime datetime2(7),
	@pTranEndDateTime datetime2(7),
	@pStatus char(1) = '' --if empty or null, ALL status

	/*
		select * from [eTipsTran]
		EXEC [apiGet].[SUNVIP_GetTipsTranFilter] 1000000299,'2015-05-01','2019-05-31',''

		EXEC [apiGet].[SUNVIP_GetTipsTranFilter] 1000000234,'2018-06-01','2018-06-30'
		EXEC [apiGet].[SUNVIP_GetTipsTranFilter] 1000000299,'2018-06-01','2018-06-30'

		EXEC [apiGet].[SUNVIP_GetTipsTranFilter] 1000000262,'2015-05-01','2019-05-31'

	*/
)

AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteTipsTranFilter AS (
		SELECT 
			DISTINCT dtl.wTipsTranRowID 
		FROM 
			[eTipsTran] tt INNER JOIN dbo.eTipsTranDtl dtl ON tt.RowID = dtl.wTipsTranRowID
		WHERE 
			(tt.wTranBy = @pTipsTranUsrID OR tt.wCrtBy = @pTipsTranUsrID OR (dtl.wUsrRID = @pTipsTranUsrID  )) --staffList,depositorUsrId or managerUsrId 都為之相關
			AND (tt.[wDate] BETWEEN @pTranStartDateTime AND @pTranEndDateTime) 
			AND (@pStatus = '' OR tt.wStatus = @pStatus)
	)
	SELECT
	   tt.[RowID]
	  ,tt.[wRegion]
      ,tt.[wCompNo]
      ,tt.[wCageCodeIn]
      ,tt.[wDate]
      ,tt.[wShift]
      ,tt.[wCurDateTime]
      ,tt.[wCrtBy]
      ,tt.[wCurrCode_Org]
      ,tt.[wAmount_Org]
     -- ,tt.[wPayMethod] --mParam
	  ,mlu_currcode.wTitle AS wPaymentMethodName
	  ,tt.wPayMethod AS wPaymentMethod
      ,tt.[wRemark_Org]
      ,tt.[wRefNo]
      ,tt.[wCurrCode]
      ,tt.[wAmount]
      ,tt.[wRemark]
      ,tt.[wTranDateTime]
      ,tt.[wTranBy]
      ,tt.[wUpdBy]
      ,tt.[wUpdDt]
      ,(CASE tt.[wStatus] 
		WHEN 'O' THEN 'OPEN'
		WHEN 'C' THEN 'CLOSED'
		WHEN 'D' THEN 'CANCEL'
		End
		) AS wStatus--O = Open, C = Closed, D = Cancel/Delete
	  ,u1.wCName AS wCrtByCName
	  ,u1.wName AS wCrtByName
	  ,u2.wCName AS wUpdByCName
	  ,u2.wName AS wUpdByName
	  ,u3.wCName AS wTranByCName
	  ,u3.wName AS wTranByName
	  ,mlu.wTitle AS wRegionTitle
	  ,dtl.wType AS wdtl_type
	  ,dtl.wUsrRID AS wdtl_UserLst
	  ,dtl.wAgentCodeIn AS wdtl_AgentLst
	  ,u4.RowID AS wdtl_Usr_RowID
	  ,u4.wCName AS wdtl_Usr_wCName
	  ,u4.wName AS wdtl_Usr_wName
	  ,agent.wAgentCodeIn AS wdtl_Agent_wAgentCodeIn
	  ,agent.wAgentCode_Display AS wdtl_Agent_wAgentCode_Display
	  ,agent.wCName AS wdtl_Agent_wCName
	  ,agent.wNickName AS wdtl_Agent_wNickName
  FROM cteTipsTranFilter tips_filter 
  INNER JOIN [dbo].[eTipsTran] tt ON tips_filter.wTipsTranRowID = tt.RowID
  LEFT JOIN dbo.eTipsTranDtl dtl ON tt.RowID = dtl.wTipsTranRowID 
  LEFT JOIN CRM.dbo.mLookUp mlu ON tt.[wRegion] = mlu.wCode AND mlu.wType = 'REGION' AND mlu.wLangCd = 'zh-tw'
  LEFT JOIN dbo.mLookUp mlu_currcode on tt.wPayMethod = mlu_currcode.wCode AND mlu_currcode.wType = 'VIP_PAYMETHOD'
  LEFT JOIN dbo.mUsr u1 ON tt.[wCrtBy] = u1.RowID
  LEFT JOIN dbo.mUsr u2 ON tt.[wUpdBy] = u2.RowID
  LEFT JOIN dbo.mUsr u3 ON tt.[wTranBy] = u3.RowID
  LEFT JOIN dbo.mUsr u4 ON dtl.wUsrRID = u4.RowID AND dtl.wType = 'STAFF'
  LEFT JOIN dbo.mAgent agent ON dtl.wAgentCodeIn = agent.wAgentCodeIn AND dtl.wType = 'AGENT'
  ORDER BY
	CASE tt.wstatus --O = Open, C = Closed, D = Cancel/Delete
	WHEN 'O' THEN 1
	WHEN 'C' THEN 2
	WHEN 'D' THEN 3 END
    
END
GO
