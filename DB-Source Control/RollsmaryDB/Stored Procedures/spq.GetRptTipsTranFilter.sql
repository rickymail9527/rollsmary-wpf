SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptTipsTranFilter] (
	@pYearMth VARCHAR(6)= null,
	@pRefNo VARCHAR(30) = null,
	@pRegion varchar(10)= null,
	@pTipsTranUsrID BIGINT= 0,
	@pTipsTranAgentID BIGINT= 0,
	@pStatus VARCHAR(1) = NULL -- if null = all

	--SELECT * FROM musr
	/*
		select * from [eTipsTran]
		EXEC [spq].[GetRptTipsTranFilter] '201806' 
		EXEC [spq].[GetRptTipsTranFilter] '201806' ,'#1234567','HKG'
		EXEC [spq].[GetRptTipsTranFilter] '201806' ,'#1234567','MFM',null
		EXEC [spq].[GetRptTipsTranFilter] '201806' ,'#1234567','MFM',null,'1000000002'
		EXEC [spq].[GetRptTipsTranFilter] '201806' ,'xxx','HKG','1000000262','1000000001',null
	*/


)
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @pYear AS VARCHAR(4) = '',
			@pMonth AS VARCHAR(4) = '';

	IF(@pYearMth IS NOT NULL)
	BEGIN
		SET @pYear = SUBSTRING(@pYearMth,1,4);
		SET @pMonth = SUBSTRING(@pYearMth,5,2);
	END;
    --SELECT @pYear,@pMonth;

	WITH cteTipsTranDtl(wTipsTranRowID,wAgentCodeLst,wUsrLst,AgentCodeLstCName,UsrLstCName) AS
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
			,AgentCodeLstCName = STUFF(
						 (SELECT ',' + ma.wCName 
						  FROM eTipsTranDtl t1 INNER JOIN dbo.mAgent mA ON t1.wAgentCodeIn = ma.wAgentCodeIn
						  WHERE t1.wTipsTranRowID = t2.wTipsTranRowID
						  FOR XML PATH (''))
						 , 1, 1, '')
			,UsrLstCName = STUFF(
						 (SELECT ',' +u.wCName
						  FROM eTipsTranDtl t1 INNER JOIN dbo.mUsr u ON t1.wUsrRID = u.RowID
						  WHERE t1.wTipsTranRowID = t2.wTipsTranRowID
						  FOR XML PATH (''))
						 , 1, 1, '')
			FROM eTipsTranDtl t2 
			GROUP by wTipsTranRowID 
	),
	cteTeam AS
    (
		 SELECT 
			--   tt.RowID,
			  distinct tt.wUpdBy,
               tm.wTeamRID AS wTeamRid, 
			   t.wName AS wTeamName
        FROM 
		[eTipsTran] AS tt
        INNER JOIN dbo.eTeamMembers AS tm ON tt.wUpdBy = tm.wUsrRID AND tm.wStatus = 'A' AND tm.wYearMth = ''
        INNER JOIN mTeam t ON tm.wTeamRID = t.RowID AND t.wStatus = 'A' AND t.wYearMth = ''
	),
	cteTeamCombine AS
    (
		SELECT t2.wUpdBy,  
		wTeamRid = STUFF(
				 (SELECT ',' + CONVERT(VARCHAR,t1.wTeamRid)
				  FROM cteTeam t1
				  WHERE t1.wUpdBy = t2.wUpdBy
				  FOR XML PATH (''))
				 , 1, 1, ''),
		wTeamName = STUFF(
				 (SELECT ',' + CONVERT(NVARCHAR,t1.wTeamName)
				  FROM cteTeam t1
				  WHERE t1.wUpdBy = t2.wUpdBy
				  FOR XML PATH (''))
				 , 1, 1, '') 
		FROM cteTeam t2
		GROUP by t2.wUpdBy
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
	  ,mlu_currcode.wCode AS wPaymentMethod
      ,tt.[wRemark_Org]
      ,tt.[wRefNo]
      ,tt.[wCurrCode]
      ,tt.[wAmount]
      ,tt.[wRemark]
      ,tt.[wTranDateTime]
      ,tt.[wTranBy]
      ,tt.[wUpdBy]
      ,tt.[wUpdDt]
      ,tt.[wStatus] AS wStatus--O = Open, C = Closed, D = Cancel/Delete

	   ,u1.RowID AS wCrtByRowID
	  ,u1.wCName AS wCrtByCName
	  ,u1.wName AS wCrtByName
	  ,u1.wUsrId AS wCrtByUsrID

	  ,u2.RowID AS wUpdByRowID
	  ,u2.wCName AS wUpdByCName
	  ,u2.wName AS wUpdByName
	  ,u2.wUsrId AS wUpdByUsrID
	  ,tm.wTeamName AS wUpdByTeam

	  ,u3.RowID AS wTranByRowID
	  ,u3.wCName AS wTranByCName
	  ,u3.wName AS wTranByName
	  ,u3.wUsrId AS wTranByUsrID

	  ,mlu.wTitle AS wRegionTitle
	  ,ttd.wUsrLst AS wUserLst
	  ,ttd.UsrLstCName AS wUsrLstCName
	  ,ttd.wAgentCodeLst AS wAgentLst
	  ,ttd.AgentCodeLstCName AS wAgentCodeLstCName
  FROM [dbo].[eTipsTran] tt 
  LEFT JOIN cteTipsTranDtl ttd ON tt.RowID = ttd.wTipsTranRowID 
  LEFT JOIN CRM.dbo.mLookUp mlu ON tt.[wRegion] = mlu.wCode AND mlu.wType = 'REGION' AND mlu.wLangCd = 'zh-tw'
  LEFT JOIN dbo.mLookUp mlu_currcode on tt.wPayMethod = mlu_currcode.wCode AND mlu_currcode.wType = 'VIP_PAYMETHOD'
  LEFT JOIN dbo.mUsr u1 ON tt.[wCrtBy] = u1.RowID
  LEFT JOIN dbo.mUsr u2 ON tt.[wUpdBy] = u2.RowID
  LEFT JOIN dbo.mUsr u3 ON tt.[wTranBy] = u3.RowID
  LEFT JOIN cteTeamCombine AS tm ON tm.wUpdBy = tt.wUpdBy
  --LEFT JOIN dbo.eTeamMembers tm ON tt.wUpdBy = tm.wUsrRID AND tm.wStatus = 'A' AND tm.wYearMth = ''
  --LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID AND t.wStatus = 'A' AND t.wYearMth = ''
 -- LEFT JOIN dbo.mDepartment d ON t.wDeptRID = d.RowID AND d.wCode = 'HOUSEKEEPER'
  WHERE 
	 (@pYearMth IS NULL OR (FORMAT(tt.[wDate],'yyyy') = @pYear AND  FORMAT(tt.[wDate],'MM') = @pMonth))AND 
	(@pRefNo IS NULL OR tt.wRefNo LIKE '%' +  @pRefNo + '%' )
	AND (@pRegion IS NULL OR tt.wRegion = @pRegion )
	--AND (tt.wTranBy = @pTipsTranUsrID OR tt.wCrtBy = @pTipsTranUsrID OR (ttd.wUsrLst LIKE '%' + CONVERT(VARCHAR,@pTipsTranUsrID) + '%')  ) --staffList,depositorUsrId or managerUsrId 都為之相關
	AND (@pTipsTranUsrID = 0  OR (ttd.wUsrLst LIKE '%' + CONVERT(VARCHAR,@pTipsTranUsrID) + '%'))
	AND (@pTipsTranAgentID = 0 OR (ttd.wAgentCodeLst LIKE '%' + CONVERT(VARCHAR,@pTipsTranAgentID) + '%'))
	AND (@pStatus IS NULL OR (tt.wStatus = @pStatus))
	ORDER BY tt.[wCurDateTime] DESC
	
	
END
GO
