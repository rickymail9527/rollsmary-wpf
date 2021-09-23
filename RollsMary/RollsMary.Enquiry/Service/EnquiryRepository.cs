using RollsMary.Enquiry.EnquiryService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Security.Cryptography;
using System.Text;
using System.Threading.Tasks;


namespace RollsMary.Enquiry.Service {
    public class EnquiryRepository : IEnquiryRepository {

        private EnquiryServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            EnquiryServiceClient _client = new EnquiryServiceClient(_certBaseBinding, ConnectionSet.EnquiryEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IEnquiryService>(_client);
            return _client;
        }

        public async Task<GetEnquiryTranLogRp> GetEnquiryTranLog(GetEnquiryTranLogRt pRt) {
            GetEnquiryTranLogRp _rtn = new GetEnquiryTranLogRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetEnquiryTranLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSRp> GetSMS(GetSMSRt pRt) {
            GetSMSRp _rtn = new GetSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSDtlRp> GetSMSDtl(GetSMSDtlRt pRt) {
            GetSMSDtlRp _rtn = new GetSMSDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetSMSMessageLangRp> GetSMSMessageLang(GetSMSMessageLangRt pRt) {
            GetSMSMessageLangRp _rtn = new GetSMSMessageLangRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSMessageLangAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollEnq_GrpRp> GetRollEnq_Grp(GetRollEnqRt pRt) {
            GetRollEnq_GrpRp _rtn = new GetRollEnq_GrpRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollEnq_GrpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollEnqRp> GetRollEnq(GetRollEnqRt pRt) {
            GetRollEnqRp _rtn = new GetRollEnqRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollEnqAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPotentialAgentRp> GetPotentialAgent(GetPotentialAgentRt pRt) {
            GetPotentialAgentRp _rtn = new GetPotentialAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetPotentialAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSDtlByIdRp> SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSMSDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetSMSDtlByIdRp> SUNERP_SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SUNERP_SetSMSDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOEnquiryRp> GetIOEnquiry(GetIOEnquiryRt pRt) {
            GetIOEnquiryRp _rtn = new GetIOEnquiryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOEnquiryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOEnquiryDtlRp> GetIOEnquiryDtl(GetIOEnquiryDtlRt pRt) {
            GetIOEnquiryDtlRp _rtn = new GetIOEnquiryDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOEnquiryDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt) {
            string _rtn = string.Empty; ;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.WriteUserEnquiryLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleItemSetSummary_ByAgentCodeInRp> GetSettleItemSetSummary_ByAgentCodeIn(GetSettleItemSetSummary_ByAgentCodeInRt pRt) {
            GetSettleItemSetSummary_ByAgentCodeInRp _rtn = new GetSettleItemSetSummary_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleItemSetSummary_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetCiscoActionHistory_EnquiryRp> GetCiscoActionHistory_EnquiryAsync(GetCiscoActionHistory_EnquiryRt pRt) {
            GetCiscoActionHistory_EnquiryRp _rtn = new GetCiscoActionHistory_EnquiryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCiscoActionHistory_EnquiryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCiscoActionHistoryDtl_EnquiryRp> GetCiscoActionHistoryDtl_EnquiryAsync(GetCiscoActionHistoryDtl_EnquiryRt pRt) {
            GetCiscoActionHistoryDtl_EnquiryRp _rtn = new GetCiscoActionHistoryDtl_EnquiryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCiscoActionHistoryDtl_EnquiryAsync(pRt);

                    if (_rtn.wLst.Length > 0) {

                        foreach (GetCiscoActionHistoryDtl_EnquiryResult _row in _rtn.wLst) {
                            if (!string.IsNullOrEmpty(_row.wValue)) {
                                string[] _Value = _row.wValue.ToString().Split('|');
                                _row.wDate = _row.wUpdDt.Value.ToString(ConstantString.STR_DATE);
                                _row.wDurationTime = _row.wUpdDt.Value.ToString("HH:mm:ss");
                                if (_Value.Length > 0) {
                                    if (_Value[0].ToString() == "STATUS") {
                                        _row.wDTMFInput = _row.wStatusCode == "0006" ? DecryptedPwd(_Value[4].ToString()) : "";
                                        _row.wStatusCodeDesc = _Value[5].ToString();
                                    }

                                }
                            }
                        }

                    }



                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        private string DecryptedPwd(string pInputedPwd) {

            string _decryptedPIN = "";
            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                try {
                    string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                    _rsa.FromXmlString(_pk);
                    byte[] decryptedArray = _rsa.Decrypt(Convert.FromBase64String(pInputedPwd), false);
                    _decryptedPIN = Encoding.Unicode.GetString(decryptedArray);
                } catch (Exception ex) {
                }
            }

            return _decryptedPIN;
        }

        public async Task<GetApiAuthTranRp> GetApiAuthTranAsync(GetApiAuthTranRt pRt) {
            GetApiAuthTranRp _rtn = new GetApiAuthTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetApiAuthTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetApiAuthTranDtlRp> GetApiAuthTranDtlAsync(GetApiAuthTranRt pRt) {
            GetApiAuthTranDtlRp _rtn = new GetApiAuthTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetApiAuthTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetIVRActionVerifyRequestDtl_EnquiryRp> GetIVRActionVerifyRequestDtl_EnquiryAsync(GetIVRActionVerifyRequestDtl_EnquiryRt pRt) {
            GetIVRActionVerifyRequestDtl_EnquiryRp _rtn = new GetIVRActionVerifyRequestDtl_EnquiryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIVRActionVerifyRequestDtl_EnquiryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTranLogDetailRp> GetTranLogDetail(GetTranLogDetailRt pRt) {
            GetTranLogDetailRp _rtn = new GetTranLogDetailRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetTranLogDetailAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
