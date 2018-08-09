using CRM.Data.Infos.IM;
using CRM.Data.RequestModels.IM;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.IM;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "IMService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select IMService.svc or IMService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class IMService : IIMService {
        public GetUserLstForIM_Rp GetUserLstForIM(GetUserLstForIM_Rt pRt) {
            GetUserLstForIM_Rp _rp = new GetUserLstForIM_Rp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetUserLstForIM(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetLastMessageInChatRoomRp GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt) {
            GetLastMessageInChatRoomRp _rp = new GetLastMessageInChatRoomRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wResult = _info.GetLastMessageInChatRoom(pRt, ref _msg);
                //_rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetMessageHistoryInChatRoomRp GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt) {
            GetMessageHistoryInChatRoomRp _rp = new GetMessageHistoryInChatRoomRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetMessageHistoryInChatRoom(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public SetUserReadMessageRp SetUserReadMessage(SetUserReadMessageRt pRt) {
            SetUserReadMessageRp _rp = new SetUserReadMessageRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _info.SetUserReadMessage(pRt, ref _msg);
                //_rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                //_rp.wResult = null;
            }
            return _rp;
        }

        public SetUserReadMessageRp SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt) {
            SetUserReadMessageRp _rp = new SetUserReadMessageRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _info.SetUserReadMessageByRoomId(pRt, ref _msg);
                //_rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                //_rp.wResult = null;
            }
            return _rp;
        }

        public GetUserReadMessageRp GetUserReadMessage(GetUserReadMessageRt pRt) {
            GetUserReadMessageRp _rp = new GetUserReadMessageRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetUserReadMessage(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetUnreadMessageCountRp GetUnreadMessageCount(GetUnreadMessageCountRt pRt) {
            GetUnreadMessageCountRp _rp = new GetUnreadMessageCountRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wCount = _info.GetUnreadMessageCount(pRt, ref _msg);

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wCount = 0;
            }
            return _rp;
        }

        public GetUserRoomRp GetUserRoom(GetUserRoomRt pRt) {
            GetUserRoomRp _rp = new GetUserRoomRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetUserRoom(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public EditMessageRp EditMessage(EditMessageRt pRt) {
            EditMessageRp _rp = new EditMessageRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _info.EditMessage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetChatFilesRp GetChatFiles(GetChatFilesRt pRt) {
            GetChatFilesRp _rp = new GetChatFilesRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetChatFiles(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetChatFilesRp SetChatFiles(SetChatFilesRt pRt) {
            SetChatFilesRp _rp = new SetChatFilesRp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _info.SetChatFiles(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

    }
}
