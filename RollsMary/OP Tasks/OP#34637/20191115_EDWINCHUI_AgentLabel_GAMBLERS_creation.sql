  INSERT INTO dbo.AgentLabel
  (
      LabelCode,
      LabelTitle,
      BackgroundColor,
      FontColor,
      SeqNo,
      RecStatus
  )
  VALUES
  (   'GAMBLERS',  -- LabelCode - varchar(20)
      N'玩家', -- LabelTitle - nvarchar(50)
      '#f460b5',  -- BackgroundColor - varchar(20)
      '#FFFFFF',  -- FontColor - varchar(20)
      1,   -- SeqNo - int
      'A'   -- RecStatus - char(1)
      )