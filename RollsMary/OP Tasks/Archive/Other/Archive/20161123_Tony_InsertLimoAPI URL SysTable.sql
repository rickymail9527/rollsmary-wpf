if(Select count(1) from mSysTable where wItemCode = 'LIMO_API_URL')<=0 BEGIN
INSERT INTO mSysTable
(wItemCode,wDesc,wValue,wType,wCompNo,wIsEditByUser,wLocationGrp)
VALUES
('LIMO_API_URL','LIMO API URL','http://limo-warden.suncity-group.com','COMP_CTRL',0,0,'')
END
