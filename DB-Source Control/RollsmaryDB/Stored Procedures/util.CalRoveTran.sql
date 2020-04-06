SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CalRoveTran] (
    @pMainCompNo INT,
    @pGuid	  VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;
    --SET FMTONLY OFF;

	RETURN -- Off by jacky confirm by LUIS 2018-03-20

    DECLARE
	   @sMinAmount NUMERIC(18, 4),
	   @sGuid		VARCHAR(30);

    DECLARE @sRoveIdentityRtn TABLE (
	   RowID BIGINT,
	   wType VARCHAR(10)
    );

    DECLARE @pRtnRowID BIGINT = 0;

    SET @sGuid = @pGuid;

    SELECT @sMinAmount = mst.wValue FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'ROVE_MIN_AMT';

    WITH cteChipTran_Source AS
    (
	   SELECT
		  ect.wCompNo,
		  ect.wAgentCodeIn,
		  ect.wTranType,
		  SUM(ect.wCashChip) AS wAmount,
		  ect.wCurrCode,
		  ect.wFxRate,
		  SUM(ect.wFxRate * ect.wCashChip) AS wAmountHKD,
		  ect.wCustomerRid,
		  CAST(MAX(ect.wCurDateTime) AS DATE) AS wDate,
		  MAX(ect.wCurDateTime) AS wTranTime,
		  ISNULL(ect.wIOURefNo, '') AS wIOURefNo,
		  ect.wGuid
	   FROM dbo.eChipTran AS ect
	   WHERE ect.wType = 'B'
		    AND ect.wIsInternal = 'N'
		    AND ect.wGuid = @sGuid
	   GROUP BY ect.wCompNo,
			  ect.wAgentCodeIn,
			  ect.wTranType,
			  ect.wCurrCode,
			  ect.wFxRate,
			  ect.wCustomerRid,
			  ISNULL(ect.wIOURefNo, ''),
			  ect.wGuid
    ),
	    cteChipTran AS
    (
	   SELECT
		  ect.wGuid,
		  ect.wCompNo,
		  ect.wAgentCodeIn,
		  ect.wTranType,
		  ect.wAmount AS wAmount,
		  ect.wCurrCode,
		  ect.wFxRate,
		  ect.wAmountHKD AS wAmountHKD,
		  ect.wCustomerRid,
		  ect.wDate,
		  ect.wTranTime,
		  ect.wIOURefNo,
		  'eChipTran' AS wRefTable,
		  'CHIPB' AS wRoveType
	   FROM cteChipTran_Source AS ect
	   LEFT JOIN dbo.eRoveTranDtl AS ertd ON ertd.wRefRIDs = ect.wGuid
									 AND ertd.wRefTable = 'eChipTran'
	   WHERE ect.wAmountHKD >= @sMinAmount
		    AND ertd.RowID IS NULL
    ),
	    cteIOUTran_Source AS
    (
	   SELECT
		  eit.wCompNo,
		  eit.wAgentCodeIn,
		  eit.wTranType,
		  SUM(eit.wAmount) AS wAmount,
		  eit.wCurrCode,
		  eit.wFxRate,
		  SUM(eit.wAmountHKD) AS wAmountHKD,
		  eit.wCustomerRid,
		  eit.wDate, 
		  MAX(eit.wCurDateTime) AS wTranTime,
		  eit.wRefNo AS wIOURefNo,
		  eit.wGuid
	   FROM dbo.eIOUTran AS eit
	   WHERE eit.wGuid = @sGuid
	   GROUP BY eit.wCompNo,
			  eit.wAgentCodeIn,
			  eit.wTranType,
			  eit.wCurrCode,
			  eit.wFxRate,
			  eit.wCustomerRid,
			  eit.wDate,
			  eit.wRefNo,
			  eit.wGuid
    ),
	    cteIOUTran AS
    (
	   SELECT
		  eit.wGuid,
		  eit.wCompNo,
		  eit.wAgentCodeIn,
		  eit.wTranType,
		  eit.wAmount,
		  eit.wCurrCode,
		  eit.wFxRate,
		  eit.wAmountHKD,
		  eit.wCustomerRid,
		  eit.wDate,
		  eit.wTranTime,
		  eit.wIOURefNo,
		  'eIOUTran' AS wRefTable,
		  'IOU' AS wRoveType
	   FROM cteIOUTran_Source AS eit
	   LEFT JOIN dbo.eRoveTranDtl AS ertd ON ertd.wRefRIDs = eit.wGuid
									 AND ertd.wRefTable = 'eIOUTran'
	   WHERE eit.wGuid = @sGuid
		    AND ertd.RowID IS NULL
    ),
	    cteSIOUTran_Source AS
    (
	   SELECT
		  eit.wCompNo,
		  eit.wAgentCodeIn,
		  eit.wTranType,
		  SUM(eit.wAmount) AS wAmount,
		  eit.wCurrCode,
		  eit.wFxRate,
		  SUM(eit.wAmountHKD) AS wAmountHKD,
		  eit.wCustomerRid,
		  eit.wDate,
		  MAX(eit.wCurDateTime) AS wTranTime,
		  eit.wRefNo AS wIOURefNo,
		  eit.wGuid
	   FROM dbo.eSpecialIOUTran AS eit
	   WHERE eit.wType <> 'Y'
		    AND eit.wGuid = @sGuid
	   GROUP BY eit.wCompNo,
			  eit.wAgentCodeIn,
			  eit.wTranType,
			  eit.wCurrCode,
			  eit.wFxRate,
			  eit.wCustomerRid,
			  eit.wDate,
			  eit.wRefNo,
			  eit.wGuid
    ),
	    cteSIOUTran AS
    (
	   SELECT
		  eit.wGuid,
		  eit.wCompNo,
		  eit.wAgentCodeIn,
		  eit.wTranType,
		  eit.wAmount,
		  eit.wCurrCode,
		  eit.wFxRate,
		  eit.wAmountHKD,
		  eit.wCustomerRid,
		  eit.wDate,
		  eit.wTranTime,
		  eit.wIOURefNo,
		  'eSpecialIOUTran' AS wRefTable,
		  'SPIOU' AS wRoveType
	   FROM cteSIOUTran_Source AS eit
	   LEFT JOIN dbo.eRoveTranDtl AS ertd ON ertd.wRefRIDs = eit.wGuid
									 AND ertd.wRefTable = 'eSpecialIOUTran'
	   WHERE ertd.RowID IS NULL
    ),
	    cteAllTran AS
    (
	   SELECT
		  cct.wGuid,
		  cct.wCompNo,
		  cct.wAgentCodeIn,
		  cct.wTranType,
		  cct.wAmount,
		  cct.wCurrCode,
		  cct.wFxRate,
		  cct.wAmountHKD,
		  cct.wCustomerRid,
		  cct.wDate,
		  cct.wTranTime,
		  cct.wIOURefNo,
		  cct.wRefTable,
		  cct.wRoveType
	   FROM cteChipTran AS cct
	   UNION
	   SELECT
		  cit.wGuid,
		  cit.wCompNo,
		  cit.wAgentCodeIn,
		  cit.wTranType,
		  cit.wAmount,
		  cit.wCurrCode,
		  cit.wFxRate,
		  cit.wAmountHKD,
		  cit.wCustomerRid,
		  cit.wDate,
		  cit.wTranTime,
		  cit.wIOURefNo,
		  cit.wRefTable,
		  cit.wRoveType
	   FROM cteIOUTran AS cit
	   UNION
	   SELECT
		  cst.wGuid,
		  cst.wCompNo,
		  cst.wAgentCodeIn,
		  cst.wTranType,
		  cst.wAmount,
		  cst.wCurrCode,
		  cst.wFxRate,
		  cst.wAmountHKD,
		  cst.wCustomerRid,
		  cst.wDate,
		  cst.wTranTime,
		  cst.wIOURefNo,
		  cst.wRefTable,
		  cst.wRoveType
	   FROM cteSIOUTran AS cst
    )
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY cat.wCompNo ASC,
									 cat.wAgentCodeIn ASC,
									 cat.wCustomerRid ASC,
									 cat.wDate ASC,
									 cat.wTranTime ASC,
									 cat.wRefTable ASC
							 ),
	   cat.wGuid,
	   cat.wCompNo,
	   cat.wAgentCodeIn,
	   cat.wTranType,
	   cat.wAmount,
	   cat.wCurrCode,
	   cat.wFxRate,
	   cat.wAmountHKD,
	   cat.wCustomerRid,
	   cat.wDate,
	   cat.wTranTime,
	   cat.wIOURefNo,
	   cat.wRefTable,
	   cat.wRoveType
    INTO #RoveRecord
    FROM cteAllTran cat;

    --SELECT * FROM #RoveRecord AS rr ORDER BY wRowNum; RETURN;


    SELECT
	   rr.wRowNum,
	   rr.wGuid AS wRefRID,
	   rr.wCompNo,
	   rr.wAgentCodeIn,
	   rr.wTranType,
	   rr.wAmount,
	   rr.wCurrCode,
	   rr.wFxRate,
	   rr.wAmountHKD,
	   rr.wCustomerRid,
	   rr.wDate,
	   rr.wTranTime,
	   rr.wIOURefNo,
	   rr.wRefTable,
	   rr.wRoveType,
	   mc.wCustCName,
	   mc.wCustEName,
	   mc.wNickName AS wCustNickName,
	   mc.wFeatureRemark,
	   mc.wLikeRemark,
	   mc.wAddress AS wCustAddress,
	   mc.wOccupation AS wCustOccupation,
	   mc.wPost AS wCustPost,
	   mc.wSex AS wCustSex,
	   mc.wBirthDate AS wCustBirthDate,
	   mc.wBirthNationality,
	   mc.wIDType AS wCustIDType,
	   mc.wIDNationality,
	   mc.wStatus AS wCustStatus,
	   mc.wType AS wCustType,
	   mc.wIDNo AS wCustIDNo,
	   mc.wEliteCodeIn,
	   mc.wGroup,
	   mc.wToUpdateRID,
	   ma.wCageCodeIn,
	   ma.wAgentCode,
	   ma.wSubCode,
	   ma.wCName,
	   ma.wEName,
	   ma.wNickName,
	   ma.wSex,
	   ma.wBirthDate,
	   ma.wAddress,
	   ma.wTel,
	   ma.wTelSMS,
	   ma.wTelSMS_Roll,
	   ma.wIDType,
	   ma.wIDNo,
	   ma.wNationality,
	   ma.wProvince,
	   CASE
		   WHEN (bp.RowID = '10000000010031') THEN 'TWN'
		   WHEN (bp.RowID = '10000000010032') THEN 'HKG'
		   WHEN (bp.RowID = '10000000010033') THEN 'MAC'
		   WHEN ISNULL(bp.RowID, 0) <> 0 THEN 'CHN'
		   ELSE ''
	   END AS wBirthPlace,
	   ma.wLang1,
	   ma.wLang2,
	   ma.wEmail,
	   ma.wRemark,
	   ma.wGroupRemark,
	   --ma.wMemberCardNo,
	   ma.wCreateDate,
	   ma.wTerminateDate,
	   ma.wLineGrp,
	   ma.wStatus,
	   ma.wCity,
	   ma.wAuthBy,
	   ma.wInternalRemark,
	   ma.wGroupNo,
	   ma.wAgentNo,
	   ma.wAgentCode_Src,
	   ma.wAgentCode_Old,
	   ma.wShareGrp,
	   ma.wAgentCode_Display,
	   ma.wInternalUse,
	   ma.wAcctType,
	   ma.wAppliedBy,
	   ma.wTitle,
	   ma.wTitleOther,
	   ma.wLastName,
	   ma.wFirstName,
	   ma.wCountry,
	   ma.wOccupation,
	   ma.wCounty,
	   ma.wPassptExpiry AS wIDExpireDate,
	   ma.wExpireDatetime,
	   mae.wPlaceOfIssue,
	   mae.wProvinceCode,
	   mae.wCityCode,
	   mae.wStreetCode,
	   (pc.wCName + pc.wCSuffix) AS wProvinceStr,
	   (cc.wCName + cc.wCSuffix) AS wCityStr,
	   (sc.wCName + sc.wCSuffix) AS wStreetStr,
	   mae.wIsSupremacy,
	   mcbl.wCustCName AS wBlCustCName,
	   mcbl.wCustEName AS wBlCustEName,
	   mcbl.wSex AS wBlSex,
	   mcbl.wBirthDate AS wBlBirthDate,
	   mcbl.wIDType AS wBlIDType,
	   mcbl.wIDNo AS wBlIDNo,
	   mcbl.wRemark AS wBlRemark,
	   mcbl.wStatus AS wBlStatus
    INTO #WorkingDataSet
    FROM #RoveRecord AS rr
    LEFT JOIN dbo.mCustomer AS mc ON mc.RowID = rr.wCustomerRid
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = rr.wAgentCodeIn
    LEFT JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN dbo.mCustBlackList AS mcbl ON (   mcbl.wCustCName = mc.wCustCName
									   AND mcbl.wIDNo = mc.wIDNo
									   AND mcbl.wStatus = 'A'
								    )
								    OR (	 mcbl.wCustCName = ma.wCName
										 AND mcbl.wIDNo = ma.wIDNo
										 AND mcbl.wStatus = 'A'
									  )
    LEFT JOIN dbo.mCountryDtl AS bp ON bp.RowID = ma.wProvince
    LEFT JOIN dbo.mCountryDtl AS pc ON pc.RowID = mae.wProvinceCode
    LEFT JOIN dbo.mCountryDtl AS cc ON cc.RowID = mae.wCityCode
    LEFT JOIN dbo.mCountryDtl AS sc ON sc.RowID = mae.wStreetCode;

    DECLARE
	   @sBeginTranCount	 INT		    = 0,
	   @sRecCount		 INT		    = 0,
	   @sRuningIndex	 INT		    = 1,
	   @sReturnRID		 BIGINT	    = 0,
	   @sNow			 DATETIME2(7) = dbo.fnUTC8Now(),
	   @pXMLRoveTran	 XML,
	   @pXMLRoveTranDtl	 XML,
	   @pXMLRoveIdentity XML,
	   @pUpdBy		 BIGINT	    = 1000000000,
	   @pErrCode		 INT		    = 0,
	   @pErrMsg		 NVARCHAR(200),
	   @pRtnTable		 CHAR(1)	    = 'N',
	   @sCurCompNo		 INT,
	   @sCurAgentCodeIn	 BIGINT,
	   @sCurCustomerRid	 BIGINT,
	   @sCurDate		 DATE,
	   @sRoveAgentRid	 BIGINT	    = 0,
	   @sRoveCustomerRid BIGINT	    = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking	
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT @sRecCount = COUNT(*)FROM #WorkingDataSet;

	   --SET @sRecCount = 1000;

	   --SELECT TOP 100
	   --*
	   --FROM
	   --#WorkingDataSet AS wds
	   --ORDER BY
	   --wds.wRowNum;

	   WHILE @sRuningIndex <= @sRecCount
	   BEGIN
		  --SELECT
		  --dbo.fnGetAllFieldNameInTable('eRoveTranDtl', '', 'N', 'N', 'Y', 'wds');

		  SELECT TOP 1
			 @sRoveAgentRid = eri.RowID
		  FROM #WorkingDataSet AS wds
		  LEFT JOIN dbo.eRoveIdentity AS eri ON (   eri.wAgentCodeIn = wds.wAgentCodeIn
										    OR (	 eri.wIDNo = wds.wIDNo
												 AND wds.wIDNo <> ''
										 )
										)
										AND wds.wDate = eri.wDate
										AND eri.wType = 'AGENT';

		  SELECT TOP 1
			 @sRoveCustomerRid = eri.RowID
		  FROM #WorkingDataSet AS wds
		  LEFT JOIN dbo.eRoveIdentity AS eri ON (   eri.wCustomerRid = wds.wCustomerRid
										    OR (	 eri.wIDNo = wds.wCustIDNo
												 AND wds.wCustIDNo <> ''
										 )
										)
										AND wds.wDate = eri.wDate
										AND eri.wType = 'PLAYER';
		  IF ISNULL(@sRoveAgentRid, 0) = 0
		  BEGIN
			 SET @pXMLRoveIdentity = (   SELECT TOP 1
									   RowID = 0,
									   wAgentCodeIn = wds.wAgentCodeIn,
									   wCustomerRid = NULL,
									   wCurDateTime = @sNow,
									   wUpdBy = @pUpdBy,
									   wUpdDt = @sNow,
									   wStatus = 'A',
									   wType = 'AGENT',
									   wMembershipNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wMembershipNo END, ''),
									   wCName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCName ELSE eri.wCName END, ''),
									   wEName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wEName ELSE eri.wEName END, ''),
									   wELastName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wLastName ELSE eri.wELastName END, ''),
									   wEFirstName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wFirstName ELSE eri.wEFirstName END, ''),
									   wGender = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wSex ELSE eri.wGender END, ''),
									   wIDType = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wIDType ELSE eri.wIDType END, ''),
									   wIDIssuePlace = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wPlaceOfIssue ELSE eri.wIDIssuePlace END, ''),
									   wIDExpiryDate = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wIDExpireDate ELSE eri.wIDExpiryDate END, ''),
									   wIDNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wIDNo ELSE eri.wIDNo END, ''),
									   wNationality = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wNationality ELSE eri.wNationality END, ''),
									   wOccupation = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wOccupation ELSE eri.wOccupation END, ''),
									   wProfessionType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wProfessionType END, ''),
									   wCountry = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCountry ELSE eri.wCountry END, ''),
									   wProvince = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wProvinceStr ELSE eri.wProvince END, ''),
									   wCity = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCityStr ELSE eri.wCity END, ''),
									   wStreet = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wStreetStr ELSE eri.wStreet END, ''),
									   wDoorNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wDoorNo END, ''),
									   wBuilding = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wBuilding END, ''),
									   wFloor = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wFloor END, ''),
									   wFlat = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wFlat END, ''),
									   wBirthDate = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wBirthDate ELSE eri.wBirthDate END, ''),
									   wBirthPlace = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wBirthPlace ELSE eri.wBirthPlace END, ''),
									   wDocRowIdID = NULL,
									   wDocRowIdPassport = NULL,
									   wIsBlacklist = ISNULL(CASE WHEN eri.RowID IS NULL THEN 'N' ELSE eri.wIsBlacklist END, ''),
									   wDate = wds.wDate,
									   wOtherIDType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wOtherIDType END, ''),
									   wOtherProfessionType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wOtherProfessionType END, ''),
									   RecordState = 'I'
								    FROM #WorkingDataSet AS wds
								    LEFT JOIN dbo.eRoveIdentity AS eri ON (	 eri.wAgentCodeIn = wds.wAgentCodeIn
																	 OR (   eri.wIDNo = wds.wIDNo
																		   AND eri.wIDNo <> ''
																   )
																  )
																  AND eri.wType = 'AGENT'
								    WHERE wds.wRowNum = @sRuningIndex
								    ORDER BY eri.wUpdDt DESC
								    FOR XML RAW('Record'), TYPE, ROOT('DataSet')
								);

			 --SELECT @pXMLRoveIdentity AS wAgentXML;

			 SET @pRtnRowID = 0;

			 EXEC spa.SetRoveIdentity
				@pXML = @pXMLRoveIdentity,	-- xml
				@pMainCompNo = @pMainCompNo,	-- int
				@pUpdBy = @pUpdBy,			-- bigint
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT,	-- nvarchar(200)
				@pRtnTable = 'N',
				@pRtnRowID = @pRtnRowID OUTPUT,
				@pRtnType = 'AGENT';

			 SET @sRoveAgentRid = @pRtnRowID;
		  --SELECT @sRoveAgentRid = srir.RowID FROM @sRoveIdentityRtn AS srir WHERE srir.wType = 'AGENT';

		  END;

		  IF ISNULL(@sRoveCustomerRid, 0) = 0
		  BEGIN
			 SET @pXMLRoveIdentity = (   SELECT TOP 1
									   RowID = 0,
									   wAgentCodeIn = NULL,
									   wCustomerRid = wds.wCustomerRid,
									   wCurDateTime = @sNow,
									   wUpdBy = @pUpdBy,
									   wUpdDt = @sNow,
									   wStatus = 'A',
									   wType = 'PLAYER',
									   wMembershipNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wMembershipNo END, ''),
									   wCName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustCName ELSE eri.wCName END, ''),
									   wEName = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustEName ELSE eri.wEName END, ''),
									   wELastName = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wELastName END, ''),
									   wEFirstName = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wEFirstName END, ''),
									   wGender = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustSex ELSE eri.wGender END, ''),
									   wIDType = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustIDType ELSE eri.wIDType END, ''),
									   wIDIssuePlace = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wIDIssuePlace END, ''),
									   wIDExpiryDate = ISNULL(CASE WHEN eri.RowID IS NULL THEN NULL ELSE eri.wIDExpiryDate END, ''),
									   wIDNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustIDNo ELSE eri.wIDNo END, ''),
									   wNationality = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wIDNationality ELSE eri.wNationality END, ''),
									   wOccupation = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustOccupation ELSE eri.wOccupation END, ''),
									   wProfessionType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wProfessionType END, ''),
									   wCountry = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wCountry END, ''),
									   wProvince = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wProvince END, ''),
									   wCity = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wCity END, ''),
									   wStreet = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wStreet END, ''),
									   wDoorNo = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wDoorNo END, ''),
									   wBuilding = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wBuilding END, ''),
									   wFloor = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wFloor END, ''),
									   wFlat = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wFlat END, ''),
									   wBirthDate = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wCustBirthDate ELSE eri.wBirthDate END, ''),
									   wBirthPlace = ISNULL(CASE WHEN eri.RowID IS NULL THEN wds.wBirthNationality ELSE eri.wBirthPlace END, ''),
									   wDocRowIdID = NULL,
									   wDocRowIdPassport = NULL,
									   wIsBlacklist = ISNULL(CASE WHEN eri.RowID IS NULL THEN 'N' ELSE eri.wIsBlacklist END, ''),
									   wDate = wds.wDate,
									   wOtherIDType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wOtherIDType END, ''),
									   wOtherProfessionType = ISNULL(CASE WHEN eri.RowID IS NULL THEN '' ELSE eri.wOtherProfessionType END, ''),
									   RecordState = 'I'
								    FROM #WorkingDataSet AS wds
								    LEFT JOIN dbo.eRoveIdentity AS eri ON (	 eri.wCustomerRid = wds.wCustomerRid
																	 OR (   eri.wIDNo = wds.wCustIDNo
																		   AND eri.wIDNo <> ''
																   )
																  )
																  AND eri.wType = 'PLAYER'
								    WHERE wds.wRowNum = @sRuningIndex
										AND (   ISNULL(wds.wIDNo, '') <> ISNULL(wds.wCustIDNo, '')
											   OR (	ISNULL(wds.wIDNo, '') = ''
													AND ISNULL(wds.wCustIDNo, '') = ''
											)
										    )
										AND ISNULL(wds.wCustomerRid, '') <> ''
								    ORDER BY eri.wUpdDt DESC
								    FOR XML RAW('Record'), TYPE, ROOT('DataSet')
								);

			 --SELECT @pXMLRoveIdentity AS wPlayerXML;

			 SET @pRtnRowID = 0;

			 EXEC spa.SetRoveIdentity
				@pXML = @pXMLRoveIdentity,	-- xml
				@pMainCompNo = @pMainCompNo,	-- int
				@pUpdBy = @pUpdBy,			-- bigint
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT,	-- nvarchar(200)
				@pRtnTable = 'N',
				@pRtnRowID = @pRtnRowID OUTPUT,
				@pRtnType = 'PLAYER';

			 SET @sRoveCustomerRid = @pRtnRowID;
		  --SELECT @sRoveCustomerRid = srir.RowID FROM @sRoveIdentityRtn AS srir WHERE srir.wType = 'PLAYER';

		  END;

		  SET @pXMLRoveTranDtl = (   SELECT
								   wCompNo = wds.wCompNo,
								   wAgentCodeIn = wds.wAgentCodeIn,
								   wCustomerRid = wds.wCustomerRid,
								   wTranNo = @sReturnRID,
								   wDate = wds.wDate,
								   wTranType = CASE
												WHEN wds.wRefTable = 'eChipTran'
													AND wds.wTranType = 'CS' THEN 'D'
												WHEN wds.wRefTable = 'eChipTran'
													AND wds.wTranType = 'CR' THEN 'N'
												WHEN wds.wRefTable IN ('eIOUTran', 'eSpecialIOUTran')
													AND wds.wTranType IN ('CIO', 'IO', 'SO','PO', 'CWO', 'TSO') THEN 'P'
												WHEN wds.wRefTable IN ('eIOUTran', 'eSpecialIOUTran')
													AND wds.wTranType IN ('CIR', 'IR', 'SR','PR', 'CWR', 'TSR') THEN 'E'
											END,
								   wTenderType = CASE
												  WHEN wds.wRefTable = 'eChipTran'
													  AND wds.wTranType = 'CS' THEN 'Cash'
												  WHEN wds.wRefTable = 'eChipTran'
													  AND wds.wTranType = 'CR' THEN 'Cash'
												  WHEN wds.wRefTable IN ('eIOUTran', 'eSpecialIOUTran')
													  AND wds.wTranType IN ('CIO', 'IO', 'SO','PO', 'CWO', 'TSO') THEN 'NNC'
												  WHEN wds.wRefTable IN ('eIOUTran', 'eSpecialIOUTran')
													  AND wds.wTranType IN ('CIR', 'IR', 'SR','PR', 'CWR', 'TSR') THEN 'Cash'
											  END,
								   wAmountHKD = wds.wAmountHKD,
								   wCurrCode = wds.wCurrCode,
								   wFxRate = wds.wFxRate,
								   wAmount = wds.wAmount,
								   wCountry = '',
								   wBankConc = '',
								   wTicketRefNo = '',
								   wRelName = '',
								   wXBR = 'N',
								   wRefTable = wds.wRefTable,
								   wRefRIDs = wds.wRefRID,
								   wCurDateTime = @sNow,
								   wUpdBy = @pUpdBy,
								   wUpdDt = @sNow,
								   wAuthBy = NULL,
								   wIsVoid = 'N',
								   wRemark = '',
								   RecordState = 'I'
							    FROM #WorkingDataSet AS wds
							    WHERE wds.wRowNum = @sRuningIndex
							    FOR XML RAW('Record'), TYPE, ROOT('DataSet')
							);


		  SET @pXMLRoveTran = (	 SELECT
								RowID = 0,
								wCompNo = wds.wCompNo,
								wAgentCodeIn = wds.wAgentCodeIn,
								wTranNo = '',
								wCurDateTime = @sNow,
								wUpdBy = @pUpdBy,
								wUpdDt = @sNow,
								wAuthBy = NULL,
								wStatus = 'O',
								wIsVoid = 'N',
								wDate = wds.wDate,
								wTranTime = wds.wTranTime,
								wRovePlayerRowId = @sRoveCustomerRid,
								wRoveAgentRowId = @sRoveAgentRid,
								wSourceOfFund = CASE WHEN wds.wRefTable = 'eChipTran' THEN 'SAVING' WHEN wds.wRefTable IN ('eIOUTran', 'eSpecialIOUTran') THEN 'IOU' END,
								wOtherSourceOfFund = '',
								wRemark = (ISNULL(wds.wAddress, '') + CHAR(13) + ISNULL(wds.wCustAddress, '')),
								wStaffNo = '',
								wReviewedBy = NULL,
								wReviewedByStaffNo = '',
								wReviewedByStaffTitle = '',
								wReviewDate = NULL,
								wReportNo = '',
								wHasThirdParty = ISNULL(CASE WHEN ISNULL(@sRoveCustomerRid, 0) = 0 THEN 'N' ELSE 'Y' END, '')
							 FROM #WorkingDataSet AS wds
							 WHERE wds.wRowNum = @sRuningIndex
							 FOR XML RAW('Record'), TYPE, ROOT('DataSet')
						  );

		  EXEC spa.SetRoveTran @pXMLRoveTran, 'I', @pMainCompNo, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sReturnRID OUTPUT;

		  EXEC spa.SetRoveTranDtl
			 @pXMLRoveTranDtl,
			 @pMainCompNo,
			 @sReturnRID,
			 @pUpdBy,
			 @pErrCode OUTPUT,
			 @pErrMsg OUTPUT,
			 @pRtnTable;

		  SET @sRuningIndex = @sRuningIndex + 1;
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  PRINT 'COMMIT';
		  COMMIT;
	   END;
	   ELSE
	   BEGIN
		  PRINT 'NO COMMIT ';
	   END;


    END TRY
    BEGIN CATCH

	   PRINT 'Error';

	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   SELECT @sErrorNum, @pErrMsg, @pErrMsg;

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    IF OBJECT_ID('tempdb..#RoveRecord') IS NOT NULL
	   DROP TABLE #RoveRecord;
    IF OBJECT_ID('tempdb..#WorkingDataSet') IS NOT NULL
	   DROP TABLE #WorkingDataSet;
END;














GO
