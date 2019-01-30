SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerTelebetBuyChipLog]
	@pCustomerRid bigint
AS
BEGIN

	WITH cteVw AS(	
	    SELECT mctl.RowID,
		mctl.wCustomerRid,
		mctl.wType,
		mctl.wCurDateTime,
		mctl.wRolling,
		mctl.wRequestStatus,
		mc.wCName AS wCompCName
		FROM dbo.mCustomerTelebetLog mctl
		INNER JOIN dbo.mCompany mc
			ON mctl.wCompNo = mc.wCompNo
		WHERE mctl.wOperateType = 'CAGE'
		AND (
			mctl.wType = 'BUYCHIP'
			OR mctl.wType = 'BUYCHIPONCE'
			)
	)
	SELECT  [RowID]
      ,[wCustomerRid]
      ,[wType]
      ,[wCurDateTime]
      ,[wCompCName]
	  ,[wRolling]
	  ,[wRequestStatus]
	  ,[wCompCName]
  FROM cteVw WHERE wCustomerRid = @pCustomerRid;
END

GO
