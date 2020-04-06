SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDVIPAgentFollowAction](
/*
	版面:新代理跟進管理Dtl Update

	

*/
	
	@pXML	  XML,	
	@pMainCompNo INT = 10,
	@pNonceToken VARCHAR(64) ,
	
	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
 	SET NOCOUNT ON;
	SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount	INT = 0 ,
		@sDocHandle			INT,
        @sRecCount			INT = 0,
		@sRuningIndex		INT = 1,
		@sRowID				BIGINT,
		--FROM xml
		@pRowID				BIGINT,
		@pAction			CHAR(1),
		--end From xml
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@pAgentCodeIn		VARCHAR(14)='';
		
	DECLARE @sAgentCodeInSyncToSUNPBX TABLE(
		wAgentCodeIn VARCHAR(14)
	)
	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SELECT    *
    INTO    #sTempImport
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (	
			wAgentCodeIn varchar(14),
			wAgentCode	Nvarchar(20),
			wAgentName	nvarchar(20),
			wTeamName	nvarchar(20),
			wUsrId		varchar(20),
			wActionCode varchar(20),
			wUpdDt  DATETIME2(7),
			wUpdBy  BIGINT
	);

	BEGIN TRY	                
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			INSERT INTO @sAgentCodeInSyncToSUNPBX 
			SELECT ti.wAgentCodeIn FROM #sTempImport ti 


		--DELETE GROUP	除戶口下所有VIP Group and Codng

		UPDATE af
		SET af.wStatus = 'T', af.wUpdBy = ti.wUpdBy, af.wUpdDt = ti.wUpdDt
		--SELECT *
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID = af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'DELETE GROUP'

		UPDATE afd
		SET afd.wStatus = 'T'
		--SELECT * 
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mAgentFollowDtl afd
		ON afd.wAgentFollowRid = af.RowID  AND afd.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID = af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'DELETE GROUP'

	
	--DELETE ALL MEMBER	除戶口下該Group的所有VIP Group and Codng
		UPDATE afd
		SET afd.wStatus = 'T', afd.wUpdBy = ti.wUpdBy, afd.wUpdDt = ti.wUpdDt
		--SELECT * 
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mAgentFollowDtl afd
		ON afd.wAgentFollowRid = af.RowID  AND afd.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID = af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid AND ta.wName = ti.wTeamName
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'DELETE ALL MEMBER'

	--DELETE MEMBER	除戶口下該Group的那個跟進人
		UPDATE afd
		SET afd.wStatus = 'T', afd.wUpdBy = ti.wUpdBy, afd.wUpdDt = ti.wUpdDt
		--SELECT *
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mAgentFollowDtl afd
		ON afd.wAgentFollowRid = af.RowID AND afd.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID = af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid AND ta.wName = ti.wTeamName
		INNER JOIN mUsr us
		ON us.wUsrId = ti.wUsrId AND us.RowId = afd.wUsrRid AND us.wStatus ='ACTIVE'
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'DELETE MEMBER'
	--ADD	新增戶口下的Group 及 跟進人
	
		INSERT INTO mAgentFollowDtl (wAgentFollowRid, wUsrRid, wStatus, wUpdBy, wUpdDt, wYearMth, wIsMainInCharge, wCurDateTime)
		SELECT af.RowID, us.RowID , 'A', ti.wUpdBy, ti.wUpdDt , '', 'N', GETDATE()
		FROM #sTempImport ti
		INNER JOIN mTeam ta
		ON ta.wName = ti.wTeamName
		INNER JOIN mUsr us
		ON us.wUsrId = ti.wUsrId AND us.wStatus ='ACTIVE'
		INNER JOIN mDepartment dp
		ON dp.wCode = 'HOUSEKEEPER' AND us.wLineGrp = dp.wUserLineGrp
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn AND af.wDeptRid = dp.RowID AND af.wTeamRid = ta.RowID  AND af.wYearMth = '' AND af.wStatus = 'A'
		WHERE ti.wActionCode = 'ADD'

	--SET MAIN	更新該跟進人為主要負責人
		UPDATE afd
		SET afd.wIsMainInCharge = 'Y', afd.wUpdBy = ti.wUpdBy, afd.wUpdDt = ti.wUpdDt
		--SELECT *
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = ti.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mAgentFollowDtl afd
		ON afd.wAgentFollowRid = af.RowID AND afd.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID =af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid AND ta.wName = ti.wTeamName
		INNER JOIN mUsr us
		ON us.wUsrId = ti.wUsrId AND us.RowId = afd.wUsrRid AND us.wStatus ='ACTIVE'
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'SET MAIN'

	--CANCEL MAIN	取消該跟進人為主要負責人
		UPDATE afd
		SET afd.wIsMainInCharge = 'N', afd.wUpdBy = ti.wUpdBy, afd.wUpdDt = ti.wUpdDt
		--SELECT *
		FROM #sTempImport ti
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = ti.wAgentCodeIn  AND af.wYearMth = ''
		INNER JOIN mAgentFollowDtl afd
		ON afd.wAgentFollowRid = af.RowID AND afd.wYearMth = ''
		INNER JOIN mDepartment dp
		ON dp.RowID =af.wDeptRid
		INNER JOIN mTeam ta
		ON ta.RowID = af.wTeamRid AND ta.wName = ti.wTeamName
		INNER JOIN mUsr us
		ON us.wUsrId = ti.wUsrId AND us.RowId = afd.wUsrRid AND us.wStatus ='ACTIVE'
		WHERE dp.wCode = 'HOUSEKEEPER' AND ti.wActionCode = 'CANCEL MAIN'

	--ADD AND SET MAIN	新增戶口下的Group 及 跟進人+更新該跟進人為主要負責人
		INSERT INTO mAgentFollowDtl (wAgentFollowRid, wUsrRid, wStatus, wUpdBy, wUpdDt, wYearMth, wIsMainInCharge,wCurDateTime)
		SELECT af.RowID, us.RowID , 'A', ti.wUpdBy, ti.wUpdDt , '', 'Y',GETDATE()
		FROM #sTempImport ti
		INNER JOIN mTeam ta
		ON ta.wName = ti.wTeamName
		INNER JOIN mUsr us
		ON us.wUsrId = ti.wUsrId AND us.wStatus ='ACTIVE'
		INNER JOIN mDepartment dp
		ON dp.wCode = 'HOUSEKEEPER' AND us.wLineGrp = dp.wUserLineGrp
		INNER JOIN mAgentFollow af 
		ON ti.wAgentCodeIn = af.wAgentCodeIn AND af.wDeptRid = dp.RowID AND af.wTeamRid = ta.RowID  AND af.wYearMth = '' AND af.wStatus = 'A'
		WHERE ti.wActionCode = 'ADD AND SET MAIN'

	  IF (SELECT wAgentCodeIn FROM @sAgentCodeInSyncToSUNPBX) IS NOT NULL
		BEGIN							
				DECLARE MY_CURSOR CURSOR 
				LOCAL STATIC READ_ONLY FORWARD_ONLY
				FOR 
				SELECT DISTINCT wAgentCodeIn 
				FROM @sAgentCodeInSyncToSUNPBX

				OPEN MY_CURSOR
				FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				WHILE @@FETCH_STATUS = 0
				BEGIN 					
					EXEC [spa].[SetSyncApiToSUNPBX] @pAgentCodeIn
					FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				END
				CLOSE MY_CURSOR
				DEALLOCATE MY_CURSOR			
		END	
	 END TRY
	 BEGIN CATCH
		DECLARE 
			@sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)
			
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		--PRINT(@pErrMsg)
			
		IF @sBeginTranCount = 0  BEGIN
			-- transaction created within this sp
			IF (@xstate = 1 OR @xstate = -1)
			BEGIN
				ROLLBACK;
			END 

			-- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		ELSE
		BEGIN
			RAISERROR(@pErrMsg,16,1)
		END
	        

			
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sTempImport') IS NOT NULL 
		DROP TABLE #sTempImport

END
GO
