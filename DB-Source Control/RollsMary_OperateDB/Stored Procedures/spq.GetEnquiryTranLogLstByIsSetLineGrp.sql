SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetEnquiryTranLogLstByIsSetLineGrp]
	/*
	版面:	查询,资料日志查询(運營)
	Remark: 讀取 RollsMary_Operate 中 eTranLog 表的 wAgentCodeIn ,where:  wIsSetLineGrp <> 1
	
	*/
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
    -- Insert statements for procedure here

	SELECT DISTINCT wAgentCodeIn 
	FROM eTranLog e
	WHERE e.wIsSetLineGrp IS NULL OR e.wIsSetLineGrp = 0
END
GO
