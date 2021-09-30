SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardApplication_ByCardCodeIn]
    @pCardCodeIn	  VARCHAR(14),
    @pApplicationType CHAR(1) = '',
    @pStatus		  CHAR(1) = ''
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllACA AS
    (
	   SELECT eaca.RowID,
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
	   WHERE eaca.wCardCodeIn = @pCardCodeIn
		    AND (	  @pApplicationType = ''
				  OR eaca.wApplicationType = @pApplicationType
			   )
		    AND (	  @pStatus = ''
				  OR eaca.wStatus = @pStatus
			   )
	   UNION ALL
	   SELECT vaca.RowID,
			vaca.wCompNo,
			vaca.wFormNo,
			vaca.wAgentCodeIn,
			vaca.wAgentCode,
			vaca.wAgentCode_Old,
			vaca.wMainCardCodeIn,
			vaca.wCardCodeIn,
			vaca.wCardNo,
			vaca.wCName_First,
			vaca.wCName_Last,
			vaca.wEName_First,
			vaca.wEName_Last,
			vaca.wNameOnCard,
			vaca.wGender,
			vaca.wBirthDay,
			vaca.wTelCountryCode,
			vaca.wTelNo,
			vaca.wCreditAmt,
			vaca.wCardCollection,
			vaca.wIdNo,
			vaca.wRemark,
			vaca.wStatus,
			vaca.wApplicationType,
			vaca.wCurDateTime,
			vaca.wUpdBy,
			vaca.wUpdDt
	   FROM arch.vwAgentCardApplication AS vaca
	   WHERE vaca.wCardCodeIn = @pCardCodeIn
		    AND (	  @pApplicationType = ''
				  OR vaca.wApplicationType = @pApplicationType
			   )
		    AND (	  @pStatus = ''
				  OR vaca.wStatus = @pStatus
			   )
    )
    SELECT
	   aca.RowID,
	   aca.wCompNo,
	   aca.wFormNo,
	   aca.wAgentCodeIn,
	   aca.wAgentCode,
	   aca.wAgentCode_Old,
	   aca.wMainCardCodeIn,
	   aca.wCardCodeIn,
	   aca.wCardNo,
	   aca.wCName_First,
	   aca.wCName_Last,
	   aca.wEName_First,
	   aca.wEName_Last,
	   aca.wNameOnCard,
	   aca.wGender,
	   aca.wBirthDay,
	   aca.wTelCountryCode,
	   aca.wTelNo,
	   aca.wCreditAmt,
	   aca.wCardCollection,
	   aca.wIdNo,
	   aca.wRemark,
	   aca.wStatus,
	   aca.wApplicationType,
	   aca.wCurDateTime,
	   aca.wUpdBy,
	   aca.wUpdDt
    FROM cteAllACA aca;
--WHERE 
--	aca.wCardCodeIn = @pCardCodeIn
--AND (@pApplicationType = '' OR aca.wApplicationType = @pApplicationType)
--AND (@pStatus = '' OR aca.wStatus = @pStatus)

END;

GO
