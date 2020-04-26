--OP#36697_Update_AccountType_Manual.sql (Updated:2020-01-08_11:10:28)
--OP#36697[新會籍] 把名單內的戶口特批延期或升級

DECLARE @pTestModel int = 1 --1=try run,  0= run


SELECT IIF(@pTestModel <> 0,'Try run','begin run');

DECLARE @sAgentLstJson NVARCHAR(MAX) = N'[{"wAgentCode":"EO6956","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX86069","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ6210","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX21106","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX7050","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX86028","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX10406","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX81502","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX22720","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ75378","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX16680","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX221","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX1721","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX23479","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX1430","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX83727","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX95819","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX12467","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ17156","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX87965","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ8138","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX4321","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX362","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX14360","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX88775","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ20115","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX23221","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX16963","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX89979","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ4924","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX19286","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25708","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18065","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27215","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX81316","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX86090","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX10807","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX12050","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20708","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24249","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24382","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ38268","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ23263","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24090","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX13726","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ3706","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX23530","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ27817","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20295","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX66239","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX16290","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ16649","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24869","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26409","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ28694","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX25166","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ23379","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ16419","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX6254","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX7444","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18345","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX9916","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX81418","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX12829","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX5343","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20786","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26292","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZS18180","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX3972","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX25519","wAccountTypeNew":"G05","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26643","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26210","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ9164","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX98985","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX25438","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX4351","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ21632","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ27393","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ72828","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX85157","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX3221","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20855","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ78010","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26979","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18269","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX17271","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX85520","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20174","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX19307","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX83763","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"EO3691","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25211","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ96611","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ24334","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX15581","wAccountTypeNew":"G04","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX53508","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ14296","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX28490","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX80928","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX15199","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ8000","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18847","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX13689","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX65799","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ17054","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX9787","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX21427","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX22618","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ75700","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX86692","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX15321","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ75528","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ24879","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27260","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX14087","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ21112","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26359","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20867","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25338","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ9936","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ14848","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ2021","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"EO8787","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX68760","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ29082","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX29089","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18637","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX99961","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX96505","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ26969","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX99870","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX88557","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27305","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX22900","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX83133","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX13133","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27791","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ40986","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ18570","wAccountTypeNew":"G03","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX4534","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX16416","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX15700","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ70662","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ13861","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ6022","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX13469","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ4555","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX8543","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX90155","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ19098","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX13387","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ23125","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ11439","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ28348","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ22102","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ93518","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX22035","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ17155","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX14288","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX23240","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24436","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27025","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24210","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX26930","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ91196","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ27653","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ11450","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ24272","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25795","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27852","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX88982","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX83868","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX51229","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX83278","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX24007","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX16181","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ23775","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX22846","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX18536","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ21952","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ22044","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ8773","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ9378","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX85966","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ14179","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ22678","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ99919","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"EE57300","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX14668","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX19971","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX25316","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX3935","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX4069","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX88003","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ23215","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX20876","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ16529","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ16633","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ3337","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ4058","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX26310","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX5450","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX57558","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ18059","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ5457","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX10979","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX27054","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ10220","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25692","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25697","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25798","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ25996","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX17421","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX67918","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ11065","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ20215","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX17635","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX23207","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX28289","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX7565","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX7816","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"XX7891","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ77218","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"},{"wAgentCode":"ZZ77507","wAccountTypeNew":"G02","wLevelDateNew":"2020-04-30 23:59:59"}]';

declare @pErrCode INT , @pErrMsg NVARCHAR(200),
		 @sJson NVARCHAR(MAX), @sNow DATETIME2 = dbo.fnUTC8Now(), @sBaseJson NVARCHAR(MAX);


    CREATE TABLE #temptable (
				wUpdateOp  VARCHAR(10),
				wAgentCode nvarchar(20),wRemark NVARCHAR(500), wAccountTypeOrg varchar(10), wAccountTypeNew varchar(10),
				wMemberDateNew DATETIME2,wLevelDateNew DATETIME2,
		wRowNum INT,wAgentCodeIn varchar(14),RowID bigint, wAgentLabelElite nvarchar(200)
		);

    INSERT INTO #temptable(wAgentCode, wAccountTypeNew, wLevelDateNew, wRowNum)
		SELECT wAgentCode, wAccountTypeNew, wLevelDateNew, wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCode) 
		FROM OPENJSON(@sAgentLstJson) 
		WITH (wAgentCode nvarchar(20), wAccountTypeNew varchar(10),wLevelDateNew DATETIME2);

   UPDATE a SET a.wAgentCodeIn = ISNULL(b.wAgentCodeIn,''),a.wAccountTypeOrg = ISNULL(b.wAccountType,'') 
	FROM #temptable a 
	LEFT JOIN RollsMary.dbo.mAgent b ON a.wAgentCode = b.wAgentCode_Old AND b.wType = 'AGENT';

   UPDATE a SET a.wMemberDateNew = b.MemberDate  
   FROM #temptable a 
   INNER JOIN [SUNERP].[dbo].[AgentAccType] b ON a.wAgentCodeIn =b.AgentCodeIn

  UPDATE t 
		SET t.wRemark = N'1月尊悅卡內部特批升級名單',
			t.wUpdateOp = 'OP#36697'
	  FROM #temptable AS t 

SELECT * FROM #temptable

--SELECT * FROM #temptable t WHERE SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeNew) < SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeOrg)

SELECT @sBaseJson = (
	SELECT pDate = @sNow, TestModel= @pTestModel,UpdDataSource = 'OP#36697_Update_AccountType_Manual.sql',UpdDataAction = 'MANUAL_CHG_ACCT_TYPE',UpdDataTableName = '',UpdDataTableRid = '',
	   Remark = N'1月尊悅卡內部特批升級名單', SysRemark = CONCAT(N'1月尊悅卡內部特批升級名單_OP#36697_Update_AccountType_Manual.sql ',@sNow)
	FOR JSON PATH
);
SELECT @sJson = (SELECT t.wAgentCodeIn , wDate = @sNow 
			,wAccountTypeFm = t.wAccountTypeOrg, wAccountTypeTo = t.wAccountTypeNew, wLevelDate_New = t.wLevelDateNew,wMemberDate_New = ISNULL(t.wMemberDateNew,@sNow),wIsResetMemberLevelDt = 'N'
			FROM #temptable t
			INNER JOIN SUNERP.dbo.AgentAccType AS aat ON t.wAgentCodeIn = aat.AgentCodeIn
			WHERE ISNULL(t.wAgentCodeIn,'') <> ''
			 AND (SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeNew) > SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeOrg)
			      OR (SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeNew) = SUNERP.dbo.fnGetAccountTypeRuleGadeV4(t.wAccountTypeOrg) AND t.wLevelDateNew > aat.LevelDate))
			 AND aat.RuleGroup = 'GAMBLER'
			 FOR JSON PATH);
BEGIN TRAN
exec Rollsmary.[spa].[ManualChangeAgentAccountTypeUpDownV4] @pBaseJson = @sBaseJson,
	@pJson= @sJson,
	@pErrCode = @pErrCode OUTPUT,
	@pErrMsg = @pErrMsg OUTPUT
SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg


SELECT IIF(@pTestModel <> 0,'Try run Done','Update Done');

--SELECT IIF(@pTestModel <> 0,'Preview mAgent Done','Updated mAgent'),ma.wAccountType,ma.wUpdDt,ma.wAgentLevel,ma.wShareGrp,ma.wLineGrp,ma.wAgentCodeIn,ma.wCName,ma.wAgentCode_Old 
--FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wUpdDt >= @sNow
--SELECT IIF(@pTestModel <> 0,'Preview AgentAccType Done','Updated AgentAccType'),* FROM SUNERP.dbo.AgentAccType AS aat WHERE aat.UpdDT>=@sNow
--SELECT IIF(@pTestModel <> 0,'Preview AgentAccTypeSnapshot Done','Updated AgentAccTypeSnapshot'),* FROM sunerp.dbo.AgentAccTypeSnapshot AS aats WHERE aats.UpdDT>=@sNow
SELECT  N'不會Update' AS wUpdateType,t.wUpdateOp,RuleGroup = CASE WHEN aat.RuleGroup = 'GAMBLER' THEN N'玩家' WHEN aat.RuleGroup = 'AGENT' THEN N'代理' ELSE  aat.RuleGroup END,
	t.wAgentCodeIn,t.wAgentCode, ma.wCName,aat.AccountType AS AccountTypeFrom, t.wAccountTypeNew AS wAccountTypeTo,
aat.LevelDate AS LevelDateFrom, 
t.wLevelDateNew AS wLevelDateTo,aat.MemberDate,t.wRemark
INTO #sResultNoUpdate
FROM #temptable t
inner join SUNERP.dbo.AgentAccType aat on t.wAgentCodeIn = aat.AgentCodeIn
inner join Rollsmary.dbo.mAgent ma on ma.wAgentCodeIn = t.wAgentCodeIn
WHERE  t.wAgentCodeIn not in(select 
	eaattv.wAgentCodeIn FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv  WHERE eaattv.wUpdDt>=@sNow )
order by t.wAccountTypeOrg, t.wAgentCode

SELECT  'Will Update' AS wUpdateType,t.wUpdateOp,RuleGroup = CASE WHEN aat.RuleGroup = 'GAMBLER' THEN N'玩家' WHEN aat.RuleGroup = 'AGENT' THEN N'代理' ELSE  aat.RuleGroup END,
t.wAgentCodeIn,t.wAgentCode, ma.wCName,eaattv.wAccountTypeFm AS AccountTypeFrom, eaattv.wAccountTypeTo AS wAccountTypeTo,
eaattv.wLevelDateOrg AS　LevelDateFrom, eaattv.wLevelDate AS wLevelDateTo,eaattv.wMemberDate,eaattv.wRemark
INTO #sResultUpdate
	FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
	INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = eaattv.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.AgentAccType AS aat ON eaattv.wAgentCodeIn = aat.AgentCodeIn
	LEFT JOIN #temptable AS t ON t.wAgentCodeIn = eaattv.wAgentCodeIn 
	WHERE eaattv.wUpdDt >= @sNow
	ORDER BY t.wAgentCode

SELECT eaattv.*
FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
WHERE  eaattv.wUpdDt >= @sNow AND eaattv.wAgentCodeIn NOT IN(select 
	aat.wAgentCodeIn FROM #temptable AS aat  )

	;WITH cteResult AS ((SELECT wAgentCodeIn
		FROM #sResultNoUpdate)
	UNION ALL
	(SELECT sru.wAgentCodeIn
		FROM #sResultUpdate AS sru)
	)
	SELECT t.wAgentCodeIn
		FROM cteResult t GROUP BY t.wAgentCodeIn
		HAVING COUNT(1) > 1

(SELECT * FROM #sResultNoUpdate 
UNION ALL
SELECT * FROM #sResultUpdate)
ORDER BY RuleGroup,wUpdateType desc

IF @pTestModel = 0
	COMMIT
ELSE
	ROLLBACK

IF OBJECT_ID('tempdb..#temptable') IS NOT NULL
	DROP TABLE #temptable
IF OBJECT_ID('tempdb..#sResultNoUpdate') IS NOT NULL
	DROP TABLE #sResultNoUpdate;
IF OBJECT_ID('tempdb..#sResultUpdate') IS NOT NULL
	DROP TABLE #sResultUpdate;

--SELECT 'AgentAccType Updated ',* FROM SUNERP.dbo.AgentAccType AS aat WHERE aat.UpdDT>=@sNow
--SELECT 'AgentAccTypeLog',* FROM sunerp.dbo.AgentAccTypeLog AS aatl WHERE aatl.UpdDT >=@sNow
--SELECT 'AgentAccTypeLogDtl',* FROM SUNERP_Log.dbo.AgentAccTypeLogDtl AS aatld WHERE aatld.CrtTimestamp >=@sNow 


