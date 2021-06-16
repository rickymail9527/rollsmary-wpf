SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomer]
	/*
		版面:	運營管理Dtl->客人控件

		EXEC spq.GetCustomer_UserControl '1000010180', ''
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pGroup VARCHAR(10) = ''
	--@pRollTranNo VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14);

	/*FOR DEMO*/
	--DECLARE @sRtn AS TABLE
	--(
	--	RowID bigint,
	--	wCompNo int,
	--	wCageCodeIn varchar(14),
	--	wAgentCodeIn varchar(15),
	--	wCustCName nvarchar(60),
	--	wCustName_Display	nvarchar(30),
	--	wHasPhoto	char(1),
	--	wCustEName nvarchar(80),
	--	wNickName nvarchar(80),
	--	wFeatureRemark nvarchar(400),
	--	wLikeRemark nvarchar(400),
	--	wAddress nvarchar(400),
	--	wOccupation nvarchar(100),
	--	wPost nvarchar(100),
	--	wSex char(1),
	--	wBirthDate date,
	--	wBirthNationality nvarchar(60),
	--	wIDType varchar(10),
	--	wIDNationality nvarchar(60),
	--	wStatus char(1),
	--	wType varchar(10),
	--	wUpdBy bigint,
	--	wUpdDt datetime2,
	--	wIDNo varchar(30),
	--	wEliteCodeIn varchar(14),
	--	wGroup varchar(10),
	--	wImportRid bigint,
	--	wGameOpUserId varchar(30),
	--	wCreateDateTime datetime2,
	--	wToUpdateRID bigint,
	--	wRemark nvarchar(400),
	--	wUpLvlCustomerRid bigint
	--)
	--SELECT * FROM @sRtn RETURN;

	SET @sAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @pGroup = ISNULL(@pGroup, '');

	--IF @pAgentCodeIn = ''
	--BEGIN
	--	SELECT @sAgentCodeIn = wAgentCodeIn
	--	FROM dbo.eRollTran ert
	--	WHERE @pRollTranNo = ert.wTranNo;
	--END

	SELECT mc.RowID,
		mc.wCustCName,
		mc.wCustCName  AS wCustName_Display, --CASE WHEN (ISNULL(mc.wIsTelbet, 'N') = 'Y') THEN mc.wCustCName + '(' + ISNULL(mc.wTelbCustomerID, '') + ')' ELSE mc.wCustCName END AS wCustName_Display,
		mc.wIDNo,
		mc.wCustEName,
		--isnull(mc.wIsTelbet, 'N') AS wIsTelbet,
		CAST(NULL AS CHAR(1)) AS  wHasPhoto ,--CASE WHEN ISNULL(Doc.wStatus, 'N') = 'N' THEN 'N' ELSE 'Y' END AS wHasPhoto,
		mc.wRemark,
		mc.wCompNo,
		mc.wCageCodeIn,
		mc.wAgentCodeIn,
		mc.wNickName,
		mc.wFeatureRemark,
		mc.wLikeRemark,
		mc.wAddress,
		mc.wOccupation,
		mc.wPost,
		mc.wSex,
		mc.wBirthDate,
		mc.wBirthNationality,
		mc.wIDType,
		mc.wIDNationality,
		mc.wStatus,
		mc.wType,
		mc.wUpdBy,
		mc.wUpdDt,
		mc.wEliteCodeIn,
		mc.wGroup,
		mc.wImportRid,
		mc.wGameOpUserId,
		mc.wCreateDateTime,
		mc.wToUpdateRID,
		mc.wUpLvlCustomerRid,
		ISNULL(mc.wIsBlackList,'N') AS wIsBlackList,
		mc.wBlackListRemark
	FROM dbo.mCustomer AS mc WITH(NOLOCK)
	--LEFT OUTER JOIN (
	--	SELECT *
	--	FROM eDocument
	--	WHERE wRefTable = 'mCustomer'
	--		AND wCategory = 'CUSTOMER'
	--		AND wStatus = 'A'
	--	) AS Doc
	--	ON mc.RowID = Doc.wRefRID
	WHERE   (@sAgentCodeIn = '' OR  mc.wAgentCodeIn = @sAgentCodeIn)
		AND (
			@pGroup = ''
			OR @pGroup = mc.wGroup
			)
		AND mc.wStatus = 'A'
		AND mc.wCustCName IS NOT NULL
	ORDER BY mc.wUpdDt DESC
END





GO
