SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceCustList]
(
	@pCustName   NVARCHAR(50),
	@pCustType   VARCHAR(20)
)
AS
BEGIN
	DECLARE
		@sCustName  NVARCHAR(50) = @pCustName,
		@sCustType   VARCHAR(20) = @pCustType;

	  /*
	
		DECLARE @sResult TABLE (
			CustName      NVARCHAR(50), 
			Sex           CHAR(1), 
			BirthDate     DATE, 
			Nationality   VARCHAR(3),
			CustType      VARCHAR(20), 
		)
	--*/
 IF @sCustType = 'CUST'
	BEGIN
	    SELECT 
		c.CustName,
		c.Sex,
		c.BirthDate,
		c.Nationality,
		'CUST' AS CustType
		FROM dbo.Customer AS c
		WHERE (@sCustName = '' OR (@sCustName<>'' AND c.CustName LIKE +'%' + @sCustName+'%'))
		AND c.RecStatus = 'A'
	END
 ELSE IF @sCustType = 'AUTH'
     BEGIN
	    SELECT 
		ma.wCName AS CustName,
		ma.wSex   AS Sex,
		ma.wBirthDate AS BirthDate,
	    ma.wNationality AS Nationality,
		'AUTH' AS CustType
		FROM RollsMary.dbo.mAgent AS ma
		WHERE (@sCustName = '' OR (@sCustName<>'' AND ma.wCName LIKE +'%' + @sCustName+'%'))
		AND ma.wStatus = 'A'
		AND ma.wAgentType = 'AUTH'
	 END
END
GO
