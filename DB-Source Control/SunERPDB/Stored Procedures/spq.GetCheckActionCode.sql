SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- CREATE date: <CREATE Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCheckActionCode]

	 @pFunctionCd varchar(40)					-- Function
	,@pActionCode varchar(64)					-- ActionCode
	,@pUserDefActionCode varchar(64)			-- User def ActionCode
	,@pActionType varchar(15)					-- Action
	,@pUpd datetime2							-- for check upd date relogin
	,@pShift char(1)								
	,@pLineGrp nvarchar(10)						-- 二次授權時檢查LINEGRP
	,@pCompNo int								-- 二次授權時檢查COMPNO
	,@pAuth	char(1)								-- N 經手人 Y 二次授權
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sFunctionCd varchar(40) = @pFunctionCd,					-- Function
	@sActionCode varchar(64) = @pActionCode,				-- ActionCode
	@sUserDefActionCode varchar(64) = @pUserDefActionCode,			-- User def ActionCode
	@sActionType varchar(15) = @pActionType,					-- Action
	@sUpd DATETIME2 = @pUpd,							-- for check upd date relogin
	@sShift char(1) = @pShift,								
	@sLineGrp nvarchar(10) = @pLineGrp,					-- 二次授權時檢查LINEGRP
	@sCompNo INT = @pCompNo,							-- 二次授權時檢查COMPNO
	@sAuth	char(1) = @pAuth;
	
		
---- For dbml
DECLARE @ResultSet AS TABLE (
	wResult INT
	,wUpdateUserRid BIGINT
	,wCheckField VARCHAR(20)
	,wOperator CHAR(1)
	,wValue	NVARCHAR(20)
	,wEventType VARCHAR(10)
	);
--Select * from @ResultSet

CREATE TABLE #InputData(
	wFunctionCd		varchar(40),
	wActionCode	 varchar(64),
	wUserDefActionCode	varchar(64),
	wActionType varchar(15),
	wUpd	datetime2,
	wShift	char(1),
	wLineGrp nvarchar(10),
	wCompNo int,
	wAuth	char(1)	
);

INSERT INTO #InputData
(
    wFunctionCd,
    wActionCode,
    wUserDefActionCode,
    wActionType,
    wUpd,
    wShift,
    wLineGrp,
    wCompNo,
    wAuth
)
SELECT 
@sFunctionCd AS wFunctionCd,
@sActionCode AS wActionCode,
@sUserDefActionCode AS wUserDefActionCode,
@sActionType AS wActionType,
@sUpd AS wUpd,
@sShift AS wShift,
@sLineGrp AS wLineGrp,
@sCompNo AS wCompNo,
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

DECLARE @sResult INT = 0, @sUpdateUserRid VARCHAR(15) = ''

-- Check usr exist-----------------------------------------------------
SELECT @sResult = CASE WHEN Count(*) = 0 THEN 1 ELSE 0 END
FROM RollsMary.dbo.mUsr usr
INNER JOIN #InputData AS indata
	ON usr.wActionCode = indata.wActionCode


-- Check Password-----------------------------------------------------
IF @sResult = 0
	AND (
		SELECT isnull(wUserDefActionCode, '')
		FROM #InputData
		) != ''
BEGIN
	SELECT @sResult = CASE WHEN Count(*) = 0 THEN 7 ELSE 0 END
	FROM RollsMary.dbo.mUsr usr
	INNER JOIN #InputData AS indata
		ON usr.wActionCode = indata.wActionCode
		AND usr.wUserDefActionCode = indata.wUserDefActionCode
	WHERE
    	usr.wStatus = 'ACTIVE'
    AND
    	ISNULL(usr.wTerminationDate, '19900101') <= dbo.fnUTC8Now()
END

-- Check Right-----------------------------------------------------
IF @sResult = 0
BEGIN
	SELECT mrf.wRoleRid
		,usr.wRoleCd
		,usr.RowID AS wUpdateUserRid
		,mrf.wFunctionCd
		,mrf.wActionType
		,CASE WHEN mf.wStatus = 'A'
				AND mrf.wStatus = 'A' THEN 'A' ELSE 'T' END AS wStatus
		,usr.wStatus AS wUsrStatus
		,CASE WHEN isnull(usr.wACExpiryDate, dateadd(year, 1, getutcdate())) <= dateadd(hour, 8, getutcdate()) THEN 'Y' ELSE 'N' END AS wACExpiry
		,indata.wCompNo
		,indata.wLineGrp
		,indata.wUpd
		,indata.wShift
		,wShiftDate = es.wDate
	INTO #ResultData
	FROM RollsMary.dbo.mUsr usr
	INNER JOIN #InputData AS indata
		ON usr.wActionCode = indata.wActionCode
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
		AND wComplete = 0
	WHERE
    	usr.wStatus = 'ACTIVE'
    AND
    	ISNULL(usr.wTerminationDate, '19900101') <= dbo.fnUTC8Now()
    
	SELECT @sUpdateUserRid = wUpdateUserRid FROM #ResultData	

	SELECT @sResult = CASE WHEN Count(*) = 0 THEN 5 ELSE 0 END
	FROM #ResultData

	IF @sResult = 0
	BEGIN
		-- Check right-----------------------------------------------------
		SELECT @sResult = CASE 
		WHEN wUsrStatus != 'ACTIVE' THEN 3 
		WHEN wACExpiry = 'Y' THEN 4 
		WHEN wStatus = 'T' THEN 2 
		WHEN wStatus = 'A' THEN 0 END
		FROM #ResultData

		--SELECT @sResult AS wResult,* FROM #ResultData
	END
END

-- Check Auth Right-----------------------------------------------------
IF @sResult = 0
	AND (
		SELECT wAuth
		FROM #InputData
		) = 'Y'
BEGIN

	SELECT @sResult = CASE WHEN Count(*) = 0 THEN 2 ELSE 0 END
	FROM RollsMary.dbo.eShiftAuth sa
	INNER JOIN #ResultData AS rd
		ON sa.wAuthCompNo = rd.wCompNo
			AND (sa.wShift = rd.wShift OR sa.wShift = 4)
			AND sa.wLineGrp = rd.wLineGrp
			AND sa.wUserRID = rd.wUpdateUserRid
			AND sa.wDate = convert(DATE, rd.wShiftDate)
END

--SELECT @sResult as wResult, @sUpdateUserRid as wUpdateUserRid 
Insert into @ResultSet (wResult,wUpdateUserRid) values (@sResult,isnull(@sUpdateUserRid,''))

IF (@sResult = 0)
BEGIN
	INSERT 	INTO @ResultSet
	SELECT null as wResult,null as wUpdateUserRid,wCheckField,wOperator,wValue,wEventType
	FROM RollsMary.dbo.mFunctionEvent
	WHERE wFunctionCd = @sFunctionCd AND wActionType = @sActionType AND wStatus = 'A'
END

	Select 
	wResult AS Result,
	wUpdateUserRid AS UpdateUserRid,
	wCheckField AS CheckField,
	wOperator AS Operator,
	wValue AS FuncValue, -- result col name changed to avoid reserved words 
	wEventType AS EventType
	from @ResultSet


	DECLARE	@SpParam AS NVARCHAR(MAX) = ''

	SET @SpParam = CONCAT(
			'@pFunctionCd=', @sFunctionCd, ', ',
			'@pActionCode', @sActionCode, ', ',
			'@pUserDefActionCode', @sUserDefActionCode, ', ',
			'@pActionType', @sActionType, ', ',
			'@pUpd', @sUpd, ', ',
			'@pShift', @sShift, ', ',
			'@pLineGrp', @sLineGrp, ', ',
			'@pCompNo', @sCompNo, ', ',
			'@pAuth', @sAuth, ', ',
			CHAR(10), Char(13), '----------------------------------', CHAR(10), Char(13));

	SET @SpParam = @SpParam + (SELECT * FROM @ResultSet FOR XML AUTO);

	INSERT INTO [SUNERP_Log].[dbo].[SpLog]
			   ([CrtTimestamp]
			   ,[NounceToken]
			   ,[SpName]
			   ,[SpParam]
			   ,[TestMode])
		 VALUES
			   (dbo.fnUTC8Now()
			   ,''
			   ,'GetCheckActionCode'
			   ,@SpParam
			   ,0)


IF OBJECT_ID('tempdb..#tempinputdata') IS NOT NULL
	DROP TABLE #tempinputdata

IF OBJECT_ID('tempdb..#InputData') IS NOT NULL
	DROP TABLE #InputData

IF OBJECT_ID('tempdb..#ResultData') IS NOT NULL
	DROP TABLE #ResultData

END
GO
