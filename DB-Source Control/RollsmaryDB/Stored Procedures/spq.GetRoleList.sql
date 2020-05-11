SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleList]
(
/*
   2019-12-12,OP#35774,權限加停用,加wStatus字段
*/
	@pUserGrp       AS varchar(50),
	@pTitle			AS nvarchar(50),
	@pUserLineGrp	AS NVARCHAR(10) = '',

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int,

	@pNRowID	    AS bigint,
	@pMsg			AS varchar(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
			
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
			 
	SET @pMsg = 'OK';
	SET @pTitle = ISNULL(@pTitle, '');
	SET @pUserGrp = ISNULL(@pUserGrp, '');
	SET @pNRowID = ISNULL(@pNRowID, 0);
	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'ROLE_LST')
    END;
	WITH cteView 
	AS
	(
		SELECT  r.RowID AS wRoleRid, r.wCompNo, r.wCageCodeIn, r.wRoleCd, r.wTitle, r.wLineGrp, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt,
				c.wCName AS wCompCName, c.wEName AS wCompEName, c.wSortSeq AS wCompSeq, c.wUserGrp,
				p.wCName AS wUpdCName, p.wName AS wUpdEName , r.wStatus
		From mRole r
		LEFT JOIN mCompany c on c.wCompNo = r.wCompNo
		LEFT JOIN mUsr p on p.RowId = r.wUpdBy
		WHERE r.wLineGrp = @pUserLineGrp
	),tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wRoleCd ASC) AS wRowNum
			,wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wCompCName, wCompEName, wCompSeq, wUserGrp, wUpdCName, wUpdEName
			, wStatus, wUserCount = CASE WHEN wStatus = 'T' THEN NULL ELSE (SELECT COUNT(1) FROM mUsr WHERE wRoleCd = v.wRoleCd AND wStatus = 'ACTIVE') END
		FROM cteView v
		WHERE (wUserGrp = @pUserGrp OR @pUserGrp = '')
			  AND (wTitle LIKE '%'+ @pTitle +'%' OR @pTitle = '')
			  AND (wRoleRid = @pNRowID OR @pNRowID <= 0)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
		
	SELECT wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wCompCName, wCompEName, wCompSeq, wUserGrp, wUpdCName, wUpdEName,wStatus, wUserCount, wRecordCount
		FROM tResult,tCount
		ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1  
		  CASE WHEN CHARINDEX('|wRoleCd_DESC|',@pSort) = 1
		  THEN wRoleCd
		  END DESC,
		  CASE WHEN CHARINDEX('|wRoleCd|',@pSort)  = 1
		  THEN wRoleCd
		  END,
		  CASE WHEN CHARINDEX('|wTitle_DESC|',@pSort)  = 1
		  THEN wTitle
		  END DESC,
		  CASE WHEN CHARINDEX('|wTitle|',@pSort)  = 1
		  THEN wTitle
		  END,
		  CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  = 1
		  THEN wUpdDt
		  END DESC,
		  CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  = 1
		  THEN wUpdDt
		  END,--More than one
		   CASE WHEN CHARINDEX('|wRoleCd_DESC|',@pSort) > 1
		  THEN wRoleCd
		  END DESC,
		  CASE WHEN CHARINDEX('|wRoleCd|',@pSort) > 1
		  THEN wRoleCd
		  END,
		  CASE WHEN CHARINDEX('|wTitle_DESC|',@pSort)  > 1
		  THEN wTitle
		  END DESC,
		  CASE WHEN CHARINDEX('|wTitle|',@pSort)  > 1
		  THEN wTitle
		  END,
		  CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  > 1
		  THEN wUpdDt
		  END DESC,
		  CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  > 1
		  THEN wUpdDt
		  END

		OFFSET (@pPageNum -1) *@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();

	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
