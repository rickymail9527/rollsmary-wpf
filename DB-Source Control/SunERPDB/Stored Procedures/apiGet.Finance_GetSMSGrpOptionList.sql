SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSMSGrpOptionList]
(
    @pSMSCode		VARCHAR(30) = '',
	@pSMSType		VARCHAR(50) = ''
	/*
	   Finance App
	   10.1 Get SMS Group Options List 訊息功能-訊息組別及項目

	   EXEC [apiGet].[Finance_GetSMSGrpOptionList]  '', ''
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	DECLARE  @sRtnLst AS TABLE
	 ( 
	    wCode		VARCHAR(30), 
		wSeqNo		SMALLINT, 
	    wTitle		NVARCHAR(50),
		wSMSType	VARCHAR(50),
		wDesc		NVARCHAR(50)
	);

	;With cteUsrSMSGroup AS 
	(
		SELECT wSMSType, wSMSGrp, wDesc
		FROM RollsMary.dbo.mUsrSMSGroup
		WHERE wDesc NOT LIKE '%?%'
		GROUP BY wSMSType,
                 wDesc,
				 wSMSGrp
	)
	INSERT INTO @sRtnLst
	(
	    wCode,
	    wSeqNo,
	    wTitle,
	    wSMSType,
	    wDesc
	)
	SELECT  mlu.wCode, 
			mlu.wSeqNo, 
			mlu.wTitle, 
			musg.wSMSType,
			musg.wDesc 
	FROM RollsMary.dbo.mLookUp mlu 
	LEFT JOIN cteUsrSMSGroup musg ON mlu.wCode = musg.wSMSGrp
	WHERE mlu.wType = 'ACCT_SMSTELTYPE' AND
		  musg.wSMSGrp <> 'SMS_GRP_TELEBET' AND
		  (mlu.wCode = @pSMSCode OR @pSMSCode IS NULL OR @pSMSCode = '') AND
		  (musg.wSMSType = @pSMSType OR @pSMSType IS NULL OR @pSMSType = '') 
	ORDER BY mlu.wSeqNo, musg.wSMSType
	
	SELECT * FROM @sRtnLst srl 
END



GO
