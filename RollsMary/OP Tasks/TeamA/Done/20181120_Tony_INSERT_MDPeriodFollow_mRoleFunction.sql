-------------- MENU--------------------
IF (SELECT COUNT(1) FROM dbo.[mRoleFunction] mRF 
WHERE mRF.[wFunctionCd] = 'MDPERIODFOLLOW'
AND mRF.[wActionType] = 'MENU') = 0 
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
          'MDPERIODFOLLOW',
          'MENU',
          'A',
           null,
           GETDATE() ,
           null,
           null)
END



-------------- SEARCH--------------------
IF (SELECT COUNT(1) FROM dbo.[mRoleFunction] mRF 
WHERE mRF.[wFunctionCd] = 'MDPERIODFOLLOW'
AND mRF.[wActionType] = 'SEARCH') = 0 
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
          'MDPERIODFOLLOW',
          'SEARCH',
          'A',
           null,
           GETDATE() ,
           null,
           null)
END



-------------- UPDATE--------------------
IF (SELECT COUNT(1) FROM dbo.[mRoleFunction] mRF 
WHERE mRF.[wFunctionCd] = 'MDPERIODFOLLOW'
AND mRF.[wActionType] = 'UPDATE') = 0 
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
          'MDPERIODFOLLOW',
          'UPDATE',
          'A',
           null,
           GETDATE() ,
           null,
           null)
END
