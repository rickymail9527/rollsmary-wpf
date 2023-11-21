SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCFAgentApplication](
	@pRowID AS BIGINT,
	@pUUID AS VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRecType VARCHAR(30)

	DECLARE @sRtn TABLE(
		AppRefRID BIGINT,
		RefNo VARCHAR(30),
        RecStatus CHAR(1),
		RecType VARCHAR(30), 
		AgentCode_Display NVARCHAR(30),
		AgentCodeIn VARCHAR(14),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		MainType VARCHAR(30),
		AppliedReason NVARCHAR(MAX),
		AppliedByID VARCHAR(15),
		AppliedByCName NVARCHAR(30),
		AppliedByTel VARCHAR(30),
		AppliedByDept NVARCHAR(30),
		StartDateTime DATETIME2(7),
		EndDateTime DATETIME2(7),
		AppliedAmt NUMERIC(18,4),
		CurrCode VARCHAR(3),
		CreatedByID VARCHAR(15),
		CreatedByCName NVARCHAR(30),
		CreatedByTel VARCHAR(30),
		CreatedByDept NVARCHAR(30),
		MDBossName NVARCHAR(50),
		MDBossNickName NVARCHAR(30),
		CFLabel NVARCHAR(50),
		AgentTypeIdentity VARCHAR(20),
		ExaminedByID VARCHAR(15),
		ExaminedByCName NVARCHAR(30),
		ExaminedByTel VARCHAR(30),
		ExaminedByDept NVARCHAR(30)
	)

	--SELECT * FROM @sRtn
	--RETURN 
	DECLARE @sMDBossName NVARCHAR(50),
		@sMDBossNickName NVARCHAR(30),
		@sCFLabel NVARCHAR(50),
		@sAgentTypeIdentity VARCHAR(20),
		@sAgentCodeIn VARCHAR(14),
		@sRecStatus CHAR(1)

	SELECT @sRecType = aa.RecType, @sAgentCodeIn = aa.AgentCodeIn FROM dbo.AgentApplication AS aa WHERE aa.RowID = @pRowID

	SELECT @sRecStatus = aaal.RecStatus FROM dbo.AgentApplicationActionLog AS aaal WHERE aaal.UUID = @pUUID

	SELECT @sAgentTypeIdentity = ai.wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

	SELECT @sCFLabel = mal.wLabelTitle
	FROM RollsMary.dbo.mAgentIdentity    AS mai
    LEFT JOIN RollsMary.dbo.mDepartment  AS md
        ON md.RowID = mai.wDeptRid
    INNER JOIN RollsMary.dbo.mAgentLabel AS mal
        ON mal.wLabelCode = mai.wType
           AND
           (
               mal.wDepartmentCD = md.wCode
               OR mal.wDepartmentCD = 'SYSTEM'
           )
    WHERE mai.wValue = 'Y'
          AND mai.wAgentCodeIn = @sAgentCodeIn
          AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )
	
	SELECT @sMDBossName = ma.wCName, @sMDBossNickName = ma.wNickName 
	FROM RollsMary.dbo.mAgent AS ma
	WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND ma.wType = 'AUTH' AND ma.wStatus = 'A' AND ma.wAuthIdentity = 'MDBoss'

	IF @sRecType = 'AGLABEL_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			alad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			NULL AS StartDateTime,
			NULL AS EndDateTime,
			0 AS AppliedAmt,
			'' AS CurrCode,
			'' AS CreatedByID,
			'' AS CreatedByCName,
			'' AS CreatedByTel,
			'' AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.AgentLabelApplication AS ala ON aa.AppRID = ala.RowID
		INNER JOIN dbo.AgentLabelApplicationDtl AS alad ON ala.RowID = alad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID
	END 
	ELSE IF @sRecType = 'ROLLING_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			rad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mu.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			ra.StartDateTime,
			ra.EndDateTime,
			ra.AppliedAmt,
			ra.CurrCode,
			'' AS CreatedByID,
			'' AS CreatedByCName,
			'' AS CreatedByTel,
			'' AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mue.wPrivateTelCountryCode,'') <> '', '+'+mue.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.RollingApplication AS ra ON ra.RowID = aa.AppRID
		INNER JOIN dbo.RollingApplicationDtl AS rad ON ra.RowID = rad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID

	END ELSE IF @sRecType = 'ACCTINFO_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			aiad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mu.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			NULL AS StartDateTime,
			NULL AS EndDateTime,
			0 AS AppliedAmt,
			'' AS CurrCode,
			muc.wUsrId AS CreatedByID,
			muc.wCName AS CreatedByCName,
			IIF(ISNULL(muc.wPrivateTelCountryCode,'') <> '', '+'+muc.wPrivateTelCountryCode+'-' ,'') + muc.wPrivateTel AS CreatedByTel,
			mdc.wCName AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mue.wPrivateTelCountryCode,'') <> '', '+'+mue.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.AccountInfoApplication AS aia ON aia.RowID = aa.AppRID
		INNER JOIN dbo.AccountInfoApplicationDtl AS aiad ON aia.RowID = aiad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS muc ON muc.RowID = aa.CreatedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mdc ON muc.wDept = mdc.wCode AND mdc.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID
	END ELSE IF @sRecType = 'REBATE_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			alad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			NULL AS StartDateTime,
			NULL AS EndDateTime,
			0 AS AppliedAmt,
			'' AS CurrCode,
			'' AS CreatedByID,
			'' AS CreatedByCName,
			'' AS CreatedByTel,
			'' AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.RebateApplication AS ala ON aa.AppRID = ala.RowID
		INNER JOIN dbo.RebateApplicationDtl AS alad ON ala.RowID = alad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID
	END ELSE IF @sRecType = 'CREDITCONTROL_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			aiad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mu.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			NULL AS StartDateTime,
			NULL AS EndDateTime,
			0 AS AppliedAmt,
			'' AS CurrCode,
			muc.wUsrId AS CreatedByID,
			muc.wCName AS CreatedByCName,
			IIF(ISNULL(muc.wPrivateTelCountryCode,'') <> '', '+'+muc.wPrivateTelCountryCode+'-' ,'') + muc.wPrivateTel AS CreatedByTel,
			mdc.wCName AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mue.wPrivateTelCountryCode,'') <> '', '+'+mue.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.CreditControlApplication AS aia ON aia.RowID = aa.AppRID
		INNER JOIN dbo.CreditControlApplicationDtl AS aiad ON aia.RowID = aiad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS muc ON muc.RowID = aa.CreatedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mdc ON muc.wDept = mdc.wCode AND mdc.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID
	END ELSE IF @sRecType = 'MTHENDCOMM_APP' BEGIN
		INSERT INTO @sRtn
		(
		    AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    AppliedByID,
		    AppliedByCName,
			AppliedByTel,
			AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    CreatedByID,
		    CreatedByCName,
			CreatedByTel,
			CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ExaminedByID,
			ExaminedByCName,
			ExaminedByTel,
			ExaminedByDept
		)
		SELECT aa.RowID AS AppRefRID,
			aa.RefNo,
			ISNULL(@sRecStatus,aa.RecStatus) AS RecStatus,
			aa.RecType,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wCName AS AgentCName,
			ma.wNickName AS AgentNickName,
			aiad.MainType,
			aa.AppliedReason,
			mu.wUsrId AS AppliedByID,
			mu.wCName AS AppliedByCName,
			IIF(ISNULL(mu.wPrivateTelCountryCode,'') <> '', '+'+mu.wPrivateTelCountryCode+'-' ,'') + mu.wPrivateTel AS AppliedByTel,
			md.wCName AS AppliedByDept,
			NULL AS StartDateTime,
			NULL AS EndDateTime,
			0 AS AppliedAmt,
			'' AS CurrCode,
			muc.wUsrId AS CreatedByID,
			muc.wCName AS CreatedByCName,
			IIF(ISNULL(muc.wPrivateTelCountryCode,'') <> '', '+'+muc.wPrivateTelCountryCode+'-' ,'') + muc.wPrivateTel AS CreatedByTel,
			mdc.wCName AS CreatedByDept,
			@sMDBossName,
			@sMDBossNickName,
			@sCFLabel,
			@sAgentTypeIdentity,
			mue.wUsrId AS ExaminedByID,
			mue.wCName AS ExaminedByCName,
			IIF(ISNULL(mue.wPrivateTelCountryCode,'') <> '', '+'+mue.wPrivateTelCountryCode+'-' ,'') + mue.wPrivateTel AS ExaminedByTel,
			mde.wCName AS ExaminedByDept
		FROM dbo.AgentApplication AS aa
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = aa.AgentCodeIn
		INNER JOIN dbo.MthEndCommissionApplication AS aia ON aia.RowID = aa.AppRID
		INNER JOIN dbo.MthEndCommissionApplicationDtl AS aiad ON aia.RowID = aiad.RefRID
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = aa.AppliedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS muc ON muc.RowID = aa.CreatedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mdc ON muc.wDept = mdc.wCode AND mdc.wUserLineGrp = ''
		LEFT JOIN RollsMary.dbo.mUsr AS mue ON mue.RowID = aa.ExaminedBy
		LEFT JOIN RollsMary.dbo.mDepartment AS mde ON mue.wDept = mde.wCode AND mde.wUserLineGrp = ''
		WHERE aa.RowID = @pRowID
	END

	SELECT AppRefRID,
		    RefNo,
		    RecStatus,
		    RecType,
		    AgentCode_Display,
		    AgentCodeIn,
		    AgentCName,
		    AgentNickName,
		    MainType,
		    AppliedReason,
		    ISNULL(AppliedByID,'') AS AppliedByID,
		    ISNULL(AppliedByCName,'') AS AppliedByCName,
			ISNULL(AppliedByTel,'') AS AppliedByTel,
			ISNULL(AppliedByDept,'') AS AppliedByDept,
		    StartDateTime,
		    EndDateTime,
		    AppliedAmt,
		    CurrCode,
		    ISNULL(CreatedByID,'') AS CreatedByID,
		    ISNULL(CreatedByCName,'') AS CreatedByCName,
			ISNULL(CreatedByTel,'') AS CreatedByTel,
			ISNULL(CreatedByDept,'') AS CreatedByDept,
			MDBossName,
			MDBossNickName,
			CFLabel,
			AgentTypeIdentity,
			ISNULL(ExaminedByID,'') AS ExaminedByID,
			ISNULL(ExaminedByCName,'') AS ExaminedByCName,
			ISNULL(ExaminedByTel,'') AS ExaminedByTel,
			ISNULL(ExaminedByDept,'') AS ExaminedByDept
	FROM @sRtn AS sr

END;



GO
