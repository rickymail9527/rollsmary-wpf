
CREATE PROCEDURE [spq].[GetCounterLogLst]
	@pCompNo NVARCHAR(50),
	@pDate DATE,
	@pLangCd		VARCHAR(30) = 'en-GB',
	@pPageNum		INT = 1,
	@pPageSize		INT = 999
AS
	BEGIN
		SET NOCOUNT ON;

		SET @pDate = ISNULL(@pDate, GETDATE());

		WITH mUsr AS (
				SELECT 
					RowID, 
					wUsrId, 
					(CASE WHEN @pLangCd = 'en-GB' THEN mUsr.wName ELSE mUsr.wCName END) AS wUsrName 
				FROM [RollsMary].[dbo].[mUsr]
		),
		mPerson AS (
			SELECT 
				RowID,
				(CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END) AS wUsrName 
			FROM [dbo].[mPerson]
		),
		mAgent AS (
			SELECT 
				wAgentCodeIn,
				wAgentCode_Display AS wAgentCode 
			FROM [RollsMary].[dbo].[mAgent]
		),
		mComp AS (
			SELECT 
				msv.wCode AS wCompNo, 
				--(CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END) AS wCompName 
				msv.wName AS wCompName  --要服务櫃台
			FROM [RollsMary].[dbo].[mCompany] mc
			INNER JOIN [CRM].[dbo].mServiceCounter msv ON mc.wCompNo = msv.wRollexCompNo
		),
		mDept AS (
			SELECT wCode AS wDeptCd, wTitle AS wDeptName FROM [dbo].[mLookUp] WHERE wLangCd = @pLangCd AND wType = 'DEPARTMENT'
		),
		mLookUp As(
			SELECT 
				wCode, 
				wTitle
			FROM [dbo].[mLookUp]
			WHERE mLookUp.wType = 'SERVICE_COUNTER_LOG' and mLookUp.wLangCd = @pLangCd
		),
		tResult AS(
				SELECT
					eLog.RowID	AS RowID,
					mComp.wCompNo AS wCompNo,
					mComp.wCompName AS wCompName, 
					eLog.wDeptCd AS wDeptCd,
					mDept.wDeptName AS wDeptName,
					mLookUp.wCode AS wLookUpCode,
					mLookUp.wTitle AS wLookUpTitle,
					eLog.wTitle AS wTitle, 
					eLog.wContent AS wContent, 
					mUsr.RowID AS wUserRid,
					mUsr.wUsrName AS wUserName,
					eLog.wDateTime AS wEventDateTime,
					elog.wIsImportant AS wIsImportantEvent,
					elog.wIsProcessed AS wEventStatus,
					elog.wRelateAgentCodeIn AS wRelateAgentCodeIn, 
					mAgent.wAgentCode as wRelateAgentCode,
					mPerson.RowID AS wRelatePersonRid,
					mPerson.wUsrName AS wRelatePersonName,
					mcUsr.RowID AS wCrtByRid,
					mcUsr.wUsrName AS wCrtByName,
					eLog.wStatus AS wLogStatus,
					eLog.wIsClosed AS wIsClosed
				FROM [dbo].[eCounterLog] eLog
				LEFT JOIN mDept ON mDept.wDeptCd = eLog.wDeptCd
				LEFT JOIN mAgent ON mAgent.wAgentCodeIn = eLog.wRelateAgentCodeIn
				LEFT JOIN mComp ON mComp.wCompNo = eLog.wCompNo
				LEFT JOIN mUsr ON mUsr.RowID = eLog.wUserRid
				LEFT JOIN mUsr mcUsr ON mcUsr.RowID = eLog.wCrtBy
				LEFT JOIN mPerson ON mPerson.RowID = eLog.wRelatePersonRid
				LEFT JOIN mLookUp ON mLookUp.wCode = eLog.wType
				WHERE --eLog.wStatus = 'A' and 
				eLog.wCompNo = @pCompNo AND CONVERT(VARCHAR(10), eLog.wCrtDt ,120)=CONVERT(VARCHAR(10), @pDate, 120)
			),
			tCount AS(
				SELECT COUNT(1) as wRecordCount FROM tResult
			)

			SELECT tResult.*, wRecordCount FROM tResult, tCount
			ORDER BY RowID DESC
			OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY
			--OPTION  ( RECOMPILE ); 
		END;