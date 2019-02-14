-------------- REPORT--------------------
IF (SELECT COUNT(1) FROM dbo.[mRoleFunction] mRF 
WHERE mRF.[wFunctionCd] = 'AGENTSTATUSRPT'
AND mRF.[wActionType] = 'REPORT') = 0 
BEGIN
	INSERT INTO [dbo].[mRoleFunction]
           ([wRoleRid]
           ,[wCompNo]
           ,[wCageCodeIn]
           ,[wRoleCd]
           ,[wFunctionCd]
           ,[wActionType]
           ,[wStatus]
           ,[wCrtBy]
           ,[wCrtDt]
           ,[wUpdBy]
           ,[wUpdDt])
     VALUES
          (1000000001,
          10,
          '1000000001',
          'Administrator',
          'AGENTSTATUSRPT',
          'REPORT',
          'A',
           null,
           GETDATE() ,
           null,
           null)
END



-------------- EXPORT--------------------
IF (SELECT COUNT(1) FROM dbo.[mRoleFunction] mRF 
WHERE mRF.[wFunctionCd] = 'AGENTSTATUSRPT'
AND mRF.[wActionType] = 'EXPORT') = 0 
BEGIN
	INSERT INTO [dbo].[mRoleFunction]
           ([wRoleRid]
           ,[wCompNo]
           ,[wCageCodeIn]
           ,[wRoleCd]
           ,[wFunctionCd]
           ,[wActionType]
           ,[wStatus]
           ,[wCrtBy]
           ,[wCrtDt]
           ,[wUpdBy]
           ,[wUpdDt])
     VALUES
          (1000000001,
          10,
          '1000000001',
          'Administrator',
          'AGENTSTATUSRPT',
          'EXPORT',
          'A',
           null,
           GETDATE() ,
           null,
           null)
END

