SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[SUNVIP_GetTipsOptionLst]
--(	
   
--)
AS
BEGIN
	 --exec [apiGet].[SUNVIP_GetTipsOptionLst]
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(
		wType		VARCHAR(20) NOT NULL,
		wCode		NVARCHAR(50) NOT NULL,
		wName		NVARCHAR(50) NOT NULL,
		wSorting	INT NOT NULL
	);
	-- dbml
	--select * from @sRtnLst return	
	
	CREATE TABLE #sRtnLst (
		wType		VARCHAR(20) NOT NULL,
		wCode		NVARCHAR(50) NOT NULL,
		wName		NVARCHAR(50) NOT NULL,
		wSorting	INT NOT NULL
	)
    
	INSERT INTO #sRtnLst SELECT 'REGION',wCode,wTitle,wSeqNo FROM CRM.dbo.mLookUp WHERE wType = 'REGION' AND wLangCd = 'zh-tw' AND wStatus = 'A'
	INSERT INTO #sRtnLst SELECT 'PAYMENTMETHOD',wCode,wTitle,wSeqNo FROM dbo.mLookUp WHERE wType = 'VIP_PAYMETHOD' AND wActive = 'Y'
	INSERT INTO #sRtnLst SELECT 'VIP_TIPSTATUS',wCode,wTitle,wSeqNo FROM dbo.mLookUp WHERE wType = 'VIP_TIPSTATUS' AND wActive = 'Y'

	--SELECT * FROM CRM.dbo.mLookUp mlu WHERE mlu.wType = 'REGION' AND wLangCd = 'zh-tw'
	--SELECT * FROM dbo.mLookUp mlu WHERE wType = 'VIP_PAYMETHOD'
	--SELECT * FROM dbo.mCurrency mc


	SELECT * FROM #sRtnLst ORDER BY wType,wSorting
	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL 
		DROP TABLE #sRtnLst
	RETURN
END

GO
