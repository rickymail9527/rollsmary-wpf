SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure

CREATE PROCEDURE [spq].[GetCheckActionAuthority]
    /*
		版面: 二次授權Checking (for Client & API)

		exec [SUNERP].[spq].[GetCheckActionAuthority] 'MTHINTERWORKLST', 'xxxx', null, null, 'UPDATE', null, 1, '', 10, '1000000001', 'Y'
	*/
    @pFunctionCd VARCHAR(40),
    @pActionCode VARCHAR(64),        -- ActionCode
    @pCardActionCode VARCHAR(64),    -- ActionCode
    @pUserDefActionCode VARCHAR(64), -- User def ActionCode
    @pActionType VARCHAR(15),        -- Action
    @pUpd DATETIME2,                 -- for check upd date relogin
    @pShift CHAR(1),
    @pLineGrp NVARCHAR(10),          -- 二次授權時檢查LINEGRP
    @pCompNo INT,                    -- 二次授權時檢查COMPNO
    @pCageCodeIn VARCHAR(14),        -- 二次授權時檢查cage
    @pAuth CHAR(1),                  -- N 經手人 Y 二次授權
    @pMachineName NVARCHAR(100) = '',
    @pActionAgentCodeIn VARCHAR(14) = '',
    @pLoginID VARCHAR(15) = ''
AS
BEGIN

    /*
Special pFunctionCd != 'PROFILE' Expiry Day - 14

*/


    SET NOCOUNT ON;

	DECLARE
	@sFunctionCd VARCHAR(40) = @pFunctionCd,
    @sActionCode VARCHAR(64) = @pActionCode,        -- ActionCode
    @sCardActionCode VARCHAR(64) = @pCardActionCode,    -- ActionCode
    @sUserDefActionCode VARCHAR(64) = @pUserDefActionCode, -- User def ActionCode
    @sActionType VARCHAR(15) = @pActionType,        -- Action
    @sUpd DATETIME2 = @pUpd,                 -- for check upd date relogin
    @sShift CHAR(1) = @pShift,
    @sLineGrp NVARCHAR(10) = @pLineGrp,          -- 二次授權時檢查LINEGRP
    @sCompNo INT = @pCompNo,                    -- 二次授權時檢查COMPNO
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,        -- 二次授權時檢查cage
    @sAuth CHAR(1) = @pAuth,                  -- N 經手人 Y 二次授權
    @sMachineName NVARCHAR(100) = @pMachineName,
    @sActionAgentCodeIn VARCHAR(14) = @pActionAgentCodeIn,
    @sLoginID VARCHAR(15) = @pLoginID

    ---- For dbml
    DECLARE @ResultSet AS TABLE
    (
        wResult INT,
        wUpdateUserRid BIGINT,
        wUpdateUserId VARCHAR(15),
        wUpdateUserDomain VARCHAR(50),
        wCheckField VARCHAR(20),
        wOperator CHAR(1),
        wValue NVARCHAR(20),
        wEventType VARCHAR(10)
    );

    --Select * from @ResultSet
    --RETURN;

	CREATE TABLE #InputData(
		wFunctionCd		varchar(40),
		wActionCode	 varchar(64),
		wCardActionCode	varchar(64),
		wUserDefActionCode 	varchar(64),
		wActionType varchar(15),
		wUpd	datetime2,
		wShift	char(1),
		wLineGrp nvarchar(10),
		wCompNo int,
		wCageCodeIn varchar(14),
		wAuth	char(1)	
	);

	CREATE TABLE #ResultData(
	wRoleRid	bigint,
	wRoleCd		varchar(15),
	wUpdateUserRid	bigint,
	wUpdateUserId	varchar(15),
	wUpdateUserDomain	varchar(50),
	wFunctionCd			varchar(40),
	wActionType			varchar(15),
	wStatus				char(1),
	wUsrStatus			varchar(10),
	wACExpiry			char(1),
	wCompNo				int,
	wCageCodeIn			varchar(14),
	wLineGrp			nvarchar(10),
	wUpd				datetime2(7),
	wShift				char(1),
	wShiftDate			DATE
	);



    --Special Handle STOREOUTLIMIT
    IF @sFunctionCd = 'STOREOUTLIMIT'
    BEGIN
        SET @sAuth = 'N';
    END;

	INSERT INTO #InputData
	(
		wFunctionCd,
		wActionCode,
		wCardActionCode,
		wUserDefActionCode,
		wActionType,
		wUpd,
		wShift,
		wLineGrp,
		wCompNo,
		wCageCodeIn,
		wAuth
	)
	SELECT @sFunctionCd AS wFunctionCd,
           CASE
               WHEN ISNULL(@sActionCode, 'NOPASSWORD') = '' THEN
                   'NOPASSWORD'
               ELSE
                   ISNULL(@sActionCode, 'NOPASSWORD')
           END AS wActionCode,
           CASE
               WHEN ISNULL(@sCardActionCode, 'NOPASSWORD') = '' THEN
                   'NOPASSWORD'
               ELSE
                   ISNULL(@sCardActionCode, 'NOPASSWORD')
           END AS wCardActionCode,
           @sUserDefActionCode AS wUserDefActionCode,
           @sActionType AS wActionType,
           @sUpd AS wUpd,
           @sShift AS wShift,
           @sLineGrp AS wLineGrp,
           @sCompNo AS wCompNo,
           @sCageCodeIn AS wCageCodeIn,
           @sAuth AS wAuth

    /*
Result
0 = Pass
1 = Empty usr
2 = UNAUTHORIZED
3 = Expired
4 = Expired ActionCode
5 = Empty Right
6 = relogin ??
7 = wrong pw
*/
    DECLARE @sResult INT = 0,
            @sUpdateUserRid VARCHAR(15) = '',
            @sUpdateUserId VARCHAR(15) = '',
            @sUpdateUserDomain VARCHAR(50) = '';

    -- Check usr exist-----------------------------------------------------
    SELECT @sResult = CASE
                          WHEN COUNT(*) = 0 THEN
                              1
                          ELSE
                              0
                      END
    FROM RollsMary.dbo.mUsr usr
        INNER JOIN #InputData AS indata
            ON (
                   usr.wActionCode = indata.wActionCode
                   OR usr.wStaffCardActionCode = indata.wCardActionCode
               )
               AND usr.wLineGrp = indata.wLineGrp;

    -- Check Password-----------------------------------------------------
    IF @sResult = 0
       AND
       (
           SELECT ISNULL(wUserDefActionCode, '') FROM #InputData
       ) != ''
    BEGIN
        SELECT @sResult = CASE
                              WHEN COUNT(*) = 0 THEN
                                  7
                              ELSE
                                  0
                          END
        FROM RollsMary.dbo.mUsr usr
            INNER JOIN #InputData AS indata
                ON usr.wActionCode = indata.wActionCode
                   AND usr.wUserDefActionCode = indata.wUserDefActionCode
                   AND usr.wLineGrp = indata.wLineGrp;
    END;

    -- Check Right-----------------------------------------------------
    IF @sResult = 0
    BEGIN
		INSERT INTO #ResultData
		(
		    wRoleRid,
		    wRoleCd,
		    wUpdateUserRid,
		    wUpdateUserId,
		    wUpdateUserDomain,
		    wFunctionCd,
		    wActionType,
		    wStatus,
		    wUsrStatus,
		    wACExpiry,
		    wCompNo,
		    wCageCodeIn,
		    wLineGrp,
		    wUpd,
		    wShift,
		    wShiftDate
		)
        SELECT mrf.wRoleRid,
               usr.wRoleCd,
               usr.RowID AS wUpdateUserRid,
               usr.wUsrId AS wUpdateUserId,
               usr.wDomain AS wUpdateUserDomain,
               mrf.wFunctionCd,
               mrf.wActionType,
               CASE
                   WHEN mf.wStatus = 'A'
                        AND mrf.wStatus = 'A' THEN
                       'A'
                   ELSE
                       'T'
               END AS wStatus,
               usr.wStatus AS wUsrStatus,
               CASE
                   WHEN ISNULL(usr.wACExpiryDate, DATEADD(YEAR, 1, GETUTCDATE())) <= CASE
                                                                                         WHEN @sFunctionCd = 'PROFILE' THEN
                                                                                             DATEADD(
                                                                                                        HOUR,
                                                                                                        8,
                                                                                                        GETUTCDATE()
                                                                                                    )
                                                                                         ELSE
                                                                                             DATEADD(
                                                                                                        DAY,
                                                                                                        14,
                                                                                                        GETUTCDATE()
                                                                                                    )
                                                                                     END THEN
                       'Y'
                   ELSE
                       'N'
               END AS wACExpiry,
               indata.wCompNo,
               indata.wCageCodeIn,
               indata.wLineGrp,
               indata.wUpd,
               es.wShift,
               wShiftDate = es.wDate


        FROM RollsMary.dbo.mUsr usr
            INNER JOIN #InputData AS indata
                ON (
                       usr.wActionCode = indata.wActionCode
                       OR usr.wStaffCardActionCode = indata.wCardActionCode
                   )
                   AND usr.wLineGrp = indata.wLineGrp
            INNER JOIN RollsMary.dbo.mRole AS mr
                ON usr.wRoleCd = mr.wRoleCd
            INNER JOIN RollsMary.dbo.mRoleFunction AS mrf
                ON mr.RowID = mrf.wRoleRid
                   AND mrf.wActionType = indata.wActionType
                   AND mrf.wFunctionCd = indata.wFunctionCd
            INNER JOIN RollsMary.dbo.mFunction AS mf
                ON mrf.wFunctionCd = mf.wFunctionCd
                   AND mrf.wActionType = mf.wActionType
            INNER JOIN RollsMary.dbo.eCompShift es
                ON indata.wCompNo = es.wCompNo
                   AND indata.wCageCodeIn = es.wCageCodeIn
                   AND wComplete = 0;

        SELECT @sUpdateUserRid = wUpdateUserRid,
               @sUpdateUserId = wUpdateUserId,
               @sUpdateUserDomain = wUpdateUserDomain
        FROM #ResultData;

        --SELECT * FROM #InputData
        --SELECT * FROM #ResultData

        SELECT @sResult = CASE
                              WHEN COUNT(*) = 0 THEN
                                  5
                              ELSE
                                  0
                          END
        FROM #ResultData;

        IF @sResult = 0
        BEGIN
            -- Check right-----------------------------------------------------
            SELECT @sResult = CASE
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

    -- Check Auth Right-----------------------------------------------------
    IF @sResult = 0
       AND
       (
           SELECT wAuth FROM #InputData
       ) = 'Y'
    BEGIN

        SELECT @sResult = CASE
                              WHEN COUNT(*) = 0 THEN
                                  2
                              ELSE
                                  0
                          END
        FROM RollsMary.dbo.eShiftAuth sa
            INNER JOIN #ResultData AS rd
                ON sa.wAuthCompNo = rd.wCompNo
                   AND sa.wAuthCageCodeIn = rd.wCageCodeIn
                   AND
                   (
                       sa.wShift = rd.wShift
                       OR sa.wShift = 4
                   )
                   AND sa.wLineGrp = rd.wLineGrp
                   AND sa.wUserRID = rd.wUpdateUserRid
                   AND sa.wDate = CONVERT(DATE, rd.wShiftDate);
    END;

    --SELECT @sResult as wResult, @sUpdateUserRid as wUpdateUserRid 
    INSERT INTO @ResultSet
    (
        wResult,
        wUpdateUserRid,
        wUpdateUserId,
        wUpdateUserDomain
    )
    VALUES
    (@sResult, ISNULL(@sUpdateUserRid, ''), ISNULL(@sUpdateUserId, ''), ISNULL(@sUpdateUserDomain, ''));

    --IF (@sResult = 0)
    --BEGIN
    INSERT INTO @ResultSet
    SELECT NULL AS wResult,
           NULL AS wUpdateUserRid,
           NULL AS wUpdateUserId,
           NULL AS wUpdateUserDomain,
           wCheckField,
           wOperator,
           wValue,
           wEventType
    FROM RollsMary.dbo.mFunctionEvent
    WHERE wFunctionCd = @sFunctionCd
          AND wActionType = @sActionType
          AND wStatus = 'A';
    --END

    IF (@sResult <> 0)
    BEGIN
        BEGIN TRY

            DECLARE @sXML XML,
                    @sName NVARCHAR(30),
                    @sDepartment NVARCHAR(50),
                    @sErrCode INT,
                    @sErrMsg NVARCHAR(200),
                    @sDateTime DATETIME2(7),
                    @sResultDesc VARCHAR(100);

            SELECT TOP 1
                   @sName = mu.wCName,
                   @sDepartment = md.wCName
            FROM RollsMary.dbo.mUsr mu
                INNER JOIN RollsMary.dbo.mDepartment md
                    ON mu.wDept = md.wCode
            WHERE mu.wUsrId = @sLoginID;

            SET @sMachineName = ISNULL(@sMachineName, '');
            SET @sLoginID = ISNULL(@sLoginID, '');
            SET @sName = ISNULL(@sName, '');
            SET @sDepartment = ISNULL(@sDepartment, '');
            SET @sDateTime = dbo.fnUTC8Now();
            SET @sActionType = ISNULL(@sActionType, '');
            SET @sActionAgentCodeIn = ISNULL(@sActionAgentCodeIn, '');
            SET @sActionCode = ISNULL(@sActionCode, '');
            SET @sCardActionCode = ISNULL(@sCardActionCode, '');
            SELECT @sResultDesc = CAST(@sResult AS VARCHAR) + ' - ' + CASE @sResult
                                                                          WHEN 1 THEN
                                                                              'EMPTY USER'
                                                                          WHEN 2 THEN
                                                                              'UNAUTHORIZED'
                                                                          WHEN 3 THEN
                                                                              'EXPIRED'
                                                                          WHEN 4 THEN
                                                                              'EXPIRED ACTIONCODE'
                                                                          WHEN 5 THEN
                                                                              'EMPTY RIGHT'
                                                                          WHEN 6 THEN
                                                                              'RELOGIN'
                                                                          WHEN 7 THEN
                                                                              'WRONG PASSWORD'
                                                                      END;
            SET @sFunctionCd = ISNULL(@sFunctionCd, '');

            IF EXISTS
            (
                SELECT *
                FROM sys.servers
                WHERE name = N'RMDB-RLM-DB01'
                      AND [catalog] = 'Rollsmary'
            )
            BEGIN
                EXEC [RMDB-RLM-DB01].[Rollsmary].[spa].[SetActionCheckFailLog] @pRowID = 0,
                                                                                @pMachineName = @sMachineName,
                                                                                @pLoginID = @sLoginID,
                                                                                @pName = @sName,
                                                                                @pDepartment = @sDepartment,
                                                                                @pFailedActionCodeDateTime = @sDateTime,
                                                                                @pMenuAction = @sActionType,
                                                                                @pActionAgentCodeIn = @sActionAgentCodeIn,
                                                                                @pActionCode = @sActionCode,
                                                                                @pCardActionCode = @sCardActionCode,
                                                                                @pReason = @sResultDesc,
                                                                                @pFunctionCd = @sFunctionCd,
                                                                                @pRecordState = 'I',
                                                                                @pMainCompNo = @sCompNo,
                                                                                @pTestMode = 0,
                                                                                @pNonceToken = '',
                                                                                @pReturnResultSet = 'N',
                                                                                @pErrCode = @sErrCode OUTPUT,
                                                                                @pErrMsg = @sErrMsg OUTPUT;
            END;
            ELSE
            BEGIN
                EXEC RollsMary.[spa].[SetActionCheckFailLog] @pRowID = 0,
                                                   @pMachineName = @sMachineName,
                                                   @pLoginID = @sLoginID,
                                                   @pName = @sName,
                                                   @pDepartment = @sDepartment,
                                                   @pFailedActionCodeDateTime = @sDateTime,
                                                   @pMenuAction = @sActionType,
                                                   @pActionAgentCodeIn = @sActionAgentCodeIn,
                                                   @pActionCode = @sActionCode,
                                                   @pCardActionCode = @sCardActionCode,
                                                   @pReason = @sResultDesc,
                                                   @pFunctionCd = @sFunctionCd,
                                                   @pRecordState = 'I',
                                                   @pMainCompNo = @sCompNo,
                                                   @pTestMode = 0,
                                                   @pNonceToken = '',
                                                   @pReturnResultSet = 'N',
                                                   @pErrCode = @sErrCode OUTPUT,
                                                   @pErrMsg = @sErrMsg OUTPUT;
            END;



        END TRY
        BEGIN CATCH
        END CATCH;
    END;

    SELECT 
	wResult AS Result,
    wUpdateUserRid AS UpdateUserRid,
    ISNULL(wUpdateUserId, '') AS UpdateUserId,
    ISNULL(wUpdateUserDomain, '') AS UpdateUserDomain,
    ISNULL(wCheckField, '') AS CheckField,
    ISNULL(wOperator, '')AS Operator,
    ISNULL(wValue,N'') AS FuncValue, -- result col name changed to avoid reserved words 
    ISNULL(wEventType, '') AS EventType
    FROM @ResultSet;

    IF OBJECT_ID('tempdb..#tempinputdata') IS NOT NULL
        DROP TABLE #tempinputdata;

    IF OBJECT_ID('tempdb..#ResultData') IS NOT NULL
        DROP TABLE #ResultData;

    IF OBJECT_ID('tempdb..#InputData') IS NOT NULL
        DROP TABLE #InputData;
END;




GO
