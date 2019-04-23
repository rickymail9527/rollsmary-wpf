using RollsMary.Data.Infos.SMSOperateDb;
using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.SMSOperateDb;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class SMSOperateDbService : ISMSOperateDbService {
        public string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            string _rtnList = string.Empty;
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                SMSOperateDbInfo _info = new SMSOperateDbInfo();
                _rtnList = _info.SetProcessSMS_Operate(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtnList = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtnList;
        }

        public SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt, bool pIsResend = false, bool pIsSMSPreview = false) {
            SetTransferSMSRp _rp = new SetTransferSMSRp();
            string _msg = String.Empty;
            try {
                SMSOperateDbInfo _info = new SMSOperateDbInfo();
                _rp.wData = _info.SetTransferSMS_Operate(pRt, ref _msg, pIsResend, pIsSMSPreview);

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }


    }
}
