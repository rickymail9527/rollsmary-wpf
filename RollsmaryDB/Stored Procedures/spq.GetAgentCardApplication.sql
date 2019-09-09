SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardApplication]
    /*BTM Visa卡申請管理*/
    @pAgentCodeIn	  VARCHAR(14),
    @pHolderName	  NVARCHAR(40),
    @pStatus		  VARCHAR(1) = '',
    @pApplicationType VARCHAR(1) = '',
    @pPageSize		  INT	   = 20,
    @pPageNum		  INT	   = 1
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllACA AS
    (
	   SELECT
		  eaca.RowID,
		  eaca.wCompNo,
		  eaca.wFormNo,
		  eaca.wAgentCodeIn,
		  eaca.wAgentCode,
		  eaca.wAgentCode_Old,
		  eaca.wMainCardCodeIn,
		  eaca.wCardCodeIn,
		  eaca.wCardNo,
		  eaca.wCName_First,
		  eaca.wCName_Last,
		  eaca.wEName_First,
		  eaca.wEName_Last,
		  eaca.wNameOnCard,
		  eaca.wGender,
		  eaca.wBirthDay,
		  eaca.wTelCountryCode,
		  eaca.wTelNo,
		  eaca.wCreditAmt,
		  eaca.wCardCollection,
		  eaca.wIdNo,
		  eaca.wRemark,
		  eaca.wStatus,
		  eaca.wApplicationType,
		  eaca.wCurDateTime,
		  eaca.wUpdBy,
		  eaca.wUpdDt
	   FROM dbo.eAgentCardApplication AS eaca
	   WHERE (   eaca.wAgentCodeIn = @pAgentCodeIn
			   OR @pAgentCodeIn = ''
		    )
		    AND (	  eaca.wStatus = @pStatus
				  OR @pStatus = ''
			   )
		    AND (	  eaca.wApplicationType = @pApplicationType
				  OR @pApplicationType = ''
			   )
		    AND (	  ISNULL(@pHolderName, '') = ''
				  OR eaca.wCName_Last + eaca.wCName_First LIKE '%' + @pHolderName + '%'
			   )
	   --UNION ALL
	   --SELECT
		  --vaca.RowID,
		  --vaca.wCompNo,
		  --vaca.wFormNo,
		  --vaca.wAgentCodeIn,
		  --vaca.wAgentCode,
		  --vaca.wAgentCode_Old,
		  --vaca.wMainCardCodeIn,
		  --vaca.wCardCodeIn,
		  --vaca.wCardNo,
		  --vaca.wCName_First,
		  --vaca.wCName_Last,
		  --vaca.wEName_First,
		  --vaca.wEName_Last,
		  --vaca.wNameOnCard,
		  --vaca.wGender,
		  --vaca.wBirthDay,
		  --vaca.wTelCountryCode,
		  --vaca.wTelNo,
		  --vaca.wCreditAmt,
		  --vaca.wCardCollection,
		  --vaca.wIdNo,
		  --vaca.wRemark,
		  --vaca.wStatus,
		  --vaca.wApplicationType,
		  --vaca.wCurDateTime,
		  --vaca.wUpdBy,
		  --vaca.wUpdDt
	   --FROM arch.vwAgentCardApplication AS vaca
	   --WHERE (   vaca.wAgentCodeIn = @pAgentCodeIn
			 --  OR @pAgentCodeIn = ''
		  --  )
		  --  AND (	  vaca.wStatus = @pStatus
				--  OR @pStatus = ''
			 --  )
		  --  AND (	  vaca.wApplicationType = @pApplicationType
				--  OR @pApplicationType = ''
			 --  )
		  --  AND (	  ISNULL(@pHolderName, '') = ''
				--  OR vaca.wCName_Last + vaca.wCName_First LIKE '%' + @pHolderName + '%'
			 --  )
    ),
	    cteData AS
    (
	   SELECT
		  aca.RowID,
		  a.wAgentCode,
		  a.wAgentCodeIn,
		  a.wAgentCode_Display,
		  a.wCName AS wAgentCName,
		  aca.wCardNo,
		  aca.wCardCodeIn,
		  aca.wCName_Last,
		  aca.wCName_First,
		  aca.wEName_Last,
		  aca.wEName_First,
		  aca.wNameOnCard,
		  aca.wBirthDay,
		  aca.wIdNo,
		  aca.wTelCountryCode,
		  aca.wTelNo,
		  aca.wCreditAmt,
		  aca.wRemark,
		  aca.wUpdBy,
		  u.wCName AS wUpdCName,
		  aca.wUpdDt,
		  aca.wCurDateTime,
		  aca.wApplicationType,
		  aca.wStatus,
		  aca.wCardCollection
	   FROM cteAllACA aca
	   LEFT JOIN mAgent a ON a.wAgentCodeIn = aca.wAgentCodeIn
	   LEFT JOIN mUsr u WITH (NOLOCK) ON aca.wUpdBy = u.RowID
    --WHERE 
    --	(aca.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
    --	AND (aca.wStatus = @pStatus OR @pStatus = '')
    --	AND (aca.wApplicationType = @pApplicationType OR @pApplicationType = '')
    --	AND (ISNULL(@pHolderName,'') = '' OR aca.wCName_Last + aca.wCName_First LIKE '%' + @pHolderName + '%')
    ),
	    cteCnt AS
    (
	   SELECT COUNT(cd.RowID) AS wRecordCount FROM cteData cd
    )
    SELECT
	   cd.*,
	   wRecordCount
    FROM cteData cd,
	    cteCnt cc
    ORDER BY wCurDateTime DESC,
		   wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;

END;
GO
