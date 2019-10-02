SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****71- mUsr ****/
	 CREATE PROCEDURE [spa].[ProcessLogin]
	(
	    @pUser	varchar(15), -- I/U/D
	    @pPassword	varchar(64),
		@pCompNo int,
		@pDomain varchar(50),
		--@pDomainGuid varchar(100),
	    @pErrCode		INT = 0 OUTPUT,
	    @pMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mUsr', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnTable TABLE (
			wUsrRid bigint,
			wRoleCd varchar(15),
			wDisplayName nvarchar(30),
			wTitle nvarchar(50),
			wCompNo int,
			wLineGrp nvarchar(10),
			wCageCodeIn varchar(14),
			wCurrCode varchar(3),
			wDept varchar(15),
			wSysLang varchar(20),
			wStaffSMS varchar(15),
			wSuccess char(1)
	    )
		
		/*
		CREATE table #sReturnTable (
			wUsrRid bigint,
			wRoleCd varchar(15),
			wDisplayName nvarchar(30),
			wTitle nvarchar(50),
			wCompNo int,
			wLineGrp nvarchar(10),
			wCageCodeIn varchar(14),
			wCurrCode varchar(3),
			wDept varchar(15),
			wSysLang varchar(20),
			wStaffSMS varchar(15),
			wSuccess char(1),
			wIsReadOnly char(1)
	    )

		SELECT * FROM @sReturnTable
		*/
		
		DECLARE @sPwd varchar(64)
		DECLARE @sSuccess char(1)
		DECLARE @sDomain varchar(50)
		DECLARE @sUserLineGrp nvarchar(10)
		--DECLARE @sDomainGuid varchar(100) = ''

		SET @sSuccess = 'N'
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pMsg = '';

		SELECT * 
		INTO #tmpLoginUser
			FROM dbo.mUsr mu 
			WHERE mu.wUsrId = @pUser 
			AND mu.wStatus = 'ACTIVE' 
			AND ISNULL(mu.wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() 
			AND mu.wFailCnt < 99
		
		SELECT TOP 1 @sPwd = wPass, @sDomain = wDomain, @sUserLineGrp = wLineGrp FROM #tmpLoginUser tlu ORDER BY CASE WHEN tlu.wDomain = @pDomain THEN 1 ELSE 0 END DESC
		
		-- Check 外線 Setting 
		IF (@sUserLineGrp != '') BEGIN
			-- wHaveCounter ([1]- Have Counter, [-1]- No Counter but need to login and check agent info, [0]- No Counter And no need to login [use to copy 佣金設定Setting], [-2] - No Counter but belong to other line group)
			IF (SELECT COUNT(*) FROM mCompanyLineGrp g
					WHERE g.wLineGrp = @sUserLineGrp AND g.wCompNo = @pCompNo AND g.wExpireYearMth = '' AND g.wHaveCounter IN (1, -1)) = 0 BEGIN
				TRUNCATE TABLE #tmpLoginUser
				SET @sPwd = NULL
				SET @sDomain = NULL
			END
		END		
	    --SELECT @sDomainGuid = wGUID FROM mDomain md WHERE md.wDomain = @pDomain AND @pDomain = @sDomain

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--IF @sPwd != @pPassword and (@sDomainGuid != @pDomainGuid OR (@sPwd != @pPassword AND ISNULL(@sDomainGuid,'') = '')) BEGIN
			IF @sPwd != @pPassword and (@sDomain != @pDomain OR (@sPwd != @pPassword AND ISNULL(@sDomain,'') = '')) BEGIN
				SET @sSuccess = 'N'

				-- For Read Only mode, do not update 
				IF CURRENT_USER NOT IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') BEGIN
					UPDATE dbo.mUsr
					SET
						wFailCnt = wFailCnt + 1,
						wLstFailed = GETDATE()
					WHERE 
						wUsrId = @pUser 
					AND 
						wStatus = 'ACTIVE';
				END;

				INSERT INTO @sReturnTable
				SELECT '','','','',0,'','','','','','',@sSuccess
			END
			ELSE BEGIN
				SET @sSuccess = 'Y'
				set @pMsg = 'OK';

				-- For Read Only mode, do not update 
				IF CURRENT_USER NOT IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') BEGIN
					UPDATE dbo.mUsr
					SET
						wFailCnt = 0,
						wLstLogin = GETDATE()
					WHERE 
						wUsrId = @pUser
					AND 
						wStatus = 'ACTIVE' 
				END;
				
				INSERT INTO @sReturnTable
				(
				    wUsrRid,
				    wRoleCd,
				    wDisplayName,
				    wTitle,
				    wCompNo,
				    wLineGrp,
				    wCageCodeIn,
				    wCurrCode,
					wDept,
					wSysLang,
					wStaffSMS,
				    wSuccess
				)
				SELECT TOP 1 RowID,wRoleCd,wCName,wTitle,wCompNo,wLineGrp,wCageCodeIn,'',wDept,wSysLang,wStaffSMS,@sSuccess FROM #tmpLoginUser tlu ORDER BY CASE WHEN tlu.wDomain = @pDomain THEN 1 ELSE 0 END DESC
			END 

	  --      SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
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
	        SET @pMsg = CONCAT(@pMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
		SELECT 
			wUsrRid,
			wRoleCd,
			wDisplayName,
			wTitle,
			wCompNo,
			wLineGrp,
			wCageCodeIn,
			wCurrCode,
			wDept,
			wSysLang,
			wStaffSMS,
			wSuccess,
            wIsReadOnly = CASE WHEN CURRENT_USER IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') THEN 'Y' ELSE 'N' END
        FROM 
        	@sReturnTable;

		DROP TABLE #tmpLoginUser
	END
GO
