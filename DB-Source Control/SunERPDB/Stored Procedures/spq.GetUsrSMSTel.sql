SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel]
(
    @pAgentCodeIn VARCHAR(14) = '',
    @pCustomerRid BIGINT = 0,
    @pType        VARCHAR(10) = '',
    @pUserLineGrp NVARCHAR(10) = '',
    @pSMSType     VARCHAR(50) = ''
/*
		exec spq.GetUsrSMSTel '1000010180', 0, 'AGENT', '', 'SMS_STORE'
	*/
)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '',
--        @pCustomerRid BIGINT = 1600073999,
--        @pType VARCHAR(10) = 'CUST',
--        @pUserLineGrp NVARCHAR(10) = '',
--        @pSMSType VARCHAR(50) = 'SMS_TELB_BUYCHIP';
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #tmpAgent
    (
        wAgentCodeIn   VARCHAR(14),
        wUpAgentCodeIn VARCHAR(14),
        wType          VARCHAR(50)
    );

    INSERT INTO #tmpAgent
    SELECT ma.wAgentCodeIn,
           CASE WHEN @pAgentCodeIn = ma.wAgentCodeIn THEN ma.wAgentCodeIn ELSE ma.wUpLvlAgentCodeIn END,
           ma.wType
    FROM RollsMary.dbo.mAgent AS ma
    WHERE @pType = 'AGENT'
          AND
          (
              ma.wStatus = 'A'
              OR
              (
                  ma.wStatus = 'I'
                  AND @pSMSType = 'SMS_MONTHLYINT'
              )
          )
          AND
          (
              (ma.wAgentCodeIn = @pAgentCodeIn)
              OR
              (
                  ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                  AND ma.wType = 'AUTH'
                  AND
                  (
                      @pSMSType != 'SMS_AGENTUPD'
                      OR ma.wAuthIdentity = 'OWNER'
                  )
              )
          )
          AND ISNULL(ma.wAuthIdentity, '') <> 'MDBOSS'

    --SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
    ;
    WITH cteAllUsrSMSTel AS
    (
  --      SELECT eust.RowID,
  --             eust.AgentCodeIn,
  --             eust.CustomerRID,
  --             eust.UserLineGrp,
  --             eust.DialCode,
  --             eust.Tel,
  --             eust.SMSGrp,
  --             eust.FlowType,
		--	   eust.RecipientType
  --      FROM dbo.UsrSMSTel AS eust WITH (NOLOCK)
		--UNION
		SELECT eust.RowID,
               eust.wAgentCodeIn AS AgentCodeIn,
               eust.wCustomerRid AS CustomerRid,
               eust.wType AS FlowType,
               eust.wUserLineGrp AS UserLineGrp,
               eust.wDialCode AS DialCode,
               eust.wTel AS Tel,
               eust.wSMSGrp AS SMSGrp
		FROM RollsMary.dbo.eUsrSMSTel AS eust WITH (NOLOCK)
		WHERE eust.wStatus = 'A'
    -- UNION ALL
    -- SELECT RowID, wAgentCodeIn, wCustomerRid, wUserLineGrp, wDialCode, wTel, wSMSGrp, wType FROM arch.vwUsrSMSTel AS vust WITH (nolock)
    ),
         cteAllUsrSMSGroupSet AS
    (
  --      SELECT eusgs.RowID,
  --             eusgs.SMSGrp,
  --             eusgs.AgentCodeIn,
  --             eusgs.CustomerRID,
  --             eusgs.OutputType,
  --             eusgs.RecStatus
  --      FROM dbo.UsrSMSGroupSet AS eusgs WITH (NOLOCK)
		--UNION
		SELECT eusgs.RowID,
               eusgs.wSMSGrp AS SMSGrp,
               eusgs.wAgentCodeIn AS AgentCodeIn,
               eusgs.wCustomerRid AS CustomerRid,
               eusgs.wOutputType AS OutputType,
               eusgs.wStatus AS RecStatus 
		FROM RollsMary.dbo.eUsrSMSGroupSet AS eusgs WITH (NOLOCK)
    --UNION ALL
    --SELECT RowID, wStatus, wSMSGrp, wOutputType FROM arch.vwUsrSMSGroupSet AS vusgs WITH (nolock)
    )
    SELECT @pAgentCodeIn AS AgentCodeIn,
           @pCustomerRid AS CustomerRid,
           @pType AS Type,
           eus.UserLineGrp,
           '+' + eus.DialCode + '-' + eus.Tel AS Tel,
           eus.SMSGrp,
		   IIF(@pType = 'AGENT', 6, 7) AS RecipientType,
           MIN(ISNULL(euss1.RecStatus, 'T')) AS IsIntApp,
           MIN(ISNULL(euss2.RecStatus, 'T')) AS IsUOApp,
           MIN(ISNULL(euss3.RecStatus, 'T')) AS IsUOSMS,
           MIN(ISNULL(euss4.RecStatus, 'T')) AS IsSunPeople,
           MIN(ISNULL(euss5.RecStatus, 'T')) AS IsSunPeopleID
    FROM cteAllUsrSMSTel AS eus
    INNER JOIN dbo.UsrSMSGroup AS mus
        ON mus.SMSGrp = eus.SMSGrp
           AND mus.FlowType = @pType
    LEFT JOIN #tmpAgent AS ta
        ON eus.AgentCodeIn = ta.wAgentCodeIn
           AND @pType = 'AGENT'
    LEFT JOIN cteAllUsrSMSGroupSet AS euss1
        ON euss1.SMSGrp = IIF(mus.SMSGrp = 'SMS_GRP_MTB','SMS_GRP_TELEBET', mus.SMSGrp)
           AND euss1.OutputType = 'APP_SC'
           AND
           (
               euss1.AgentCodeIn = ta.wUpAgentCodeIn
               OR
               (
                   @pAgentCodeIn = ''
                   AND @pType <> 'AGENT'
               )
           )
           AND
           (
               euss1.CustomerRID = @pCustomerRid
               OR
               (
                   @pCustomerRid = 0
                   AND @pType <> 'CUST'
               )
           )
    LEFT JOIN cteAllUsrSMSGroupSet AS euss2
        ON euss2.SMSGrp = IIF(mus.SMSGrp = 'SMS_GRP_MTB','SMS_GRP_TELEBET', mus.SMSGrp)
           AND euss2.OutputType = 'APP_UO'
           AND
           (
               euss2.AgentCodeIn = ta.wUpAgentCodeIn
               OR
               (
                   @pAgentCodeIn = ''
                   AND @pType <> 'AGENT'
               )
           )
           AND
           (
               euss2.CustomerRID = @pCustomerRid
               OR
               (
                   @pCustomerRid = 0
                   AND @pType <> 'CUST'
               )
           )
    LEFT JOIN cteAllUsrSMSGroupSet AS euss3
        ON euss3.SMSGrp = IIF(mus.SMSGrp = 'SMS_GRP_MTB','SMS_GRP_TELEBET', mus.SMSGrp)
           AND euss3.OutputType = 'SMS_UO'
           AND
           (
               euss3.AgentCodeIn = ta.wUpAgentCodeIn
               OR
               (
                   @pAgentCodeIn = ''
                   AND @pType <> 'AGENT'
               )
           )
           AND
           (
               euss3.CustomerRID = @pCustomerRid
               OR
               (
                   @pCustomerRid = 0
                   AND @pType <> 'CUST'
               )
           )
    LEFT JOIN cteAllUsrSMSGroupSet AS euss4
        ON euss4.SMSGrp = IIF(mus.SMSGrp = 'SMS_GRP_MTB','SMS_GRP_TELEBET', mus.SMSGrp)
           AND euss4.OutputType = 'SUNPEOPLE'
           AND
           (
               euss4.AgentCodeIn = ta.wUpAgentCodeIn
               OR
               (
                   @pAgentCodeIn = ''
                   AND @pType <> 'AGENT'
               )
           )
           AND
           (
               euss4.CustomerRID = @pCustomerRid
               OR
               (
                   @pCustomerRid = 0
                   AND @pType <> 'CUST'
               )
           )
    LEFT JOIN cteAllUsrSMSGroupSet AS euss5
        ON euss5.SMSGrp = IIF(mus.SMSGrp = 'SMS_GRP_MTB','SMS_GRP_TELEBET', mus.SMSGrp)
           AND euss5.OutputType = 'SUNPPL_ID'
           AND
           (
               euss5.AgentCodeIn = ta.wUpAgentCodeIn
               OR
               (
                   @pAgentCodeIn = ''
                   AND @pType <> 'AGENT'
               )
           )
           AND
           (
               euss5.CustomerRID = @pCustomerRid
               OR
               (
                   @pCustomerRid = 0
                   AND @pType <> 'CUST'
               )
           )
    WHERE (
              @pType = eus.FlowType
              OR
              (
                  @pType = 'AGENT'
                  AND
                  (
                      eus.FlowType = 'AUTH'
                      OR eus.FlowType = 'STORE'
                  )
              )
          )
          AND
          (
              (ta.wUpAgentCodeIn = @pAgentCodeIn)
              OR
              (
                  @pAgentCodeIn = ''
                  AND @pType <> 'AGENT'
              )
          )
          AND
          (
              eus.CustomerRID = @pCustomerRid
              OR
              (
                  @pCustomerRid = 0
                  AND @pType <> 'CUST'
              )
          )
          AND
          (
              eus.UserLineGrp = @pUserLineGrp
              OR @pUserLineGrp = ''
          )
          AND @pSMSType = mus.SMSType
    GROUP BY eus.DialCode,
             eus.Tel,
             eus.SMSGrp,
             eus.UserLineGrp
    OPTION (RECOMPILE);

    IF OBJECT_ID('tempdb..#tmpAgent') IS NOT NULL
        DROP TABLE #tmpAgent;

END;






GO
