SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSyncApiToSUNPBX]
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;

	-- Jay: PBX system not ready to store agent infomation
	RETURN;
	
	SELECT maf.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wAgentCode_Old,
	   ma.wAgentCode,
	   ma.wCName AS wAgentCName,
	   ma.wEName AS wAgentEName,
	   ma.wNickName AS wAgentNickName,
       maf.wDeptRid,
       md.wCode AS wDeptCode,
       md.wCName AS wDeptCName,
       maf.wTeamRid,
       mt.wName AS wTeamName,
	   mt.wSunPeopleID,
       mu.RowID AS wUsrRid,
       mu.wUsrId,
       mu.wCName AS wUsrName,
	   mu.wADAccount,
	   MAX(mafd.wUpdDt) AS wUpdDt,
	   mafd.wIsMainInCharge
	INTO #sTmpAgentFollowResult
	FROM dbo.mAgentFollow AS maf
	    INNER JOIN dbo.mAgent AS ma
	        ON ma.wAgentCodeIn = maf.wAgentCodeIn
	    INNER JOIN dbo.mAgentFollowDtl AS mafd
	        ON mafd.wAgentFollowRid = maf.wOrgRID
	           AND mafd.wYearMth = maf.wYearMth
	           AND mafd.wStatus = maf.wStatus
	    INNER JOIN dbo.mDepartment AS md
	        ON maf.wDeptRid = md.RowID
	    INNER JOIN dbo.mTeam AS mt
	        ON maf.wTeamRid = mt.RowID
	           AND mt.wStatus = 'A'
	    INNER JOIN dbo.mUsr AS mu
	        ON mu.RowID = mafd.wUsrRid
	           AND mu.wStatus = 'ACTIVE'
	WHERE maf.wAgentCodeIn = @pAgentCodeIn
	      AND maf.wYearMth = ''
	      AND maf.wStatus = 'A'
	GROUP BY maf.wAgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wAgentCode_Old,
		   ma.wAgentCode,
		   ma.wCName,
		   ma.wEName,
		   ma.wNickName,
	       maf.wDeptRid,
	       md.wCode,
	       md.wCName,
	       maf.wTeamRid,
	       mt.wName,
		   mt.wSunPeopleID,
	       mu.RowID,
	       mu.wUsrId,
		   mu.wADAccount,
	       mu.wCName,
		   wIsMainInCharge
	
	DECLARE @sAgentCodeIn			VARCHAR(14),		-- 客人RID
			@sAgentCode_Display		NVARCHAR(60),	-- 客人DisplayCode
			@sAgentCode_Old			NVARCHAR(40),
			@sAgentCode				NVARCHAR(40),
			@sAgentCName			NVARCHAR(100),
			@sAgentEName			NVARCHAR(80),
			@sAgentNickName			NVARCHAR(80),
			@sDeptRid				BIGINT,		--部門RID
			@sDeptCode				VARCHAR(30),		
			@sDeptCName				NVARCHAR(100),
			@sTeamRid				BIGINT,	--Team RID
			@sTeamName				NVARCHAR(80),
			@sSunPeopleID			VARCHAR(50),     --Team sunpeopleID
			@sUsrRid				BIGINT,	--員工 RID
			@sUsrId					VARCHAR(15),		--員工編號
			@sUsrName				NVARCHAR(60),
			@sAdAccount				VARCHAR(40),		--員工 sunpeopleID
			@sUpdDt					DATETIME2(7),
			@sIsMainInCharge		CHAR(1)

	DECLARE @dDataStr NVARCHAR(max) = N'', @dDataBodyStr NVARCHAR(max) = N'', @dBodyCount int
	DECLARE @dSyncUrl NVARCHAR(3000)
	DECLARE @dErrCode INT
	DECLARE @dErrMsg  NVARCHAR(200)	

	SELECT TOP 1 @dSyncUrl = wValue+'followup/sync' FROM dbo.mSysTable WHERE wItemCode = 'SYNC_AGENTFOLLOW_SUNPBX_URL';

	DECLARE cuAgent CURSOR FORWARD_ONLY
	FOR
	SELECT ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wAgentCName,
		ma.wAgentEName,
		ma.wAgentNickName
	FROM #sTmpAgentFollowResult AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wAgentCName,
		ma.wAgentEName,
		ma.wAgentNickName

	OPEN cuAgent

	FETCH NEXT
	FROM cuAgent
	INTO @sAgentCodeIn,@sAgentCode_Display,@sAgentCode_Old,@sAgentCode,@sAgentCName,@sAgentEName,@sAgentNickName

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		 SET @dDataStr = '';
		 SET @dDataBodyStr = '';
		 SET @dBodyCount = 0;
		 ----------------------

		 DECLARE cuAgentFollow CURSOR FORWARD_ONLY
		 FOR
		 SELECT wDeptRid,
		     wDeptCode,
		     wDeptCName,
		     wTeamRid,
		     wTeamName,
		     wSunPeopleID,
		     wUsrRid,
		     wUsrId,
		     wUsrName,
		     wADAccount,
		     wIsMainInCharge,
			 wUpdDt
		 FROM #sTmpAgentFollowResult AS stafr
		 WHERE stafr.wAgentCodeIn = @sAgentCodeIn 

		 OPEN cuAgentFollow
		 
		 FETCH NEXT
		 FROM cuAgentFollow
		 INTO @sDeptRid,@sDeptCode,@sDeptCName,@sTeamRid,@sTeamName,@sSunPeopleID,@sUsrRid,@sUsrId,@sUsrName,@sAdAccount,@sIsMainInCharge,@sUpdDt
		 
		 WHILE (@@FETCH_STATUS = 0)
		 BEGIN
			IF @dBodyCount > 0 BEGIN
			 SET @dDataBodyStr = @dDataBodyStr + ','
			END

		 	SET @dDataBodyStr = @dDataBodyStr + '{"deptRid":' + CAST (@sDeptRid AS varchar(20)) 
												+ ',"deptCode":"' + @sDeptCode
												+ '","deptCName":"' + @sDeptCName
												+'","teamRid":'+ CAST (@sTeamRid AS varchar(20))
												+',"teamName":"'+ @sTeamName
												+'","sunPeopleID":"'+@sSunPeopleID
												+'","usrRid":'+ CAST (@sUsrRid AS varchar(20))
												+',"usrId":"'+ @sUsrId
												+'","usrName":"'+ @sUsrName 
												+'","adAccount":"'+ @sAdAccount
												+'","updDt":"'+ CAST(@sUpdDt AS varchar(30))
												+'","isMainInCharge":"'+ CAST(@sIsMainInCharge AS varchar(1))											
												+'"}'

			SET @dBodyCount = @dBodyCount + 1
		 	fetch next from cuAgentFollow INTO @sDeptRid,@sDeptCode,@sDeptCName,@sTeamRid,@sTeamName,@sSunPeopleID,@sUsrRid,@sUsrId,@sUsrName,@sAdAccount,@sIsMainInCharge,@sUpdDt
		 END
		 
		 CLOSE cuAgentFollow
		 
		 DEALLOCATE cuAgentFollow
		--------------------------
		SET @dDataStr = '{"agentCodeIn_Agent":"' + @sAgentCodeIn 
								--		+ '","agentCode_Display":"' + @sAgentCode_Display
								--		+ '","agentCode_Old":"' + @sAgentCode_Old
								--		+ '","agentCode":"' + @sAgentCode
								--		+ '","agentCName":"' + @sAgentCName
								--		+ '","agentEName":"' + @sAgentEName
								--		+ '","agentNickName":"' + @sAgentNickName
										+'","data":['+ @dDataBodyStr +']}'

		EXEC [spa].[WriteApiLog] 
		@pCompNo = 10,
		@pApiName = 'SUNPBX',
		@pQueryStr = @dSyncUrl,
		@pPostData = @dDataStr,
		@pTranType = 'O',
		@pSrc = 'SUNPBX',
		@pResponse = '',
		@pFailCnt = 0,
		@pReferRID = @sAgentCodeIn,
		@pStatus = 'O',
		@pActionDt = NULL,
		@pType = 'SYNC',
		@pRtnCode = @dErrCode OUTPUT,
		@pErrMsg = @dErrMsg OUTPUT

		fetch next from cuAgent INTO @sAgentCodeIn,@sAgentCode_Display,@sAgentCode_Old,@sAgentCode,@sAgentCName,@sAgentEName,@sAgentNickName
	END

	CLOSE cuAgent

	DEALLOCATE cuAgent


/*
agentCodeIn			varchar(14)		-- 客人RID
agentCode_Display	nvarchar(60)	-- 客人DisplayCode
agentCode_Old		nvarchar(40)
agentCode			nvarchar(40)
agentCName			nvarchar(100)
agentEName			nvarchar(80)
agentNickName		nvarchar(80)	
deptRid				bigint			--部門RID
deptCode			varchar(30)		
deptCName			nvarchar(100)
teamRid				bigint			--Team RID
teamName			nvarchar(80)
sunPeopleID			varchar(50)     --Team sunpeopleID
usrRid				bigint			--員工 RID
usrId				varchar(15)		--員工編號
usrName				nvarchar(60)
adAccount			varchar(40)		--員工 sunpeopleID
updDt				datetime2(7)
isMainInCharge		char(1)

*/
	IF OBJECT_ID('tempdb..#sTmpAgentFollowResult') IS NOT NULL
	DROP TABLE #sTmpAgentFollowResult
END

GO
