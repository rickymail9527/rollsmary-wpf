SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentList]
	/*
		版面:戶口-->戶口列表
		exec [spq].[GetAgentList] '1000010180',"0",1,'','','','','','0','STORE','',null,null,null,null,0,'', '',null,1,20
	*/
	@pAgentCodeIn	AS varchar(14) = NULL,
	@pShowLevel		AS varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pStype			AS varchar(2),	-- 0 - From MainPage, 1 - From Entry
	@pAgentCode		AS nvarchar(20),
    @pTel			AS nvarchar(150),
	@pCName			AS nvarchar(50),
	@pNickName		AS nvarchar(40),
	@pLineGrp       AS nvarchar(10),
	@pType			AS varchar(50),	-- 0 =Header	 1=Detail

    @pAgentType			AS varchar(50),
	@pStatus			AS nvarchar(2),
	@pBeginCreateDate   AS datetime,
	@pEndCreateDate		AS datetime,
	@pBeginBirthDate    AS datetime,
	@pEndBirthDate		AS datetime,
	@pCompNo			AS int,
	@pCageCodeIn		AS varchar(14), --mod by Ivan Tsang 2017/02/20
	@pIDNo				AS varchar(50), --mod by Alfred 2018/04/18

	@pSort			AS varchar(20),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
AS
	SET NOCOUNT ON;

	/*
	DECLARE @Result TABLE 
	(
		wRowNum BigInt,
		RowID	BigInt,
		wCompNo	INT,
		wCageCodeIn	varchar(14),
		wAgentCode_Old varchar(20),
		wAgentCode_Display varchar(20),
		wAgentCode varchar(20),
		wAgentCodeIn varchar(14),
		wCName varchar(50),
		wNickName varchar(40),
		wSex char(1),
		wTel nvarchar(150),
		wAgentLevel int,
		wUpLvlAgentCodeIn varchar(14),
		wAccountType varchar(10),
		wCreateDate datetime,
		wStatus char(1),
		wType varchar(50),
		wUpdBy bigint,
		wUpdDt datetime,
		wIsShareGrp char(1),
		wShareLevel int,
		wShareGrp nvarchar(10),
		wSearchAgentLevel int,
		wCageCName nvarchar(30),
		wCompCName nvarchar(30),
		wUpdByCName nvarchar(30),
		wCageEName nvarchar(40),
		wCompEName nvarchar(40),
		wAuthByCName nvarchar(30),
		wAuthByUsrId varchar(15),
		wAuthIdentity VARCHAR(10),
		wRecordCount INT,
		wPopAgentCodeIn VARCHAR(14)
	) 
	Select * from @Result
	--*/

    DECLARE @sYearMth			AS varchar(6),
			@sDefaultMainCompNo AS int,
			@sType				AS varchar(10),
			@sStatus			AS CHAR(1)


	SET @pAgentType = ISNULL(@pAgentType,'');
	SET @pStatus = ISNULL(@pStatus,'');

	SET @sStatus = @pStatus -- Convert to CHAR

	SET @pAgentCode = ISNULL(@pAgentCode,'');
	SET @pTel = ISNULL(@pTel,'');
	SET @pCName = ISNULL(@pCName,'');
    SET @pNickName = ISNULL(@pNickName,'');    

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pIDNo = ISNULL(@pIDNo, '');

	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(NULL, '');

	--SET @pMsg = 'OK';
	-- Get AgentLevel List
	SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo)

	-- SHR_MODE ----------------------------------------------------------------
 	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn	varchar(14) --PRIMARY KEY
    )

	--2017-06-05 加，因為#sTmpLevelList分多次插入后可能出現重複，需要group by一下
	CREATE TABLE #sTmpLevelListGroupBy ( 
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

	IF @pAgentType = 'AUTH' AND @pAgentCodeIn != ''
	BEGIN
		INSERT INTO #sTmpLevelList
		Select wAgentCodeIn
		FROM mAgent
		WHERE wUpLvlAgentCodeIn = @pAgentCodeIn AND wType = 'AUTH'
        GROUP BY wAgentCodeIn
	END

	--2017-06-05 加，因為#sTmpLevelList分多次插入后可能出現重複，需要group by一下
	INSERT INTO #sTmpLevelListGroupBy
	SELECT wAgentCodeIn
	FROM #sTmpLevelList
	GROUP BY wAgentCodeIn

    ----------------------------------------------------------------------------
	----------------------------------------------------------------------------
	;WITH tSearchAgentLevel AS (
    	SELECT wAgentCodeIn, wAgentLevel, wShareLevel FROM mAgentLevel (NOLOCK) WHERE wIsShareGrp='Y' AND wExpireYearMth='' GROUP BY wAgentCodeIn, wAgentLevel, wShareLevel
    ), tAgent AS (
		SELECT 
			a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode_Old, a.wAgentCode_Display,
			a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wTel, 
			a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wAccountType, a.wCreateDate, a.wStatus, 
			wType = CASE mae.wInternalUse WHEN 'Y' THEN 'STORE' ELSE a.wType END, 
			a.wUpdBy, a.wUpdDt, 
            a.wIsShareGrp, a.wShareLevel, a.wShareGrp, a.wAuthBy,
            wSearchAgentLevel = CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END,
			wAuthIdentity, 
			--CASE WHEN a.wType = 'AGENT' THEN a.wAgentCodeIn ELSE a.wUpLvlAgentCodeIn END AS wPopAgentCodeIn
			CASE WHEN a.wType = 'AUTH' THEN a.wUpLvlAgentCodeIn ELSE a.wAgentCodeIn END AS wPopAgentCodeIn
			, a.wLineGrp_CompCName

			--SELECT wUpLvlAgentCodeIn , * FROM dbo.mAgent WHERE wAgentCodeIn ='1000049254'
		FROM mAgent AS a 
			LEFT JOIN #sTmpLevelListGroupBy AS fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			LEFT OUTER JOIN
				tSearchAgentLevel v ON v.wAgentCodeIn=a.wAgentCodeIn AND v.wShareLevel=a.wShareLevel
			INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
			--LEFT JOIN mAgent auth ON a.wAgentCodeIn = auth.wUpLvlAgentCodeIn 
			--AND auth.wType = 'AUTH' AND auth.wAuthIdentity = 'AUTH'
			--OP#15475 戶口列表顯示問題  wNickName為NULL時 @pStype='0' 顯示不了,  而@pStype='1'可以顯示,  所以加上  ISNULL(a.wNickName,'') 
		WHERE
			(@sSHRInterfaceOn='N' OR fil.wAgentCodeIn IS NOT NULL) And
			(@pLineGrp ='' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp) And
		
			--2019-08-27 改之前
			--(@pStype='1' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' or a.wTel like '%' + @pTel + '%' or  a.wCName like '%'  + @pCName +'%' or a.wNickName like '%' + @pNickName +'%')) AND 
			--(@pStype='0' Or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' and ISNULL(a.wTel,'') like '%' + @pTel + '%' and ISNULL(a.wCName,'') like '%'  + @pCName +'%' AND ISNULL(a.wNickName,'') like '%' + @pNickName +'%'
			--or ( exists (Select * from dbo.mAgent auth with (nolock) where auth.wUpLvlAgentCodeIn =a.wAgentCodeIn and auth.wType='AUTH' and auth.wAuthIdentity ='AUTH' 
			--	AND auth.wCName like '%' + @pCName +'%' and auth.wTel like '%' + @pTel + '%' AND auth.wNickName like '%' + @pNickName +'%'))
			--)
			--) AND		

			--2019-08-27 因為發現戶口列表Filter戶口號碼不起作用，所以原先的logic應該是有問題，修改為如果是戶口列表左手邊的上線(@pStype = 1),戶口或者授權人有滿足條件就顯示，右手邊下線就要完全滿足才顯示（不過，現在Client端拿下線是不會傳條件，所以沒什麼作用）
			(
				(@pStype='0' AND (('|'+ISNULL(a.wAgentCode_Src,'')+'|'+ISNULL(a.wAgentCode_Old,'')+'|'+ISNULL(a.wAgentCode,'')+'|') like '%' + @pAgentCode + '%' AND a.wTel like '%' + @pTel + '%' AND  a.wCName like '%'  + @pCName +'%' AND a.wNickName like '%' + @pNickName +'%')) OR 
				(@pStype='1' AND (
								  (('|'+ISNULL(a.wAgentCode_Src,'')+'|'+ISNULL(a.wAgentCode_Old,'')+'|'+ISNULL(a.wAgentCode,'')+'|') like '%' + @pAgentCode + '%' and ISNULL(a.wTel,'') like '%' + @pTel + '%' and ISNULL(a.wCName,'') like '%'  + @pCName +'%' AND ISNULL(a.wNickName,'') like '%' + @pNickName +'%') OR
								  ( exists (Select * from dbo.mAgent auth with (nolock) where auth.wUpLvlAgentCodeIn =a.wAgentCodeIn and auth.wType='AUTH' and auth.wAuthIdentity ='AUTH' AND auth.wStatus = 'A'
										AND auth.wCName like '%' + @pCName +'%' and auth.wTel like '%' + @pTel + '%' AND auth.wNickName like '%' + @pNickName +'%')) --不清楚為什麼授權人不Filter戶口號碼
								 )
				)
			) AND	
		
			(@pShowLevel = 0 OR (CASE WHEN ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE ISNULL(a.wAgentLevel-ISNULL(v.wAgentLevel,2) +2, 7) END) = @pShowLevel) AND
			(@pAgentType = '' OR a.wType = @pAgentType) AND 
			(@pStatus = '' OR a.wStatus = @sStatus  ) AND (a.wStatus <> 'H') AND
			(@pCompNo IS NULL OR @pCompNo=0 OR a.wCompNo = @pCompNo ) AND
			(@pCageCodeIn = '' OR a.wCageCodeIn = @pCageCodeIn) AND --mod by Ivan Tsang 2017/02/20
            NOT (a.wAuthIdentity = 'ASSISTANT' AND a.wStatus = 'T') AND
			((@pBeginCreateDate IS NULL OR a.wCreateDate >= @pBeginCreateDate) AND (@pEndCreateDate IS NULL OR a.wCreateDate <= @pEndCreateDate )) AND
			((@pBeginBirthDate IS NULL OR a.wBirthDate >= @pBeginBirthDate ) AND (@pEndBirthDate IS NULL OR a.wBirthDate <= @pEndBirthDate)) AND
			(@pIDNo = '' OR a.wIDNo = @pIDNo)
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
			CASE WHEN ISNULL(a.wLineGrp_CompCName,'') = '' THEN co.wCName ELSE a.wLineGrp_CompCName END AS wCompCName,
			u.wCName AS wUpdByCName,
			ca.wEName AS wCageEName,
			co.wEName AS wCompEName,
			uu.wCName AS wAuthByCName,
			uu.wUsrId AS wAuthByUsrId,
			a.wAuthIdentity,
			wPopAgentCodeIn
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

	IF object_id('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF object_id('tempdb..#sTmpLevelListGroupBy') IS NOT NULL
		DROP TABLE #sTmpLevelListGroupBy
RETURN 0
GO
