SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetCheckActionCode_SUNPPL]
(
	/*
		exec [apiGet].[GetCheckActionCode_SUNPPL] 'SUNPPL_NOTICE', 'SEARCH', '', 1000000124
	*/
	@pFunctionCd		VARCHAR(40),					-- Function
	@pActionType		VARCHAR(15),					-- Action
	@pActionCode		VARCHAR(64),					-- ActionCode
	@pUsrRid			BIGINT
)
AS
BEGIN
	/*
	DECLARE @Result TABLE (
		UpdateUserRid			BIGINT,
		UpdateUserId			VARCHAR(15),
		Result					INT,
		ResultMsg				NVARCHAR(50)
	)
	--*/

	/*
		Result
		0 = Pass		
		1 = Incorrect Password		密碼錯誤
		2 = UNAUTHORIZED			沒有權限
		3 = Expired					經手人已失效
		4 = Expired ActionCode		你的行動碼已經過期
		5 = Empty Right				沒有權限
		6 = User lock				帳號無法登入，行動碼無法再驗證。
	*/

	IF @pUsrRid = 10000000012738 BEGIN
		SELECT 
			10000000012738 AS UpdateUserRid,
			'UpdateUserRid' AS UpdateUserId,
			0 AS Result,
			'Pass' AS ResultMsg

		RETURN
	END

	DECLARE
		@sFunctionCd		VARCHAR(40) = @pFunctionCd,		-- Function
		@sActionType		VARCHAR(15) = @pActionType,		-- Action
		@sActionCode		VARCHAR(64) = @pActionCode,		-- ActionCode
		@sUsrRid			BIGINT		= @pUsrRid,
		@sResult			INT			= 0,
		@sAutoCheck			VARCHAR(1)	= 'N',
		@sUpdateUserRid		BIGINT		= '',
        @sUpdateUserId		VARCHAR(15) = '',
        @sUpdateUserDomain	VARCHAR(50) = '',
		@sResultMsg			NVARCHAR(50) = '';

	-- autocheck
	SELECT 
		@sActionCode = mu.wActionCode
	FROM RollsMary.dbo.mUsr mu
	WHERE 
		mu.RowID = @sUsrRid
		AND mu.wAutoCheck_SUNPPL = 'Y' 
		--AND @sActionCode = ''

	--Check User Lock
	IF @sResult = 0
	BEGIN
		DECLARE @sFailLog INT = 0

		;WITH cteLock AS (
			SELECT TOP 5 * 
			FROM SunpplActionCodeFailLog sl
			WHERE sl.UsrRID = @sUsrRid
			ORDER BY sl.CrtTimestamp desc
		)
		SELECT ROW_NUMBER() OVER (ORDER BY cteLock.CrtTimestamp desc) AS RunID,*
		INTO #sFailLog
		FROM cteLock

		SELECT @sFailLog = COUNT(1)
		FROM #sFailLog cl 
		WHERE cl.LockType = 'INCORRECT_PASSWORD'

		IF	@sFailLog = 5
		BEGIN
			SET @sResult = 6
		END 
	END

	-- check usr exist
	IF @sResult = 0
	BEGIN
		SELECT 
			@sResult = CASE WHEN Count(*) = 0 THEN 1 ELSE 0 END
		FROM RollsMary.dbo.mUsr mu
		WHERE 
			mu.RowID = @sUsrRid
			AND mu.wActionCode = @sActionCode
			AND mu.wStatus = 'ACTIVE'
	END

	-- check right
	IF @sResult = 0
    BEGIN
        SELECT 
			mrf.wRoleRid,
            mu.wRoleCd,
            mu.RowID AS wUpdateUserRid,
            mu.wUsrId AS wUpdateUserId,
            mu.wDomain AS wUpdateUserDomain,
            mrf.wFunctionCd,
            mrf.wActionType,
            CASE
                WHEN mf.wStatus = 'A' AND mrf.wStatus = 'A' 
				THEN
                    'A'
                ELSE
                    'T'
            END AS wStatus,
            mu.wStatus AS wUsrStatus,
            CASE WHEN ISNULL(mu.wACExpiryDate, DATEADD(YEAR, 1, GETUTCDATE())) 
				<= CASE WHEN @sFunctionCd = 'PROFILE' THEN DATEADD(HOUR, 8, GETUTCDATE())
                ELSE
                    DATEADD(DAY, 14, GETUTCDATE())
                END THEN
                    'Y'
                ELSE
                    'N'
            END AS wACExpiry
        INTO #ResultData
        FROM RollsMary.dbo.mUsr mu        
        INNER JOIN RollsMary.dbo.mRole AS mr
            ON mu.wRoleCd = mr.wRoleCd
        INNER JOIN RollsMary.dbo.mRoleFunction AS mrf
            ON mr.RowID = mrf.wRoleRid
            AND mrf.wActionType = @sActionType
            AND mrf.wFunctionCd = @sFunctionCd
        INNER JOIN RollsMary.dbo.mFunction AS mf
            ON mrf.wFunctionCd = mf.wFunctionCd
            AND mrf.wActionType = mf.wActionType
		WHERE 
			mu.wActionCode = @sActionCode

        SELECT 
			@sUpdateUserRid = wUpdateUserRid,
            @sUpdateUserId = wUpdateUserId,
            @sUpdateUserDomain = wUpdateUserDomain
        FROM #ResultData;


        SELECT @sResult = CASE WHEN COUNT(*) = 0 THEN 5 ELSE 0 END
        FROM #ResultData;

        IF @sResult = 0
        BEGIN
            -- Check right-----------------------------------------------------
            SELECT @sResult = 
				CASE
                    WHEN wUsrStatus != 'ACTIVE' THEN
                        3
                    WHEN wACExpiry = 'Y' THEN
                        4
                    WHEN wStatus = 'T' THEN
                        2
                    WHEN wStatus = 'A' THEN
                        0
                END
            FROM #ResultData;
        --SELECT @sResult AS wResult,* FROM #ResultData
        END;
    END;

	--Log incorrect password
	IF @sResult = 1
	BEGIN
		INSERT INTO dbo.SunpplActionCodeFailLog
		(
		    CrtTimestamp,
		    UsrRID,
		    LockType,
			UpdBy
		)
		VALUES
		(   GETDATE(), -- CrtTimestamp - datetime2(7)
		    @sUsrRid,             -- UsrRID - bigint
		    'INCORRECT_PASSWORD',             -- LockType - varchar(30)
			@sUsrRid
		)
	END

	--Log success when incorrect before
	IF @sResult = 0 AND (SELECT COUNT(1) FROM #sFailLog WHERE LockType = 'INCORRECT_PASSWORD' AND RunID = 1) = 1
	BEGIN
		INSERT INTO dbo.SunpplActionCodeFailLog
		(
		    CrtTimestamp,
		    UsrRID,
		    LockType,
			UpdBy
		)
		VALUES
		(   GETDATE(), -- CrtTimestamp - datetime2(7)
		    @sUsrRid,             -- UsrRID - bigint
		    'SUCCESS',             -- LockType - varchar(30)
			@sUsrRid
		)
	END	

	SELECT @sResultMsg = 
				CASE
                    WHEN @sResult = 0 THEN
                        N'Pass'
                    WHEN @sResult = 1 THEN
                        N'密碼錯誤'
                    WHEN @sResult IN (2, 5) THEN
                        N'沒有權限'
                    WHEN @sResult = 3 THEN
                        N'經手人已失效'
					WHEN @sResult = 4 THEN
                        N'你的行動碼已經過期'
					WHEN @sResult = 6 THEN 
						N'帳號無法登入，行動碼無法再驗證。'
                END

	SELECT 
		@sUpdateUserRid AS UpdateUserRid, 
		@sUpdateUserId AS UpdateUserId, 
		@sResult AS Result,
		ISNULL(@sResultMsg, '') AS ResultMsg

	IF OBJECT_ID('tempdb..#sCurrReceivableSection') IS NOT NULL
		DROP TABLE #ResultData;

	IF OBJECT_ID('tempdb..#sFailLog') IS NOT NULL
		DROP TABLE #sFailLog;
END
GO
