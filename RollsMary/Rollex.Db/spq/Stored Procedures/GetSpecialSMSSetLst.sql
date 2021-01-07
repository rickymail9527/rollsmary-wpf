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
	
	WITH	cteTelLst
			  AS (
				   SELECT
					msss.wSMSGrp,
					STUFF((
							SELECT
								',' + ( '+' + eust2.wDialCode + '-' + eust2.wTel )
							FROM
								dbo.eUsrSMSTel AS eust2
							WHERE
								msss.wSMSGrp = eust2.wSMSGrp
						  FOR
							XML	PATH('')
						  ), 1, 1, '') AS wTelLst
				   FROM
					dbo.mSpecialSMSSet AS msss
					LEFT JOIN dbo.eUsrSMSTel AS eust ON eust.wSMSGrp = msss.wSMSGrp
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
					--LEFT JOIN dbo.eUsrSMSTel AS eust ON eust.wSMSGrp = msss.wSMSGrp
				   WHERE
					( ISNULL(@pSMSGrp, '') = ''
					  OR msss.wSMSGrp = @pSMSGrp )
					AND ( ISNULL(@pDesc, '') = ''
						  OR msss.wDesc = @pDesc )
					--AND ( ISNULL(@pDialCode, '') = ''
					--	  OR eust.wDialCode = @pDialCode )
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