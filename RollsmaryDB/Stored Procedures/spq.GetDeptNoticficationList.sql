SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*** 部門通知清單 ***/
CREATE PROCEDURE [spq].[GetDeptNoticficationList]
	(
	  @pFmDeptRid BIGINT = 0,
	  @pToDeptRid BIGINT = 0,
	  @pStatus CHAR(1) = '',
	  @pCompNo INT = 0,
	  @pToCompNo INT = 0,
	  @pSort VARCHAR(20) = '',
	  @pPageNum INT,
	  @pPageSize INT
	)
AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE
			@sFmDeptRid BIGINT = @pFmDeptRid,
			@sToDeptRid BIGINT = @pToDeptRid,
			@sStatus CHAR(1) = @pStatus,
			@sCompNo INT = @pCompNo;

		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		IF @pPageSize <= 0
			SET @pPageSize = 10;

		WITH	cteAllDeptNotification AS (
				SELECT RowID, wCompNo, wUpdDt, wFunctionCd, wToCompNo, wAgentCodeIn, wRefNo, wRefRid, wRefTable, wFmDeptRid,
				wToDeptRid, wStatus, wData, wCurDateTime, wUpdBy, wCreateBy
				FROM dbo.eDeptNotification AS edn WITH (nolock)
				UNION ALL
				SELECT RowID, wCompNo, wUpdDt, wFunctionCd, wToCompNo, wAgentCodeIn, wRefNo, wRefRid, wRefTable, wFmDeptRid,
				wToDeptRid, wStatus, wData, wCurDateTime, wUpdBy, wCreateBy 
				FROM arch.vwDeptNotification AS vdn WITH (nolock)
			),cteData
				  AS (
					   SELECT
						edn.RowID,
						edn.wFunctionCd,
						edn.wCompNo,
						edn.wToCompNo,
						edn.wAgentCodeIn,
						edn.wRefNo,
						edn.wRefRid,
						edn.wRefTable,
						edn.wFmDeptRid,
						md.wCName AS wFmDeptCName,
						edn.wToDeptRid,
						md2.wCName AS wToDeptCName,
						edn.wStatus,
						edn.wData,
						edn.wCurDateTime,
						edn.wUpdDt,
						edn.wUpdBy,
						edn.wCreateBy,
						mu.wCName AS wCreateByCName,
						ma.wAgentCode AS wAgentCode,
						ma.wCName AS wAgentCName,
						ma.wEName AS wAgentEName,
						ma.wAgentCode_Display AS wAgentCode_Display
					   FROM
						cteAllDeptNotification AS edn
						INNER JOIN dbo.mAgent AS ma
						ON ma.wAgentCodeIn = edn.wAgentCodeIn
						LEFT JOIN dbo.mDepartment AS md
						ON md.RowID = edn.wFmDeptRid
						LEFT JOIN dbo.mDepartment AS md2
						ON md2.RowID = edn.wToDeptRid
						LEFT JOIN dbo.mUsr AS mu
						ON edn.wCreateBy = mu.RowID
					   WHERE
						( edn.wFmDeptRid = @sFmDeptRid
						  OR @sFmDeptRid = 0 )
						AND ( edn.wToDeptRid = @sToDeptRid
							  OR @sToDeptRid = 0 )
						AND ( edn.wStatus = @sStatus
							  OR ISNULL(@sStatus, '') = '' )
						AND ( edn.wCompNo = @pCompNo
							  OR @pCompNo = 0 )
						AND ( edn.wToCompNo LIKE '%' + CAST(@pToCompNo AS VARCHAR(100)) + '%'
							  OR @pToCompNo = 0 )
					 ),
				cteCnt
				  AS (
					   SELECT
						COUNT(*) AS wCnt
					   FROM
						cteData cd
					 )
			SELECT
				*
			FROM
				cteData cd,
				cteCnt cc
			ORDER BY
				cd.wUpdDt DESC
				OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
	END;



GO
