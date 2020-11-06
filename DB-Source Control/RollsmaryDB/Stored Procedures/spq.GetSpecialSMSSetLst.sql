SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetSpecialSMSSetLst] (
	 @pSMSGrp AS VARCHAR(50),
	 @pDesc AS NVARCHAR(100),
	 --@pDialCode AS VARCHAR(5),
	 @pTel AS VARCHAR(30),
	 @pSort AS VARCHAR(20),
	 @pPageNum AS INT,
	 @pPageSize AS INT
	)
AS
	SET NOCOUNT ON;

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
		--default sorting
    
	IF @pPageSize <= 0
		SET @pPageSize = 0;
	
	WITH	cteAllUsrSMSTel 
			  AS (
				SELECT RowID, wTel, wDialCode, wSMSGrp FROM dbo.eUsrSMSTel AS eust WITH (nolock)
				WHERE eust.wStatus <>'T'
				-- UNION ALL
				-- SELECT RowID, wTel, wDialCode, wSMSGrp FROM arch.vwUsrSMSTel AS vust WITH (nolock)
				),
			cteTelLst
			  AS (
				   SELECT
					msss.wSMSGrp,
					STUFF((
							SELECT
								',' + ( '+' + eust.wDialCode + '-' + eust.wTel )
							FROM
								cteAllUsrSMSTel AS eust
							WHERE
								msss.wSMSGrp = eust.wSMSGrp
						  FOR
							XML	PATH('')
						  ), 1, 1, '') AS wTelLst
				   FROM
					dbo.mSpecialSMSSet AS msss
					LEFT JOIN cteAllUsrSMSTel AS eust ON eust.wSMSGrp = msss.wSMSGrp
				   GROUP BY
					msss.wSMSGrp
				 ),
			cteData
			  AS (
				   SELECT
					msss.RowID,
					msss.wSMSType,
					msss.wSMSGrp,
					msss.wUserType,
					msss.wStatus,
					msss.wSeq,
					msss.wDesc,
					ctl.wTelLst
				   FROM
					dbo.mSpecialSMSSet AS msss
					LEFT JOIN cteTelLst AS ctl ON ctl.wSMSGrp = msss.wSMSGrp
				   WHERE
					msss.wStatus = 'A'
					AND ( ISNULL(@pSMSGrp, '') = ''
						  OR msss.wSMSGrp = @pSMSGrp )
					AND ( ISNULL(@pDesc, '') = ''
						  OR msss.wDesc LIKE '%' + @pDesc+ '%' )
					AND ( ISNULL(@pTel, '') = ''
						  OR ctl.wTelLst LIKE '%' + @pTel + '%' )
				 ),
			cteCnt
			  AS (
				   SELECT
					COUNT(cd.RowID) AS wRecordCount
				   FROM
					cteData cd
				 )
		SELECT
			*
		FROM
			cteData cd,
			cteCnt cc
		ORDER BY
			cd.wSeq
			OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;

GO
