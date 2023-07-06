SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentTripDtlByTran_Offline] (
	@pTranNo VARCHAR(14),
	@pCustWinLossTranRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @rtn TABLE (
		wTripRid				BIGINT,
		wTripTitle				NVARCHAR(30),
		wType					VARCHAR(10),
		wTripType				VARCHAR(10),
		wTripRemark				NVARCHAR(200),
		wTripDay				INT,
		wStartDateTime			DATETIME2(7),
		wEndDateTime			DATETIME2(7),
		wAgentType				VARCHAR(15),
		wContactRemark			NVARCHAR(3800),
		wOnSiteRemark			NVARCHAR(3800),
		wMDContactNotesRowID	BIGINT,
		--wPlaceNotifyTranRid		BIGINT,  -- #38855 場面V2 - 客戶接觸版面 删除,不需要了20171031 
		wServiceChoiceOption	NVARCHAR(400),
		wMeetUpReasonOption		NVARCHAR(400),
		wReferralFollowOption	NVARCHAR(400)
	)
	-- SELECT * FROM @rtn r RETURN
	

	;WITH cteServiceChoice AS (
		SELECT 
			emcn2.wRollTranNo,
			STUFF(
				(SELECT 
					mlu.wTitle + ';'
				FROM RollsMary.dbo.eMDContactNotes emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl emcnd
					ON emcnd.wMDContactNotesRid = emcn.RowID
				INNER JOIN RollsMary.dbo.mLookUp mlu
					ON mlu.wType = 'MD_SERCOUNTER'
					AND mlu.wCode = emcnd.wOption
				WHERE emcn.wRollTranNo = @pTranNo
					AND emcnd.wCategory = 'MD_SERCOUNTER'
					AND emcnd.wValue = 'Y'
				FOR XML PATH (''))
				, 1, 0, '')  AS wServiceChoiceOption
		FROM RollsMary.dbo.eMDContactNotes emcn2
		WHERE emcn2.wRollTranNo = @pTranNo
	), cteMeetUpReason AS (
		SELECT 
			emcn2.wRollTranNo,
			STUFF(
				(SELECT 
					mlu.wTitle + ';'
				FROM RollsMary.dbo.eMDContactNotes emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl emcnd
					ON emcnd.wMDContactNotesRid = emcn.RowID
				INNER JOIN RollsMary.dbo.mLookUp mlu
					ON mlu.wType = 'MD_VISFATOR'
					AND mlu.wCode = emcnd.wOption
				WHERE emcn.wRollTranNo = @pTranNo
					AND emcnd.wCategory = 'MD_VISFATOR'
					AND emcnd.wValue = 'Y'
				FOR XML PATH (''))
				, 1, 0, '')  AS wMeetUpReasonOption
		FROM RollsMary.dbo.eMDContactNotes emcn2
		WHERE emcn2.wRollTranNo = @pTranNo
	), cteReferralFollow AS (
		SELECT 
			emcn2.wRollTranNo,
			STUFF(
				(SELECT 
					mlu.wTitle + ';'
				FROM RollsMary.dbo.eMDContactNotes emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl emcnd
					ON emcnd.wMDContactNotesRid = emcn.RowID
				INNER JOIN RollsMary.dbo.mLookUp mlu
					ON mlu.wType = 'MD_TRANFOLLOW'
					AND mlu.wCode = emcnd.wOption
				WHERE emcn.wRollTranNo = @pTranNo
					AND emcnd.wCategory = 'MD_TRANFOLLOW'
					AND emcnd.wValue = 'Y'
				FOR XML PATH (''))
				, 1, 0, '')  AS wReferralFollowOption
		FROM RollsMary.dbo.eMDContactNotes emcn2
		WHERE emcn2.wRollTranNo = @pTranNo
	), cteTrip AS
	(
	    SELECT et.RowID,et.wAgentCodeIn,et.wTripTitle,et.wLocationGrp,et.wStartDateTime,et.wEndDateTime,et.wType,et.wTripType,et.wRemark,et.wStatus
		FROM RollsMary.dbo.eTrip AS et WITH (NOLOCK)
	    UNION ALL
	    SELECT vt.RowID,vt.wAgentCodeIn,vt.wTripTitle,vt.wLocationGrp,vt.wStartDateTime,vt.wEndDateTime,vt.wType,vt.wTripType,vt.wRemark,vt.wStatus
		FROM RollsMary.arch.vwTrip AS vt WITH (NOLOCK)
	),
	cteWriteCustWinLoss AS 
	(
		SELECT RowID, (CASE WHEN ISNULL(cwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, cwlt.wRollTranNo, cwlt.wMDAgentType
		FROM RollsMary_Offline.dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		WHERE cwlt.RowID = @pCustWinLossTranRowID
		UNION ALL
		SELECT RowID,(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, vcwlt.wRollTranNo, vcwlt.wMDAgentType 
		FROM RollsMary_Offline.arch.vwCustWinLossTran vcwlt WITH (NOLOCK)
		WHERE vcwlt.RowID = @pCustWinLossTranRowID
	),
	cteReadCustWinLoss AS 
	(
		SELECT cwlt.RowID, (CASE WHEN ISNULL(cwlt.wRelateCustWLTranRID,0)=0 THEN cwlt.RowID ELSE cwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, cwlt.wRollTranNo, cwlt.wMDAgentType
		FROM RollsMary.dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN cteWriteCustWinLoss wcwlt ON wcwlt.RowID = cwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND cwlt.RowID = @pCustWinLossTranRowID
		UNION ALL
		SELECT vcwlt.RowID,(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN vcwlt.RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, vcwlt.wRollTranNo, vcwlt.wMDAgentType 
		FROM RollsMary.arch.vwCustWinLossTran vcwlt WITH (NOLOCK)
		LEFT JOIN cteWriteCustWinLoss wcwlt ON wcwlt.RowID = vcwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND vcwlt.RowID = @pCustWinLossTranRowID
	),
	cteCustWinLoss AS 
	(
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wMDAgentType
		FROM cteWriteCustWinLoss
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wMDAgentType 
		FROM cteReadCustWinLoss
	),
	cteTripDtl AS 
	(
		SELECT etd.RowID,etd.wTripRid,etd.wTableName,etd.wTableRid,etd.wStatus
		FROM RollsMary.dbo.eTripDtl etd
		WHERE etd.wTableName = 'eCustWinLossTran' AND etd.wStatus = 'A'
		UNION ALL
		SELECT arch.RowID, arch.wTripRid,arch.wTableName,arch.wTableRid,arch.wStatus
		FROM RollsMary.arch.vwTripDtl arch
		WHERE arch.wTableName = 'eCustWinLossTran' AND arch.wStatus = 'A'
	),
	cteWriteRollTran AS
     (
	   SELECT wTranNo
	   FROM RollsMary_Offline.dbo.eRollTran
	),
	cteReadRollTran AS
     (
	   SELECT ert.wTranNo
	   FROM RollsMary.dbo.eRollTran ert
	   LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
	   WHERE wrt.wTranNo IS NULL
	),
	cteAllRollTran AS
     (
	   SELECT wTranNo
	   FROM cteWriteRollTran
	   UNION ALL
	   SELECT wTranNo
	   FROM cteReadRollTran
	)
	INSERT INTO @rtn
			(wTripRid, wTripTitle, wType, wTripType, wTripRemark, wTripDay, wStartDateTime, wEndDateTime, wAgentType, wContactRemark,wOnSiteRemark,
				wMDContactNotesRowID, wServiceChoiceOption, wMeetUpReasonOption, wReferralFollowOption )
	SELECT 
		et.RowID AS wTripRid,
		et.wTripTitle,
		et.wType,
		et.wTripType,
		et.wRemark AS wTripRemark,
		IIF(DATEDIFF(DAY,et.wStartDateTime,et.wEndDateTime) IS NULL,0,DATEDIFF(DAY,et.wStartDateTime,et.wEndDateTime) + 1) AS wTripDay,
		et.wStartDateTime,
		et.wEndDateTime,
		--emcn.wAgentType,
		ccwl.wMDAgentType,
		emcn.wContactRemark,
		emcn.wOnSiteRemark,
		emcn.RowID AS wMDContactNotesRowID,
		ISNULL(csc.wServiceChoiceOption, '') AS wServiceChoiceOption,
		ISNULL(cmu.wMeetUpReasonOption, '') AS wMeetUpReasonOption,
		ISNULL(crf.wReferralFollowOption, '') AS wReferralFollowOption
	FROM cteAllRollTran ert
	LEFT JOIN cteCustWinLoss ccwl ON ert.wTranNo = ccwl.wRollTranNo
	LEFT JOIN cteTripDtl etd
		ON etd.wTableRid = ccwl.wRelateCustWLTranRID  --wRelate的,只有一條eTripDtl
		--on etd.wTableRid = ccwl.RowID --多條版本,臨時加上
		AND etd.wTableName = 'eCustWinLossTran'
	LEFT JOIN cteTrip et
		ON etd.wTripRid = et.RowID
	LEFT JOIN cteServiceChoice csc
		ON csc.wRollTranNo = ert.wTranNo
	LEFT JOIN cteMeetUpReason cmu
		ON cmu.wRollTranNo = ert.wTranNo
	LEFT JOIN cteReferralFollow crf
		ON crf.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	WHERE 
		ert.wTranNo = @pTranNo

	UPDATE srll 
	SET 
		srll.wServiceChoiceOption =  CASE WHEN srll.wServiceChoiceOption <> N'' THEN REPLACE(LEFT(srll.wServiceChoiceOption, LEN(srll.wServiceChoiceOption)-1), ';', CHAR(10)) ELSE '' END,
		srll.wMeetUpReasonOption = CASE WHEN srll.wMeetUpReasonOption <> N'' THEN REPLACE(LEFT(srll.wMeetUpReasonOption, LEN(srll.wMeetUpReasonOption)-1), ';', CHAR(10)) ELSE '' END,
		srll.wReferralFollowOption = CASE WHEN srll.wReferralFollowOption <> N'' THEN REPLACE(LEFT(srll.wReferralFollowOption, LEN(srll.wReferralFollowOption)-1), ';', CHAR(10)) ELSE '' END
	FROM @rtn srll

	SELECT 
	    r.wTripRid,	r.wTripTitle, r.wType, r.wTripType, r.wTripRemark, r.wTripDay, r.wStartDateTime, r.wEndDateTime, r.wAgentType,
		r.wContactRemark,r.wOnSiteRemark, r.wMDContactNotesRowID, r.wServiceChoiceOption, r.wMeetUpReasonOption, r.wReferralFollowOption
	FROM @rtn r
	
END



GO
