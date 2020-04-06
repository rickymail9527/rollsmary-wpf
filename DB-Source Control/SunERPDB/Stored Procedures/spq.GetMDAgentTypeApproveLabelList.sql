SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentTypeApproveLabelList]
(
	@pAgentCodeIn   VARCHAR(14)
)
AS
BEGIN
	DECLARE
	    @sAgentCodeIn   VARCHAR(14) = @pAgentCodeIn,
	    @sXML_Req       XML;


	/*
		DECLARE @sResult TABLE (
		   AgentCodeIn			VARCHAR(14),
		   LabelCode			VARCHAR(100),
		   LabelName			NVARCHAR(50),
		   TagColor			VARCHAR(15),
		   FontColor			VARCHAR(15)
		)
	--*/

	CREATE TABLE #sDataLabelList_MDAgentTypeApprove (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(100),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)
	   SET @sXML_Req = '';
      ;WITH cteAgentList AS (
	     SELECT DISTINCT(mata.AgentCodeIn) AS AgentCodeIn
		 FROM dbo.MDAgentTypeApprove AS mata
	  )
	   SELECT @sXML_Req = (
	   SELECT AgentCodeIn 
		FROM  cteAgentList
			FOR XML RAW('Record'),
				ROOT('DataSet')
	  )
	
      INSERT INTO
      #sDataLabelList_MDAgentTypeApprove
	  EXEC SUNERP.spq.GetAgentLabel @pXML = @sXML_Req -- xml

	SELECT
      AgentCodeIn,
	  LabelCode,
	  LabelName,
	  TagColor,
	  FontColor
	FROM #sDataLabelList_MDAgentTypeApprove
	WHERE AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = ''
      
	IF OBJECT_ID('tempdb..#sDataLabelList_MDAgentTypeApprove') IS NOT NULL 
	DROP TABLE #sDataLabelList_MDAgentTypeApprove

END
GO
