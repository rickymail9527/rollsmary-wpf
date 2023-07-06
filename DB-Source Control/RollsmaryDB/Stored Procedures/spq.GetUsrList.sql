SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrList] (
/*
	版面：用戶管理
	EXEC [spq].[GetUsrList] '',NULL,'','','','','',1,20,-1,''
*/
	@pLineGrp NVARCHAR(10),
	@pUserGrp AS VARCHAR(50),
	@pUsrId AS VARCHAR(15),
	@pCName AS NVARCHAR(30),
	@pRoleCd AS VARCHAR(15),
	@pDept AS VARCHAR(15),
	@pSort AS VARCHAR(20),
	@pPageNum AS INT,
	@pPageSize AS INT,
	@pRowID AS BIGINT,
	@pStatus  AS VARCHAR(10),
	@pMsg AS VARCHAR(100) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pMsg = 'OK';
	SET @pUsrId = ISNULL(@pUsrId, '');
	SET @pCName = ISNULL(@pCName, '');
	SET @pRoleCd = ISNULL(@pRoleCd, '');
	SET @pDept = ISNULL(@pDept, '');
	SET @pStatus = ISNULL(@pStatus, '');---



	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'USER_LST'
                        )
	END;

	WITH cteView
	AS (
		SELECT r.RowID,
			r.wCompNo,
			r.wCageCodeIn,
			r.wUsrId,
			r.wPass,
			r.wRoleCd,
			r.wTitle,
			r.wCName,
			r.wName,
			r.wEmail,
			r.wStatus,
			r.wDept,
			r.wLstLogin,
			r.wLstFailed,
			r.wFailCnt,
			r.wCrtBy,
			r.wCrtDt,
			r.wUpdBy,
			r.wUpdDt,
			r.wTerminationDate,
			r.wActionCode,
			r.wLineGrp,
			r.wSysLang,
			c.wCName AS wCompCName,
			c.wEName AS wCompEName,
			c.wSortSeq AS wCompSeq,
			c.wUserGrp,
			md.wCName AS wDeptDesc,
			p.wCName AS wUpdCName,
			p.wName AS wUpdEName,
			r.wCardActCodeCrtDt,
			r.wStaffCardActionCode,
			r.wTelExt,
			---------------------------------------------------------------------------------
			r.wADAccount,
			r.wCheckActionMode,
			r.wPrivateTelCountryCode,
			r.wPrivateTel,
			r.wIsLDAP
		FROM mUsr r
		LEFT JOIN mCompany c
			ON c.wCompNo = r.wCompNo
		--LEFT JOIN mLookUp k
		--	ON k.wCode = r.wDept
		--		AND k.wUserLineGrp = r.wLineGrp
		--		AND k.wType = 'DEPT'
		LEFT JOIN dbo.mDepartment md
			ON md.wCode = r.wDept
				AND md.wUserLineGrp = r.wLineGrp
		LEFT JOIN mUsr p
			ON p.RowId = r.wUpdBy
		),
	tResult
	AS (
		SELECT CASE @pSort WHEN 'DEFAULT' THEN ROW_NUMBER() OVER (
							ORDER BY wUsrId ASC
							) END AS wRowNum,
			RowID,
			wCompNo,
			wCageCodeIn,
			wUsrId,
			wPass,
			wRoleCd,
			wTitle,
			wCName,
			wName,
			wEmail,
			wStatus,
			wDept,
			wLstLogin,
			wLstFailed,
			wFailCnt,
			wCrtBy,
			wCrtDt,
			wUpdBy,
			wUpdDt,
			wTerminationDate,
			wActionCode,
			wLineGrp,
			wSysLang,
			wCompCName,
			wCompEName,
			wCompSeq,
			wUserGrp,
			wDeptDesc,
			wUpdCName,
			wUpdEName,
			wCardActCodeCrtDt,
			wStaffCardActionCode,
			wTelExt,
			wADAccount,-----
			wCheckActionMode,
			wPrivateTelCountryCode,-----
			wPrivateTel,-----
			wIsLDAP----
		FROM cteView cv WITH (NOLOCK)
		WHERE (
				wLineGrp = @pLineGrp
				OR @pLineGrp IS NULL
				)
			AND (
				wUserGrp = @pUserGrp
				OR @pUserGrp IS NULL
				)
			AND (
				wUsrId LIKE '%' + @pUsrId + '%'
				OR @pUsrId = ''
				)
			AND (
				wCName LIKE '%' + @pCName + '%'
				OR @pCName = ''
				)
			AND (wStatus = @pStatus-----
				OR @pStatus =''-----
				)
			AND (
				wRoleCd = @pRoleCd
				OR @pRoleCd = ''
				)
			AND (
				wDept = @pDept
				OR @pDept = ''
				OR @pDept = 'ALL'
				)
			AND (
				RowID = @pRowID
				OR @pRowID <= 0
				)
		),
	tCount
	AS (
		SELECT COUNT(*) AS wRecordCount
		FROM tResult
		)
	SELECT RowID,
		wCompNo,
		wCageCodeIn,
		wUsrId,
		wPass,
		wRoleCd,
		wTitle,
		wCName,
		wName,
		wEmail,
		wStatus,
		wDept,
		wLstLogin,
		wLstFailed,
		wFailCnt,
		wCrtBy,
		wCrtDt,
		wUpdBy,
		wUpdDt,
		wTerminationDate,
		wActionCode,
		wLineGrp,
		wSysLang,
		wCompCName,
		wCompEName,
		wCompSeq,
		wUserGrp,
		wDeptDesc,
		wUpdCName,
		wUpdEName,
		wRecordCount,
		wCardActCodeCrtDt,
		wStaffCardActionCode,
		wTelExt,
		wADAccount,-----
		wCheckActionMode,
		wPrivateTelCountryCode,-----
		wPrivateTel,-----
		wIsLDAP----

	FROM tResult,
		tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)

	ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1 
    CASE WHEN CHARINDEX('|wUsrId_DESC|',@pSort) = 1
	THEN wUsrId
    END DESC,
	CASE WHEN CHARINDEX('|wUsrId|',@pSort) = 1
	THEN wUsrId
	END,
	CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) = 1
	THEN wCName
    END DESC,
	CASE WHEN CHARINDEX('|wCName|',@pSort) = 1
	THEN wCName
	END,
	CASE WHEN CHARINDEX('|wDeptDesc_DESC|',@pSort) = 1
	THEN wDeptDesc
    END DESC,
	CASE WHEN CHARINDEX('|wDeptDesc|',@pSort) = 1
	THEN wDeptDesc
	END,
	CASE WHEN CHARINDEX('|wLstLogin_DESC|',@pSort) = 1
	THEN wLstLogin
    END DESC,
	CASE WHEN CHARINDEX('|wLstLogin|',@pSort) = 1
	THEN wLstLogin
	END,
	CASE WHEN CHARINDEX('|wRoleCd_DESC|',@pSort) = 1
	THEN wRoleCd
    END DESC,
	CASE WHEN CHARINDEX('|wRoleCd|',@pSort) = 1
	THEN wRoleCd
	END,
	CASE WHEN CHARINDEX('|wStatus_DESC|',@pSort) = 1
	THEN wStatus
    END DESC,
	CASE WHEN CHARINDEX('|wStatus|',@pSort) = 1
	THEN wStatus
	END,
	CASE WHEN CHARINDEX('|wTerminationDate_DESC|',@pSort) = 1
	THEN wTerminationDate
    END DESC,
	CASE WHEN CHARINDEX('|wTerminationDate|',@pSort) = 1
	THEN wTerminationDate
	END,
	------------------------------------------------------------------------
	CASE WHEN CHARINDEX('|wADAccount_DESC|',@pSort) = 1
	THEN wADAccount
    END DESC,
	CASE WHEN CHARINDEX('|wADAccount|',@pSort) = 1
	THEN wADAccount
	END,

	CASE WHEN CHARINDEX('|wCheckActionMode_DESC|',@pSort) = 1
	THEN wCheckActionMode
    END DESC,
	CASE WHEN CHARINDEX('|wCheckActionMode|',@pSort) = 1
	THEN wCheckActionMode
	END,

	CASE WHEN CHARINDEX('|wPrivateTelCountryCode_DESC|',@pSort) = 1
	THEN wPrivateTelCountryCode
    END DESC,
	CASE WHEN CHARINDEX('|wPrivateTelCountryCode|',@pSort) = 1
	THEN wPrivateTelCountryCode
	END,

	CASE WHEN CHARINDEX('|wPrivateTel_DESC|',@pSort) = 1
	THEN wPrivateTel
    END DESC,
	CASE WHEN CHARINDEX('|wPrivateTel|',@pSort) = 1
	THEN wPrivateTel
	END,

	CASE WHEN CHARINDEX('|wwIsLDAP_DESC|',@pSort) = 1
	THEN wIsLDAP
    END DESC,
	CASE WHEN CHARINDEX('|wwIsLDAP|',@pSort) = 1
	THEN wIsLDAP
	-------------------------------------------------------------------
	END,--More than one
	CASE WHEN CHARINDEX('|wUsrId_DESC|',@pSort) > 1
	THEN wUsrId
    END DESC,
	CASE WHEN CHARINDEX('|wUsrId|',@pSort) > 1
	THEN wUsrId
	END,
	CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) > 1
	THEN wCName
    END DESC,
	CASE WHEN CHARINDEX('|wCName|',@pSort) > 1
	THEN wCName
	END,
	CASE WHEN CHARINDEX('|wDeptDesc_DESC|',@pSort) > 1
	THEN wDeptDesc
    END DESC,
	CASE WHEN CHARINDEX('|wDeptDesc|',@pSort) > 1
	THEN wDeptDesc
	END,
	CASE WHEN CHARINDEX('|wLstLogin_DESC|',@pSort) > 1
	THEN wLstLogin
    END DESC,
	CASE WHEN CHARINDEX('|wLstLogin|',@pSort) > 1
	THEN wLstLogin
	END,
	CASE WHEN CHARINDEX('|wRoleCd_DESC|',@pSort) > 1
	THEN wRoleCd
    END DESC,
	CASE WHEN CHARINDEX('|wRoleCd|',@pSort) > 1
	THEN wRoleCd
	END,
	CASE WHEN CHARINDEX('|wStatus_DESC|',@pSort) > 1
	THEN wStatus
    END DESC,
	CASE WHEN CHARINDEX('|wStatus|',@pSort) > 1
	THEN wStatus
	END,
	CASE WHEN CHARINDEX('|wTerminationDate_DESC|',@pSort) > 1
	THEN wTerminationDate
    END DESC,
	CASE WHEN CHARINDEX('|wTerminationDate|',@pSort) > 1
	THEN wTerminationDate
	END ,
	---------------------------------------------------------------------------------------------------
	
	CASE WHEN CHARINDEX('|wADAccount_DESC|',@pSort) > 1
	THEN wADAccount
    END DESC,
	CASE WHEN CHARINDEX('|wADAccount|',@pSort) > 1
	THEN wADAccount
	END,

	CASE WHEN CHARINDEX('|wCheckActionMode_DESC|',@pSort) > 1
	THEN wCheckActionMode
    END DESC,
	CASE WHEN CHARINDEX('|wCheckActionMode|',@pSort) > 1
	THEN wCheckActionMode
	END,

	CASE WHEN CHARINDEX('|wPrivateTelCountryCode_DESC|',@pSort) > 1
	THEN wPrivateTelCountryCode
    END DESC,
	CASE WHEN CHARINDEX('|wPrivateTelCountryCode|',@pSort) > 1
	THEN wPrivateTelCountryCode
	END,

	CASE WHEN CHARINDEX('|wPrivateTel_DESC|',@pSort) > 1
	THEN wPrivateTel
    END DESC,
	CASE WHEN CHARINDEX('|wPrivateTel|',@pSort) > 1
	THEN wPrivateTel
	END,

	CASE WHEN CHARINDEX('|wwIsLDAP_DESC|',@pSort) > 1
	THEN wIsLDAP
    END DESC,
	CASE WHEN CHARINDEX('|wwIsLDAP|',@pSort) > 1
	THEN wIsLDAP
	END


	OFFSET(@pPageNum - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END TRY

BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000),
		@ErrSeverity AS INT,
		@dRtnCode AS INT;

	SELECT @ErrMsg = ERROR_MESSAGE(),
		@ErrSeverity = ERROR_SEVERITY();

	--EXEC [spa].[WriteErrorLog]
	----(
	--	@pMainCompNo	= NULL,
	--	@pCompNo		= NULL,
	--	@pLogCode		='[spq].[spqUsrList]',  -- Name of stored procedure or predined event code
	--	@pLogInfo		= @ErrMsg, -- User define log message
	--	@pRtnCode		= @dRtnCode OUTPUT,
	--	@pErrMsg		= @ErrMsg OUTPUT;
	----)
	RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
END CATCH
GO
