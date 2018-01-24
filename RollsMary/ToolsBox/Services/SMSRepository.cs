using System;
using System.Threading.Tasks;
using ToolsBox.SMSService;

namespace ToolsBox.Service {

    public class SMSRepository : ISMSRepository {

        public async Task<GetSMSLvl1TemplateRp> GetSMSLvl1Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
            GetSMSLvl1TemplateRp _rtn = new GetSMSLvl1TemplateRp();
            using (var _client = new SMSServiceClient()) {
                try {
                    GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
                        pTemplateType = pTemplateType,
                        pRecipientType = pRecipientType,
                        pLangType = pLangType,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetSMSLvl1TemplateAsync(_rt);

                    if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
                        _rt = new GetSMSTemplateRt() {
                            pTemplateType = pTemplateType,
                            pRecipientType = 1,
                            pLangType = pLangType,
                            bPageSize = pPageSize,
                            bPageNum = pPageNum
                        };
                        _rtn = await _client.GetSMSLvl1TemplateAsync(_rt);
                    }
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSLvl2TemplateRp> GetSMSLvl2Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
            GetSMSLvl2TemplateRp _rtn = new GetSMSLvl2TemplateRp();
            using (var _client = new SMSServiceClient()) {
                try {
                    GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
                        pTemplateType = pTemplateType,
                        pRecipientType = pRecipientType,
                        pLangType = pLangType,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetSMSLvl2TemplateAsync(_rt);

                    if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
                        _rt = new GetSMSTemplateRt() {
                            pTemplateType = pTemplateType,
                            pRecipientType = 1,
                            pLangType = pLangType,
                            bPageSize = pPageSize,
                            bPageNum = pPageNum
                        };
                        _rtn = await _client.GetSMSLvl2TemplateAsync(_rt);
                    }
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSLvl3TemplateRp> GetSMSLvl3Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
            GetSMSLvl3TemplateRp _rtn = new GetSMSLvl3TemplateRp();
            using (var _client = new SMSServiceClient()) {
                try {
                    GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
                        pTemplateType = pTemplateType,
                        pRecipientType = pRecipientType,
                        pLangType = pLangType,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetSMSLvl3TemplateAsync(_rt);

                    if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
                        _rt = new GetSMSTemplateRt() {
                            pTemplateType = pTemplateType,
                            pRecipientType = 1,
                            pLangType = pLangType,
                            bPageSize = pPageSize,
                            bPageNum = pPageNum
                        };
                        _rtn = await _client.GetSMSLvl3TemplateAsync(_rt);
                    }
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDataTableRp> GetLastRowDataWithName(string pName) {
            GetDataTableRp _rtn = new GetDataTableRp();
            using (var _client = new SMSServiceClient()) {
                try {
                    GetLastRowDataWithNameRt _rt = new GetLastRowDataWithNameRt() {
                        pName = pName
                    };
                    _rtn = await _client.GetLastRowDataWithNameAsync(_rt);
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDataTableRp> GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID) {
            GetDataTableRp _rtn = new GetDataTableRp();
            using (var _client = new SMSServiceClient()) {
                try {
                    GetDataWithStoredProcedureRt _rt = new GetDataWithStoredProcedureRt() {
                        pName = pStoreProcedureName,
                        pRowID = pRowID
                    };
                    _rtn = await _client.GetDataWithStoredProcedureAsync(_rt);
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}