SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVwAgent]
(
	/*
		exec spqGetVwAgent '1000010166', 0, '1', '', '', '', '', 0,''		-- ZZ
		exec spqGetVwAgent '1000010166', 0, '1', '', '', '', '', 1,''
		exec spqGetVwAgent '1000029814', 0, '1', '', '', '', '', 1,''		-- Store Card
		exec spqGetVwAgent '', 0, '1', '', '', '', 'V', 1,''
		exec spqGetVwAgent '', 0, '1', '', '', '', '', 1,''
	*/
	@pAgentCodeIn 		AS varchar(14) = null,
	@pShowLevel			as varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pStype				as varchar(2),	-- 0 - From MainPage, 1 - From Entry
	@pAgentCode			as nvarchar(20),
	@pTel				as nvarchar(150),
	@pCName				as nvarchar(30),
	@pLineGrp 			AS nvarchar(10),
	@pType				as varchar(2),	-- 0 =Header	 1=Detail
	@pNickName			as nvarchar(40)
)
AS
BEGIN
	SET NOCOUNT ON	
    ---------------------------------------------------------------------
    Declare @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int
	Declare @sType varchar(10)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')		
	-- Get AgentLevel List
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 

	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or @pShowLevel='1' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wLevel as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y')
			 where	(@pType='1' or wAgentCodeIn = wLvlAgentCodeIn) 
	END	BEGIN
		IF (@pAgentCodeIn != '') BEGIN
			Set @sType = (Select wType From mAgent Where wAgentCodeIn=@pAgentCodeIn);
			SET @sSHRInterfaceOn = 'Y';
			IF @sType = 'AGENT' BEGIN
				Insert into #sTmpLevelList
					Select wAgentCodeIn, wLvlAgentCodeIn, wLevel as wLevel
					From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','', @pAgentCodeIn, @pShowLevel,'N')
			END
			ELSE BEGIN
				Insert into #sTmpLevelList
					Select @pAgentCodeIn, @pAgentCodeIn, 0 as wLevel
			END
		END
	END
    ----------------------------------------------------------------------------
	----------------------------------------------------------------------------
	;WITH cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM dbo.mLookUp mlu
		LEFT JOIN dbo.mAgentAuthAccess maaa
			ON maaa.wAuTypeCode = mlu.wCode
		WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
			AND (
				wAgentCodeIn = ISNULL(@pAgentCodeIn, wAgentCodeIn)
				OR @pAgentCodeIn = ''
				)
		GROUP BY maaa.wAgentCodeIn
	)
	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, wAgentCode_Old, a.wAgentCode_Src, ('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') as wAgentCode_SrcStr,
		a.wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, 
		a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, 
		a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, ISNULL(caa.wAuComm, 'N') AS wAuComm, ISNULL(caa.wAuStore, 'N') AS wAuStore, 
		ISNULL(caa.wAuIOU, 'N') AS wAuIOU, ISNULL(caa.wAuRoom, 'N') AS wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, 
		a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative,
		a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
		a.wCity, a.wAuthIdentity, a.wShareGrp,
		-- if v.wAgentLevel, may be it is Level 1
		(CASE WHEN isnull(a.wAgentLevel-isnull(v.wAgentLevel,2) +2, 7)>3 THEN 7 ELSE isnull(a.wAgentLevel-isnull(v.wAgentLevel,2) +2, 7) END) as wSearchAgentLevel,
		ca.wCName AS wCageCName,
		co.wCName AS wCompCName,
		u.wCName AS wUpdByCName,
		ca.wEName AS wCageEName,
		co.wEName AS wCompEName,
		uu.wCName AS wAuthByCName,
		uu.wUsrId AS wAuthByUsrId
	FROM
		mAgent a 
	LEFT JOIN 
		cteAuthAccess caa ON caa.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		(Select distinct wAgentCodeIn, wAgentLevel, wShareLevel From mAgentLevel Where wIsShareGrp='Y' And wExpireYearMth='') v on v.wAgentCodeIn=a.wAgentCodeIn And v.wShareLevel=a.wShareLevel
	--	--(Select wAgentCodeIn, wLevel from fnGetLevelList(getdate(), '', 'Y', 'Y')) lvs on lvs.wAgentCodeIn=a.wAgentCodeIn 
	--(Select wAgentCodeIn, wLevel  from #sTmpLevelList) v on v.wAgentCodeIn=a.wAgentCodeIn And v.wLevel=a.wShareLevel
	LEFT JOIN
		mCage ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn
	LEFT JOIN
		mCompany co WITH (NOLOCK) ON a.wCompNo = co.wCompNo
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON a.wUpdBy = u.RowID
	LEFT JOIN
		mUsr uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID
	--INNER join #sTmpLevelList as tll on tll.wAgentCodeIn=a.wAgentCodeIn
	WHERE 
	--(a.wAgentCodeIn in(select wAgentCodeIn from #sTmpLevelList ))
		(@sSHRInterfaceOn='N' Or a.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)) And
		(@pLineGrp ='' Or a.wLineGrp = @pLineGrp or a.wViewGrp = @pLineGrp) And
		-- Lego - 2015/09/02
		--(@pStype='1' or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' or a.wTel like '%' + @pTel + '%' or  a.wCName like '%'  + @pCName +'%' or  a.wNickName like '%'  + @pNickName +'%')) and 
		--(@pStype='0' or (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' and a.wTel like '%' + @pTel + '%' and  a.wCName like '%'  + @pCName +'%' and  a.wNickName like '%'  + @pNickName +'%'))
			(@pStype='1' or (a.wCName like '%'  + @pCName +'%' )) and 
			(@pStype='0' or (  (('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') like '%' + @pAgentCode + '%' or @pAgentCode='')
						   and  (a.wTel like '%' + @pTel + '%' or @pTel='')
						   and  (a.wCName like '%'  + @pCName +'%' or @pCName ='')
						   and  (a.wNickName like '%'  + @pNickName +'%'  or @pNickName ='')
						   ))
    -- Jay@20150819: Rosita ask for dun show 已中止的助手
		AND
			NOT (wAuthIdentity = 'ASSISTANT' AND a.wStatus = 'T')


	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END
GO
