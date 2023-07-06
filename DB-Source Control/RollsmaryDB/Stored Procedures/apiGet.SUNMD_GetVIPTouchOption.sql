SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--USE [RollsMary]
--GO
--/****** Object:  StoredProcedure [apiGet].[SUNMD_GetCurActiveRollTranV2]    Script Date: 26/6/2018 12:15:28 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

CREATE PROCEDURE  [apiGet].[SUNMD_GetVIPTouchOption] 
	



AS
BEGIN
	SET NOCOUNT ON

	/*
	exec [apiGet].[SUNMD_GetVIPTouchOption] 
	*/
	----DBML
	/*
	DECLARE @rtn TABLE (
		wType VARCHAR(14),
			wCode VARCHAR(14),
			wTitle NVARCHAR(30),
			wSeqNo INT,
			wParentCode VARCHAR(14)
		
	

		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/
	
	CREATE TABLE #sResult (
			wType VARCHAR(14),
			wCode VARCHAR(14),
			wTitle NVARCHAR(30),
			wSeqNo INT,
			wParentCode VARCHAR(14)
	);

	INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT 'COMP', CAST(wCompNo AS varchar(10)), wCName, wSortSeq, '' 
	FROM dbo.mCompany where wStatus ='A' ORDER BY wSortSeq

	INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT wType, wCode, wTitle, wSeqNo, ISNULL(wParentCode,'')
	FROM crm.dbo.mLookUp mlu WHERE mlu.wType = 'REGION' AND wLangCd = 'zh-tw' ORDER BY wSeqNo

	INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT wType, wCode, wTitle, wSeqNo, ISNULL(wParentCode,'')
	FROM crm.dbo.mLookUp mlu WHERE mlu.wType = 'LOCATION' AND wLangCd = 'zh-tw' ORDER BY wSeqNo
	
	INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT wType, wCode, wTitle, wSeqNo, ISNULL(wParentCode,'')
	FROM dbo.mLookUp 
	WHERE (wType = 'TOUCH_TYPE' OR wType ='Serv_Catgy' OR wType ='Serv_SubCatgy' 
		OR wType ='WORK_TYPE' OR wType ='BREAK_TYPE' OR wType ='LOCATIONTYPE' OR wType ='FLOOR_STATUS'
		OR wType ='NON_JOB_TYPE'
		)
	 AND wActive ='Y' ORDER BY wType, wSeqNo

	 INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT 'ACCT_AUTHTYPE', lui.RecCode, lui.Title, lui.SeqNo, ''
	FROM SUNERP.dbo.LookUpItem AS lui
	WHERE lui.RecType = 'VIPINTOUCH_AUTHTYPE' AND lui.RecCode NOT IN ('FAMILY','PERSONAL')
	 AND lui.RecStatus ='A' ORDER BY RecType, lui.SeqNo

	INSERT INTO #sResult(wType, wCode, wTitle, wSeqNo, wParentCode)
	SELECT wType, wTitle, wDescr, wSeqNo, ISNULL(wParentCode,'')
	FROM dbo.mLookUp WHERE (wType = 'TOUCH_STATUS' OR wType = 'Serv_Status') AND wActive ='Y' ORDER BY wSeqNo

	SELECT * FROM #sResult ORDER BY wType, wSeqNo

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult



		


			
END

GO
