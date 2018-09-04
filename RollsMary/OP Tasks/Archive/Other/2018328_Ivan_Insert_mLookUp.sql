IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='SUNCITY')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'SUNCITY' ,'1', N'太陽城集團','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='NEPTUNE')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'NEPTUNE' ,'1', N'海王星貴賓廳','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='LINIU')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'LINIU' ,'1', N'友權集團','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='SHINGKING')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'SHINGKING' ,'1', N'盛景貴賓會','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='TAKCHUN')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'TAKCHUN' ,'1', N'德晉集團','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='GAMMON')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'GAMMON' ,'1', N'金門尊尚會','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='HENGSHENG')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'HENGSHENG' ,'1', N'恒升集團','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='POKERKING')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'POKERKING' ,'1', N'撲克王俱樂部','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='CENTURY')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'CENTURY' ,'1', N'世紀貴賓會','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='GRANDHOOD')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'GRANDHOOD' ,'1', N'君豪會','','Y',1000000000, GETDATE(),'','N','Y')
End

IF NOT EXISTS(Select * FROM mlookup where wtype ='MDCOMP' AND wCode ='CALI')
Begin 
  Insert into mlookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,
wCanEdit, wCanSelect) VALUES ('MDCOMP', 'CALI' ,'1', N'卡利貴賓會','','Y',1000000000, GETDATE(),'','N','Y')
End

