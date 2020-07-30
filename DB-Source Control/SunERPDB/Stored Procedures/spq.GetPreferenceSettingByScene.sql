SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingByScene]
(
	@pPreferenceSceneRID BIGINT,
	@pPrefereneceSettingRID BIGINT,
	@pRefRID BIGINT,
	@pRefTable   VARCHAR(50)
)
AS
BEGIN

	

		


		;WITH ctePreferenceSceneSettingLst AS(
			SELECT psd.RowID PreferenceSceneDtlRID,psd.PreferenceSettingRID 
			FROM dbo.PreferenceScene ps
			INNER JOIN dbo.PreferenceSceneDtl psd  ON psd.PreferenceSceneRID=ps.RowID  AND  psd.RecStatus='A'
			WHERE ps.RecStatus='A' AND ps.RowID=@pPreferenceSceneRID		
		),	cteNotExistPreferenceSetting AS (
			SELECT  pt.RowID  AS PreferenceTranRID
			FROM ctePreferenceSceneSettingLst cte 
			left JOIN  dbo.PreferenceTran pt ON pt.PreferenceRID=cte.PreferenceSettingRID
			WHERE pt.RefTable=@pRefTable AND pt.RefRid=@pRefRID AND   pt.PreferenceRID IS null
		)
		SELECT cte.PreferenceTranRID FROM cteNotExistPreferenceSetting cte

	    
END
GO
