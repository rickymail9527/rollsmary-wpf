SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDContactTranList] (
    /*
	   exec [spq].[GetRptMDContactTranList] 0,'201806',null,'',0
    */
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
    @pLineGrp NVARCHAR(10),
    @pRole    VARCHAR(30), -- 身份
    @pTeamRID BIGINT	  --組別
)
AS
--DECLARE
--@pUsrRid  BIGINT = 0,
--    @pYearMth VARCHAR(6) = '201811',
--    @pLineGrp NVARCHAR(10) = '',
--    @pRole    VARCHAR(30) ='', -- 身份
--    @pTeamRID BIGINT = 0	  --組別
BEGIN
    SET NOCOUNT ON;

    --返回的table
    DECLARE  @sRtnTable AS TABLE (
      		RowID bigint,
			wRefNo nvarchar(14),
			wAgentCode_Display nvarchar(30),
		    wAgentCode_Old nvarchar(20),
			wAgentCName nvarchar(50),
			wAgentType varchar(10),
			wAccountTypeName NVARCHAR(50),
			wIsStarlevel char(1),
			wContactTypeName nvarchar(30),
			wCategoryTypeName nvarchar(MAX),
			wSubCategoryTypeName nvarchar(MAX),
			wDateFrom datetime2,
			wDateTo datetime2,
			wLocation nvarchar(30),
			wContactStatus varchar(20),
			wUpdDt datetime2,
			wUpdByCname nvarchar(30),
			wFollowTeamName nvarchar(30),
			wFollowUsrName nvarchar(30),
			wSource varchar(30),
			wRemark NVARCHAR(400)
    )
    --SELECT *  FROM @sRtnTable;
    --RETURN;

 
	DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)	= 'Y',
	   @sTeamList			  VARCHAR(1000),
	   @sCnt				  INT,
	   @sDefaultMainCompNo	  INT		= 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14)	= '9500000001';

    SET @sTeamList = IIF(ISNULL(@pTeamRID, 0) = 0, '', CAST(@pTeamRID AS VARCHAR(1000)));

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = wCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM [dbo].[fnGetMD_MthPeriod](@pYearMth);

  --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   [wTeamRID]		 BIGINT,
	   [wGroupID]		 NVARCHAR(100),
	   [wUsrRiD]		 BIGINT,
	   [wRole]		 VARCHAR(30),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wIsFollow]		 VARCHAR(1)
    );

    -- 跟進戶口
    ;
    CREATE TABLE #sTmpAgentList (
	   wRowNum   int,
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

	--CREATE TABLE #sTmpGrpLevelList (
	--   wAgentCodeIn    VARCHAR(14),
	--   wLvlAgentCodeIn VARCHAR(14),
	--   wUsrRiD	    BIGINT,
	--   wRole		    VARCHAR(30),
 --   );

	--當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

	INSERT INTO #sSettlePeriod (	wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
    SELECT
	   sp.wYear,
	   sp.wMonth,
	   sp.wStartDate,
	   sp.wEndDate,
	   sp.wStartDateTime,
	   sp.wEndDateTime
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND sp.wYear + sp.wMonth = @sCurYearMth;

		
 
 
 INSERT INTO #sTmpAgentFollow (	  wTeamRID,
							  wGroupID,
							  wUsrRiD,
							  wRole,
							  wLvlAgentCodeIn,
							  wAgentCodeIn,
							  wIsFollow
						   )
    SELECT
	   wTeamRID,
	   wGroupID,
	   wUsrRiD,
	   wRole,
	   wLvlAgentCodeIn,
	   wAgentCodeIn,
	   wIsFollow
    FROM dbo.fnGetMD_AgentFollow(@pUsrRid, @sCurYearMth, isnull(@pLineGrp,''), @pRole, @sIsCurrent, @sTeamList);



    INSERT INTO #sTmpAgentList (	
							wRowNum,
							wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
  
	SELECT ROW_NUMBER() over(partition by wAgentCOdeIn order by wUsrRiD) as RN,  wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

	

    ----獲取戶口的所有下線
    --INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
				--			   wLvlAgentCodeIn,
				--			   wUsrRiD,
				--			   wRole
				--		    )
    --SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

	SELECT ect.RowID,
	       ect.wRefNo,
	       ectp.wAgentCodeIn,
	       ect.wCategoryCd,
	       ect.wSubCategoryCd,
	       ect.wContactTypeName,
	       ect.wDateFrom,
	       ect.wDateTo,
	       ect.wLocation,
	       ect.wContactStatus,
	       ect.wUpdDt,
	       ect.wUpdBy,
	       stal.wTeamRID,
	       stal.wUsrRiD AS wFollowUsrRiD,
	       ect.wRemark
	INTO #sTmpContactTran
	FROM CRM.dbo.eContactTran AS ect
	    INNER JOIN CRM.dbo.eContactTranParticipant AS ectp
	        ON ectp.wContactTranRid = ect.RowID
	    INNER JOIN #sTmpAgentList AS stal
	        ON stal.wAgentCodeIn = ectp.wAgentCodeIn
	           AND stal.wRowNum = 1
	WHERE ect.wStatus = 'A';
	
	 ;WITH cteLookUpCategory AS
	(
		SELECT Distinct a.RowID, mlu.wTitle
		FROM #sTmpContactTran a
		CROSS APPLY [dbo].[fnSplit] (a.wCategoryCd, ',') b
		INNER JOIN CRM.dbo.mLookUp mlu 
		ON mlu.wCode = b.item
		WHERE mlu.wType = 'CONTACT_CATEGORY' and wlangcd ='zh-tw'
	),
	cteCategoryLst AS
	(
		SELECT 
		RowID,
		STUFF((
			SELECT ', ' + wTitle
			FROM cteLookUpCategory 
			WHERE (RowID = Results.RowID) 
			FOR XML PATH(''),TYPE).value('(./text())[1]','NVARCHAR(MAX)')
			,1,2,'') AS wCategoryRemark
		FROM cteLookUpCategory Results
		GROUP BY RowID
	),
	cteLookUpSubCategory AS
	(
		SELECT Distinct a.RowID, mlu.wTitle
		FROM #sTmpContactTran a
		CROSS APPLY [dbo].[fnSplit] (a.wSubCategoryCd, ',') b
		INNER JOIN CRM.dbo.mLookUp mlu 
		ON mlu.wCode = b.item
		WHERE mlu.wType = 'CONTACT_SUB_CATEGORY' and wlangcd ='zh-tw'
	),
	cteSubCategoryLst AS
	(
		SELECT 
		RowID,
		STUFF((
			SELECT ', ' + wTitle
			FROM cteLookUpSubCategory 
			WHERE (RowID = Results.RowID) 
			FOR XML PATH(''),TYPE).value('(./text())[1]','NVARCHAR(MAX)')
			,1,2,'') AS wCategoryRemark
		FROM cteLookUpSubCategory Results
		GROUP BY RowID
	)
	SELECT ct.RowID, ct.wRefNo, ma.wAgentCode_Display,ma.wAgentCode_Old, ma.wCName AS wAgentCName, 
		--ma.wType AS wAgentType, 
		(SELECT mlu2.wTitle FROM dbo.fnGetAgentIdentity(ct.wAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY') AS wAgentType, 
		CASE WHEN ex.wMarketLevelType = 'STAR' THEN 'Y' ELSE 'N' END AS wIsStarLevel, 
		ct.wContactTypeName, cl.wCategoryRemark AS wCategoryTypeName,csl.wCategoryRemark AS wSubCategoryTypeName,
		ct.wDateFrom, ct.wDateTo, ct.wLocation, ct.wContactStatus, ct.wUpdDt, u.wCName AS wUpdByCName,
		ta.wName AS wFollowTeamName, fu.wCName AS wFollowUsrName, 'Rollmary' AS wSource, ct.wRemark,
		 CASE WHEN p2.wTitle IS NULL THEN ''
		    WHEN  charindex('-',p2.wTitle) = 0 AND p2.wTitle IS NOT NULL THEN p2.wTitle ELSE CONCAT((IIF(LEFT(ma.wAccountType,1)='A',N'尊盈卡', 
			(IIF(LEFT(ma.wAccountType,1)='G',N'尊悅卡',(IIF(LEFT(ma.wAccountType,1)='N',N'尊華會卡',(IIF(LEFT(ma.wAccountType,1)='S',N'尊皇卡','')))))))),'_',right(p2.wTitle, len(p2.wTitle)-charindex('-',p2.wTitle))) end as wAccountTypeName
	FROM #sSettlePeriod sp
	LEFT JOIN #sTmpContactTran ct WITH (NOLOCK) 
	ON ct.wDateFrom BETWEEN sp.wStartDateTime AND sp.wEndDateTime OR ct.wDateTo BETWEEN sp.wStartDateTime AND sp.wEndDateTime 
	INNER JOIN cteCategoryLst cl
	ON ct.RowId = cl.RowId
	LEFT JOIN cteSubCategoryLst csl
	ON ct.RowID = csl.RowID
	INNER JOIN mAgent ma
	ON ma.wAgentCodeIn = ct.wAgentCodeIn
	INNER JOIN mAgentExt ex
	ON ex.wAgentCodeIn = ct.wAgentCodeIn
	INNER JOIN mUsr u
	ON u.RowId = ct.wUpdBy
	INNER JOIN mTeam ta
	ON ta.RowID = ct.wTeamRID 
	INNER JOIN mUsr fu
	ON fu.RowID = ct.wFollowUsrRiD
	LEFT JOIN mlookup p2 
	ON ma.wAccountType = p2.wCode AND p2.wType = 'AGENT_ACCT_TYPE' AND p2.wActive = 'Y'


	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpContactTran') IS NOT NULL
	   DROP TABLE #sTmpContactTran;
    
END;






GO
