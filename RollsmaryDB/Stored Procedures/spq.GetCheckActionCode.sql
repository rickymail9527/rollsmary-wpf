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


SELECT @pFunctionCd AS wFunctionCd 
	,@pActionCode AS wActionCode 
	,@pUserDefActionCode AS wUserDefActionCode 
	,@pActionType AS wActionType 
	,@pUpd AS wUpd 
	,@pShift AS wShift
	,@pLineGrp AS wLineGrp
	,@pCompNo AS wCompNo 
	,@pAuth AS wAuth
INTO #InputData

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
FROM mUsr usr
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
	FROM mUsr usr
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
	FROM mUsr usr
	INNER JOIN #InputData AS indata
		ON usr.wActionCode = indata.wActionCode
	INNER JOIN mRole AS mr
		ON usr.wRoleCd = mr.wRoleCd
	INNER JOIN mRoleFunction AS mrf
		ON mr.RowID = mrf.wRoleRid
			AND mrf.wActionType = indata.wActionType
			AND mrf.wFunctionCd = indata.wFunctionCd
	INNER JOIN mFunction AS mf
		ON mrf.wFunctionCd = mf.wFunctionCd
			AND mrf.wActionType = mf.wActionType
	INNER JOIN eCompShift es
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
	FROM eShiftAuth sa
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
	FROM mFunctionEvent
	WHERE wFunctionCd = @pFunctionCd AND wActionType = @pActionType AND wStatus = 'A'
END

Select * from @ResultSet


	DECLARE	@SpParam AS NVARCHAR(MAX) = ''

	SET @SpParam = CONCAT(
			'@pFunctionCd=', @pFunctionCd, ', ',
			'@pActionCode', @pActionCode, ', ',
			'@pUserDefActionCode', @pUserDefActionCode, ', ',
			'@pActionType', @pActionType, ', ',
			'@pUpd', @pUpd, ', ',
			'@pShift', @pShift, ', ',
			'@pLineGrp', @pLineGrp, ', ',
			'@pCompNo', @pCompNo, ', ',
			'@pAuth', @pAuth, ', ',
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

IF OBJECT_ID('tempdb..#ResultData') IS NOT NULL
	DROP TABLE #ResultData

END
GO
