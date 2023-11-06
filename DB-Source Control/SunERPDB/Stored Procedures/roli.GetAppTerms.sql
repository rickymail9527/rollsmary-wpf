SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAppTerms]
/*
	Description:
	************
	This SP is used to get the terms & conditions for RolipadV2 by TermsVer

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [roli].[GetAppTerms]	@pTermsVer = 0 , @pType = 'AGENT'
	
	*/
    -- inputs here
	@pTermsVer INT = 0, -- 0 means search for latest
	@pType VARCHAR(10) = ''

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sTermsVer INT = @pTermsVer,
	@sType VARCHAR(10) = @pType;
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		TermsVer		INT,
		CrtTimestamp	DATETIME2(7),
		RecStatus		CHAR(1),
		TermsType		VARCHAR(30),
		ParentRID		BIGINT,
		SeqNo			INT,
		InnerSeqNo		INT
	)
	--*/
	
	SELECT 
	appt.RowID,
    appt.TermsVer,
    appt.CrtTimestamp,
    appt.RecStatus,
    appt.TermsValue,
    appt.TermsType,
    appt.ParentRID,
    appt.SeqNo,
    appt.InnerSeqNo
	FROM dbo.AppTerms appt
	WHERE
	(( @sTermsVer <> 0 AND  appt.TermsVer = @sTermsVer ) 
	OR
	( @sTermsVer = 0 AND appt.RecStatus = 'A' )) -- RecStatus -> 'A' means newest Record 
    AND
	(appt.RecType = @sType)


END
GO
