SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[GetTipsTranFilter] (
	@pTipsTranUsrID BIGINT,
	@pTranStartDateTime datetime2(7),
	@pTranEndDateTime datetime2(7),
	@pStatus char(1) = '' --if empty or null, ALL status

	/*
		select * from [eTipsTran]
		EXEC [apiGet].[GetTipsTranFilter] 1000000299,'2015-05-01','2019-05-31',''

		EXEC [apiGet].[GetTipsTranFilter] 1000000234,'2018-06-01','2018-06-30'
		EXEC [apiGet].[GetTipsTranFilter] 1000000299,'2018-06-01','2018-06-30'
	*/
)

AS
BEGIN
	SET NOCOUNT ON;

	WITH cteTipsTranDtl(wTipsTranRowID,wAgentCodeLst,wUsrLst) AS
    (
			SELECT 
			t2.wTipsTranRowID,  
			AgentCodeLst = STUFF(
						 (SELECT ',' + t1.wAgentCodeIn 
						  FROM eTipsTranDtl t1
						  WHERE t1.wTipsTranRowID = t2.wTipsTranRowID
						  FOR XML PATH (''))
						 , 1, 1, '')
			,UsrLst = STUFF(
						 (SELECT ',' + CONVERT(VARCHAR,t1.wUsrRID)
						  FROM eTipsTranDtl t1
						  WHERE t1.wTipsTranRowID = t2.wTipsTranRowID
						  FOR XML PATH (''))
						 , 1, 1, '')
			FROM eTipsTranDtl t2 
			GROUP by wTipsTranRowID 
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
	  ,mlu_currcode.wTitle AS wPaymentMethod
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
	  ,ttd.wUsrLst AS wUserLst
	  ,ttd.wAgentCodeLst AS wAgentLst

  FROM [dbo].[eTipsTran] tt 
  LEFT JOIN cteTipsTranDtl ttd ON tt.RowID = ttd.wTipsTranRowID 
  LEFT JOIN CRM.dbo.mLookUp mlu ON tt.[wRegion] = mlu.wCode AND mlu.wType = 'REGION' AND mlu.wLangCd = 'zh-tw'
  LEFT JOIN dbo.mLookUp mlu_currcode on tt.wPayMethod = mlu_currcode.wCode AND mlu_currcode.wType = 'VIP_PAYMETHOD'
  LEFT JOIN dbo.mUsr u1 ON tt.[wCrtBy] = u1.RowID
  LEFT JOIN dbo.mUsr u2 ON tt.[wUpdBy] = u2.RowID
  LEFT JOIN dbo.mUsr u3 ON tt.[wTranBy] = u3.RowID
  WHERE 
	 (tt.[wDate] BETWEEN @pTranStartDateTime AND @pTranEndDateTime) 
	AND (tt.wTranBy = @pTipsTranUsrID OR tt.wCrtBy = @pTipsTranUsrID OR (ttd.wUsrLst LIKE '%' + CONVERT(VARCHAR,@pTipsTranUsrID) + '%')  ) --staffList,depositorUsrId or managerUsrId 都為之相關
	AND (@pStatus = '' OR tt.wStatus = @pStatus)

  ORDER BY
	CASE tt.wstatus --O = Open, C = Closed, D = Cancel/Delete
	WHEN 'O' THEN 1
	WHEN 'C' THEN 2
	WHEN 'D' THEN 3 END
    
END
GO
