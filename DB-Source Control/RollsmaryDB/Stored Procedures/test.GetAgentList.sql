SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [test].[GetAgentList]
	/*
		exec [test].[GetAgentList] '1000010180', 0, 1, '', '', N'黃曉浚', '', '', 0, 'AGENT', 'A', null, null, null, null, 0, null, 1, 20
		exec [spq].[GetAgentList] '1000010180', 0, 1, '', '', N'黃曉浚', '', '', 0, 'AGENT', 'A', null, null, null, null, 0, null, 1, 20
		exec [test].[GetAgentList] '1000010180', 0, 0, '', '', '', '', '', 0, 'AGENT', 'A', null, null, null, null, 0, null, 1, 20
		exec [test].[GetAgentList] '4000030000', 0, 0, '', '', '', '', '', 0, 'AGENT', 'A', null, null, null, null, 0, null, 1, 20
		
	*/
	@pAgentCodeIn	AS varchar(14) = NULL,
	@pShowLevel		AS varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pStype			AS varchar(2),	-- 0 - From MainPage, 1 - From Entry
	@pAgentCode		AS nvarchar(20),
    @pTel			AS nvarchar(150),
	@pCName			AS nvarchar(30),
	@pNickName		AS nvarchar(40),
	@pLineGrp       AS nvarchar(10),
	@pType			AS varchar(50),	-- 0 =Header	 1=Detail

    @pAgentType			AS nvarchar(10),
	@pStatus			AS nvarchar(2),
	@pBeginCreateDate   AS datetime,
	@pEndCreateDate		AS datetime,
	@pBeginBirthDate    AS datetime,
	@pEndBirthDate		AS datetime,
	@pCompNo			AS int,

	@pSort			AS varchar(20),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
AS
	SET NOCOUNT ON;

    DECLARE @sYearMth			AS varchar(6),
			@sDefaultMainCompNo AS int,
			@sType				AS varchar(10);

	SET @pAgentType = ISNULL(@pAgentType,'');
	SET @pStatus = ISNULL(@pStatus,'');

	SET @pAgentCode = ISNULL(@pAgentCode,'');
	SET @pTel = ISNULL(@pTel,'');
	SET @pCName = ISNULL(@pCName,'');
    SET @pNickName = ISNULL(@pNickName,'');    

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(NULL, '');

	--SET @pMsg = 'OK';
	-- Get AgentLevel List
	SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo)

	-- SHR_MODE ----------------------------------------------------------------
 	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn	varchar(14) --PRIMARY KEY
    )

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N';
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or @pShowLevel='1' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList
			SELECT wAgentCodeIn
			FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y')
			WHERE (@pType='1' OR wAgentCodeIn = wLvlAgentCodeIn) 
        	GROUP BY wAgentCodeIn
	END	BEGIN
		IF (@pAgentCodeIn != '') BEGIN
			SET @sType = (SELECT wType FROM mAgent WHERE wAgentCodeIn=@pAgentCodeIn);
			SET @sSHRInterfaceOn = 'Y';
			IF @sType = 'AGENT' BEGIN
				INSERT INTO #sTmpLevelList
					SELECT wAgentCodeIn
					FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','', @pAgentCodeIn, @pShowLevel,'N')
                    GROUP BY wAgentCodeIn
			END
			ELSE BEGIN
				INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn
			END
		END
	END
	select * from #sTmpLevelList where wAgentCodeIn='4000030000'

	IF @pAgentType = 'AUTH' AND @pAgentCodeIn != ''
	BEGIN
		INSERT INTO #sTmpLevelList
		Select wAgentCodeIn
		FROM mAgent
		WHERE wUpLvlAgentCodeIn = @pAgentCodeIn AND wType = 'AUTH'
        GROUP BY wAgentCodeIn
	END
    ----------------------------------------------------------------------------
	----------------------------------------------------------------------------
	;WITH tSearchAgentLevel AS (
    	SELECT wAgentCodeIn, wAgentLevel, wShareLevel FROM mAgentLevel (NOLOCK) WHERE wIsShareGrp='Y' AND wExpireYearMth='' GROUP BY wAgentCodeIn, wAgentLevel, wShareLevel
    ), tAgent AS (
		SELECT 
			a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode_Old, a.wAgentCode_Display,
			a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wTel, 
			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wAccountType, a.wCreateDate, a.wStatus, a.wType, a.wUpdBy, a.wUpdDt, 
            a.wIsShareGrp, a.wShareLevel, a.wShareGrp, a.wAuthBy,
            wSearchAgentLevel = CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END
		FROM mAgent AS a 
			LEFT JOIN #sTmpLevelList AS fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			LEFT OUTER JOIN
				tSearchAgentLevel v ON v.wAgentCodeIn=a.wAgentCodeIn AND v.wShareLevel=a.wShareLevel
			--LEFT JOIN mAgent auth ON a.wAgentCodeIn = auth.wUpLvlAgentCodeIn 
			--AND auth.wType = 'AUTH' AND auth.wAuthIdentity = 'AUTH'
		WHERE
			(@sSHRInterfaceOn='N' OR fil.wAgentCodeIn IS NOT NULL) And
			(@pLineGrp ='' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp) And
			(@pStype='1' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' or a.wTel like '%' + @pTel + '%' or  a.wCName like '%'  + @pCName +'%') or a.wNickName like '%' + @pNickName +'%') AND 
			(@pStype='0' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' and a.wTel like '%' + @pTel + '%' and (a.wCName like '%'  + @pCName +'%' 
			--or auth.wCName like '%'  + @pCName +'%'
			)) and a.wNickName like '%' + @pNickName +'%') AND
			(@pShowLevel = 0 OR (CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END) = @pShowLevel) AND
			(@pAgentType = '' OR a.wType = @pAgentType) AND 
			(@pStatus = '' OR a.wStatus = @pStatus  ) AND (a.wStatus <> 'H') AND
			(@pCompNo IS NULL OR @pCompNo=0 OR a.wCompNo = @pCompNo ) AND
            NOT (a.wAuthIdentity = 'ASSISTANT' AND a.wStatus = 'T') AND
			((@pBeginCreateDate IS NULL OR a.wCreateDate >= @pBeginCreateDate) AND (@pEndCreateDate IS NULL OR a.wCreateDate <= @pEndCreateDate )) AND
			((@pBeginBirthDate IS NULL OR a.wBirthDate >= @pBeginBirthDate ) AND (@pEndBirthDate IS NULL OR a.wBirthDate <= @pEndBirthDate))
	), tResult AS (
    	SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY a.wAgentCode)
			END AS wRowNum,
--			a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, wAgentCode_Old, a.wAgentCode_Src, ('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') AS wAgentCode_SrcStr,
--			a.wAgentCode AS wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, 
--			a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, 
--			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, 
--			a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, 
--			a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative,
--			a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
--			a.wCity, a.wAuthIdentity, a.wShareGrp,

			a.RowID, a.wCompNo, a.wCageCodeIn, wAgentCode_Old, a.wAgentCode_Display,
			a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wTel, 
			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wAccountType, a.wCreateDate, a.wStatus, a.wType, a.wUpdBy, a.wUpdDt, 
            a.wIsShareGrp, a.wShareLevel, a.wShareGrp,
			-- if v.wAgentLevel, may be it is Level 1
			a.wSearchAgentLevel,
			ca.wCName AS wCageCName,
			co.wCName AS wCompCName,
			u.wCName AS wUpdByCName,
			ca.wEName AS wCageEName,
			co.wEName AS wCompEName,
			uu.wCName AS wAuthByCName,
			uu.wUsrId AS wAuthByUsrId
        FROM
        	tAgent a
		LEFT OUTER JOIN	mCage AS ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn
		LEFT OUTER JOIN	mCompany  AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo
		LEFT OUTER JOIN	mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID
		LEFT OUTER JOIN	mUsr AS uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID
    ), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;

	select 'tste', * from mAgent auth where auth.wUpLvlAgentCodeIn='4000030000' AND auth.wType = 'AUTH' AND auth.wAuthIdentity = 'AUTH'

	;WITH tSearchAgentLevel AS (
    	SELECT wAgentCodeIn, wAgentLevel, wShareLevel FROM mAgentLevel (NOLOCK) WHERE wIsShareGrp='Y' AND wExpireYearMth='' GROUP BY wAgentCodeIn, wAgentLevel, wShareLevel
    ), tAgent AS (
		SELECT 
			a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode_Old, a.wAgentCode_Display,
			a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wTel, 
			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wAccountType, a.wCreateDate, a.wStatus, a.wType, a.wUpdBy, a.wUpdDt, 
            a.wIsShareGrp, a.wShareLevel, a.wShareGrp, a.wAuthBy,
            wSearchAgentLevel = CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END
		FROM mAgent AS a 
			LEFT JOIN #sTmpLevelList AS fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			LEFT OUTER JOIN
				tSearchAgentLevel v ON v.wAgentCodeIn=a.wAgentCodeIn AND v.wShareLevel=a.wShareLevel
			--LEFT JOIN mAgent auth ON a.wAgentCodeIn = auth.wUpLvlAgentCodeIn 
			--AND auth.wType = 'AUTH' AND auth.wAuthIdentity = 'AUTH'
		WHERE
			(@sSHRInterfaceOn='N' OR fil.wAgentCodeIn IS NOT NULL) And
			(@pLineGrp ='' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp) And
			(@pStype='1' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' or a.wTel like '%' + @pTel + '%' or  a.wCName like '%'  + @pCName +'%') or a.wNickName like '%' + @pNickName +'%') AND 
			(@pStype='0' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' and a.wTel like '%' + @pTel + '%' and (a.wCName like '%'  + @pCName +'%' 
			--or auth.wCName like '%'  + @pCName +'%'
			or ( exists (Select * from mAgent auth where auth.wUpLvlAgentCodeIn =a.wAgentCodeIn and auth.wType='AUTH' and auth.wAuthIdentity ='AUTH' and auth.wCName like '%' + @pCName +'%'))
			)) and a.wNickName like '%' + @pNickName +'%') AND
			(@pShowLevel = 0 OR (CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END) = @pShowLevel) AND
			(@pAgentType = '' OR a.wType = @pAgentType) AND 
			(@pStatus = '' OR a.wStatus = @pStatus  ) AND (a.wStatus <> 'H') AND
			(@pCompNo IS NULL OR @pCompNo=0 OR a.wCompNo = @pCompNo ) AND
            NOT (a.wAuthIdentity = 'ASSISTANT' AND a.wStatus = 'T') AND
			((@pBeginCreateDate IS NULL OR a.wCreateDate >= @pBeginCreateDate) AND (@pEndCreateDate IS NULL OR a.wCreateDate <= @pEndCreateDate )) AND
			((@pBeginBirthDate IS NULL OR a.wBirthDate >= @pBeginBirthDate ) AND (@pEndBirthDate IS NULL OR a.wBirthDate <= @pEndBirthDate))			
	), tResult AS (
    	SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY a.wAgentCode)
			END AS wRowNum,
--			a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, wAgentCode_Old, a.wAgentCode_Src, ('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') AS wAgentCode_SrcStr,
--			a.wAgentCode AS wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, 
--			a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, 
--			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, 
--			a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, 
--			a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative,
--			a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
--			a.wCity, a.wAuthIdentity, a.wShareGrp,

			a.RowID, a.wCompNo, a.wCageCodeIn, wAgentCode_Old, a.wAgentCode_Display,
			a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wTel, 
			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wAccountType, a.wCreateDate, a.wStatus, a.wType, a.wUpdBy, a.wUpdDt, 
            a.wIsShareGrp, a.wShareLevel, a.wShareGrp,
			-- if v.wAgentLevel, may be it is Level 1
			a.wSearchAgentLevel,
			ca.wCName AS wCageCName,
			co.wCName AS wCompCName,
			u.wCName AS wUpdByCName,
			ca.wEName AS wCageEName,
			co.wEName AS wCompEName,
			uu.wCName AS wAuthByCName,
			uu.wUsrId AS wAuthByUsrId
        FROM
        	tAgent a
		LEFT OUTER JOIN	mCage AS ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn
		LEFT OUTER JOIN	mCompany  AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo
		LEFT OUTER JOIN	mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID
		LEFT OUTER JOIN	mUsr AS uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID
    ), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
	--SELECT count(*) FROM tResult
	--select * from tAgent where wAgentCodeIn='4000030000'
	--SELECT * FROM tResult where wAgentCodeIn='4000030000'
	--SELECT wAgentCodeIn, count(*) FROM tResult group by wAgentCodeIn having count(*)>1

	IF object_id('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
RETURN 0
GO
