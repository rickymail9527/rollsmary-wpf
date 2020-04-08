SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** 對話Log功能 ****/
CREATE PROCEDURE [spq].[GetDeptCommunicationList]
	(
	  @pFunctionCd VARCHAR(50) = '',
	  @pRefRid BIGINT = 0,
	  @pStatus CHAR(1) = '',
	  @pCompNo INT = 0,
	  @pSort VARCHAR(20) = '',
	  @pPageNum INT,
	  @pPageSize INT
	)
AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE
			@sStatus CHAR(1) = @pStatus,
			@sCompNo INT = @pCompNo;

		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		IF @pPageSize <= 0
			SET @pPageSize = 10;

		WITH	cteAllDeptCommunication AS (
					SELECT RowID, wFunctionCd, wCompNo, wAgentCodeIn, wRefNo, wRefRid, wRefTable, wFmDeptRid, wToDeptRid, wStatus,
					wData, wCurDateTime, wUpdDt, wUpdBy, wCreateBy
					FROM dbo.eDeptCommunication AS edc WITH (nolock)
					UNION ALL
					SELECT RowID, wFunctionCd, wCompNo, wAgentCodeIn, wRefNo, wRefRid, wRefTable, wFmDeptRid, wToDeptRid, wStatus,
					wData, wCurDateTime, wUpdDt, wUpdBy, wCreateBy 
					FROM arch.vwDeptCommunication AS vdc WITH (nolock)
				),cteData
				  AS (
					   SELECT
						edn.RowID,
						edn.wFunctionCd,
						edn.wCompNo,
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
						cteAllDeptCommunication AS edn
						LEFT JOIN dbo.mAgent AS ma
						ON ma.wAgentCodeIn = edn.wAgentCodeIn
						LEFT JOIN dbo.mDepartment AS md
						ON md.RowID = edn.wFmDeptRid
						LEFT JOIN dbo.mDepartment AS md2
						ON md2.RowID = edn.wToDeptRid
						LEFT JOIN dbo.mUsr AS mu
						ON edn.wCreateBy = mu.RowID
					   WHERE
						( edn.wFunctionCd = @pFunctionCd
						  OR @pFunctionCd = '' )
						AND ( edn.wRefRid = @pRefRid
							  OR @pRefRid = 0 )
						AND ( edn.wStatus = @sStatus
							  OR ISNULL(@sStatus, '') = '' )
						AND ( edn.wCompNo = @pCompNo
							  OR @pCompNo = 0 )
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
